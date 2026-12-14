---
project: SKYAYDA
topic: generate-document/lampiran
last_verified: 2026-12-11 (api 18d3af01 lock Create; b82bce58 feature/lampiran-preview-cache)
migration: selesai (ADR-0001..0005, 0007)
tags: [skyayda, generate-document, lampiran]
---

# Lampiran (Attachment)

Pola umum & invariant: [[projects/skyayda/generate-document/general-flow|general-flow]]. Halaman ini hanya hal spesifik Lampiran.

## Aturan bisnis

- 1 item `DataVoluntary` = 1 aset. 1 aset = 1 voluntary = 1 expense (1:1). Saat ini 1 dokumen = 1 aset.
- 1 baris `DataExpenses` memuat SEMUA jenis biaya untuk 1 aset (bukan 1 biaya).
- Preview & Simpan sejajar: user bisa Simpan tanpa Preview. Payload keduanya sama.
- `Header.DaId = 0` → dokumen baru; `> 0` → Edit (dikirim juga ke Preview).
- Dokumen hampir pasti dibuka setelah disimpan.
- 1 ApiId = 1 Lampiran (kunci cache = ApiId). Create untuk ApiId yang sudah ada ditolak ("Document already exists"); Create diantrekan per ApiId → double click: klik pertama menang (ADR-0007).

## Endpoint & kode

| Aksi | Endpoint | Kode |
|---|---|---|
| Preview | `POST /Attachment/Preview` | `AttachmentController.Preview` → `AttachmentFileServices.PreviewDocument` |
| Simpan | `POST /Attachment` | `AttachmentController.Post` → `CreateDocument` |
| Edit | `PATCH /Attachment` | `AttachmentController.Patch` → `UpdateDocument` |
| View | `POST /ProposeAyda/Download` | `ProposeAydaController.Download` (baca file dari kolom `filename`) |

- Template: `Templates/Lampiran/Attachment_{Lelang|Sukarela}.xlsx`; `templateName` dari DB (`GetAydaProposeInfo(ApiId).aydatypedesc`, diambil di controller).
- DTO: `DTOs/GenerateDocumentDTO/LampiranDocumentDTO.cs`. Generator: `GenerateLampiranExcelAsync` (satu-satunya; versi Simpan).
- Cache: `Generated/Temp/Lampiran/{ApiId}_{hash}.pdf`. Final: `Generated/Lampiran/Lampiran_{ApiId}_{yyyyMMddHHmmss}_{guid8}.pdf`.

## Isi DTO (data yang dicetak)

| Kelompok | Field | Sumber |
|---|---|---|
| Header | Cif, CcCr, CustomerName, BranchCode, CcDb | payload |
| Template | TemplateName | DB |
| Voluntaries (blok 5 baris) | Certificate, Address, Ward, Subdistrict, City, Province | payload |
| Expenses Lelang | UmAuction, UmPaymentAuction, UmBphtb, UmBeaBuyer, UmNotarisFee (Amount+Sn), AydaBookValue | payload |
| Expenses Sukarela | UmAuction, UmPph, UmBphtb, UmNotarisFee, UmAdsFee (Amount+Sn), AydaBookValue | payload |
| Tanggal | DocumentDay, DocumentDate | baru: hari ini WIB; Edit: `CreateDate` DB + 7 jam |

Bentuk DTO mengikuti payload (Voluntaries & Expenses list terpisah, dipasangkan per index seperti kode lama). Field payload yang tidak dicetak (`DaId`, `OrderNo`, `CkpnValue`, `UmOthersFee*`, dll.) sengaja tidak masuk → hash tidak berubah bila isi PDF sama.

## Keputusan khusus Lampiran

- Versi acuan = **Simpan** (format angka preview `#,##0.00` dihapus; border blok aset melebar 1 baris setelah Province).
- Layout expense di baris pertama blok aset ke-i benar karena 1:1.
- Validasi payload di service: `Header`, `DataVoluntary`, `DataExpenses` wajib ada (dulu NullReference → 500).

## Riwayat masalah (sudah diperbaiki)

- Generate 2x (Preview lalu Simpan) untuk data sama → cache (ADR-0002).
- TX-HOLD: generate Excel + HTTP converter di dalam TX → generate & tulis sebelum TX (ADR-0001).
- Edit tidak menyimpan `filename` → View menampilkan PDF lama (repo UPDATE tanpa `filename`). Diperbaiki PR #235; data yang ter-Edit sebelum fix dibiarkan, terkoreksi saat di-Edit lagi.
- Edit meninggalkan PDF lama (yatim) → dihapus setelah commit (ADR-0004).
- Preview ≠ Simpan (dua fungsi Excel duplikat) → satu generator.
- (18d3af01) Double click Simpan → 2 Lampiran untuk ApiId sama (cek lalu INSERT tanpa lock) → `DocumentCreateLock` di awal TX Insert (ADR-0007).

Desain umum: ADR-0001 s/d 0005, 0007 di [[projects/skyayda/decisions/_index|decisions]].
