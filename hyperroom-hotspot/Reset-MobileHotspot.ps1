# Reset Windows Mobile Hotspot configuration (icssvc)
# Run from an elevated PowerShell session.

$ErrorActionPreference = 'Stop'
$reg = 'HKLM\SYSTEM\CurrentControlSet\Services\icssvc\Settings'
$path = 'HKLM:\SYSTEM\CurrentControlSet\Services\icssvc\Settings'
$backup = Join-Path ([Environment]::GetFolderPath('Desktop')) 'icssvc-backup.reg'

# Verify elevation.
$identity = [Security.Principal.WindowsIdentity]::GetCurrent()
$principal = [Security.Principal.WindowsPrincipal]::new($identity)
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    throw 'Run PowerShell as Administrator.'
}

if (-not (Test-Path -LiteralPath $path)) {
    throw "Registry key not found: $path"
}

# Create backup first. Do not modify anything if export fails.
& reg.exe export $reg $backup /y | Out-Null
if ($LASTEXITCODE -ne 0) {
    throw "Registry backup failed. Nothing was changed."
}

# Stop service, remove only the three Mobile Hotspot settings, then start service.
Stop-Service -Name icssvc -Force -ErrorAction SilentlyContinue
'PrivateConnectionSettings','PreferredPublicInterface','PublicConnectionSettings' |
    ForEach-Object {
        Remove-ItemProperty -LiteralPath $path -Name $_ -ErrorAction SilentlyContinue
    }
Start-Service -Name icssvc

Write-Host 'Mobile Hotspot configuration reset completed.' -ForegroundColor Green
Write-Host "Registry backup: $backup"
Write-Host 'Open Windows Settings, configure the hotspot name/password again, and enable Mobile Hotspot.'
