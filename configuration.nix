{ pkgs, ... }:

{
  imports = [
    ./modules/packages.nix
    ./modules/homebrew.nix
    ./modules/macos-defaults.nix
    ./modules/maintenance.nix
  ];

  # --- Security ---
  security.pam.services.sudo_local.touchIdAuth = true;

  # --- Shells ---
  programs.zsh.enable = true;

  # --- Fonts ---
  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    nerd-fonts.fira-code
  ];

  # --- Users ---
  system.primaryUser = "ko";
  users.users.ko = {
    name = "ko";
    home = "/Users/ko";
  };

  # Set the platform for nix-darwin
  nixpkgs.hostPlatform = "aarch64-darwin";

  # Used for backwards compatibility
  system.stateVersion = 6;
}
