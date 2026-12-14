---
project: SKYAYDA
topic: generate-document/internal-memo
last_verified: 2026-12-14 (api 777b273a PR #241)
migration: selesai (ADR-0001..0007)
tags: [skyayda, generate-document, internal-memo]
---

# Internal Memo

Pola umum & invariant: [[projects/skyayda/generate-document/general-flow|general-flow]]. Halaman ini hanya hal spesifik Internal Memo.

## Aturan bisnis

- 1 ApiId = 1 Internal Memo (kunci cache = ApiId). API menolak Create bila sudah ada ("Document telah tersedia"); Create diantrekan per ApiId → double click: klik pertama menang (ADR-0007).
- `header.dimId = 0` → Create; `> 0` → Edit (Preview dari form Edit memakai endpoint Preview yang sama).
- Nomor surat (`letter_number`) tidak dikunci, sama dengan MRPK:
  - Form diisi awal dengan perkiraan `last_seq + 1` dari `master_document` row `Internal Memo` (format `{{last_seq}}/MI/SME-R/SND/YK-2/{{MMyy}}`, 3 digit).
  - Create: nomor payload DIABAIKAN, nomor final direservasi atomic (ADR-0006). Nomor boleh loncat bila generate/TX gagal.
  - Edit: nomor payload dipakai apa adanya (wajib tidak kosong).
- Bagian "Perincian Pengeluaran UM Recon untuk AYDA {reg_no}" diulang per `reg_no` (agunan) milik ApiId di `ayda_propose_details`; isi tabel = SEMUA baris `expense`, sama di setiap `reg_no` (perilaku lama dipertahankan, lihat open items).
- Pembentukan AYDA: dikelompokkan per `certificate`, lalu per `collateral` (sub judul "a.", "b."), isi tabel jurnal per kelompok.

## Endpoint & kode

| Aksi | Endpoint | Kode |
|---|---|---|
| Preview | `POST /InternalMemo/Preview` | `InternalMemoController.Preview` → `InternalMemoServices.PreviewDocument` |
| Simpan | `POST /InternalMemo` | `InternalMemoController.Post` → `CreateDocument` |
| Edit | `PATCH /InternalMemo` | `InternalMemoController.Patch` → `UpdateDocument` |
| Form Edit | `GET /InternalMemo/{id}` | `GetFull_InternalMemo` (detail `ORDER BY order_no`) |
| View | list dokumen ApiId | baca file dari kolom `filename` |

- Template: `Templates/InternalMemo/InternalMemo.docx` (OpenXML, fungsi `Replace*` khusus memo; bukan `DocumentGenerator`) → `.docx` sementara → ConverterPDF. `InternalMemo - Copy.docx` tidak dipakai kode.
- DTO: `DTOs/GenerateDocumentDTO/InternalMemoDocumentDTO.cs`. Generator: `GenerateInternalMemoDocxAsync` (satu-satunya).
- `reg_no`: `InternalMemoFileRepository.Get_RegNos` (`ORDER BY apd_id`), dibaca dengan koneksi singkat sebelum generate.
- Nomor: `Reserve_DocNo("Internal Memo")` + `ProposeAydaServices.Format_DocNo`. Lock Create: `DocumentCreateLock` (statement pertama TX Insert).
- Cache: `Generated/Temp/InternalMemo/{ApiId}_{hash}.pdf`. Final: `Generated/InternalMemo/Memo_Internal_{ApiId}_{yyyyMMddHHmmss}_{guid8}.pdf`.
- Pemakai lain tabel memo: list dokumen per ApiId (`ProposeAydaRepository`, kolom `filename`) dan ORS42 (`LEFT JOIN document_internal_memo` + `internal_memo_data_formation` by `api_id`) → memo ganda per ApiId ikut merusak ORS42.

## Isi DTO (data yang dicetak)

| Kelompok | Field | Sumber |
|---|---|---|
| Header | MemoTo, MemoCc, MemoFrom, LetterNumber, MemoDate, MemoSubject, DebtorName | payload; `LetterNumber` Create = reservasi |
| RegNos | judul tabel pengeluaran | DB `ayda_propose_details` by ApiId |
| Chronologies | teks kronologi | payload, urut `orderNo` |
| Expenses | TrxDate, UsedUmRecon, SerialNumber, Amount | payload, urut `orderNo` |
| Formations | Certificate, Collateral, RekGl, Narration, SerialNumber, Debet, Credit | payload, urut `orderNo`; Debet/Credit null → 0 |
| AttachmentDescriptions | deskripsi lampiran | payload, urut `orderNo` |

Tidak masuk DTO (tidak dicetak): `dimId`, `apiId`, `imdfDesc`, `expense.collateral`, `expense.accountNo`, `attachment.attachment`, `orderNo`, audit fields → hash hanya berubah bila isi PDF berubah.

## Keputusan khusus Internal Memo

- Detail diurutkan `orderNo` di builder = urutan cetak lama (query generate dulu `ORDER BY order_no`).
- Tanggal (`memoDate`, `trxDate`) dikirim FE `yyyy-MM-dd` tanpa jam → tidak bergeser, tanpa `ToWib`. Format `dd MMMM yyyy` id-ID; angka pengeluaran `N0`, jurnal `N2`; `rek_gl` kosong → "N/A".
- Validasi di service: `header`, `attachment`, `chronology`, `expense`, `formation` wajib (list boleh kosong); Edit: `LetterNumber` wajib, `dimId` harus ada.
- `{{MMyy}}` nomor surat tetap UTC (sama dengan `GenerateDocNo`).
- Tidak ada tanggal sistem yang dicetak (`{{memo_date}}` dari form) → ADR-0003 tidak berlaku; sidik jari Preview = Simpan tidak bergantung hari.
- ID dokumen (`dim_id`) dari sequence sendiri → bisa sama dengan ID Lampiran/MRPK; unik hanya pasangan jenis + id (FE).

## Riwayat masalah (sudah diperbaiki, PR #241)

- Nomor surat kembar saat 2 Create bersamaan (`Get_MasterDocument` tanpa lock) → reservasi atomic (ADR-0006).
- Generate/convert di controller setelah commit tanpa cek status → data tersimpan, `filename` menunjuk PDF yang tidak ada → PDF dibuat sebelum TX (ADR-0001).
- Double click Simpan → 2 memo untuk ApiId sama → `DocumentCreateLock` (ADR-0007). Tidak ada unique index `api_id` (dicek 2026-12-14).
- Edit meninggalkan PDF lama (yatim) → dihapus setelah commit (ADR-0004).
- Preview tanpa bagian "Perincian Pengeluaran" (`reg_no` di-set kosong) → Preview ≠ final → satu generator, `reg_no` dari DB.
- Urutan `reg_no` dan detail form Edit tidak dijamin (tanpa `ORDER BY`) → `ORDER BY apd_id` / `order_no`.

Open items (di luar scope): arsip worklog [[projects/skyayda/worklog/archive/2026-12-internal-memo-preview-cache|Internal Memo]].
