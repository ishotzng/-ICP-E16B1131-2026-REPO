<#
.SYNOPSIS
    Simulated deployment automation script.
.DESCRIPTION
    Stages a deployment: validate environment, pull changes,
    build/compile, run tests, deploy, verify health.
.EXAMPLE
    .\deploy-script.ps1 -AppName "MyApp" -Environment "staging" -Version "1.2.3"
#>

param(
    [Parameter(Mandatory = $true)]
    [string]$AppName,

    [Parameter(Mandatory = $true)]
    [ValidateSet("development", "staging", "production")]
    [string]$Environment,

    [string]$Version = "latest",

    [string]$DeployPath = ".\deployments\$AppName",
    [string]$LogPath = ".\logs\deploy.log"
)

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

function Exit-Deploy {
    param([string]$Reason, [int]$ExitCode = 1)
    Write-Log -Message "DEPLOYMENT FAILED: $Reason" -Level "ERROR"
    exit $ExitCode
}

Write-Log -Message "============================================"
Write-Log -Message "Deployment Started: $AppName v$Version to $Environment"
Write-Log -Message "============================================"

# Step 1: Validate environment
Write-Log -Message "[1/5] Validating environment..."
if (-not (Test-Path $DeployPath)) {
    New-Item -ItemType Directory -Path $DeployPath -Force | Out-Null
    Write-Log -Message "Created deploy directory: $DeployPath" -Level "INFO"
}
else {
    Write-Log -Message "Deploy directory exists: $DeployPath" -Level "INFO"
}

# Step 2: Simulate pulling changes
Write-Log -Message "[2/5] Pulling application artifacts..."
$artifactPath = Join-Path $DeployPath "$AppName-$Version.zip"
try {
    # Simulate creating an artifact
    $simulatedFiles = @("app.exe", "config.json", "readme.txt")
    New-Item -ItemType Directory -Path "$DeployPath\source" -Force | Out-Null
    foreach ($file in $simulatedFiles) {
        Set-Content -Path "$DeployPath\source\$file" -Value "Simulated $file for $AppName v$Version" -Force
    }
    Compress-Archive -Path "$DeployPath\source\*" -DestinationPath $artifactPath -Force
    Remove-Item -Path "$DeployPath\source" -Recurse -Force
    Write-Log -Message "Artifact ready: $artifactPath" -Level "INFO"
}
catch {
    Exit-Deploy -Reason "Failed to prepare artifact: $_"
}

# Step 3: Build / compile
Write-Log -Message "[3/5] Build step (simulated)..."
Start-Sleep -Milliseconds 100
Write-Log -Message "Build completed for $AppName v$Version" -Level "INFO"

# Step 4: Run tests
Write-Log -Message "[4/5] Running tests..."
$testResults = @{
    total    = 10
    passed   = 9
    failed   = 1
    skipped  = 0
}
$testResults.failed | ForEach-Object {
    Write-Log -Message "Test FAILED: Endpoint health check timed out" -Level "WARN"
}
Write-Log -Message "Tests: $($testResults.passed)/$($testResults.total) passed"

# In production, fail on test failures
if ($Environment -eq "production" -and $testResults.failed -gt 0) {
    Exit-Deploy -Reason "$($testResults.failed) test(s) failed in production environment"
}

# Step 5: Deploy
Write-Log -Message "[5/5] Deploying to $Environment..."
$releaseDir = Join-Path $DeployPath "releases\$Version"
try {
    Expand-Archive -Path $artifactPath -DestinationPath $releaseDir -Force
    Write-Log -Message "Files extracted to: $releaseDir" -Level "INFO"

    # Simulate health check
    $healthFile = Join-Path $releaseDir "health.json"
    $healthContent = "{`"status`":`"healthy`",`"version`":`"$Version`",`"environment`":`"$Environment`"}"
    Set-Content -Path $healthFile -Value $healthContent -Force
    Write-Log -Message "Health check: OK" -Level "INFO"
}
catch {
    Exit-Deploy -Reason "Deployment step failed: $_"
}

Write-Log -Message "============================================"
Write-Log -Message "Deployment Successful: $AppName v$Version deployed to $Environment"
Write-Log -Message "============================================"
Write-Host "`nDeployment log saved to: $LogPath"
