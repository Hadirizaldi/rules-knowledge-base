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
- `SCOPE=project-specific` → do NOT enter the rules/standards folders (`technical/`, `patterns/`, `personal/`, `languages/`). If it documents a project flow or decision, it may go to `projects/{project}/` (flow docs + ADRs) after ACC.
- Rejected → discard.

Project documentation (`projects/`: structure, ADR, worklog conventions) → use skill `vault-doc`.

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
