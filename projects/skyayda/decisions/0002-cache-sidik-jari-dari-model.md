---
date: 2026-12-10
decision: 1x generate dipakai bersama Preview & Simpan via cache sidik jari dari model input generator
status: proposed
tags: [skyayda, adr, generate-document]
---

## Context
Preview dan Simpan masing-masing generate + convert untuk payload yang sama (2x soffice). Preview & Simpan sejajar (user bisa Simpan tanpa Preview), jadi tidak bisa mengandalkan urutan/token. Isi PDF hanya ditentukan oleh data yang dicetak + template + tanggal.

## Decision
- Builder (payload + query DB read-only) → `{JenisDok}DocModel` berisi persis data yang dicetak.
- Generator HANYA membaca model. Preview & Simpan memakai builder + generator yang sama.
- Sidik jari = SHA256(JSON model + isi file template).
- Cache: `Generated/Temp/{JenisDok}/{sidikjari}.pdf`. Preview: ada → kirim, belum → generate & simpan. Simpan: ada → copy (ADR-0001), belum → generate.
- `ConvertToPDF(..., "Temp/{JenisDok}")` tidak kena aturan hapus `pdfPath == "Temp"` → beri komentar (perilaku tersirat).

## Consequences
### Positive
- Preview → Simpan = 1x generate; Preview berulang tanpa ubah data = 1x.
- Preview dijamin identik dengan hasil Simpan; duplikasi fungsi preview/simpan hilang.
- Template berubah / data DB berubah (mis. approval) → hash berubah → otomatis generate ulang (tidak ada preview basi).
### Negative
- Refactor: satukan fungsi generate, ubah pemanggil.
- Aturan wajib dijaga di code review: generator dilarang baca data di luar model (`DateTime.Now`, query DB).
- Biaya kecil: baca file template untuk hash tiap request.

## Alternatives Considered
1. **Hash seluruh request** — ditolak: server mengubah `Header.Filename` saat Simpan → hash selalu beda; field tak tercetak ikut mempengaruhi.
2. **Daftar field manual** — ditolak: dua tempat harus sinkron; lupa update → dokumen resmi berisi data salah.
3. **Token preview dikirim ulang saat Simpan** — ditolak: Simpan bisa tanpa Preview; risiko data preview ≠ data simpan.
4. **Lazy generate saat View** — ditolak: dokumen hampir pasti dibuka; tidak mengurangi generate.

## Related
- [[projects/skyayda/decisions/0001-generate-sebelum-transaction|ADR-0001]], [[projects/skyayda/decisions/0003-tanggal-dokumen-createdate-wib|ADR-0003]], [[projects/skyayda/decisions/0005-pembersihan-cache-temp|ADR-0005]]
