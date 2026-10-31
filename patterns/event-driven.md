# Event-Driven Architecture Pattern

## When to Use
- Multiple services need to react to state changes
- Loose coupling between components
- Async processing required
- Horizontal scaling needed

## Components
- **Event producer** — emits events
- **Event bus/broker** — Kafka, RabbitMQ, NATS
- **Event consumer** — reacts to events
- **Event store** — optional, for replay

## Pros
- Decoupling
- Scalability
- Resilience
- Audit trail

## Cons
- Complexity
- Eventual consistency
- Debugging harder
- Infrastructure overhead

## Example
```
User Service → UserCreated event → [Email Service, Analytics, Audit Log]
```

## Trade-offs
- Use when: async workflows, multiple consumers
- Avoid when: simple CRUD, strong consistency required

---

*Reference pattern — adapt per project*