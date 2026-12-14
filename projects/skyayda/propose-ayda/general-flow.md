---
project: SKYAYDA
topic: propose-ayda
last_verified: 2026-12-14 (api 8bdac2ad PR #247 ApprovalDocType; 4de5c6da PR #244 Approval/GEFU; 6a0a0203 ProposeStatusPolicy; f44006d2 fix Submit; 4ee6cbca; 7a132e97 cci lookup)
tags: [skyayda, propose-ayda, flow]
---

# Propose AYDA — General Flow

Cakupan: endpoint `skyayda/api/ProposeAyda` — baca (GetByID, GetDetailsByID) dan aksi (Submit, Approval, Send2Ayda). Create, paging, dan isi Approval belum didokumentasikan.

## Invariant (wajib dijaga untuk perubahan baru)

1. Data cci (`skycoll_public.cs_case_info`, FDW ke SkyColl) hanya lewat `ICaseInfoRepository.GetByLoanKey` (`LIMIT 1`); tidak di-JOIN ke query propose. → ADR-0008
2. Jalur aksi (Submit/Approval/Send2Ayda) tidak bergantung pada cci; cek status lewat `Get_AydaProposeStatus` (1 query). → ADR-0008, ADR-0009
3. Jalur list yang butuh cci: JOIN/LATERAL di query list atau method batch — JANGAN `GetByLoanKey`/`EnrichWithCaseInfo` per baris (N+1 + round-trip FDW). → ADR-0008
4. Aturan status propose hanya di `ProposeStatusPolicy` — detail, tabel status, dan pemakai: [[projects/skyayda/propose-ayda/status-policy|Status Policy]]. → ADR-0010
5. Perubahan status di jalur aksi = UPDATE bersyarat `ANY(@statuses dari policy)`; 0 baris = ditolak. → ADR-0009, ADR-0010
6. Config comgen dibaca sebelum transaction; transaction hanya berisi query DB.
7. `ayda_propose_approval` dipakai bersama propose (`api_id` = ApiId) dan AydaMaintenance (`api_id` = ImamId); setiap query/UPDATE WAJIB memfilter `approval_doc_type` dengan nilai dari `Domain.Enum.ApprovalDocType` (jangan string literal). Default kolom di DB = `'propose ayda'` (INSERT tanpa nilai = propose) — ikut diubah bila nilai konstanta berubah. Kolom nullable; default tidak berlaku karena INSERT aplikasi selalu menyebut kolom → `approvalDocType` lupa diisi = baris NULL, approval tidak terbaca tanpa error. Pengaman opsional: `SET NOT NULL` (data dicek bersih 2026-12-14: hanya 2 nilai, tanpa NULL, tanpa function DB yang menulis tabel ini). AydaLunas tidak memakai tabel ini (status di dokumen OTP/Memo, approval 1 level SPV).

## Data

```
ayda_propose_info (api_id)  1 ──── N  ayda_propose_details (apd_id, reg_no = sertifikat/agunan)
        │ financier_id, cust_id, appl_id (kunci pinjaman)
        └──► cs_case_info (cci, FDW)  — nama nasabah, outstanding, dpd
```

- `GetByID/{apiid}` = 1 proposal; `GetDetailsByID/{apdid}` = 1 agunan dalam proposal (id BERBEDA, `22` di keduanya belum tentu proposal yang sama). Data cci sama untuk semua detail satu proposal.

## Status

Lihat [[projects/skyayda/propose-ayda/status-policy|Status Policy]] (nilai, boleh Submit/Kirim, provider, endpoint yang belum memakai policy).

## Jalur baca

| Endpoint | Alur | Gagal |
|---|---|---|
| GetByID/{apiid} | `Get_AydaPropose` → `EnrichWithCaseInfo` (cci) → `BuildProposeResult` (approval list + 5 dokumen terakhir) | 400 "Data not found" / "Case info not found" |
| GetDetailsByID/{apdid} | `Get_AydaProposeDetails` → `EnrichWithCaseInfo` → `BuildProposeResult` | 400, pesan sama |

- 1 koneksi per request, 4 query (propose, cci, approval, dokumen). `TotalLoan` sementara hardcode `1` di query cci.

## Submit

Controller hanya meneruskan hasil service (400 bila gagal). Service, 1 koneksi:
1. Policy + `Get_AydaProposeStatus` → tidak ada = "Data not found"; `!CanSubmit` = "Data has been submitted" (sebelum query rantai approver).
2. `GetApprovalLevels`: `bmwk_level` dari MRPK (`document_mrpk` per `api_id`; tidak ada = gagal) → jumlah level dari `appv_hierarchy_info` → approver per level = rantai atasan (`UsrSupervisor` di SkyCore, level 1 = atasan pembuat, dst.). Kolom `approval_role` di hierarchy TIDAK dipakai — disengaja.
3. TX: UPDATE bersyarat ke SUBMIT (`ANY(SubmittableStatuses)`; 0 baris → rollback, "Data has been submitted") → soft-delete approval aktif lama → insert approval baru → commit.
4. Response sukses: "created successfully" (teks lama dipertahankan).

- Tidak ada notifikasi, GEFU, atau generate dokumen saat Submit. GEFU dibuat di tahap Approval (approver terakhir, sebelum TX): [[projects/skyayda/generate-document/documents/gefu|gefu]].
- User = header `useragent` (bukan claim JWT). `change_date` = UTC.

## Send2Ayda

`req.IsEnable` wajib sama dengan `is_enabled` di DB → menentukan jalur. Semua cek di service sebelum TX:
`Get_AydaProposeStatus` tidak ada → "Data not found"; COMPLETED → "Data has been submitted"; `IsEnable != is_enabled` → "Bad Request".

| Jalur | Syarat | Aksi (TX) |
|---|---|---|
| Aktifkan (`IsEnable=false`) | header `userrole` = comgen `ENABLING_SEND2AYDA` (saat ini `LoanOps Maker`); status apa pun kecuali COMPLETED | `is_enabled = true` |
| Kirim (`IsEnable=true`) | `CanSend2Ayda` (hanya APPROVE), selain itu "Data has not been approved" | UPDATE bersyarat ke COMPLETED (`is_enabled = true AND ANY(SendableStatuses)`; 0 baris → rollback) → insert `ayda_info` per detail |

- `is_enabled` tidak pernah dikembalikan ke `false` oleh kode (default dari DB).
- Alasan jalur Aktifkan tidak wajib APPROVE: lihat Status Policy.
- Notifikasi ke supervisor AYDA di controller masih di-comment.

## Known issues (belum diperbaiki)

- Approval: Reject tidak menghentikan rantai — level berikutnya masih bisa Approve → status APPROVE + GEFU untuk pengajuan yang di-reject; Approval tidak cek status propose (belum `ProposeStatusPolicy`). Ditunda ke perombakan approval chain.
- `GetDataUser` (SkyCore) sinkron `.ToList()`, dipanggil per level approval.
- `GetList_AydaPropose_Lelang`/`_Sukarela`: join `api.api_id = apd.apd_id` (seharusnya `apd.api_id`); controller pemanggil di-comment.
- cci juga di-JOIN langsung di repository Attachment, Ayda, MRPK — belum lewat `CaseInfoRepository`.
- Send2Ayda: role dari header `userrole` (dikirim FE), bukan claim JWT → bisa dipalsukan. Comgen `ENABLING_SEND2AYDA` tidak ada → NRE (500). Hanya 1 role (multi-role belum didukung).

## Related
- [[projects/skyayda/decisions/0008-cci-lookup-terpisah-jalur-baca|ADR-0008]] · [[projects/skyayda/decisions/0009-submit-propose-update-bersyarat|ADR-0009]] · [[projects/skyayda/decisions/0010-propose-status-policy|ADR-0010]]
- [[projects/skyayda/worklog/archive/2026-12-propose-submit-fix|Worklog perbaikan Submit (arsip)]] · [[projects/skyayda/worklog/archive/2026-12-propose-status-policy|Worklog ProposeStatusPolicy (arsip)]]
