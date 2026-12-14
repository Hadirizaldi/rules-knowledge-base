---
date: 2026-12-11
decision: Create dokumen per ApiId diserialisasi dengan advisory lock; Create untuk ApiId yang sudah punya dokumen ditolak (klik pertama menang)
status: accepted
area: generate-document
tags: [skyayda, adr, generate-document, mrpk, lampiran]
---

## Context
- Aturan bisnis: 1 ApiId = 1 dokumen per jenis (MRPK, Lampiran). FE memblokir Simpan baru bila dokumen sudah ada (harus lewat Edit).
- Insert = cek "sudah ada?" lalu INSERT tanpa lock. Double click / 2 user bersamaan: keduanya lolos cek (row pertama belum commit, tidak terlihat di READ COMMITTED) → 2 dokumen untuk ApiId sama.
- Tidak ada unique index pada `api_id` (MRPK dicek user 2026-12-11; Lampiran dicek 2026-12-10).
- MRPK lama: Create untuk ApiId yang sudah ada = hapus row lama + buat baru ("Create ulang"); tidak dipakai FE.

## Decision
1. TX Insert diawali `DocumentCreateLock.AcquireAsync(transaction, DocumentType, apiId)` → `SELECT pg_advisory_xact_lock(hashtext(@documentType), @apiId)`. Kunci = konstanta `DocumentType` yang sama dengan cache (ADR-0002).
2. Request kedua untuk ApiId sama menunggu TX pertama selesai, lalu cek bawaan menolak ("Document telah tersedia" / "Document already exists") → PDF final request itu dihapus (ADR-0001).
3. MRPK: perilaku "Create ulang" dihapus; Create untuk ApiId yang sudah ada ditolak, sama dengan Lampiran.
4. Berlaku untuk semua dokumen yang dimigrasi ke pola cache (checklist migrasi di `general-flow.md`).

## Consequences
### Positive
- Tidak ada dokumen ganda per ApiId dari race; tanpa perubahan skema.
- Lock per (jenis dokumen, ApiId): ApiId lain & jenis dokumen lain tidak tertahan.
- `_xact_`: lepas otomatis saat commit/rollback (termasuk exception/putus koneksi); 1 lock, diambil pertama → tanpa deadlock; aman dengan PgBouncer mode transaction.
- TX hanya query (ADR-0001) → tunggu hanya milidetik.
### Negative
- Kerja sebelum TX tetap ganda saat double click: request kedua tetap generate (biasanya cache hit) dan, untuk MRPK, mereservasi nomor yang lalu hangus (ADR-0006).
- Request kedua mendapat error 400, bukan sukses.
- Dokumen ganda yang sudah ada sebelum perubahan ini tidak dibersihkan.
- `hashtext` bisa bentrok antar-string (32 bit); aman selama advisory lock hanya dipakai lewat helper ini.

## Alternatives Considered
1. **Unique index `api_id`** — ditolak untuk sekarang: perubahan skema (cek + bersihkan duplikat, `CREATE INDEX CONCURRENTLY`, tangani 23505). Bisa ditambahkan nanti sebagai lapis kedua.
2. **Klik terakhir menang (Create ulang menggantikan)** — ditolak: Create ulang tidak dipakai FE; menghanguskan dokumen yang sudah sukses tanpa alasan bisnis.
3. **`SELECT ... FOR UPDATE` pada row dokumen** — ditolak: row belum ada saat Create pertama, tidak ada yang dikunci.
4. **SQL lock ditulis di tiap service** — ditolak: duplikasi; helper satu tempat lebih mudah dirawat.
5. **Helper via interface + DI** — ditolak untuk sekarang: tanpa state, belum ada test project (KISS); mudah diubah nanti.

## Related
- [[projects/skyayda/decisions/0001-generate-sebelum-transaction|ADR-0001]] · [[projects/skyayda/decisions/0006-nomor-surat-mrpk-reservasi|ADR-0006]]
- [[projects/skyayda/worklog/archive/2026-12-mrpk-open-items|Worklog open items MRPK (arsip)]]
