---
project: SKYAYDA
work: Konstanta approval_doc_type (ganti string literal "propose ayda" / "ayda maintenance")
status: done
started: 2026-12-14
finished: 2026-12-14
branch: refactor/approval-doc-type-constants → PR #247 (commit 8bdac2ad)
decisions: tanpa ADR (refactor tanpa perubahan perilaku; lokasi mengikuti konvensi di _index.md)
tags: [skyayda, worklog, refactor, approval]
---

# Worklog — konstanta `approval_doc_type`

Flow: [[projects/skyayda/propose-ayda/general-flow|propose-ayda]] (invariant 7) · [[projects/skyayda/generate-document/documents/gefu|gefu]]

## Latar belakang

Tabel `ayda_propose_approval` dipakai bersama propose (`api_id` = ApiId) dan AydaMaintenance (`api_id` = ImamId); dibedakan kolom `approval_doc_type`. Nilai ditulis sebagai string literal di 12 tempat → typo lolos compile, gagal diam-diam saat runtime.

## Hasil

- `Domain/Enum/ApprovalDocType` (`static class`, `const string`, bukan enum: kolom DB string + Dapper).
- Lokasi: awalnya diusulkan `WebApi/Helper/` → ditolak (Helper = utilitas teknis; ADR-0010 sudah menolak Helper untuk aturan bisnis). `Domain/Enum` dipilih karena sudah berisi class konstanta (`ApprovalStatusEnum`, `RecoveryStatus`); folder dianggap = konstanta.
- Diganti: `ProposeAydaServices` (6 tempat + hapus `ProposeApprovalDocType`), `AydaMaintenanceServices` (5), default parameter `Reset_AydaProposeApproval` (repository + interface).
- Tidak diganti: `'Ayda Maintenance' DocumentType` di `AydaMaintenanceRepository` (label list, konsep berbeda).

## Langkah implementasi

- [x] 0. Diskusi + ACC usulan
- [x] 1. Branch dari `dev_2b` (setelah PR #246)
- [x] 2. Buat class konstanta
- [x] 3. Ganti pemakai per file, review per file
- [x] 4. Build OK; grep literal = 0 (kecuali class konstanta)
- [x] 5. Uji ringan user OK
- [x] 6. Flow doc diupdate (invariant 7), konvensi penempatan kode di `_index.md`, worklog diarsip

## Temuan / open items

- Default kolom DB `approval_doc_type` = `'propose ayda'` (terlihat dari scaffold SKYDISTRIBUTION) — nilai kedua di luar kode; ikut diubah bila konstanta berubah.
- Dicek di DB 2026-12-14: hanya `propose ayda` (19) dan `ayda maintenance` (7), tanpa NULL; tidak ada function DB yang menulis tabel ini. Kolom nullable → risiko & pengaman di invariant 7 flow propose.
- BOM: 842/953 file `.cs` ber-BOM, tanpa `.editorconfig`. Saat sisip `using` hindari baris 1 (diff berisik). Penyeragaman encoding = pekerjaan terpisah bila diinginkan.
- AydaLunas `GetPendingApprovalAsync`: `GetDataUser` per pembuat (cache per request) — potensi lambat bila kandidat banyak; belum diukur.
