{
  pkgs,
  ...
}:
{
  fonts.packages = with pkgs; [
    jetbrains-mono
    nerd-fonts.jetbrains-mono
    bibata-cursors
    noto-fonts-cjk-sans
    noto-fonts-cjk-serif
  ];
  stylix.enable = true;
  stylix.targets.qt.enable = true;
  stylix.base16Scheme = "${pkgs.base16-schemes}/share/themes/vesper.yaml";
  stylix.image = ../../../assets/wallpaper/realisation-philo.jpg;
  stylix.polarity = "dark";
  stylix.cursor = {
    package = pkgs.bibata-cursors;
    name = "Bibata-Modern-Classic";
    size = 22;
  };
  stylix.icons = {
    enable = true;
    package = pkgs.papirus-icon-theme;
    dark = "Papirus-Dark";
    light = "Papirus-Light";
  };
  stylix.fonts = {
    serif = {
      package = pkgs.jetbrains-mono;
      name = "JetBrains Mono";
    };

    sansSerif = {
      package = pkgs.jetbrains-mono;
      name = "JetBrains Mono";
    };

    monospace = {
      package = pkgs.nerd-fonts.jetbrains-mono;
      name = "JetBrainsMono Nerd Font";
    };

    emoji = {
      package = pkgs.noto-fonts-color-emoji;
      name = "Noto Color Emoji";
    };
  };

  boot = {
    plymouth.enable = true;
    consoleLogLevel = 3;
    kernelParams = [
      "quiet"
      "splash"
      "udev.log_priority=3"
      "rd.systemd.show_status=auto"
    ];
    loader.timeout = 0;
  };
}
