---
project: SKYAYDA
repo: RND-BDI-SKYAYDA-DOTNET-API (github.com/skyworx)
updated: 2026-12-14
tags: [skyayda, index]
---

# SKYAYDA — Index

Routing untuk manusia & AI: baca file ini dulu, lalu buka HANYA file yang relevan.

| Topik | File | Ringkasan |
|---|---|---|
| Generate document (umum) | `generate-document/general-flow.md` | Invariant, alur template → PDF, converter, folder `Generated/`, status semua dokumen, pola target |
| Generate document — Lampiran | `generate-document/documents/lampiran.md` | Aturan bisnis, endpoint, isi DTO, riwayat masalah (sudah pola cache) |
| Generate document — MRPK | `generate-document/documents/mrpk.md` | Aturan bisnis, nomor surat (reservasi), endpoint, isi DTO, riwayat masalah (sudah pola cache) |
| Generate document — Internal Memo | `generate-document/documents/internal-memo.md` | Aturan bisnis, nomor surat (reservasi), tabel per `reg_no`, endpoint, isi DTO, riwayat masalah (sudah pola cache) |
| Generate document — GEFU | `generate-document/documents/gefu.md` | Approval final propose → file journal GEFU sebelum TX, format file, UPDATE approval bersyarat, riwayat masalah |
| Propose AYDA | `propose-ayda/general-flow.md` | Invariant (cci jalur baca, jalur aksi tanpa cci, UPDATE bersyarat), data 1:N propose/detail, alur GetByID/Details/Submit/Send2Ayda, known issues |
| Propose AYDA — Status Policy | `propose-ayda/status-policy.md` | `ProposeStatusPolicy` + provider, tabel status (boleh Submit/Kirim), aturan allow-list, endpoint yang belum memakai policy |
| Keputusan arsitektur | `decisions/_index.md` | 1 baris per ADR; buka ADR lengkap hanya saat akan MENGUBAH keputusan itu |

## Worklog aktif

- (tidak ada)

Arsip (berisi open items): `worklog/archive/` — Lampiran, MRPK, MRPK open items, Internal Memo, Propose submit fix, ProposeStatusPolicy, GEFU, Konstanta approval_doc_type.

## Penempatan kode (konvensi repo)

| Jenis | Lokasi |
|---|---|
| Kosakata bisnis bernilai tetap (konstanta/enum, nilai yang tersimpan di DB) | `Domain/Enum/` (folder ini = konstanta juga, mis. `ApprovalStatusEnum`, `ApprovalDocType`) |
| Aturan bisnis murni (tanpa DB/HTTP) | `Domain/Policies/{Fitur}/` (mis. `ProposeStatusPolicy`) |
| Use case, SQL, controller Ayda | `WebApi` (`Services/Ext`, `Repository`, `Controllers/ext`) |
| Utilitas teknis saja | `WebApi/Helper/` — BUKAN untuk nilai/aturan bisnis |

Kode lama tidak dipindah massal; pindahkan hanya saat disentuh. `Domain/Request|Response|DTO` = utang (kontrak API di Domain), jangan ditambah.

Konvensi:
- Worklog = status + checklist + open items pekerjaan yang sedang berjalan (tanpa mengulang desain). Selesai → update flow + ADR, status worklog `done`, pindah ke `worklog/archive/`.
- Dokumen flow = kondisi kode SAAT INI (`last_verified` = tanggal + commit). Desain yang belum diimplementasi ada di ADR berstatus `proposed`.
- Keputusan berubah → ADR baru yang `supersedes`, ADR lama tidak dihapus.
- Setelah implementasi: update dokumen flow + status ADR di sesi yang sama.

Links: [[projects/skyayda/generate-document/general-flow|General flow]] · [[projects/skyayda/generate-document/documents/lampiran|Lampiran]] · [[projects/skyayda/generate-document/documents/mrpk|MRPK]] · [[projects/skyayda/generate-document/documents/internal-memo|Internal Memo]] · [[projects/skyayda/generate-document/documents/gefu|GEFU]] · [[projects/skyayda/propose-ayda/general-flow|Propose AYDA]] · [[projects/skyayda/propose-ayda/status-policy|Propose Status Policy]] · [[projects/skyayda/decisions/_index|Decisions]] · [[projects/skyayda/worklog/archive/2026-12-propose-submit-fix|Worklog Propose submit fix (arsip)]] · [[projects/skyayda/worklog/archive/2026-12-propose-status-policy|Worklog ProposeStatusPolicy (arsip)]] · [[projects/skyayda/worklog/archive/2026-12-lampiran-preview-cache|Worklog Lampiran (arsip)]] · [[projects/skyayda/worklog/archive/2026-12-mrpk-preview-cache|Worklog MRPK (arsip)]] · [[projects/skyayda/worklog/archive/2026-12-internal-memo-preview-cache|Worklog Internal Memo (arsip)]] · [[projects/skyayda/worklog/archive/2026-12-gefu-generate-before-tx|Worklog GEFU (arsip)]] · [[projects/skyayda/worklog/archive/2026-12-approval-doc-type-constants|Worklog ApprovalDocType (arsip)]]
