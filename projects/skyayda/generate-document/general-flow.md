---
project: SKYAYDA
topic: generate-document
last_verified: 2026-12-14 (api 4de5c6da PR #244 GEFU; 777b273a PR #241 Internal Memo; 18d3af01 lock Create; 36f7a65d PR #238 MRPK; Lampiran b82bce58; branch converter-pdf e878de09)
tags: [skyayda, generate-document, flow]
---

# Generate Document — General Flow

## Invariant (wajib dijaga untuk perubahan baru)

1. Tidak ada kerja non-DB (generate file, HTTP ke converter, push notif) di antara `BeginTransaction` dan `Commit`. → ADR-0001
2. Dokumen dibuat DAN ditulis (byte PDF) ke folder final SEBELUM transaction; transaction hanya berisi query DB; gagal = rollback + hapus file final (atomic). → ADR-0001
3. Generator hanya membaca dari DTO (`DTOs/GenerateDocumentDTO/{JenisDok}DocumentDTO`, sealed class + `init`, hanya field yang dicetak); semua pengambilan data (payload + query DB read-only, connection singkat `using`) ada di builder. → ADR-0002
4. Cache preview di `Generated/Temp/{JenisDok}/{ApiId}_{hash}.pdf` via `IDocumentPreviewCache` (singleton); hash = SHA256(DTO + isi file template) via `DocumentFingerprint`; cache mengembalikan BYTE PDF (bukan path); Preview baru menghapus file cache lain ApiId yang sama (bukan file sementara); tulis ke nama sementara lalu rename (atomic write). → ADR-0002
5. Tanggal dokumen = `CreateDate` (UTC di DB) + 7 jam (WIB, konstanta — tanpa tzdata). → ADR-0003
6. Edit = nama file baru (disimpan ke kolom `filename`); PDF lama dihapus setelah commit. → ADR-0004
7. Dokumen final tidak pernah berada di `Temp/`.

> Sudah dipenuhi: **Lampiran**, **MRPK**, **Internal Memo**; **GEFU** invariant 1, 2, 7 (tanpa cache/Preview). Dokumen lain BELUM (lihat Status) — invariant berlaku untuk perubahan baru.
> Nomor dokumen yang dicetak harus sudah final sebelum generate → reservasi atomic di luar TX (ADR-0006, dipakai MRPK, Internal Memo).
> Invariant 5 hanya untuk dokumen yang mencetak tanggal sistem; Internal Memo mencetak tanggal dari form (`memo_date`).

## Alur dasar

```mermaid
flowchart LR
    T["Template<br/>Templates/{jenis}"] --> G["API isi template<br/>EPPlus / OpenXML / txt"]
    G --> R["File mentah<br/>Generated/{jenis}"]
    R --> C["ConverterPDF<br/>soffice --headless"]
    C --> P["PDF<br/>Generated/{jenis}"]
    P --> D["Download/View<br/>ProposeAydaController.Download"]
```

- Path: `ITemplatePathResolver` / `IGeneratedPathResolver` (config `DocumentStorage:TemplateRoot` / `GeneratedRoot`).
- API kirim nama file saja ke converter → API & converter wajib share volume `Generated/` (`skyayda-volume`; converter hardcode `/app/Generated`, hanya mount path sisi API boleh beda). Folder (`PdfPath`) dikirim dengan pemisah `/` (valid di Windows & Linux).
- Preview dokumen lama: `Generated/Temp`; `ConverterPDFAPI` menghapus PDF bila `pdfPath == "Temp"` (nilai `"Temp/{JenisDok}"` tidak kena → dipakai cache).
- Download/View hanya membaca file dari kolom `filename`; tidak generate.

## Perilaku lintas service (tidak terlihat dari kode API)

| Komponen | Perilaku |
|---|---|
| ConverterPDF (branch `origin/converter-pdf`, `Services/ConverterPDFService.cs`) | Spawn `soffice` baru per request; `WaitForExitAsync` tanpa timeout/kill; ExitCode tidak dicek; selalu return `true`; controller selalu 200; nama PDF = nama input; path = `Generated/{fileType}/{file}` |
| `ConverterPDFAPI` (sisi API) | `new HttpClient()` per call, tanpa timeout (default .NET 100 dtk); gagal hanya terdeteksi via `File.Exists` PDF; detail exception hilang |

Dampak: durasi soffice = durasi connection "idle in transaction" bila generate di dalam TX.

## Folder `Generated/`

| Folder | Isi | Sifat |
|---|---|---|
| `{JenisDok}` (Lampiran, InternalMemo, MRPK, ORS42, OTPPelunasan, MemoPenjualan, AydaMaintenance, GEFU) | Final, nama file di DB | Permanen |
| `Temp` | Preview sekali pakai (dokumen yang belum dimigrasi) | Dihapus setelah dikirim |
| `Temp/{JenisDok}` | Cache `{ApiId}_{hash}.pdf` (maks 1 per ApiId) + file sementara `_{guid}` saat generate | Dihapus oleh Preview baru ApiId sama, atau bila tak dipakai > 1 hari (ADR-0005) |

## Status per dokumen (audit Dapper 2026-12-09)

Hasil audit: 9 TX-HOLD, 3 CONN-HOLD, 29 OK (fokus Dapper; EF tidak diaudit). CONN-HOLD = kerja non-DB saat connection terbuka tanpa TX.

| Dokumen | Generate terjadi di | Kategori | Detail |
|---|---|---|---|
| Lampiran | Service, SEBELUM TX, via cache | OK (pola target) | [[projects/skyayda/generate-document/documents/lampiran\|lampiran]] |
| MRPK | Service, SEBELUM TX, via cache; nomor surat direservasi (ADR-0006) | OK (pola target) | [[projects/skyayda/generate-document/documents/mrpk\|mrpk]] |
| Internal Memo | Service, SEBELUM TX, via cache; nomor surat direservasi (ADR-0006) | OK (pola target) | [[projects/skyayda/generate-document/documents/internal-memo\|internal-memo]] |
| AydaMaintenance create | Service, di dalam TX (+ HTTP converter) | TX-HOLD | — |
| ProposeAyda approval final (GEFU) | Service, SEBELUM TX (tanpa cache, tanpa Preview) | OK | [[projects/skyayda/generate-document/documents/gefu\|gefu]] |
| ProposeAyda ZipAllFile | Service, di dalam TX (tx tanpa `using`) | TX-HOLD | — |
| FirebaseNotification SendNotificationAsync(dto) | Push Firebase di dalam TX | TX-HOLD | — |
| AydaMaintenance Approval / AydaLunas DecideApproval | File IO ringan di dalam TX | TX-HOLD ringan | — |
| ORS42 writer file `.txt` (2 tempat) | Tulis file saat connection terbuka | CONN-HOLD | — |
| Writer file GEFU (tidak dipakai / dead code) | Tulis file saat connection terbuka | CONN-HOLD | — |
| ORS42, RepaymentOTP, SalesMemo | Controller, setelah commit | OK (tanpa kompensasi) | — |

Penerapan pola ke dokumen selain Lampiran, MRPK & Internal Memo BELUM diverifikasi (mis. apakah semua tag bisa dibangun sebelum TX).

## Pola (diterapkan: Lampiran, MRPK, Internal Memo)

```mermaid
sequenceDiagram
    participant UI
    participant API
    participant DB
    participant Cache as Temp/{JenisDok}
    participant Conv as ConverterPDF
    participant Final as Generated/{JenisDok}

    UI->>API: Preview / Simpan (payload sama)
    API->>DB: query read-only (connection singkat)
    API->>API: builder -> DTO -> sidik jari
    API->>Cache: {ApiId}_{hash}.pdf ada? (ada -> touch + baca byte)
    alt belum
        API->>Conv: generate + convert (nama sementara _{guid})
        Conv-->>Cache: {ApiId}_{hash}_{guid}.pdf
        API->>Cache: baca byte -> rename ke {ApiId}_{hash}.pdf -> hapus file cache ApiId lain
    end
    alt Preview
        API-->>UI: PDF (byte)
    else Simpan / Edit
        API->>Final: tulis byte -> {Jenis}_{ApiId}_{ts}_{guid8}.pdf (di luar TX)
        API->>DB: BEGIN TX, INSERT/UPDATE (+filename), COMMIT
        Note over API,DB: gagal -> ROLLBACK + hapus file final
        API->>Final: Edit: hapus PDF lama setelah COMMIT
        API-->>UI: sukses
    end
```

## Checklist migrasi satu jenis dokumen

1. Petakan semua tag template → sumber data (payload / DB). Ada data yang lahir di dalam TX (ID, nomor dokumen)? → ambil lebih dulu (nomor dokumen: `Reserve_DocNo`, contoh MRPK/ADR-0006) atau tinjau ulang.
2. Buat `{JenisDok}DocumentDTO` (hanya field yang dicetak) + builder; satukan fungsi preview & simpan menjadi satu generator berbasis DTO.
3. Bandingkan output preview vs simpan saat ini; tentukan versi acuan.
4. Pakai `DocumentFingerprint` + `IDocumentPreviewCache.GetOrCreateAsync("{JenisDok}", ...)`; tulis byte ke final sebelum TX.
5. Pastikan UPDATE menyimpan `filename` baru (bug Lampiran: dulu tidak).
6. TX Insert diawali `DocumentCreateLock.AcquireAsync(transaction, DocumentType, apiId)`; Create untuk ApiId yang sudah ada ditolak (ADR-0007).
7. Buat `documents/{jenis}.md`, update tabel Status & ADR.
