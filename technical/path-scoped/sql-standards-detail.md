---
paths:
  - "**/*.sql"
  - "**/*[Rr]epositor*"
  - "**/[Rr]epositor*/**"
  - "**/[Mm]igrations/**"
---

# SQL Standards (Detail)

Advanced techniques. Core rules live in `technical/sql-standards.md` (always loaded) — not repeated here.
Loaded on demand when SQL / repository / migration files are touched.

## Existence Checks: EXISTS vs IN vs JOIN
- **EXISTS** — when you only need to know a row exists, NOT its columns. Stops at first match. Safe for exclusion (`NOT EXISTS`).
- **IN** — fine for small subqueries; **degrades on large** datasets (materialization). Use temp table + JOIN for 1000+ values.
- **JOIN** — when you need columns from the related table. **Warning:** repeats rows on duplicate matches — use `DISTINCT` or switch to EXISTS if you don't need columns.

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

---
*Source: research (Percona, mssqltips, Brent Ozar, PostHog, Aalto OpenCS, MySQL docs) — validated, not dogma*
