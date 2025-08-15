# Example: Modular Development Tools Installation
# This script demonstrates how to use the modular installation functions

Write-Host "Example: Modular Development Tools Installation" -ForegroundColor Cyan
Write-Host "===============================================" -ForegroundColor Cyan

# Import the modular functions
. "$PSScriptRoot\install-dev-tools-modular.ps1"

Write-Host "`nStep 1: Show available tools" -ForegroundColor Yellow
Show-AvailableTools

Write-Host "`nStep 2: Check current installation status" -ForegroundColor Yellow
Show-InstallationStatus

Write-Host "`nStep 3: Install minimal development environment" -ForegroundColor Yellow
Install-MinimalDev

Write-Host "`nStep 4: Check status after minimal installation" -ForegroundColor Yellow
Show-InstallationStatus

Write-Host "`nStep 5: Install additional utilities" -ForegroundColor Yellow
Install-Utilities

Write-Host "`nStep 6: Final installation status" -ForegroundColor Yellow
Show-InstallationStatus

Write-Host "`nExample completed!" -ForegroundColor Green
Write-Host "You can now use the individual functions as needed:" -ForegroundColor Yellow
Write-Host "- Install-SpecificTools -Tools @('vscode', 'microsoft-windows-terminal')" -ForegroundColor White
Write-Host "- Install-FullDev" -ForegroundColor White
Write-Host "- Repair-InstalledTools" -ForegroundColor White 