---
project: SKYAYDA
work: GEFU (approval terakhir propose) dibuat sebelum transaction
status: done
started: 2026-12-14
branch: feature/gefu-generate-before-tx (dari experiment = dev_2b)
decisions: ADR-0001 (generate sebelum TX), ADR-0009 (UPDATE bersyarat); tanpa ADR baru
tags: [skyayda, worklog, gefu, propose-ayda]
---

# Worklog — GEFU sebelum transaction

Flow: [[projects/skyayda/generate-document/general-flow|generate-document]] · [[projects/skyayda/propose-ayda/general-flow|propose-ayda]] · [[projects/skyayda/decisions/_index|decisions]]

Aturan kerja: edit 1 file dulu → review user → lanjut.

## Alur baru `ApprovalAydaPropose`

```
Sebelum TX (koneksi singkat):
  1. Baca daftar approval → level aktif pertama
       tidak ada → 400 "Approval sudah selesai"; user ≠ role → 400 (seperti sekarang)
  2. Approver terakhir = Approve DAN tidak ada level aktif lain
  3. Comgen: REJECT (Reject) / APPROVE + DELIMITER_GEFU (approver terakhir)
  4. Approver terakhir: data jurnal → .txt → convert → PDF final → hapus .txt; gagal → return, belum ada perubahan data
TX (query saja):
  5. UPDATE approval ... AND is_approved = false → 0 baris = 400 "Approval sudah diproses"
  6. Reject: status REJECT | approver terakhir: INSERT journal GEFU + status APPROVE
  7. Commit; gagal / 0 baris → rollback + hapus PDF GEFU
```

## Keputusan (ACC 2026-12-14)

1. GEFU dibuat sebelum TX; TX hanya query; TX gagal → hapus PDF (ADR-0001).
2. Comgen dibaca sebelum TX (invariant 6 propose-ayda).
3. Double click: UPDATE approval bersyarat `is_approved = false`; 0 baris = ditolak (pola ADR-0009).
4. "Approver terakhir" ditentukan sebelum TX (dulu dihitung ulang di dalam TX); aman karena #3.
5. Nama PDF `GEFU_{ApiId}_{yyyyMMddHHmmss}_{guid8}.pdf` (2 klik di detik sama tidak menimpa / menghapus file pemenang); cek "File already exists" dihapus.
6. Klik saat semua level selesai → 400 "Approval sudah selesai" (dulu NRE → 500).
7. Aturan approval chain TIDAK diubah (tanpa cek status; Reject tidak menghentikan rantai) — akan dirombak; dicatat di known issues propose-ayda.
8. Isi baris data GEFU & data journal tidak diubah (format, query, jumlah baris).
9. Kode tetap di `ProposeAydaServices`, dipecah ke method private (persiapan, generate GEFU, TX).
10. Dokumentasi: `generate-document/documents/gefu.md` (baru), baris GEFU di Status `general-flow.md`, known issues `propose-ayda/general-flow.md`; tanpa ADR baru.
11. Header GEFU = tanggal approval terakhir WIB (UTC + 7 jam, konstanta) `yyyyMMdd`, dibuat di kode (dulu `CreateDate` tidak di-SELECT → `00010101`).
12. ~~Method repository baru khusus propose~~ → diganti #13 (ACC 2026-12-14).
13. `Approval_AydaProposeApproval` dipakai bersama propose & AydaMaintenance, diubah (bukan method baru):
    - signature `(param, string approvalDocType, IDbTransaction transaction)` — parameter wajib, pemanggil yang lupa = compile error;
    - `WHERE ... AND approval_doc_type = @approvalDocType AND is_approved IS NOT TRUE` (INSERT approval tidak mengisi `is_approved` → bisa NULL; `IS NOT TRUE` cocok false & NULL, sama dengan C# yang membaca NULL = false);
    - 0 baris → `(false, "Approval has already been processed")`;
    - temuan: UPDATE lama tanpa `approval_doc_type` → ApiId propose = ImamId maintenance (angka sama) saling meng-approve level yang sama;
    - AydaMaintenance: kirim `"ayda maintenance"`, gagal → rollback + return (controller → 400). Alur maintenance lain tidak diubah.

## Langkah implementasi

- [x] 0. Branch `feature/gefu-generate-before-tx` dari `experiment` (= `dev_2b`)
- [x] 1. `ProposeAydaRepository` + `IProposeAydaRepository`: `Approval_AydaProposeApproval` sesuai #13; `AydaMaintenanceServices` kirim `"ayda maintenance"` + tangani gagal
- [x] 2. `ProposeAydaServices`: `ApprovalAydaPropose` sesuai alur baru; `GenerateAndSaveGefuFile` → private, header WIB, tanpa akses DB; build OK
- [x] 3. Uji manual oleh user: approve level tengah, Reject, approver terakhir (GEFU + status APPROVE), double click approver terakhir (1 GEFU, 1 set journal), klik setelah selesai (400), header file = tanggal hari ini WIB
- [x] 4. Selesai: dokumentasi (#10), worklog diarsip

## Bug yang ikut ditutup

- [x] Tulis file + HTTP converter di dalam TX (TX-HOLD)
- [x] TX gagal setelah convert → PDF GEFU yatim; convert gagal → `.txt` yatim
- [x] Comgen dibaca di dalam TX
- [x] Double click approver terakhir → journal GEFU ganda + 2 PDF
- [x] Approval setelah semua level selesai → 500 (NRE)
- [x] Header GEFU `00010101`
- [x] UPDATE approval tanpa `approval_doc_type`: propose & maintenance dengan id sama saling meng-approve (propose + maintenance)
- [x] Double click approval maintenance memproses level yang sama 2x

## Perlu di-fix nanti (di luar scope)

- [ ] 1. Reject tidak menghentikan rantai: level berikutnya masih bisa Approve → APPROVE + GEFU untuk pengajuan yang di-reject; Approval tidak cek status propose (belum `ProposeStatusPolicy`). Masuk perombakan approval chain.
- [ ] 2. Jumlah baris journal = pengeluaran × agunan Lampiran (2 LEFT JOIN tanpa relasi).
- [ ] 3. `txn_date` / `value_date` di `document_journal_gefu` diisi `''`, padahal di file berisi tanggal Lampiran (2 query terpisah untuk file & DB).
- [ ] 4. List dokumen (monitoring) menampilkan 1 baris "GEFU" per baris journal, bukan per file.
- [ ] 5. `ProposeAydaServices` 14 dependency → GEFU layak dipisah ke class sendiri.
- [ ] 6. Spesifikasi header GEFU dari sistem penerima belum dikonfirmasi (#11 = asumsi tanggal file).
- [ ] 7. AydaMaintenance Approval: GEFU + file di dalam TX, `currData` null → 500, `return` tanpa rollback eksplisit saat Lampiran tidak ada (di-rollback oleh `using`). Saat migrasi AydaMaintenance.
