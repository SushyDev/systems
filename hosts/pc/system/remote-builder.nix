# pc acts as a Nix build machine for sheng (Xiaomi Pad 6S Pro, aarch64).
#
# sheng runs CONFIG_DRM_MSM=y, so every display-driver change is a full kernel
# rebuild.  pc has 24 cores to sheng's 8.
#
# NOTE: aarch64 emulation was measured and is NOT worth using for this.
#
#   sheng, 8 native aarch64 cores : ~17 min for a full kernel
#   pc, 24 emulated cores         : >70 min, killed unfinished
#
# qemu-user's per-core penalty on a kernel build is large enough that 24
# emulated cores lose to 8 native ones.  sheng therefore has
# nix.distributedBuilds = false and does not use this machine as an
# aarch64 builder; see modules/build-cache.nix there.
#
# binfmt is left enabled because it is cheap and useful for one-off aarch64
# work, but the way to actually make pc fast for sheng is cross-compilation
# -- a native x86_64 compiler emitting aarch64, no emulation -- which is a
# different derivation that only an x86_64 machine can build.  That is
# prepared in sheng's overlay.nix as shengKernelCross but not yet wired up.
{ pkgs, ... }:
{
  # Lets pc build aarch64-linux derivations; nix picks this up as an
  # extra-platform automatically.
  boot.binfmt.emulatedSystems = [ "aarch64-linux" ];

  # Dedicated least-privilege account for sheng's nix-daemon to log into.
  # It has to be a trusted user (to import derivations and build without
  # signature checks) but needs nothing else: no groups, no sudo.
  users.users.nixremote = {
    isSystemUser = true;
    group = "nixremote";
    createHome = true;
    home = "/var/lib/nixremote";
    # A real shell is required: the remote builder protocol runs
    # 'nix-store --serve' over this account, and nologin refuses it.
    shell = pkgs.bashInteractive;
    description = "Nix remote build account for sheng";
    openssh.authorizedKeys.keys = [
      # /root/.ssh/id_ed25519.pub on sheng.  sheng's nix-daemon runs as root,
      # so it is root's key that belongs here, not sushy's.
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIMnalgBRS13FY/gyPgD7tuKS6xJLTgE8taREh1nEm8OG root@sheng nix remote builder"
    ];
  };
  users.groups.nixremote = { };

  nix.settings.trusted-users = [ "nixremote" ];

  # The sheng kernel derivation is built with ccacheStdenv, and its wrapper
  # aborts unless CCACHE_DIR exists inside the sandbox.  That requirement
  # travels with the derivation, so a machine building it on sheng's behalf
  # needs the same directory and sandbox exception the tablet has.
  systemd.tmpfiles.rules = [ "d /var/cache/ccache 0770 root nixbld -" ];
  nix.settings.extra-sandbox-paths = [ "/var/cache/ccache" ];
}
