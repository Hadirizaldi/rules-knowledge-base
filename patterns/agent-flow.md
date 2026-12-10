# Agent Workflow (Automated Dev Loop)

Universal pipeline untuk feature development lintas project. Semua agents
live di `~/.claude/agents/`, rules live di vault ini (`technical/`, `personal/`).

## Pipeline

```
User request
    │
    ▼
@architect  ──▶ Design review ──▶ Approved? (skip for small tasks)
    │                              │
    │ Yes                          No ──▶ Revise
    ▼
@coder  ──▶ Implement code + unit tests
    │
    ▼
@tester  ──▶ Run tests:
    │          • Unit  (Vitest/Jest/pytest via Bash)
    │          • API   (Postman MCP — collection + assertions)
    │          • E2E   (Playwright MCP — navigate, click, assert)
    │
    ▼
Test pass?
    │
    No ──▶ @fixer (max 3 attempts)
    │          • Read error → analyze root cause → fix → re-test
    │          • Still fail after 3 → escalate to human
    │
    Yes ▼
@reviewer  ──▶ Security + quality review
    │          • Check technical/security.md violations
    │          • Check technical/coding-standards.md violations
    │
    ▼
Review pass?
    │
    No ──▶ @fixer
    │
    Yes ▼
Ready for commit / PR
```

## Agent Assignments

| Agent | Model | Tools | Role |
|-------|-------|-------|------|
| `architect` | claude-opus-5-5 (CPA) | Read, Write, Edit, Bash, Glob, Grep, WebFetch | Design, trade-offs, ADR |
| `coder` | claude-sonnet-5-5 (CPA) | Read, Write, Edit, Bash, Glob, Grep, Task | Implement + unit tests |
| `tester` | claude-sonnet-5-5 (CPA) | Read, Bash, Glob, Grep, playwright-local | Run all test tiers |
| `fixer` | claude-sonnet-5-5 (CPA) | Read, Write, Edit, Bash, Glob, Grep, playwright-local | Auto-fix on failure |
| `reviewer` | claude-opus-5-5 (CPA) | Read, Glob, Grep, Bash | Security + quality review |
| `researcher` | claude-opus-5-5 (CPA) | WebFetch, WebSearch, Read, Write, Glob, Grep, Bash | Deep research |

## Testing Tiers

| Tier | Tool | When |
|------|------|------|
| Unit | Vitest/Jest/pytest | After every edit |
| API integration | Postman MCP | Before commit |
| E2E frontend | Playwright MCP | Before push |
| Security | @reviewer + technical/security.md | PR review |

## Fixer Loop Rules

- Max 3 auto-fix attempts per issue
- Don't change unrelated code
- Document fix inline: "Fixed X because Y"
- If still failing → stop and report to human with error + attempted fixes

## Usage

Invoke agents by name in a session:
```
@architect "design auth for microservices"
@coder "implement POST /user endpoint"
@tester "verify login flow"
@reviewer "review PR #12"
```

Models reference CPA (apigod) full IDs. Settings are user-managed
(see `~/.claude/settings.json`) — can switch to Anthropic native per session.
