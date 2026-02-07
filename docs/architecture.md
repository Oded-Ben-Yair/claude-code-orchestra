# Architecture: Claude Code Orchestra v8.0

## Thin Router Architecture

The core design principle is **thin routing, heavy delegation**. The router (CLAUDE.md) is lightweight -- it detects intent and dispatches to the right combination of agents, skills, and MCP tools. All heavy lifting happens in the specialists.

```
                        +------------------+
                        |   User Request   |
                        +--------+---------+
                                 |
                                 v
                    +------------+------------+
                    |    CLAUDE.md (Router)    |
                    |   - Intent detection    |
                    |   - Rule loading        |
                    |   - Module dispatch     |
                    +------------+------------+
                                 |
              +------------------+------------------+
              |                  |                  |
              v                  v                  v
     +--------+------+  +-------+-------+  +-------+-------+
     | On-Demand     |  | Capability    |  | Hook          |
     | Rules (6)     |  | Registry (68) |  | System (26)   |
     +--------+------+  +-------+-------+  +-------+-------+
              |                  |                  |
              v                  v                  v
     +--------+------+  +-------+-------+  +-------+-------+
     | Domain        |  | Agent         |  | Validation    |
     | Guidance      |  | Selection     |  | Gates         |
     +---------------+  +-------+-------+  +---------------+
                                |
              +-----------------+-----------------+
              |                 |                 |
              v                 v                 v
     +--------+------+  +------+-------+  +------+-------+
     | Core Agents   |  | Specialists  |  | MCP Tools    |
     | planner       |  | research     |  | Gemini       |
     | worker        |  | reasoning    |  | GPT-5.2      |
     | judge         |  | realtime     |  | Grok         |
     +---------------+  | gemini       |  | Perplexity   |
                        | devops       |  | DeepSeek     |
                        +--------------+  | Playwright   |
                                          | ElevenLabs   |
                                          +--------------+
```

## Component Layers

### Layer 1: Intent Detection (CLAUDE.md)

The root config file serves as a lightweight router:

1. **Rule Loading**: Checks On-Demand Modules table. If the task mentions "SQL," load `db-safety.md`. If "deploy," load `azure-deploy.md`.

2. **Skill Matching**: Checks if a specific skill is triggered (e.g., user says "debate this" -> `/multi-model-debate`).

3. **Agent Routing**: Based on task type, selects the starting agent (usually `architect-planner`).

### Layer 2: Rules (On-Demand Modules)

Rules are domain-specific guidance files loaded only when relevant:

```
Task: "Add a migration for the users table"
  -> Triggers: SQL, migration, database
  -> Loads: rules/db-safety.md
  -> Injects: Pre-query checklist, migration safety, DDL permissions
```

Rules are NOT enforced (that's hooks' job). They provide guidance and best practices.

### Layer 3: Capability Registry

The `capabilities-registry.json` maps task patterns to optimal tools:

```json
{
  "id": "deep-research",
  "triggers": ["research", "investigate", "what do experts say"],
  "agent": "research-specialist",
  "mcp": "perplexity_research",
  "model": "sonar-deep-research",
  "cost_tier": "medium",
  "latency": "high"
}
```

The `/enforce-capabilities` skill uses this registry to annotate plans before execution.

### Layer 4: Agent Pipeline

The core pipeline follows Plan -> Implement -> Verify:

```
architect-planner -----> code-worker -----> code-judge
    |                        |                  |
    | Structured handoff     | Code + tests     | Verdict
    | (JSON)                 | (files)          | (APPROVE/REVISE/REJECT)
    v                        v                  v
  Plan with                Implementation     Review with
  capability               following          hostile path
  annotations              patterns           tracing
```

### Layer 5: Hook System

Hooks are the enforcement layer. They run at tool boundaries:

```
                Tool Call
                   |
                   v
            +------+------+
            | PreToolUse  |  <-- schema-verify, dead-code-check, deploy-gate
            | Hooks       |
            +------+------+
                   |
                   | (blocked or allowed)
                   v
            +------+------+
            | Tool        |
            | Execution   |
            +------+------+
                   |
                   v
            +------+------+
            | PostToolUse |  <-- quality-validation, test-tracker
            | Hooks       |
            +------+------+
                   |
                   v
                Result
```

### Layer 6: MCP Integration

MCP (Model Context Protocol) servers provide access to external LLMs:

```
Claude Code (orchestrator)
    |
    +-- gemini-query -----------> Google Gemini 3 Pro
    +-- azure_chat ------------> Azure AI (GPT-5.2, DeepSeek)
    +-- grok_code -------------> xAI Grok 4
    +-- perplexity_research ---> Perplexity Sonar
    +-- playwright ------------> Browser automation
    +-- elevenlabs ------------> ElevenLabs voice AI
    +-- lunarcrush ------------> LunarCrush crypto data
```

Each MCP connection has cost and latency metadata used for routing decisions.

## Cross-Session Memory

Sessions are ephemeral, but the system maintains continuity through:

1. **status.json**: Current project state, blockers, next steps
2. **decisions.log**: Append-only architectural decision log
3. **session-history.md**: Previous session summaries
4. **session-start-enhanced.sh**: Hook that loads all of the above at session start
5. **Memory MCP**: Key-value store for long-term patterns

```
Session N                          Session N+1
    |                                  |
    | (work happens)                   | session-start-enhanced.sh
    |                                  |   loads: status.json
    | /end-of-session                  |   loads: decisions.log
    |   writes: status.json            |   loads: session-history.md
    |   writes: decisions.log          |   loads: Memory MCP
    |   writes: session-history.md     |
    |   writes: Memory MCP             v
    v                              Full context restored
```

## Cost-Aware Routing

Each capability has cost/latency metadata:

| Cost Tier | Models | When to Use |
|-----------|--------|-------------|
| Free | Claude (native) | Simple tasks, coordination |
| Low | Grok (fast) | Quick code gen, social data |
| Medium | Perplexity, Gemini | Research, multimodal analysis |
| High | GPT-5.2 Codex | Complex multi-file implementations |
| Very High | Multi-model debate | Major architectural decisions |

The `/enforce-capabilities` skill includes cost estimates in plan annotations, so you know the price before executing.

## Failure Modes and Recovery

| Failure | Detection | Recovery |
|---------|-----------|----------|
| MCP server down | Timeout or error response | Fallback model (see capability registry) |
| Hook blocks incorrectly | False positive | Manual override with explanation |
| Agent produces bad output | code-judge rejects | REVISE loop back to code-worker |
| Plan is wrong | Implementation reveals issues | Back to architect-planner |
| Context window exceeded | Auto-compaction trigger | pre-compact-save.sh preserves state |

## Evolution

This system evolved over 9 months across 7 production systems:

- **v1-v3**: Single CLAUDE.md, no hooks, no agents. Manual everything.
- **v4-v5**: Added rules and hooks. Reduced production incidents by ~60%.
- **v6**: Added agent system. Moved from 1 agent to 26 narrow agents.
- **v7**: Consolidated to 11 agents. Added capability registry.
- **v8**: Added skills, MCP integrations, cross-session memory. Current version.

Each version was driven by a specific production incident. The "Origin:" comments throughout the rules document these incidents.
