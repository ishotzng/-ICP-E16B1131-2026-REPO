# Shell Scripting Automation - Runbook

## Overview
This project provides PowerShell automation scripts for common DevOps tasks:
- **Backup** (`backup-script.ps1`): Timestamped archives with retention-based cleanup
- **Cleanup** (`cleanup-script.ps1`): Temp file purging and disk space reporting
- **Deployment** (`deploy-script.ps1`): Multi-stage deploy simulation
- **Scheduling** (`schedule-tasks.ps1`): Cron-equivalent task registration

## Pre-requisites
- Windows PowerShell 5.1+
- Execution Policy set to RemoteSigned or Bypass

## Script Details

### backup-script.ps1
```
.\backup-script.ps1 -SourcePaths @("C:\Projects") -Destination "D:\Backups" -RetentionDays 7
```
Creates `.zip` archives with timestamp naming, logs to `.\logs\backup.log`.

### cleanup-script.ps1
```
.\cleanup-script.ps1 -DryRun                          # Preview only
.\cleanup-script.ps1 -DaysOld 1                         # Delete files older than 1 day
```
Cleans `%TEMP%`, `C:\Windows\Temp`, and Recycle Bin. Shows freed space.

### deploy-script.ps1
```
.\deploy-script.ps1 -AppName "MyApp" -Environment "staging" -Version "1.0.0"
```
Simulates: validate → artifact → build → test → deploy → health check.

### schedule-tasks.ps1
```
.\schedule-tasks.ps1 -SetupAll           # Register daily tasks
.\schedule-tasks.ps1 -Status             # Check task status
.\schedule-tasks.ps1 -RemoveAll          # Remove all tasks
```
Backup at 2:00 AM daily, Cleanup at 3:00 AM daily (runs as SYSTEM).

## Troubleshooting
| Issue | Solution |
|-------|----------|
| "Execution Policy" error | Run: `Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass` |
| Log file missing | Scripts auto-create the `.\logs\` directory |
| Task not running | Check Task Scheduler > Microsoft > Windows > TaskScheduler |

## File Locations
```
Week2/
├── backup-script.ps1
├── cleanup-script.ps1
├── deploy-script.ps1
└── schedule-tasks.ps1
Week3/
└── RUNBOOK.md
```
