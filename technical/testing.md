# Testing Standards

Universal testing standards applied across all projects.

## Test Pyramid

- **Unit tests** (70%) — Fast, isolated, test single functions
- **Integration tests** (20%) — Test component interactions, DB, APIs
- **E2E tests** (10%) — Critical user flows, real environment

## Principles

- Test behavior, not implementation
- Deterministic — same input = same output
- Independent — no shared state between tests
- Fast — unit tests < 100ms, integration < 1s

## Coverage Targets

- Business logic: 90%+
- API handlers: 80%+
- Critical paths: 100%
- Overall: 70% minimum

## Test Structure

```
tests/
├── unit/
│   └── service/
├── integration/
│   └── api/
└── e2e/
    └── user-flows/
```

## Tools

- Unit: Vitest, Jest, pytest, cargo test
- Integration: Testcontainers, Postman MCP / Newman
- E2E: Playwright MCP, Cypress

---

*Source: rules-vault → synced to rules-knowledge-base via Obsidian Git*