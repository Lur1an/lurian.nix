{
  config,
  lib,
  ...
}: let
  cfg = config.lurian.terminal;
in {
  config = lib.mkIf cfg.opencode.enable (lib.mkMerge [
    {
      programs.opencode = {
        enable = true;
        # Home Manager emits supported V1 MCP entries; V2 normalizes them.
        enableMcpIntegration = true;
        settings = {
          update = "disable";
          permissions =
            [
              {
                action = "external_directory";
                resource = "~/.cargo/registry/**";
                effect = "allow";
              }
              {
                action = "external_directory";
                resource = "~/.cargo/git/**";
                effect = "allow";
              }
              {
                action = "external_directory";
                resource = "*/.treehouse/**";
                effect = "allow";
              }
              {
                action = "external_directory";
                resource = "*/treehouse/**";
                effect = "allow";
              }
              {
                action = "shell";
                resource = "*";
                effect = "allow";
              }
            ]
            ++ map (resource: {
              action = "shell";
              inherit resource;
              effect = "ask";
            }) ["kubectl" "kubectl *" "terraform" "terraform *"];
          providers.zai-coding-plan.settings.timeout = 600000;
        };
        # Written to cli.json; other modules can merge plugins and keybinds in.
        cli = {
          leader.timeout = 1000;
          keybinds = {
            "prompt.editor" = "ctrl+e";
            "input.line.end" = false;
            "session.tab.next" = "tab,ctrl+tab,alt+down";
            "session.tab.close" = "ctrl+q";
            "prompt.autocomplete.complete" = false;
          };
          cursor = {
            style = "block";
            blinking = false;
          };
          attention = {
            notifications = true;
            sound = false;
          };
        };
      };
      xdg.configFile."opencode/AGENTS.md".source = cfg.agents_md_path;
    }
    {
      xdg.configFile = lib.mapAttrs' (name: source:
        lib.nameValuePair "opencode/skills/${name}" {
          inherit source;
          recursive = true;
        })
      cfg.skills;
    }
    (lib.mkIf cfg.wal.enable {
      programs.opencode.cli.theme.name = "wal";
      lurian.terminal.wal.templates."opencode-wal.json" = ./wal.json;
      xdg.configFile."opencode/themes/wal.json".source = cfg.wal.linkWal "opencode-wal.json";
    })
  ]);
}
