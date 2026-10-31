# Security Rules

Universal security standards applied across all projects.

## Secrets Management

- No hardcoded secrets (API keys, passwords, tokens)
- Use environment variables or secret managers
- Rotate secrets periodically
- Audit secret access regularly

## Input Validation

- Validate ALL inputs at entry points
- Use allowlists over denylists
- Sanitize user data before processing
- Parameterized queries (no string concatenation SQL)

## Authentication & Authorization

- Enforce auth on all non-public endpoints
- Use standard libraries (OAuth2, OIDC)
- Implement proper session management
- Principle of least privilege

## Data Protection

- Encrypt sensitive data at rest
- TLS for all external communication
- Mask PII in logs
- Data retention & deletion policies

## Dependencies

- Scan for vulnerabilities (npm audit, cargo audit, etc.)
- Pin dependency versions
- Update regularly, test before deploy
- Avoid abandoned/unmaintained packages

---
---

*Source: rules-vault → synced to rules-knowledge-base via Obsidian Git*