{
  lib,
  pkgs,
  config,
  ...
}: let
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
    # Resolves the `pass://` session variables for opencode and the MCP servers
    # its private server starts.
    programs.zsh.shellAliases.opencode = "pass-cli run --no-masking -- opencode --standalone";

    programs.opencode = {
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
