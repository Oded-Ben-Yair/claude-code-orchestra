# Skill: /multi-model-debate

## Purpose

Run a 6-model council to debate architectural decisions. Each model argues from its strengths, cross-critiques others, and converges on a recommendation through 5 structured rounds.

## When to Use

- Major architectural decisions (new service, database migration, API redesign)
- When you're choosing between 2-3 approaches and want diverse perspectives
- Risk-critical decisions (auth, payments, data pipeline design)
- When Rule #12 applies: "Generate options; human decides"

## When NOT to Use

- Simple bug fixes or one-file changes
- Tasks with clear, unambiguous solutions
- Time-critical fixes ("#urgent")

## Protocol

### Round 1: Independent Analysis

Query each model in parallel with the same prompt:

| Model | MCP Tool | Strength |
|-------|----------|----------|
| Claude | (native) | Nuance, edge cases, safety |
| GPT-5.2 | `azure_chat` | Architecture patterns, enterprise scale |
| Gemini 3 Pro | `gemini-query` (thinking=high) | Systems thinking, long-context analysis |
| Grok 4 | `grok_code` | Practical tradeoffs, real-world examples |
| DeepSeek V3.2 | `azure_deepseek_reason` | Algorithmic correctness, mathematical rigor |
| Perplexity | `perplexity_research` | Current best practices, recent ecosystem changes |

**Prompt template** (adapt per model):
```
Context: [Decision context]
Options:
  A: [Option A description]
  B: [Option B description]
  C: [Option C description, if any]

Analyze each option. For your recommendation:
1. State your preferred option
2. Give 3 specific reasons
3. Identify the biggest risk of your recommendation
4. What would make you change your mind?
```

### Round 2: Cross-Critique

Share Round 1 responses across models. Each model critiques the others:

```
Here are 5 other perspectives on this decision:
[Model A]: [summary]
[Model B]: [summary]
...

Identify:
1. Which argument is strongest and why
2. Which argument has a critical flaw
3. What everyone is missing
4. Your updated recommendation (may change from Round 1)
```

### Round 3: Convergence Check

Count votes. If 4+ models agree: proceed to synthesis.
If split: identify the crux of disagreement and run a focused Round 4.

### Round 4: Focused Debate (if needed)

Narrow to the specific point of disagreement:
```
The council is split on: [specific point]
Arguments for: [summary]
Arguments against: [summary]

Given [additional context/constraints], which position holds?
```

### Round 5: Synthesis

Compile the final recommendation:

```markdown
## Multi-Model Debate: [Decision Title]

### Council Vote
| Model | Round 1 | Round 2 | Final |
|-------|---------|---------|-------|
| Claude | A | A | A |
| GPT-5.2 | B | A | A |
| Gemini | A | A | A |
| Grok | B | B | B |
| DeepSeek | A | A | A |
| Perplexity | A | A | A |

### Recommendation: Option A (5-1)

### Key Arguments
1. [Strongest argument from the majority]
2. [Second strongest]
3. [Third]

### Dissenting View (Grok)
[Why Grok disagreed, and the valid point in its argument]

### Risk Mitigation
[How to address the risks the minority identified]

### Decision for Human
Choose:
- [ ] Option A (council recommendation)
- [ ] Option B (minority position -- valid if [conditions])
- [ ] Option C (not recommended -- [reason])
```

## Output Format

Present the synthesis to the human. WAIT for their decision. Do NOT proceed with any option until the human confirms.

## Cost Awareness

This skill queries 6 models, potentially twice. Estimated cost per debate:
- Round 1: ~$0.15 (6 parallel queries)
- Round 2: ~$0.25 (6 queries with longer context)
- Rounds 3-5: ~$0.10 (targeted follow-ups)
- **Total: ~$0.50 per debate**

Use judiciously. Not every decision needs a council.

## Example Trigger

```
User: "Should we use PostgreSQL or DynamoDB for the event store?"
Agent: "This is an architectural decision affecting data patterns across the system.
        Running /multi-model-debate to get diverse perspectives."
```
