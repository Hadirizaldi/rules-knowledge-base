# postgres_fdw: Kenapa JOIN ke Foreign Table Bisa Menarik Seluruh Tabel

> [!info] Catatan belajar (studi kasus)
> Bukan standar dan tidak di-`@import` ke CLAUDE.md. Nama tabel/kolom sudah disamarkan.

## Kasus
Query detail 1 record di DB lokal butuh 1 kolom (`cust_name`) dari tabel besar di DB lain,
diakses via **postgres_fdw** sebagai foreign table (~3.7 juta row). Index di remote sudah ada
dan cocok dengan kunci lookup `(financier_id, cust_id, appl_id)`.

```sql
select ..., r.cust_name
from local_detail d
inner join local_header h on h.id = d.header_id
inner join remote_schema.remote_big_table r     -- foreign table
    on r.financier_id = h.financier_id
   and r.cust_id      = h.cust_id
   and r.appl_id      = h.appl_id
where d.id = @id;                                 -- sisi lokal: 1 row
```

Ekspektasi: 1 index seek di remote. Kenyataan: **10.3 detik**.

## Bukti dari `EXPLAIN (ANALYZE, VERBOSE)`
```
Nested Loop
  Join Filter: (h.financier_id = r.financier_id AND r.cust_id = h.cust_id AND ...)
  Rows Removed by Join Filter: 3688527
  ->  Foreign Scan on remote_big_table r  (rows=124) (actual rows=3688528)
        Remote SQL: SELECT financier_id, appl_id, cust_id, cust_name FROM public.remote_big_table
Execution Time: 10295 ms
```

> [!warning] Tanda bahaya
> - `Remote SQL` **tanpa WHERE** → seluruh tabel dikirim lewat jaringan.
> - Pencocokan dilakukan di lokal (`Join Filter`): 3.7 juta row dibuang demi 1 row.
> - Estimasi `rows=124` vs aktual 3.7 juta → planner buta ukuran tabel, full fetch terlihat murah.
> - **Nested Loop bukan jaminan aman** — yang penting apakah inner scan terparameterisasi (`$1`).

## Kenapa terjadi

```mermaid
flowchart LR
    subgraph Lokal
        H[local_header<br/>1 row]
        J{Join Filter<br/>dicocokkan di lokal}
    end
    subgraph Remote
        T[(remote_big_table<br/>3.7 jt row)]
    end
    H --> J
    T -- "SELECT ... FROM remote_big_table<br/>(tanpa WHERE)<br/>3.7 jt row via jaringan" --> J
    J --> R[1 row hasil]
```

1. Join antara tabel lokal dan foreign table dieksekusi di server **lokal**. Remote hanya menerima
   `SELECT ... FROM remote_table [WHERE ...]`.
2. `r.cust_id = h.cust_id` adalah **kondisi join** (nilainya dari tabel lain), bukan filter biasa.
3. Dengan `use_remote_estimate = false` (default), kondisi join tidak dikirim sebagai parameter ke remote.
4. Foreign table tidak di-ANALYZE otomatis → estimasi row hanya tebakan.

> [!note] Tingkat kepastian
> Poin 3 teramati di kasus ini (false → tanpa `$1`, true → cepat) dan berasal dari perilaku
> source postgres_fdw. **Tidak tertulis eksplisit di dokumentasi resmi.**

## Solusi A — Bentuk query: scalar subquery → 0.86 ms

```sql
select ..., coalesce((
    select r.cust_name from remote_schema.remote_big_table r
    where r.financier_id = h.financier_id
      and r.cust_id      = h.cust_id
      and r.appl_id      = h.appl_id
), '') as cust_name
```
```
SubPlan 1
  ->  Foreign Scan on remote_big_table r  (actual rows=1)
        Remote SQL: SELECT cust_name FROM public.remote_big_table
                    WHERE ((financier_id = $1)) AND ((cust_id = $2)) AND ((appl_id = $3))
Execution Time: 0.855 ms
```

```mermaid
flowchart LR
    subgraph Lokal
        H[local_header<br/>1 row]
    end
    subgraph Remote
        I[[index seek]]
        T[(remote_big_table)]
    end
    H -- "WHERE financier_id=$1<br/>AND cust_id=$2 AND appl_id=$3" --> I
    I --> T
    T -- "1 row" --> H
```

Di subquery, nilai dari `h` menjadi **parameter yang nilainya sudah diketahui** → dianggap filter
biasa → selalu dikirim ke remote, tidak bergantung setting maupun statistik.

Untuk **banyak kolom**, jangan ulang scalar subquery per kolom (1 kolom = 1 round trip). Pakai:
```sql
left join lateral (
    select r.cust_name, r.outstanding, r.dpd
    from remote_schema.remote_big_table r
    where r.financier_id = h.financier_id
      and r.cust_id      = h.cust_id
      and r.appl_id      = h.appl_id
    limit 1
) c on true
```

> [!warning] `LIMIT 1` wajib
> Tanpa `LIMIT`, planner meratakan LATERAL sederhana menjadi join biasa → kembali full fetch.

## Solusi B — Setting: `use_remote_estimate = true`
Planner mengirim `EXPLAIN` ke remote saat planning → estimasi akurat → JOIN biasa mendapat jalur
terparameterisasi. Terbukti cepat di kasus ini.

```sql
-- cek nilai efektif (table override server, default false)
select fs.srvname, fs.srvoptions, ft.ftoptions
from pg_foreign_table ft
join pg_class c on c.oid = ft.ftrelid
join pg_namespace n on n.oid = c.relnamespace
join pg_foreign_server fs on fs.oid = ft.ftserver
where n.nspname = 'remote_schema' and c.relname = 'remote_big_table';

-- aktifkan per table (blast radius lebih kecil dari per server)
alter foreign table remote_schema.remote_big_table options (add use_remote_estimate 'true');
-- rollback
alter foreign table remote_schema.remote_big_table options (drop use_remote_estimate);
```

## Trade-off

| Pendekatan | Kelebihan | Kekurangan |
|---|---|---|
| Scalar subquery | Pasti terparameterisasi; error jika duplikat (fail loud); semantik seperti LEFT JOIN | 1 round trip per kolom |
| LATERAL + LIMIT 1 | Banyak kolom dalam 1 round trip; tidak bergantung setting | Duplikat tidak terdeteksi (ambil 1 sembarang) |
| JOIN + `use_remote_estimate=true` | Query paling natural | Round trip `EXPLAIN` tambahan di **setiap planning** semua query yang menyentuh tabel itu; jika setting di-rollback, kembali full fetch |
| `ANALYZE` foreign table | Estimasi lokal lebih baik tanpa overhead per query | Manual; scan ke remote; cepat basi jika remote sering berubah |

Fakta dari dokumentasi resmi (postgres_fdw):
- `use_remote_estimate` default `false`; bisa di level server atau table; **table override server**.
- Saat `false`, estimasi lokal *"unlikely to be very accurate unless local copies of the remote table's statistics are available"*.
- Hanya WHERE dengan operator/fungsi **built-in** yang dikirim ke remote; tipe dan collation kolom sebaiknya sama persis dengan remote.

## Pelajaran

> [!tip] Inti
> 1. Lewat FDW, **selalu baca `Remote SQL`** di `EXPLAIN (ANALYZE, VERBOSE)`. Tidak ada WHERE = alarm.
> 2. Index di remote tidak berguna jika filter tidak sampai ke remote.
> 3. Kondisi join ≠ filter. Parameter subquery selalu terkirim; kondisi join belum tentu.
> 4. Pilih solusi dengan blast radius terkecil dulu: bentuk query → setting per table → setting per server.
> 5. "Pasti unik / pasti ada" secara bisnis ≠ dijamin database. Cek ada tidaknya UNIQUE constraint / FK.

## Sumber
- [PostgreSQL docs — postgres_fdw](https://www.postgresql.org/docs/current/postgres-fdw.html) (F.40.1.3 Cost Estimation Options, F.40.1.4 Remote Execution Options)
