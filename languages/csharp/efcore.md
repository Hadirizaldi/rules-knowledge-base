---
paths:
  - "**/*DbContext*.cs"
  - "**/Migrations/**"
---

# EF Core Best Practices

> Baseline: EF Core 8 / .NET 8. Version-specific features tagged.

## DbContext Lifetime

- Scoped lifetime (default via `AddDbContext`) — one instance per request
- Never register as Singleton — not thread-safe, holds connections
- `AddDbContextPool` for high-throughput scenarios (reuses instances, reduces allocation)
- Never share DbContext across threads — always `await` before next operation
- For background services: create scope with `IServiceScopeFactory`, resolve DbContext inside

## Querying

- `AsNoTracking()` on every read-only query — change tracking is pure overhead on reads
- `Select()` projection to DTO — fetch only columns you need, never return full entities
- `AsSplitQuery()` when `Include()` joins more than one collection (avoids cartesian explosion)
- Filter in database, not in memory — `Where()` before `ToListAsync()`, never after
- `Take()` / pagination for any query that can return unbounded results
- `FirstOrDefaultAsync` over `SingleOrDefaultAsync` unless you need the uniqueness check
- Compiled queries for hot paths with repeated execution

## Write Operations

- `ExecuteUpdateAsync` / `ExecuteDeleteAsync` for bulk operations — one roundtrip, no entity loading (EF Core 7+)
- Bulk ops bypass change tracker — tracked entities will not reflect changes
- `SaveChangesAsync` for standard CRUD with change tracking
- Wrap multi-entity mutations in explicit transactions when needed
- Add entities to DbContext right before `SaveChangesAsync`, not earlier (avoids premature lazy loading)

## Relationships & Loading

- Eager loading with `Include()` / `ThenInclude()` — explicit about what you load
- Avoid lazy loading in APIs — invisible N+1 queries behind property access
- If lazy loading is needed, understand: accessing navigation before `SaveChanges` triggers unnecessary queries
- Use `HasQueryFilter` for global filters (soft delete, tenant isolation) — no query can forget the flag

## Migrations

- Never apply migrations on app startup — race condition with multiple replicas
- Use CI/CD pipeline or dedicated migration tool
- One migration per logical change, descriptive names
- Always review generated SQL before applying to production
- `HasData()` for reference/seed data, not for dynamic data

## Indexing

- Index columns used in `Where`, `OrderBy`, and `Join` clauses
- Composite index order matters — leftmost column must match query filter
- `StartsWith()` uses index, `EndsWith()` and `Contains()` do not (SQL Server)
- Use `HasIndex().HasFilter()` for partial indexes on subsets of rows
- Don't over-index — every index slows down writes

## Performance Patterns

- `AsNoTrackingWithIdentityResolution()` when read-only but need to deduplicate joined entities
- `IQueryable<T>` for composable queries, `IEnumerable<T>` means already in memory
- Never call `ToList()` mid-query to "materialize" then filter — keep filtering in SQL
- `DbContext` pooling + compiled queries for maximum throughput on hot paths
- Log generated SQL in development: `optionsBuilder.LogTo(Console.WriteLine)`

## Anti-Patterns

- No generic `IRepository<T>` wrapper over DbContext — leaky abstraction that hides EF capabilities
- No `DbContext` in domain layer — infrastructure concern, keep in infrastructure/persistence layer
- No `string` concatenation in queries — always parameterized (EF does this by default with LINQ)
- No `FindAsync` in loops — batch with `Where(x => ids.Contains(x.Id))` instead

---

*Source: rules-vault — EF Core standards. See also core.md and aspnet.md.*
