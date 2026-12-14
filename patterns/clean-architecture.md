# Clean Architecture Pattern

## When to Use
- Aplikasi punya **core domain** kompleks & berubah, butuh outlive framework/DB/UI
- Tim ingin test business logic tanpa boot DB atau HTTP server
- Multi-channel: satu logika dipakai oleh API, CLI, dan job worker

## Core Rule (Dependency Rule)
**Source code dependencies point inward** — toward higher-level policies. Nothing in inner circle knows anything about outer circle (no names, types, data formats from outer). Outermost = details (web, DB). Innermost = policies (business rules).

## Lineage (jujur soal asal)
- **Hexagonal / Ports & Adapters** — Alistair Cockburn (pre-2008)
- **Onion Architecture** — Jeffrey Palermo (2008)
- **Clean Architecture** — Robert C. Martin (rebrand + evolution, 2012+)

## Layers (outer → inner) — 4 ring schematic

```
┌────────────────────────────────────────────────────────────┐
│ Frameworks & Drivers          │ DB, web framework, tools   │  detail
├────────────────────────────────────────────────────────────┤
│ Interface Adapters            │ Controller, Presenter,     │
│                               │ Gateway/Repository Impl,   │  convert
│                               │ DTO, mapping               │
├────────────────────────────────────────────────────────────┤
│ Use Cases (Interactors)       │ App-specific business rules│  orchestrate
├────────────────────────────────────────────────────────────┤
│ Entities                      │ Enterprise-wide rules      │  pure
└────────────────────────────────────────────────────────────┘
```

**Key: Controller, Presenter, Repository Impl = SEMUA di Interface Adapters.** SQL dibatasi di sini. Ring terluar = DB engine + framework binary.

## Dependency Inversion (DIP) — wajib
Inner circle butuh panggil outer (mis. use case → presenter, use case → repo):
- Inner **define interface (port)** di layer sendiri
- Outer **implement interface** (adapter)
- Source code dependency inward; flow of control bisa ke luar

## Data Crossing Boundaries
- **Simple struct / DTO only** — no Entity, no DB row ke dalam.
- Format = convenient for **inner circle**.
- Hindari "cheat" lewat framework row structure.

## Hard Rules
- No SQL/ORM query di Controller atau Use Case — lewat Repository interface (Interface Adapters).
- Domain layer (Entity + Use Case) **tidak import framework** (Spring, Express, Django, SQLAlchemy, dll).
- Use case return domain object / DTO, bukan row database.
- Controller hanya terjemah input → use case, output → response. **0 logika bisnis.**
- Nilai bisnis bernilai tetap (status, jenis dokumen, discriminator di DB) = konstanta/enum di **Domain**, dikelompokkan per konsep (bukan satu kelas `Constants` raksasa); `Helper/Utils` hanya utilitas teknis. Nilai yang ditentukan user saat runtime → tabel referensi, bukan konstanta. (Esposito, *Clean Architecture with .NET*)
- Sebelum menaruh kode baru, cek struktur **semua project di solution** (Domain bisa project terpisah), bukan hanya project web.

## Pros
- Testable — business logic di-test tanpa DB/HTTP
- Swappable — ganti Postgres → Mongo tanpa sentuh bisnis
- Framework-agnostic — umur panjang

## Cons / Kriteria Over-Engineering (dari kritik praktisi)
- Boilerplate banyak (interface + impl + DTO per use case)
- **Overkill untuk CRUD sederhana / promo page / blog** — nambah accidental complexity
- Framework assumptions vs CA boundaries sering konflik (mis. Active Record)
- "Ferrari of architectures" — mahal, kebanyakan nggak butuh
- Martin sendiri: tidak semua boundary perlu "full-fledged"
- **Accidental vs Essential complexity (Brooks):** CA solve essential. Terapin ke domain simpel = nambah accidental.

## Pragmatic Guidance (dari riset)
- **Terapin CA cuma di Core Domain**, bukan whole app. Bagian lain pakai framework convention.
- Jika team < 3 orang, project < 6 bulan, scope fixed → framework convention lebih cepat.
- Kalau scope bisnis belom jelas (prototype) → jangan CA dulu.
- Modularize: beda bagian beda arsitektur (modular monolith).

## Example
```
OrderUseCase
  ├─ depends on ─▶ OrderRepository (interface, di Use Case layer)
  └─ returns    ─▶ OrderResult (DTO, bukan Entity, bukan DB row)

PostgresOrderRepository  ──implements──▶ OrderRepository (di Interface Adapters, tahu SQL)
OrderController          ──calls───────▶ OrderUseCase (mapping request → DTO)
OrderPresenter           ──implements──▶ OrderOutputPort (interface di Use Case layer)
```

## Trade-offs
- Use when: core domain kompleks, umur panjang, butuh test tanpa I/O, multi-channel
- Avoid when: CRUD kecil, prototype, 1 channel, fixed scope
- SQL tuning lives in `technical/sql-standards.md`; Repository pattern is the seam where it applies

---
*Reference pattern — adapt per project*