# ethsys.ps1
# Restarts a selected physical Ethernet adapter. It does not change IP or DNS settings.
$ErrorActionPreference = 'Stop'

$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
    [Security.Principal.WindowsBuiltInRole]::Administrator
)
if (-not $isAdmin) {
    Write-Error 'Run this script from an elevated PowerShell window (Run as administrator).'
    exit 1
}

try {
    $adapters = @(Get-NetAdapter -Physical -ErrorAction Stop | Where-Object {
        $_.Name -notmatch 'Wi-?Fi|Wireless|WLAN|Bluetooth' -and
        $_.InterfaceDescription -notmatch 'Wi-?Fi|Wireless|802\.11|WLAN|Bluetooth'
    })

    if ($adapters.Count -eq 0) {
        Write-Error 'No physical Ethernet/network adapter candidate was detected.'
        exit 2
    }

    Write-Host 'Detected physical non-wireless adapters:'
    for ($i = 0; $i -lt $adapters.Count; $i++) {
        Write-Host "[$i] $($adapters[$i].Name) — $($adapters[$i].InterfaceDescription) — $($adapters[$i].Status)"
    }

    $choice = Read-Host 'Enter the adapter number to restart'
    $index = -1
    if (-not [int]::TryParse($choice, [ref]$index) -or $index -lt 0 -or $index -ge $adapters.Count) {
        Write-Error 'Invalid adapter selection.'
        exit 3
    }

    $adapter = $adapters[$index]
    Write-Warning "Restarting '$($adapter.Name)' will interrupt its network connection."
    $confirm = Read-Host 'Continue? (Y/N)'
    if ($confirm -notmatch '^(Y|YES)$') {
        Write-Host 'Cancelled. No changes were made.'
        exit 0
    }

    if ($adapter.Status -ne 'Disabled') {
        Disable-NetAdapter -Name $adapter.Name -Confirm:$false -ErrorAction Stop
        Start-Sleep -Seconds 2
    }
    Enable-NetAdapter -Name $adapter.Name -Confirm:$false -ErrorAction Stop
    Start-Sleep -Seconds 2

    $result = Get-NetAdapter -Name $adapter.Name -ErrorAction Stop
    Write-Host "Adapter '$($result.Name)' status: $($result.Status)" -ForegroundColor Green
    Write-Host 'IP configuration, DNS settings, and saved network profiles were not intentionally changed.'
}
catch {
    Write-Error "Ethernet adapter restart failed: $($_.Exception.Message)"
    exit 1
}