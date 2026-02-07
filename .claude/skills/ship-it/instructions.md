# Skill: /ship-it

## Purpose

Anti-perfectionism gate. When scope creep or over-engineering threatens delivery, this skill forces a "good enough" declaration and moves to shipping.

## When to Use

- Iteration count > 3 on the same feature without user feedback
- Code review cycles going in circles (fix A breaks B, fix B breaks A)
- "Just one more thing" syndrome -- features keep getting added
- Polishing work that doesn't affect core functionality
- When the user says "just ship it" or similar

## Protocol

### Step 1: State Assessment

Evaluate the current state against the original requirements:

```markdown
## Ship-It Assessment

### Original Requirements
1. [Requirement 1] -- MET / NOT MET / PARTIALLY MET
2. [Requirement 2] -- MET / NOT MET / PARTIALLY MET
3. [Requirement 3] -- MET / NOT MET / PARTIALLY MET

### Core Functionality
- Does the happy path work? YES / NO
- Do error cases crash? YES / NO
- Is data integrity maintained? YES / NO

### What's "Not Perfect"
- [Thing 1]: [Why it's acceptable for now]
- [Thing 2]: [Why it's acceptable for now]

### What Would Break If We Ship
- [Critical issue, if any]
```

### Step 2: Ship/No-Ship Decision

**Ship if ALL are true:**
- [ ] Happy path works
- [ ] No data corruption risks
- [ ] No security vulnerabilities
- [ ] Core requirements are met
- [ ] Tests exist for critical paths

**Do NOT ship if ANY are true:**
- [ ] Data can be corrupted
- [ ] Security hole exists
- [ ] Core requirement is unmet
- [ ] No tests for critical paths

### Step 3: Scope Freeze

If shipping: create a "post-ship" task list for improvements:

```markdown
## Post-Ship Improvements (DO NOT BLOCK SHIP)
1. [ ] [Improvement 1] -- Priority: low
2. [ ] [Improvement 2] -- Priority: medium
3. [ ] [Improvement 3] -- Priority: low

These are tracked, not forgotten. But they don't block delivery.
```

### Step 4: Ship

Execute the deployment flow:
1. Run final tests
2. Commit with message: `feat: ship [feature] (good-enough gate)`
3. Push and verify pipeline
4. Update status.json with post-ship tasks

## The 80/20 Rule

The last 20% of polish takes 80% of the time. This skill recognizes when you're in that zone and redirects energy to shipping.

**Signs you're in the 20% zone:**
- Tweaking CSS pixel values
- Rewriting error messages for the third time
- Adding edge case handling for scenarios with <1% probability
- Refactoring code that works correctly
- Adding "nice to have" features not in the original request

## Output

```markdown
## Ship-It Declaration

**Feature**: [Name]
**Status**: SHIPPING
**Core requirements**: [X/Y] met
**Known limitations**: [brief list]
**Post-ship tasks**: [count] items tracked

Proceeding with deployment.
```
