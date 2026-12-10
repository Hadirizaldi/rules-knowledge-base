---
date: 2026-12-10
decision: Generate & tulis dokumen final sebelum transaction; transaction hanya query DB
status: accepted
area: generate-document
tags: [skyayda, adr, generate-document]
---

## Context
Lampiran (dan beberapa dokumen lain) generate Excel/Word + HTTP ke ConverterPDF di antara `BeginTransaction` dan `Commit`. Converter spawn `soffice` tanpa timeout; API `HttpClient` default 100 dtk → connection "idle in transaction" + lock tertahan selama soffice → risiko pool habis saat load. Syarat user: bila dokumen gagal dibuat, data DB WAJIB rollback (atomic).

## Decision
1. Builder → model → ambil ISI PDF (byte) dari cache `Temp/{JenisDok}/{ApiId}_{hash}.pdf` (generate bila belum, ADR-0002). Cache membaca isi ke memori sebelum dikembalikan → Preview lain yang menghapus file cache tidak bisa menggagalkan Simpan. Gagal → error, DB tidak disentuh.
2. TULIS byte → `Generated/{JenisDok}/{nama final}` **di luar TX** (bukan `File.Copy` dari file cache). Nama final unik per request: `{Jenis}_{ApiId}_{yyyyMMddHHmmss}_{guid 8 hex}.pdf` — tanpa guid, double click di detik yang sama menghasilkan nama sama dan request yang gagal menghapus file milik request yang berhasil (PDF dokumen resmi hilang). Kolom `filename` tanpa batas panjang (dicek 2026-12-10). Gagal tulis → error, DB tidak disentuh.
3. `BEGIN TX` → INSERT/UPDATE → `COMMIT`. Gagal → ROLLBACK + hapus file final hasil copy.
4. Cache versi yang disimpan DIBIARKAN (hilang oleh Preview berikutnya dengan data berbeda atau pembersihan ADR-0005).

## Consequences
### Positive
- Tetap atomic: data hanya tersimpan bila file final ada.
- TX hanya berisi query DB (tanpa HTTP, tanpa file IO).
- Simpan tidak bisa gagal karena Preview lain menghapus cache (isi PDF sudah di memori).
- Edit → Preview tanpa ubah data dalam < 1 hari setelah Simpan → kena cache.
### Negative
- Generate bisa sia-sia bila INSERT ditolak validasi DB. Opsional: pindahkan validasi sebelum generate.
- Hanya berlaku bila semua tag template bisa dibangun sebelum TX.
- File final ada sebelum data di DB: bila aplikasi mati di antara COPY dan COMMIT, file final jadi yatim (tidak tercatat di DB, tidak bisa dibuka user, tidak ikut cleanup `Temp/`). Data tetap benar; kemungkinan sangat kecil.

## Alternatives Considered
1. **Commit dulu, generate, kompensasi bila gagal** — ditolak: tidak atomic.
2. **Commit dulu + warning + regenerate saat View / endpoint regenerate** — ditolak: user mau rollback bila dokumen gagal.
3. **Generate di dalam TX (kondisi sekarang)** — ditolak: TX-HOLD.
4. **COPY di dalam TX** — ditolak: Preview lain (ApiId sama) bisa menghapus cache tepat sebelum copy → Simpan rollback & error.
5. **Hapus cache versi tersimpan setelah COMMIT** — ditolak: Edit → Preview tanpa perubahan jadi generate ulang; file tidak menumpuk karena terhapus Preview berikutnya / pembersihan.

## Related
- [[projects/skyayda/decisions/0002-cache-sidik-jari-dari-model|ADR-0002]], [[projects/skyayda/decisions/0005-pembersihan-cache-temp|ADR-0005]]
- [[projects/skyayda/generate-document/general-flow|general-flow]]
