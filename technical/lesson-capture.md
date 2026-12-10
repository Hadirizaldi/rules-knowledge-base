# Lesson Capture (Knowledge Feedback Loop)

Vault is source of truth but currently one-way (vault → agent). Real lessons learned
while working (bugs fixed, decisions made, anti-patterns found) die in the
conversation. This closes the loop — WITHOUT bloating the vault.

## Core Rule: FLAG, DON'T WRITE
Agents MUST NOT write to the vault directly from a work session. They FLAG a lesson,
then STOP. Only the user (after ACC) decides if it enters the vault.

## Flag Format (agent output, at end of work that produced a lesson)
```
[LESSON] <one line: what was learned>
[SCOPE]  universal | project-specific
[RELEVANT] <existing vault file if it belongs there> | new | none
[WHY]    <why this matters / principle behind it>
```
Then: **STOP. Wait for user ACC before any vault write.**

## User Decision
- `SCOPE=universal` + ACC → goes through Knowledge Contribution Gate (research if needed) → write/merge to vault → commit.
- `SCOPE=project-specific` → do NOT enter the rules/standards folders (`technical/`, `patterns/`, `personal/`, `languages/`). If it documents a project flow or decision, it may go to `projects/{project}/` (flow docs + ADRs, see below) after ACC.
- Rejected → discard.

## `projects/` (project documentation — second brain)
- Purpose: flow docs + decisions per project, so the user and agents can refresh context and safely change a flow later.
- Never `@import`ed — read on demand via `projects/{project}/_index.md` (routing table). No fixed token cost.
- Structure: `_index.md` (routing) · `{feature}/general-flow.md` (current state, Invariants at top, `last_verified` = date + commit) · `{feature}/documents/*.md` (specifics) · `decisions/` (ADRs from `templates/adr-template.md`, 1-line index in `decisions/_index.md`) · `worklog/` (one file per in-progress work: status + checklist + open items, no design repetition; done → status `done`, move to `worklog/archive/`). Claude memory only points to the worklog, never copies it.
- Flow docs describe CURRENT code only; unimplemented design lives in ADRs with `status: proposed`. Changed decision → new ADR that supersedes; never delete old ADRs.
- Write only what code cannot tell (why, invariants, business rules, cross-service behavior, rejected alternatives). No line numbers.
- After implementing a change: update flow doc + ADR status in the same session.

## Why a flag (not auto-capture)
- Prevents vault bloat → keeps @import in CLAUDE.md light → stable fixed token cost.
- Separates universal (applies across projects) from one-off (project quirk that would mislead agents elsewhere).
- Reinforces the user's own learning: explicit ACC = "I understand & want to keep this".

## Anti-bloat guards
- Only universal lessons enter the rules/standards folders; project knowledge goes to `projects/` only.
- Before writing, check for duplication — merge into existing file (DRY), don't create new.
- Curate periodically: merge/remove redundant entries.

---
*Source: designed with user — filter-first knowledge loop, not auto-capture*
