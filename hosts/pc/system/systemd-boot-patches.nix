# Patched sd-boot for couch use: gamepad input (XInput, e.g. 8BitDo) to drive
# the boot menu, and mirroring the menu across every connected display at its
# native resolution. The patches touch only src/boot (the EFI stub), carried
# on top of nixpkgs' pinned systemd source -- see ../patches and ~/src/systemd
# (branch sdboot-multigop) on pulsar for origin.
#
# This is added under a NEW attribute name rather than overriding `systemd`
# itself. nixpkgs defines systemdMinimal/systemdLibs/udev/etc as
# `systemd.override {...}`, and that reference resolves through the overlay
# fixpoint -- so overriding `systemd` directly drags our boot-only patches
# into every one of those derivations too (and `prev.systemdMinimal = ...`
# doesn't save you: `prev` is still `basePackages(final)`, so it's already
# poisoned by the time this overlay runs). Keeping it a separate attribute
# leaves pkgs.systemd and everything derived from it untouched.
{ config, pkgs, ... }:
{
  nixpkgs.overlays = [
    (final: prev: {
      systemd-pc-bootloader = prev.systemd.overrideAttrs (old: {
        patches = (old.patches or [ ]) ++ [
          ../patches/0001-sd-boot-mirror-the-menu-across-every-display.patch
          ../patches/0002-sd-boot-accept-input-from-xinput-gamepads.patch
          ../patches/0003-sd-boot-fix-font-scale-gamepad-hotplug-and-tv-pickup.patch
          ../patches/0004-sd-boot-fix-usb-data-direction-add-gamepad-diagnostics.patch
          ../patches/0005-sd-boot-keep-xinput-pads-awake-mode-number-equals-scale.patch
          ../patches/0006-sd-boot-skip-xinput-init-and-led-for-8bitdo-ultimate-2.patch
          ../patches/0007-sd-boot-deferred-8bitdo-led-display-reprobe-on-request.patch
          ../patches/0008-sd-boot-busy-poll-8bitdo-ultimate-2-receiver.patch
        ];
      });
    })
  ];

  systemd.package = pkgs.systemd-pc-bootloader;

  boot.loader.systemd-boot = {
    # Mode N is Nx font scaling in the patched console: 2 gives 16x32 glyphs. "keep" would leave it
    # on auto (scaled per display); "max" means the largest font.
    #
    # A TV that was off at POST gets picked up by restarting the graphics controllers, which the
    # patch does on F5, Space or the gamepad Home button (multigop-reconnect, on by default;
    # nixpkgs has no free-form loader.conf option to turn it off).
    consoleMode = "2";

    # bootctl only replaces the installed loader when the version string is newer, and a patch
    # change keeps it at the same systemd version -- so a rebuild silently left the old sd-boot on
    # the ESP. Copy it whenever the contents differ.
    extraInstallCommands =
      let
        efi = "${config.systemd.package}/lib/systemd/boot/efi/systemd-bootx64.efi";
        esp = config.boot.loader.efi.efiSysMountPoint;
      in
      ''
        for dst in ${esp}/EFI/systemd/systemd-bootx64.efi ${esp}/EFI/BOOT/BOOTX64.EFI; do
          if [ -e "$dst" ] && ! ${pkgs.diffutils}/bin/cmp -s ${efi} "$dst"; then
            echo "installing patched systemd-boot to $dst"
            ${pkgs.coreutils}/bin/install -m 0644 ${efi} "$dst.tmp"
            ${pkgs.coreutils}/bin/mv "$dst.tmp" "$dst"
          fi
        done
      '';
  };
}
