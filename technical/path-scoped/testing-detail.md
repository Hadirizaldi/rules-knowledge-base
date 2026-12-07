---
paths:
  - "**/*[Tt]est*"
  - "**/*[Tt]est*/**"
  - "**/*[Ss]pec.*"
---

# Testing Standards (Detail)

Core principles and coverage targets live in `technical/testing.md` (always loaded) — not repeated here.
Path-scoped: loaded only when test files or test folders are touched.


## Test Pyramid

- **Unit tests** (70%) — Fast, isolated, test single functions
- **Integration tests** (20%) — Test component interactions, DB, APIs
- **E2E tests** (10%) — Critical user flows, real environment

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
