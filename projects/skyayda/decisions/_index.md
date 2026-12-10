---
project: SKYAYDA
tags: [skyayda, adr, index]
---

# SKYAYDA — Decisions (ADR)

Buka ADR lengkap hanya saat akan MENGUBAH keputusan terkait. Saat menyentuh satu fitur/flow, filter baris berdasarkan kolom Area (= folder fitur di `projects/skyayda/`).

| ADR | Area | Keputusan | Alasan singkat | Status | Tanggal |
|---|---|---|---|---|---|
| [[projects/skyayda/decisions/0001-generate-sebelum-transaction\|0001]] | generate-document | Generate + tulis byte PDF ke final sebelum TX; TX = query saja; gagal = rollback + hapus file final | Atomic tanpa menahan connection; Simpan kebal dari preview lain | accepted | 2026-12-10 |
| [[projects/skyayda/decisions/0002-cache-sidik-jari-dari-model\|0002]] | generate-document | Cache `Temp/{JenisDok}/{ApiId}_{hash}.pdf`; Preview baru hapus preview lama ApiId sama; atomic write (tmp + rename) | 1x generate Preview & Simpan; hanya preview terakhir disimpan; file tidak rusak saat klik bersamaan | accepted | 2026-12-10 |
| [[projects/skyayda/decisions/0003-tanggal-dokumen-createdate-wib\|0003]] | generate-document | Tanggal dokumen = `CreateDate` WIB | Deterministik (syarat cache), dokumen resmi tidak berubah tanggal saat diedit | accepted | 2026-12-10 |
| [[projects/skyayda/decisions/0004-nama-file-baru-setiap-edit\|0004]] | generate-document | Edit = nama file baru, hapus PDF lama setelah commit | Hindari cache browser & file rusak; tidak ada file yatim | accepted | 2026-12-10 |
| [[projects/skyayda/decisions/0005-pembersihan-cache-temp\|0005]] | generate-document | Jaring pengaman: bersihkan `Temp/{JenisDok}` saat Preview/Simpan, 1x/jam/pod, file tak dipakai > 1 hari | Sisa yang lolos ADR-0002; tanpa komponen baru | accepted | 2026-12-10 |
