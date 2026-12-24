# Read-only Wi-Fi and Mobile Hotspot diagnostics.
# Run from PowerShell. Administrator is recommended for complete device/event details.

$ErrorActionPreference = 'SilentlyContinue'

Write-Output "`n===== WINDOWS ====="
Get-CimInstance Win32_OperatingSystem |
    Select-Object Caption,Version,BuildNumber,OSArchitecture,LastBootUpTime |
    Format-List

Write-Output "`n===== NETWORK ADAPTERS (INCLUDING HIDDEN) ====="
Get-NetAdapter -IncludeHidden |
    Format-List Name,InterfaceDescription,InterfaceGuid,PnPDeviceID,Status,LinkSpeed,DriverInformation

Write-Output "`n===== PNP NETWORK DEVICES / IDS ====="
Get-PnpDevice -Class Net | ForEach-Object {
    $id = $_.InstanceId
    [pscustomobject]@{
        Name = $_.FriendlyName
        Status = $_.Status
        InstanceId = $id
        HardwareIds = (Get-PnpDeviceProperty -InstanceId $id -KeyName 'DEVPKEY_Device_HardwareIds').Data -join '; '
        DriverVersion = (Get-PnpDeviceProperty -InstanceId $id -KeyName 'DEVPKEY_Device_DriverVersion').Data
        DriverInf = (Get-PnpDeviceProperty -InstanceId $id -KeyName 'DEVPKEY_Device_DriverInfPath').Data
        ProblemCode = (Get-PnpDeviceProperty -InstanceId $id -KeyName 'DEVPKEY_Device_ProblemCode').Data
    }
} | Format-List

Write-Output "`n===== WLAN DRIVER CAPABILITIES ====="
netsh wlan show drivers

Write-Output "`n===== WLAN INTERFACES ====="
netsh wlan show interfaces

Write-Output "`n===== NEARBY WLAN NETWORKS / BSSIDS ====="
netsh wlan show networks mode=bssid

Write-Output "`n===== LEGACY HOSTED NETWORK ====="
netsh wlan show hostednetwork

Write-Output "`n===== IP CONFIGURATION ====="
Get-NetIPConfiguration | Format-List

Write-Output "`n===== NETWORK PROFILES ====="
Get-NetConnectionProfile | Format-Table -AutoSize

Write-Output "`n===== WIFI ADVANCED PROPERTIES ====="
Get-NetAdapterAdvancedProperty -Name 'Wi-Fi' | Format-Table DisplayName,DisplayValue,RegistryKeyword,RegistryValue -AutoSize

Write-Output "`n===== WIFI TRAFFIC STATISTICS ====="
Get-NetAdapterStatistics -Name 'Wi-Fi' | Format-List *

Write-Output "`n===== RELATED SERVICES ====="
Get-CimInstance Win32_Service |
    Where-Object Name -in 'icssvc','SharedAccess','WlanSvc','Wcmsvc' |
    Select-Object Name,State,StartMode,ExitCode |
    Format-Table -AutoSize

Write-Output "`n===== RECENT WLAN AUTOCONFIG EVENTS (30 MINUTES) ====="
Get-WinEvent -FilterHashtable @{
    LogName = 'Microsoft-Windows-WLAN-AutoConfig/Operational'
    StartTime = (Get-Date).AddMinutes(-30)
} |
    Select-Object TimeCreated,Id,LevelDisplayName,Message |
    Format-List

Write-Output "`nDiagnostics complete. No saved Wi-Fi passwords are collected."
