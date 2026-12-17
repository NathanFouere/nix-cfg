{
  pkgs,
  ...
}:

{

  home = {
    username = "nathanf";
    homeDirectory = "/home/nathanf";
    stateVersion = "24.11";
  };

  imports = [
    ../modules/home/zed.nix
    ../modules/home/ghostty.nix
    ../modules/home/niri.nix
    ../modules/home/noctalia.nix
    ../modules/home/screenshot.nix
    ../modules/home/ai.nix
    ../modules/home/siyuan-backup.nix
    ../modules/home/anki.nix
    ../modules/home/firefox.nix
  ];

  nixpkgs.config.allowUnfree = true;

  home.packages = with pkgs; [
    wget
    git
    sshpass
    mkcert
    unzip
    htop
    lazygit
    util-linux
    lsof
  ];

  programs.home-manager.enable = true;
}
