# CI/CD Pipeline - Runbook

## Pipeline Configuration
- **File**: `.github/workflows/cicd.yml`
- **Runners**: `ubuntu-latest` (lint, build), `windows-latest` (test, deploy)

## How to Trigger
| Method | Action |
|--------|--------|
| Push to `main` | Automatic full pipeline |
| Open PR to `main` | Lint + Test only (no deploy) |
| Manual | Go to Actions tab > CI/CD Pipeline > Run workflow |

## Viewing Results
1. Go to GitHub repo > **Actions** tab
2. Click on the latest workflow run
3. Each stage is color-coded: ✅ green / ❌ red

## Artifacts
After a successful run:
1. Go to the workflow run page
2. Scroll to **Artifacts** section
3. Download: `deployment-package`, `test-results`, `deploy-logs-*`

## Troubleshooting
| Issue | Fix |
|-------|-----|
| Pipeline not triggering | Verify `main` branch exists and workflow is on default branch |
| Test step fails | Check `logs/test-results.txt` artifact |
| Deploy step fails | Review `logs/deploy-*.log` in deploy-logs artifact |
| Syntax error in PowerShell | Run locally: `$ast = [System.Management.Automation.Language.Parser]::ParseFile('script.ps1', [ref]$null, [ref]$errors)` |
