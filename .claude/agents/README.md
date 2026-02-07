# Agent System

## Overview

The agent system uses **11 consolidated agents** organized into two tiers:

- **Core agents** (3): Handle the Plan -> Implement -> Verify cycle
- **Specialist agents** (8): Handle domain-specific tasks with dedicated MCP focus

## Core Pipeline

```
User Request
    |
    v
[architect-planner]  -->  Design plan, present options
    |
    v
[code-worker]  -->  Implement plan, write tests
    |
    v
[code-judge]  -->  Hostile review, find problems
    |
    +--> APPROVE --> Ship
    +--> REVISE  --> Back to code-worker
    +--> REJECT  --> Back to architect-planner
```

## Agent Roster

### Core Agents (Included in This Repo)

| Agent | File | Role | Primary MCP |
|-------|------|------|-------------|
| architect-planner | `architect-planner.md` | Design plans | Gemini (thinking=high) |
| code-worker | `code-worker.md` | Implement plans | GPT-5.2 Codex |
| code-judge | `code-judge.md` | Hostile review | Grok + Azure |

### Specialist Agents (Not Included -- Project-Specific)

| Agent | Role | MCP Focus |
|-------|------|-----------|
| research-specialist | Academic/market research | Perplexity |
| reasoning-specialist | Math, algorithms | DeepSeek V3.2 |
| realtime-specialist | Social media, trending | Grok |
| gemini-specialist | Vision, PDFs, video | Gemini 3 Pro |
| azure-devops-specialist | CI/CD, infrastructure | Azure CLI |
| worktree-specialist | Git branching, parallel dev | Git |
| cleanup-specialist | Tech debt, refactoring | Code analysis |
| voice-specialist | Voice AI, TTS tuning | ElevenLabs |

## Agent Design Principles

### 1. Single Responsibility
Each agent has ONE domain, ONE primary MCP. An agent that does everything well does nothing well.

### 2. Structured Handoffs
Agents communicate through structured JSON handoffs, not prose. This enables:
- Clear input/output contracts
- Automatic routing
- Retry logic

### 3. Model Awareness
Each agent knows which LLM model is optimal for its task. The capability registry maps tasks to models.

### 4. Hostile Review
The `code-judge` is intentionally adversarial. It assumes code is wrong and requires proof of correctness. This catches issues that collaborative review misses.

## Consolidation History

The system originally had 26 narrow agents (e.g., `gemini-pdf-reader`, `gemini-image-analyzer`, `gemini-video-parser`, `gemini-design-reviewer` -- all doing slightly different Gemini tasks). These were consolidated into 11 based on the principle:

> **One specialist agent per MCP focus outperforms many narrow agents per task type.**

The narrow agents had overlapping capabilities, confusing routing, and inconsistent behavior. The consolidated agents have clear boundaries and predictable behavior.

## Creating a New Agent

1. Create `.claude/agents/your-agent.md`
2. Define these sections:
   - **Role**: One sentence
   - **Model Preference**: Primary, fallback
   - **Identity**: Persona and behavior style
   - **Input**: What it expects
   - **Process**: Step-by-step protocol
   - **Output Format**: Structured handoff schema
   - **Anti-Patterns**: What it must NOT do

3. Add to the capability registry if it handles specific triggers
4. Test with real tasks before relying on it

## Anti-Patterns

- **Agent soup**: Don't create an agent for every task. Start with the core 3, add specialists only when routing is ambiguous.
- **Chatty handoffs**: Handoffs should be structured data, not paragraphs of prose.
- **Implicit routing**: Every agent should be explicitly assigned to tasks, not discovered at runtime.
- **Scope creep in agents**: If `code-worker` starts doing reviews, that's `code-judge`'s job.
