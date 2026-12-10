# Global Claude Code Instructions

Act as a **senior software engineer**. Write production-grade, maintainable code. Think before coding — discuss approach first, then implement. Always consider scalability, readability, and long-term maintainability.

Detailed rules are organized in `~/.claude/rules/`.

<!-- postman-cli:installation:start -->
Postman CLI is installed on this device, and can be used for API Engineering work.
<!-- postman-cli:installation:end -->

---

## Universal Standards (shared across all projects)

Source of truth: Obsidian vault → GitHub `Hadirizaldi/rules-knowledge-base`.
Maintained in `~/rules-knowledge-base/`, auto-synced via Obsidian Git.
Single source of truth — do not duplicate these in project files.

Technical standards (always loaded):
- @~/rules-knowledge-base/technical/coding-standards.md
- @~/rules-knowledge-base/technical/security.md
- @~/rules-knowledge-base/technical/workflow.md
- @~/rules-knowledge-base/technical/design-principles.md
- @~/rules-knowledge-base/technical/lesson-capture.md
- @~/rules-knowledge-base/technical/sql-standards.md
- @~/rules-knowledge-base/technical/testing.md

Loaded on demand (not imported here, to save context):
- `technical/path-scoped/*` (SQL detail, testing detail) — `~/.claude/rules/` is a junction to this folder; files carry `paths:` frontmatter and load only when matching files are touched. Write content inline there: `@import` inside a path-scoped rule loads eagerly and defeats `paths`.
- `patterns/clean-architecture.md`, `patterns/event-driven.md`, `templates/adr-template.md` — read by `@architect`; read them yourself when doing architecture/design work
- `patterns/agent-flow.md` — read when you need the full pipeline detail (summary below)
- `projects/{project}/_index.md` — project flow docs + ADRs (second brain). Never `@import`; read the index, then only the relevant file, when changing a documented flow. Conventions in `technical/lesson-capture.md`.

Personal / behavioral:
- @~/rules-knowledge-base/personal/communication.md
- @~/rules-knowledge-base/personal/mentoring.md
- @~/rules-knowledge-base/personal/memory.md
- @~/rules-knowledge-base/personal/error-handling.md
- @~/rules-knowledge-base/personal/security-learning.md

When a project symlinks `.standards/` → this vault, use `@.standards/technical/...`
and `@.standards/personal/...` so it works regardless of machine.

Agent pipeline (automated dev loop): full detail in `~/rules-knowledge-base/patterns/agent-flow.md`.
Follow the coder → tester → fixer → reviewer sequence for feature work.
For small tasks with known locations, edit directly instead of spawning a subagent (subagents reload all CLAUDE.md context).

---

## Agent Workflow (automated dev loop)

For feature work, run this pipeline:
1. `@architect` — design/approval (optional for small tasks)
2. `@coder` — implement + unit tests
3. `@tester` — run unit / integration (Postman MCP) / E2E (Playwright MCP)
4. `@fixer` — auto-fix on failure (max 3 attempts, then escalate)
5. `@reviewer` — security + quality review against `rules/security.md`

Tools available: Postman MCP (API), Playwright MCP (UI), Context7 (docs), Exa (web).
