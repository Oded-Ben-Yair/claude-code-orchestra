#!/usr/bin/env bash
set -euo pipefail

# ─────────────────────────────────────────────────────────────────
# Hook: deploy-gate.sh
# Event: PreToolUse (verification after deploy)
# Enforces: Rule 6 — NO verifying before pipeline completes
#
# This hook runs when the agent attempts to verify a deployment
# (e.g., curl to production URL, database query after push).
# It checks that the CI/CD pipeline has actually completed.
#
# How it works:
#   1. Detects verification intent (curl to prod, SELECT after push)
#   2. Checks pipeline status via Azure DevOps CLI or GitHub Actions
#   3. Blocks if pipeline is still running or hasn't been triggered
#
# Why this exists:
#   Origin: Multiple incidents where verification queries showed
#   PRE-deployment data because the pipeline hadn't finished yet.
#   This led to false "everything works" conclusions.
# ─────────────────────────────────────────────────────────────────

# Configuration — adapt these to your CI/CD platform
DEVOPS_ORG="${AZURE_DEVOPS_ORG:-}"
DEVOPS_PROJECT="${AZURE_DEVOPS_PROJECT:-}"
DEPLOY_LOG="${PROJECT_ROOT:-.}/.claude/deploy-status.log"

# Check if we recently pushed (within last 10 minutes)
LAST_PUSH_TIME=""
if [ -f "$DEPLOY_LOG" ]; then
    LAST_PUSH_TIME=$(tail -1 "$DEPLOY_LOG" 2>/dev/null | grep -oP '\d{4}-\d{2}-\d{2}T\d{2}:\d{2}' || echo "")
fi

if [ -z "$LAST_PUSH_TIME" ]; then
    # No recent push detected — allow verification
    echo "[deploy-gate] No recent push detected. Verification allowed."
    exit 0
fi

# Check pipeline status
# This section is platform-specific. Adapt for GitHub Actions, GitLab CI, etc.

# Azure DevOps example:
if [ -n "$DEVOPS_ORG" ] && [ -n "$DEVOPS_PROJECT" ]; then
    # Get the latest pipeline run
    PIPELINE_STATUS=$(az pipelines runs list \
        --org "$DEVOPS_ORG" \
        --project "$DEVOPS_PROJECT" \
        --top 1 \
        --query "[0].status" \
        -o tsv 2>/dev/null || echo "unknown")

    case "$PIPELINE_STATUS" in
        completed)
            RESULT=$(az pipelines runs list \
                --org "$DEVOPS_ORG" \
                --project "$DEVOPS_PROJECT" \
                --top 1 \
                --query "[0].result" \
                -o tsv 2>/dev/null || echo "unknown")

            if [ "$RESULT" = "succeeded" ]; then
                echo "[deploy-gate] Pipeline completed successfully. Verification allowed."
                exit 0
            else
                echo "====================================================================="
                echo "  WARNING: Pipeline completed with result: $RESULT"
                echo "  Verification may show unexpected state."
                echo "====================================================================="
                exit 0  # Allow but warn
            fi
            ;;
        inProgress|notStarted)
            echo "====================================================================="
            echo "  BLOCKED by deploy-gate hook (Rule 6)"
            echo "====================================================================="
            echo ""
            echo "  Pipeline status: $PIPELINE_STATUS"
            echo "  Cannot verify deployment until pipeline completes."
            echo ""
            echo "  Wait for completion, then retry."
            echo "  Check status: az pipelines runs list --top 1"
            echo "====================================================================="
            exit 1
            ;;
        *)
            echo "[deploy-gate] Pipeline status unknown ($PIPELINE_STATUS). Proceeding with caution."
            exit 0
            ;;
    esac
fi

# GitHub Actions example (if using GitHub):
if command -v gh &>/dev/null; then
    GH_STATUS=$(gh run list --limit 1 --json status --jq '.[0].status' 2>/dev/null || echo "unknown")

    case "$GH_STATUS" in
        completed)
            echo "[deploy-gate] GitHub Actions run completed. Verification allowed."
            exit 0
            ;;
        in_progress|queued)
            echo "====================================================================="
            echo "  BLOCKED by deploy-gate hook (Rule 6)"
            echo "====================================================================="
            echo ""
            echo "  GitHub Actions status: $GH_STATUS"
            echo "  Cannot verify deployment until pipeline completes."
            echo "====================================================================="
            exit 1
            ;;
    esac
fi

echo "[deploy-gate] No CI/CD status available. Proceeding."
exit 0
