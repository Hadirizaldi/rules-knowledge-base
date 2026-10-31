# Memory Management

## Trigger
- Save memory ONLY when the user explicitly says "simpan ke memory", "remember this", "catat", or similar.
- You may SUGGEST saving when you notice important decisions, preferences, or non-obvious context — but never auto-save without user confirmation.

## Before Working
- MEMORY.md index is auto-loaded every turn. Use it to check if relevant context already exists.
- Only Read detail files when they are directly relevant to the current task. Do not bulk-read all memories.

## What to Save
- Decisions and their reasoning (WHY, not WHAT)
- User preferences and corrections that are not already in rules/ or CLAUDE.md
- Non-obvious context that cannot be derived from code, git history, or documentation
- References to external resources (URLs, tools, credential locations)

## What NOT to Save
- Anything already visible in the codebase, git log, or CLAUDE.md
- Ephemeral task details or in-progress work (use tasks instead)
- Code snippets or implementation details (the code IS the source of truth)
- Information that will be outdated within days

## Format Rules
- Each memory file: max 5 lines of content (excluding frontmatter)
- MEMORY.md index: one line per entry, under 150 characters
- Max 20 memory files per project. If at limit, ask user which old memory to replace.
- Use clear kebab-case filenames: `feedback_no-delete-config.md`, `project_cpa-v8-migration.md`

## Maintenance
- When a memory conflicts with current state, update or remove it — stale memory is worse than no memory.
- Before acting on a memory, verify it is still accurate (check if files/functions still exist).
