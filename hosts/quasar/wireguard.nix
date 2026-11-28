{ pkgs, ... }:
{
  # --- WireGuard: dial pulsar, so pulsar can reach this laptop
  #
  # This laptop is behind NAT and changes networks; it keeps a tunnel open to
  # pulsar's public address, and pulsar reaches it at 10.77.0.2.
  # The other end is pulsar's wireguard.nix (10.77.0.1, udp/51820).
  #
  # The private key was generated on this machine and never left it. It is
  # not in this (public) repository.
  networking.wg-quick.interfaces.wg0 = {
    address = [ "10.77.0.2/24" ];
    privateKeyFile = "/Users/sushy/.config/wireguard/wg0.key";

    peers = [
      {
        # pulsar
        publicKey = "cQyATvm3xlN93APsEP1JF7AqHuOEXdaPbYi3cVyr0Gg=";
        endpoint = "78.46.96.138:51820";
        # Only the tunnel subnet: the laptop's normal traffic does not go via pulsar.
        allowedIPs = [ "10.77.0.0/24" ];
        # Keeps the NAT mapping open, so pulsar can reach in at any time.
        persistentKeepalive = 25;
      }
    ];
    # The launchd job below brings it up instead: nix-darwin's own job runs
    # wg-quick once at boot and never retries after a failed start.
    autostart = false;
  };

  # Brings wg0 up at boot and again within 30 s whenever it is down: after a
  # restart before the network is ready, or after wireguard-go dies. A tunnel
  # that is up is left alone. Waiting for /nix/store comes from nix-darwin's
  # `script` wrapper, since the store volume mounts after launchd starts jobs.
  launchd.daemons.wg-quick-wg0 = {
    path = [
      pkgs.wireguard-tools
      pkgs.wireguard-go
      "/usr/bin"
      "/bin"
      "/usr/sbin"
      "/sbin"
    ];
    script = ''
      # On macOS wg0 is a utunN; only wg-quick knows the name, via this file.
      iface=$(cat /var/run/wireguard/wg0.name 2>/dev/null || true)
      if [ -z "$iface" ] || ! wg show "$iface" >/dev/null 2>&1; then
        # wg-quick warns that /etc/wireguard/wg0.conf, a store symlink, is world
        # readable. It holds no secret (the key is set by PostUp), but run it
        # from a root-only copy so the warning stays meaningful.
        conf=/var/db/wireguard/wg0.conf
        install -d -m 700 /var/db/wireguard
        install -m 600 /etc/wireguard/wg0.conf "$conf"
        # a stale wg0 left by a dead wireguard-go would make `up` refuse
        wg-quick down "$conf" >/dev/null 2>&1 || true
        wg-quick up "$conf"
      fi
    '';
    serviceConfig = {
      RunAtLoad = true;
      StartInterval = 30;
      # wg-quick leaves wireguard-go running in the background; without this,
      # launchd kills it with the rest of the job's process group on exit.
      AbandonProcessGroup = true;
      StandardOutPath = "/var/log/wg-quick-wg0.log";
      StandardErrorPath = "/var/log/wg-quick-wg0.log";
    };
  };

  # Remote Login (Apple's sshd), keys only.
  #
  # Pulsar logs in with its own key (~/.ssh/quasar_ed25519 there), accepted only
  # from its tunnel address, so the key is useless anywhere but over wg0.
  users.users.sushy.openssh.authorizedKeys.keys = [
    ''from="10.77.0.1" ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGgZJSGwIJXpRscME0+N16j62QxYE5HgHyatnvjfJWdi pulsar to quasar over WireGuard''
  ];

  services.openssh = {
    enable = true;
    # The leading newline matters: nix-darwin writes its HostKey lines without a
    # trailing one, which otherwise swallows the first line here.
    extraConfig = ''

      PasswordAuthentication no
      KbdInteractiveAuthentication no
    '';
  };
}
