# Cloud Deploy and Git Rules

## Git Remote

```bash
# SSH (preferred)
git remote add origin git@ssh.dev.azure.com:v3/your-org/your-project/<repo-name>
# HTTPS (fallback)
git remote add origin https://your-org@dev.azure.com/your-org/your-project/_git/<repo-name>
# Verify: git remote get-url origin
```

## Commit and Branch Format

```
# Commits: <type>(<scope>): <description>
# Types: feat | fix | refactor | docs | test | chore | perf
# Branches: <type>/<ticket-or-description>
# Example: feature/user-authentication
```

## Post-Push Pipeline Verification (MANDATORY)

After every `git push`:
```bash
# 1. Find pipeline
az pipelines list --org https://dev.azure.com/your-org --project your-project \
  --query "[?contains(name, 'repo-name')]" -o table
# 2. Check if triggered
az pipelines runs list --org https://dev.azure.com/your-org --project your-project \
  --pipeline-ids <id> --top 1 -o table
# 3. Manual trigger if needed
az pipelines run --org https://dev.azure.com/your-org --project your-project \
  --name <pipeline-name> --branch <branch>
# 4. Wait for completion before any verification
```

## Azure Infrastructure

| Key | Value |
|-----|-------|
| Subscription | Your-Subscription-Name |
| Resource Group | your-resource-group |
| Location | your-region |
| Key Vault | your-keyvault-name |

## Safety Rules

- **NEVER** push to unauthorized remotes -- verify remote URL first
- **NEVER** restart function apps manually after deploy -- let pipeline handle cold start
- **NEVER** hardcode credentials -- use Key Vault / env vars
- **NEVER** delete cloud resources without explicit user confirmation
- **NEVER** force push to main/master without explicit confirmation
- **NEVER** modify Key Vault access policies without review
- Secrets via: `az keyvault secret show --vault-name <your-vault> --name <secret>`
- After deploy, verify via **database queries** (APIs may cache)

## Production Apps (Extra Caution)

| App | URL |
|-----|-----|
| Frontend | https://your-app.azurestaticapps.net |
| API | https://your-api.azurewebsites.net |

## Deploy Lessons

- ALWAYS search for existing deploy scripts (`ls *deploy*.sh`) before manual CLI commands
- Manual `curl` to Kudu breaks `WEBSITE_RUN_FROM_PACKAGE=1` apps -- use `az functionapp deployment`
- Kudu zip deploy for frontends without CI/CD: `curl -X POST https://<app>.scm.azurewebsites.net/api/zipdeploy`
- After deploy: check function count via health endpoint, not just HTTP status code
- Verification queries run before pipeline completes show PRE-deployment state -- wait for completion
- Manual restart after pipeline deploy can cause LLM client initialization race conditions -- let cold start happen naturally

## Rollback

```bash
git revert <bad-commit>  # Never reset --hard on shared branches
git push origin main
```
