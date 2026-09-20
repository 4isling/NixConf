# Claude Code CLI
{ config, pkgs, lib, ... }:
{
  options.my.devtools.claude = {
    enable = lib.mkEnableOption "Claude Code CLI";
  };

  config = lib.mkIf config.my.devtools.claude.enable {
    home.packages = [ pkgs.claude-code ];
  };
}
