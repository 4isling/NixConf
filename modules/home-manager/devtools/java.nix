# modules/home-manager/devtools/java.nix
# Java/Kotlin development environment

{ config, pkgs, lib, ... }:

{
  options.my.devtools.java = {
    enable = lib.mkEnableOption "Java/Kotlin development environment";

    includeAndroidStudio = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Include Android Studio";
    };
  };

  config = lib.mkIf config.my.devtools.java.enable {
    home.packages = with pkgs; [
      # JDK
      jdk17

      # Build tools
      gradle
      maven

      # Kotlin
      kotlin
      kotlin-language-server
    ] ++ lib.optionals config.my.devtools.java.includeAndroidStudio [
      android-studio
    ];

    # Java environment
    home.sessionVariables = {
      JAVA_HOME = "${pkgs.jdk17}";
    };

    # Java aliases
    programs.zsh.shellAliases = {
      jc = "javac";
      jr = "java";
      kc = "kotlinc";
      gw = "./gradlew";
    };

    # Java/Kotlin LSP for neovim
    programs.neovim.extraPackages = with pkgs; [
      jdt-language-server
      kotlin-language-server
    ];

    programs.neovim.extraLuaConfig = lib.mkAfter ''
      -- Kotlin LSP
      require('lspconfig').kotlin_language_server.setup{}
    '';
  };
}
