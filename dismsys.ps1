# dismsys.ps1
# Runs the Windows component-store repair using DISM.
$ErrorActionPreference = "Stop"

$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
    [Security.Principal.WindowsBuiltInRole]::Administrator
)
if (-not $isAdmin) {
    Write-Error "Run this script from an elevated PowerShell window (Run as administrator)."
    exit 1
}

Write-Host "Starting DISM component-store repair..." -ForegroundColor Cyan
& DISM.exe /Online /Cleanup-Image /RestoreHealth
$dismExitCode = $LASTEXITCODE

if ($dismExitCode -eq 0) {
    Write-Host "DISM completed successfully." -ForegroundColor Green
    exit 0
}
elseif ($dismExitCode -eq 3010) {
    Write-Warning "DISM completed successfully; Windows reports that a restart is required."
    exit 3010
}
else {
    Write-Error "DISM failed with exit code $dismExitCode."
    exit $dismExitCode
}
