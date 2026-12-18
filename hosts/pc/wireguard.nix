{ ... }:
{
  # --- WireGuard: a private link from pc to pulsar, so pulsar's devos can reach
  # pc's caf user for heavy runs.
  #
  # pc sits behind NAT, like quasar, so it dials pulsar's public address and keeps
  # the tunnel alive; pulsar then reaches it at 10.77.0.3 (ssh only).
  #
  #   pulsar  10.77.0.1  listens on udp/51820
  #   quasar  10.77.0.2
  #   pc      10.77.0.3  this file, dials pulsar
  #
  # NixOS makes the private key on pc at the first start, and it never leaves pc.
  # `sudo wg show wg0 public-key` prints the public key for pulsar's peer list (hosts/pulsar/wireguard.nix).

  networking.wireguard.interfaces.wg0 = {
    ips = [ "10.77.0.3/24" ];
    privateKeyFile = "/etc/wireguard/wg0.key";
    generatePrivateKeyFile = true;

    peers = [
      {
        # pulsar
        publicKey = "cQyATvm3xlN93APsEP1JF7AqHuOEXdaPbYi3cVyr0Gg=";
        endpoint = "78.46.96.138:51820";
        allowedIPs = [ "10.77.0.1/32" ];
        persistentKeepalive = 25;
      }
    ];
  };
}
