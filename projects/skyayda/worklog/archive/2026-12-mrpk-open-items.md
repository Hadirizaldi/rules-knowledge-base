---
project: SKYAYDA
work: Open items MRPK (#3 double click + Lampiran, #4 tanggal WIB, #7 ORDER BY)
status: done (2026-12-11)
started: 2026-12-11
branch: fix/mrpk-open-items (dari experiment setelah PR #238) → commit 18d3af01, merged
decisions: ADR-0007 (lock Create per ApiId, accepted)
tags: [skyayda, worklog, mrpk, lampiran]
---

# Worklog — Open items MRPK

Asal item: [[projects/skyayda/worklog/archive/2026-12-mrpk-preview-cache|arsip MRPK]] (nomor #3, #4, #7). Desain: [[projects/skyayda/decisions/_index|decisions]].

Aturan kerja: edit 1 file dulu → review user → lanjut.

## Keputusan ringkas

- #7: `ORDER BY mdc_id` / `mdca_id` (urutan insert = urutan input = urutan di PDF). Bukan `order_no` (nullable, diisi user).
- #3: advisory lock per (jenis dokumen, ApiId) di awal TX Insert; Create untuk ApiId yang sudah punya dokumen DITOLAK (klik pertama menang). FE sudah memblokir Simpan baru bila dokumen ada → Create ulang tidak dipakai.
  - MRPK: blok "hapus row lama" + `replacedFilename` + hapus PDF lama setelah commit DIHAPUS; penolakan oleh cek bawaan `Insert_DocumentMRPK` ("Document telah tersedia") → PDF final dihapus (alur sudah ada).
  - Lampiran: hanya tambah lock; perilaku sama.
  - SQL lock di satu helper static (DRY, tanpa state → tanpa DI; seperti `DocumentFingerprint`): `DocumentCreateLock.AcquireAsync(transaction, documentType, apiId)` → `SELECT pg_advisory_xact_lock(hashtext(@documentType), @apiId)`. Kunci = konstanta `DocumentType` yang sama dengan cache.
- #4: builder MRPK: `DocDate`, `DebtorFrom`, `DueDate` + 7 jam HANYA bila `Kind == Utc` (Newtonsoft `RoundtripKind`: `...Z` → Utc). Hanya yang dicetak; nilai DB tidak berubah. FE kirim tanggal saja nanti → tidak tergeser ganda.

## Langkah implementasi

- [x] 0. Branch `fix/mrpk-open-items` dari `experiment` lokal (b058636a; tanpa upstream)
- [x] 1. `Helper/GenerateDocument/DocumentCreateLock.cs` (baru) — belum dipakai siapa pun. Komentar kode tanpa rujukan ADR (vault pribadi, tim tidak punya akses)
- [x] 2. `Repository/MRPKFileRepository.cs`: `ORDER BY` di `Get_DataCredit` + `Get_DataCollateral` (#7)
- [x] 3. `MRPKFileServices.cs`: lock di `InsertMRPKAsync`, hapus blok replace + `replacedFilename` (#3); konversi WIB di `BuildMRPKDocument` (#4)
- [x] 4. `AttachmentFileServices.cs`: lock di `InsertAttachmentAsync` (#3)
- [x] 5. Uji manual oleh user; merged:
  - `GET /MRPK/{id}`: urutan credit/collateral = urutan input
  - 2 request Simpan MRPK paralel (ApiId sama, belum ada MRPK) → 1 row; request kedua 400 "Document telah tersedia"; tidak ada PDF yatim di `Generated/MRPK/`
  - Sama untuk Lampiran → "Document already exists"
  - Payload tanggal `...T18:00:00.000Z` → PDF mencetak tanggal berikutnya (WIB)
  - Regresi: Preview / Simpan / Edit MRPK & Lampiran normal
- [x] 6. Selesai: `documents/mrpk.md` (aturan Create ditolak bila ada, tanggal WIB, ORDER BY), `documents/lampiran.md` (lock), `general-flow.md` (checklist migrasi: TX Insert diawali `DocumentCreateLock`), ADR-0007 → `accepted`, centang #3/#4/#7 di arsip MRPK, tutup worklog

## Open items

- [ ] Data kembar lama (bila ada) tidak ditangani perbaikan ini; cek `SELECT api_id, COUNT(*) ... GROUP BY api_id HAVING COUNT(*) > 1` di `document_mrpk` / tabel Lampiran bila ada laporan dokumen ganda.
- Sisa item arsip MRPK (#1, #2, #5, #6, #8) tetap di arsip.
