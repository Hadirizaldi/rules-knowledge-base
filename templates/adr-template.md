---
date: YYYY-MM-DD
decision: [Short decision title]
status: proposed | accepted | superseded
area: [feature folder name, e.g. generate-document]
---

## Context
What is the issue? What forces are at play? What constraints exist?

## Decision
What did we decide? Be specific.

## Consequences

### Positive
- Benefit 1
- Benefit 2

### Negative
- Trade-off 1
- Trade-off 2

### Neutral
- No impact on X

## Alternatives Considered
1. **Alternative A** — Why rejected
2. **Alternative B** — Why rejected

## Related
- ADR-XXX (if supersedes/related)
- Links to code, docs, issues

---

## Usage
1. Copy to `docs/adr/XXXX-short-title.md` in project
2. Fill during/after architecture discussion
3. Commit to repo
4. Reference in future discussions

## Naming
`XXXX` = sequential number, `short-title` = kebab-case
Example: `0001-use-postgresql-for-primary-db.md`