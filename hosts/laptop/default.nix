# hosts/laptop/default.nix
# Laptop-specific NixOS configuration

{ config, pkgs, lib, inputs, username, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../modules/nixos/desktop
    ../../modules/nixos/desktop/hyprland.nix
  ];

  # Laptop-specific user groups
  # "dialout" = access to /dev/ttyACM* and /dev/ttyUSB* (ESP32 flashing/monitor).
  users.users.${username}.extraGroups = [ "video" "docker" "postgres" "mysql" "dialout" ];

  # ============================================
  # Embedded / ESP32-S3 development
  # ============================================
  # The Xtensa toolchain installed by `espup` ships prebuilt, dynamically
  # linked binaries (xtensa-esp-elf gcc/clang, the `esp` rustc) that expect a
  # standard FHS dynamic linker. nix-ld provides one so they run unpatched.
  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      stdenv.cc.cc.lib   # libstdc++ / libgcc
      zlib
      libxml2            # LLVM
      openssl
      ncurses
    ];
  };

  # udev: the LilyGO T-SIM7080G-S3 exposes the ESP32-S3 native USB Serial/JTAG
  # (Espressif VID 303a) as /dev/ttyACM0. This board also carries a SIM7080G
  # modem, so ModemManager probes the port aggressively and can grab it during
  # a flash — tell MM to ignore anything from Espressif, and ensure dialout
  # access. (NixOS already tags ttyACM as group dialout; the MODE/GROUP line is
  # belt-and-suspenders.)
  services.udev.extraRules = ''
    SUBSYSTEM=="usb", ATTR{idVendor}=="303a", ENV{ID_MM_DEVICE_IGNORE}="1"
    SUBSYSTEM=="tty", ATTRS{idVendor}=="303a", ENV{ID_MM_DEVICE_IGNORE}="1", GROUP="dialout", MODE="0660"
  '';

  # Docker
  virtualisation.docker = {
    enable = true;
    enableOnBoot = true;
  };

  # Database services (for development)
  services.postgresql = {
    enable = true;
    package = pkgs.postgresql_14;
  };

  services.mysql = {
    enable = true;
    package = pkgs.mysql84;  # mysql80 hit EOL 2026-04-30 and was removed
  };

  # Laptop power management
  services.thermald.enable = true;
  services.tlp.enable = true;

  # Printing
  services.printing.enable = true;

  # Bluetooth
  hardware.bluetooth.enable = true;
  services.blueman.enable = true;

  # Laptop-specific packages
  environment.systemPackages = with pkgs; [
    # Development languages
    python3
    nodejs
    go
  ];
}
