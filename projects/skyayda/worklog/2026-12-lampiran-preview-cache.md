---
project: SKYAYDA
work: Lampiran preview cache + generate sebelum transaction
status: in-progress (desain selesai, implementasi belum mulai)
started: 2026-12-10
branch: experiment (branch diurus user)
decisions: ADR-0001..0005
tags: [skyayda, worklog, lampiran]
---

# Worklog — Lampiran preview cache

Desain & alasan: [[projects/skyayda/decisions/_index|decisions]] · Flow: [[projects/skyayda/generate-document/general-flow|general-flow]] · Spesifik: [[projects/skyayda/generate-document/documents/lampiran|lampiran]]

Aturan kerja: edit 1 file dulu → review user → lanjut.

## Langkah implementasi

- [ ] 1. `Helper/GenerateDocument/DocumentFingerprint.cs` (generik) + `LampiranDocModel.cs` (class + `init`) — belum dipakai siapa pun, tanpa perubahan perilaku
- [ ] 2. `Helper/GenerateDocument/DocumentPreviewCache.cs` (generik) — path `{ApiId}_{hash}`, cek/touch, atomic write (tmp `_{guid}` + rename), hapus `{ApiId}_*` lain, cleanup 1x/jam (`Interlocked`)
- [ ] 3. `Services/Ext/GenerateDocument/AttachmentFileServices.cs` — builder, 1 generator berbasis model (versi Simpan), Create/Update alur baru (copy sebelum TX, nama final `Lampiran_{ApiId}_{ts}_{guid8}.pdf`)
- [ ] 4. `Controllers/ext/GenerateDocument/AttachmentController.cs` + `Interfaces/Ext/Services/IAttachmentFileService.cs` — Preview alur baru
- [ ] 5. Selesai: update `general-flow.md` + `documents/lampiran.md` (kondisi baru, `last_verified`), ADR-0001..0005 → `accepted`, tutup worklog ini

## Open items

- [x] Nama final bentrok saat double click (detik sama) → diputuskan: tambah guid 8 hex (ADR-0001). Kolom `filename` tanpa batas panjang.

## Isu terpisah (di luar scope, sudah ada di kode sekarang)

- Double click Simpan bisa membuat 2 Lampiran untuk ApiId sama: `Insert_DocumentAttachment` = cek lalu INSERT tanpa lock; DB hanya punya PK `da_id`, TIDAK ada unique di `api_id` (dicek 2026-12-10). Opsi nanti: unique index `api_id` (CONCURRENTLY, cek duplikat dulu) + tangani error 23505, atau `pg_advisory_xact_lock(api_id)`.
- [ ] Volume `Generated/` dipakai bersama antar replika API? (cek config deployment)
- [ ] File final yatim bila aplikasi mati di antara COPY dan COMMIT — tidak ikut cleanup (hanya `Temp/`); terima atau buat pembersihan terpisah nanti
- [ ] Temuan keamanan di luar scope: path traversal `ProposeAydaController.Download` (`request.path` digabung tanpa validasi) → buat GitHub Issue untuk tim
