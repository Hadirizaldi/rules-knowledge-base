---
date: 2026-12-10
decision: Generate dokumen sebelum transaction; transaction hanya query + copy file lokal
status: proposed
tags: [skyayda, adr, generate-document]
---

## Context
Lampiran (dan beberapa dokumen lain) generate Excel/Word + HTTP ke ConverterPDF di antara `BeginTransaction` dan `Commit`. Converter spawn `soffice` tanpa timeout; API `HttpClient` default 100 dtk → connection "idle in transaction" + lock tertahan selama soffice → risiko pool habis saat load. Syarat user: bila dokumen gagal dibuat, data DB WAJIB rollback (atomic).

## Decision
1. Builder → model → pastikan PDF ada di cache `Temp/{JenisDok}` (generate bila belum). Gagal → error, DB tidak disentuh.
2. `BEGIN TX` → INSERT/UPDATE → `COPY` PDF cache ke `Generated/{JenisDok}/{nama}` → `COMMIT`.
3. Gagal di dalam TX → ROLLBACK + hapus hasil copy. Pakai copy (bukan move) agar cache utuh untuk percobaan ulang.

## Consequences
### Positive
- Tetap atomic; TX hanya berisi query + copy lokal (milidetik).
- Tidak ada TX-HOLD.
### Negative
- Generate bisa sia-sia bila INSERT ditolak validasi DB (PDF tetap di cache, terhapus otomatis). Opsional: pindahkan validasi sebelum generate.
- Hanya berlaku bila semua tag template bisa dibangun sebelum TX (data yang lahir di dalam TX — ID, nomor dokumen — harus diambil lebih dulu, mis. dari sequence).

## Alternatives Considered
1. **Commit dulu, generate, kompensasi bila gagal** — ditolak: tidak atomic; user menolak.
2. **Commit dulu + warning + regenerate saat View / endpoint regenerate** — ditolak: user mau data rollback bila dokumen gagal.
3. **Generate di dalam TX (kondisi sekarang)** — ditolak: TX-HOLD.

## Related
- [[projects/skyayda/decisions/0002-cache-sidik-jari-dari-model|ADR-0002]]
- [[projects/skyayda/generate-document/general-flow|general-flow]]
