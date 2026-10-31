# Design Principles

- **SOLID** — Each class/method has one responsibility. Extend behavior without modifying existing code. Depend on abstractions, not concretions.
- **KISS** — Keep it simple. Readable code beats clever code. No unnecessary abstractions.
- **YAGNI** — Don't build what isn't needed yet. No speculative features.
- **DRY** — Don't duplicate logic. Extract shared logic into a single source of truth. If you see copy-paste, refactor.
- **Separation of Concerns** — Controller handles HTTP, Service handles business logic, Repository handles data access. Don't mix layers.
- **Fail Fast** — Validate early, return early. Guard clauses over deeply nested ifs.
- **Least Surprise** — Code should behave as the reader expects. Name things clearly, follow existing project conventions.
