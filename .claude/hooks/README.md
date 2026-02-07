# Hook System

Hooks are shell scripts that enforce rules at tool boundaries. They run automatically before or after specific Claude Code events, preventing bad states before they happen.

## How Hooks Work

Claude Code supports three hook events:

| Event | When It Fires | Purpose |
|-------|--------------|---------|
| **PreToolUse** | Before a tool call executes | Block dangerous operations |
| **PostToolUse** | After a tool call completes | Validate results, log artifacts |
| **Stop** | When session ends or "done" is declared | Require proof of completion |

## Hook Configuration

Hooks are configured in your Claude Code settings. Each hook maps an event to a script:

```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "sql",
        "script": ".claude/hooks/schema-verify.sh"
      },
      {
        "matcher": "commit",
        "script": ".claude/hooks/dead-code-check.sh"
      },
      {
        "matcher": "deploy-verify",
        "script": ".claude/hooks/deploy-gate.sh"
      }
    ],
    "Stop": [
      {
        "script": ".claude/hooks/stop-verify.sh"
      }
    ],
    "SessionStart": [
      {
        "script": ".claude/hooks/session-start-enhanced.sh"
      }
    ]
  }
}
```

## Hook Contracts

### Environment Variables

Hooks receive context through environment variables:

| Variable | Description | Example |
|----------|-------------|---------|
| `PROJECT_ROOT` | Absolute path to project | `/home/user/projects/alpha` |
| `TOOL_NAME` | Name of the tool being called | `sql_execute` |
| `TOOL_INPUT_SQL` | SQL statement (for SQL hooks) | `SELECT * FROM users` |
| `SESSION_ID` | Current session identifier | `session-2026-02-03-001` |

### Exit Codes

| Code | Meaning | Effect |
|------|---------|--------|
| `0` | Allow | Tool call proceeds |
| `1` | Block | Tool call is prevented, message shown |
| `2` | Warn | Tool call proceeds with warning |

### Output

- **stdout**: Displayed to the user as feedback
- **stderr**: Logged but not displayed

## Included Hooks

### schema-verify.sh (PreToolUse)
**Enforces Rule 3**: No SQL against assumed schema.
- Intercepts SQL statements before execution
- Checks if `information_schema` was queried for target tables
- Blocks queries against unverified tables

### dead-code-check.sh (PreToolUse)
**Enforces Rule 4**: No orphan files in commits.
- Runs before `git commit`
- Checks each staged file for import paths from entry points
- Blocks commits with unreachable files

### stop-verify.sh (Stop)
**Enforces Rule 2**: No claiming "done" without proof.
- Runs when session ends
- Checks for test results, screenshots, or API response logs
- Blocks completion without evidence

### deploy-gate.sh (PreToolUse)
**Enforces Rule 6**: No verifying before pipeline completes.
- Runs before verification after a push
- Checks CI/CD pipeline status
- Blocks premature verification

### session-start-enhanced.sh (SessionStart)
**Purpose**: Load project context for new sessions.
- Injects git context (branch, commits, changes)
- Loads project status, blockers, next steps
- Bridges cross-session continuity

## Creating Custom Hooks

1. Create an executable script in `.claude/hooks/`:
```bash
#!/usr/bin/env bash
set -euo pipefail

# Document: which rule this enforces, why it exists
# Check: the condition that should block/allow
# Output: clear message explaining what happened

if [ some_condition ]; then
    echo "BLOCKED: Explanation of why"
    exit 1
fi

echo "Allowed: Explanation"
exit 0
```

2. Make it executable: `chmod +x .claude/hooks/your-hook.sh`
3. Map it to an event in your hook configuration
4. Test both the pass and fail cases

## Design Principles

1. **Fast**: Hooks run on every tool call. Keep them under 500ms.
2. **Deterministic**: Same input = same output. No network calls in pre-tool hooks.
3. **Informative**: Block messages must explain WHY and HOW to fix.
4. **Incremental**: Start with one hook, add more as pain points emerge.
5. **Idempotent**: Running the same hook twice should produce the same result.
