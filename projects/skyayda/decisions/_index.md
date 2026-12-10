---
project: SKYAYDA
tags: [skyayda, adr, index]
---

# SKYAYDA — Decisions (ADR)

Buka ADR lengkap hanya saat akan MENGUBAH keputusan terkait.

| ADR | Keputusan | Alasan singkat | Status | Tanggal |
|---|---|---|---|---|
| [[projects/skyayda/decisions/0001-generate-sebelum-transaction\|0001]] | Generate dokumen sebelum TX; TX = query + copy file; gagal = rollback | Atomic tanpa menahan connection selama soffice/HTTP | proposed | 2026-12-10 |
| [[projects/skyayda/decisions/0002-cache-sidik-jari-dari-model\|0002]] | 1x generate dipakai Preview & Simpan via cache `Temp/{JenisDok}`, sidik jari dari model input generator | Hilangkan generate 2x; model = satu sumber untuk dokumen & hash | proposed | 2026-12-10 |
| [[projects/skyayda/decisions/0003-tanggal-dokumen-createdate-wib\|0003]] | Tanggal dokumen = `CreateDate` WIB | Deterministik (syarat cache), dokumen resmi tidak berubah tanggal saat diedit | proposed | 2026-12-10 |
| [[projects/skyayda/decisions/0004-nama-file-baru-setiap-edit\|0004]] | Edit = nama file baru, hapus PDF lama setelah commit | Hindari cache browser & file rusak; tidak ada file yatim | proposed | 2026-12-10 |
| [[projects/skyayda/decisions/0005-pembersihan-cache-temp\|0005]] | Bersihkan `Temp/{JenisDok}` saat Preview/Simpan, 1x/jam/pod, file tak dipakai > 1 hari | Tanpa komponen baru | proposed | 2026-12-10 |
