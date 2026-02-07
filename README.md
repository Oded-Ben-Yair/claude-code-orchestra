# Claude Code Orchestra v8.0

> A production-grade Claude Code environment with 24 skills, 26 hooks, 6 rules, 11 agents, and 7 MCP integrations. Battle-tested across 7 production systems over 9 months.

## What This Is

A complete Claude Code orchestration system built on the **Thin Router Architecture**: lightweight intent detection routes every task to the optimal combination of LLM models, tools, and validation gates.

**This isn't just a CLAUDE.md file.** It's a full development operating system:

| Component | Count | Purpose |
|-----------|-------|---------|
| Skills | 24 | Autonomous workflow templates (deploy, debug, design, review) |
| Hooks | 26 | Pre/post validation gates enforcing 12 hard rules |
| Rules | 6 | Domain-specific guidance (DB safety, code quality, visual validation) |
| Agents | 11 | Specialized personas (architect, coder, judge, researcher) |
| MCP Servers | 7 | External LLM integrations (Gemini, GPT-5, Grok, Perplexity, DeepSeek) |
| Capabilities | 68 | Registered triggers with cost/latency metadata |

## Architecture

```
User Request
    |
    v
[Intent Detection] --> Capability Registry (68 entries)
    |
    v
[Agent Selection] --> architect-planner | code-worker | code-judge
    |                  research-specialist | reasoning-specialist
    |                  realtime-specialist | gemini-specialist
    v
[MCP Tool Dispatch] --> Gemini 3 Pro | GPT-5.2 | Grok 4 | Perplexity | DeepSeek
    |
    v
[Hook Validation] --> Pre-tool gates | Post-tool verification | Session lifecycle
    |
    v
[Output with Proof] --> Tests passed | Screenshots taken | API responses verified
```

## Quick Start

```bash
# Clone and copy into your Claude Code config
git clone https://github.com/YOUR_USERNAME/claude-code-orchestra.git
cp -r claude-code-orchestra/.claude/* ~/.claude/

# Or cherry-pick what you need:
cp claude-code-orchestra/.claude/rules/code-quality.md ~/.claude/rules/
cp claude-code-orchestra/.claude/hooks/schema-verify.sh ~/.claude/hooks/
```

## The 12 Hard Rules

Every rule exists because something broke in production. Rules with hooks are actively enforced -- not just documented, but prevented:

| # | Rule | Hook | What Happens |
|---|------|------|--------------|
| 1 | NO mock/fake data | -- | Show real errors or "NOT CONNECTED" |
| 2 | NO claiming "done" without proof | `stop-verify.sh` | Must show tests, screenshots, API responses |
| 3 | NO SQL against assumed schema | `schema-verify.sh` | Must query information_schema first |
| 4 | NO orphan files in commits | `dead-code-check.sh` | Must trace import path from entry point |
| 5 | NO bypassing debug | `debug-first.sh` | Must read logs before rewriting |
| 6 | NO verifying before pipeline completes | `deploy-gate.sh` | Must wait for CI/CD |
| 7 | NO cross-project DB access | -- | Check pwd first |
| 8 | NO pushing without CI | -- | Pipeline must pass |
| 9 | NO hardcoded credentials | -- | Key Vault/env vars only |
| 10 | NO destructive queries without WHERE | -- | Safety gate |
| 11 | Understand before changing | -- | Read status, search patterns, map deps |
| 12 | Generate options; human decides | -- | Present 2-3 approaches |

## Skills Library (24)

Skills are autonomous workflow templates that combine agents, MCPs, and validation gates.

### Core Workflow Skills
| Skill | Lines | What It Does |
|-------|-------|-------------|
| `/multi-model-debate` | 227 | 6-model council (GPT-5, Gemini, Grok, DeepSeek, Claude, Perplexity) with 5 rounds of cross-critique |
| `/orchestrator` | 571 | Planner -> Implementer -> Verifier flow with iteration loops |
| `/enforce-capabilities` | 242 | Auto-enriches plans with proper agent/skill/MCP usage |
| `/smart-router` | 285 | Intent-aware routing to optimal agent based on task context |

### Development Skills
| Skill | Lines | What It Does |
|-------|-------|-------------|
| `/frontend` | 3,869 | Design-to-code from screenshots, Figma, or specs |
| `/fix-pipeline` | 199 | Auto-diagnose and repair CI/CD failures |
| `/scrap-reimplement` | 140 | Destructive recovery after 3+ failed fix attempts |
| `/pre-mortem` | 176 | Risk assessment before risky tasks |
| `/ship-it` | 199 | Anti-perfectionism gate -- declare "good enough" |

### Operations Skills
| Skill | Lines | What It Does |
|-------|-------|-------------|
| `/end-of-session` | 651 | Handover docs, git sync, session persistence |
| `/learning-loop` | 393 | Extract patterns, update decisions across sessions |
| `/morning-update` | 198 | Daily status rollup, blockers, session scan |

## Hook System (26)

Hooks enforce rules at tool boundaries. They run as shell scripts before/after every tool call.

### Pre-Tool Hooks (Prevent Bad States)
```
schema-verify.sh    -> Blocks SQL until schema is queried
dead-code-check.sh  -> Blocks commits with orphan files
debug-first.sh      -> Blocks rewrites until logs are read
deploy-gate.sh      -> Blocks verification until pipeline completes
capability-enforcer  -> Validates tool availability before use
```

### Post-Tool Hooks (Validate and Learn)
```
stop-verify.sh      -> Requires proof before session end
quality-validation   -> Auto-lint, type-check after code generation
test-result-tracker  -> Tracks test pass/fail ratio over time
visual-verify.sh     -> Screenshot validation for UI changes
```

### Session Lifecycle Hooks
```
session-start-enhanced.sh -> Loads git context, project state, memory
pre-compact-save.sh       -> Saves critical state before context compaction
session-end-learning.sh   -> Extracts learnings, updates patterns
```

## Agent System (11 Consolidated)

Originally 26 agents, consolidated to 11 after discovering that specialist agents with clear MCP focus outperform narrow single-purpose agents:

| Agent | Role | MCP Focus |
|-------|------|-----------|
| `architect-planner` | Design plans, first-principles reasoning | Gemini (thinking=high) |
| `code-worker` | Execute plans, multi-file coding | GPT-5.2 Codex |
| `code-judge` | Hostile review, dead code audit | Azure + Grok |
| `research-specialist` | Academic, SEC, geo-based research | Perplexity |
| `reasoning-specialist` | Math, algorithms, complex logic | DeepSeek V3.2 |
| `realtime-specialist` | X/Twitter, trending, social intel | Grok |
| `gemini-specialist` | Multimodal: vision, PDFs, video | Gemini 3 Pro |
| `azure-devops-specialist` | CI/CD pipelines, infrastructure | Azure CLI |
| `worktree-specialist` | Git branching, parallel dev | Git |
| `cleanup-specialist` | Archive, refactor, tech debt | Code analysis |
| `voice-specialist` | Voice AI, TTS tuning, SSML | ElevenLabs |

## MCP Integrations (7)

| MCP Server | Key Tools | Use Case |
|------------|-----------|----------|
| **Gemini 3 Pro** | vision, image gen, deep research, search | Multimodal analysis, document parsing |
| **Azure AI Foundry** | GPT-5.2, GPT-5 Pro, DeepSeek V3.2 | Code generation, brainstorming, reasoning |
| **Grok 4** | chat, code, X/Twitter search, social pulse | Real-time data, social intelligence |
| **Perplexity** | research, reason, search | Evidence-based research with citations |
| **Playwright** | browser automation, screenshots | Visual testing, authenticated browsing |
| **ElevenLabs** | TTS, STT, conversational AI | Voice agent development |
| **LunarCrush** | crypto social metrics | Sentiment analysis, social dominance |

## Capability Registry

The `capabilities-registry.json` is the brain of the system -- 68 entries mapping task patterns to optimal tools:

```json
{
  "id": "codex-builder",
  "name": "Codex Builder (GPT-5.2)",
  "triggers": ["build feature", "implement", "refactor"],
  "mcp": "azure-ai-foundry",
  "model": "gpt-5.2-codex",
  "cost_tier": "high",
  "latency": "medium"
}
```

Plans are automatically enriched with capability annotations before execution:

```
3. Implement OAuth2 flow
   -> Agent: codex-builder
   -> Skills: azure-unified
   -> MCP: azure-ai-foundry, memory
   -> Confidence: 0.85
```

## Rules System (6 Domain Modules)

Rules load on-demand based on task context:

| Rule Module | Trigger | Key Enforcements |
|-------------|---------|-----------------|
| `code-quality.md` | new file, refactor, commit | Schema-first SQL, serialization tests, bias detection |
| `db-safety.md` | SQL, migration, database | Cross-DB isolation, pre-query verification, safe migrations |
| `visual-validation.md` | screenshot, UI, design | Playwright + Gemini validation, B2B SaaS standards |
| `azure-deploy.md` | deploy, pipeline, Azure | Post-push verification, rollback procedures |
| `voice-agent-tuning.md` | voice, ElevenLabs, TTS | Arabic/Hebrew TTS, 3-lever humanization, SSML rules |
| `project-config.md` | project setup, workspace | Session lifecycle, context management, FPF-Lite reasoning |

## Production Stats

This system has been used across **7 production systems** for 9 months:

- **15 Azure Function Apps** managed
- **174,000+ function executions** monitored
- **300+ automated tests** maintained
- **37 project contexts** tracked
- **148+ sessions** with cross-session memory

## Design Philosophy

1. **Thin Router**: Lightweight intent detection, heavy delegation to specialists
2. **Hooks > Documentation**: Rules are enforced, not just documented
3. **Capability-First Planning**: Plans reference specific tools before execution
4. **Cross-Session Memory**: Every session builds on previous knowledge
5. **Cost-Aware Routing**: Each capability has cost/latency metadata
6. **Hostile Review**: `code-judge` runs adversarial audits on every major change
7. **Human-in-the-Loop**: Generate options, human decides (Rule #12)

## Repository Structure

```
.claude/
  CLAUDE.md                          # Root config: identity, 12 rules, routing
  capabilities-registry.json         # 68 capability entries with triggers + metadata
  rules/
    code-quality.md                  # Language standards, schema-first, test gates
    db-safety.md                     # Cross-DB isolation, migration safety
    visual-validation.md             # Playwright + Gemini screenshot validation
    azure-deploy.md                  # CI/CD safety, rollback procedures
    voice-agent-tuning.md            # ElevenLabs, Arabic TTS, SSML
    project-config.md                # Session lifecycle, context management
  hooks/
    schema-verify.sh                 # Pre-tool: block SQL without schema query
    dead-code-check.sh               # Pre-tool: block commits with orphan files
    stop-verify.sh                   # Post-tool: require proof before "done"
    deploy-gate.sh                   # Pre-tool: block premature verification
    session-start-enhanced.sh        # Session: load git context + project state
    README.md                        # Hook system documentation
  skills/
    multi-model-debate/
      instructions.md                # 6-model council protocol
    enforce-capabilities/
      instructions.md                # Plan enrichment with capability annotations
    ship-it/
      instructions.md                # Anti-perfectionism gate
    pre-mortem/
      instructions.md                # Risk assessment protocol
    README.md                        # How to create skills
  agents/
    architect-planner.md             # Design/planning agent
    code-worker.md                   # Implementation agent
    code-judge.md                    # Hostile review agent
    README.md                        # Agent system overview
docs/
  architecture.md                    # Detailed architecture with diagrams
```

## What You Can Learn From This

- **How to structure a multi-agent Claude Code setup** -- not just one CLAUDE.md, but a full system
- **How to enforce rules with hooks** -- shell scripts that run at tool boundaries
- **How to route tasks to optimal models** -- capability registry with cost/latency metadata
- **How to persist context across sessions** -- status.json, decisions.log, Memory MCP
- **Real production lessons** -- every "Origin:" comment is a real incident that shaped a rule

## Contributing

PRs welcome. This is a living system that evolves with new models and tools.

If you add a new rule, include an "Origin:" comment explaining what production incident created it. Rules without origin stories are just opinions.

## License

MIT
