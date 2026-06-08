# modules/home-manager/programs/git.nix
# Git configuration

{ config, pkgs, lib, ... }:

{
  programs.git = {
    enable = true;

    settings = {
      user = {
        name = "Sam";
        email = "sam.rogeron@gmail.com";
      };

      init.defaultBranch = "main";
      pull.rebase = false;
      push.autoSetupRemote = true;

      # Better diffs
      diff.colorMoved = "default";

      # Credentials
      credential.helper = "store";

      # Core settings
      core = {
        editor = "nvim";
        autocrlf = "input";
      };

      # Merge settings
      merge.conflictstyle = "diff3";

      # Rebase settings
      rebase.autoStash = true;

      # Aliases
      alias = {
        st = "status";
        co = "checkout";
        br = "branch";
        ci = "commit";
        lg = "log --oneline --graph --decorate";
        last = "log -1 HEAD";
        unstage = "reset HEAD --";
        amend = "commit --amend --no-edit";
      };
    };
  };

  # Delta for better diffs (Stylix will theme it)
  programs.delta = {
    enable = true;
    enableGitIntegration = true;
    options = {
      navigate = true;
      line-numbers = true;
      syntax-theme = "base16";
    };
  };

  # Lazygit
  programs.lazygit = {
    enable = true;
  };

  # GitHub CLI
  home.packages = with pkgs; [
    gh
  ];
}
