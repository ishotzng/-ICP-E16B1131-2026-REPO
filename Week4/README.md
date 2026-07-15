# CI/CD Pipeline - Project Documentation

## Overview
A complete CI/CD pipeline using GitHub Actions that automates:
- **Lint/Validate**: PowerShell syntax checking and YAML validation
- **Test**: Automated test suite for all automation scripts
- **Build**: Creating deployable artifacts
- **Deploy**: Simulated deployment to staging and production environments

## Pipeline Stages

### 1. Lint (`lint` job)
- Runs on `ubuntu-latest` (Windows-compatible syntax check)
- Parses all PowerShell scripts for syntax errors
- Validates pipeline configuration files

### 2. Test (`test` job)
- Runs on `windows-latest` (actual script execution)
- Executes `Week3/run-tests.ps1` test suite
- Uploads test results as artifacts

### 3. Build (`build` job)
- Creates compressed deployment packages
- Generates metadata JSON (version, timestamp, author)
- Uploads artifacts for deployment stage

### 4. Deploy (`deploy` job)
- Matrix strategy: deploys to `staging` then `production`
- Uses `deploy-script.ps1` for simulated deployment
- Uploads deployment logs

## Trigger Events
- `push` to `main` branch
- `pull_request` to `main` branch
- Manual trigger via `workflow_dispatch`

## Visual Pipeline Flow
```
push/PR → Lint → Test → Build → Deploy(staging) → Deploy(production)
```

## Artifacts Generated
| Artifact | Contents |
|----------|----------|
| `test-results` | Test results JSON |
| `deployment-package` | Compressed scripts + metadata |
| `deploy-logs-*` | Per-environment deployment logs |
