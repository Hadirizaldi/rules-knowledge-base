---
paths:
  - "**/*[Rr]epositor*"
  - "**/[Rr]epositor*/**"
  - "**/*[Pp]olic*"
  - "**/*.sql"
---

# Status / State Rules

Path-scoped: loaded when repository, policy, or SQL files are touched (where status checks and status UPDATEs live).

- Allowed statuses per action = explicit allow-list in ONE place (domain policy / state machine),
  e.g. `CanSubmit = {Draft, Rejected}`. No ordinal comparisons (`status < Submitted`) or magic
  numbers scattered across controller/service/SQL.
- Allow-list, not deny-list — a new status is denied by default.
- Same list drives the app check AND the SQL guard:
  `UPDATE ... SET status = @to WHERE id = @id AND status = ANY(@allowedFrom)`; 0 rows = rejected
  (atomic compare-and-set). A pre-check before the transaction is only a fast path for a clear error.
- Conditional UPDATE when the precondition fits one `WHERE`; `SELECT ... FOR UPDATE` when a
  multi-step read-decide-write needs stable state.
- Avoid when: 2-state flag (bool is enough); order IS the business meaning (severity, approval
  level N) — comparison is fine there. Full state-machine library only for many states with
  per-transition validation/audit.

---
*Source: research (Google AIP-216, Effective Java on ordinals, PostgreSQL docs 13.4, Fowler Optimistic Offline Lock, EDB read-modify-write) — validated in SKYAYDA propose (ADR-0010)*
