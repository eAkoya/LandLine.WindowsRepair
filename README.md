# HyperToolkit — Windows Repair Toolkit

**HyperToolkit** is a collection of PowerShell tools and documented procedures for diagnosing and repairing common Windows components. The goal is to keep troubleshooting tasks organised in one place, with focused scripts for each subsystem instead of one large script that changes everything.

> **Status:** The repository is being expanded. The README describes the project's scope and safety principles; a feature is only available when its corresponding script or guide is present in the repository.

## Project scope

HyperToolkit is intended to cover several areas of Windows:

| Area | Intended tasks |
|---|---|
| **Wi-Fi and networking** | Diagnose adapters, drivers, connectivity, IP configuration, WLAN services, and common network-stack problems. |
| **Mobile Hotspot** | Diagnose Windows Mobile Hotspot and Internet Connection Sharing (ICS), inspect relevant services, and provide a backed-up reset procedure when appropriate. |
| **Bluetooth** | Diagnose Bluetooth adapters, driver status, pairing-related services, and common connection problems. |
| **GPU / graphics** | Help recover from graphics-driver or display problems, including carefully restarting the graphics stack or reinitialising a selected display adapter where supported. |
| **Windows system files** | Run and report the results of DISM and System File Checker (SFC) repairs. |
| **Windows services** | Inspect service status and perform targeted restarts of services associated with a specific repair. |
| **Diagnostics** | Collect relevant system, device, driver, event-log, and network information to help identify the cause before making changes. |

The toolkit is not intended to be a generic “optimiser” or a script that blindly resets every Windows component. Each repair should target a clearly identified problem.

## Repository files

The following table describes the PowerShell scripts currently included in the repository.

| File | Purpose | Changes and requirements |
|---|---|---|
| `btsys.ps1` | Restarts the Windows Bluetooth Support Service (`bthserv`). | Requires Administrator. Stops and starts the service; does not remove paired devices or reinstall drivers. Bluetooth functions may be briefly interrupted. |
| `dismsys.ps1` | Runs DISM component-store repair (`/Online /Cleanup-Image /RestoreHealth`). | Requires Administrator. Repairs the Windows component store and reports the DISM exit code; code 3010 means a restart is required. |
| `ethsys.ps1` | Lists physical non-wireless network adapters and restarts the adapter selected by the user. | Requires Administrator and confirmation. The selected Ethernet/network connection is temporarily interrupted. It does not intentionally change IP or DNS settings. |
| `gpusys.ps1` | Sends the Windows graphics reset shortcut, `Win + Ctrl + Shift + B`. | Does not require Administrator. The display may flicker or briefly go blank. It does not reinstall drivers or change GPU tuning settings. |
| `netsys.ps1` | Flushes the DNS resolver cache and requests DHCP lease renewal with `ipconfig`. | Requires Administrator and confirmation. DHCP renewal may briefly interrupt connectivity; static IP configuration is not changed by DHCP renewal. |
| `sfcsys.ps1` | Runs System File Checker (`sfc /scannow`). | Requires Administrator. Scans protected Windows system files and attempts repairs; review the command output for the detailed result. |
| `smsys.ps1` | Resets selected Windows Mobile Hotspot settings stored under the `icssvc` service registry key. | Requires Administrator. Exports the registry key to `icssvc-backup.reg` on the Desktop, stops `icssvc`, removes three targeted values, and starts the service again. |
| `varsys.ps1` | Sets the machine-level `SystemRepair` environment variable to the full path of `varsys.ps1`. | Requires Administrator and must be run as a saved script file. The variable is written to the machine environment and also set in the current PowerShell process. |
| `wifisys.ps1` | Lists physical Wi-Fi adapters and restarts the adapter selected by the user. | Requires Administrator and confirmation. The selected Wi-Fi connection is temporarily interrupted. Saved Wi-Fi profiles and passwords are not intentionally changed. |

### Script selection notes

- Use `wifisys.ps1` or `ethsys.ps1` to restart one selected physical adapter. These scripts ask which adapter to act on and require confirmation.
- Use `netsys.ps1` for DNS-cache cleanup and DHCP renewal; it is not the same as restarting an adapter or resetting the complete Windows network stack.
- Use `gpusys.ps1` for the same graphics recovery shortcut that can be pressed manually. It sends the key combination to the active Windows session.
- Use `smsys.ps1` only when troubleshooting Windows Mobile Hotspot. Its registry backup is a precaution, not an automatic rollback.
- The scripts are independent. Do not run several repair scripts simultaneously, and save open work before restarting a service or network adapter.

## VR tools and resources

This section collects external tools related to virtual reality and PCVR streaming. These are resource links, not repair scripts.

| Resource | Link | Description |
|---|---|---|
| **RinCast** | [GitHub repository](https://github.com/TheReal-Flo/RinCast) | Free, open-source PC-to-headset streaming project for supported Meta Quest and PICO devices. The repository includes installation instructions and releases. |
| **Virtual Desktop** | [Official website](https://www.vrdesktop.net/) · [Meta Quest Store](https://www.meta.com/experiences/virtual-desktop/2017050365004772/) | Wireless PC desktop and PCVR streaming application. Check the official requirements and supported headset list before installing. |
| **Asere (DProjects)** | [DProjects website](https://dprojects.org/) · [Asere guide](https://dprojects.org/docs/asere/) | Windows utility for system settings, gaming-related tools, hardware monitoring and an FPS overlay. Review each setting before applying it. |

## Design principles

1. **Diagnose before repairing.** Prefer read-only checks before applying changes.
2. **Separate tasks.** Keep Wi-Fi, Bluetooth, Mobile Hotspot, GPU, and system-file operations in focused scripts.
3. **Back up before changing configuration.** Registry modifications must have an appropriate backup and restoration instructions.
4. **Explain the impact.** Scripts should state what they change and what may temporarily disconnect or restart.
5. **Handle errors.** Check command exit codes and service availability; report partial failures clearly.
6. **Ask before disruptive actions.** Reboots, forced application closure, driver removal, and other disruptive operations must not happen silently.
7. **Use least privilege.** Request administrator permissions only when the operation requires them.
8. **Avoid unsupported assumptions.** Windows editions, builds, hardware, and driver packages differ. A repair must not assume every system has the same devices or services.

## Repair areas

### Wi-Fi and network connectivity

Diagnostics may include:

```powershell
netsh wlan show drivers
netsh wlan show interfaces
ipconfig /all
Get-NetAdapter
Get-NetIPConfiguration
Get-Service -Name WlanSvc
```

A repair procedure should identify the affected adapter and distinguish between a Wi-Fi radio/driver issue, DHCP or IP configuration issue, DNS issue, and general connectivity problem. Network resets can remove custom configuration, so they should be a later step rather than the default action.

### Windows Mobile Hotspot

Mobile Hotspot uses Windows networking components, including Internet Connection Sharing (ICS). The service names commonly involved are:

- `icssvc` — Internet Connection Sharing (ICS) service.
- `SharedAccess` — Internet Connection Sharing service.

A previously investigated configuration location is:

```text
HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\icssvc\Settings
```

A targeted reset may be useful in some cases, but registry values should only be changed after exporting the relevant key and explaining how to restore it. Do not remove settings simply because they exist.

### Bluetooth

Bluetooth troubleshooting should start with adapter and driver detection, device status, and relevant Windows services. Useful read-only checks include:

```powershell
Get-PnpDevice -Class Bluetooth
Get-Service -Name bthserv
Get-CimInstance Win32_PnPSignedDriver |
    Where-Object { $_.DeviceClass -eq "BLUETOOTH" }
```

Pairing data, device registrations, and drivers should not be deleted automatically. Removing a device or driver may require pairing it again or reinstalling the correct vendor driver.

### GPU and graphics

Graphics troubleshooting may include checking the display adapter, driver version, device status, and relevant system events. On supported Windows versions, the keyboard shortcut **Win + Ctrl + Shift + B** asks Windows to reset the graphics driver/display stack. The screen may briefly flicker or go blank and a sound may play.

This shortcut is a user-triggered recovery option, not a substitute for diagnosing a failing GPU or reinstalling a faulty driver. Device disable/enable operations and driver removal can interrupt displays and should require explicit confirmation. Never automatically uninstall a graphics driver as a first step.

### Windows system files: DISM and SFC

DISM and SFC are separate repair operations and should report their exit codes and results.

DISM example:

```powershell
DISM.exe /Online /Cleanup-Image /RestoreHealth
$LASTEXITCODE
```

SFC example:

```powershell
sfc.exe /scannow
$LASTEXITCODE
```

A successful command exit code does not always explain the full scan result; users should also read the messages printed by the tools. DISM may return exit code `3010` to indicate success with a restart required.

## Running scripts

When a script is added to the repository, its own section should document:

- What issue it addresses.
- Whether it is diagnostic-only or makes changes.
- Required permissions and supported Windows versions.
- Exactly what it changes.
- How to back up and restore affected settings.
- Expected output, exit codes, and known limitations.

Review scripts before running them. If a script requires an elevated PowerShell session, open PowerShell using **Run as administrator** and execute only the script relevant to the problem.

For a one-session execution-policy change, a command may use:

```powershell
Set-ExecutionPolicy -Scope Process Bypass
```

This changes the policy only for the current PowerShell process. It does not make an untrusted script safe.

## Privacy and safety

- Review diagnostic output before posting or sharing it. It may contain usernames, computer names, device identifiers, network names, IP addresses, or event details.
- Do not publish registry exports, private network information, or personal system logs in public issues.
- Save open work before restarting drivers, services, or Windows.
- Do not force-close applications or restart the computer without warning and confirmation.
- Do not run multiple repair scripts simultaneously unless their documentation explicitly says that this is supported.
- Create a restore point or an appropriate backup before high-impact system changes when possible.

## Compatibility and disclaimer

Windows features and service names vary by Windows version, edition, hardware, and driver. Some commands may return no results if a device or feature is absent, disabled, or unsupported. Scripts should detect these conditions and explain them instead of treating every missing component as a fault.

HyperToolkit is an independent community project. It is not affiliated with or endorsed by Microsoft. Use it at your own risk; no repair is guaranteed to resolve every hardware, driver, or Windows configuration issue.
