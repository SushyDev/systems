{ ... }:
{
  # --- The devos pool host: a part-time machine for the framework's heavy runs.
  #
  # Makes the `caf` user, with the devos's run toolchain in caf's own profile and its own
  # PostgreSQL on a socket only. pulsar's framework reaches it over ssh as caf@pc with the key
  # whose private half is ~/.ssh/caf_framework on pulsar. Nothing else of the host changes.
  # Hold it from the panel before switching it off, so no run is lost mid-way.
  services.caf-host = {
    enable = true;
    authorizedKeyFile = ../pulsar/keys/framework.pub;
    uid = 450;
    gid = 450;
    postgres.enable = true;
    # The desktop stays responsive: caf's runs get a low CPU share and at most 24 of 32 GB.
    limits = {
      cpuWeight = 20;
      memoryMax = "24G";
    };
  };
}
