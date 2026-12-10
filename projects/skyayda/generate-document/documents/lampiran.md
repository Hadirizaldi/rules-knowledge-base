---
project: SKYAYDA
topic: generate-document/lampiran
last_verified: 2026-12-10 (api 37ec86cc)
migration: belum (target: ADR-0001..0005)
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

## Endpoint & kode

| Aksi | Endpoint | Kode |
|---|---|---|
| Preview | `POST /Attachment/Preview` | `AttachmentController.Preview` → `AttachmentFileServices.PreviewExcelAsync` |
| Simpan | `POST /Attachment` | `AttachmentController.Post` → `CreateDocument` → `GenerateExcelFromTemplate` |
| Edit | `PATCH /Attachment` | `AttachmentController.Patch` → `UpdateDocument` |
| View | `POST /ProposeAyda/Download` | `ProposeAydaController.Download` (baca file) |

Template: `Templates/Lampiran/Attachment_{Lelang|Sukarela}.xlsx`; `templateName` dari DB (`GetAydaProposeInfo(ApiId).aydatypedesc`). Output: `Generated/Lampiran/Lampiran_{ApiId}_{yyyyMMddHHmmss}.pdf`.

## Isi model (data yang dicetak)

| Kelompok | Field | Sumber |
|---|---|---|
| Header | Cif, CcCr, CustomerName, BranchCode, CcDb | payload |
| Template | templateName | DB |
| Aset (blok 5 baris) | Certificate, Address, Ward, Subdistrict, City, Province | payload |
| Expense Lelang | UmAuction, UmPaymentAuction, UmBphtb, UmBeaBuyer, UmNotarisFee (Amount+Sn), AydaBookValue | payload |
| Expense Sukarela | UmAuction, UmPph, UmBphtb, UmNotarisFee, UmAdsFee (Amount+Sn), AydaBookValue | payload |
| Tanggal | create_day, create_date | saat ini `DateTime.Now`; target `CreateDate` WIB |

## Masalah saat ini

1. Generate 2x (Preview lalu Simpan) untuk data sama.
2. TX-HOLD: generate Excel + HTTP converter di dalam TX (`CreateDocument`, `UpdateDocument`).
3. Edit meninggalkan PDF lama (yatim).
4. Preview ≠ Simpan (dua fungsi Excel duplikat):

| Beda | Preview | Simpan (= acuan) |
|---|---|---|
| Format angka baris total | `#,##0.00` | tidak ada |
| Border blok aset | sampai baris Province | melebar 1 baris ke baris total (`rowCurr++` di Province) |

## Keputusan khusus Lampiran

- Versi acuan = **Simpan** sepenuhnya (format angka preview dihapus, border ikut Simpan) — PDF Simpan adalah dokumen resmi yang sudah diterima user.
- Layout expense di baris pertama blok aset ke-i benar karena 1:1.
- Desain umum: ADR-0001 s/d 0005 di [[projects/skyayda/decisions/_index|decisions]].
