#!/usr/bin/env bash
set -euo pipefail

# ─────────────────────────────────────────────────────────────────
# Hook: schema-verify.sh
# Event: PreToolUse (SQL execution)
# Enforces: Rule 3 — NO SQL against assumed schema
#
# This hook runs before any SQL tool call. It checks whether the
# current session has queried information_schema for the target
# table. If not, it blocks the query and requires schema discovery.
#
# How it works:
#   1. Intercepts the SQL statement from the tool call
#   2. Extracts table names from FROM/JOIN/INTO clauses
#   3. Checks a session file (.claude/schema-verified.txt) for
#      evidence of prior information_schema queries on those tables
#   4. Blocks if any table hasn't been schema-verified
#
# Why this exists:
#   Origin: Jan 2026 — 3 algorithms broke in production querying
#   columns that didn't exist. One schema query before writing code
#   prevents entire categories of silent failures.
# ─────────────────────────────────────────────────────────────────

SCHEMA_LOG="${PROJECT_ROOT:-.}/.claude/schema-verified.txt"

# Ensure the tracking file exists
touch "$SCHEMA_LOG" 2>/dev/null || true

# The SQL statement is passed via environment or stdin
# In practice, adapt this to your Claude Code hook interface
SQL_STATEMENT="${TOOL_INPUT_SQL:-}"

if [ -z "$SQL_STATEMENT" ]; then
    # No SQL to check — allow
    exit 0
fi

# Skip if this IS a schema query (information_schema, pg_catalog, LIMIT 5)
if echo "$SQL_STATEMENT" | grep -qi "information_schema\|pg_catalog\|pg_tables"; then
    # Extract the table being explored and log it
    TABLE_NAME=$(echo "$SQL_STATEMENT" | grep -oP "table_name\s*=\s*'([^']+)'" | head -1 | grep -oP "'([^']+)'" | tr -d "'")
    if [ -n "$TABLE_NAME" ]; then
        echo "$TABLE_NAME" >> "$SCHEMA_LOG"
        echo "[schema-verify] Logged schema discovery for: $TABLE_NAME"
    fi
    exit 0
fi

# Extract table names from the SQL statement
# Matches: FROM table, JOIN table, INTO table, UPDATE table
TABLES=$(echo "$SQL_STATEMENT" | grep -oiP '(?:FROM|JOIN|INTO|UPDATE)\s+([a-zA-Z_][a-zA-Z0-9_]*)' | awk '{print $2}' | sort -u)

if [ -z "$TABLES" ]; then
    # Can't determine tables — allow with warning
    echo "[schema-verify] WARNING: Could not extract table names from SQL. Proceeding."
    exit 0
fi

# Check each table against the verified log
UNVERIFIED=""
for TABLE in $TABLES; do
    if ! grep -qi "^${TABLE}$" "$SCHEMA_LOG" 2>/dev/null; then
        UNVERIFIED="${UNVERIFIED} ${TABLE}"
    fi
done

if [ -n "$UNVERIFIED" ]; then
    echo "====================================================================="
    echo "  BLOCKED by schema-verify hook (Rule 3)"
    echo "====================================================================="
    echo ""
    echo "  The following tables have NOT been schema-verified this session:"
    echo "  $UNVERIFIED"
    echo ""
    echo "  Run this first:"
    echo "    SELECT column_name, data_type"
    echo "    FROM information_schema.columns"
    echo "    WHERE table_name = '<table>';"
    echo ""
    echo "  Then retry your query."
    echo "====================================================================="
    exit 1
fi

echo "[schema-verify] All tables verified. Proceeding."
exit 0
