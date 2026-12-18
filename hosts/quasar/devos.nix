{ inputs, ... }:
{
  # The devos pool host: the caf user, its toolchain and /etc/caf-host, at the revision
  # pulsar pins, so the pool places heavy runs here. WireGuard is wireguard.nix own.
  imports = [ inputs.devos-host.darwinModules.devos-host ];

  services.caf-host = {
    enable = true;
    authorizedKeyFile = ./keys/framework.pub;
    uid = 450;
    gid = 450;
  };
}
