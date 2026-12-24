# netsys.ps1
# Flushes the DNS resolver cache and renews DHCP leases for DHCP-enabled adapters.
$ErrorActionPreference = 'Stop'

$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
    [Security.Principal.WindowsBuiltInRole]::Administrator
)
if (-not $isAdmin) {
    Write-Error 'Run this script from an elevated PowerShell window (Run as administrator).'
    exit 1
}

Write-Warning 'DHCP renewal may briefly interrupt network connectivity.'
$confirm = Read-Host 'Continue with DNS cache cleanup and DHCP renewal? (Y/N)'
if ($confirm -notmatch '^(Y|YES)$') {
    Write-Host 'Cancelled. No changes were made.'
    exit 0
}

Write-Host 'Flushing DNS resolver cache...'
& ipconfig.exe /flushdns
$dnsExitCode = $LASTEXITCODE
if ($dnsExitCode -ne 0) {
    Write-Warning "DNS cache cleanup returned exit code $dnsExitCode."
}
else {
    Write-Host 'DNS resolver cache flushed.' -ForegroundColor Green
}

Write-Host 'Renewing DHCP leases...'
& ipconfig.exe /renew
$renewExitCode = $LASTEXITCODE
if ($renewExitCode -ne 0) {
    Write-Warning "DHCP renewal returned exit code $renewExitCode. Check the output above."
}
else {
    Write-Host 'DHCP renewal command completed.' -ForegroundColor Green
}

if ($dnsExitCode -ne 0 -or $renewExitCode -ne 0) {
    exit 1
}
Write-Host 'Network maintenance completed. Static IP adapters are not changed by DHCP renewal.' -ForegroundColor Green
exit 0