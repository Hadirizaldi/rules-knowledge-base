---
date: 2026-12-10
decision: Pembersihan Temp/{JenisDok} sebagai jaring pengaman - saat Preview/Simpan, maks 1x/jam/pod, file tak dipakai > 1 hari
status: accepted
area: generate-document
tags: [skyayda, adr, generate-document]
---

## Context
Preview tidak valid sudah dihapus saat Preview (ADR-0002), tapi tetap ada sisa: preview yang tidak pernah disimpan, cache versi tersimpan (ADR-0001), file yang gagal dihapus, file sementara (`_{guid}`) dari generate yang terputus.

## Decision
- Dijalankan di jalur Preview/Simpan, dibatasi 1x/jam per jenis dokumen via ticks di `ConcurrentDictionary` + `TryUpdate` (compare-and-swap: cek + catat atomik; cegah race dua request bersamaan). `DocumentPreviewCache` singleton → field instance cukup, tidak perlu `static`.
- Hapus semua file di `Temp/{JenisDok}` yang tidak dipakai > 1 hari. Cache dipakai → `File.SetLastWriteTimeUtc` (terhitung muda).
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
