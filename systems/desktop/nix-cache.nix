# Binary cache of the system closure on the NAS, so a rebootstrap can substitute
# everything instead of rebuilding. Paths built here are unsigned, so the cache
# must be marked trusted. From the installer, with the share mounted at /nas:
#   nixos-install --flake .#desktop \
#     --option extra-substituters 'file:///nas/nix-cache?trusted=true'
# It is deliberately not a permanent substituter: this machine already has every
# path, and the hard NFS mount would stall builds while the NAS is unreachable.
{config, ...}: let
  cacheDir = "/mnt/lurian-nfs/nix-cache";
in {
  systemd.services.nix-cache-push = {
    description = "Push the system closure to the NAS binary cache";
    unitConfig.RequiresMountsFor = "/mnt/lurian-nfs";
    path = [config.nix.package];
    serviceConfig = {
      Type = "oneshot";
      Nice = 19;
      IOSchedulingClass = "idle";
    };
    script = ''
      nix copy --to 'file://${cacheDir}?compression=zstd&parallel-compression=true' /run/current-system
    '';
  };

  # Copies are incremental, so a daily run only uploads what changed.
  systemd.timers.nix-cache-push = {
    wantedBy = ["timers.target"];
    timerConfig = {
      OnCalendar = "daily";
      Persistent = true;
      RandomizedDelaySec = "1h";
    };
  };
}
