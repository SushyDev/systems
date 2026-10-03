{ ... }:
{
  imports = [
    ./nix.nix
    ./networking.nix
    ./remote-builder.nix
    ./systemd-boot-patches.nix
    ./users-and-groups.nix

    ./hardware-configuration.nix
    ./additional-hardware-configuration.nix
  ];
}
