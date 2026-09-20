# hosts/main_pc/default.nix
# Main desktop PC configuration (AMD, GNOME, gaming)

{ config, pkgs, lib, inputs, username, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ./remote-access.nix
    ../../modules/nixos/desktop
    ../../modules/nixos/desktop/gnome.nix
  ];

  # AMD KVM support
  boot.kernelModules = [ "kvm-amd" ];

  # Skip openldap's flaky test suite (test017-syncreplication-refresh is
  # timing-sensitive and fails non-deterministically). Pulled in transitively
  # by the Wine/gaming stack (bottles, lutris).
  nixpkgs.overlays = [
    (final: prev: {
      openldap = prev.openldap.overrideAttrs (_: { doCheck = false; });
    })
  ];

  # Main PC user groups
  users.users.${username}.extraGroups = [ "video" "docker" "kvm" ];

  # Docker
  virtualisation.docker = {
    enable = true;
    enableOnBoot = true;
  };

  # Graphics (32-bit support for Steam/gaming)
  hardware.graphics.enable32Bit = true;

  # Gaming
  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
    dedicatedServer.openFirewall = true;
  };
  programs.gamemode.enable = true;

  # Virtualisation
  virtualisation.libvirtd.enable = true;

  # ClamAV antivirus
  services.clamav = {
    daemon.enable = true;
    updater.enable = true;
  };

  # Printing
  services.printing.enable = true;

  # Bluetooth
  hardware.bluetooth.enable = true;
  services.blueman.enable = true;

  # nix-ld extra libraries (Android Studio, JDK, etc.)
  programs.nix-ld.libraries = with pkgs; [
    # Core runtime
    glibc
    zstd
    libgcc
    glib
    nss
    nspr
    icu

    # Java/Gradle
    jdk17

    # Graphics/UI (Android Studio, emulator)
    xorg.libXext
    xorg.libXrender
    xorg.libXtst
    libdrm
    mesa
    freetype
    fontconfig
    cairo
    pango
    gtk3
    dbus
    at-spi2-atk
  ];

  # Main PC packages
  environment.systemPackages = with pkgs; [
    # Gaming
    mangohud
    gamescope
    protonup-qt
    protontricks
    bottles
    wineWowPackages.stable
    lutris
    prismlauncher
    r2modman

    # Creativity
    blender
    gimp

    # Communication
    discord

    # Virtualisation
    gnome-boxes
    spice
    spice-gtk

    # System
    clamav
    bleachbit
    gh

    # Networking
    filezilla
    # tribler  # currently broken in nixpkgs (freeze-core test failure)
  ];

  environment.sessionVariables = {
    TERMINAL = "kitty";
  };

  # This PC was installed with NixOS 25.05
  system.stateVersion = lib.mkForce "25.05";
}
