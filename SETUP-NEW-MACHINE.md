# Claude Code "Otak Kedua" — Setup Guide

Panduan replikasi sistem Claude Code + Obsidian vault ke device baru (Windows / Linux / macOS).
Semua konfigurasi Claude ada di vault ini — `~/.claude/` hanya berisi link ke sini.

**Prasyarat:**
- Claude Code CLI sudah terinstall
- Git + SSH key sudah configured ke GitHub (Windows: pakai Git Bash)
- Obsidian (opsional, untuk edit vault via GUI)
- CLIProxyAPI binary (jika pakai proxy provider)

---

## Untuk AI Agent (Claude / AI lain yang menjalankan setup ini)

User sudah clone vault ke `~/rules-knowledge-base` lalu meminta kamu menjalankan setup. Ikuti persis:

1. Pastikan vault ada di `~/rules-knowledge-base` (bukan lokasi lain). Jika tidak ada → STOP, minta user clone dulu.
2. Jalankan `bash ~/rules-knowledge-base/claude/setup.sh` (Windows: dari Git Bash). Laporkan output-nya apa adanya.
3. **Token:** JANGAN minta, baca, tampilkan, atau tulis `ANTHROPIC_AUTH_TOKEN` maupun `CONTEXT7_API_KEY`. Minta user mengisi `<FILL_IN_TOKEN>` dan `<FILL_IN_CONTEXT7_KEY>` di `~/.claude/settings.json` sendiri.
4. **Plugin:** cek sintaks perintah install plugin yang berlaku (`claude --help` / dokumentasi) sebelum menjalankan. Contoh di bagian 4 belum tentu sesuai versi terbaru.
5. **Verifikasi:** `ls -la ~/.claude` → `rules` dan `agents` harus berupa link (`->`) ke vault; `cat ~/.claude/CLAUDE.md` harus berisi `@~/rules-knowledge-base/claude/CLAUDE.md`.
6. Beri tahu user: rule dan agent baru berlaku di **sesi Claude Code baru**.

Larangan:
- **JANGAN** `rm -rf ~/.claude/rules/*` atau `~/.claude/agents/*` — itu menghapus file asli di vault. Untuk melepas link: `rmdir` (Windows) / `rm` tanpa `-r` (Linux/macOS), atau cukup jalankan ulang `setup.sh`.
- **JANGAN** edit file lewat `~/.claude/rules|agents` — edit di vault.
- **JANGAN** commit `~/.claude/settings.json` atau file apa pun yang berisi token.
- **JANGAN** ubah isi vault (rules, agents, CLAUDE.md) sebagai bagian dari setup.

---

## 1. Clone Vault — lokasi WAJIB `~/rules-knowledge-base`

Semua `@import` memakai path `@~/rules-knowledge-base/...`, jadi lokasinya harus sama di semua device.

```bash
git clone git@github.com:Hadirizaldi/rules-knowledge-base.git ~/rules-knowledge-base
```

> [!note] Host SSH
> Jika SSH config memakai alias (mis. `github-personal`), ganti `github.com` dengan alias tersebut.
> Setelah clone, bisa minta Claude: *"Baca `~/rules-knowledge-base/SETUP-NEW-MACHINE.md` dan jalankan setup-nya. Token saya isi sendiri."*

## 2. Jalankan Setup

```bash
bash ~/rules-knowledge-base/claude/setup.sh
```

Script ini (aman dijalankan berulang):
- `~/.claude/CLAUDE.md` → 1 baris `@~/rules-knowledge-base/claude/CLAUDE.md`
- `~/.claude/rules/` → link ke `technical/path-scoped/`
- `~/.claude/agents/` → link ke `claude/agents/`
- `~/.claude/settings.json` → disalin dari `claude/settings.example.json` (hanya jika belum ada)
- File/folder lama yang bukan link di-backup ke `*.bak-<timestamp>`

Link = junction di Windows (tanpa admin), symlink di Linux/macOS.

## 3. Isi Token

Edit `~/.claude/settings.json`, ganti `<FILL_IN_TOKEN>` dengan auth token. Sesuaikan `ANTHROPIC_BASE_URL` jika proxy berbeda.

Ganti juga `<FILL_IN_CONTEXT7_KEY>` dengan API key Context7 (dashboard: context7.com), atau hapus baris itu jika tidak pakai key. Jangan biarkan placeholder — akan terkirim sebagai key. Context7 cukup dari plugin; jangan tambah MCP server `context7` terpisah (duplikat tool, boros token).

> [!warning] Jangan commit `settings.json`. Yang ada di vault hanya `settings.example.json` tanpa token.

## 4. Install Plugins

Install semua plugin yang ada di `enabledPlugins` pada `settings.json` (saat ini: postman, superpowers, context7), contoh:

```bash
claude plugins install superpowers --marketplace claude-plugins-official
claude plugins install context7 --marketplace claude-plugins-official
```

## 5. Verifikasi

```bash
ls ~/.claude/rules/    # sql-standards-detail.md, testing-detail.md
ls ~/.claude/agents/   # architect, coder, fixer, researcher, reviewer, tester
cat ~/.claude/CLAUDE.md
```

Di sesi Claude Code, jalankan `/context all` → pastikan `CLAUDE.md` dan file vault muncul di Memory files.

---

## Struktur

```
~/rules-knowledge-base/                 ← vault (Obsidian + GitHub), single source of truth
├── technical/                          ← isi aturan
│   ├── *.md                            ← core, di-@import CLAUDE.md (selalu dimuat)
│   └── path-scoped/                    ← = ~/.claude/rules (dimuat saat file cocok disentuh)
├── personal/  patterns/  templates/    ← isi aturan / referensi
├── learning/                           ← catatan belajar (TIDAK dimuat ke Claude)
└── claude/                             ← konfigurasi Claude
    ├── CLAUDE.md                       ← instruksi global
    ├── agents/                         ← = ~/.claude/agents
    ├── settings.example.json
    └── setup.sh

~/.claude/
├── CLAUDE.md        → @~/rules-knowledge-base/claude/CLAUDE.md
├── rules/           → link ke technical/path-scoped/
├── agents/          → link ke claude/agents/
├── settings.json    ← lokal per device (berisi token)
└── projects/<hash>/memory/  ← memory per project, lokal per device
```

## Aturan Menambah Rule

| Kebutuhan | Taruh di | Cara dimuat |
|---|---|---|
| Selalu berlaku | `technical/` atau `personal/` | Tambah `@~/rules-knowledge-base/...` di `claude/CLAUDE.md` |
| Hanya saat file tertentu disentuh | `technical/path-scoped/` | Frontmatter `paths:` + **isi ditulis langsung** |
| Catatan belajar | `learning/` | Tidak dimuat |

> [!warning] Jangan pakai `@import` di dalam file `path-scoped/`
> File yang di-import dari rule path-scoped dimuat sejak awal sesi — `paths:` jadi tidak berlaku.

---

## Per-Project (Opsional)

```bash
cd /path/to/your/project
ln -s ~/rules-knowledge-base .standards
```

## Pipeline Flow

```
@architect → brainstorm → ACC
    ↓
@coder → present approach → ACC → implement
    ↓
@tester → run tests → report
    ↓
@fixer → auto-fix (max 3) → escalate if fail
    ↓
@reviewer → security + quality → ACC → commit/PR
```

Setiap stage: STOP di gate, tunggu ACC dari user.
