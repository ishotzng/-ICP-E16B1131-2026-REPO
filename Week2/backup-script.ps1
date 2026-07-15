<#
.SYNOPSIS
    Automated backup script with rotation and logging.
.DESCRIPTION
    Backs up specified directories with timestamped archives,
    rotates old backups, and logs all operations.
.EXAMPLE
    .\backup-script.ps1 -SourcePaths @("C:\Projects", "C:\Documents") -Destination "D:\Backups"
#>

param(
    [Parameter(Mandatory = $true)]
    [string[]]$SourcePaths,

    [Parameter(Mandatory = $true)]
    [string]$Destination,

    [int]$RetentionDays = 7,

    [string]$LogPath = ".\logs\backup.log"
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

function Invoke-Backup {
    param([string]$Source, [string]$DestDir)

    if (-not (Test-Path $Source)) {
        Write-Log -Message "Source '$Source' not found. Skipping." -Level "WARN"
        return $false
    }

    $folderName = Split-Path $Source -Leaf
    $timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
    $archiveName = "$($folderName)_$timestamp.zip"
    $archivePath = Join-Path $DestDir $archiveName

    try {
        Compress-Archive -Path $Source -DestinationPath $archivePath -Force
        Write-Log -Message "Backup completed: $archivePath" -Level "INFO"
        return $true
    }
    catch {
        Write-Log -Message "Backup failed for '$Source': $_" -Level "ERROR"
        return $false
    }
}

function Invoke-Cleanup {
    param([string]$DestDir)

    $cutoff = (Get-Date).AddDays(-$RetentionDays)
    $oldBackups = Get-ChildItem -Path $DestDir -Filter "*.zip" | Where-Object {
        $_.LastWriteTime -lt $cutoff
    }

    foreach ($backup in $oldBackups) {
        try {
            Remove-Item -Path $backup.FullName -Force
            Write-Log -Message "Removed old backup: $($backup.Name)" -Level "INFO"
        }
        catch {
            Write-Log -Message "Failed to remove '$($backup.Name)': $_" -Level "ERROR"
        }
    }

    Write-Log -Message "Cleanup complete. Removed $($oldBackups.Count) old backup(s)." -Level "INFO"
}

# --- Main ---
Write-Log -Message "=== Backup Job Started ==="

# Ensure destination exists
if (-not (Test-Path $Destination)) {
    New-Item -ItemType Directory -Path $Destination -Force | Out-Null
    Write-Log -Message "Created destination directory: $Destination" -Level "INFO"
}

# Backup each source
$successCount = 0
foreach ($src in $SourcePaths) {
    if (Invoke-Backup -Source $src -DestDir $Destination) {
        $successCount++
    }
}

# Rotate old backups
Invoke-Cleanup -DestDir $Destination

Write-Log -Message "=== Backup Job Finished: $successCount/$($SourcePaths.Count) succeeded ==="
Write-Host "`nBackup log saved to: $LogPath"
