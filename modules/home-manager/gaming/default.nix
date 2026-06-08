{ config, pkgs, lib, ... }:

{
  # Support OpenGL/Vulkan
  hardware.graphics = {
    enable = true;
    enable32Bit = true;  # beaucoup de jeux sont encore 32-bit
  };

  # Pour lancer des binaires Linux classiques
  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;  # optionnel
  };
  # Note: ça installe steam-run automatiquement

  # Si tu veux steam-run SANS steam :
  # environment.systemPackages = [ pkgs.steam-run ];

  # Optimisations perf (désactive powersave, etc.)
  programs.gamemode.enable = true;
}
