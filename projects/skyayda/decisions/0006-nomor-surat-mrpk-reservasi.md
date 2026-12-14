---
date: 2026-12-11
decision: Nomor surat MRPK saat Create direservasi atomic sebelum generate; Edit memakai nomor dari payload
status: accepted
area: generate-document
tags: [skyayda, adr, generate-document, mrpk]
---

## Context
- Nomor surat MRPK (`letter_no`) dicetak di PDF. ADR-0001 mewajibkan PDF dibuat sebelum TX, padahal nomor selama ini lahir DI DALAM TX (`Get_MasterDocument` → `Generate_DocNo` → `Update_MasterDocument`).
- `Get_MasterDocument` membaca `last_seq` tanpa lock → 2 Create bersamaan bisa mendapat nomor sama.
- FE mengisi awal nomor dari `GET Propose/GenerateDocNo` (hanya perkiraan `last_seq + 1`, tidak memesan) → 2 user yang membuka form bersamaan melihat nomor sama; ini tidak bisa dicegah di tampilan.
- User boleh mengubah nomor (format bebas, tidak dikunci). Saat Create, kode lama menimpa nilai payload dengan nomor sistem; saat Edit, nilai payload dipakai.

## Decision
1. Create: sebelum generate (setelah validasi), reservasi nomor dengan satu statement atomic `UPDATE skyayda.master_document SET last_seq = last_seq + 1 WHERE document = 'MRPK' RETURNING last_seq, ...` (`Reserve_DocNo`). Nomor diformat dengan `Format_DocNo(param, seq, dt)`, hasil pemecahan `Generate_DocNo` (isi & padding dipindah apa adanya; `Generate_DocNo` tetap untuk pemakai lain).
2. Create: `letterNo` dari payload diabaikan (perilaku lama dipertahankan).
3. Edit: `letterNo` dari payload, tidak dikunci.
4. Nomor boleh loncat: reservasi yang diikuti kegagalan generate/TX menghanguskan nomor itu.
5. `{{MMyy}}` tetap UTC, sama dengan `GenerateDocNo`, agar perkiraan di form = nomor final.

## Consequences
### Positive
- Tidak ada nomor kembar dari sistem (pemanggil bersamaan diantrekan lock row; lock langsung lepas).
- PDF dibuat sebelum TX dengan nomor final (memenuhi ADR-0001).
- Kasus normal: nomor reservasi = perkiraan di form → Preview = PDF final, cache kena.
### Negative
- Nomor bisa loncat saat gagal.
- Bila ada Create lain di antara buka form dan Simpan, nomor final ≠ nomor di Preview (sama seperti sebelumnya).
- Nomor yang diketik user saat Create tetap diabaikan; ubah lewat Edit.

## Alternatives Considered
1. **Create memakai `letterNo` dari payload** — ditolak: jendela nomor kembar melebar dari milidetik (di dalam TX) menjadi menit (buka form → Simpan), karena nomor di form hanya perkiraan. Bisa dipertimbangkan lagi bila ada unique constraint `letter_no`.
2. **Reservasi saat autofill / buka halaman** — ditolak: setiap buka/refresh/batal menghanguskan nomor; `GenerateDocNo` dipakai dokumen lain.
3. **`RETURNING last_seq - 1` agar `Generate_DocNo` dipakai apa adanya** — ditolak: nilai `lastSeq` tidak lagi sama dengan isi DB, membingungkan, rawan off-by-one.
4. **Helper format nomor baru terpisah** — ditolak: logika format nomor menjadi 2 tempat.
5. **Nomor tetap dibuat di dalam TX** — ditolak: PDF harus dibuat di dalam TX (melanggar ADR-0001).

## Related
- [[projects/skyayda/decisions/0001-generate-sebelum-transaction|ADR-0001]]
- [[projects/skyayda/worklog/archive/2026-12-mrpk-preview-cache|Worklog MRPK (arsip)]]
