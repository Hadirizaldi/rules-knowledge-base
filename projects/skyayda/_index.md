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
| Propose AYDA | `propose-ayda/general-flow.md` | Invariant (cci jalur baca, jalur aksi tanpa cci, Submit bersyarat), data 1:N propose/detail, status, alur GetByID/Details/Submit, known issues |
| Keputusan arsitektur | `decisions/_index.md` | 1 baris per ADR; buka ADR lengkap hanya saat akan MENGUBAH keputusan itu |

## Worklog aktif

Tidak ada. Berikutnya (belum dimulai): `ProposeStatusPolicy` — lihat bagian "Pekerjaan berikutnya" di arsip Propose submit fix.

Arsip (berisi open items): `worklog/archive/` — Lampiran, MRPK, MRPK open items, Internal Memo, Propose submit fix.

Konvensi:
- Worklog = status + checklist + open items pekerjaan yang sedang berjalan (tanpa mengulang desain). Selesai → update flow + ADR, status worklog `done`, pindah ke `worklog/archive/`.
- Dokumen flow = kondisi kode SAAT INI (`last_verified` = tanggal + commit). Desain yang belum diimplementasi ada di ADR berstatus `proposed`.
- Keputusan berubah → ADR baru yang `supersedes`, ADR lama tidak dihapus.
- Setelah implementasi: update dokumen flow + status ADR di sesi yang sama.

Links: [[projects/skyayda/generate-document/general-flow|General flow]] · [[projects/skyayda/generate-document/documents/lampiran|Lampiran]] · [[projects/skyayda/generate-document/documents/mrpk|MRPK]] · [[projects/skyayda/generate-document/documents/internal-memo|Internal Memo]] · [[projects/skyayda/propose-ayda/general-flow|Propose AYDA]] · [[projects/skyayda/decisions/_index|Decisions]] · [[projects/skyayda/worklog/archive/2026-12-propose-submit-fix|Worklog Propose submit fix (arsip)]] · [[projects/skyayda/worklog/archive/2026-12-lampiran-preview-cache|Worklog Lampiran (arsip)]] · [[projects/skyayda/worklog/archive/2026-12-mrpk-preview-cache|Worklog MRPK (arsip)]] · [[projects/skyayda/worklog/archive/2026-12-internal-memo-preview-cache|Worklog Internal Memo (arsip)]]
