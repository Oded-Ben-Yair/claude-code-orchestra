#!/usr/bin/env bash
set -euo pipefail

# ─────────────────────────────────────────────────────────────────
# Hook: stop-verify.sh
# Event: Stop (session end / "done" declaration)
# Enforces: Rule 2 — NO claiming "done" without proof
#
# This hook runs when the agent attempts to end a session or
# declare a task complete. It checks for evidence of verification:
#   - Test results (pytest, jest, vitest output)
#   - Screenshots (Playwright captures)
#   - API response logs
#   - Database query results
#
# How it works:
#   1. Checks for recent test execution artifacts
#   2. Checks for screenshot files modified in this session
#   3. Checks for API/DB verification logs
#   4. If no evidence found, blocks the "done" declaration
#
# Why this exists:
#   Origin: Multiple incidents across projects where "done" was
#   declared based on code review alone. Every time, production
#   revealed issues that a single test run would have caught.
# ─────────────────────────────────────────────────────────────────

PROJECT_ROOT="${PROJECT_ROOT:-.}"
EVIDENCE_FOUND=0
EVIDENCE_TYPES=""

# Check 1: Recent test results (within last 30 minutes)
if find "$PROJECT_ROOT" -name "*.xml" -path "*test-results*" -mmin -30 2>/dev/null | grep -q .; then
    EVIDENCE_FOUND=$((EVIDENCE_FOUND + 1))
    EVIDENCE_TYPES="${EVIDENCE_TYPES}\n  [PASS] Test results found (XML reports)"
fi

# Check for pytest output in terminal history
if find "$PROJECT_ROOT" -name ".pytest_cache" -mmin -30 2>/dev/null | grep -q .; then
    EVIDENCE_FOUND=$((EVIDENCE_FOUND + 1))
    EVIDENCE_TYPES="${EVIDENCE_TYPES}\n  [PASS] pytest cache updated recently"
fi

# Check for jest/vitest results
if find "$PROJECT_ROOT" -name "coverage" -type d -mmin -30 2>/dev/null | grep -q .; then
    EVIDENCE_FOUND=$((EVIDENCE_FOUND + 1))
    EVIDENCE_TYPES="${EVIDENCE_TYPES}\n  [PASS] Coverage report generated recently"
fi

# Check 2: Screenshots (Playwright MCP or manual)
if find "$PROJECT_ROOT" -name "*.png" -path "*screenshot*" -mmin -30 2>/dev/null | grep -q .; then
    EVIDENCE_FOUND=$((EVIDENCE_FOUND + 1))
    EVIDENCE_TYPES="${EVIDENCE_TYPES}\n  [PASS] Screenshots taken recently"
fi

if find "$PROJECT_ROOT" -path "*playwright-mcp*" -name "*.png" -mmin -30 2>/dev/null | grep -q .; then
    EVIDENCE_FOUND=$((EVIDENCE_FOUND + 1))
    EVIDENCE_TYPES="${EVIDENCE_TYPES}\n  [PASS] Playwright screenshots found"
fi

# Check 3: Session verification log
SESSION_LOG="$PROJECT_ROOT/.claude/session-verification.log"
if [ -f "$SESSION_LOG" ] && find "$SESSION_LOG" -mmin -30 2>/dev/null | grep -q .; then
    EVIDENCE_FOUND=$((EVIDENCE_FOUND + 1))
    EVIDENCE_TYPES="${EVIDENCE_TYPES}\n  [PASS] Session verification log updated"
fi

# Verdict
if [ "$EVIDENCE_FOUND" -eq 0 ]; then
    echo "====================================================================="
    echo "  BLOCKED by stop-verify hook (Rule 2)"
    echo "====================================================================="
    echo ""
    echo "  Cannot declare 'done' without proof of verification."
    echo ""
    echo "  Acceptable proof (at least one):"
    echo "    - Run tests: pytest / jest / vitest"
    echo "    - Take screenshots: Playwright MCP"
    echo "    - Show API response: curl / httpie output"
    echo "    - Show DB query: psql / pgcli output"
    echo ""
    echo "  No verification evidence found in the last 30 minutes."
    echo "====================================================================="
    exit 1
fi

echo "====================================================================="
echo "  stop-verify: Verification evidence found ($EVIDENCE_FOUND types)"
echo "====================================================================="
echo -e "$EVIDENCE_TYPES"
echo ""
exit 0
