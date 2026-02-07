#!/usr/bin/env bash
set -euo pipefail

# ─────────────────────────────────────────────────────────────────
# Hook: session-start-enhanced.sh
# Event: Session Start
# Purpose: Load project context for a new Claude Code session
#
# This hook runs at the beginning of every session. It injects:
#   1. Git context (branch, recent commits, uncommitted changes)
#   2. Previous session state (status.json, decisions.log)
#   3. Project-specific configuration
#   4. Active blockers and next steps
#
# Why this exists:
#   Claude Code sessions start with no memory of previous work.
#   This hook bridges the gap by loading structured project state,
#   enabling true cross-session continuity.
# ─────────────────────────────────────────────────────────────────

PROJECT_ROOT="${PROJECT_ROOT:-.}"
CLAUDE_DIR="$PROJECT_ROOT/.claude"
OUTPUT_FILE="$CLAUDE_DIR/session-context.md"

# Ensure .claude directory exists
mkdir -p "$CLAUDE_DIR"

echo "# Session Context (Auto-Generated)" > "$OUTPUT_FILE"
echo "Generated: $(date -u +%Y-%m-%dT%H:%M:%SZ)" >> "$OUTPUT_FILE"
echo "" >> "$OUTPUT_FILE"

# ─── Section 1: Git Context ──────────────────────────────────────

echo "## Git Context" >> "$OUTPUT_FILE"
echo "" >> "$OUTPUT_FILE"

# Current branch
BRANCH=$(git branch --show-current 2>/dev/null || echo "unknown")
echo "**Branch**: \`$BRANCH\`" >> "$OUTPUT_FILE"

# Last 5 commits
echo "" >> "$OUTPUT_FILE"
echo "### Recent Commits" >> "$OUTPUT_FILE"
echo '```' >> "$OUTPUT_FILE"
git log --oneline -5 2>/dev/null >> "$OUTPUT_FILE" || echo "  (no git history)" >> "$OUTPUT_FILE"
echo '```' >> "$OUTPUT_FILE"

# Uncommitted changes
CHANGES=$(git status --short 2>/dev/null || echo "")
if [ -n "$CHANGES" ]; then
    echo "" >> "$OUTPUT_FILE"
    echo "### Uncommitted Changes" >> "$OUTPUT_FILE"
    echo '```' >> "$OUTPUT_FILE"
    echo "$CHANGES" >> "$OUTPUT_FILE"
    echo '```' >> "$OUTPUT_FILE"
fi

# ─── Section 2: Project Status ────────────────────────────────────

echo "" >> "$OUTPUT_FILE"
echo "## Project Status" >> "$OUTPUT_FILE"
echo "" >> "$OUTPUT_FILE"

STATUS_FILE="$CLAUDE_DIR/status.json"
if [ -f "$STATUS_FILE" ]; then
    # Extract key fields from status.json
    if command -v jq &>/dev/null; then
        SUMMARY=$(jq -r '.currentState.summary // "No summary"' "$STATUS_FILE" 2>/dev/null)
        BLOCKERS=$(jq -r '.blockers[]? // empty' "$STATUS_FILE" 2>/dev/null)
        NEXT_STEPS=$(jq -r '.nextSteps[]?.description // empty' "$STATUS_FILE" 2>/dev/null)

        echo "**Summary**: $SUMMARY" >> "$OUTPUT_FILE"

        if [ -n "$BLOCKERS" ]; then
            echo "" >> "$OUTPUT_FILE"
            echo "### Blockers" >> "$OUTPUT_FILE"
            echo "$BLOCKERS" | while read -r BLOCKER; do
                echo "- $BLOCKER" >> "$OUTPUT_FILE"
            done
        fi

        if [ -n "$NEXT_STEPS" ]; then
            echo "" >> "$OUTPUT_FILE"
            echo "### Next Steps" >> "$OUTPUT_FILE"
            echo "$NEXT_STEPS" | while read -r STEP; do
                echo "- $STEP" >> "$OUTPUT_FILE"
            done
        fi
    else
        echo '```json' >> "$OUTPUT_FILE"
        cat "$STATUS_FILE" >> "$OUTPUT_FILE"
        echo '```' >> "$OUTPUT_FILE"
    fi
else
    echo "*No status.json found. This may be a new project.*" >> "$OUTPUT_FILE"
fi

# ─── Section 3: Recent Decisions ──────────────────────────────────

echo "" >> "$OUTPUT_FILE"
echo "## Recent Decisions" >> "$OUTPUT_FILE"
echo "" >> "$OUTPUT_FILE"

DECISIONS_FILE="$CLAUDE_DIR/decisions.log"
if [ -f "$DECISIONS_FILE" ]; then
    echo '```' >> "$OUTPUT_FILE"
    tail -10 "$DECISIONS_FILE" >> "$OUTPUT_FILE"
    echo '```' >> "$OUTPUT_FILE"
else
    echo "*No decisions.log found.*" >> "$OUTPUT_FILE"
fi

# ─── Section 4: Previous Session ──────────────────────────────────

echo "" >> "$OUTPUT_FILE"
echo "## Previous Session" >> "$OUTPUT_FILE"
echo "" >> "$OUTPUT_FILE"

SESSION_HISTORY="$CLAUDE_DIR/session-history.md"
if [ -f "$SESSION_HISTORY" ]; then
    # Show last 20 lines of session history
    echo '```' >> "$OUTPUT_FILE"
    tail -20 "$SESSION_HISTORY" >> "$OUTPUT_FILE"
    echo '```' >> "$OUTPUT_FILE"
else
    echo "*No session history found.*" >> "$OUTPUT_FILE"
fi

# ─── Done ──────────────────────────────────────────────────────────

echo ""
echo "[session-start] Context loaded:"
echo "  Branch: $BRANCH"
echo "  Status: $([ -f "$STATUS_FILE" ] && echo 'loaded' || echo 'not found')"
echo "  Decisions: $([ -f "$DECISIONS_FILE" ] && wc -l < "$DECISIONS_FILE" || echo '0') entries"
echo "  Context file: $OUTPUT_FILE"
