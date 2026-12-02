{ ... }:

{
  imports = [
    ./hardware-configuration.nix
  ];

  networking.hostName = "raspberry-pi3-1";
  system.stateVersion = "25.11";

  # cf . https://citizen428.net/blog/installing-nixos-raspberry-pi-3/
  boot.loader.grub.enable = false;
  boot.loader.generic-extlinux-compatible.enable = true;

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];
  nix.settings.trusted-users = [ "root" ];

  # Preserve space by sacrificing documentation and history
  documentation.nixos.enable = false;

  # cf . https://wiki.nixos.org/wiki/Swap
  zramSwap = {
    enable = true;
    memoryPercent = 50;
  };

  swapDevices = [
    {
      device = "/var/lib/swapfile";
      size = 8192; # 8 GiB
    }
  ];

  systemd.network.enable = true;
  networking.useNetworkd = true;
  networking.useDHCP = false;
  systemd.network.networks."10-lan" = {
    matchConfig.Name = "en*";
    networkConfig = {
      Address = [ "192.168.1.23/24" ];
      Gateway = "192.168.1.1";
      DNS = [ "192.168.1.1" ];
      IPv6AcceptRA = true;
    };
    linkConfig.RequiredForOnline = "routable";
  };

  services.openssh.enable = true;
  services.openssh.settings.PasswordAuthentication = false;
  services.openssh.settings.KbdInteractiveAuthentication = false;
  services.openssh.settings.PermitRootLogin = "prohibit-password";

  users.users.root.openssh.authorizedKeys.keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIE/W4/ioRVmnittNFSscL1GdZF7qFy2RtaizNvcHjFZO nathanfouere@tutanota.com" # laptop
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPLqKehCp63zveXLYnz+r/3E/orptsNliJfccxejvnlp nathanfouere@tutanota.com" # tour
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIHVwraAfuJU5Yxp0Ngd2Jc99s6f8kd9Ri84NOmZ9bGd6" # laptop-travail
  ];
}
