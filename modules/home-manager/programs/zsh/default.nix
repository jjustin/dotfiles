{
  config,
  lib,
  pkgs,
  nixpkgs,
  inputs,
  ...
}:
{
  programs.fzf = {
    enable = true;
    enableZshIntegration = true;
    # atuin owns Ctrl-R; fzf history moves to Ctrl-X Ctrl-R (bound below)
    historyWidget.command = "";
  };

  programs.zsh = {
    enable = true;

    shellAliases = {
      "ll" = "ls -lh";
      "la" = "ls -lAh";
      "nukeport" = "f() { lsof -ti tcp:$1 | xargs -r kill -9; }; f";
    };

    # OrbStack: command-line tools and integration (no-op where OrbStack isn't installed)
    profileExtra = ''
      source ~/.orbstack/shell/init.zsh 2>/dev/null || :
    '';

    autosuggestion.enable = true;
    syntaxHighlighting = {
      enable = true;
    };

    plugins = [
      {
        name = "zsh-aws-vault";
        src = inputs.zsh-aws-vault;
      }
      {
        name = "powerlevel10k";
        src = pkgs.zsh-powerlevel10k;
        file = "share/zsh-powerlevel10k/powerlevel10k.zsh-theme";
      }
      {
        name = "powerlevel10k-config";
        src = ./p10k-config;
        file = "p10k.zsh";
      }
    ];

    initContent = ''
      # fzf history on Ctrl-X Ctrl-R (overrides compinit's _read_comp; atuin owns Ctrl-R)
      zle -N fzf-history-widget
      bindkey '^X^R' fzf-history-widget

      # Inlcude home-manager managed packages (For some reason that is not added automatically by hm)
      export PATH="$HOME/.nix-profile/bin:$PATH"

      # kubectl
      if command -v kubectl &>/dev/null; then
        source <(kubectl completion zsh)
      fi
      
      # taskfile
      if command -v task &>/dev/null; then
        source <(task --completion zsh)
      fi
      
      # Nix
      if [ -e '/nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh' ]; then
        . '/nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh'
      fi
      # End Nix

      # Homebrew
      export PATH=/opt/homebrew/bin:$PATH

      # Go
      export PATH=~/go/bin:$PATH

      # Restish autocomplete
      if command -v restish &>/dev/null; then
        source <(restish completion zsh); compdef _restish restish
      fi
    '';

    oh-my-zsh = {
      enable = true;
      plugins = [
        "aws"
        "git"
        "mise"
        "z"
      ];
    };
  };
}
