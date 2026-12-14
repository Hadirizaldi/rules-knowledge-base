---
project: SKYAYDA
topic: propose-ayda
last_verified: 2026-12-14 (api f44006d2 fix Submit; 4ee6cbca; 7a132e97 cci lookup)
tags: [skyayda, propose-ayda, flow]
---

# Propose AYDA — General Flow

Cakupan: endpoint `skyayda/api/ProposeAyda` — baca (GetByID, GetDetailsByID) dan aksi (Submit, Approval, Send2Ayda). Create, paging, dan isi Approval/Send2Ayda belum didokumentasikan.

## Invariant (wajib dijaga untuk perubahan baru)

1. Data cci (`skycoll_public.cs_case_info`, FDW ke SkyColl) hanya lewat `ICaseInfoRepository.GetByLoanKey` (`LIMIT 1`); tidak di-JOIN ke query propose. → ADR-0008
2. Jalur aksi (Submit/Approval/Send2Ayda) tidak bergantung pada cci; cek status lewat `GetAydaProposeStatus` (1 query). → ADR-0008, ADR-0009
3. Jalur list yang butuh cci: JOIN/LATERAL di query list atau method batch — JANGAN `GetByLoanKey`/`EnrichWithCaseInfo` per baris (N+1 + round-trip FDW). → ADR-0008
4. Submit hanya mengubah status lewat UPDATE bersyarat (`sts_approval < SUBMIT`); 0 baris = ditolak. → ADR-0009
5. Config comgen dibaca sebelum transaction; transaction hanya berisi query DB.

## Data

```
ayda_propose_info (api_id)  1 ──── N  ayda_propose_details (apd_id, reg_no = sertifikat/agunan)
        │ financier_id, cust_id, appl_id (kunci pinjaman)
        └──► cs_case_info (cci, FDW)  — nama nasabah, outstanding, dpd
```

- `GetByID/{apiid}` = 1 proposal; `GetDetailsByID/{apdid}` = 1 agunan dalam proposal (id BERBEDA, `22` di keduanya belum tentu proposal yang sama). Data cci sama untuk semua detail satu proposal.

## Status (`var_comgen_detail`, `PROPOSED_STATUS_%`)

| Status | Nilai | Boleh Submit |
|---|---|---|
| REJECT | 0 | Ya (submit ulang) |
| DRAFT | 1 | Ya |
| SUBMIT | 2 | Tidak |
| APPROVE | 3 | Tidak |
| COMPLETED (Sended) | 4 | Tidak |

Aturan bergantung pada urutan nilai (`< SUBMIT`) — sama dengan cek controller (`> 1` ditolak). Send2Ayda menolak `== 4` (hardcode). Rencana memusatkan aturan: `ProposeStatusPolicy` (lihat worklog arsip).

## Jalur baca

| Endpoint | Alur | Gagal |
|---|---|---|
| GetByID/{apiid} | `Get_AydaPropose` → `EnrichWithCaseInfo` (cci) → `BuildProposeResult` (approval list + 5 dokumen terakhir) | 400 "Data not found" / "Case info not found" |
| GetDetailsByID/{apdid} | `Get_AydaProposeDetails` → `EnrichWithCaseInfo` → `BuildProposeResult` | 400, pesan sama |

- 1 koneksi per request, 4 query (propose, cci, approval, dokumen). `TotalLoan` sementara hardcode `1` di query cci.

## Submit

1. Controller: `GetAydaProposeStatus` → tidak ada = 400; `StsApproval > 1` = 400 "Data has been submitted" (fast path).
2. `GetApprovalLevels`: `bmwk_level` dari MRPK (`document_mrpk` per `api_id`; tidak ada = gagal) → jumlah level dari `appv_hierarchy_info` → approver per level = rantai atasan (`UsrSupervisor` di SkyCore, level 1 = atasan pembuat, dst.). Kolom `approval_role` di hierarchy TIDAK dipakai — disengaja.
3. Comgen `PROPOSED_STATUS_SUBMIT` (sebelum TX, `TryParse`; invalid = 400).
4. TX: UPDATE bersyarat `ayda_propose_info` (0 baris → rollback, "Data has been submitted") → soft-delete approval aktif lama → insert approval baru → commit.
5. Response sukses: "created successfully" (teks lama dipertahankan).

- Tidak ada notifikasi, GEFU, atau generate dokumen saat Submit. GEFU dibuat di tahap Approval.
- User = header `useragent` (bukan claim JWT).
- `change_date` = UTC.

## Known issues (belum diperbaiki)

- `ApprovalAydaPropose` membuat file GEFU di dalam transaction (melanggar invariant 5).
- `GetDataUser` (SkyCore) sinkron `.ToList()`, dipanggil per level approval.
- `GetList_AydaPropose_Lelang`/`_Sukarela`: join `api.api_id = apd.apd_id` (seharusnya `apd.api_id`); controller pemanggil di-comment.
- cci juga di-JOIN langsung di repository Attachment, Ayda, MRPK — belum lewat `CaseInfoRepository`.

## Related
- [[projects/skyayda/decisions/0008-cci-lookup-terpisah-jalur-baca|ADR-0008]] · [[projects/skyayda/decisions/0009-submit-propose-update-bersyarat|ADR-0009]]
- [[projects/skyayda/worklog/archive/2026-12-propose-submit-fix|Worklog perbaikan Submit (arsip)]]
