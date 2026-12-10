---
project: SKYAYDA
topic: generate-document
last_verified: 2026-12-10 (api 37ec86cc, branch converter-pdf e878de09)
tags: [skyayda, generate-document, flow]
---

# Generate Document — General Flow

## Invariant (wajib dijaga untuk perubahan baru)

1. Tidak ada kerja non-DB (generate file, HTTP ke converter, push notif) di antara `BeginTransaction` dan `Commit`. → ADR-0001
2. Dokumen dibuat DAN di-copy ke folder final SEBELUM transaction; transaction hanya berisi query DB; gagal = rollback + hapus file final (atomic). → ADR-0001
3. Generator hanya membaca dari model (class + `init`, immutable); semua pengambilan data (payload + query DB read-only, connection singkat `using`) ada di builder. → ADR-0002
4. Cache preview di `Generated/Temp/{JenisDok}/{ApiId}_{hash}.pdf`; hash = SHA256(model + isi file template); Preview baru menghapus preview lama ApiId yang sama; tulis ke nama sementara lalu rename (atomic write). → ADR-0002
5. Tanggal dokumen = `CreateDate` dikonversi ke WIB (disimpan UTC di DB). → ADR-0003
6. Edit = nama file baru; PDF lama dihapus setelah commit. → ADR-0004
7. Dokumen final tidak pernah berada di `Temp/`.

> Kode saat ini BELUM sepenuhnya memenuhi invariant 1–6 (lihat Status). Invariant berlaku untuk perubahan baru; ADR terkait masih `proposed`.

## Alur saat ini

```mermaid
flowchart LR
    T["Template<br/>Templates/{jenis}"] --> G["API isi template<br/>EPPlus / OpenXML / txt"]
    G --> R["File mentah<br/>Generated/{jenis}"]
    R --> C["ConverterPDF<br/>soffice --headless"]
    C --> P["PDF<br/>Generated/{jenis}"]
    P --> D["Download/View<br/>ProposeAydaController.Download"]
```

- Path: `ITemplatePathResolver` / `IGeneratedPathResolver` (config `DocumentStorage:TemplateRoot` / `GeneratedRoot`).
- API kirim nama file saja ke converter → API & converter wajib share volume `Generated/`.
- Preview: `Generated/Temp`; `ConverterPDFAPI` menghapus PDF bila `pdfPath == "Temp"` (nilai `"Temp/{JenisDok}"` tidak kena).
- Download hanya membaca file; tidak generate.

## Perilaku lintas service (tidak terlihat dari kode API)

| Komponen | Perilaku |
|---|---|
| ConverterPDF (branch `origin/converter-pdf`, `Services/ConverterPDFService.cs`) | Spawn `soffice` baru per request; `WaitForExitAsync` tanpa timeout/kill; ExitCode tidak dicek; selalu return `true`; controller selalu 200 |
| `ConverterPDFAPI` (sisi API) | `new HttpClient()` per call, tanpa timeout (default .NET 100 dtk); gagal hanya terdeteksi via `File.Exists` PDF; detail exception hilang |

Dampak: durasi soffice = durasi connection "idle in transaction" bila generate di dalam TX.

## Folder `Generated/`

| Folder | Isi | Sifat |
|---|---|---|
| `{JenisDok}` (Lampiran, InternalMemo, MRPK, ORS42, OTPPelunasan, MemoPenjualan, AydaMaintenance, GEFU) | Final, nama file di DB | Permanen |
| `Temp` | Preview sekali pakai | Dihapus setelah dikirim |
| `Temp/{JenisDok}` | Cache preview `{ApiId}_{hash}.pdf`, maks 1 per dokumen (target, ADR-0002) | Dihapus oleh Preview baru ApiId sama, atau bila tak dipakai > 1 hari (ADR-0005) |

## Status per dokumen (audit Dapper 2026-12-09)

| Dokumen | Generate terjadi di | Kategori | Detail |
|---|---|---|---|
| Lampiran | Service, di dalam TX (+ HTTP converter) | TX-HOLD | [[projects/skyayda/generate-document/documents/lampiran\|lampiran]] |
| AydaMaintenance create | Service, di dalam TX (+ HTTP converter) | TX-HOLD | — |
| ProposeAyda approval final (GEFU) | Service, di dalam TX (+ HTTP converter) | TX-HOLD | — |
| ProposeAyda ZipAllFile | Service, di dalam TX (tx tanpa `using`) | TX-HOLD | — |
| FirebaseNotification SendNotificationAsync(dto) | Push Firebase di dalam TX | TX-HOLD | — |
| AydaMaintenance Approval / MRPK Create / AydaLunas DecideApproval | File IO ringan di dalam TX | TX-HOLD ringan | — |
| InternalMemo, MRPK, ORS42, RepaymentOTP, SalesMemo | Controller, setelah commit | OK (hanya MRPK punya kompensasi) | — |

Penerapan pola target ke dokumen selain Lampiran BELUM diverifikasi (mis. apakah semua tag bisa dibangun sebelum TX).

## Pola target (ringkas)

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
    API->>API: builder -> model -> sidik jari
    API->>Cache: {ApiId}_{hash}.pdf ada?
    alt belum
        API->>Conv: generate + convert (nama sementara _{guid})
        Conv-->>Cache: {ApiId}_{hash}_{guid}.pdf
        API->>Cache: rename -> {ApiId}_{hash}.pdf, hapus {ApiId}_* lain
    end
    alt Preview
        API-->>UI: PDF
    else Simpan
        API->>Final: COPY {ApiId}_{hash}.pdf -> nama final (di luar TX)
        API->>DB: BEGIN TX, INSERT/UPDATE, COMMIT
        Note over API,DB: gagal -> ROLLBACK + hapus file final
        API-->>UI: sukses
    end
```

## Checklist migrasi satu jenis dokumen

1. Petakan semua tag template → sumber data (payload / DB). Ada data yang lahir di dalam TX (ID, nomor dokumen)? → ambil lebih dulu (sequence) atau tinjau ulang.
2. Satukan fungsi preview & simpan menjadi satu generator berbasis model.
3. Bandingkan output preview vs simpan saat ini; tentukan versi acuan.
4. Terapkan alur target + cache `Temp/{JenisDok}` + pembersihan.
5. Buat `documents/{jenis}.md`, update tabel Status & ADR.
