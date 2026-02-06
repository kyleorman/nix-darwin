{ ... }:

{
  # --- Nix settings ---
  # Determinate Nix manages the daemon; disable nix-darwin's nix management
  nix.enable = false;

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # NOTE: nix.gc and nix.optimise require nix.enable = true.
  # Since you use Determinate Nix, run these manually or via cron:
  #   nix-collect-garbage --delete-older-than 30d
  #   nix store optimise
  #
  # Or add a launchd plist to automate it (see below).

  # --- Periodic garbage collection via launchd ---
  launchd.user.agents.nix-gc = {
    command = "/nix/var/nix/profiles/default/bin/nix-collect-garbage --delete-older-than 30d";
    serviceConfig = {
      RunAtLoad = false;
      StartCalendarInterval = [{ Weekday = 0; Hour = 3; Minute = 0; }]; # Sunday 3 AM
      StandardOutPath = "/tmp/nix-gc.log";
      StandardErrorPath = "/tmp/nix-gc.err";
    };
  };

  launchd.user.agents.nix-optimise = {
    command = "/nix/var/nix/profiles/default/bin/nix store optimise";
    serviceConfig = {
      RunAtLoad = false;
      StartCalendarInterval = [{ Weekday = 0; Hour = 4; Minute = 0; }]; # Sunday 4 AM
      StandardOutPath = "/tmp/nix-optimise.log";
      StandardErrorPath = "/tmp/nix-optimise.err";
    };
  };
}
