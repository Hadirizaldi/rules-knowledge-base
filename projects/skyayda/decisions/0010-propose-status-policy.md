---
date: 2026-12-14
decision: Aturan status propose dipusatkan di ProposeStatusPolicy (Domain, murni); nilai status dari comgen dibangun oleh ProposeStatusProvider per request; Submit & Send2Ayda memakai policy di service + UPDATE bersyarat
status: accepted
implemented: 6a0a0203
area: propose-ayda
tags: [skyayda, adr, propose-ayda, status, policy]
supersedes-partially: ADR-0009 (aturan `sts_approval < SUBMIT` → daftar eksplisit)
---

## Context
- Aturan/nilai status propose tersebar: controller Submit (`> 1`), controller Send2Ayda (`== 4`), service Create (DRAFT), Submit (SUBMIT + SQL `< SUBMIT`), Approval (REJECT, APPROVE), Send2Ayda (COMPLETED) — masing-masing baca comgen sendiri.
- ADR-0009 memakai `sts_approval < SUBMIT` (bergantung urutan angka) dengan rencana diganti daftar eksplisit.
- Aturan bisnis (dikonfirmasi user 2026-12-14): Send2Ayda hanya untuk proposal yang sudah APPROVE. Kode hanya menolak COMPLETED → Draft/Submit bisa terkirim bila `isEnabled` cocok.
- Send2Ayda: UPDATE tanpa syarat status + `ApprovalPropose_InsertAyda` → double click bisa insert data AYDA ganda.
- Status (`var_comgen_detail`, `PROPOSED_STATUS_%`): REJECT=0, DRAFT=1, SUBMIT=2, APPROVE=3, COMPLETED=4.

## Decision
1. `Domain/Policies/Propose/ProposeStatusPolicy` — immutable, tanpa DB: nilai 5 status (wajib unik), `SubmittableStatuses` = {REJECT, DRAFT}, `CanSubmit`, `SendableStatuses` = {APPROVE}, `CanSend2Ayda`.
2. `IProposeStatusProvider` / `ProposeStatusProvider` (WebApi, scoped): baca semua `PROPOSED_STATUS_%` dalam 1 query (method repository baru; method comgen lama tidak diubah) memakai koneksi pemanggil, per request (tanpa cache). Config hilang/bukan angka/duplikat → exception (500 + log; salah konfigurasi server).
3. Cek status pindah dari controller ke service (Submit, Send2Ayda); controller hanya meneruskan hasil service.
4. Submit: `UPDATE ... AND sts_approval = ANY(@submittableStatuses)` (menggantikan `< SUBMIT`).
5. Send2Ayda punya 2 jalur (`req.IsEnable` wajib sama dengan `is_enabled`):
   - **Kirim** (`IsEnable = true`): cek `CanSend2Ayda` (hanya APPROVE); method repository baru dengan UPDATE bersyarat `is_enabled = true AND sts_approval = ANY(@sendableStatuses)`, 0 baris → rollback (cegah insert AYDA ganda). `Approval_AydaPropose` (dipakai bersama) tidak diubah.
   - **Aktifkan** (`IsEnable = false`, role `ENABLING_SEND2AYDA`): aturan lama — hanya menolak COMPLETED (dikonfirmasi user 2026-12-14; urutan aktifkan vs approve di lapangan belum pasti, jalur Kirim sudah menjaga).
6. Scope: Submit & Send2Ayda. Create/Approval tetap baca comgen sendiri (migrasi nanti).

## Consequences
### Positive
- Aturan status propose di satu file, mudah dibaca & diuji (tanpa DB); tidak bergantung urutan angka.
- Send2Ayda tidak bisa mengirim proposal yang belum di-approve; double click tidak insert AYDA ganda.
- Submit/Send2Ayda: 1 koneksi (sebelumnya cek status di controller + proses di service = 2).
### Negative
- Comgen status tidak valid: Submit berubah 400 → 500.
- Send2Ayda untuk Draft/Submit/Reject yang sebelumnya lolos kini ditolak (sesuai aturan bisnis; FE bisa menerima 400 baru).
- Create/Approval belum memakai policy → sementara ada 2 cara membaca status.
- Kode Ayda (Ext) pertama di project `Domain`; konvensi baru untuk tim.

## Alternatives Considered
1. **Policy di `WebApi/Helper` atau `WebApi/Policies`** — ditolak: aturan bisnis tercampur lapisan web; tidak bisa dipakai worker/cronjob tanpa duplikasi.
2. **Cache policy saat startup** — ditolak: perubahan comgen butuh restart; query per request kecil.
3. **Enum hardcode menggantikan comgen** — ditolak: nilai status sudah dikelola di comgen dan dipakai query lain (label status).
4. **Tetap `< SUBMIT` (ADR-0009)** — diganti: bergantung urutan angka, aturan tersebar.

## Related
- [[projects/skyayda/decisions/0009-submit-propose-update-bersyarat|ADR-0009]] · [[projects/skyayda/propose-ayda/general-flow|Flow Propose AYDA]] · [[projects/skyayda/propose-ayda/status-policy|Status Policy]]
- [[projects/skyayda/worklog/archive/2026-12-propose-status-policy|Worklog (arsip)]]
