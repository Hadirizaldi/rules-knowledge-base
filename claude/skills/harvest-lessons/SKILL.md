---
name: harvest-lessons
description: Review this session and propose lesson candidates in [LESSON] format for the user to accept or reject.
disable-model-invocation: true
---

# Harvest Lessons

Review the current conversation and propose lessons worth keeping. Follows `technical/lesson-capture.md` (FLAG, DON'T WRITE).

## 1. Collect (max 5)
Look for:
- User corrections ("bukan begitu", "kenapa ...", rejected designs) — strongest signal
- Bugs fixed where the root cause was non-obvious
- Decisions with a clear WHY
- Anti-patterns found, tool/environment gotchas

Skip: anything visible in code or git log, one-off task details, already-flagged-and-rejected lessons.

## 2. Check duplication
For each candidate, grep the vault (`~/rules-knowledge-base/`) and memory index. If it already exists → propose merge/update of that file instead of a new entry, or drop it.

## 3. Present, then STOP
```
[LESSON] <one line>
[SCOPE]  universal | project-specific
[RELEVANT] <existing file> | new | none
[WHY]    <principle>
```
Number them. Ask the user which to accept. Write nothing until ACC.

## 4. Write accepted only
- `universal` → Knowledge Contribution Gate (`technical/workflow.md`): research if needed, merge into the existing file, short.
- `project-specific` → `projects/{project}/` via skill `vault-doc`.
- User preference about how Claude works → memory (only if the user says so; follow `personal/memory.md`).
- Edit one file at a time; show the change.
