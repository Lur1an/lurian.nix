{
  lib,
  stdenvNoCC,
  fetchurl,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "opencode-voice-stt";
  version = "0.2.1";

  # Published bundle: plain ESM, node builtins only, no runtime dependencies.
  src = fetchurl {
    url = "https://registry.npmjs.org/@crixue/opencode-voice-stt/-/opencode-voice-stt-${finalAttrs.version}.tgz";
    hash = "sha256-HXygSqSA8HkVADJzFXOdlqbWUryX9KG2M2fCN4jFkBs=";
  };

  sourceRoot = "package";
  dontConfigure = true;
  dontBuild = true;

  # OpenCode loads a local plugin path directly; keep the package layout intact
  # (index.js, tui.js, lib/, package.json).
  installPhase = ''
    runHook preInstall

    mkdir -p $out
    cp -r . $out/

    runHook postInstall
  '';

  meta = {
    description = "Speech-to-text input plugin for OpenCode V2 (whisper.cpp or OpenAI-compatible STT APIs)";
    homepage = "https://github.com/crixue/opencode-voice-stt";
    license = lib.licenses.mit;
    platforms = lib.platforms.all;
    sourceProvenance = [lib.sourceTypes.fromSource];
  };
})
