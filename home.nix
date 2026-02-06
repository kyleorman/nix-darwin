{ pkgs, ... }:

{
  imports = [
    ./home/shell.nix
    ./home/git.nix
    ./home/dev.nix
  ];

  home.stateVersion = "25.05";

  programs.home-manager.enable = true;
}
