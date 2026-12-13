{ ... }:
{
  # Rift (https://github.com/acsandmann/rift): tiling window manager for
  # macOS. Darwin only -- included from kandread.nix behind `isDarwin`.
  #
  # Manual steps nix can't do:
  #   - System Settings > Privacy & Security > Accessibility: allow the rift
  #     binary (the grant is per store path, so it may need redoing after a
  #     rift-wm update).
  #   - System Settings > Desktop & Dock > Mission Control: "Displays have
  #     separate Spaces" must be ON (Rift requires it).
  #
  # The keymap is a trimmed copy of upstream's rift.default.toml (v0.8.5). A
  # `[keys]` table replaces the bundled keymap instead of extending it, so
  # anything not listed here is unbound.
  den.aspects.rift = {
    homeManager = { config, pkgs, ... }:
    let
      toml = pkgs.formats.toml { };
      riftWm = pkgs.rift-wm;
      terminal = "${config.programs.alacritty.package}/bin/alacritty";

      settings = {
        settings = {
          # Tile every Space from the start; Cmd+Ctrl+Z toggles it per Space.
          default_disable = false;
          animate = false;
          focus_follows_mouse = true;
          mouse_follows_focus = true;
          hot_reload = true;

          layout = {
            # traditional | bsp | stack | master_stack | scrolling (niri-like)
            mode = "traditional";
            gaps = {
              outer = { top = 6; left = 6; bottom = 6; right = 6; };
              inner = { horizontal = 6; vertical = 6; };
            };
          };
        };

        virtual_workspaces = {
          enabled = true;
          default_workspace_count = 4;
          workspace_names = [ "1" "2" "3" "4" ];
        };

        modifier_combinations.comb1 = "Meta + Shift";

        # Meta is Command. Emacs keeps Option as its Meta key, so Rift stays
        # off Option. Bindings that would shadow common app shortcuts (Cmd+Z,
        # Cmd+F, Cmd+Tab, Cmd+Shift+3/4/5, ...) live under Meta + Ctrl instead.
        keys = {
          "Meta + Ctrl + Z" = "toggle_space_activated";
          "Meta + Enter" = { exec = [ terminal ]; };

          "Meta + H" = { move_focus = "left"; };
          "Meta + J" = { move_focus = "down"; };
          "Meta + K" = { move_focus = "up"; };
          "Meta + L" = { move_focus = "right"; };

          "comb1 + H" = { move_node = "left"; };
          "comb1 + J" = { move_node = "down"; };
          "comb1 + K" = { move_node = "up"; };
          "comb1 + L" = { move_node = "right"; };

          # Workspace indices are zero-based.
          "Meta + 1" = { switch_to_workspace = 0; };
          "Meta + 2" = { switch_to_workspace = 1; };
          "Meta + 3" = { switch_to_workspace = 2; };
          "Meta + 4" = { switch_to_workspace = 3; };

          "Meta + Alt + 1" = { move_window_to_workspace = 0; };
          "Meta + Alt + 2" = { move_window_to_workspace = 1; };
          "Meta + Alt + 3" = { move_window_to_workspace = 2; };
          "Meta + Alt + 4" = { move_window_to_workspace = 3; };

          "Meta + Ctrl + B" = "switch_to_last_workspace";

          "Meta + Ctrl + Left" = { join_window = "left"; };
          "Meta + Ctrl + Right" = { join_window = "right"; };
          "Meta + Ctrl + Up" = { join_window = "up"; };
          "Meta + Ctrl + Down" = { join_window = "down"; };
          "Meta + Ctrl + Comma" = "toggle_stack";
          "Meta + Ctrl + Slash" = "toggle_orientation";
          "Meta + Ctrl + E" = "unjoin_windows";

          "Meta + Shift + Space" = "toggle_window_floating";
          "Meta + Shift + Enter" = "toggle_fullscreen";
          "Meta + Ctrl + Enter" = "toggle_fullscreen_within_gaps";

          "Meta + Ctrl + Equal" = "resize_window_grow";
          "Meta + Ctrl + Minus" = "resize_window_shrink";

          "Meta + Ctrl + 1" = { set_workspace_layout = { mode = "traditional"; }; };
          "Meta + Ctrl + 2" = { set_workspace_layout = { mode = "bsp"; }; };
          "Meta + Ctrl + 3" = { set_workspace_layout = { mode = "master_stack"; }; };
          "Meta + Ctrl + 4" = { set_workspace_layout = { mode = "scrolling"; }; };
          "Meta + Ctrl + 5" = { set_workspace_layout = { mode = "stack"; }; };
        };
      };
    in
    {
      home.packages = [ riftWm ];

      xdg.configFile."rift/config.toml".source = toml.generate "rift-config.toml" settings;

      # Run under home-manager's launchd instead of `rift service install`,
      # so nix owns the agent and it follows the store path on updates.
      launchd.agents.rift = {
        enable = true;
        config = {
          ProgramArguments = [ "${riftWm}/bin/rift" ];
          RunAtLoad = true;
          KeepAlive = true;
          ProcessType = "Interactive";
          StandardOutPath = "${config.home.homeDirectory}/Library/Logs/rift.log";
          StandardErrorPath = "${config.home.homeDirectory}/Library/Logs/rift.log";
        };
      };
    };
  };
}
