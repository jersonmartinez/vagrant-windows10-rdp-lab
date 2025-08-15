# Modular Development Tools Installation Script
# This script provides independent functions for installing development tools
# Can be used standalone or imported as a module

# Import the main installation script
. "$PSScriptRoot\install-dev-tools.ps1"

# Function to install only specific tools
function Install-SpecificTools {
    param(
        [Parameter(Mandatory=$true)]
        [string[]]$Tools,
        [switch]$CreateShortcuts = $true
    )
    
    Write-Host "Installing specific tools: $($Tools -join ', ')" -ForegroundColor Green
    Install-SelectedTools -SelectedTools $Tools
}

# Function to install only editors
function Install-Editors {
    param([switch]$CreateShortcuts = $true)
    
    $editors = @("notepadplusplus", "vscode")
    Write-Host "Installing code editors..." -ForegroundColor Green
    Install-SelectedTools -SelectedTools $editors
}

# Function to install only utilities
function Install-Utilities {
    param([switch]$CreateShortcuts = $true)
    
    $utilities = @("7zip", "git")
    Write-Host "Installing utility tools..." -ForegroundColor Green
    Install-SelectedTools -SelectedTools $utilities
}

# Function to install only terminal tools
function Install-TerminalTools {
    param([switch]$CreateShortcuts = $true)
    
    $terminalTools = @("microsoft-windows-terminal", "git")
    Write-Host "Installing terminal tools..." -ForegroundColor Green
    Install-SelectedTools -SelectedTools $terminalTools
}

# Function to install minimal development environment
function Install-MinimalDev {
    param([switch]$CreateShortcuts = $true)
    
    $minimalTools = @("notepadplusplus", "git")
    Write-Host "Installing minimal development environment..." -ForegroundColor Green
    Install-SelectedTools -SelectedTools $minimalTools
}

# Function to install full development environment
function Install-FullDev {
    param([switch]$CreateShortcuts = $true)
    
    $fullTools = @("notepadplusplus", "7zip", "git", "vscode", "microsoft-windows-terminal")
    Write-Host "Installing full development environment..." -ForegroundColor Green
    Install-SelectedTools -SelectedTools $fullTools
}

# Function to check what tools are already installed
function Get-InstalledTools {
    $installed = @()
    
    foreach ($tool in $AvailableTools.GetEnumerator()) {
        if ($tool.Value.Path -and (Test-Path $tool.Value.Path)) {
            $installed += $tool.Key
        }
    }
    
    return $installed
}

# Function to show installation status
function Show-InstallationStatus {
    Write-Host "`nInstallation Status:" -ForegroundColor Cyan
    Write-Host "===================" -ForegroundColor Cyan
    
    $installed = Get-InstalledTools
    
    foreach ($tool in $AvailableTools.GetEnumerator()) {
        $status = if ($installed -contains $tool.Key) { "[INSTALLED]" } else { "[NOT INSTALLED]" }
        $color = if ($installed -contains $tool.Key) { "Green" } else { "Red" }
        Write-Host "$($tool.Key): $($tool.Value.Name) $status" -ForegroundColor $color
    }
    
    Write-Host "`nInstalled tools: $($installed.Count)/$($AvailableTools.Count)" -ForegroundColor Yellow
}

# Function to repair/update installed tools
function Repair-InstalledTools {
    param([switch]$Force = $false)
    
    $installed = Get-InstalledTools
    
    if ($installed.Count -eq 0) {
        Write-Host "No tools are currently installed." -ForegroundColor Yellow
        return
    }
    
    Write-Host "Repairing/updating installed tools..." -ForegroundColor Green
    Install-SelectedTools -SelectedTools $installed
}

# Function to uninstall tools (Chocolatey packages)
function Uninstall-Tools {
    param(
        [Parameter(Mandatory=$true)]
        [string[]]$Tools
    )
    
    Write-Host "Uninstalling tools: $($Tools -join ', ')" -ForegroundColor Yellow
    
    foreach ($tool in $Tools) {
        if ($AvailableTools.ContainsKey($tool)) {
            Write-Host "Uninstalling $($AvailableTools[$tool].Name)..." -ForegroundColor Yellow
            try {
                choco uninstall $tool -y --no-progress
                Write-Host "$($AvailableTools[$tool].Name) uninstalled successfully." -ForegroundColor Green
            } catch {
                Write-Host "Error uninstalling $($AvailableTools[$tool].Name): $($_.Exception.Message)" -ForegroundColor Red
            }
        } else {
            Write-Host "Unknown tool: $tool. Skipping..." -ForegroundColor Red
        }
    }
}

# Function to show help
function Show-InstallationHelp {
    Write-Host "`nDevelopment Tools Installation Help" -ForegroundColor Cyan
    Write-Host "===================================" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Available Functions:" -ForegroundColor Yellow
    Write-Host "  Install-SpecificTools -Tools @('notepadplusplus', 'git')" -ForegroundColor White
    Write-Host "  Install-Editors" -ForegroundColor White
    Write-Host "  Install-Utilities" -ForegroundColor White
    Write-Host "  Install-TerminalTools" -ForegroundColor White
    Write-Host "  Install-MinimalDev" -ForegroundColor White
    Write-Host "  Install-FullDev" -ForegroundColor White
    Write-Host "  Get-InstalledTools" -ForegroundColor White
    Write-Host "  Show-InstallationStatus" -ForegroundColor White
    Write-Host "  Repair-InstalledTools" -ForegroundColor White
    Write-Host "  Uninstall-Tools -Tools @('notepadplusplus')" -ForegroundColor White
    Write-Host "  Show-AvailableTools" -ForegroundColor White
    Write-Host ""
    Write-Host "Examples:" -ForegroundColor Yellow
    Write-Host "  # Install only Notepad++ and Git" -ForegroundColor Gray
    Write-Host "  Install-SpecificTools -Tools @('notepadplusplus', 'git')" -ForegroundColor White
    Write-Host ""
    Write-Host "  # Install minimal development environment" -ForegroundColor Gray
    Write-Host "  Install-MinimalDev" -ForegroundColor White
    Write-Host ""
    Write-Host "  # Check what's installed" -ForegroundColor Gray
    Write-Host "  Show-InstallationStatus" -ForegroundColor White
    Write-Host ""
    Write-Host "  # Repair all installed tools" -ForegroundColor Gray
    Write-Host "  Repair-InstalledTools" -ForegroundColor White
}

# Main execution - show help if no parameters provided
if ($MyInvocation.InvocationName -eq $MyInvocation.MyCommand.Name) {
    Show-InstallationHelp
} 