# Skill: /pre-mortem

## Purpose

Risk assessment before executing risky tasks. Imagines the task has already failed and works backward to identify what went wrong. This catches failure modes that forward-looking planning misses.

## When to Use

**Auto-trigger when task involves:**
- 3+ files being modified
- Authentication or authorization changes
- Cryptographic operations
- Infrastructure changes (CI/CD, cloud resources)
- Database schema modifications
- PII handling
- Payment processing

**Skip when:**
- User says "just fix it", "quick fix", or "#urgent"
- Single-file bug fix with clear root cause
- Documentation-only changes

## Protocol

### Step 1: Failure Imagination

```markdown
## Pre-Mortem: [Task Name]

Imagine it's 2 weeks from now. This task shipped and FAILED BADLY.
What went wrong?
```

### Step 2: Failure Mode Analysis

Generate 5-7 specific failure scenarios:

```markdown
### Failure Modes

| # | What Failed | Probability | Impact | Detection Difficulty |
|---|-------------|-------------|--------|---------------------|
| 1 | [Specific failure] | High/Med/Low | High/Med/Low | Easy/Hard |
| 2 | [Specific failure] | High/Med/Low | High/Med/Low | Easy/Hard |
| 3 | [Specific failure] | High/Med/Low | High/Med/Low | Easy/Hard |
| 4 | [Specific failure] | High/Med/Low | High/Med/Low | Easy/Hard |
| 5 | [Specific failure] | High/Med/Low | High/Med/Low | Easy/Hard |
```

Focus on:
- **Silent failures**: Things that break without error messages
- **Data corruption**: Wrong data written to DB
- **Race conditions**: Timing-dependent bugs
- **Rollback difficulty**: How hard is it to undo?
- **Blast radius**: How many users/systems affected?

### Step 3: Mitigation Plan

For each High-probability or High-impact failure:

```markdown
### Mitigation: [Failure #X]

**Failure**: [Description]
**Prevention**: [What to do differently in implementation]
**Detection**: [How to catch it early -- test, monitoring, alert]
**Recovery**: [How to fix it if it happens -- rollback plan]
```

### Step 4: Go/No-Go

```markdown
### Risk Summary

| Risk Level | Count |
|-----------|-------|
| Critical (block ship) | X |
| High (mitigate before ship) | X |
| Medium (accept with monitoring) | X |
| Low (accept) | X |

### Decision
- [ ] GO: All critical/high risks have mitigations
- [ ] CONDITIONAL GO: Proceed if [specific condition]
- [ ] NO-GO: [Reason] -- redesign needed
```

### Step 5: Implementation Checklist

Convert mitigations into actionable checklist:

```markdown
### Pre-Ship Checklist (from Pre-Mortem)
- [ ] [Mitigation action 1]
- [ ] [Mitigation action 2]
- [ ] [Test for failure mode 3]
- [ ] [Monitoring for failure mode 4]
- [ ] [Rollback plan documented for failure mode 5]
```

## Output

Present the full pre-mortem to the human. WAIT for go/no-go decision before proceeding.

## Example

```
User: "Add OAuth2 login with Google and GitHub providers"
Agent: "This touches auth (risky domain) and 5+ files.
        Running /pre-mortem before implementation."

Pre-Mortem identifies:
- Token refresh race condition (High/High)
- Missing CSRF protection on callback (High/Critical)
- Session fixation if old session not invalidated (Med/High)
- OAuth state parameter not validated (High/Critical)
- Redirect URI mismatch in production vs dev (Med/Med)

Mitigations added to implementation plan before coding starts.
```

## Anti-Patterns

- **Do not skip pre-mortem because you're confident.** Confidence is when you need it most.
- **Do not list only generic risks.** "It might have bugs" is useless. Be specific.
- **Do not mitigate everything.** Low-probability, low-impact risks should be accepted explicitly.
