{
  inputs,
  config,
  ...
}:

{
  imports = [
    inputs.noctalia.homeModules.default
  ];

  # Options reference: https://github.com/noctalia-dev/noctalia/blob/main/example.toml
  programs.noctalia = {
    enable = true;

    settings = {
      shell = {
        corner_radius_scale = 0.4;
        shadow.alpha = 0.3;
        panel = {
          transparency_mode = "solid";
          border_color = "outline_variant";
          launcher_placement = "floating";
          control_center_placement = "floating";
        };
        launcher.app_grid = false;
      };

      bar.default = {
        thickness = 28;
        margin_ends = 8;
        margin_edge = 4;
        radius = 6;
        compositor_blur = false;
        shadow = false;
        capsule = false;
        auto_hide = true;
        show_on_workspace_switch = false;
        reserve_space = false;
      };

      widget.battery = {
        show_label = true;
        label_content = "percent";
      };

      wallpaper = {
        enabled = true;
        default.path = "${config.stylix.image}";
        transition = [ "fade" ];
      };

      audio.enable_overdrive = true;

      backdrop.enabled = false;

      lockscreen.blurred_desktop = true;

      calendar.enabled = true;

      notification.border_color = "outline_variant";
      osd = {
        position = "bottom_center";
        border_color = "outline_variant";
      };
    };
  };
}
