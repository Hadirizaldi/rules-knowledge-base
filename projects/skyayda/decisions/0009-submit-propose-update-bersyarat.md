---
date: 2026-12-14
decision: Submit propose memakai UPDATE bersyarat `sts_approval < SUBMIT`; config status dibaca sebelum TX; jalur aksi memakai query status ringan; sisa GEFU di Submit dihapus
status: accepted
superseded-partially-by: ADR-0010 (`< SUBMIT` → `ANY(SubmittableStatuses)`; cek status pindah ke service)
area: propose-ayda
tags: [skyayda, adr, propose-ayda, submit, race-condition]
---

## Context
- Submit = cek status di controller (koneksi terpisah) lalu `UPDATE ayda_propose_info` tanpa syarat status + soft-delete approval lama + insert approval baru. Double click / 2 user bersamaan: keduanya lolos cek → approval aktif bisa tercatat ganda.
- Status (`var_comgen_detail`, `PROPOSED_STATUS_%`): REJECT=0, DRAFT=1, SUBMIT=2, APPROVE=3, COMPLETED=4. Boleh submit: DRAFT dan REJECT (submit ulang setelah reject) — sama dengan cek controller (`> 1` ditolak).
- Submit masih menjalankan sisa GEFU (comgen `DELIMITER_GEFU` + query journal) yang hasilnya tidak dipakai — GEFU sudah dibuat di tahap Approval. `DELIMITER_GEFU` tidak ada → Submit gagal tanpa alasan.
- Comgen `PROPOSED_STATUS_SUBMIT` dibaca di dalam TX; bila tidak ada → rollback lalu throw → catch rollback lagi (Npgsql throw pada TX yang sudah selesai) → error asli tertutup. `int.Parse` throw bila nilai bukan angka.
- Submit/Approval/Send2Ayda cek status lewat `GetAydaPropos` (3 query: propose, approval list, 5 dokumen) padahal hanya butuh `stsApproval`/`isEnabled`.

## Decision
1. `Submit_AydaPropose`: `UPDATE ... WHERE api_id = @apiId AND sts_approval < @stsApproval` (`@stsApproval` = nilai SUBMIT, parameter yang sudah ada); 0 baris ter-update → rollback, "Data has been submitted". Pola sama dengan update bersyarat di AydaLunas.
2. Comgen `PROPOSED_STATUS_SUBMIT` dibaca SEBELUM TX dengan `int.TryParse`; tidak ada/bukan angka → 400 dengan pesan jelas, tanpa rollback.
3. Rollback hanya sekali (di catch atau saat 0 baris).
4. Sisa GEFU di Submit dihapus.
5. Jalur aksi memakai `GetAydaProposeStatus` (1 query: `stsApproval`, `isEnabled`); `GetAydaPropos` dihapus (tidak ada pemanggil lagi). Cek di controller tetap sebagai fast path.

## Consequences
### Positive
- Double submit tidak menghasilkan approval ganda; tanpa perubahan skema/lock; perubahan minimal (memakai nilai SUBMIT yang sudah dibaca).
- Submit tidak lagi bergantung pada `DELIMITER_GEFU`.
- Error konfigurasi status terbaca jelas.
- Submit/Approval/Send2Ayda: 3 query cek → 1.
### Negative
- Aturan boleh-submit = `sts_approval < SUBMIT`, sama dengan cek controller (`> 1`): bergantung urutan nilai status (REJECT=0, DRAFT=1 < SUBMIT=2). Bila ditambah status yang boleh submit dengan nilai > SUBMIT, atau status dinomori ulang → ganti ke daftar status eksplisit (rencana: `ProposeStatusPolicy`, lihat worklog).
- Request kedua pada double click mendapat 400, bukan sukses.
- Rantai approver (`GetApprovalLevels`, query ke SkyCore) tetap dihitung oleh request kedua sebelum ditolak di UPDATE.

## Alternatives Considered
1. **Daftar status eksplisit dari comgen (DRAFT/REJECT dibaca, `ANY(@statuses)`)** — ditolak untuk fix ini: +2 setting wajib, method baru, helper — tanpa manfaat saat ini (YAGNI). Dikerjakan nanti lewat `ProposeStatusPolicy` (Domain) yang memusatkan semua aturan status propose.
2. **Advisory lock per ApiId (seperti ADR-0007)** — ditolak: row sudah ada, UPDATE bersyarat cukup dan lebih sederhana.
3. **`SELECT ... FOR UPDATE` lalu cek status** — ditolak: 2 statement untuk hal yang bisa dilakukan 1 UPDATE.

## Related
- [[projects/skyayda/decisions/0008-cci-lookup-terpisah-jalur-baca|ADR-0008]] (pemisahan jalur baca vs aksi)
- [[projects/skyayda/worklog/archive/2026-12-propose-submit-fix|Worklog (arsip)]] · [[projects/skyayda/propose-ayda/general-flow|Flow Propose AYDA]]
