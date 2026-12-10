---
date: 2026-12-10
decision: 1x generate dipakai Preview & Simpan via cache {ApiId}_{hash}; hanya preview terakhir per dokumen yang disimpan
status: accepted
area: generate-document
tags: [skyayda, adr, generate-document]
---

## Context
Preview dan Simpan masing-masing generate + convert untuk payload yang sama (2x soffice). Preview & Simpan sejajar (user bisa Simpan tanpa Preview). Isi PDF hanya ditentukan oleh data yang dicetak + template + tanggal. Dalam satu sesi pengisian form, hanya preview TERAKHIR yang valid; preview sebelumnya tidak boleh menumpuk.

## Decision
- Builder (payload + query DB read-only) → `{JenisDok}DocumentDTO` di `DTOs/GenerateDocumentDTO/` (sealed class + `{ get; init; }`, immutable, bentuk ikut payload) berisi persis data yang dicetak. Generator HANYA membaca model; Preview & Simpan memakai builder + generator yang sama.
- Sidik jari = SHA256(JSON model + isi file template).
- Cache: `Generated/Temp/{JenisDok}/{ApiId}_{hash}.pdf`. ApiId = kunci sesi (asumsi: 1 ApiId = 1 dokumen jenis ini). Pemisah `_` wajib (hapus `12_*` tidak kena `123_*`).
- Preview: cache ada → perbarui LastWriteTime → baca isi → kirim. Belum ada → generate ke nama sementara → baca isi → pindah ke nama cache → hapus file cache `{ApiId}_{64 hex}.pdf` LAIN → kirim. Cache mengembalikan ISI PDF (byte), bukan path: file yang dihapus request lain setelah dibaca tidak berpengaruh.
- Hapus "lain" hanya file cache jadi; file sementara `_{guid}` milik request lain yang sedang berjalan tidak disentuh (dibersihkan ADR-0005).
- Atomic write: generate ke nama sementara unik (`{ApiId}_{hash}_{guid}.xlsx` → `.pdf`), lalu `File.Move(..., overwrite: true)` ke `{ApiId}_{hash}.pdf`. Mencegah file rusak saat dua generate data sama berjalan bersamaan (double click, dua tab, dua user). Tidak perlu perubahan di repo converter (converter menamai PDF = nama input).
- `ConvertToPDF(..., "Temp/{JenisDok}")` tidak kena aturan hapus `pdfPath == "Temp"` → beri komentar (perilaku tersirat).

## Consequences
### Positive
- Preview → Simpan = 1x generate; Preview berulang tanpa ubah data = 1x.
- Maksimal 1 file preview per dokumen di Temp.
- Preview identik dengan hasil Simpan; duplikasi fungsi preview/simpan hilang.
- Template / data DB berubah → hash berubah → generate ulang (tidak ada preview basi).
### Negative
- Kembali ke data versi lama → generate ulang (versi lama sudah dihapus).
- Dua user preview ApiId sama bersamaan → saling menghapus preview → generate ulang (tanpa error).
- Refactor: satukan fungsi generate, ubah pemanggil. Code review wajib jaga: generator dilarang baca data di luar model.
- Asumsi 1 ApiId = 1 dokumen: bila bisnis berubah, kunci sesi harus diganti (mis. DaId).

## Alternatives Considered
1. **Hash seluruh request** — ditolak: server mengubah `Header.Filename` saat Simpan → hash selalu beda.
2. **Daftar field manual** — ditolak: dua tempat harus sinkron; lupa update → dokumen resmi salah.
3. **Token preview dikirim ulang saat Simpan** — ditolak: Simpan bisa tanpa Preview.
4. **Lazy generate saat View** — ditolak: dokumen hampir pasti dibuka.
5. **Nama cache hanya `{hash}` (tanpa ApiId)** — ditolak: preview tidak valid menumpuk sampai pembersihan 1 hari.
6. **Hapus preview tidak valid saat Simpan** — ditolak: tetap menumpuk selama sesi & bila tidak jadi Simpan.
7. **`record` untuk model** — tidak dipilih: konvensi project `class`; `init` memberi immutability yang sama.

## Related
- [[projects/skyayda/decisions/0001-generate-sebelum-transaction|ADR-0001]], [[projects/skyayda/decisions/0003-tanggal-dokumen-createdate-wib|ADR-0003]], [[projects/skyayda/decisions/0005-pembersihan-cache-temp|ADR-0005]]
