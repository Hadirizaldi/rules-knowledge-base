# SQL Standards

Universal SQL tuning & data-access standards, DB-agnostic (Postgres/MySQL/SQLite).
Applied at the Repository seam (see `patterns/clean-architecture.md`).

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

## Existence Checks: EXISTS vs IN vs JOIN
- **EXISTS** — when you only need to know a row exists, NOT its columns. Stops at first match. Safe for exclusion (`NOT EXISTS`).
- **IN** — fine for small subqueries; **degrades on large** datasets (materialization). Use temp table + JOIN for 1000+ values.
- **JOIN** — when you need columns from the related table. **Warning:** repeats rows on duplicate matches — use `DISTINCT` or switch to EXISTS if you don't need columns.
- **NEVER `NOT IN` with nullable subquery** — returns wrong results on NULL. Use `NOT EXISTS` or `LEFT JOIN ... IS NULL`.

## Large Data: Temp Table + Index Pattern
For multi-pass or heavy reuse of a filtered subset:
1. `CREATE TEMP TABLE` with only the columns needed.
2. Load filtered data (filter as early/ruthlessly as possible).
3. **Add index AFTER load** (heap insert is faster; index build is one sort) — or define clustered PK at creation if you know the access key.
4. Use it across subsequent statements.
5. `DROP TABLE` (or let session end) — never leave temp objects.

Caveats:
- **Index only if the temp table is reused heavily.** Single-use → keep it a heap; indexing adds overhead for nothing.
- Group all DDL at the start to avoid recompiles.
- Temp tables have stats too — if you mutate in many steps, stats go stale; `ANALYZE` may be needed.
- Don't abuse: heavy tempdb churn can cause contention worse than the original scan.

Alternative to temp table: **CTE** for multi-step filtering/joining — let the optimizer reorder. Convert temp-table query to CTE when hitting a wall.

## Anti-Patterns (avoid)
| Anti-pattern | Fix |
|---|---|
| `SELECT *` | Select needed columns |
| Function on indexed column | Range rewrite, match types |
| N+1 loop queries | JOIN / batch load |
| `NOT IN` with NULLs | `NOT EXISTS` / `LEFT JOIN` |
| `OFFSET` deep pagination | Keyset/cursor |
| `UNION` when `UNION ALL` fits | `UNION ALL` |
| Large `IN` (1000+) | Temp table + JOIN |
| Over-indexing | Drop zero-scan indexes |

## Enforced at Layers
- Repository interface defined in domain; SQL lives only in Interface Adapters (see `patterns/clean-architecture.md`).
- No raw SQL in Controller or Use Case.

---
*Source: research (Percona, mssqltips, Brent Ozar, PostHog, Aalto OpenCS, MySQL docs) — validated, not dogma*
