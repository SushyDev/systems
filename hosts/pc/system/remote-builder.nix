# aarch64 support on pc, for one-off work on sheng (Xiaomi Pad 6S Pro).
#
# pc used to be a remote builder for sheng, but aarch64 emulation was measured
# and is NOT worth it:
#
#   sheng, 8 native aarch64 cores : ~17 min for a full kernel
#   pc, 24 emulated cores         : >70 min, killed unfinished
#
# sheng has nix.distributedBuilds = false (see modules/build-cache.nix there),
# so the nixremote build account is gone.  The way to make pc fast for sheng is
# cross-compilation, prepared in sheng's overlay.nix as shengKernelCross but not
# yet wired up.
{ ... }:
{
  # Lets pc build aarch64-linux derivations; nix picks this up as an
  # extra-platform automatically.
  boot.binfmt.emulatedSystems = [ "aarch64-linux" ];

  # The sheng kernel derivation is built with ccacheStdenv, and its wrapper
  # aborts unless CCACHE_DIR exists inside the sandbox, so building it here
  # needs the same directory and sandbox exception the tablet has.
  systemd.tmpfiles.rules = [ "d /var/cache/ccache 0770 root nixbld -" ];
  nix.settings.extra-sandbox-paths = [ "/var/cache/ccache" ];
}
