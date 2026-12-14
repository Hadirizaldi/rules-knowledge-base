---
name: vault-doc
description: Use when reading or writing project documentation in ~/rules-knowledge-base/projects/ (flow docs, ADRs, worklog) — e.g. before changing a documented flow, after implementing a change to it, or when the user asks to document a feature/decision.
---

# Project Documentation (`projects/` — second brain)

Purpose: flow docs + decisions per project, so the user and agents can refresh context and safely change a flow later.

## Reading
- Never `@import`. Read `projects/{project}/_index.md` (routing table) first, then ONLY the relevant file.
- ADRs: read `decisions/_index.md`, filter by the Area column; open a full ADR only when about to CHANGE that decision.

## Structure
- `_index.md` — routing table + active worklog pointer.
- `{feature}/general-flow.md` — current state; Invariants at top; `last_verified` = date + commit.
- `{feature}/documents/*.md` — specifics per item (e.g. per document type).
- `decisions/` — ADRs from `templates/adr-template.md`; 1 line each in `decisions/_index.md`.
  - Every ADR has `area:` = feature folder name (e.g. `generate-document`); same value in the index's Area column.
- `worklog/` — one file per in-progress work: status + checklist + open items, no design repetition. Done → status `done`, move to `worklog/archive/`, then grep `worklog/{name}` and fix links (ADRs, `_index.md`).

## Workflow (changing a flow)
1. Discovery — no decisions yet: read the related code (targeted ranges), map data sources, find all callers, check external inputs (e.g. FE payload); collect every open question. Broad sweep → `Explore` subagent.
2. Decide at once — present all decision points in one list with recommendations; get ACC.
3. Freeze plan — write ADR (`proposed`) + worklog (files, order, behavior, open items); ACC = plan locked.
4. Implement file by file following the worklog.
5. New finding mid-implementation → stop, update ADR/worklog, re-ACC, then continue. Never change the plan silently in code.
6. Verify → update flow doc, ADR status, close worklog.

## Writing rules
- Flow docs describe CURRENT code only. Unimplemented design lives in ADRs with `status: proposed`.
- Changed decision → new ADR that `supersedes`; never delete old ADRs.
- Write only what code cannot tell: why, invariants, business rules, cross-service behavior, rejected alternatives. No line numbers.
- After implementing a change: update flow doc + ADR status in the same session.
- Claude memory only points to the worklog, never copies it.
- Content enters `projects/` only after user ACC (see `technical/lesson-capture.md`).
