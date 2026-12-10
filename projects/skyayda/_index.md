---
project: SKYAYDA
repo: RND-BDI-SKYAYDA-DOTNET-API (github.com/skyworx)
updated: 2026-12-10
tags: [skyayda, index]
---

# SKYAYDA — Index

Routing untuk manusia & AI: baca file ini dulu, lalu buka HANYA file yang relevan.

| Topik | File | Ringkasan |
|---|---|---|
| Generate document (umum) | `generate-document/general-flow.md` | Invariant, alur template → PDF, converter, folder `Generated/`, status semua dokumen, pola target |
| Generate document — Lampiran | `generate-document/documents/lampiran.md` | Aturan bisnis, isi model, alur & masalah saat ini |
| Keputusan arsitektur | `decisions/_index.md` | 1 baris per ADR; buka ADR lengkap hanya saat akan MENGUBAH keputusan itu |

Konvensi:
- Dokumen flow = kondisi kode SAAT INI (`last_verified` = tanggal + commit). Desain yang belum diimplementasi ada di ADR berstatus `proposed`.
- Keputusan berubah → ADR baru yang `supersedes`, ADR lama tidak dihapus.
- Setelah implementasi: update dokumen flow + status ADR di sesi yang sama.

Links: [[projects/skyayda/generate-document/general-flow|General flow]] · [[projects/skyayda/generate-document/documents/lampiran|Lampiran]] · [[projects/skyayda/decisions/_index|Decisions]]
