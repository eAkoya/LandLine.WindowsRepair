# srsys.ps1
# Resets Windows Mobile Hotspot configuration stored by the icssvc service.
# A registry backup is created on the Desktop before any values are removed.
$ErrorActionPreference = 'Stop'

$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
    [Security.Principal.WindowsBuiltInRole]::Administrator
)
if (-not $isAdmin) {
    Write-Error 'Run this script from an elevated PowerShell window (Run as administrator).'
    exit 1
}

$reg = 'HKLM\SYSTEM\CurrentControlSet\Services\icssvc\Settings'
$path = 'HKLM:\SYSTEM\CurrentControlSet\Services\icssvc\Settings'
$backup = Join-Path ([Environment]::GetFolderPath('Desktop')) 'icssvc-backup.reg'

Write-Host 'Creating registry backup...'
& reg.exe export $reg $backup /y
if ($LASTEXITCODE -ne 0) {
    Write-Error "Registry backup failed (reg.exe exit code $LASTEXITCODE). No settings were changed."
    exit $LASTEXITCODE
}
Write-Host "Backup created: $backup" -ForegroundColor Green

try {
    Write-Host 'Stopping icssvc...'
    $service = Get-Service -Name 'icssvc' -ErrorAction Stop
    if ($service.Status -ne 'Stopped') {
        Stop-Service -Name 'icssvc' -Force -ErrorAction Stop
        (Get-Service -Name 'icssvc').WaitForStatus('Stopped', [TimeSpan]::FromSeconds(30))
    }

    Write-Host 'Removing Windows Mobile Hotspot settings...'
    foreach ($valueName in @(
        'PrivateConnectionSettings',
        'PreferredPublicInterface',
        'PublicConnectionSettings'
    )) {
        Remove-ItemProperty -Path $path -Name $valueName -ErrorAction SilentlyContinue
        Write-Host "Processed: $valueName"
    }

    Write-Host 'Starting icssvc...'
    Start-Service -Name 'icssvc' -ErrorAction Stop
    Write-Host 'Windows Mobile Hotspot settings reset completed.' -ForegroundColor Green
    Write-Host "Registry backup: $backup"
}
catch {
    Write-Error "The reset did not complete successfully: $($_.Exception.Message)`nThe registry backup is available at: $backup"
    exit 1
}