---
project: SKYAYDA
topic: propose-ayda
last_verified: 2026-12-14 (api 6a0a0203)
tags: [skyayda, propose-ayda, status, policy]
---

# Propose AYDA — Status Policy

Satu-satunya tempat aturan status propose. Alur per endpoint: [[projects/skyayda/propose-ayda/general-flow|Flow Propose AYDA]]. Keputusan: ADR-0010.

## Komponen

| Komponen | Lokasi | Peran |
|---|---|---|
| `ProposeStatusPolicy` | `Domain/Policies/Propose/` | Aturan murni (tanpa DB): nilai 5 status (wajib unik), `SubmittableStatuses`, `CanSubmit`, `SendableStatuses`, `CanSend2Ayda` |
| `IProposeStatusProvider` / `ProposeStatusProvider` | `WebApi/Services/Ext/` (scoped) | Baca semua `PROPOSED_STATUS_%` (nama persis) dalam 1 query per request, tanpa cache, memakai koneksi pemanggil → bangun policy |
| `GetComgenVariablesByPrefix` | `ComGenVariableRepository` | Query comgen typed (`ComGenVariableDTO`); method comgen lama tidak diubah |

Config hilang / bukan angka / duplikat → exception → 500 (salah konfigurasi server, bukan input user).

## Status (`var_comgen_detail`)

| Status | Variabel | Nilai | Boleh Submit | Boleh Kirim (Send2Ayda) |
|---|---|---|---|---|
| REJECT | `PROPOSED_STATUS_REJECT` | 0 | Ya (submit ulang) | Tidak |
| DRAFT | `PROPOSED_STATUS_DRAFT` | 1 | Ya | Tidak |
| SUBMIT | `PROPOSED_STATUS_SUBMIT` | 2 | Tidak | Tidak |
| APPROVE | `PROPOSED_STATUS_APPROVE` | 3 | Tidak | Ya |
| COMPLETED (Sended) | `PROPOSED_STATUS_COMPLETED` | 4 | Tidak | Tidak |

## Aturan

1. Allow-list, bukan urutan angka — jangan `<`/`>` atau angka hardcode. Status baru otomatis tidak boleh apa pun sampai ditambahkan ke daftar.
2. Daftar yang sama dipakai di cek service DAN kondisi SQL (`sts_approval = ANY(@...)`); 0 baris = ditolak. Cek sebelum TX hanya fast path.
3. Send2Ayda jalur **Kirim** wajib APPROVE (+ `is_enabled = true`). Jalur **Aktifkan** sengaja hanya menolak COMPLETED — urutan aktifkan vs approve di lapangan belum pasti; jalur Kirim yang menjaga.

## Pemakai

| Endpoint | Memakai policy | Catatan |
|---|---|---|
| Submit | Ya | `CanSubmit` + `Submit_AydaPropose` `ANY(SubmittableStatuses)` |
| Send2Ayda | Ya | COMPLETED ditolak; Kirim: `CanSend2Ayda` + `Send2Ayda_AydaPropose` `ANY(SendableStatuses)` |
| Create | Belum | Baca comgen DRAFT sendiri |
| Approval | Belum | Baca comgen REJECT/APPROVE sendiri, cek status di controller |

Menambah aturan/pemakai: tambah ke `ProposeStatusPolicy` + kolom tabel di atas; jangan tulis aturan status di flow doc.

## Related
- [[projects/skyayda/decisions/0010-propose-status-policy|ADR-0010]] · [[projects/skyayda/decisions/0009-submit-propose-update-bersyarat|ADR-0009]]
- Aturan umum: `technical/path-scoped/state-rules.md`
