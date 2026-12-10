---
date: 2026-12-10
decision: Tanggal dokumen = CreateDate (tanggal dibuat) dalam WIB
status: proposed
tags: [skyayda, adr, generate-document]
---

## Context
Generator memakai `DateTime.Now` saat generate → PDF yang sama bisa bertanggal berbeda tergantung kapan dibuat; Edit mengubah tanggal dokumen resmi. Tanggal juga bagian dari sidik jari (ADR-0002), jadi harus deterministik.

## Decision
- Dokumen baru (`Header.DaId = 0`): tanggal hari ini WIB.
- Edit (`Header.DaId > 0`), termasuk Preview mode Edit: `CreateDate` dari DB, dikonversi ke `Asia/Jakarta`.
- Tanggal dihitung di builder, masuk model.

## Consequences
### Positive
- Dokumen deterministik; Preview & Simpan mode Edit menghasilkan hash sama.
- Tanggal dokumen resmi tidak berubah saat dikoreksi.
### Negative
- Builder perlu query `CreateDate` saat Edit.
- WAJIB konversi zona waktu: `CreateDate` disimpan UTC (`DateTime.UtcNow`); tanpa konversi, dokumen dibuat 00:00–07:00 WIB bertanggal hari sebelumnya.

## Alternatives Considered
1. **`DateTime.Now` (sekarang)** — ditolak: tidak deterministik, merusak cache, tanggal berubah tiap Edit.
2. **`ModifyDate`** — tidak dipilih: bisnis memilih tanggal dibuat.

## Related
- [[projects/skyayda/decisions/0002-cache-sidik-jari-dari-model|ADR-0002]]
