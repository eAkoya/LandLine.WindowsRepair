# btsys.ps1
# Restarts the Windows Bluetooth Support Service without removing paired devices.
$ErrorActionPreference = 'Stop'

$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
    [Security.Principal.WindowsBuiltInRole]::Administrator
)
if (-not $isAdmin) {
    Write-Error 'Run this script from an elevated PowerShell window (Run as administrator).'
    exit 1
}

try {
    $service = Get-Service -Name 'bthserv' -ErrorAction Stop
    Write-Host "Bluetooth Support Service status: $($service.Status)"

    if ($service.Status -eq 'Running') {
        Write-Host 'Stopping Bluetooth Support Service...'
        Stop-Service -Name 'bthserv' -ErrorAction Stop
        (Get-Service -Name 'bthserv').WaitForStatus('Stopped', [TimeSpan]::FromSeconds(30))
    }

    Write-Host 'Starting Bluetooth Support Service...'
    Start-Service -Name 'bthserv' -ErrorAction Stop
    (Get-Service -Name 'bthserv').WaitForStatus('Running', [TimeSpan]::FromSeconds(30))

    Write-Host 'Bluetooth Support Service is running.' -ForegroundColor Green
    Write-Host 'Paired devices and Bluetooth drivers were not removed.'
}
catch {
    Write-Error "Bluetooth service restart failed: $($_.Exception.Message)"
    exit 1
}