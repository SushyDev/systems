{
  inputs,
  lib,
  pkgs,
  ...
}:
let
  traits = import ../../modules/traits { inherit lib; };
in
{
  imports = [
    inputs.nix-plist-manager.darwinModules.default
    ./darwin.nix
    ./determinate.nix
    ./home-manager.nix
    ./plist-manager.nix
    ./wireguard.nix
    ./devos.nix
    ./devos-caffeinate.nix
  ]
  ++ (with traits; [
    (useGroupOwnedFlake {
      gid = 502;
      path = "/private/etc/nixdarwin";
    })
    useDeterminateNix
    useHomeManager
    useNixSettings
    use1Password
    useOxidation
  ]);

  # nixpkgs.overlays = [ inputs.nix-darwin-apps.overlays.default ];
  nixpkgs.overlays = [
    inputs.claude-code.overlays.default
    inputs.learnharness.overlays.default
    # fnm 1.39.0: zstd-sys probes for libzstd via pkg-config, missing upstream
    (final: prev: {
      fnm = prev.fnm.overrideAttrs (old: {
        nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ final.pkg-config ];
        buildInputs = (old.buildInputs or [ ]) ++ [ final.zstd ];
      });
    })
  ];
  nixpkgs.config.allowUnfree = true;

  # List packages installed in system profile. To search by name, run:
  # $ nix-env -qaP | grep wget
  environment.systemPackages = let
    apps = inputs.nix-darwin-apps.packages.aarch64-darwin;
  in [
    pkgs.openssh
    #pkgs.obsidian
    pkgs.opencode
    pkgs.aerospace
    pkgs.spotify
    pkgs.devenv
    pkgs.git-lfs
    pkgs.claude-code # from inputs.claude-code overlay
    pkgs.dbeaver-bin
    pkgs.ghostty-bin
    pkgs.orbstack

    # Elixir / Phoenix (phx_new itself is a mix archive, installed per user)
    pkgs.beam.packages.erlang_28.erlang
    pkgs.beam.packages.erlang_28.elixir_1_20
    pkgs.beam.packages.erlang_28.rebar3

    # Needed by pulsar's devos over non-interactive `ssh quasar`
    pkgs.dtach # missing on macOS
    pkgs.flock # missing on macOS; nixpkgs' flock builds on darwin (util-linux's doesn't)
    pkgs.rsync # /usr/bin/rsync is openrsync (protocol 29); devos needs rsync >= 3.1.3

    # My own overlay
    apps.vivaldi

    # # pkgs.cloudflare-warp-gui
    # # pkgs.google-chrome-canary
    # pkgs.setapp

  ];

  fonts.packages = [
    pkgs.fira-code
  ];

  # 1. Enable and configure dnsmasq
  services.dnsmasq = {
    enable = true;

    # Route all *.test requests directly to localhost
    addresses = {
      test = "127.0.0.1";
    };
  };

  # 2. Create the macOS resolver file declaratively
  environment.etc."resolver/localhost".text = ''
    nameserver 127.0.0.1
    port 53
  '';
}
