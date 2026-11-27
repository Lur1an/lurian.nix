{...}: let
  # `pass://` references, not secrets. Programs that need the values run through
  # `pass-cli run --no-masking`, which resolves them at launch.
  secretRefs = {
    OPENROUTER_API_KEY = "pass://Personal/opencode/openrouter-api-key";
    SLACK_MCP_XOXC_TOKEN = "pass://Personal/slack-mcp/xoxc";
    SLACK_MCP_XOXD_TOKEN = "pass://Personal/slack-mcp/xoxd";
  };
  env =
    {
      # Persist the CLI session key across reboots using GNOME Keyring.
      PROTON_PASS_LINUX_KEYRING = "dbus";
    }
    // secretRefs;
in {
  home.sessionVariables = env;
  # User services (e.g. opencode-web) resolve the same references.
  systemd.user.sessionVariables = env;

  services.proton-pass-agent = {
    enable = true;
    extraArgs = ["--vault-name" "Personal"];
  };
}
