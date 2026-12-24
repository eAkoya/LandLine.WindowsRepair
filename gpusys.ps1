# gpusys.ps1
# Sends the Windows graphics-driver reset shortcut: Win + Ctrl + Shift + B.
$ErrorActionPreference = 'Stop'

try {
    if (-not ('HyperToolkit.NativeKeys' -as [type])) {
        Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;

namespace HyperToolkit {
    public static class NativeKeys {
        [DllImport("user32.dll", SetLastError = true)]
        public static extern void keybd_event(byte bVk, byte bScan, uint dwFlags, UIntPtr dwExtraInfo);
    }
}
'@
    }

    $KEYUP = 0x0002
    $VK_LWIN = 0x5B
    $VK_CONTROL = 0x11
    $VK_SHIFT = 0x10
    $VK_B = 0x42

    Write-Host 'Sending Win + Ctrl + Shift + B...' -ForegroundColor Cyan
    [HyperToolkit.NativeKeys]::keybd_event($VK_LWIN, 0, 0, [UIntPtr]::Zero)
    [HyperToolkit.NativeKeys]::keybd_event($VK_CONTROL, 0, 0, [UIntPtr]::Zero)
    [HyperToolkit.NativeKeys]::keybd_event($VK_SHIFT, 0, 0, [UIntPtr]::Zero)
    [HyperToolkit.NativeKeys]::keybd_event($VK_B, 0, 0, [UIntPtr]::Zero)
    Start-Sleep -Milliseconds 120
    [HyperToolkit.NativeKeys]::keybd_event($VK_B, 0, $KEYUP, [UIntPtr]::Zero)
    [HyperToolkit.NativeKeys]::keybd_event($VK_SHIFT, 0, $KEYUP, [UIntPtr]::Zero)
    [HyperToolkit.NativeKeys]::keybd_event($VK_CONTROL, 0, $KEYUP, [UIntPtr]::Zero)
    [HyperToolkit.NativeKeys]::keybd_event($VK_LWIN, 0, $KEYUP, [UIntPtr]::Zero)

    Write-Host 'Graphics reset shortcut sent. The display may briefly flicker or go blank.' -ForegroundColor Green
    Write-Host 'This does not reinstall the driver or reset GPU overclock/firmware settings.'
}
catch {
    Write-Error "Could not send the graphics reset shortcut: $($_.Exception.Message)"
    exit 1
}