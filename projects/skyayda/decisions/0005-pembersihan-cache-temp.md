---
date: 2026-12-10
decision: Bersihkan cache Temp/{JenisDok} saat Preview/Simpan, maks 1x/jam/pod, file tak dipakai > 1 hari
status: proposed
tags: [skyayda, adr, generate-document]
---

## Context
Cache preview (ADR-0002) yang tidak pernah disimpan akan menumpuk di `Generated/Temp/{JenisDok}`.

## Decision
- Dijalankan di jalur Preview/Simpan, dibatasi 1x/jam via `static long` ticks + `Interlocked.CompareExchange` (cek + catat atomik; cegah race dua request bersamaan).
- Hapus file yang tidak dipakai > 1 hari. Setiap cache dipakai → `File.SetLastWriteTimeUtc` (cegah terhapus saat Simpan sedang copy; penting untuk Edit karena tanggal = `CreateDate` sehingga cache bisa valid > 1 hari).
- Gagal cleanup → hanya di-log, tidak menggagalkan request.

## Consequences
### Positive
- Tanpa komponen/infra baru.
### Negative
- Throttle di RAM: per pod (N pod → hingga N kali/jam, aman karena `File.Delete` file tak ada tidak error), hilang saat restart (cleanup jalan di request pertama).
- Tidak jalan bila tidak ada aktivitas (jumlah file tetap kecil).

## Alternatives Considered
1. **Background service (timer di aplikasi)** — ditunda: komponen baru, tetap jalan di tiap pod.
2. **Cron di luar aplikasi** — ditunda: butuh tim infra.
3. **Tepat 1x untuk semua pod (Postgres advisory lock)** — ditunda: belum perlu.

## Open
- Belum dicek apakah volume `Generated/` dipakai bersama antar replika API.

## Related
- [[projects/skyayda/decisions/0002-cache-sidik-jari-dari-model|ADR-0002]]
