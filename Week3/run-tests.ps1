<#
.SYNOPSIS
    Test runner for Shell Scripting Automation project.
#>

$testResults = @{ Passed = 0; Failed = 0; Total = 0 }
$testLog = ".\logs\test-results.txt"

New-Item -ItemType Directory -Path ".\logs" -Force | Out-Null

function Test-Case {
    param([string]$Name, [ScriptBlock]$Script)
    $testResults.Total++
    try {
        & $Script
        $testResults.Passed++
        Write-Host "[PASS] $Name" -ForegroundColor Green
    }
    catch {
        $testResults.Failed++
        Write-Host "[FAIL] $Name : $_" -ForegroundColor Red
    }
}

Write-Host "============================================" -ForegroundColor Cyan
Write-Host "   Shell Scripting Automation - Test Suite  " -ForegroundColor Cyan
Write-Host "============================================" -ForegroundColor Cyan

# Test 1: Backup creates archive
Test-Case -Name "backup-script.ps1: creates backup archive" -Script {
    $testDir = ".\test-tmp\backup-source"
    $backupDest = ".\test-tmp\backup-dest"
    Remove-Item ".\test-tmp" -Recurse -Force -ErrorAction SilentlyContinue
    New-Item -ItemType Directory -Path $testDir -Force | Out-Null
    New-Item -ItemType Directory -Path $backupDest -Force | Out-Null
    Set-Content -Path "$testDir\test.txt" -Value "hello" -Force

    & ".\Week2\backup-script.ps1" -SourcePaths @((Resolve-Path $testDir).Path) `
        -Destination (Resolve-Path $backupDest).Path `
        -RetentionDays 30 -LogPath ".\logs\test-backup.log"

    $backups = Get-ChildItem -Path $backupDest -Filter "*.zip"
    if ($backups.Count -eq 0) { throw "No backup archive created" }
    Write-Host "  Backup file: $($backups[0].Name)" -ForegroundColor Gray
}

# Test 2: Cleanup dry run
Test-Case -Name "cleanup-script.ps1: dry run succeeds" -Script {
    & ".\Week2\cleanup-script.ps1" -TempPaths @("$env:TEMP") -DaysOld 0 -DryRun -LogPath ".\logs\test-cleanup.log"
}

# Test 3: Deploy simulation
Test-Case -Name "deploy-script.ps1: deployment succeeds" -Script {
    & ".\Week2\deploy-script.ps1" -AppName "TestApp" -Environment "development" -Version "1.0.0" -LogPath ".\logs\test-deploy.log"
    if (-not (Test-Path ".\deployments\TestApp")) { throw "Deployment directory not created" }
    Write-Host "  Deploy dir: .\deployments\TestApp" -ForegroundColor Gray
}

# Test 4: Schedule tasks status
Test-Case -Name "schedule-tasks.ps1: status check succeeds" -Script {
    & ".\Week2\schedule-tasks.ps1" -Status -ErrorAction Stop
}

# Cleanup
Remove-Item ".\test-tmp" -Recurse -Force -ErrorAction SilentlyContinue
Remove-Item ".\deployments" -Recurse -Force -ErrorAction SilentlyContinue

Write-Host ""
Write-Host "============================================" -ForegroundColor Cyan
Write-Host "   Results: $($testResults.Passed)/$($testResults.Total) passed"
if ($testResults.Failed -gt 0) {
    Write-Host "   FAILURES: $($testResults.Failed)" -ForegroundColor Red
}
Write-Host "============================================" -ForegroundColor Cyan

$testResults | ConvertTo-Json | Set-Content -Path $testLog
