{
  config,
  lib,
  pkgs,
  nixpkgs,
  inputs,
  ...
}:
{
  imports = [
    ./atuin.nix
    ./git.nix
    ./ghostty.nix
    ./nixvim
    ./plasma
    ./zsh
  ];

  programs = {
    direnv = {
      enable = true;
    };
  };

  services.macos-remap-keys = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
    enable = true;
    keyboard = {
      Capslock = "Escape";
      NonUSBackslash = "GraveAccent";
    };
  };

  services.ssh-agent.enable = pkgs.stdenv.hostPlatform.isLinux;
}
