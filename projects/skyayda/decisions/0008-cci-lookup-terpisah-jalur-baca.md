---
date: 2026-12-14
decision: Data case info (cci) diambil lewat satu CaseInfoRepository, hanya di jalur baca; jalur aksi tidak bergantung pada cci
status: accepted
area: propose-ayda
tags: [skyayda, adr, propose-ayda, cci, fdw]
---

## Context
- `GetByID` (per `api_id`) dan `GetDetailsByID` (per `apd_id`; 1 proposal : N detail/agunan) harus menampilkan data cci yang sama (nama nasabah, outstanding, dpd, total loan) — kunci pinjaman (`financier_id`, `cust_id`, `appl_id`) ada di level proposal.
- Sebelumnya join cci ditulis per query: dihapus dari `Get_AydaPropose` (alasan performa FDW saat `use_remote_estimate=false`), tetap ada di `Get_AydaProposeDetails` → kedua endpoint tidak konsisten (GetByID selalu `''`/`0`).
- `Get_AydaPropose` juga dipakai jalur aksi (Submit, Approval, Send2Ayda) yang hanya butuh status.
- cci = `skycoll_public.cs_case_info` via postgres_fdw (data milik SkyColl); kunci pinjaman tanpa unique constraint.

## Decision
1. Satu-satunya akses cci untuk fitur ini: `ICaseInfoRepository.GetByLoanKey` (`LIMIT 1`). `TotalLoan` sementara hardcode `1` di query ini — diganti di sini saat logika bisnis ada.
2. Service mengisi field cci lewat satu helper (`EnrichWithCaseInfo`); dipakai jalur baca saja: `GetAydaProposById` (GetByID) dan `GetAydaProposDetails`.
3. Jalur aksi (Submit/Approval/Send2Ayda) tetap memakai `GetAydaPropos` tanpa cci.
4. cci tidak ditemukan → 400 ("Case info not found"); data selalu diharapkan ada.
5. Query propose tidak join cci; hanya memilih 3 kolom kunci (internal, tidak masuk response).

## Consequences
### Positive
- Satu sumber logika cci; GetByID dan Details konsisten.
- Gangguan FDW/SkyColl tidak memblokir proses approval.
- Plan FDW stabil (WHERE berparameter ter-push ke remote), tidak bergantung `use_remote_estimate`.
- Duplikat kunci di cci tidak menyebabkan 500; penyebab gagal bisa dibedakan.
- Ganti sumber cci (API/cache) cukup di satu repository.
### Negative
- +1 round-trip app → DB lokal per request detail (trip FDW ke SkyColl terjadi di kedua cara). Bila terbukti signifikan (ukur dulu), opsinya `QueryMultiple` untuk seluruh jalur baca (4 trip → 1), bukan kembali JOIN cci.
- GetByID berubah: not found 200 + `Status=false` → 400 (FE terdampak).
- Jalur list TIDAK boleh memanggil `GetByLoanKey`/`EnrichWithCaseInfo` per baris (N+1, tiap query = round-trip FDW). List yang butuh cci: JOIN/LATERAL di query list atau method batch `GetByLoanKeys` (1 query untuk semua kunci).
- Join cci di repository lain (Attachment, Ayda, MRPK) belum dipindah — kandidat migrasi terpisah.

## Alternatives Considered
1. **JOIN cci di tiap query (cara lama)** — ditolak: logika terduplikasi dan terbukti divergen; plan FDW bergantung planner; duplikat kunci → `QuerySingleOrDefault` throw.
2. **Lookup cci di dalam `GetAydaPropos`** — ditolak: jalur aksi ikut query FDW yang tidak dipakai dan ikut gagal 400 saat cci tidak ada.
3. **View DB** — ditolak untuk sekarang: butuh migration, pushdown FDW lewat view harus diverifikasi, logika tersembunyi dari kode.
4. **Potongan SQL bersama (const string)** — ditolak: merangkai string SQL, daftar kolom tetap diulang.

## Related
- Commit `7a132e97` — feat(propose): unify case info (cci) lookup for GetByID and GetDetailsByID
