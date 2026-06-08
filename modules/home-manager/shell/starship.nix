# modules/home-manager/shell/starship.nix
# Starship prompt configuration

{ config, pkgs, lib, ... }:

{
  programs.starship = {
    enable = true;

    settings = {
      add_newline = false;

      # Prompt format
      format = lib.concatStrings [
        "$directory"
        "$git_branch"
        "$git_status"
        "$rust"
        "$python"
        "$nodejs"
        "$nix_shell"
        "$cmd_duration"
        "$line_break"
        "$character"
      ];

      directory = {
        truncation_length = 3;
        truncate_to_repo = true;
      };

      git_branch = {
        symbol = " ";
        format = "[$symbol$branch]($style) ";
      };

      git_status = {
        format = "[$all_status$ahead_behind]($style) ";
      };

      rust = {
        symbol = " ";
        format = "[$symbol($version)]($style) ";
      };

      python = {
        symbol = " ";
        format = "[$symbol($version)]($style) ";
      };

      nodejs = {
        symbol = " ";
        format = "[$symbol($version)]($style) ";
      };

      nix_shell = {
        symbol = " ";
        format = "[$symbol$state]($style) ";
      };

      cmd_duration = {
        min_time = 2000;
        format = "[$duration]($style) ";
      };

      character = {
        success_symbol = "[❯](green)";
        error_symbol = "[❯](red)";
      };
    };
  };
}
