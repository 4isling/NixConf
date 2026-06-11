# hosts/server/default.nix
# Headless server configuration

{ config, pkgs, lib, inputs, username, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../modules/nixos/server
    ../../modules/nixos/secrets
  ];

  # sops-nix for encrypted secrets (server only)
  sops.secrets."users/${username}_password_hash".neededForUsers = true;

  # Fully declarative accounts: password comes from sops, not passwd
  users.mutableUsers = false;
  users.users.${username} = {
    hashedPasswordFile = config.sops.secrets."users/${username}_password_hash".path;
    extraGroups = [ "podman" ];
  };

  # Keep laptop running when lid is closed (it's a repurposed laptop)
  services.logind.settings.Login = {
    HandleLidSwitch = "ignore";
    HandleLidSwitchDocked = "ignore";
    HandleLidSwitchExternalPower = "ignore";
  };

  # Turn off console after boot (saves power)
  boot.kernelParams = [ "consoleblank=60" ];

  # Passwordless sudo for easier remote management
  security.sudo.wheelNeedsPassword = false;

  # Firewall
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

  # Server-specific packages
  environment.systemPackages = with pkgs; [
    # Monitoring
    htop
    iftop
    nethogs
    nmap
    tcpdump

    # Terminal
    tmux
    ncdu
  ];

  # Directory structure for services
  systemd.tmpfiles.rules = [
    "d /srv/containers 0755 ${username} users -"
    "d /srv/shared 0755 ${username} users -"
    "d /srv/nfs 0755 ${username} users -"
    "d /srv/backups 0755 ${username} users -"
  ];
}
