{
  lib,
  pkgs,
  config,
  ...
}: let
  donsetchMcp = pkgs.writeShellApplication {
    name = "donsetch-mcp";
    text = ''
      export DONGHOST_CHROME=${lib.getExe pkgs.chromium}
      exec ${lib.getExe pkgs.donsetch} mcp --supervised "$@"
    '';
  };
in {
  home.packages = [
    pkgs.donsetch
  ];

  programs.mcp = {
    enable = true;
    servers = {
      # SLACK_MCP_* arrive resolved from opencode, which runs under `pass-cli run`.
      slack = {
        command = lib.getExe pkgs.slack-mcp-server;
        args = ["--transport" "stdio"];
        enabled = false;
      };
      donsetch = {
        command = lib.getExe donsetchMcp;
        enabled = false;
      };
      grafana = {
        command = lib.getExe pkgs.mcp-grafana;
        enabled = false;
      };
      excalidraw = {
        command = lib.getExe pkgs.mcp-excalidraw-server;
        enabled = false;
      };

      deepwiki.url = "https://mcp.deepwiki.com/mcp";

      playwright = {
        command = lib.getExe pkgs.playwright-mcp;
        args = [
          "--isolated"
          "--browser=firefox"
          "--headless"
        ];
      };

      railway = {
        command = lib.getExe pkgs.railway;
        args = ["mcp"];
        enabled = false;
      };

      linear = {
        url = "https://mcp.linear.app/mcp";
        enabled = false;
      };

      notion = {
        url = "https://mcp.notion.com/mcp";
        enabled = false;
      };

      nixos = {
        enabled = false;
        command = "${pkgs.uv}/bin/uvx";
        args = ["mcp-nixos"];
      };
    };
  };
  home.file.".omp/agent/mcp.json".source =
    lib.mkIf config.lurian.terminal.omp.enable config.xdg.configFile."mcp/mcp.json".source;
}
