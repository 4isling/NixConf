# Claude Code CLI
{ config, pkgs, lib, ... }:
{
  options.my.devtools.claude = {
    enable = lib.mkEnableOption "Claude Code CLI";
  };

  config = lib.mkIf config.my.devtools.claude.enable {
    # Install via npm (not in nixpkgs yet)
    home.activation.installClaudeCode = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      export PATH="${pkgs.nodejs}/bin:$PATH"
      ${pkgs.nodejs}/bin/npm list -g @anthropic-ai/claude-code >/dev/null 2>&1 || \
        ${pkgs.nodejs}/bin/npm install -g @anthropic-ai/claude-code
    '';

    # Ensure npm global bin is in PATH
    home.sessionPath = [ "$HOME/.npm-global/bin" ];
  };
}
