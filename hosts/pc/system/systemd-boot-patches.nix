# Patched sd-boot for couch use: gamepad input (XInput, e.g. 8BitDo) to drive
# the boot menu, and mirroring the menu across every connected display at its
# native resolution. Both patches touch only src/boot (the EFI stub), carried
# as patches on top of nixpkgs' pinned systemd source (v261.2) -- see
# ../patches and ~/src/systemd (branch sdboot-multigop) on pulsar for origin.
#
# This is added under a NEW attribute name rather than overriding `systemd`
# itself. nixpkgs defines systemdMinimal/systemdLibs/udev/etc as
# `systemd.override {...}`, and that reference resolves through the overlay
# fixpoint -- so overriding `systemd` directly drags our boot-only patches
# into every one of those derivations too (and `prev.systemdMinimal = ...`
# doesn't save you: `prev` is still `basePackages(final)`, so it's already
# poisoned by the time this overlay runs). Keeping it a separate attribute
# leaves pkgs.systemd and everything derived from it untouched.
{ pkgs, ... }:
{
  nixpkgs.overlays = [
    (final: prev: {
      systemd-pc-bootloader = prev.systemd.overrideAttrs (old: {
        patches = (old.patches or [ ]) ++ [
          ../patches/0001-sd-boot-mirror-the-menu-across-every-display.patch
          ../patches/0002-sd-boot-accept-input-from-xinput-gamepads.patch
        ];
      });
    })
  ];

  systemd.package = pkgs.systemd-pc-bootloader;
}
