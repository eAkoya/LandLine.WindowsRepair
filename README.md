# HyperRoom — Windows Mobile Hotspot Fix Toolkit

A small PowerShell toolkit for investigating and troubleshooting Windows Mobile Hotspot and Internet Connection Sharing (ICS) issues.

> **Important:** This toolkit documents a troubleshooting workaround observed on one Windows installation. It is not an official Microsoft repair utility, and resetting the registry settings may not fix every Mobile Hotspot problem.

## Contents

- `Reset-MobileHotspot.ps1` — backs up the Mobile Hotspot registry settings, removes selected settings, and restarts the Internet Connection Sharing service.
- `WiFi-Diagnostics.ps1` — collects read-only information about Wi-Fi adapters, drivers, services, network configuration, and WLAN events.

## Observed issue

The Windows Mobile Hotspot feature may fail to start or behave inconsistently when its Internet Connection Sharing configuration becomes invalid or stuck.

The relevant service is:

- Service name: `icssvc`
- Display name: Internet Connection Sharing (ICS)

The settings investigated by this toolkit are stored under:

```text
HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\icssvc\Settings
```

## Reset workaround

The reset script performs the following operations:

1. Checks that PowerShell is running with administrator privileges.
2. Exports the `icssvc\Settings` registry key to a backup file on the current user's Desktop:
   `icssvc-backup.reg`.
3. Removes these values from the settings key:
   - `PrivateConnectionSettings`
   - `PreferredPublicInterface`
   - `PublicConnectionSettings`
4. Restarts the `icssvc` service so Windows can recreate or reload the relevant configuration.

Run PowerShell as Administrator, change to the directory containing the script, and execute:

```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\Reset-MobileHotspot.ps1
```

The execution-policy change applies only to the current PowerShell process. Review the script before running it.

### Restore the registry backup

If you need to restore the exported settings, use the backup created on the Desktop:

```powershell
reg.exe import "$env:USERPROFILE\Desktop\icssvc-backup.reg"
```

Then restart Windows, or restart the relevant service if appropriate. Importing the backup replaces the values represented in that file; make sure it is the backup created before the reset.

## Wi-Fi diagnostics

The diagnostic script is intended to collect information without changing network or registry settings.

Run it from an elevated PowerShell window:

```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\WiFi-Diagnostics.ps1
```

Useful built-in commands for manual investigation include:

```powershell
netsh wlan show drivers
netsh wlan show interfaces
netsh wlan show hostednetwork
ipconfig /all
Get-NetAdapter
Get-Service -Name SharedAccess,icssvc
Get-WinEvent -LogName "Microsoft-Windows-WLAN-AutoConfig/Operational" -MaxEvents 30
```

Some commands may return no information when a feature is unsupported, disabled, or unavailable on the current Windows build. The legacy `netsh wlan show hostednetwork` output may also be empty on systems using the newer Mobile Hotspot implementation.

## Safety notes

- Run scripts only after reading their contents and understanding the changes.
- Administrator privileges are required for registry and service operations.
- The reset script changes only the named values under the `icssvc\Settings` key; it does not reset all networking settings.
- Exporting the registry key before changing it provides a way to restore the saved values.
- Do not share diagnostic output publicly without reviewing it. It may contain computer names, adapter identifiers, network names, IP addresses, and other information about your network.
- If the hotspot is working, do not run the reset script as routine maintenance.
- This project is provided as-is, without warranty. Make sure important work is saved before restarting services or Windows.

## Environment and compatibility

The workaround was documented while investigating Windows Mobile Hotspot / ICS behaviour on a Windows 11-based system. Service availability, registry layout, and command output can vary between Windows versions and builds.

This toolkit is community troubleshooting material. It is not affiliated with or endorsed by Microsoft.
