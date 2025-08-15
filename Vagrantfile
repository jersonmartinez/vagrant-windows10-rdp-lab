# -*- mode: ruby -*-
# vi: set ft=ruby :

# Windows 10 Lab Environment for Batch Script Testing
# This Vagrantfile creates a Windows 10 VM optimized for console administration
# Supports modular development tools installation

Vagrant.configure("2") do |config|
  # Load environment variables from .env.vagrant file
  env_vars = {}
  env_file = File.join(File.dirname(__FILE__), ".env.vagrant")
  
  if File.exist?(env_file)
    File.readlines(env_file).each do |line|
      next if line.strip.start_with?("#") || line.strip.empty?
      k, v = line.strip.split('=', 2)
      env_vars[k] = v if k && v
    end
  end

  # Box configuration
  config.vm.box = env_vars["VAGRANT_BOX"] || "gusztavvargadr/windows-10"
  config.vm.box_version = env_vars["VAGRANT_BOX_VERSION"] || "2506.0.0"

  # VirtualBox provider configuration
  config.vm.provider "virtualbox" do |vb|
    vb.name = env_vars["VAGRANT_VM_NAME"] || "Win10-BatchLab"
    vb.memory = (env_vars["VAGRANT_VM_RAM"] || 16384).to_i
    vb.cpus = (env_vars["VAGRANT_VM_CPUS"] || 4).to_i
    
    # Optimize graphics and performance
    vb.customize ["modifyvm", :id, "--vram", "128"]
    vb.customize ["modifyvm", :id, "--ioapic", "on"]
    vb.customize ["modifyvm", :id, "--graphicscontroller", "vmsvga"]
    
    # Enable clipboard and drag & drop for better UX
    vb.customize ["modifyvm", :id, "--clipboard", "bidirectional"]
    vb.customize ["modifyvm", :id, "--draganddrop", "bidirectional"]
    
    # Note: Disk size is managed by the box, not through modifyvm
    # The VAGRANT_VM_DISK_SIZE variable is kept for reference
  end

  # Network configuration
  # RDP access (auto-correct port if 3389 is busy)
  rdp_port = (env_vars["VAGRANT_RDP_PORT"] || 3389).to_i
  config.vm.network "forwarded_port", guest: 3389, host: rdp_port, auto_correct: true
  
  # Host-only network for better isolation
  host_only_ip = env_vars["VAGRANT_HOST_ONLY_IP"] || "192.168.56.10"
  config.vm.network "private_network", ip: host_only_ip

  # Disable shared folders for security (scripts are copied during provisioning)
  config.vm.synced_folder ".", "/vagrant", disabled: true

  # Provisioning: Create user and enable RDP
  config.vm.provision "shell", 
    path: "provision/create-user.ps1",
    env: {
      "VAGRANT_WIN_USER" => env_vars["VAGRANT_WIN_USER"] || "batchtester",
      "VAGRANT_WIN_PASS" => env_vars["VAGRANT_WIN_PASS"] || "P@ssw0rd123"
    }

  # Configure RDP to use our custom user
  config.vm.provider "virtualbox" do |vb|
    vb.customize ["setextradata", :id, "VBoxInternal2/VRDE/Extradata/UserName", env_vars["VAGRANT_WIN_USER"] || "batchtester"]
  end

  # Provisioning: Install VirtualBox Guest Additions
  config.vm.provision "shell", 
    path: "provision/install-guest-additions.ps1"

  # Provisioning: Copy scripts to VM
  scripts_source = env_vars["VAGRANT_SCRIPTS_PATH"] || "./provision/scripts"
  scripts_dest = env_vars["VAGRANT_SCRIPTS_DESTINATION"] || "C:/BatchScripts"
  
  config.vm.provision "file", 
    source: scripts_source, 
    destination: scripts_dest

  # Provisioning: Configure Windows for development
  config.vm.provision "shell", 
    path: "provision/configure-windows.ps1"



  # Provisioning: Install development tools (modular system)
  # You can customize the installation by modifying the parameters:
  # - InstallAll: Install all available tools
  # - ToolsToInstall: Array of specific tools to install
  # - CreateShortcuts: Create desktop shortcuts (default: true)
  # - SkipChocolatey: Skip Chocolatey installation if already present
  config.vm.provision "shell", 
    path: "provision/install-dev-tools.ps1",
    args: [
      "-ToolsToInstall", "notepadplusplus,7zip,git,vscode,microsoft-windows-terminal",
      "-CreateShortcuts", "true"
    ]

  # Post-provisioning: Display connection information
  config.vm.post_up_message = <<-MESSAGE
    ========================================
    Windows 10 Lab Environment Ready!
    ========================================
    
    VM Name: #{env_vars["VAGRANT_VM_NAME"] || "Win10-BatchLab"}
    RDP Host: 127.0.0.1
    RDP Port: #{rdp_port} (use 'vagrant port' to verify)
    Username: #{env_vars["VAGRANT_WIN_USER"] || "batchtester"}
    Password: #{env_vars["VAGRANT_WIN_PASS"] || "P@ssw0rd123"}
    
    Scripts Location: #{scripts_dest}
    
    Development Tools Installed:
    - Notepad++ (Advanced text editor)
    - 7-Zip (File compression)
    - Git (Version control)
    - Visual Studio Code (Modern IDE)
    - Windows Terminal (Modern terminal)
    
    Modular Installation Available:
    After connecting via RDP, you can use the modular installation system:
    
    PowerShell Commands:
    . "C:\\BatchScripts\\provision\\install-dev-tools-modular.ps1"
    
    # Install specific tools
    Install-SpecificTools -Tools @('notepadplusplus', 'git')
    
    # Install minimal environment
    Install-MinimalDev
    
    # Check installation status
    Show-InstallationStatus
    
    # Repair installed tools
    Repair-InstalledTools
    
    Commands:
    - vagrant rdp          # Connect via RDP
    - vagrant ssh          # Connect via SSH (if available)
    - vagrant halt         # Shutdown VM
    - vagrant destroy -f   # Remove VM completely
    - vagrant provision    # Re-run provisioning
    
    ========================================
  MESSAGE
end