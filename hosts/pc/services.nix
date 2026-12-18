{ lib, pkgs, ... }:
{
  services.openssh = {
    enable = true;
    ports = [ 22 ];
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
    };
  };

  # Enable NixOS containers
  virtualisation.containers.enable = true;

  virtualisation.docker = {
    enable = true;
    enableOnBoot = true;
  };

  # System optimizations

  # Enable zram for better memory management
  zramSwap.enable = true;
  zramSwap.algorithm = "zstd";

  # Enable earlyoom for better memory management
  services.earlyoom.enable = true;

  # Enable fstrim for SSD optimization
  services.fstrim.enable = true;

  # SMART monitoring; the root disk is a QLC SSD (Samsung 860 QVO)
  services.smartd.enable = true;

  services.journald.settings.Journal.SystemMaxUse = "500M";

  # DrKonqi's coredump launcher has crash-looped thousands of times; keep
  # systemd-coredump but stop handing dumps to KDE's crash reporter.
  systemd.services."drkonqi-coredump-processor@".wantedBy = lib.mkForce [ ];

  # Disable unnecessary services
  services.tlp.enable = false;
  services.printing.enable = false;
  services.blueman.enable = false;
  systemd.services.systemd-udev-settle.enable = false;
  systemd.services.NetworkManager-wait-online.enable = false;
}
