# Claude Windows Installation Troubleshooting

This repository contains resources for troubleshooting the Claude desktop app installation error on Windows.

## Error: `AddPackage failed with HRESULT 0x80073CFE`

This error occurs when Windows cannot register the MSIX/AppX package for Claude. Common causes include:

- Pending Windows updates requiring a reboot
- Corrupted Windows component store
- Conflicting/stuck package deployment
- Missing Windows OS dependency

## Quick Fix Steps

### Step 1: Reboot Windows
A pending reboot is the most common cause. Restart your PC and try installing again.

### Step 2: Run Windows Update
1. Open **Settings → Windows Update**
2. Install all pending updates
3. Reboot and retry the Claude installation

### Step 3: Run the Fix Script

Download and run the PowerShell fix script provided in this repository:

```powershell
# Run as Administrator in PowerShell
.\fix-claude-install.ps1
```

### Step 4: Manual Fix (Advanced)

Run the following commands as Administrator:

```powershell
# 1. Reset Windows Store cache
wsreset.exe

# 2. Re-register all AppX packages
Get-AppXPackage -AllUsers | Foreach {Add-AppxPackage -DisableDevelopmentMode -Register "$($_.InstallLocation)\AppXManifest.xml"}

# 3. Repair Windows system files
DISM /Online /Cleanup-Image /RestoreHealth
sfc /scannow
```

## Fix Script

See [`fix-claude-install.ps1`](fix-claude-install.ps1) for an automated fix script.
