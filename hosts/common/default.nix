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

  # User account
  users.users.${username} = {
    isNormalUser = true;
    description = lib.strings.toUpper (builtins.substring 0 1 username) + builtins.substring 1 (-1) username;
    shell = pkgs.zsh;
    extraGroups = [ "networkmanager" "wheel" ];
    # Password hash comes from the encrypted store, never from git.
    hashedPasswordFile = config.sops.secrets."users/${username}_password_hash".path;
  };

  # The login password lives in secrets/secrets.yaml. `neededForUsers` makes
  # sops-nix decrypt it into /run/secrets-for-users *before* users are created,
  # so the hash is present on the very first boot.
  sops.secrets."users/${username}_password_hash".neededForUsers = true;

  # Fully declarative accounts: the sops-managed hash is authoritative, so a
  # stray `passwd` can't silently diverge a machine from this config. Change
  # the password by editing secrets/secrets.yaml, not with passwd.
  users.mutableUsers = false;

  # Enable zsh system-wide
  programs.zsh.enable = true;

  # Security
  security.polkit.enable = true;

  system.stateVersion = "23.11";
}
