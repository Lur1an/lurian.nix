{
  lib,
  pkgs,
  config,
  ...
}: let
  # Resolves every `pass://` reference in the environment through Proton Pass,
  # then starts OpenCode. `pass-cli run` pipes its child's stdio, which would
  # leave the TUI without a terminal, so it only expands the values here.
  opencodeWithSecrets =
    (pkgs.writeShellApplication {
      name = "opencode";
      runtimeInputs = [pkgs.proton-pass-cli pkgs.coreutils];
      text = ''
        export PROTON_PASS_LINUX_KEYRING=dbus

        refs=()
        while IFS='=' read -r -d "" name value; do
          if [[ $value == pass://* ]]; then refs+=("$name"); fi
        done < <(env -0)
        if ((''${#refs[@]})); then
          resolved="$(pass-cli run --no-masking -- printenv "''${refs[@]}")"
          mapfile -t values <<<"$resolved"
          for i in "''${!refs[@]}"; do export "''${refs[i]}=''${values[i]}"; done
        fi

        exec ${lib.getExe pkgs.opencode} "$@"
      '';
    }).overrideAttrs (old: {
      # `lib.getVersion` drives Home Manager's OpenCode 2 detection.
      inherit (pkgs.opencode) version;
      meta = old.meta // {inherit (pkgs.opencode.meta) description homepage;};
    });

  voicePlugin = {
    package = "${pkgs.opencode-voice-stt}";
    options = {
      # LLM that normalizes the transcript for code ("Jason" -> "JSON", etc.)
      endpoint = "https://openrouter.ai/api/v1";
      model = "google/gemini-3-flash-preview";
      apiKeyEnv = "OPENROUTER_API_KEY";
      reasoningEffort = "low";
      # Voxtral speech-to-text through OpenRouter's transcription endpoint.
      sttEndpoint = "https://openrouter.ai/api/v1";
      sttModel = "mistralai/voxtral-small-transcribe-3-0";
      sttApiKeyEnv = "OPENROUTER_API_KEY";
      submitOnStop = false;
    };
  };
in {
  config = lib.mkIf config.lurian.terminal.opencode.enable {
    home.sessionVariables.OPENROUTER_API_KEY = "pass://Personal/opencode/openrouter-api-key";

    programs.opencode = {
      package = opencodeWithSecrets;
      extraPackages = [
        pkgs.sox
        pkgs.pulseaudio # pactl, used by /stt-mic
      ];
      cli = {
        # The voice plugin records on ctrl+r.
        keybinds."session.rename" = "none";
        plugins = [voicePlugin];
      };
    };
  };
}
