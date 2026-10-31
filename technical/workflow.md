# Workflow Standards

Universal development workflow applied across all projects.

## Branching

- `main` — Production ready, protected
- `develop` — Integration branch (optional)
- Feature branches: `feat/description`
- Fix branches: `fix/description`
- Release branches: `release/vX.Y.Z`

## Commit Messages

```
type(scope): description

[optional body]

[optional footer]
```

Types: `feat`, `fix`, `docs`, `style`, `refactor`, `test`, `chore`, `perf`

## Knowledge Contribution Gate

Apa pun yang masuk ke vault (`patterns/`, `technical/`, `personal/`) wajib lewat gate ini. Berlaku juga untuk agent (architect/coder/reviewer).

1. **Diskusi dulu** — tentukan tujuan, scope, dan mengapa dibutuhkan. Jangan langsung tulis file.
2. **Riset** — cari sumber otoritatif (dokumentasi resmi, paper, buku) + kritik/kontra-pattern. Validasi, jangan dogma.
3. **Tulis** — baru setelah (1) dan (2). Format: pendek, opinionated, ada kapan pakai DAN kapan hindari (pros/cons seimbang).
4. **Validasi lintas project** — pastikan applicable umum, bukan one-off task.

Jangan menambah file tutorial dasar (apa itu JOIN/Index) — agent frontier sudah tahu, cukup rujuk ke standar/decision.

## Code Review

- All changes via PR
- At least 1 approval required
- CI must pass
- Address all comments before merge

## CI/CD Pipeline

```
Push → Lint → Unit Tests → Integration Tests → Build → Deploy (staging)
                                                              ↓
                                                     E2E Tests → Deploy (prod)
```

## Release

- Semantic versioning (MAJOR.MINOR.PATCH)
- Changelog generated from commits
- Tag releases: `v1.2.3`
- Automated via Changeset/Release Please

---

*Source: rules-vault → synced to rules-knowledge-base via Obsidian Git*