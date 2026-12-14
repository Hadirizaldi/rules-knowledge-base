---
project: SKYAYDA
topic: generate-document/mrpk
last_verified: 2026-12-11 (api 18d3af01 fix/mrpk-open-items; 36f7a65d PR #238)
migration: selesai (ADR-0001..0007)
tags: [skyayda, generate-document, mrpk]
---

# MRPK

Pola umum & invariant: [[projects/skyayda/generate-document/general-flow|general-flow]]. Halaman ini hanya hal spesifik MRPK.

## Aturan bisnis

- 1 ApiId = 1 MRPK (kunci cache = ApiId). FE memblokir Simpan baru bila MRPK sudah ada (harus Edit). API juga menolak ("Document telah tersedia"); Create diantrekan per ApiId → double click: klik pertama menang (ADR-0007).
- `Header.DmId = 0` → Create; `> 0` → Edit (dikirim juga ke Preview).
- Nomor surat (`letter_no`) tidak dikunci: user bebas mengubah, format bebas.
  - Form diisi awal dari `GET Propose/GenerateDocNo?documentType=MRPK` = perkiraan `last_seq + 1` (tidak memesan; 2 user yang membuka form bersamaan melihat nomor sama).
  - Create: nomor dari payload DIABAIKAN; nomor final direservasi atomic (ADR-0006). Nomor boleh loncat bila generate/TX gagal.
  - Edit: nomor dari payload dipakai apa adanya (wajib tidak kosong).
- Isi teks (riwayat kredit, permasalahan, dll.) berupa HTML dari editor FE → dirender oleh `DocumentGenerator` (HtmlToWord).

## Endpoint & kode

| Aksi | Endpoint | Kode |
|---|---|---|
| Preview | `POST /MRPK/Preview` | `MRPKController.Preview` → `MRPKFileServices.PreviewDocument` |
| Simpan | `POST /MRPK` | `MRPKController.Post` → `CreateDocument` |
| Edit | `PATCH /MRPK` | `MRPKController.Patch` → `UpdateDocument` |
| Perkiraan nomor | `GET /Propose/GenerateDocNo` | `ProposeAydaServices.Get_DocNo` |
| View | `POST /ProposeAyda/Download` | baca file dari kolom `filename` |

- Template: `Templates/MRPK/MRPK.docx` (OpenXML) → `.docx` sementara → ConverterPDF.
- DTO: `DTOs/GenerateDocumentDTO/MRPKDocumentDTO.cs`. Generator: `GenerateMRPKDocxAsync` (satu-satunya).
- Nomor: `ProposeAydaRepository.Reserve_DocNo` (`UPDATE ... RETURNING last_seq`) + `ProposeAydaServices.Format_DocNo`.
- Lock Create: `Helper/GenerateDocument/DocumentCreateLock` (statement pertama TX Insert).
- Cache: `Generated/Temp/MRPK/{ApiId}_{hash}.pdf`. Final: `Generated/MRPK/MRPK_{ApiId}_{yyyyMMddHHmmss}_{guid8}.pdf`.

## Isi DTO (data yang dicetak)

| Kelompok | Field | Sumber |
|---|---|---|
| Header | 21 field teks/tanggal (LetterNo s.d. Condition) | payload; `LetterNo` Create = reservasi |
| Tanggal dokumen | CreateDate (`{{create_date}}`, dicetak 2x) | Create: hari ini WIB; Edit: `create_date` DB + 7 jam; tanggal saja tanpa jam |
| Credits (`{{t1_*}}`) | Facility, Plafon, OutsPrincipal, OutsInterest, Overdue, Amount | payload |
| Collaterals (`{{t2_*}}`) | OrderNo, TypeNLocation, MvInternal, IntLiquidationVal, Apht, Remarks | payload |
| Total (`{{sum_*}}`) | dihitung generator dari list | — |

Tidak masuk DTO (tidak dicetak): `DmId`, `ApiId`, `BmwkLevel`, audit fields, `Filename`, `OrderNo` credit → hash hanya berubah bila isi PDF berubah.

## Keputusan khusus MRPK

- Tag diisi dari NAMA PROPERTY via snake_case `DocumentGenerator` (regex huruf kecil→besar): `CostNBenefitsAnlys` → `cost_nbenefits_anlys`, `TypeNLocation` → `type_nlocation`. Jangan ganti nama property walau salah eja (`Recomendation`, `Anlys`).
- Header dipisah dari list karena generator membaca SEMUA property tipe yang dikirim.
- `CreateDate` = tanggal saja, Kind seragam → sidik jari Preview = Simpan di hari yang sama; kasus normal Create (nomor perkiraan = reservasi) juga kena cache.
- Tanggal payload (`doc_date`, `debtor_from`, `due_date`): FE kirim UTC dengan jam (`...Z`, Newtonsoft → `Kind = Utc`). Dicetak +7 jam (WIB) HANYA bila `Kind = Utc` (`ToWib`); FE kirim tanggal saja nanti → tidak tergeser ganda. Nilai DB tetap apa adanya (`Npgsql.EnableLegacyTimestampBehavior`).
- `GetFull` (form Edit): credit/collateral `ORDER BY mdc_id` / `mdca_id` = urutan input = urutan di PDF.
- `{{MMyy}}` nomor surat tetap UTC (sama dengan `GenerateDocNo`).
- Validasi di service: `Header`, `collateral`, `credit` wajib; Edit: `LetterNo` wajib (kolom NOT NULL; dulu 500).

## Riwayat masalah (sudah diperbaiki; PR #238 kecuali ditandai)

- Nomor surat kembar saat 2 Create bersamaan (`SELECT last_seq` tanpa lock) → reservasi atomic (ADR-0006).
- Create menghapus PDF lama di dalam TX sebelum commit (rollback = PDF hilang) → hapus setelah commit.
- Edit tanpa kompensasi: convert gagal setelah commit → `filename` menunjuk PDF yang tidak ada → PDF dibuat sebelum TX (ADR-0001).
- Edit meninggalkan PDF lama (yatim) → dihapus setelah commit (ADR-0004).
- Preview gagal convert meninggalkan `.docx` yatim di `Temp/` → file sementara dikelola cache.
- Preview ≠ Simpan (dua generator; `create_date` Preview = hari ini saat Edit) → satu generator.
- (18d3af01) Double click Simpan → 2 MRPK untuk ApiId sama (cek lalu INSERT tanpa lock) → `DocumentCreateLock` (ADR-0007). "Create ulang" (hapus + buat baru) dihapus.
- (18d3af01) Tanggal input 00:00–07:00 WIB tercetak mundur 1 hari → `ToWib`.
- (18d3af01) Urutan baris credit/collateral di form Edit tidak dijamin (query tanpa `ORDER BY`) → `ORDER BY` id.

Open items (di luar scope): arsip worklog [[projects/skyayda/worklog/archive/2026-12-mrpk-preview-cache|MRPK]].
