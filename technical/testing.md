# Testing Standards (Core)

Universal testing standards applied across all projects.
Always loaded. Pyramid, folder structure, tools: `technical/path-scoped/testing-detail.md` (loaded when test files are touched).

## Principles

- Unit tests for business logic; integration tests for external dependencies
- Test behavior, not implementation
- Deterministic — same input = same output
- Independent — no shared state between tests
- Fast — unit tests < 100ms, integration < 1s

## Coverage Targets

- Business logic: 90%+
- API handlers: 80%+
- Critical paths: 100%
- Overall: 70% minimum

---

*Source: rules-vault → synced to rules-knowledge-base via Obsidian Git*
