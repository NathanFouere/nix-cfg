{
  config,
  ...
}:

{
  programs.firefox = {
    enable = true;
    package = null;
    configPath = "${config.xdg.configHome}/mozilla/firefox";
    profiles.default = {
      isDefault = true;
    };
  };

  stylix.targets.firefox.profileNames = [ "default" ];
}
