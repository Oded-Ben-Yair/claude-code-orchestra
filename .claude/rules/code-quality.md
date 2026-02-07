# Code Quality Rules

## Language Standards

### Python
- Formatter: `black` (line 88) | Linter: `ruff` | Type hints: required | Docstrings: Google style

### TypeScript
- Formatter: `prettier` | Linter: `eslint` | Named exports preferred

## Error Handling

Specific exceptions with context. Log error, re-raise with meaningful message. NEVER `except: pass`.

## Production Wiring Check (MANDATORY for new files)

Before committing any new module:
```bash
grep -r "from <module> import" *.py shared/**/*.py
# Zero results = NOT WIRED = FIX BEFORE COMMIT
```
Trace: entry point (function_app.py / page.tsx) -> your new code. No path = dead code.

## Hostile Audit Gate (MANDATORY for 3+ new files)

After implementing 3+ files in one session:
1. Launch code-judge with hostile review mandate
2. Judge traces production code paths (every file reachable from entry point?)
3. Judge verifies SQL queries match real schema
4. Judge checks for dead imports / uncalled functions
5. Fix all critical/high findings before committing

## Schema-First Development (MANDATORY)

```python
# ALWAYS before writing any SQL:
cur.execute("""SELECT column_name FROM information_schema.columns
    WHERE table_name = %s""", (table,))
actual = {r[0] for r in cur.fetchall()}
# Then verify expected columns exist in actual
```

## Serverless Data Flow

**NEVER** use @property in dataclasses crossing serverless function boundaries.
JSON.dumps() drops @property methods. Compute values BEFORE handoff.

```python
# BAD: @property lost in serialization
@dataclass
class Item:
    value: float
    @property
    def display(self): return f"{self.value:.2f}%"  # LOST!

# GOOD: Pre-computed field
@dataclass
class Item:
    value: float
    display: str  # Computed at creation time
```

## Test Standards

- New code: 80% min | Critical: 95% | Bug fixes: regression test required
- Test serialization: `json.loads(json.dumps(context))` for cross-process data
- After 2 failed fixes: ADD LOGGING instead of re-reading code

## Prediction System Evaluation (MANDATORY for <500 samples)

- Use **permutation tests** and **bootstrap confidence intervals** for significance -- NOT t-tests
- Standard parametric tests assume normality and are unreliable at small sample sizes

Origin: Feb 2026 -- Production ML evaluation had ~100-500 evaluated predictions. Parametric tests gave misleading p-values.

## Multi-Layer Bias Detection (Prediction Systems)

When investigating prediction system bias (e.g., bullish-only, always-neutral):
1. **Check each processing layer independently**: prompt -> parser -> consensus -> abstention -> output
2. **Each layer may look reasonable alone** but compound silently (e.g., LLM positivity + parser `>=` default + aggressive k_threshold = 0% bearish)
3. **Trace one input end-to-end** through all layers before concluding root cause
4. **Use asset_profile JOIN** for category lookups instead of hardcoded symbol CASE statements

Origin: Feb 2026 -- 3 compounding biases in an ML pipeline produced 37.7% bullish, 0% bearish. Each layer looked correct in isolation.

## Debugging Discipline

- Broad `except Exception` silently swallows NameError/TypeError -- always use specific exception types
- When removing features, grep ALL references: result dicts, log statements, template variables -- not just imports
- After 2 failed fix attempts: ADD LOGGING to trace runtime values, don't re-read code a 3rd time
- Confidence filtering doesn't improve ensemble LLM outputs if confidence doesn't correlate with correctness
- Test what production sees: `json.loads(json.dumps(context))` catches @property and serialization bugs

## Security

No hardcoded creds | No .env in commits | Parameterized SQL | Validate input | Redact sensitive logs

## File Deletion Safety (MANDATORY for shared/ and CI/CD paths)

**NEVER bulk-delete files from CI/CD trigger paths** (`shared/`, `function_app.py`, `requirements.txt`, `host.json`).

```bash
# BEFORE deleting ANY file from shared/:
# 1. Check grep (necessary but NOT sufficient)
grep -r "from shared.module import" *.py shared/**/*.py

# 2. Check __init__.py chains (grep misses these)
grep -r "module_name" shared/**/__init__.py

# 3. Check dynamic imports
grep -r "importlib\|__import__" *.py shared/**/*.py

# 4. Delete ONE file, push, verify pipeline succeeds + function count > 0
az functionapp function list -g <resource-group> -n <app-name> --query "length(@)"
# Must be > 0. If 0 -> revert immediately.

# 5. Only then proceed to next file
```

- Origin: Feb 2026 -- Bulk cleanup deleted 4 files with zero grep imports. Deploy succeeded but function app had 0 functions. Full production outage requiring git revert.
- Automated dead code detection has **87% false positive rate** -- never trust without exhaustive manual verification.

## Data-Aware Visualization Code

When implementing size/importance tiers, category buckets, or visual hierarchy in data visualizations:
- **NEVER** use value-based thresholds when real data may cluster in narrow ranges
- **ALWAYS** use index-based assignment: sort, then assign tier by array position
- **ALWAYS** test with actual API data, not assumed distributions
- Dynamic range normalization: map actual min-max to full visual range (e.g., scores 37-64 -> pixels 50-500)

Origin: Feb 2026 -- Scores clustered 37-64 in production data. Value threshold `>= tier1Threshold` made ALL 111 assets Tier 1. Index-based fix: `if (index < tier1Count)` guarantees exact percentile splits.

## Pipeline Output Quality Gate (MANDATORY)

After ANY change to a multi-stage processing pipeline:

1. **Run a real input through the full pipeline**
2. **Assert OUTPUT properties, not just status**:
   - Segment count > expected minimum for input duration
   - Speaker count matches expectation
   - Output/input length ratio < 5x (hallucination check)
   - Speaker labels present in final output
3. **Never claim "fixed" based on**:
   - Pipeline status = completed (status doesn't measure quality)
   - Unit tests passing (tests verify code, not pipeline quality)
   - Code logic reading correctly (logic != runtime behavior)
   - Deployment succeeding (deployed != working)

Origin: Feb 2026 -- Audio processing pipeline "fixed" 4 times across sessions. Each time verified status=completed + unit tests pass. Actual output: 3-8 segments for a 23-min 2-person call. Finally verifying output found 52 segments.

## LLM Structured Output Parsing (MANDATORY)

When asking an LLM (GPT, Gemini) to return structured output:

1. **NEVER use exact string matching** (`token in ("A", "B")`)
2. **Use permissive regex extraction**: `re.findall(r'\b([AB])\b', output.upper())`
3. **Add a fallback parser** (split by comma, check last char, etc.)
4. **Log the raw LLM response** (first 200 chars) for debugging
5. **Assert expected output count** matches input count

Origin: Feb 2026 -- GPT parser used exact match, silently dropped all labels. Regex findall went from 3 segments to 52.

## Pipeline Format Contracts (MANDATORY for multi-stage pipelines)

When multiple pipeline stages transform the same data (speaker labels, timestamps, translations):

1. **Single canonical format** -- Define format in ONE shared constant/module, not per-stage
2. **Never run AI cleanup after formatting** -- AI (Gemini, GPT) will destroy structured labels, timestamps, speaker markers. Run cleanup on RAW text first, THEN apply formatting
3. **Post-format validation must be READ-ONLY** -- Generate warnings, never modify
4. **Test regex against ACTUAL output** -- A regex for `Speaker [HH:MM:SS]:` is a no-op when pipeline produces `[Speaker MM:SS]`

Origin: Feb 2026 -- Stage A produced `[Speaker MM:SS]` but Stage B expected `Speaker [HH:MM:SS]:`. Every fix to one stage was destroyed by the next.

## String Templating Safety (MANDATORY)

**NEVER** use Python `.format()` on strings containing user-generated text (transcripts, translations, multilingual text). Curly braces `{}` in the text crash `.format()` with KeyError/ValueError.

```python
# BAD: Crashes on user text with braces
template = "Summary: {}".format(user_transcript)

# GOOD: Safe delimiter replacement
template = "Summary: %%CONTENT%%"
result = template.replace("%%CONTENT%%", user_transcript)
```

This applies to ALL template building where the text portion is not developer-controlled.

Origin: Feb 2026 -- Multilingual transcripts with `{}` crashed .format() in production.

## Key Anti-Patterns

- Unit tests pass != integration works (test full call chains with real data)
- "Code written" != done (verify with real data in production)
- grep zero imports != safe to delete (check __init__.py, dynamic imports, module scanning)
- Pipeline status=completed != output correct (verify segment counts, label counts, length ratios)
