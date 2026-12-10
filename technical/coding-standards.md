# Coding Standards

Universal coding standards applied across all projects.

## General Principles

- **SOLID** — Single responsibility, open/closed, Liskov substitution, interface segregation, dependency inversion
- **KISS** — Keep it simple, readable over clever
- **YAGNI** — Don't build what isn't needed yet
- **DRY** — Extract shared logic, single source of truth
- **Fail fast** — Validate early, return early, guard clauses
- **Least surprise** — Follow existing project conventions
- **Separation of Concerns** — Controller = HTTP, Service = business logic, Repository = data access. Don't mix layers.

## Code Style

- Typed returns over `dynamic` or untyped
- Methods under 30-40 lines, split if larger
- Meaningful names — explain what without comments
- No dead code (unused vars, methods, imports)
- Consistent naming convention per project

## Error Handling

- Don't swallow exceptions silently — if you catch: log, return a meaningful message, or rethrow
- Only try-catch at boundaries (controller, external API)
- Validate inputs at entry point, not deep in business logic
- Return meaningful error messages

## Testing

See `technical/testing.md` (single source for testing rules and coverage targets).

---

*Source: rules-vault → synced to rules-knowledge-base via Obsidian Git*