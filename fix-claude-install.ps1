#Requires -RunAsAdministrator
<#
.SYNOPSIS
    Fix Claude Windows installation error: AddPackage failed with HRESULT 0x80073CFE

.DESCRIPTION
    This script attempts to resolve the MSIX/AppX package installation failure
    that occurs when installing the Claude desktop application on Windows.

.NOTES
    Run this script as Administrator in PowerShell.
    A reboot may be required after running this script.
#>

$ErrorActionPreference = "Continue"

Write-Host "=== Claude Installation Fix Script ===" -ForegroundColor Cyan
Write-Host "Fixing HRESULT 0x80073CFE installation error..." -ForegroundColor Yellow
Write-Host ""

# Step 1: Check for pending reboots
Write-Host "[1/5] Checking for pending reboots..." -ForegroundColor Green
$pendingReboot = $false
$rebootKeys = @(
    "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Component Based Servicing\RebootPending",
    "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update\RebootRequired",
    "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\PendingFileRenameOperations"
)
foreach ($key in $rebootKeys) {
    if (Test-Path $key) {
        $pendingReboot = $true
        break
    }
}
if ($pendingReboot) {
    Write-Host "  WARNING: A pending reboot was detected. It is strongly recommended to reboot first." -ForegroundColor Red
    $response = Read-Host "  Do you want to continue without rebooting? (y/N)"
    if ($response -ne 'y' -and $response -ne 'Y') {
        Write-Host "Please reboot your computer and run Claude Setup again." -ForegroundColor Yellow
        exit 0
    }
} else {
    Write-Host "  No pending reboot detected." -ForegroundColor Gray
}

# Step 2: Reset Windows Store cache
Write-Host ""
Write-Host "[2/5] Resetting Windows Store cache..." -ForegroundColor Green
try {
    Start-Process "wsreset.exe" -Wait -NoNewWindow
    Write-Host "  Windows Store cache reset complete." -ForegroundColor Gray
} catch {
    Write-Host "  Could not reset Windows Store cache: $_" -ForegroundColor Yellow
}

# Step 3: Repair Windows App Deployment Service
Write-Host ""
Write-Host "[3/5] Restarting App Deployment Service..." -ForegroundColor Green
try {
    Stop-Service -Name "AppXSvc" -Force -ErrorAction SilentlyContinue
    Start-Service -Name "AppXSvc" -ErrorAction SilentlyContinue
    Write-Host "  AppXSvc restarted." -ForegroundColor Gray
} catch {
    Write-Host "  Could not restart AppXSvc: $_" -ForegroundColor Yellow
}

# Step 4: Repair Windows system image using DISM
Write-Host ""
Write-Host "[4/5] Repairing Windows system image (this may take several minutes)..." -ForegroundColor Green
try {
    $dismResult = & DISM.exe /Online /Cleanup-Image /RestoreHealth 2>&1
    if ($LASTEXITCODE -eq 0) {
        Write-Host "  DISM repair complete." -ForegroundColor Gray
    } else {
        Write-Host "  DISM completed with exit code $LASTEXITCODE. Some issues may remain." -ForegroundColor Yellow
    }
} catch {
    Write-Host "  DISM repair failed: $_" -ForegroundColor Yellow
}

# Step 5: Run System File Checker
Write-Host ""
Write-Host "[5/5] Running System File Checker..." -ForegroundColor Green
try {
    $sfcResult = & sfc.exe /scannow 2>&1
    if ($LASTEXITCODE -eq 0) {
        Write-Host "  SFC scan complete." -ForegroundColor Gray
    } else {
        Write-Host "  SFC completed with exit code $LASTEXITCODE." -ForegroundColor Yellow
    }
} catch {
    Write-Host "  SFC scan failed: $_" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "=== Fix Complete ===" -ForegroundColor Cyan
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Yellow
Write-Host "  1. Reboot your computer"
Write-Host "  2. Download a fresh copy of Claude Setup from https://claude.ai/download"
Write-Host "  3. Run Claude Setup as Administrator"
Write-Host ""
Write-Host "If the problem persists, please check the installation log file that opens in Explorer" -ForegroundColor Gray
Write-Host "and share it at: https://github.com/anthropics/claude-code/issues" -ForegroundColor Gray
