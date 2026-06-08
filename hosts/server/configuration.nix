# /etc/nixos/hosts/server/configuration.nix
# Homelab server configuration - runs headless with container services

{ config, pkgs, ... }:  # Fixed: was missing the colon here!
{
  imports = [
    ./hardware-configuration.nix
  ];

  # ============================================
  # Boot Configuration
  # ============================================
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Turn off console after boot (saves power on headless server)
  boot.kernelParams = [ "consoleblank=60" ];

  # ============================================
  # System Settings
  # ============================================
  networking.hostName = "homelab-server";
  time.timeZone = "Europe/Paris";
  i18n.defaultLocale = "fr_FR.UTF-8";

  # ============================================
  # Network Configuration
  # ============================================
  
  # Using DHCP for now
  networking.useDHCP = true;

  # Uncomment for static IP:
  # networking.interfaces.enp0s25.ipv4.addresses = [{
  #   address = "10.0.0.1";
  #   prefixLength = 24;
  # }];
  # networking.defaultGateway = "10.0.0.254";
  # networking.nameservers = [ "1.1.1.1" "1.0.0.1" ];

  # Firewall configuration
  networking.firewall = {
    enable = true;
    allowedTCPPorts = [
      22    # SSH
      80    # HTTP
      443   # HTTPS
      8001  # Vaultwarden
      8002  # Nextcloud
      3000  # Gitea
      8096  # Jellyfin
      8384  # Syncthing
    ];
    allowedUDPPorts = [ 51820 ];  # WireGuard
  };

  # ============================================
  # Headless Mode Configuration
  # ============================================
  
  # No desktop environment needed
  services.xserver.enable = false;
  
  # Keep laptop running when lid is closed
  services.logind = {
    lidSwitch = "ignore";
    lidSwitchDocked = "ignore";
    lidSwitchExternalPower = "ignore";
  };

  # ============================================
  # SSH Configuration
  # ============================================
  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = true;
      PermitRootLogin = "no";
    };
  };
  
  # ============================================
  # User Configuration
  # ============================================
  # NOTE: This file (hosts/server/configuration.nix) is NOT imported by the
  # flake — the live server config is hosts/server/default.nix +
  # modules/nixos/server. It's kept as a reference snapshot. The real user
  # and its sops-managed password live in hosts/common/default.nix.
  users.users.homelab = {
    isNormalUser = true;
    description = "Homelab Admin";
    extraGroups = [ "wheel" "networkmanager" "podman" ];
    initialPassword = "changeme";  # (dead code — see note above)
  };

  # Passwordless sudo for wheel group
  security.sudo.wheelNeedsPassword = false;

  # ============================================
  # Container Runtime (Podman)
  # ============================================
  virtualisation.podman = {
    enable = true;
    dockerCompat = true;  # Allows using `docker` command
    defaultNetwork.settings.dns_enabled = true;
    autoPrune = { 
      enable = true;
      dates = "weekly";
    };
  };
  
  virtualisation.oci-containers.backend = "podman";

  # ============================================
  # File Sharing Services
  # ============================================

  # Samba (Windows file sharing)
  services.samba = {
    enable = true;
    openFirewall = true;
    settings = {
      global = {
        "workgroup" = "WORKGROUP";
        "server string" = "Homelab Server";
        "security" = "user";
      };
      shared = {
        "path" = "/srv/shared";
        "browseable" = "yes";
        "read only" = "no";
        "valid users" = "homelab";
        "create mask" = "0644";
        "directory mask" = "0755";
      };
    };
  };

  # NFS (Linux/Unix file sharing)
  services.nfs.server = {
    enable = true;
    exports = ''
      /srv/nfs 10.0.0.0/24(rw,sync,no_subtree_check,no_root_squash)
    '';
  };
  
  # mDNS (local network discovery - access server as homelab-server.local)
  services.avahi = {
    enable = true;
    nssmdns4 = true;
    publish = {
      enable = true;
      addresses = true;
      domain = true;
      workstation = true;
    };
  };

  # ============================================
  # Monitoring
  # ============================================
  
  # Thermal management for old laptop
  services.thermald.enable = true;

  # ============================================
  # System Packages
  # ============================================
  
  environment.systemPackages = with pkgs; [  # Fixed: was "environement" (typo)
    # Editors
    vim
    nano
    
    # Version control
    git
    
    # Network tools
    wget
    curl
    iftop
    nethogs
    nmap
    tcpdump
    
    # System monitoring
    htop
    btop
    lm_sensors
    
    # Terminal utilities
    tmux
    tree
    ncdu
    
    # File management
    rsync
    unzip
    
    # Container management
    podman-compose
    podman-tui
  ];

  # ============================================
  # Directory Structure
  # ============================================
  systemd.tmpfiles.rules = [
    "d /srv/containers 0755 homelab users -"
    "d /srv/shared 0755 homelab users -"
    "d /srv/nfs 0755 homelab users -"
    "d /srv/backups 0755 homelab users -"
  ];

  # ============================================
  # Garbage Collection
  # ============================================
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 30d";
  };

  nix.settings.auto-optimise-store = true;
  
  # Enable flakes
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  
  # ============================================
  # System State Version
  # ============================================
  system.stateVersion = "23.11";  # Fixed: was truncated
}
