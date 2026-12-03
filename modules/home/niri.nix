{
  config,
  pkgs,
  ...
}:

{
  home.packages = with pkgs; [
    xwayland-satellite
    playerctl
    nautilus
    wdisplays
    wl-mirror
  ];

  # No minimize/maximize/close buttons in GTK/libadwaita header bars: windows are closed with Mod+Q
  # Read by GTK3/GTK4/libadwaita on Wayland (directly or through the xdg settings portal)
  dconf.settings."org/gnome/desktop/wm/preferences".button-layout = ":";

  # kanshi: applies the matching profile whenever the set of plugged monitors changes.
  # New setup: arrange it live with wdisplays, read positions with `niri msg outputs`, add a profile.
  # Positions are logical coordinates (laptop panel at scale 1.25 = 1536x864).
  services.kanshi = {
    enable = true;
    settings = [
      {
        profile.name = "laptop";
        profile.outputs = [
          { criteria = "eDP-1"; }
        ];
      }
      {
        # LG ultrawide on top, laptop panel centered below it ((3440 - 1536) / 2 = 952)
        profile.name = "lg-above";
        profile.outputs = [
          {
            criteria = "LG Electronics LG HDR WQHD 0x0001AB35";
            position = "0,0";
          }
          {
            criteria = "eDP-1";
            position = "952,1440";
          }
        ];
      }
      {
        profile.name = "lenovo-right";
        profile.outputs = [
          {
            criteria = "eDP-1";
            position = "0,576";
          }
          {
            criteria = "Lenovo Group Limited P27QD-40 VNAC8ZN8";
            position = "1536,0";
          }
        ];
      }
    ];
  };

  programs.niri.settings =
    let
      # Base keybinds adapted from niri's default config (pinned v26.04):
      # https://github.com/niri-wm/niri/blob/v26.04/resources/default-config.kdl
      # Noctalia IPC binds from: https://docs.noctalia.dev/noctalia/compositor-settings/niri/
      default-binds = {
        # Mod+G shows a list of important hotkeys
        "Mod+G".action.show-hotkey-overlay = [ ];

        "Mod+T".hotkey-overlay.title = "Open a Terminal: ghostty";
        "Mod+T".action.spawn = "ghostty";
        "Mod+E".hotkey-overlay.title = "Open Files: nautilus";
        "Mod+E".action.spawn = "nautilus";
        "Mod+D".hotkey-overlay.title = "Run an Application: noctalia launcher";
        "Mod+D".action.spawn-sh = "noctalia msg panel-toggle launcher";
        "Mod+Space".action.spawn-sh = "noctalia msg panel-toggle launcher";
        "Mod+S".action.spawn-sh = "noctalia msg panel-toggle control-center";
        "Alt+Tab".action.spawn-sh = "noctalia msg window-switcher";
        "Super+Alt+L".hotkey-overlay.title = "Lock the Screen: noctalia";
        "Super+Alt+L".action.spawn-sh = "noctalia msg session lock";

        # Volume keys via noctalia (with OSD)
        "XF86AudioRaiseVolume".allow-when-locked = true;
        "XF86AudioRaiseVolume".action.spawn-sh = "noctalia msg volume-up";
        "XF86AudioLowerVolume".allow-when-locked = true;
        "XF86AudioLowerVolume".action.spawn-sh = "noctalia msg volume-down";
        "XF86AudioMute".allow-when-locked = true;
        "XF86AudioMute".action.spawn-sh = "noctalia msg volume-mute";
        "XF86AudioMicMute".allow-when-locked = true;
        "XF86AudioMicMute".action.spawn-sh = "noctalia msg mic-mute";

        # Media keys
        "XF86AudioPlay".allow-when-locked = true;
        "XF86AudioPlay".action.spawn-sh = "playerctl play-pause";
        "XF86AudioStop".allow-when-locked = true;
        "XF86AudioStop".action.spawn-sh = "playerctl stop";
        "XF86AudioPrev".allow-when-locked = true;
        "XF86AudioPrev".action.spawn-sh = "playerctl previous";
        "XF86AudioNext".allow-when-locked = true;
        "XF86AudioNext".action.spawn-sh = "playerctl next";

        # Brightness keys via noctalia (with OSD)
        "XF86MonBrightnessUp".allow-when-locked = true;
        "XF86MonBrightnessUp".action.spawn-sh = "noctalia msg brightness-up";
        "XF86MonBrightnessDown".allow-when-locked = true;
        "XF86MonBrightnessDown".action.spawn-sh = "noctalia msg brightness-down";

        # Overview: zoomed-out view of workspaces and windows
        "Mod+O".repeat = false;
        "Mod+O".action.toggle-overview = [ ];

        "Mod+Q".repeat = false;
        "Mod+Q".action.close-window = [ ];

        "Mod+Left".action.focus-column-left = [ ];
        "Mod+Down".action.focus-window-down = [ ];
        "Mod+Up".action.focus-window-up = [ ];
        "Mod+Right".action.focus-column-right = [ ];
        "Mod+H".action.focus-column-left = [ ];
        "Mod+J".action.focus-window-down = [ ];
        "Mod+K".action.focus-window-up = [ ];
        "Mod+L".action.focus-column-right = [ ];

        "Mod+Ctrl+Left".action.move-column-left = [ ];
        "Mod+Ctrl+Down".action.move-window-down = [ ];
        "Mod+Ctrl+Up".action.move-window-up = [ ];
        "Mod+Ctrl+Right".action.move-column-right = [ ];
        "Mod+Ctrl+H".action.move-column-left = [ ];
        "Mod+Ctrl+J".action.move-window-down = [ ];
        "Mod+Ctrl+K".action.move-window-up = [ ];
        "Mod+Ctrl+L".action.move-column-right = [ ];

        "Mod+Home".action.focus-column-first = [ ];
        "Mod+End".action.focus-column-last = [ ];
        "Mod+Ctrl+Home".action.move-column-to-first = [ ];
        "Mod+Ctrl+End".action.move-column-to-last = [ ];

        "Mod+Shift+Left".action.focus-monitor-left = [ ];
        "Mod+Shift+Down".action.focus-monitor-down = [ ];
        "Mod+Shift+Up".action.focus-monitor-up = [ ];
        "Mod+Shift+Right".action.focus-monitor-right = [ ];
        "Mod+Shift+H".action.focus-monitor-left = [ ];
        "Mod+Shift+J".action.focus-monitor-down = [ ];
        "Mod+Shift+K".action.focus-monitor-up = [ ];
        "Mod+Shift+L".action.focus-monitor-right = [ ];

        "Mod+Shift+Ctrl+Left".action.move-column-to-monitor-left = [ ];
        "Mod+Shift+Ctrl+Down".action.move-column-to-monitor-down = [ ];
        "Mod+Shift+Ctrl+Up".action.move-column-to-monitor-up = [ ];
        "Mod+Shift+Ctrl+Right".action.move-column-to-monitor-right = [ ];
        "Mod+Shift+Ctrl+H".action.move-column-to-monitor-left = [ ];
        "Mod+Shift+Ctrl+J".action.move-column-to-monitor-down = [ ];
        "Mod+Shift+Ctrl+K".action.move-column-to-monitor-up = [ ];
        "Mod+Shift+Ctrl+L".action.move-column-to-monitor-right = [ ];

        "Mod+Page_Down".action.focus-workspace-down = [ ];
        "Mod+Page_Up".action.focus-workspace-up = [ ];
        "Mod+U".action.focus-workspace-down = [ ];
        "Mod+I".action.focus-workspace-up = [ ];
        "Mod+Ctrl+Page_Down".action.move-column-to-workspace-down = [ ];
        "Mod+Ctrl+Page_Up".action.move-column-to-workspace-up = [ ];
        "Mod+Ctrl+U".action.move-column-to-workspace-down = [ ];
        "Mod+Ctrl+I".action.move-column-to-workspace-up = [ ];

        "Mod+Shift+Page_Down".action.move-workspace-down = [ ];
        "Mod+Shift+Page_Up".action.move-workspace-up = [ ];
        "Mod+Shift+U".action.move-workspace-down = [ ];
        "Mod+Shift+I".action.move-workspace-up = [ ];

        # Mouse wheel scroll ticks
        "Mod+WheelScrollDown".cooldown-ms = 150;
        "Mod+WheelScrollDown".action.focus-workspace-down = [ ];
        "Mod+WheelScrollUp".cooldown-ms = 150;
        "Mod+WheelScrollUp".action.focus-workspace-up = [ ];
        "Mod+Ctrl+WheelScrollDown".cooldown-ms = 150;
        "Mod+Ctrl+WheelScrollDown".action.move-column-to-workspace-down = [ ];
        "Mod+Ctrl+WheelScrollUp".cooldown-ms = 150;
        "Mod+Ctrl+WheelScrollUp".action.move-column-to-workspace-up = [ ];

        "Mod+WheelScrollRight".action.focus-column-right = [ ];
        "Mod+WheelScrollLeft".action.focus-column-left = [ ];
        "Mod+Ctrl+WheelScrollRight".action.move-column-right = [ ];
        "Mod+Ctrl+WheelScrollLeft".action.move-column-left = [ ];

        "Mod+Shift+WheelScrollDown".action.focus-column-right = [ ];
        "Mod+Shift+WheelScrollUp".action.focus-column-left = [ ];
        "Mod+Ctrl+Shift+WheelScrollDown".action.move-column-right = [ ];
        "Mod+Ctrl+Shift+WheelScrollUp".action.move-column-left = [ ];

        # Workspaces by index
        "Mod+1".action.focus-workspace = 1;
        "Mod+2".action.focus-workspace = 2;
        "Mod+3".action.focus-workspace = 3;
        "Mod+4".action.focus-workspace = 4;
        "Mod+5".action.focus-workspace = 5;
        "Mod+6".action.focus-workspace = 6;
        "Mod+7".action.focus-workspace = 7;
        "Mod+8".action.focus-workspace = 8;
        "Mod+9".action.focus-workspace = 9;
        "Mod+Ctrl+1".action.move-column-to-workspace = 1;
        "Mod+Ctrl+2".action.move-column-to-workspace = 2;
        "Mod+Ctrl+3".action.move-column-to-workspace = 3;
        "Mod+Ctrl+4".action.move-column-to-workspace = 4;
        "Mod+Ctrl+5".action.move-column-to-workspace = 5;
        "Mod+Ctrl+6".action.move-column-to-workspace = 6;
        "Mod+Ctrl+7".action.move-column-to-workspace = 7;
        "Mod+Ctrl+8".action.move-column-to-workspace = 8;
        "Mod+Ctrl+9".action.move-column-to-workspace = 9;

        # Move the focused window in and out of a column
        "Mod+BracketLeft".action.consume-or-expel-window-left = [ ];
        "Mod+BracketRight".action.consume-or-expel-window-right = [ ];
        "Mod+Comma".action.consume-window-into-column = [ ];
        "Mod+Period".action.expel-window-from-column = [ ];

        # Width presets
        "Mod+R".action.switch-preset-column-width = [ ];
        "Mod+Shift+R".action.switch-preset-column-width-back = [ ];
        "Mod+Ctrl+Shift+R".action.switch-preset-window-height = [ ];
        "Mod+Ctrl+R".action.reset-window-height = [ ];

        "Mod+F".action.maximize-column = [ ];
        "Mod+Shift+F".action.fullscreen-window = [ ];
        "Mod+M".action.maximize-window-to-edges = [ ];
        "Mod+Ctrl+F".action.expand-column-to-available-width = [ ];

        "Mod+C".action.center-column = [ ];
        "Mod+Ctrl+C".action.center-visible-columns = [ ];

        # Finer width/height adjustments
        "Mod+Minus".action.set-column-width = "-10%";
        "Mod+Equal".action.set-column-width = "+10%";
        "Mod+Shift+Minus".action.set-window-height = "-10%";
        "Mod+Shift+Equal".action.set-window-height = "+10%";

        # Floating / tiling
        "Mod+V".action.toggle-window-floating = [ ];

        # Opaque/translucent switch for the focused window (videos, images...)
        "Mod+Shift+O".action.toggle-window-rule-opacity = [ ];
        "Mod+Shift+V".action.switch-focus-between-floating-and-tiling = [ ];

        # Tabbed column display mode
        "Mod+W".action.toggle-column-tabbed-display = [ ];

        # Screenshot: select a region with slurp, then annotate with satty (see screenshot.nix)
        # (no Print key on this keyboard → Mod+à family; "agrave" is the AZERTY à/0 key)
        "Mod+agrave".hotkey-overlay.title = "Screenshot + Annotation: slurp | satty";
        "Mod+agrave".action.spawn-sh = ''grim -g "$(slurp)" -t ppm - | satty --filename -'';
        "Mod+Ctrl+agrave".action.screenshot-screen = [ ];
        "Mod+Alt+agrave".action.screenshot-window = [ ];

        # Escape hatch against buggy keyboard shortcut inhibitors
        "Mod+Escape".allow-inhibiting = false;
        "Mod+Escape".action.toggle-keyboard-shortcuts-inhibit = [ ];

        "Mod+Shift+E".action.quit = [ ];
        "Ctrl+Alt+Delete".action.quit = [ ];

        "Mod+Shift+P".action.power-off-monitors = [ ];
      };
      colors = config.lib.stylix.colors.withHashtag;
    in
    {
      input.keyboard.xkb = {
        layout = "fr";
        variant = "azerty";
      };

      # Let niri draw decorations instead of client-side title bars
      prefer-no-csd = true;
      hotkey-overlay.skip-at-startup = true;

      layout = {
        gaps = 6;
        struts = {
          left = 3;
          right = 3;
        };
        center-focused-column = "on-overflow";
        always-center-single-column = true;

        preset-column-widths = [
          { proportion = 1.0 / 3.0; }
          { proportion = 1.0 / 2.0; }
          { proportion = 2.0 / 3.0; }
        ];
        default-column-width.proportion = 1.0 / 2.0;

        # Gradient ring around the focused window, replaces stylix's flat border
        border.enable = false;
        focus-ring = {
          enable = true;
          width = 3;
          active.gradient = {
            from = colors.base0D;
            to = colors.base0E;
            angle = 45;
            relative-to = "workspace-view";
          };
          inactive.color = colors.base02;
          urgent.color = colors.base08;
        };

        shadow = {
          enable = true;
          softness = 30;
          spread = 4;
          offset = {
            x = 0;
            y = 6;
          };
          color = "#00000090";
          inactive-color = "#00000050";
        };

        tab-indicator = {
          hide-when-single-tab = true;
          place-within-column = true;
          width = 4;
          corner-radius = 4;
          gap = 6;
          active.color = colors.base0D;
          inactive.color = colors.base03;
        };

        insert-hint.display.color = "${colors.base0D}80";
      };

      overview = {
        zoom = 0.5;
        backdrop-color = colors.base00;
        workspace-shadow.enable = true;
      };

      animations.window-open.kind.spring = {
        damping-ratio = 0.8;
        stiffness = 800;
        epsilon = 0.0001;
      };

      # Electron/Wayland: vscode, discord, element...
      environment = {
        NIXOS_OZONE_WL = "1";
        ELECTRON_OZONE_PLATFORM_HINT = "auto";
      };

      # Xwayland (X11 apps), spawned automatically by niri if in PATH
      xwayland-satellite.enable = true;

      spawn-at-startup = [
        { argv = [ "noctalia" ]; }
      ];

      # Noctalia integration (https://docs.noctalia.dev/noctalia/compositor-settings/niri/)
      # Wallpaper & backdrop (https://docs.noctalia.dev/noctalia/desktop/wallpaper/)
      window-rules = [
        {
          geometry-corner-radius = {
            top-left = 8.0;
            top-right = 8.0;
            bottom-left = 8.0;
            bottom-right = 8.0;
          };
          clip-to-geometry = true;
          draw-border-with-background = false;
        }
        {
          matches = [ { app-id = "dev.noctalia.Noctalia"; } ];
          open-floating = true;
          default-column-width.fixed = 1080;
          default-window-height.fixed = 920;
        }
      ];

      layer-rules = [
        {
          matches = [ { namespace = "^noctalia-backdrop"; } ];
          place-within-backdrop = true;
        }
      ];

      # Allows notification actions and window activation from Noctalia
      debug.honor-xdg-activation-with-invalid-serial = true;

      binds = default-binds;
    };
}
