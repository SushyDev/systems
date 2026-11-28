{ ... }:
{
  # --- Stay awake while pulsar's devos is connected
  #
  # devos drives this laptop over `ssh quasar` through the WireGuard tunnel
  # (wireguard.nix). If the Mac idles to sleep, the tunnel and every session
  # on it drop. While any ssh connection from pulsar (10.77.0.1) is open, hold
  # a caffeinate assertion against idle sleep (-i), and against system sleep
  # on AC power (-s). The display may still sleep. A closed lid on battery
  # still sleeps; macOS doesn't let an assertion override that.
  launchd.daemons.devos-caffeinate = {
    script = ''
      pid=
      while :; do
        if /usr/sbin/netstat -anp tcp \
          | /usr/bin/awk '$4 == "10.77.0.2.22" && $5 ~ /^10\.77\.0\.1\./ && $6 == "ESTABLISHED" { found = 1 } END { exit !found }'
        then
          if [ -z "$pid" ] || ! kill -0 "$pid" 2>/dev/null; then
            # -w: lets go if this loop dies, so the assertion can't outlive it
            /usr/bin/caffeinate -i -s -w $$ &
            pid=$!
            echo "$(date '+%F %T') pulsar connected, caffeinate $pid"
          fi
        elif [ -n "$pid" ]; then
          kill "$pid" 2>/dev/null || true
          echo "$(date '+%F %T') pulsar disconnected"
          pid=
        fi
        sleep 15
      done
    '';
    serviceConfig = {
      RunAtLoad = true;
      KeepAlive = true;
      StandardOutPath = "/var/log/devos-caffeinate.log";
      StandardErrorPath = "/var/log/devos-caffeinate.log";
    };
  };
}
