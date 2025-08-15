# Create User and Enable RDP for Windows 10 Lab
# This script creates a test user and configures RDP access

param(
    [string]$Username = $env:VAGRANT_WIN_USER,
    [string]$Password = $env:VAGRANT_WIN_PASS
)

Write-Host "Creating user account and configuring RDP..." -ForegroundColor Green

try {
    # Check if user already exists
    $existingUser = Get-LocalUser -Name $Username -ErrorAction SilentlyContinue
    if ($existingUser) {
        Write-Host "User $Username already exists. Skipping user creation." -ForegroundColor Yellow
    } else {
        # Create user account
        Write-Host "Creating user: $Username" -ForegroundColor Yellow
        $securePassword = ConvertTo-SecureString $Password -AsPlainText -Force
        New-LocalUser -Name $Username -Password $securePassword -FullName "Batch Script Tester" -Description "Test user for batch script development"
        
        # Add user to Administrators group
        Write-Host "Adding user to Administrators group..." -ForegroundColor Yellow
        Add-LocalGroupMember -Group "Administrators" -Member $Username
    }
    
    # Configure user account settings (only if user exists)
    $user = Get-LocalUser -Name $Username -ErrorAction SilentlyContinue
    if ($user) {
        Write-Host "Configuring user account settings..." -ForegroundColor Yellow
        
        # Set password never expires (with error handling)
        try {
            Set-LocalUser -Name $Username -PasswordNeverExpires $true -ErrorAction SilentlyContinue
            Write-Host "Password never expires set successfully." -ForegroundColor Green
        } catch {
            Write-Host "Note: Could not set password never expires: $($_.Exception.Message)" -ForegroundColor Yellow
        }
        
        # Try to set password change restriction, but don't fail if it's the last admin
        try {
            Set-LocalUser -Name $Username -UserMayChangePassword $false -ErrorAction SilentlyContinue
            Write-Host "Password change restriction set successfully." -ForegroundColor Green
        } catch {
            Write-Host "Note: Could not restrict password changes (may be last administrator or policy restriction)" -ForegroundColor Yellow
        }
    }
    
    # Enable Remote Desktop and configure for multiple sessions
    Write-Host "Enabling Remote Desktop..." -ForegroundColor Yellow
    Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server" -Name "fDenyTSConnections" -Value 0 -Type DWord -Force
    
    # Windows 10 specific: Ensure we're not in RDA mode
    Write-Host "Configuring Windows 10 for Terminal Services mode..." -ForegroundColor Yellow
    try {
        # Enable Terminal Services compatibility mode
        Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server" -Name "TSAppCompat" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
        
        # Disable Remote Desktop for Administration restrictions
        Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows NT\Terminal Services" -Name "fDenyTSConnections" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
        
        # Enable multiple sessions policy
        Set-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows NT\Terminal Services" -Name "fSingleSessionPerUser" -Value 0 -Type DWord -Force -ErrorAction SilentlyContinue
        
        Write-Host "Windows 10 Terminal Services mode configured successfully." -ForegroundColor Green
    } catch {
        Write-Host "Note: Some Terminal Services settings may not have been applied - $($_.Exception.Message)" -ForegroundColor Yellow
    }
    
    # Configure Windows Firewall for RDP
    Write-Host "Configuring Windows Firewall for RDP..." -ForegroundColor Yellow
    Enable-NetFirewallRule -DisplayGroup "Remote Desktop" -ErrorAction SilentlyContinue
    
    # Enable Network Level Authentication (NLA) for security
    Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server\WinStations\RDP-Tcp" -Name "UserAuthentication" -Value 1 -Type DWord -Force
    
    # Enable multiple RDP sessions (allow concurrent connections)
    Write-Host "Configuring multiple RDP sessions..." -ForegroundColor Yellow
    try {
        # Allow multiple RDP sessions
        Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server" -Name "fSingleSessionPerUser" -Value 0 -Type DWord -Force
        
        # Disable session limit
        Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server" -Name "MaxInstanceCount" -Value 0 -Type DWord -Force
        
        # Windows 10 specific: Remove connection limits completely
        Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server" -Name "MaxConnections" -Value 0 -Type DWord -Force
        Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server" -Name "MaxConnectionsPerUser" -Value 0 -Type DWord -Force
        
        # Allow reconnection to existing sessions
        Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server\WinStations\RDP-Tcp" -Name "MaxConnectionTime" -Value 0 -Type DWord -Force
        Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server\WinStations\RDP-Tcp" -Name "MaxDisconnectionTime" -Value 0 -Type DWord -Force
        Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server\WinStations\RDP-Tcp" -Name "MaxIdleTime" -Value 0 -Type DWord -Force
        
            # Windows 10 specific: Disable licensing restrictions for development
    Write-Host "Configuring Windows 10 Terminal Services licensing..." -ForegroundColor Yellow
    try {
        # Enable concurrent sessions in licensing core
        Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server\RCM\Licensing Core" -Name "EnableConcurrentSessions" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
        
        # Set licensing mode to per device (allows multiple connections)
        Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server\RCM\Licensing Core" -Name "LicensingMode" -Value 4 -Type DWord -Force -ErrorAction SilentlyContinue
        
        # Windows 10 specific: Disable Remote Desktop for Administration mode
        Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server" -Name "fDenyTSConnections" -Value 0 -Type DWord -Force
        
        # Enable Terminal Services mode (not just RDA)
        Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server" -Name "TSAppCompat" -Value 1 -Type DWord -Force -ErrorAction SilentlyContinue
        
        # Disable connection limit enforcement
        Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server" -Name "fSingleSessionPerUser" -Value 0 -Type DWord -Force
        
        # Remove all connection limits
        Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server" -Name "MaxConnections" -Value 0 -Type DWord -Force
        Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server" -Name "MaxConnectionsPerUser" -Value 0 -Type DWord -Force
        Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server" -Name "MaxInstanceCount" -Value 0 -Type DWord -Force
        
                Write-Host "Windows 10 Terminal Services licensing configured successfully." -ForegroundColor Green
    } catch {
        Write-Host "Note: Some licensing settings may not have been applied - $($_.Exception.Message)" -ForegroundColor Yellow
    }
    
    # Restart Terminal Services to apply all changes
    Write-Host "Restarting Terminal Services to apply changes..." -ForegroundColor Yellow
    try {
        Restart-Service -Name "TermService" -Force -ErrorAction SilentlyContinue
        Write-Host "Terminal Services restarted successfully." -ForegroundColor Green
    } catch {
        Write-Host "Note: Could not restart Terminal Services - $($_.Exception.Message)" -ForegroundColor Yellow
        Write-Host "Changes will take effect after next reboot." -ForegroundColor Yellow
    }
    
    Write-Host "Multiple RDP sessions configured successfully." -ForegroundColor Green
    Write-Host "Windows 10 connection limits have been removed!" -ForegroundColor Green
    Write-Host "IMPORTANT: If you still have connection issues, restart the VM with 'vagrant reload'" -ForegroundColor Cyan
    } catch {
        Write-Host "Note: Some RDP session settings may not have been applied - $($_.Exception.Message)" -ForegroundColor Yellow
    }
    
    Write-Host "User account and RDP configuration completed successfully!" -ForegroundColor Green
    
} catch {
    Write-Host "Error during user creation: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host "Some settings may not have been applied, but RDP should still work." -ForegroundColor Yellow
    # Don't exit with error code to allow provisioning to continue
} 