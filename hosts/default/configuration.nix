# hosts/default/configuration.nix
{ config, pkgs, lib, inputs, ... }:
{
  imports = [
    ./hardware-configuration.nix
    ../../modules/nixos/desktop.nix
  ];

  # Boot
  boot.loader = {
    systemd-boot.enable = true;
    systemd-boot.configurationLimit = 10;
    efi.canTouchEfiVariables = true;
  };

  console.keyMap = "fr";

  # Networking
  networking = {
    hostName = "nixossam";
    networkmanager.enable = true;
    firewall.allowedTCPPorts = [ 22 ];
  };

  # Nix settings
  nix = {
    settings = {
      experimental-features = [ "nix-command" "flakes" ];
      trusted-users = [ "root" "sam" ];
      auto-optimise-store = true;
    };
    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 14d";
    };
  };

  nixpkgs.config.allowUnfree = true;

  # Locale
  time.timeZone = "Europe/Paris";
  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "fr_FR.UTF-8";
    LC_MEASUREMENT = "fr_FR.UTF-8";
    LC_MONETARY = "fr_FR.UTF-8";
    LC_NAME = "fr_FR.UTF-8";
    LC_NUMERIC = "fr_FR.UTF-8";
    LC_PAPER = "fr_FR.UTF-8";
    LC_TELEPHONE = "fr_FR.UTF-8";
    LC_TIME = "fr_FR.UTF-8";
  };

  # Services
  services = {
    openssh.enable = true;
    printing.enable = true;
    
    postgresql = {
      enable = true;
      package = pkgs.postgresql_14;
    };
    
    mysql = {
      enable = true;
      package = pkgs.mysql80;
    };

    thermald.enable = true;
    tlp.enable = true;
  };

  # Docker
  virtualisation.docker = {
    enable = true;
    enableOnBoot = true;
  };

  # System packages
  environment.systemPackages = with pkgs; [
    wget curl git
    pciutils usbutils
    tree file unzip
    ripgrep fd bat eza btop
    gcc gnumake cmake pkg-config
    python3 nodejs go
    swaylock-effects swayidle
    wl-clipboard pamixer brightnessctl
    grim slurp
    kitty
    nautilus
    polkit_gnome
  ];

  # User
  users.users.sam = {
    isNormalUser = true;
    description = "Sam";
    shell = pkgs.zsh;
    extraGroups = [ "networkmanager" "wheel" "video" "docker" "postgres" "mysql" ];
  };

  programs = {
    zsh.enable = true;
    dconf.enable = true;
  };

  security = {
    pam.services.swaylock = {};
    rtkit.enable = true;
    polkit.enable = true;
  };

  hardware = {
    graphics.enable = true;
    bluetooth.enable = true;
  };
  services.pulseaudio.enable = false;
  services.blueman.enable = true;

  system.stateVersion = "23.11";
}
