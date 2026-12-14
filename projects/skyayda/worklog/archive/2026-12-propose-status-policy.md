---
project: SKYAYDA
topic: propose-ayda
status: done
branch: experiment
base: f44006d2
commit: 6a0a0203
tags: [skyayda, worklog, propose-ayda, policy]
---

# Worklog — ProposeStatusPolicy

Desain: [[projects/skyayda/decisions/0010-propose-status-policy|ADR-0010]] (accepted). Kondisi kode: [[projects/skyayda/propose-ayda/general-flow|Flow Propose AYDA]].

## Checklist
- [x] 1. `Domain/Policies/Propose/ProposeStatusPolicy.cs` (immutable, validasi unik, `CanSubmit`, `CanSend2Ayda`) → build
- [x] 2. Repository comgen: method baru baca semua `PROPOSED_STATUS_%` (typed `ComGenVariableDTO`, method lama tidak diubah) + `IProposeStatusProvider`/`ProposeStatusProvider` + DI scoped → build
- [x] 3. Submit via policy di service: `Submit_AydaPropose` pakai `sts_approval = ANY(@submittableStatuses)`; cek status pindah dari controller ke service → build
- [x] 4. Send2Ayda via policy di service: `CanSend2Ayda` + cek `isEnabled` pindah dari controller; method repository baru `Send2Ayda_AydaPropose` UPDATE bersyarat, 0 baris → rollback; `Approval_AydaPropose` (shared) tidak diubah → build
- [x] 5. Test user — lolos (2026-12-14)
- [x] 6. Docs: ADR-0010 `accepted`, flow doc diperbarui, worklog diarsip

## Perilaku yang berubah (untuk FE)
- Submit comgen status invalid: 400 → 500.
- Send2Ayda jalur Kirim untuk status selain APPROVE: kini 400 "Data has not been approved". Jalur Aktifkan tidak berubah.

## Open items
- Create/Approval belum memakai policy (migrasi nanti).
- `ENABLING_SEND2AYDA` (saat ini `LoanOps Maker`) dibandingkan 1 nilai; bila perlu multi-role → ubah ke daftar (YAGNI). Comgen tidak ada → NRE (500).
- Role Send2Ayda diambil dari header `userrole` (dikirim FE), bukan claim JWT → bisa dipalsukan.
- Ditunda: GEFU di dalam TX (`ApprovalAydaPropose`) + double rollback jalur reject.
