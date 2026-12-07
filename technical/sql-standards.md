# SQL Standards (Core)

Universal SQL tuning & data-access standards, DB-agnostic (Postgres/MySQL/SQLite).
Applied at the Repository seam (see `patterns/clean-architecture.md`).
Always loaded. Advanced techniques (EXISTS/IN/JOIN, temp tables, CTE): `technical/path-scoped/sql-standards-detail.md` (loaded when SQL/repository files are touched).

## Ground Rule: Measure, Don't Assume
- Start every tuning with **`EXPLAIN ANALYZE`** (or `EXPLAIN` + buffer stats).
- Tune against **logical reads / buffers**, not wall-clock (cache warmth skews time).
- Verify with **before/after EXPLAIN** across multiple runs. A change isn't done until the plan changed and cost dropped.
- Never pick a technique by syntax — optimizers rewrite IN/EXISTS/JOIN into the same plan often.

## Core Rules
- **No `SELECT *`** — fetch only needed columns; enables covering indexes, saves I/O/memory.
- **Index the hot path** — columns in `WHERE`, `JOIN`, `ORDER BY`, `GROUP BY`, and FK columns frequently filtered. Drop zero-scan indexes (`pg_stat_user_indexes` / `sys.dm_db_index_usage_stats`).
- **Composite index = leftmost prefix** — equality columns first, then range/sort. B-tree seeks only the leading prefix.
- **Sargable predicates** — no functions on indexed columns (`WHERE YEAR(created_at)=2026` kills the index). Rewrite to ranges; match types exactly (implicit cast disables seeks).
- **Kill N+1** — "load list, then query per item" → single grouped JOIN. 100 items = 101 queries otherwise.
- **Keyset pagination > OFFSET** for deep pages. `OFFSET 100000` re-scans skipped rows.
- **`UNION ALL` over `UNION`** when duplicates are acceptable (UNION sorts + dedupes).
- **NEVER `NOT IN` with nullable subquery** — returns wrong results on NULL. Use `NOT EXISTS` or `LEFT JOIN ... IS NULL`.

## Enforced at Layers
- Repository interface defined in domain; SQL lives only in Interface Adapters (see `patterns/clean-architecture.md`).
- No raw SQL in Controller or Use Case.

---
*Source: research (Percona, mssqltips, Brent Ozar, PostHog, Aalto OpenCS, MySQL docs) — validated, not dogma*
