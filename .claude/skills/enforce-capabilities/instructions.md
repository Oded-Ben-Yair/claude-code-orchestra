# Skill: /enforce-capabilities

## Purpose

Auto-enrich implementation plans with capability annotations. Before any plan is executed, this skill maps each step to the optimal agent, MCP tool, and skill -- ensuring no step runs on the wrong model.

## When to Use

**MANDATORY** before executing ANY multi-step plan. This is not optional.

## Protocol

### Step 1: Load Capability Registry

Read `.claude/capabilities-registry.json` to get the full mapping of triggers to tools.

### Step 2: Analyze Plan Steps

For each step in the plan:
1. Extract the task intent (what is being done)
2. Match against capability triggers
3. Assign the optimal agent and MCP tools

### Step 3: Annotate the Plan

Add capability annotations to each step:

**Before:**
```markdown
1. Research current OAuth2 best practices
2. Design the authentication flow
3. Implement the OAuth2 service
4. Write integration tests
5. Deploy and verify
```

**After:**
```markdown
1. Research current OAuth2 best practices
   -> Agent: research-specialist
   -> MCP: perplexity_research
   -> Cost: low | Latency: medium

2. Design the authentication flow
   -> Agent: architect-planner
   -> MCP: gemini-query (thinking=high)
   -> Skills: /pre-mortem (auth = risky domain)
   -> Cost: medium | Latency: high

3. Implement the OAuth2 service
   -> Agent: code-worker
   -> MCP: azure_chat (gpt-5.2-codex)
   -> Skills: /enforce-capabilities (recursive check)
   -> Cost: high | Latency: medium

4. Write integration tests
   -> Agent: code-worker
   -> MCP: grok_code (fast iteration)
   -> Cost: low | Latency: low

5. Deploy and verify
   -> Agent: azure-devops-specialist
   -> Hooks: deploy-gate.sh, stop-verify.sh
   -> Cost: low | Latency: high (pipeline wait)
```

### Step 4: Verify Availability

For each assigned MCP:
- Check if the MCP server is configured and accessible
- If unavailable, assign a fallback:

| Primary | Fallback | Notes |
|---------|----------|-------|
| gemini-query | azure_chat (GPT-5.2) | Loses multimodal, keeps reasoning |
| grok_code | Native Claude | Loses speed, keeps quality |
| perplexity_research | gemini-query + search | Loses citations, keeps depth |
| azure_deepseek_reason | gemini-query (thinking=high) | Loses math focus, keeps reasoning |

### Step 5: Cost Summary

Generate a cost estimate for the full plan:

```markdown
## Plan Cost Estimate
| Step | Agent | MCP | Cost Tier |
|------|-------|-----|-----------|
| 1 | research-specialist | perplexity | low |
| 2 | architect-planner | gemini | medium |
| 3 | code-worker | azure (GPT-5.2) | high |
| 4 | code-worker | grok | low |
| 5 | azure-devops | -- | low |

**Estimated total: ~$0.35**
**Estimated time: ~15 minutes**
```

## Output Format

Return the annotated plan to the orchestrator. The plan must not be executed until annotations are complete.

## Anti-Patterns

- **Do not skip this skill** because "it's a simple task." Simple tasks still benefit from correct tool routing.
- **Do not assign all steps to Claude.** The whole point is delegation to specialists.
- **Do not ignore fallbacks.** If an MCP is down, the plan should still work.
