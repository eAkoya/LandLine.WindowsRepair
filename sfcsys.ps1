# sfcsys.ps1
# Runs System File Checker.
$ErrorActionPreference = "Stop"

$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
    [Security.Principal.WindowsBuiltInRole]::Administrator
)
if (-not $isAdmin) {
    Write-Error "Run this script from an elevated PowerShell window (Run as administrator)."
    exit 1
}

Write-Host "Starting System File Checker..." -ForegroundColor Cyan
& sfc.exe /scannow
$sfcExitCode = $LASTEXITCODE

if ($sfcExitCode -eq 0) {
    Write-Host "SFC completed. Review the message above for the scan result." -ForegroundColor Green
    exit 0
}
else {
    Write-Warning "SFC returned exit code $sfcExitCode. Review its output and CBS.log for details."
    exit $sfcExitCode
}
