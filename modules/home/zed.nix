{
  lib,
  pkgs,
  ...
}:

{
  # cf . https://nohup.no/zed-editor/
  programs.zed-editor = {
    enable = true;
    # Serveurs de langage que les extensions ne téléchargent pas elles-mêmes
    extraPackages = with pkgs; [
      nil
      nixd
    ];
    extensions = [
      "nix"
      "toml"
      "rust"
      "cpp"
      "php"
      "html"
      "js"
      "go"
      "catppuccin-icons"
      "copilot"
      "mermaid"
      "helm"
      "opencode"
    ];
    mutableUserSettings = false;
    mutableUserKeymaps = false;
    userSettings = {
      hour_format = "hour24";
      cli_default_open_behavior = "existing_window";
      window_decorations = "server";
      buffer_font_size = lib.mkForce 13;
      ui_font_size = lib.mkForce 14;
      agent_ui_font_size = 13;
      agent_buffer_font_size = 13;
      terminal = {
        font_size = 13;
      };
      vim_mode = false;
      show_edit_predictions = false;
      show_completions_on_input = true;
      scrollbar = {
        show = "always";
      };
      gutter = {
        line_numbers = true;
        runnables = false;
        breakpoints = false;
        folds = false;
        min_line_number_digits = 1;
      };
      indent_guides = {
        enabled = true;
        coloring = "indent_aware";
      };
      inlay_hints = {
        enabled = true;
      };
      project_panel = {
        button = true;
        dock = "right";
      };
      git_panel = {
        button = true;
        dock = "left";
      };
      collaboration_panel = {
        button = false;
      };
      outline_panel = {
        button = false;
      };
      toolbar = {
        breadcrumbs = false;
        quick_actions = true;
        selections_menu = false;
      };
      centered_layout = {
        left_padding = 0.05;
        right_padding = 0.05;
      };
      format_on_save = "off";
      # Fichiers Promela (.pml) colorés avec la grammaire C
      file_types = {
        "C" = [ "pml" ];
      };
      assistant = {
        enabled = true;
      };
      env = {
        TERM = "ghostty";
      };
      autosave = {
        after_delay = {
          milliseconds = 100;
        };
      };
      base_keymap = "VSCode";
      lsp = {
        nil = {
          settings = {
            nix = {
              flake = {
                autoArchive = true;
              };
            };
          };
        };
      };
      agent = {
        default_profile = "ask";
        default_model = {
          provider = "Z.ai";
          model = "glm-5.3";
          enable_thinking = false;
        };
        sandbox_permissions = {
          network_hosts = [ "api.github.com" ];
        };
      };
      agent_servers = {
        "OpenCode" = {
          command = "opencode";
          args = [ "acp" ];
        };
      };
      language_models = {
        openai_compatible = {
          "Z.ai" = {
            api_url = "https://api.z.ai/api/coding/paas/v4";
            available_models = [
              {
                name = "glm-4.6";
                display_name = "GLM-4.6";
                max_tokens = 200000;
                max_output_tokens = 128000;
                max_completion_tokens = 128000;
                capabilities = {
                  tools = true;
                  images = false;
                  parallel_tool_calls = true;
                  prompt_cache_key = true;
                };
              }
              {
                name = "glm-4.7";
                display_name = "GLM-4.7";
                max_tokens = 200000;
                max_output_tokens = 128000;
                max_completion_tokens = 128000;
                capabilities = {
                  tools = true;
                  images = false;
                  parallel_tool_calls = true;
                  prompt_cache_key = true;
                };
              }
              {
                name = "glm-5";
                display_name = "GLM-5";
                max_tokens = 200000;
                max_output_tokens = 128000;
                max_completion_tokens = 128000;
                capabilities = {
                  tools = true;
                  images = false;
                  parallel_tool_calls = true;
                  prompt_cache_key = true;
                };
              }
              {
                name = "glm-5.1";
                display_name = "GLM-5.1";
                max_tokens = 200000;
                max_output_tokens = 128000;
                max_completion_tokens = 128000;
                capabilities = {
                  tools = true;
                  images = false;
                  parallel_tool_calls = true;
                  prompt_cache_key = true;
                };
              }
              {
                name = "glm-5.2";
                display_name = "GLM-5.2";
                max_tokens = 200000;
                max_output_tokens = 128000;
                max_completion_tokens = 128000;
                capabilities = {
                  tools = true;
                  images = false;
                  parallel_tool_calls = true;
                  prompt_cache_key = true;
                };
              }
              {
                name = "glm-5.3";
                display_name = "GLM-5.3";
                max_tokens = 200000;
                max_output_tokens = 128000;
                max_completion_tokens = 128000;
                capabilities = {
                  tools = true;
                  images = false;
                  parallel_tool_calls = true;
                  prompt_cache_key = true;
                };
              }
            ];
          };
        };
      };
    };
    userKeymaps = [
      {
        context = "Workspace";
        bindings = {
          "ctrl-shift-b" = "project_panel::ToggleFocus";
          "ctrl-shift-v" = "terminal_panel::ToggleFocus";
          "ctrl-shift-x" = "workspace::NewTerminal";
        };
      }
      {
        context = "ProjectPanel";
        bindings = {
          "enter" = "project_panel::Open";
        };
      }
    ];
  };
}
