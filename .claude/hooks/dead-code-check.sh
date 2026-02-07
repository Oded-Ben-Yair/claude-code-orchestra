#!/usr/bin/env bash
set -euo pipefail

# ─────────────────────────────────────────────────────────────────
# Hook: dead-code-check.sh
# Event: PreToolUse (git commit)
# Enforces: Rule 4 — NO committing files without import path
#
# This hook runs before every git commit. It checks that every new
# or modified file has a traceable import path from the project's
# entry point(s). Files without a path are orphans — dead code.
#
# How it works:
#   1. Gets the list of staged files (git diff --cached)
#   2. For each new/modified .py or .ts file:
#      a. Extracts the module name
#      b. Greps the codebase for imports of that module
#      c. If zero imports found, checks __init__.py chains
#      d. If still zero, blocks the commit
#
# Why this exists:
#   Origin: Feb 2026 — Bulk file creation during a refactor left
#   4 modules with no import path. They deployed successfully but
#   were never called, wasting CI/CD time and creating confusion.
# ─────────────────────────────────────────────────────────────────

PROJECT_ROOT="${PROJECT_ROOT:-.}"

# Get staged files (new or modified)
STAGED_FILES=$(git diff --cached --name-only --diff-filter=AM 2>/dev/null || echo "")

if [ -z "$STAGED_FILES" ]; then
    echo "[dead-code-check] No staged files to check."
    exit 0
fi

ORPHANS=""
CHECKED=0
SKIPPED=0

for FILE in $STAGED_FILES; do
    # Only check source files
    case "$FILE" in
        *.py|*.ts|*.tsx|*.js|*.jsx)
            ;;
        *)
            SKIPPED=$((SKIPPED + 1))
            continue
            ;;
    esac

    # Skip test files, configs, and entry points
    case "$FILE" in
        *test*|*spec*|*__pycache__*|*.config.*|function_app.py|main.py|app.py|index.ts|index.js|page.tsx)
            SKIPPED=$((SKIPPED + 1))
            continue
            ;;
    esac

    CHECKED=$((CHECKED + 1))

    # Extract module name (without extension)
    MODULE_NAME=$(basename "$FILE" | sed 's/\.[^.]*$//')

    # Check for imports of this module
    IMPORT_COUNT=0

    # Python imports
    if [[ "$FILE" == *.py ]]; then
        IMPORT_COUNT=$(grep -r "from.*${MODULE_NAME}\s*import\|import\s*${MODULE_NAME}" \
            --include="*.py" "$PROJECT_ROOT" 2>/dev/null | \
            grep -v "^${FILE}:" | wc -l || echo "0")

        # Also check __init__.py chains
        if [ "$IMPORT_COUNT" -eq 0 ]; then
            IMPORT_COUNT=$(grep -r "${MODULE_NAME}" \
                --include="__init__.py" "$PROJECT_ROOT" 2>/dev/null | wc -l || echo "0")
        fi
    fi

    # TypeScript/JavaScript imports
    if [[ "$FILE" == *.ts || "$FILE" == *.tsx || "$FILE" == *.js || "$FILE" == *.jsx ]]; then
        IMPORT_COUNT=$(grep -r "from.*['\"].*${MODULE_NAME}['\"]\\|require.*['\"].*${MODULE_NAME}['\"]" \
            --include="*.ts" --include="*.tsx" --include="*.js" --include="*.jsx" \
            "$PROJECT_ROOT" 2>/dev/null | \
            grep -v "^${FILE}:" | wc -l || echo "0")
    fi

    if [ "$IMPORT_COUNT" -eq 0 ]; then
        ORPHANS="${ORPHANS}\n  - ${FILE} (no imports found)"
    fi
done

if [ -n "$ORPHANS" ]; then
    echo "====================================================================="
    echo "  BLOCKED by dead-code-check hook (Rule 4)"
    echo "====================================================================="
    echo ""
    echo "  The following files have NO import path from entry point:"
    echo -e "$ORPHANS"
    echo ""
    echo "  Either:"
    echo "    1. Add an import from an existing module"
    echo "    2. Wire it through __init__.py"
    echo "    3. Remove it from the commit (git reset HEAD <file>)"
    echo ""
    echo "  Checked: $CHECKED files | Skipped: $SKIPPED files"
    echo "====================================================================="
    exit 1
fi

echo "[dead-code-check] All $CHECKED source files have import paths. ($SKIPPED skipped)"
exit 0
