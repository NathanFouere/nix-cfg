{ ... }:
{
  # cf . https://wiki.nixos.org/wiki/Automatic_system_upgrades
  system.autoUpgrade = {
    enable = true;
    flake = "github:NathanFouere/nix-cfg";
    dates = "04:00";
    persistent = true;
    allowReboot = false;
  };
}
