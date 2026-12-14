---
project: SKYAYDA
topic: generate-document/gefu
last_verified: 2026-12-14 (api 4de5c6da PR #244)
migration: selesai — generate sebelum TX (ADR-0001), tanpa cache/Preview
tags: [skyayda, generate-document, gefu, propose-ayda]
---

# GEFU (journal approval propose)

Pola umum & invariant: [[projects/skyayda/generate-document/general-flow|general-flow]]. Halaman ini hanya hal spesifik GEFU.

## Aturan bisnis

- GEFU dibuat HANYA saat approver terakhir klik Approve (Approve pada satu-satunya level pending). Approve level tengah dan Reject tidak membuat file.
- 1 file per approval final; isi = data journal dari Lampiran ApiId. Tidak ada Preview/Edit → tanpa cache (ADR-0002 tidak berlaku).
- Aturan approval chain TIDAK diubah (Reject tidak menghentikan rantai) — lihat known issues [[projects/skyayda/propose-ayda/general-flow|propose-ayda]].

## Endpoint & kode

| Aksi | Endpoint | Kode |
|---|---|---|
| Approval | `POST /ProposeAyda/Approval` | `ProposeAydaServices.ApprovalAydaPropose` |
| View | list dokumen ApiId | baca file dari `document_journal_gefu` |

- Alur service: `PrepareApprovalAsync` (koneksi singkat: approval, comgen, data journal) → `CreateGefuPdfAsync` (approver terakhir) → `ApplyApprovalAsync` (TX query saja).
- Data: `JournalGefuRepository.GetJournalGefuFromAttachment` (file) dan `Insert_JournalGefuFromAttachment` (DB, di dalam TX).
- File: `WriteGefuTxtAsync` → `.txt` → ConverterPDF (`"GEFU"`) → `.txt` selalu dihapus. Final: `Generated/GEFU/GEFU_{ApiId}_{yyyyMMddHHmmss}_{guid8}.pdf`.
- Repository approval `Approval_AydaProposeApproval` dipakai bersama AydaMaintenance → parameter `approvalDocType` wajib.

## Format file

- Delimiter dari comgen `DELIMITER_GEFU` (saat ini `:`).
- Header `1{delim}{yyyyMMdd}` = tanggal approval final WIB (UTC + 7 jam, konstanta), dibuat di kode — tidak dari tabel.
- Baris data `2{delim}TypeTxn{delim}...{delim}TxnDesc` (19 kolom, urutan & format lama; amount `F0`).

## Keputusan khusus GEFU

- Approver terakhir ditentukan sebelum TX; aman karena UPDATE approval bersyarat `is_approved IS NOT TRUE` + `approval_doc_type` (0 baris → rollback, hapus PDF, 400 "Approval has already been processed").
- `is_approved` tidak diisi saat INSERT approval → bisa NULL → `IS NOT TRUE` (cocok false & NULL).
- Nama file + `guid8`: 2 klik di detik sama tidak menimpa / menghapus PDF milik pemenang; cek "File already exists" dihapus.
- Semua level selesai → 400 "Approval has been completed" (sebelum TX).
- Lampiran tanpa data journal → exception (dulu `First()` gagal).

## Riwayat masalah (sudah diperbaiki)

- Tulis file + HTTP converter di dalam TX (TX-HOLD) → GEFU dibuat sebelum TX.
- TX gagal setelah convert → PDF yatim; convert gagal → `.txt` yatim → hapus PDF saat gagal, `.txt` selalu dihapus.
- Comgen dibaca di dalam TX → dibaca sebelum TX.
- Double click approver terakhir → journal ganda + 2 PDF → UPDATE bersyarat.
- Approval setelah semua level selesai → 500 (NRE) → 400.
- Header `00010101` (`CreateDate` tidak di-SELECT) → tanggal approval WIB.
- UPDATE approval tanpa `approval_doc_type` → ApiId propose = ImamId maintenance saling meng-approve level yang sama → filter doc type.
- Double click approval AydaMaintenance memproses level sama 2x → UPDATE bersyarat (maintenance: gagal → rollback, 400).

Open items (di luar scope): arsip worklog [[projects/skyayda/worklog/archive/2026-12-gefu-generate-before-tx|GEFU]].
