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
| [[projects/skyayda/decisions/0006-nomor-surat-mrpk-reservasi\|0006]] | generate-document | MRPK Create: reservasi nomor surat atomic sebelum generate (payload diabaikan, boleh loncat); Edit: nomor dari payload | Nomor final ada sebelum TX (ADR-0001); tidak ada nomor kembar dari sistem | accepted | 2026-12-11 |
| [[projects/skyayda/decisions/0007-lock-create-per-apiid\|0007]] | generate-document | Create per ApiId diawali advisory lock (`DocumentCreateLock`); Create untuk ApiId yang sudah punya dokumen ditolak (klik pertama menang) | Cegah dokumen ganda dari double click tanpa ubah skema | accepted | 2026-12-11 |
| [[projects/skyayda/decisions/0008-cci-lookup-terpisah-jalur-baca\|0008]] | propose-ayda | cci hanya lewat `CaseInfoRepository` (LIMIT 1), dipakai jalur baca (GetByID/Details); jalur aksi tanpa cci; list jangan lookup per baris | Konsisten, approval tidak bergantung FDW, plan FDW stabil | accepted | 2026-12-14 |
| [[projects/skyayda/decisions/0009-submit-propose-update-bersyarat\|0009]] | propose-ayda | Submit: UPDATE bersyarat `sts_approval < SUBMIT`, 0 baris = ditolak; comgen dibaca sebelum TX; jalur aksi pakai query status ringan; sisa GEFU di Submit dihapus | Cegah approval ganda dari double submit tanpa lock/skema; Submit tidak gagal karena config yang tak dipakai | accepted (sebagian diganti 0010) | 2026-12-14 |
| [[projects/skyayda/decisions/0010-propose-status-policy\|0010]] | propose-ayda | `ProposeStatusPolicy` (Domain) + `ProposeStatusProvider` (comgen per request); Submit `= ANY(REJECT, DRAFT)`, Send2Ayda hanya APPROVE + UPDATE bersyarat; cek status di service | Aturan status di satu tempat, tidak bergantung urutan angka; cegah kirim sebelum approve & insert AYDA ganda | accepted | 2026-12-14 |
