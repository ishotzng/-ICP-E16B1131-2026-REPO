<#
.SYNOPSIS
    Schedules automation scripts as Windows Scheduled Tasks.
.DESCRIPTION
    Creates scheduled tasks for backup, cleanup, and deployment scripts.
    Equivalent to cron jobs on Linux.
.EXAMPLE
    .\schedule-tasks.ps1 -SetupAll
#>

param(
    [switch]$SetupAll,
    [switch]$RemoveAll,
    [switch]$Status
)

$scriptsPath = Split-Path -Parent $PSCommandPath
$backupScript = Join-Path $scriptsPath "backup-script.ps1"
$cleanupScript = Join-Path $scriptsPath "cleanup-script.ps1"

function Write-Info {
    param([string]$Msg)
    Write-Host "[INFO] $Msg"
}

function New-ScheduledTaskJob {
    param(
        [string]$TaskName,
        [string]$ScriptPath,
        [string]$Arguments,
        [string]$Frequency,
        [string]$At
    )

    $action = New-ScheduledTaskAction -Execute "powershell.exe" `
        -Argument "-NoProfile -ExecutionPolicy Bypass -File `"$ScriptPath`" $Arguments"

    $trigger = New-ScheduledTaskTrigger -Daily -At $At

    $principal = New-ScheduledTaskPrincipal -UserId "SYSTEM" -LogonType ServiceAccount -RunLevel Highest

    try {
        Register-ScheduledTask -TaskName $TaskName -Action $action -Trigger $trigger -Principal $principal -Force
        Write-Info "Created task: $TaskName (Daily at $At)"
    }
    catch {
        Write-Host "[ERROR] Failed to create task '$TaskName': $_" -ForegroundColor Red
    }
}

if ($Status) {
    Write-Info "Checking scheduled tasks..."
    $tasks = @("ICP-Backup", "ICP-Cleanup")
    foreach ($t in $tasks) {
        $task = Get-ScheduledTask -TaskName $t -ErrorAction SilentlyContinue
        if ($task) {
            Write-Info "  $t : $($task.State)"
        }
        else {
            Write-Info "  $t : NOT FOUND"
        }
    }
    return
}

if ($RemoveAll) {
    Write-Info "Removing scheduled tasks..."
    foreach ($t in @("ICP-Backup", "ICP-Cleanup")) {
        Unregister-ScheduledTask -TaskName $t -Confirm:$false -ErrorAction SilentlyContinue
        Write-Info "  Removed: $t"
    }
    return
}

if ($SetupAll) {
    Write-Info "Setting up scheduled tasks (equivalent to cron jobs)...`n"

    New-ScheduledTaskJob -TaskName "ICP-Backup" `
        -ScriptPath $backupScript `
        -Arguments "-SourcePaths @(\"C:\Users\HP-USER\Documents\") -Destination \"C:\Backups\" -RetentionDays 7" `
        -Frequency "Daily" -At "02:00AM"

    New-ScheduledTaskJob -TaskName "ICP-Cleanup" `
        -ScriptPath $cleanupScript `
        -Arguments "-DaysOld 1" `
        -Frequency "Daily" -At "03:00AM"

    Write-Host "`nTasks created. Run with -Status to verify." -ForegroundColor Green
    return
}

Write-Host "Usage:" -ForegroundColor Yellow
Write-Host "  .\schedule-tasks.ps1 -SetupAll    (Create daily tasks)"
Write-Host "  .\schedule-tasks.ps1 -RemoveAll   (Remove all tasks)"
Write-Host "  .\schedule-tasks.ps1 -Status      (Check task status)"
