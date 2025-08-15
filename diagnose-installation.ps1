# Installation Diagnosis Script
# This script diagnoses and fixes installation issues

Write-Host "Installation Diagnosis and Repair" -ForegroundColor Cyan
Write-Host "===============================" -ForegroundColor Cyan

# Import modular functions
. "$PSScriptRoot\install-dev-tools-modular.ps1"

Write-Host "`nStep 1: Checking Chocolatey status..." -ForegroundColor Yellow
try {
    $chocoVersion = choco --version
    Write-Host "✓ Chocolatey version: $chocoVersion" -ForegroundColor Green
} catch {
    Write-Host "✗ Chocolatey not working properly" -ForegroundColor Red
    Write-Host "Attempting to repair Chocolatey..." -ForegroundColor Yellow
    
    # Try to repair Chocolatey
    try {
        Set-ExecutionPolicy Bypass -Scope Process -Force
        [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor 3072
        iex ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))
        Write-Host "✓ Chocolatey repaired successfully" -ForegroundColor Green
    } catch {
        Write-Host "✗ Failed to repair Chocolatey: $($_.Exception.Message)" -ForegroundColor Red
    }
}

Write-Host "`nStep 2: Checking network connectivity..." -ForegroundColor Yellow
try {
    $response = Invoke-WebRequest -Uri "https://community.chocolatey.org" -UseBasicParsing -TimeoutSec 10
    Write-Host "✓ Network connectivity to Chocolatey.org: OK" -ForegroundColor Green
} catch {
    Write-Host "✗ Network connectivity issue: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host "This may be causing installation failures." -ForegroundColor Yellow
}

Write-Host "`nStep 3: Checking current installation status..." -ForegroundColor Yellow
Show-InstallationStatus

Write-Host "`nStep 4: Attempting to repair installations..." -ForegroundColor Yellow
try {
    Repair-InstalledTools
    Write-Host "✓ Repair process completed" -ForegroundColor Green
} catch {
    Write-Host "✗ Repair failed: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "`nStep 5: Final status check..." -ForegroundColor Yellow
Show-InstallationStatus

Write-Host "`nStep 6: Manual installation test..." -ForegroundColor Yellow
Write-Host "Testing manual installation of Notepad++..." -ForegroundColor Yellow
try {
    choco install notepadplusplus -y --no-progress
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✓ Manual installation of Notepad++ successful" -ForegroundColor Green
    } else {
        Write-Host "✗ Manual installation of Notepad++ failed" -ForegroundColor Red
    }
} catch {
    Write-Host "✗ Manual installation error: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "`nDiagnosis completed!" -ForegroundColor Green
Write-Host "If installations are still failing, try:" -ForegroundColor Yellow
Write-Host "1. Check internet connectivity" -ForegroundColor White
Write-Host "2. Run as Administrator" -ForegroundColor White
Write-Host "3. Temporarily disable antivirus" -ForegroundColor White
Write-Host "4. Use manual installation commands" -ForegroundColor White 