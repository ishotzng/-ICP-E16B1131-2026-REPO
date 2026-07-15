<#
.SYNOPSIS
    Automated cleanup and disk space management.
.DESCRIPTION
    Cleans temp files, old logs, recycle bin, and reports
    disk space before and after cleanup.
.EXAMPLE
    .\cleanup-script.ps1 -TempPaths @("C:\Temp", "$env:TEMP") -DryRun
#>

param(
    [string[]]$TempPaths = @("$env:TEMP", "$env:WINDIR\Temp"),
    [switch]$DryRun,
    [int]$DaysOld = 1,
    [string]$LogPath = ".\logs\cleanup.log"
)

# Ensure log directory exists
$logDir = Split-Path $LogPath -Parent
if (-not (Test-Path $logDir)) {
    New-Item -ItemType Directory -Path $logDir -Force | Out-Null
}

function Write-Log {
    param([string]$Message, [string]$Level = "INFO")
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $logEntry = "[$timestamp] [$Level] $Message"
    Write-Host $logEntry
    Add-Content -Path $LogPath -Value $logEntry
}

function Get-DiskInfo {
    param([string]$Drive)

    $disk = Get-PSDrive -Name $Drive -ErrorAction SilentlyContinue
    if ($disk -and $disk.Free -gt 0) {
        $freeGB = [math]::Round($disk.Free / 1GB, 2)
        $usedGB = [math]::Round(($disk.Used) / 1GB, 2)
        $totalGB = [math]::Round(($disk.Free + $disk.Used) / 1GB, 2)
        return @{
            Free  = $freeGB
            Used  = $usedGB
            Total = $totalGB
        }
    }
    return $null
}

function Clear-TempFiles {
    param([string]$Path)

    if (-not (Test-Path $Path)) {
        Write-Log -Message "Path not found: $Path" -Level "WARN"
        return 0
    }

    try {
        $cutoff = (Get-Date).AddDays(-$DaysOld)
        $files = Get-ChildItem -Path $Path -Recurse -File -ErrorAction SilentlyContinue |
                 Where-Object { $_.LastWriteTime -lt $cutoff }

        $totalSize = ($files | Measure-Object -Property Length -Sum).Sum
        $count = $files.Count

        if ($DryRun) {
            Write-Log -Message "[DRY-RUN] Would remove $count files ($([math]::Round($totalSize / 1MB, 2)) MB) from $Path" -Level "INFO"
        }
        else {
            $files | Remove-Item -Force -ErrorAction SilentlyContinue
            $sizeMB = [math]::Round($totalSize / 1MB, 2)
            Write-Log -Message "Cleaned $count files ($sizeMB MB) from $Path" -Level "INFO"
        }
        return $count
    }
    catch {
        Write-Log -Message "Error cleaning $Path : $_" -Level "ERROR"
        return 0
    }
}

# --- Main ---
Write-Log -Message "=== Cleanup Job Started ==="
if ($DryRun) { Write-Log -Message "DRY RUN MODE - No files will be deleted" -Level "WARN" }

# Show disk space before
$diskInfo = Get-DiskInfo -Drive "C"
if ($diskInfo) {
    Write-Log -Message "Disk C: ${($diskInfo).Free}GB free / ${($diskInfo).Total}GB total" -Level "INFO"
}

# Clean temp directories
$totalCleaned = 0
foreach ($path in $TempPaths) {
    $totalCleaned += Clear-TempFiles -Path $path
}

# Empty recycle bin (only if not dry run)
if (-not $DryRun) {
    try {
        try {
            $shell = New-Object -ComObject Shell.Application
            $recycleBin = $shell.NameSpace(0xa)
            if ($recycleBin.Items().Count -gt 0) {
                $recycleBin.Items() | ForEach-Object { $_.InvokeVerb("delete") }
                Write-Log -Message "Emptied Recycle Bin" -Level "INFO"
            }
        }
        catch { }
    }
    catch {
        Write-Log -Message "Could not empty Recycle Bin: $_" -Level "WARN"
    }
}

# Show disk space after
$diskAfter = Get-DiskInfo -Drive "C"
if ($diskAfter) {
    Write-Log -Message "Disk C after cleanup: ${($diskAfter).Free}GB free"
}

Write-Log -Message "=== Cleanup Job Finished ==="
Write-Host "`nCleanup log saved to: $LogPath"
