{ inputs, lib, ... }:
{
  # The devos pool host: the caf user, its toolchain and /etc/caf-host, at the revision pulsar
  # pins, so the pool places heavy runs here. WireGuard is wireguard.nix own.
  imports = [ inputs.devos-host.darwinModules.devos-host ];

  services.caf-host = {
    enable = true;
    authorizedKeyFile = ./keys/framework.pub;
    uid = 450;
    gid = 450;
    # A store copy has no git revision; this is the devos commit it was copied from.
    revision = lib.mkForce "3b8121e88cdbfa05db79607b3025943a4e3bfc68";
  };
}
