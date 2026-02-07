# Skills System

Skills are autonomous workflow templates that combine agents, MCP tools, and validation gates into repeatable protocols. Think of them as "macros with judgment."

## Skill Structure

Each skill lives in its own directory with an `instructions.md` file:

```
.claude/skills/
  skill-name/
    instructions.md    # The skill protocol
```

## Anatomy of a Skill

Every skill instruction file should contain:

```markdown
# Skill: /skill-name

## Purpose
[One sentence: what this skill does]

## When to Use
[Specific trigger conditions]

## When NOT to Use
[Anti-patterns, situations where this skill is wrong]

## Protocol
[Step-by-step process]

## Output Format
[What the skill produces]
```

## Included Skills

### Core Workflow
| Skill | Purpose |
|-------|---------|
| `/multi-model-debate` | 6-model council for architectural decisions |
| `/enforce-capabilities` | Auto-enrich plans with agent/MCP annotations |

### Development
| Skill | Purpose |
|-------|---------|
| `/ship-it` | Anti-perfectionism gate, force "good enough" delivery |
| `/pre-mortem` | Risk assessment before risky implementations |

### Additional Skills (Not Included in This Repo)
| Skill | Purpose | Why Not Included |
|-------|---------|-----------------|
| `/frontend` | Design-to-code pipeline | 3,869 lines, heavily project-specific |
| `/fix-pipeline` | Auto-diagnose CI/CD failures | Requires specific pipeline configs |
| `/scrap-reimplement` | Destructive recovery | Dangerous, needs project context |
| `/end-of-session` | Handover and persistence | Requires Memory MCP setup |
| `/orchestrator` | Full plan-implement-verify flow | Depends on all other skills |
| `/morning-update` | Daily status rollup | Requires session-index.json |
| `/learning-loop` | Cross-session pattern extraction | Requires Memory MCP |

## Creating a New Skill

1. **Identify the pattern.** Skills emerge from repeated manual workflows. If you've done the same 5-step process 3+ times, it's a skill.

2. **Create the directory:**
```bash
mkdir -p .claude/skills/your-skill
```

3. **Write the instructions:**
```markdown
# Skill: /your-skill

## Purpose
[What does this automate?]

## When to Use
- [Trigger condition 1]
- [Trigger condition 2]

## When NOT to Use
- [Anti-pattern 1]

## Protocol

### Step 1: [Name]
[What to do, which agent/MCP to use]

### Step 2: [Name]
[Next step]

## Output Format
[What the skill produces]
```

4. **Reference agents and MCPs explicitly.** Don't say "analyze the code" -- say "use `code-judge` agent with `grok_code` MCP."

5. **Include cost estimates.** Skills that call multiple MCPs should estimate total cost.

## Design Principles

1. **Declarative, not imperative.** Describe WHAT should happen, not HOW to implement it.
2. **Agent-aware.** Each step should name which agent runs it.
3. **Escapable.** Every skill should have a "skip when" condition.
4. **Human-gated.** Major decisions within skills WAIT for human confirmation.
5. **Composable.** Skills can call other skills (e.g., `/orchestrator` calls `/enforce-capabilities`).

## Skill vs. Rule vs. Hook

| Component | Purpose | Trigger | Enforcement |
|-----------|---------|---------|-------------|
| **Skill** | Multi-step workflow | User invokes or auto-detected | Advisory (can be skipped) |
| **Rule** | Domain guidance | Loaded by topic match | Instructional (should follow) |
| **Hook** | Gate/validation | Tool call event | Mandatory (blocks on violation) |
