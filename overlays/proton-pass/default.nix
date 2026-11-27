{proton-pass-cli}:
# `pass-cli run --no-masking` execs the command instead of piping its stdio,
# so TUIs like opencode keep their terminal.
proton-pass-cli.overrideAttrs (old: {
  patches = (old.patches or []) ++ [./pass-cli-run-exec.patch];
})
