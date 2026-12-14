---
project: SKYAYDA
work: MRPK preview cache + generate sebelum transaction
status: done (2026-12-11)
started: 2026-12-11
branch: feature/mrpk-preview-cache (dari experiment) → PR #238 ke experiment (commit 36f7a65d)
decisions: ADR-0001..0005 (pola Lampiran), ADR-0006 (nomor surat MRPK, accepted)
tags: [skyayda, worklog, mrpk]
---

# Worklog — MRPK preview cache

Desain & alasan: [[projects/skyayda/decisions/_index|decisions]] · Flow: [[projects/skyayda/generate-document/general-flow|general-flow]] · Spesifik: [[projects/skyayda/generate-document/documents/mrpk|mrpk]]

Aturan kerja: edit 1 file dulu → review user → lanjut.

## Langkah implementasi

- [x] 0. Branch `feature/mrpk-preview-cache` dari `experiment`
- [x] 1. `DTOs/GenerateDocumentDTO/MRPKDocumentDTO.cs`: Header (23 tag) / Credits (t1) / Collaterals (t2); nama property = tag template (termasuk `CostNBenefitsAnlys`, `TypeNLocation`, `Recomendation`); `CreateDate` = tanggal WIB tanpa jam
- [x] 2. `ProposeAydaRepository` + `IProposeAydaRepository`: `Reserve_DocNo` (`UPDATE ... RETURNING last_seq`, atomic)
- [x] 3. `ProposeAydaServices`: `Format_DocNo(param, seq, dt)`; `Generate_DocNo` jadi 1 baris, isi & padding dipindah apa adanya (InternalMemo tidak berubah)
- [x] 4. `MRPKFileServices` + `IMRPKFileService` + `MRPKController` (compile bersama), build OK:
  - builder + 1 generator; hapus `GenerateAsync`, `GeneratePreviewAsync`, `DeleteDocument` (hanya dipakai `MRPKController`)
  - Create: validasi → `Reserve_DocNo` → builder → cache/generate → tulis PDF final `MRPK_{ApiId}_{ts}_{guid8}.pdf` → TX (hapus row lama bila ada + INSERT) → commit → hapus PDF lama
  - Edit: `create_date` dari DB by `DmId` (tidak ada → 400), `letterNo` kosong → 400, PDF lama dihapus setelah commit
  - gagal TX → rollback + hapus PDF final
  - Constructor `MRPKController` dibiarkan (5 dependency kini tidak terpakai)
- [x] 5. Uji manual oleh user; merge PR #238
- [x] 6. Selesai: `documents/mrpk.md`, tabel Status `general-flow.md`, ADR-0006 → `accepted`, worklog diarsip

## Bug yang ikut ditutup

- [x] Nomor surat kembar saat 2 Create bersamaan (`Get_MasterDocument` tanpa lock)
- [x] Create menghapus PDF lama di dalam TX sebelum commit (rollback = PDF hilang)
- [x] Edit tanpa kompensasi: convert gagal → `filename` menunjuk PDF yang tidak ada
- [x] Edit sukses meninggalkan PDF lama yatim di `Generated/MRPK/`
- [x] Preview gagal convert meninggalkan `.docx` yatim di `Generated/Temp/`
- [x] Preview & Simpan pakai 2 generator berbeda (`create_date` beda saat Edit)

## Perlu di-fix nanti (di luar scope, sudah ada di kode sekarang)

#3, #4, #7 selesai di 18d3af01 ([[projects/skyayda/worklog/archive/2026-12-mrpk-open-items|worklog open items]]). Sisa: #2 → #1 (perlu unique constraint), #5 (paket tanggal semua dokumen), #8 dibiarkan sampai berdampak. #6 selesai di 777b273a (migrasi InternalMemo).

- [ ] 1. Create mengabaikan `letterNo` dari payload (beda dengan Edit). Bila ingin pakai payload → wajib pencegah nomor kembar (unique constraint `letter_no` + tangani 23505), karena `GenerateDocNo` hanya perkiraan: 2 user yang buka form bersamaan melihat nomor sama.
- [ ] 2. Nomor kembar via Edit / ketikan user: tidak ada unique constraint `letter_no`.
- [x] 3. Double click Create untuk ApiId sama: cek lalu INSERT tanpa lock (sama seperti isu Lampiran). → 18d3af01 `DocumentCreateLock` (ADR-0007), MRPK + Lampiran
- [x] 4. Tanggal dari FE dikirim UTC dengan jam (`toISOString`): input 00:00–07:00 WIB tercetak mundur 1 hari (`doc_date`, `debtor_from`, `due_date`). Fix di FE (kirim tanggal saja) atau API (konversi WIB). → 18d3af01 `ToWib` di builder MRPK (dokumen lain belum)
- [ ] 5. `{{MMyy}}` nomor surat pakai UTC (`Get_DocNo`, `Generate_DocNo`, semua dokumen): tgl 1 jam 00:00–07:00 WIB dapat bulan sebelumnya.
- [x] 6. InternalMemo: pola nomor surat sama (race) → perbaiki saat migrasi InternalMemo (`Reserve_DocNo` sudah tersedia). → 777b273a PR #241
- [x] 7. `Get_DataCredit` / `Get_DataCollateral` tanpa `ORDER BY` (urutan baris di GetFull tidak dijamin). → 18d3af01 `ORDER BY` id
- [ ] 8. `DocumentGenerator.ReplaceSimplePlaceholders`: format decimal `"#.##0,00"` beda dengan tabel `"#,##0.00"`; belum berdampak ke MRPK.
