# varsys.ps1
# Sets the machine-level SystemRepair environment variable to this script's path.
$ErrorActionPreference = 'Stop'

$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
    [Security.Principal.WindowsBuiltInRole]::Administrator
)
if (-not $isAdmin) {
    Write-Error 'Run this script from an elevated PowerShell window (Run as administrator).'
    exit 1
}

if ([string]::IsNullOrWhiteSpace($PSCommandPath)) {
    Write-Error 'SystemRepair cannot be set because this script must be run from a saved .ps1 file.'
    exit 1
}

$scriptPath = [System.IO.Path]::GetFullPath($PSCommandPath)
[Environment]::SetEnvironmentVariable('SystemRepair', $scriptPath, 'Machine')
$env:SystemRepair = $scriptPath
Write-Host "SystemRepair path set to: $scriptPath" -ForegroundColor Green