---
paths:
  - "**/*.cs"
---

# C# Best Practices

> Baseline: C# 12 / .NET 8. Version-specific features tagged with (C# XX+).
> Existing project conventions win over these defaults (Least surprise) — apply them to new code only, don't rewrite existing code.

## Naming (dotnet/runtime convention)

- PascalCase: types, methods, constants, public fields
- `_camelCase`: private and internal fields, `readonly` wherever possible
- Always state visibility explicitly, even when it's the default
- Language keywords over framework names: `int` not `Int32`, `string` not `String`
- No Hungarian notation, no prefixes on public members

## Modern Defaults

- File-scoped namespaces — one per file
- Primary constructors for DI and simple initialization (C# 12+)
- Collection expressions `[..]` over `new List<T> { }` (C# 12+)
- `required` members for mandatory properties (C# 11+)
- Records for DTOs and value objects — value equality built-in
- `var` only when the type is obvious from the right-hand side

## Pattern Matching

- Switch expressions over switch statements
- Pattern matching (`is`, `not`, `and`, `or`) over type-test-and-cast chains
- List patterns `[first, .., last]` for collection destructuring (C# 11+)
- Exhaustive switch on closed hierarchies — let the compiler warn on unhandled cases

## Async

- Async all the way down — never `.Result` or `.Wait()` (deadlock risk)
- `CancellationToken` on every async public method
- Never `Task.Run` + immediate `await` — pointless thread pool scheduling
- Never mix sync and async in the same call chain

## Transactions & Connections (Dapper / EF / ADO.NET)

- Inside an open transaction or connection: DB queries only. No file generation, HTTP calls, or push notifications — do them before (or after commit), otherwise the connection sits "idle in transaction" holding locks and pool slots.
- Need atomicity with a file? Write the file before the transaction, on failure rollback + delete the file.

## Error Handling

- Result pattern for expected failures (not found, validation error)
- Exceptions only for genuinely exceptional/unexpected cases
- `ArgumentNullException.ThrowIfNull()` (C# 10+)
- `ArgumentException.ThrowIfNullOrEmpty()` for strings (C# 11+)
- Guard clauses at method entry, return early

## Null Safety

- Enable `<Nullable>enable</Nullable>` project-wide, treat warnings as errors
- Nullable reference types on all public API surfaces
- Never suppress nullable warnings (`!`) without a comment explaining why
- Use null-conditional `?.` and null-coalescing `??` over manual null checks

## Types & Structs

- `readonly struct` for small, immutable value types
- `record struct` for lightweight value-equality types (C# 10+)
- `sealed` on classes not designed for inheritance
- `init` properties for immutable-after-construction semantics (C# 9+)
- Fixed values persisted in DB: `enum` with explicit values for integer columns; `static class` + `const string` for string columns via Dapper/raw SQL (cheapest, but signature stays `string`); enumeration class / SmartEnum when values need behavior or type safety in signatures (Microsoft eShop, Ardalis SmartEnum)

## Collections

- `IReadOnlyList<T>` / `IReadOnlyCollection<T>` for return types — expose the narrowest interface
- `Span<T>` / `Memory<T>` only where a profiler shows allocation pressure
- Prefer LINQ for readability, manual loops only when perf-critical
- `frozen` collections for static lookup data (C# 12+ / .NET 8)

---

*Source: rules-vault — C# language standards. See also aspnet.md and efcore.md.*
