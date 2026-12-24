# srsys.ps1
# Performs the remaining system-repair setup and service refresh.
# Restart is confirmation-based and does not forcibly close applications.
$ErrorActionPreference = "Stop"

$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
    [Security.Principal.WindowsBuiltInRole]::Administrator
)
if (-not $isAdmin) {
    Write-Error "Run this script from an elevated PowerShell window (Run as administrator)."
    exit 1
}

# Store this script's path in the machine-level SystemRepair environment variable.
if ([string]::IsNullOrWhiteSpace($PSCommandPath)) {
    Write-Warning "SystemRepair was not set because this script must be run from a saved .ps1 file."
}
else {
    $scriptPath = [System.IO.Path]::GetFullPath($PSCommandPath)
    [Environment]::SetEnvironmentVariable("SystemRepair", $scriptPath, "Machine")
    $env:SystemRepair = $scriptPath
    Write-Host "SystemRepair path set to: $scriptPath" -ForegroundColor Green
}

# Refresh the Windows Mobile Hotspot / Internet Connection Sharing services.
foreach ($serviceName in @("SharedAccess", "icssvc")) {
    try {
        $service = Get-Service -Name $serviceName -ErrorAction Stop

        if ($service.Status -eq "Running") {
            Restart-Service -Name $serviceName -Force -ErrorAction Stop
            Write-Host "$serviceName restarted." -ForegroundColor Green
        }
        elseif ($service.StartType -ne "Disabled") {
            Start-Service -Name $serviceName -ErrorAction Stop
            Write-Host "$serviceName started." -ForegroundColor Green
        }
        else {
            Write-Warning "$serviceName is disabled; it was not changed."
        }
    }
    catch {
        Write-Warning "Could not refresh $serviceName`: $($_.Exception.Message)"
    }
}

Write-Host ""
Write-Warning "A restart may help complete the repair. Save your work before continuing."
$answer = Read-Host "Restart Windows now? (y/N)"

if ($answer -match '^(y|yes)$') {
    Write-Host "Restarting in 15 seconds. Press Ctrl+C to cancel." -ForegroundColor Yellow
    Start-Sleep -Seconds 15
    & shutdown.exe /r /t 0
    if ($LASTEXITCODE -ne 0) {
        Write-Error "shutdown.exe failed with exit code $LASTEXITCODE."
        exit $LASTEXITCODE
    }
}
else {
    Write-Host "Restart cancelled. You can restart Windows later." -ForegroundColor Cyan
}
