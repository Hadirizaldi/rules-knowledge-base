---
date: 2026-12-10
decision: Edit menghasilkan nama file baru; PDF lama dihapus setelah commit
status: accepted
area: generate-document
tags: [skyayda, adr, generate-document]
---

## Context
`UpdateDocument` membuat nama file baru (`{Jenis}_{ApiId}_{timestamp}`; target: `+ _{guid 8 hex}`, lihat ADR-0001) tiap Edit tapi tidak pernah menghapus PDF lama → file yatim menumpuk di `Generated/{JenisDok}`.

## Decision
1. Baca `Filename` lama dari DB sebelum TX.
2. Generate/ambil cache → TX: UPDATE (Filename baru) + copy → COMMIT (ADR-0001).
3. Setelah COMMIT berhasil → hapus PDF lama. Gagal hapus → hanya file yatim, data tetap benar.

## Consequences
### Positive
- Tidak ada file yatim (kecuali gagal hapus).
- Bila TX gagal, PDF lama utuh dan DB masih menunjuk PDF lama.
- Tidak ada risiko browser/proxy menampilkan versi lama dari cache.
### Negative
- Satu langkah tambahan (baca nama lama + hapus).

## Alternatives Considered
1. **Nama tetap per dokumen, ditimpa** — ditolak: cache browser/proxy menampilkan versi lama; file bisa rusak/tidak sesuai DB bila generate gagal di tengah.

## Related
- [[projects/skyayda/decisions/0001-generate-sebelum-transaction|ADR-0001]]
