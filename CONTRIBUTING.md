# Contributing to Claude Code Orchestra

## How to Contribute

### Adding a New Rule

1. Create a file in `.claude/rules/your-rule.md`
2. Follow the existing format: clear sections, code examples, anti-patterns
3. Include an `Origin:` comment for every non-obvious rule. Rules without origin stories are opinions -- we want battle scars.
4. Add the trigger mapping to `.claude/CLAUDE.md` under "On-Demand Modules"

### Adding a New Hook

1. Create an executable script in `.claude/hooks/your-hook.sh`
2. Add proper shebang (`#!/usr/bin/env bash`), set `-euo pipefail`
3. Document which rule(s) the hook enforces in comments
4. Map the hook to its event in `.claude/CLAUDE.md` under "Hook Reference"
5. Test with both pass and fail cases

### Adding a New Skill

1. Create `.claude/skills/your-skill/instructions.md`
2. Define: purpose, trigger conditions, step-by-step protocol, output format
3. Reference which agents and MCPs the skill uses
4. Add to the skills table in the README

### Adding a New Agent

1. Create `.claude/agents/your-agent.md`
2. Define: role, model preference, input/output format, anti-patterns
3. Keep agents focused -- one domain, one MCP focus
4. Add to the agents table in the README

### Adding a Capability

1. Add an entry to `.claude/capabilities-registry.json`
2. Include: id, name, triggers (array), mcp, model, cost_tier, latency
3. Ensure triggers don't overlap with existing capabilities

## Code of Conduct

- Keep rules practical. If you can't point to a production incident that created the rule, reconsider.
- Keep hooks lightweight. They run on every tool call -- milliseconds matter.
- Keep agents focused. An agent that does everything well does nothing well.
- Sanitize all examples. No real credentials, company names, or production URLs.

## Pull Request Format

```
## What Changed
[1-3 sentences]

## Why
[The production incident or pain point that motivated this]

## Testing
[How you verified the change works]
```

## Questions?

Open an issue. Describe the problem you're solving, not just the solution you want.
