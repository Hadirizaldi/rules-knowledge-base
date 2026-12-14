---
project: SKYAYDA
work: InternalMemo preview cache + generate sebelum transaction
status: done (2026-12-14)
started: 2026-12-14
branch: feature/internal-memo-preview-cache (dari experiment = dev_2b) → PR #241 (commit 777b273a)
decisions: ADR-0001..0005 (pola Lampiran), ADR-0006 (reservasi nomor), ADR-0007 (lock Create per ApiId); tanpa ADR baru
tags: [skyayda, worklog, internal-memo]
---

# Worklog — InternalMemo preview cache

Desain & alasan: [[projects/skyayda/decisions/_index|decisions]] · Flow: [[projects/skyayda/generate-document/general-flow|general-flow]] · Spesifik: [[projects/skyayda/generate-document/documents/internal-memo|internal-memo]]

Aturan kerja: edit 1 file dulu → review user → lanjut.

## Keputusan (ACC 2026-12-14)

1. Pola cache sama dengan Lampiran/MRPK: `InternalMemoDocumentDTO` + 1 generator untuk Preview & Simpan; PDF final ditulis sebelum TX; TX gagal → rollback + hapus file.
2. Isi template tetap lewat fungsi `Replace*` yang ada (tabel memo butuh logika khusus); tampilan tidak berubah.
3. Nomor: Create → `Reserve_DocNo("Internal Memo")` sebelum generate, `LetterNumber` payload diabaikan; Edit → `LetterNumber` dari payload. Nomor boleh loncat.
4. TX Insert diawali `DocumentCreateLock`; Create kedua untuk ApiId sama ditolak cek bawaan ("Document telah tersedia").
5. Preview mengambil `reg_no` dari DB (sama dengan final) → Preview = final. Cetak final tidak berubah (tabel pengeluaran tetap dicetak sama di setiap `reg_no`).
6. Query `reg_no` → `ORDER BY apd_id`; 4 query `Get_Data*` (form Edit) → `ORDER BY order_no`.
7. Nama file final `Memo_Internal_{ApiId}_{ts}_{guid8}.pdf`; Edit = nama baru, PDF lama dihapus setelah commit.
8. Tanggal & format angka tidak diubah (payload `yyyy-MM-dd` tanpa jam → tanpa `ToWib`).
9. Controller tipis; nama file Preview `Memo_Internal_PREVIEW_{ApiId}_{ts}.pdf` tetap.
10. Hapus `GenerateMemoAsync`, `GeneratePreviewAsync`, `GetDocumentDataAsync` + class `DocumentGenerationDataDTO`, `MemoDetails`, `ChronologyItem`, `ExpenseItem`, `AttachmentItem`, `FormationItem`, dan kode lama ber-comment di controller. Dicek: hanya dipakai file InternalMemo; endpoint tidak berubah; `ProposeAydaRepository` (list dokumen) & `ORS42Repository` (join) hanya baca kolom `filename`/`api_id`.

## Langkah implementasi

- [x] 0. Branch `feature/internal-memo-preview-cache` dari `experiment` (= `dev_2b`)
- [x] 1. `DTOs/GenerateDocumentDTO/InternalMemoDocumentDTO.cs`: Header (7 tag), RegNos, Chronology, Expenses, Formation, Attachments — hanya field yang dicetak
- [x] 2. `InternalMemoFileRepository` + `IInternalMemoFileRepository`: `Get_RegNos(apiId)` `ORDER BY apd_id`; `ORDER BY order_no` di 4 `Get_Data*`; hapus `GetDocumentDataAsync`
- [x] 3. `InternalMemoServices` + `IInternalMemoService` + `InternalMemoController` (compile bersama), build OK:
  - builder (payload + `reg_no` DB) + 1 generator; fungsi `Replace*` menerima DTO
  - Preview: builder → cache → byte PDF
  - Create: validasi → baca `reg_no` → `Reserve_DocNo` → builder → cache → tulis PDF final → TX (lock + INSERT header & 4 detail) → commit
  - Edit: `LetterNumber` kosong → 400; `filename` lama dari DB by `DimId` (tidak ada → 400) → builder → cache → PDF final → TX UPDATE → commit → hapus PDF lama
  - gagal TX → rollback + hapus PDF final
  - hapus kode lama (keputusan 10)
- [x] 4. Uji manual oleh user (Preview = final, Create, Edit, double click)
- [x] 5. Selesai: `documents/internal-memo.md`, tabel Status `general-flow.md`, worklog diarsip

## Bug yang ikut ditutup

- [x] Nomor surat kembar saat 2 Create bersamaan (`Get_MasterDocument` tanpa lock) — open item MRPK #6
- [x] Generate/convert setelah commit tanpa cek status → data tersimpan, `filename` menunjuk PDF yang tidak ada
- [x] Double click Create → 2 memo per ApiId (ikut merusak join ORS42)
- [x] Edit meninggalkan PDF lama yatim di `Generated/InternalMemo/`
- [x] Preview tanpa bagian "Perincian Pengeluaran UM Recon" (`reg_no` kosong) → beda dengan final
- [x] Urutan `reg_no` & data form Edit tidak dijamin (tanpa `ORDER BY`)

## Perlu di-fix nanti (di luar scope)

- [ ] 1. Pemilahan pengeluaran per agunan: sekarang semua baris `expense` dicetak sama di setiap `reg_no`; `expense.collateral` disimpan tapi tidak dipakai. Perlu konfirmasi bisnis/FE.
- [ ] 2. Template `InternalMemo.docx`: hardcode "BRI VA 2611921090752492", "AYDA No. 139021 Cabang Solo Slamet Riyadi (752)", nama penandatangan; `imdfDesc` tidak dicetak; `InternalMemo - Copy.docx` berbeda & tidak dipakai. Ditunda user.
- [ ] 3. Tidak ada unique constraint `letter_number` (sama dengan MRPK #2).
