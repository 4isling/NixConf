# hosts/common/default.nix
# Shared configuration for all hosts (laptop and server)

{ config, pkgs, lib, inputs, username, ... }:

{
  imports = [
    ./nix-settings.nix
    ./locale.nix
  ];

  # Boot - common settings
  boot.loader = {
    systemd-boot.enable = true;
    systemd-boot.configurationLimit = 10;
    efi.canTouchEfiVariables = true;
  };

  # Networking - base settings
  networking.networkmanager.enable = true;
  networking.firewall.allowedTCPPorts = [ 22 ];

  # SSH
  services.openssh = {
    enable = true;
    settings = {
      PermitRootLogin = "no";
    };
  };

  # Base system packages (available on all hosts)
  environment.systemPackages = with pkgs; [
    # Core utilities
    wget
    curl
    git

    # File tools
    tree
    file
    unzip
    rsync

    # System info
    pciutils
    usbutils
    lm_sensors

    # Modern CLI tools
    ripgrep
    fd
    bat
    eza
    btop

    # Build tools
    gcc
    gnumake
    cmake
    pkg-config
  ];

  # User account. NOTE: password is intentionally NOT managed here — the
  # laptop keeps its existing (mutable) password. Only the headless server
  # pulls its password from sops (see hosts/server/default.nix), because that
  # config is public and must not ship a plaintext password.
  users.users.${username} = {
    isNormalUser = true;
    description = lib.strings.toUpper (builtins.substring 0 1 username) + builtins.substring 1 (-1) username;
    shell = pkgs.zsh;
    extraGroups = [ "networkmanager" "wheel" ];
  };

  # Enable zsh system-wide
  programs.zsh.enable = true;

  # Security
  security.polkit.enable = true;

  system.stateVersion = "23.11";
}
