---
project: SKYAYDA
work: Perbaikan Submit propose (race, sisa GEFU, rollback ganda) + cek status ringan jalur aksi
status: done (2026-12-14)
started: 2026-12-14
branch: experiment (base 4ee6cbca) → commit f44006d2
decisions: ADR-0009 (accepted)
tags: [skyayda, worklog, propose-ayda]
---

# Worklog — Perbaikan Submit propose

Desain: [[projects/skyayda/decisions/0009-submit-propose-update-bersyarat|ADR-0009]]. Aturan kerja: edit 1 langkah → build → review user → lanjut. Komentar kode tanpa rujukan ADR.

## Langkah implementasi

- [x] 1. `ProposeAydaRepository` + interface: tambah `Get_AydaProposeStatus(apiId)`; `Submit_AydaPropose` + `AND sts_approval < @stsApproval`, return gagal bila 0 baris. DTO baru `AydaProposeStatusDTO` (`StsApproval`, `IsEnabled`)
- [x] 2. `ProposeAydaServices.SubmitAydaPropose`: hapus sisa GEFU; comgen SUBMIT sebelum TX + `TryParse`; 0 baris → rollback + "Data has been submitted"; rollback sekali
- [x] 3. `ProposeAydaServices` + interface: tambah `GetAydaProposeStatus`
- [x] 4. `ProposeController`: Submit/Approval/Send2Ayda pakai `GetAydaProposeStatus` (logika cek tidak berubah)
- [x] 5. Build + tes user (lolos, dikonfirmasi user): submit normal, double submit, submit ulang setelah reject, submit status ≥ 2 ditolak, Approval & Send2Ayda regresi
- [x] 6. Hapus `GetAydaPropos` (service + interface) — tidak ada pemanggil lagi; query-nya tanpa field cci (jebakan bila dipakai untuk tampilan)
- [x] 7. ADR-0009 → accepted; tulis `propose-ayda/general-flow.md`; tutup worklog

## Perubahan plan (di-ACC user)
- Awalnya status boleh-submit = daftar {REJECT, DRAFT} dari comgen (method baru `GetComgenVariableMap`). Diganti ke `sts_approval < SUBMIT` (KISS, memakai nilai yang sudah dibaca). Daftar eksplisit dipindah ke pekerjaan berikutnya (`ProposeStatusPolicy`).

## Tidak diubah (keputusan user)
- Pesan sukses Submit tetap "created successfully".
- Approver = rantai atasan (`GetApprovalLevels`, `UsrSupervisor` SkyCore); `appv_hierarchy_info` hanya menentukan jumlah level — disengaja.
- `GetDataUser` (sinkron, SkyCore) tidak disentuh.

## Pekerjaan berikutnya (setelah worklog ini selesai)
- `ProposeStatusPolicy` — aturan status propose di satu tempat. Disetujui user: lokasi `Domain/Policies/Propose/` (aturan murni, tanpa DB); provider di WebApi (`IProposeStatusProvider` baca comgen `PROPOSED_STATUS_`, per request, tanpa cache); scope Propose saja (Submit, Send2Ayda). Ganti `< @stsApproval` → `ANY(@submittableStatuses)`, controller `> 1` / `== 4` → `CanSubmit` / `CanSend2Ayda`. Butuh ADR + worklog sendiri.

## Open items (luar scope)
- `ApprovalAydaPropose` membuat file GEFU di dalam TX.
- `GetList_AydaPropose_Lelang`/`_Sukarela`: join `api.api_id = apd.apd_id` (seharusnya `apd.api_id`); controller pemanggil di-comment.
