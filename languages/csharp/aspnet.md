---
paths:
  - "**/Controllers/**"
  - "**/Startup.cs"
  - "**/Program.cs"
  - "**/Middleware*/**"
---

# ASP.NET Core Best Practices

> Baseline: ASP.NET Core / .NET 8. Version-specific features tagged.

## Controllers

- Derive from `ControllerBase`, not `Controller` (API has no views)
- `[ApiController]` attribute on every API controller
- Controllers are thin — HTTP concern only, delegate to service layer
- One controller per resource/aggregate, not per use case
- Return `ActionResult<T>` for typed responses with proper status codes

## Dependency Injection

- Constructor injection only — no service locator, no `GetService<T>()`
- Scoped for DbContext and per-request services (default)
- Singleton for stateless/thread-safe services
- Transient sparingly — every resolve creates a new instance
- Keyed services for multiple implementations of the same interface (.NET 8): `AddKeyedScoped` + `[FromKeyedServices("key")]`
- If constructor has 5+ dependencies, the class likely violates SRP — split it

## Configuration

- `IOptions<T>` with strongly-typed config classes, not `configuration["key"]`
- `ValidateDataAnnotations().ValidateOnStart()` — fail at boot, not at runtime
- Bind to POCO classes via `builder.Configuration.GetSection("X")`
- Secrets in environment variables or secret manager, never in appsettings.json

## HTTP Clients

- `IHttpClientFactory` always — never `new HttpClient()` (socket exhaustion)
- Named or typed clients for different external APIs
- Configure timeouts and retry policies (Polly) at registration

## Middleware

- Exception handler middleware first in the pipeline
- Order matters: Auth before Authorization before routing
- Short-circuit early when possible (static files, health checks)
- Scoped services in middleware: inject in `Invoke()`, not in constructor
- Never call `next.Invoke()` after response has started

## Request & Response

- Never expose EF entities from API — always map to DTOs
- `[AsParameters]` for complex query parameter binding (.NET 8)
- Validate at entry point with FluentValidation or DataAnnotations
- Use `TypedResults` for Minimal APIs — compile-time safety on status codes
- Pagination for any endpoint that can return unbounded results

## Async & Performance

- All controller actions async — `async Task<ActionResult<T>>`
- Never block with `.Result` or `.Wait()` — thread pool starvation
- Never `Task.Run` in a controller — request is already on thread pool
- Never capture scoped services (DbContext) on background threads
- Use message broker for long-running operations, not in-request processing

## Security

- `[Authorize]` on all non-public endpoints, `[AllowAnonymous]` explicitly
- CORS configured per-environment, not wildcard `*` in production
- Rate limiting middleware for public-facing APIs (.NET 8 built-in)
- HTTPS only — `UseHttpsRedirection()` in pipeline

---

*Source: rules-vault — ASP.NET Core standards. See also core.md and efcore.md.*
