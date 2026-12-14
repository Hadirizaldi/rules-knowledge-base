---
project: SKYAYDA
work: Lampiran preview cache + generate sebelum transaction
status: done (2026-12-10)
started: 2026-12-10
branch: feature/document-preview-cache (core) → feature/lampiran-preview-cache (di atas core); PR ke dev_2b, core dulu
decisions: ADR-0001..0005
tags: [skyayda, worklog, lampiran]
---

# Worklog — Lampiran preview cache

Desain & alasan: [[projects/skyayda/decisions/_index|decisions]] · Flow: [[projects/skyayda/generate-document/general-flow|general-flow]] · Spesifik: [[projects/skyayda/generate-document/documents/lampiran|lampiran]]

Aturan kerja: edit 1 file dulu → review user → lanjut.

## Langkah implementasi

- [x] 0. Fix bug (ditemukan 2026-12-10): Edit tidak menyimpan `filename` → View menampilkan PDF lama. `AttachmentFileRepository`: `filename = @Filename` di UPDATE + `filename` di SELECT `Get_DocumentAttachment` (dipakai langkah 3 untuk hapus PDF lama, ADR-0004). Data yang sudah ter-Edit sebelum fix DIBIARKAN — terkoreksi saat di-Edit lagi (skrip ditolak: file terbaru di disk bisa hasil TX rollback).
- [x] 1. `Helper/GenerateDocument/DocumentFingerprint.cs` (generik) + `DTOs/GenerateDocumentDTO/LampiranDocumentDTO.cs` (sealed class + `init`, bentuk ikut payload: Voluntaries & Expenses terpisah, hanya field yang dicetak) — belum dipakai siapa pun, tanpa perubahan perilaku
- [x] 2. `Helper/GenerateDocument/DocumentPreviewCache.cs` + `Interfaces/IDocumentPreviewCache.cs` (generik) — kembalikan byte PDF, cek/touch, atomic write (tmp `_{guid}` + rename), hapus file cache `{ApiId}_{hash}` lain (bukan tmp), cleanup 1x/jam per jenis dok. Registrasi DI singleton di `Startup.cs` → langkah 4
- [x] 3+4. (digabung: signature berubah, harus compile bersama) `AttachmentFileServices` (builder, 1 generator dari DTO versi Simpan, `PreviewDocument`, Create/Update: tulis byte PDF sebelum TX, nama final `Lampiran_{ApiId}_{ts}_{guid8}.pdf`, hapus PDF lama setelah commit; `GenerateExcelFromTemplate` + `PreviewExcelAsync` dihapus) + `IAttachmentFileService` + `AttachmentController` (Post/Patch/Preview) + `Startup` (singleton cache). WIB = UTC+7 tetap. Build OK; diuji user.
- [x] 4b. Uji manual: Preview → Simpan (1x generate), Preview ulang tanpa ubah (cache hit), ubah data → preview lama terhapus, Edit → filename DB berubah + PDF lama terhapus, gagal INSERT → file final terhapus
- [x] 5. Selesai: update `general-flow.md` + `documents/lampiran.md` (kondisi baru, `last_verified`), ADR-0001..0005 → `accepted`, tutup worklog ini

## Open items

- [x] Nama final bentrok saat double click (detik sama) → diputuskan: tambah guid 8 hex (ADR-0001). Kolom `filename` tanpa batas panjang.

## Isu terpisah (di luar scope, sudah ada di kode sekarang)

- Double click Simpan bisa membuat 2 Lampiran untuk ApiId sama: `Insert_DocumentAttachment` = cek lalu INSERT tanpa lock; DB hanya punya PK `da_id`, TIDAK ada unique di `api_id` (dicek 2026-12-10). Opsi nanti: unique index `api_id` (CONCURRENTLY, cek duplikat dulu) + tangani error 23505, atau `pg_advisory_xact_lock(api_id)`. → diperbaiki 18d3af01 (`DocumentCreateLock`, ADR-0007).
- [ ] (masih terbuka setelah selesai) Volume `Generated/` dipakai bersama antar replika API? (cek config deployment)
- [ ] File final yatim bila aplikasi mati di antara COPY dan COMMIT — tidak ikut cleanup (hanya `Temp/`); terima atau buat pembersihan terpisah nanti
- [ ] Temuan keamanan di luar scope: path traversal `ProposeAydaController.Download` (`request.path` digabung tanpa validasi) → buat GitHub Issue untuk tim
