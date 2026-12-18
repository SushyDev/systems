{ ... }:
{
  imports = [
    ./nix.nix
    ./networking.nix
    ./remote-builder.nix
    ./systemd-boot-patches.nix
    ./xpad-8bitdo.nix
    ./users-and-groups.nix

    ./hardware-configuration.nix
    ./additional-hardware-configuration.nix
  ];
}
