# hosts/laptop/home.nix
# Laptop user configuration - slim file that imports modules and sets options

{ config, pkgs, lib, inputs, username, ... }:

{
  imports = [
    # Shell
    ../../modules/home-manager/shell

    # Desktop environment
    ../../modules/home-manager/desktop

    # Programs
    ../../modules/home-manager/programs

    # Development tools
    ../../modules/home-manager/devtools
  ];

  # ============================================
  # Home Manager basics
  # ============================================
  home = {
    username = username;
    homeDirectory = "/home/${username}";
    stateVersion = "23.11";
  };

  programs.home-manager.enable = true;

  # ============================================
  # Development tools toggles
  # ============================================
  my.devtools = {
    # Rust - your primary development environment
    rust = {
      enable = true;
      includeZed = true;
      includeBevy = true;
      includeEmbedded = true;  # ESP32-S3 flashing tools (espflash/espup) for the LilyGO tracker
    };

    # Python - enable as needed
    python.enable = true;

    # Java/Kotlin - disable by default, enable for Android dev
    java = {
      enable = false;
      includeAndroidStudio = false;
    };

    # Web (Node.js/TypeScript)
    web.enable = true;
  };

  # ============================================
  # Additional packages (laptop-specific)
  # ============================================
  home.packages = with pkgs; [
    # Add any laptop-specific packages here
  ];
}
