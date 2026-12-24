# Windows Mobile Hotspot Configuration Reset

A PowerShell troubleshooting workaround for a Windows Mobile Hotspot that fails to start over Wi-Fi.

## Observed symptoms

On the tested system:

- Mobile Hotspot failed when sharing over Wi-Fi.
- Sharing over Bluetooth worked.
- Windows reported: `We can't set up the mobile hotspot`.
- WLAN AutoConfig logged Event ID `8007` with error code `87` (`ERROR_INVALID_PARAMETER`).
- The failing interface GUID matched a Microsoft Wi-Fi Direct Virtual Adapter.
- The legacy `netsh wlan start hostednetwork` command could start, but that did not fix the modern Mobile Hotspot feature.

## What fixed it

The working procedure backed up and removed three values under:

`HKLM\SYSTEM\CurrentControlSet\Services\icssvc\Settings`

- `PrivateConnectionSettings`
- `PreferredPublicInterface`
- `PublicConnectionSettings`

It then started the `icssvc` service. Afterward, Mobile Hotspot was configured again through Windows Settings and successfully started over 5 GHz Wi-Fi.

**Important:** The exact damaged value was not isolated because all three values were removed together. This is an observed workaround, not a confirmed root-cause analysis or an official Microsoft repair procedure.

## Requirements

- Windows 10/11 with the Mobile Hotspot feature.
- PowerShell running as Administrator.
- A wireless adapter capable of the desired hotspot mode/band.

## Run the reset

1. Download `Reset-MobileHotspot.ps1`.
2. Open PowerShell as Administrator.
3. Run the script. If script execution policy blocks it, you can invoke it for this process with:

   ```powershell
   powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Reset-MobileHotspot.ps1
   ```

4. Open **Settings → Network & Internet → Mobile hotspot**.
5. Set the network name and password again, then enable the hotspot.

The script creates a `.reg` backup on the current user's Desktop before changing anything. It stops if the backup fails.

## Restore the previous registry values

Use the backup created by the script:

```powershell
Stop-Service icssvc -Force -ErrorAction SilentlyContinue
reg.exe import "$env:USERPROFILE\Desktop\icssvc-backup.reg"
Start-Service icssvc
```

Restoring the old values may also restore the original problem. Keep the backup private because it may contain personal hotspot configuration, including network details.

## Wi-Fi diagnostics

Run `WiFi-Diagnostics.ps1` from an elevated PowerShell window to collect read-only information about adapters, PnP IDs, drivers, WLAN capabilities, current connection, IP configuration, relevant services, and recent WLAN events.

The script intentionally does **not** export saved Wi-Fi passwords or use `netsh wlan show profile ... key=clear`.

Useful individual commands:

### List adapters, interface GUIDs, and PnP IDs

```powershell
Get-NetAdapter -IncludeHidden |
  Format-List Name,InterfaceDescription,InterfaceGuid,PnPDeviceID,Status,LinkSpeed
```

### List Plug and Play network devices

```powershell
Get-PnpDevice -Class Net |
  Format-Table FriendlyName,Status,InstanceId -AutoSize
```

### Show hardware IDs and driver versions

```powershell
Get-PnpDevice -Class Net | ForEach-Object {
  $id = $_.InstanceId
  [pscustomobject]@{
    Name = $_.FriendlyName
    Status = $_.Status
    InstanceId = $id
    HardwareIds = (Get-PnpDeviceProperty -InstanceId $id -KeyName 'DEVPKEY_Device_HardwareIds' -ErrorAction SilentlyContinue).Data -join '; '
    DriverVersion = (Get-PnpDeviceProperty -InstanceId $id -KeyName 'DEVPKEY_Device_DriverVersion' -ErrorAction SilentlyContinue).Data
    ProblemCode = (Get-PnpDeviceProperty -InstanceId $id -KeyName 'DEVPKEY_Device_ProblemCode' -ErrorAction SilentlyContinue).Data
  }
} | Format-List
```

### Wireless driver capabilities

```powershell
netsh wlan show drivers
```

### Current wireless interface and connection

```powershell
netsh wlan show interfaces
```

### Nearby wireless networks and BSSIDs

```powershell
netsh wlan show networks mode=bssid
```

### Legacy Hosted Network status

```powershell
netsh wlan show hostednetwork
```

This is a legacy feature and is not equivalent to the modern Windows Mobile Hotspot implementation.

### IP configuration and network profiles

```powershell
Get-NetIPConfiguration
Get-NetConnectionProfile
```

### Advanced wireless adapter properties

```powershell
Get-NetAdapterAdvancedProperty -Name 'Wi-Fi'
```

### Adapter traffic statistics

```powershell
Get-NetAdapterStatistics -Name 'Wi-Fi' | Format-List *
```

### Related service states

```powershell
Get-CimInstance Win32_Service |
  Where-Object Name -in 'icssvc','SharedAccess','WlanSvc','Wcmsvc' |
  Select-Object Name,State,StartMode,ExitCode |
  Format-Table -AutoSize
```

### Recent WLAN AutoConfig events

```powershell
Get-WinEvent -FilterHashtable @{
  LogName = 'Microsoft-Windows-WLAN-AutoConfig/Operational'
  StartTime = (Get-Date).AddMinutes(-30)
} -ErrorAction SilentlyContinue |
  Select-Object TimeCreated,Id,Message |
  Format-List
```

## Tested environment

| Component | Observed value |
|---|---|
| OS | Windows 11 LTSC-based installation |
| Build | 26100.7462 |
| Wi-Fi adapter | Qualcomm Atheros AR938x |
| Driver | 10.0.0.352 |
| Successful hotspot band | 5 GHz |
| WLAN event | 8007 |
| Error code | 87 |
| Result | Mobile Hotspot started successfully after resetting `icssvc` settings |

## Safety notes

- This procedure changes only the three named `icssvc\Settings` values and restarts `icssvc`.
- It does not intentionally remove network adapters, replace drivers, or reset the complete Windows network stack.
- Review scripts before running them, and keep the registry backup private.
- Results may differ across Windows builds and wireless drivers.
