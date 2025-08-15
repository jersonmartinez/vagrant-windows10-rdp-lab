# Install Development Tools for Script Testing
# This script installs useful tools for batch and PowerShell development
# Supports modular installation and tool selection

param(
    [string[]]$ToolsToInstall = @("notepadplusplus", "7zip", "git", "vscode", "microsoft-windows-terminal"),
    [switch]$InstallAll = $false,
    [switch]$CreateShortcuts = $true,
    [switch]$SkipChocolatey = $false
)

# Available tools configuration
$AvailableTools = @{
    "notepadplusplus" = @{
        Name = "Notepad++"
        Description = "Advanced text editor"
        Path = "C:\Program Files\Notepad++\notepad++.exe"
        ShortcutName = "Notepad++"
    }
    "7zip" = @{
        Name = "7-Zip"
        Description = "File compression utility"
        Path = "C:\Program Files\7-Zip\7zFM.exe"
        ShortcutName = "7-Zip"
    }
    "git" = @{
        Name = "Git"
        Description = "Version control system"
        Path = "C:\Program Files\Git\bin\bash.exe"
        ShortcutName = "Git Bash"
    }
    "vscode" = @{
        Name = "Visual Studio Code"
        Description = "Modern code editor"
        Path = "C:\Program Files\Microsoft VS Code\Code.exe"
        ShortcutName = "Visual Studio Code"
    }
    "microsoft-windows-terminal" = @{
        Name = "Windows Terminal"
        Description = "Modern terminal application"
        Path = "C:\Program Files\WindowsTerminal\wt.exe"
        ShortcutName = "Windows Terminal"
    }
    "sysinternals" = @{
        Name = "Sysinternals Suite"
        Description = "Advanced Windows administration tools"
        Path = $null
        ShortcutName = "Sysinternals"
        ManualInstall = $true
        ManualUrl = "https://docs.microsoft.com/en-us/sysinternals/"
    }
}

# Function to install Chocolatey package manager
function Install-Chocolatey {
    Write-Host "Checking for Chocolatey package manager..." -ForegroundColor Yellow
    if (!(Get-Command choco -ErrorAction SilentlyContinue)) {
        Write-Host "Installing Chocolatey..." -ForegroundColor Yellow
        try {
            Set-ExecutionPolicy Bypass -Scope Process -Force
            [System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor 3072
            iex ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))
            
            # Refresh environment variables
            $env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")
            
            # Wait a moment for Chocolatey to be ready
            Start-Sleep -Seconds 5
            Write-Host "Chocolatey installed successfully." -ForegroundColor Green
            return $true
        } catch {
            Write-Host "Error installing Chocolatey: $($_.Exception.Message)" -ForegroundColor Red
            return $false
        }
    } else {
        Write-Host "Chocolatey already installed." -ForegroundColor Yellow
        return $true
    }
}

# Function to install package safely
function Install-PackageSafely {
    param(
        [string]$PackageName,
        [hashtable]$ToolInfo
    )
    
    Write-Host "Installing $($ToolInfo.Name)..." -ForegroundColor Yellow
    try {
        # Try with ignore checksums first for problematic packages
        choco install $PackageName -y --ignore-checksums --no-progress -ErrorAction SilentlyContinue
        if ($LASTEXITCODE -eq 0) {
            Write-Host "$($ToolInfo.Name) installed successfully." -ForegroundColor Green
            return $true
        } else {
            # Try without ignore checksums
            choco install $PackageName -y --no-progress -ErrorAction SilentlyContinue
            if ($LASTEXITCODE -eq 0) {
                Write-Host "$($ToolInfo.Name) installed successfully." -ForegroundColor Green
                return $true
            } else {
                Write-Host "Failed to install $($ToolInfo.Name). Skipping..." -ForegroundColor Yellow
                return $false
            }
        }
    } catch {
        Write-Host "Error installing $($ToolInfo.Name) - $($_.Exception.Message). Skipping..." -ForegroundColor Yellow
        return $false
    }
}

# Function to create desktop shortcut
function New-DesktopShortcut {
    param(
        [string]$ToolKey,
        [hashtable]$ToolInfo
    )
    
    if ($ToolInfo.Path -and (Test-Path $ToolInfo.Path)) {
        try {
            $desktopPath = [Environment]::GetFolderPath("Desktop")
            $wshShell = New-Object -ComObject WScript.Shell
            $shortcut = $wshShell.CreateShortcut("$desktopPath\$($ToolInfo.ShortcutName).lnk")
            $shortcut.TargetPath = $ToolInfo.Path
            $shortcut.WorkingDirectory = "C:\BatchScripts"
            $shortcut.Description = "Open $($ToolInfo.Name) in BatchScripts folder"
            $shortcut.Save()
            Write-Host "$($ToolInfo.ShortcutName) shortcut created." -ForegroundColor Green
            return $true
        } catch {
            Write-Host "Error creating shortcut for $($ToolInfo.Name): $($_.Exception.Message)" -ForegroundColor Yellow
            return $false
        }
    } else {
        Write-Host "Skipping shortcut for $($ToolInfo.Name) - executable not found." -ForegroundColor Yellow
        return $false
    }
}

# Function to show available tools
function Show-AvailableTools {
    Write-Host "`nAvailable Development Tools:" -ForegroundColor Cyan
    Write-Host "=============================" -ForegroundColor Cyan
    
    foreach ($tool in $AvailableTools.GetEnumerator()) {
        $status = if ($ToolsToInstall -contains $tool.Key) { "[SELECTED]" } else { "[AVAILABLE]" }
        Write-Host "$($tool.Key): $($tool.Value.Name) - $($tool.Value.Description) $status" -ForegroundColor White
    }
    
    Write-Host "`nTo install specific tools, use: -ToolsToInstall @('notepadplusplus', 'git')" -ForegroundColor Yellow
    Write-Host "To install all tools, use: -InstallAll" -ForegroundColor Yellow
    Write-Host "To skip shortcuts, use: -CreateShortcuts:`$false" -ForegroundColor Yellow
}

# Function to install selected tools
function Install-SelectedTools {
    param([string[]]$SelectedTools)
    
    $installedTools = @()
    
    foreach ($toolKey in $SelectedTools) {
        if ($AvailableTools.ContainsKey($toolKey)) {
            $toolInfo = $AvailableTools[$toolKey]
            
            if ($toolInfo.ManualInstall) {
                Write-Host "`n$($toolInfo.Name) requires manual installation." -ForegroundColor Yellow
                Write-Host "Download from: $($toolInfo.ManualUrl)" -ForegroundColor Cyan
                continue
            }
            
            $success = Install-PackageSafely -PackageName $toolKey -ToolInfo $toolInfo
            if ($success) {
                $installedTools += $toolKey
            }
        } else {
            Write-Host "Unknown tool: $toolKey. Skipping..." -ForegroundColor Red
        }
    }
    
    return $installedTools
}

# Function to create shortcuts for installed tools
function New-InstalledToolsShortcuts {
    param([string[]]$InstalledTools)
    
    if (-not $CreateShortcuts) {
        Write-Host "Skipping shortcut creation as requested." -ForegroundColor Yellow
        return
    }
    
    Write-Host "`nCreating desktop shortcuts for installed tools..." -ForegroundColor Yellow
    
    foreach ($toolKey in $InstalledTools) {
        if ($AvailableTools.ContainsKey($toolKey)) {
            $toolInfo = $AvailableTools[$toolKey]
            New-DesktopShortcut -ToolKey $toolKey -ToolInfo $toolInfo
        }
    }
}

# Main execution
Write-Host "Installing development tools..." -ForegroundColor Green

try {
    # Handle comma-separated string input from Vagrant
    if ($ToolsToInstall.Count -eq 1 -and $ToolsToInstall[0] -like "*,*") {
        Write-Host "Detected comma-separated input, splitting tools..." -ForegroundColor Yellow
        $ToolsToInstall = $ToolsToInstall[0] -split "," | ForEach-Object { $_.Trim() }
        Write-Host "Tools to install: $($ToolsToInstall -join ', ')" -ForegroundColor Cyan
    }
    
    # Show available tools if no specific selection
    if ($ToolsToInstall.Count -eq 0 -and -not $InstallAll) {
        Show-AvailableTools
        return
    }
    
    # Determine which tools to install
    $toolsToProcess = if ($InstallAll) { $AvailableTools.Keys } else { $ToolsToInstall }
    
    Write-Host "`nTools to install: $($toolsToProcess -join ', ')" -ForegroundColor Cyan
    
    # Install Chocolatey if needed
    if (-not $SkipChocolatey) {
        $chocolateyInstalled = Install-Chocolatey
        if (-not $chocolateyInstalled) {
            Write-Host "Chocolatey installation failed. Some tools may not install correctly." -ForegroundColor Red
        }
    } else {
        Write-Host "Skipping Chocolatey installation as requested." -ForegroundColor Yellow
    }
    
    # Install selected tools
    $installedTools = Install-SelectedTools -SelectedTools $toolsToProcess
    
    # Create shortcuts for installed tools
    New-InstalledToolsShortcuts -InstalledTools $installedTools
    
    # Summary
    Write-Host "`nInstallation Summary:" -ForegroundColor Green
    Write-Host "====================" -ForegroundColor Green
    Write-Host "Successfully installed: $($installedTools.Count) tools" -ForegroundColor Green
    if ($installedTools.Count -gt 0) {
        Write-Host "Installed tools: $($installedTools -join ', ')" -ForegroundColor White
    }
    
    Write-Host "`nDevelopment tools installation completed!" -ForegroundColor Green
    Write-Host "Note: Some tools may have been skipped due to network or checksum issues." -ForegroundColor Yellow
    Write-Host "You can install additional tools manually as needed." -ForegroundColor Yellow
    
} catch {
    Write-Host "Error during tools installation: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host "Some tools may not have been installed, but the VM will still be functional." -ForegroundColor Yellow
} 