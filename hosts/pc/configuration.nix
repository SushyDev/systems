{
  config,
  lib,
  inputs,
  pkgs,
  ...
}:
let
  traits = import ../../modules/traits { inherit lib; };
in
{
  imports = [
    ./home-manager.nix
    ./packages.nix
    ./programs.nix
    ./security.nix
    ./services.nix
    #./k3s.nix
    ./caf-host.nix

    ./system/default.nix
    ../../modules/shared/fonts.nix
    # ./hardening.nix
  ]
  ++ (with traits; [
    (useGroupOwnedFlake { gid = 101; })
    useDeterminateNix
    useHomeManager
    useNixSettings
    use1Password
    useKde
    useOxidation
    usePasswordlessSudo
  ]);

  i18n.defaultLocale = "en_US.UTF-8";
  console.earlySetup = true;
  time.timeZone = "Europe/Amsterdam";
  system.stateVersion = "25.05";

  environment.shellAliases = {
    pbcopy = "wl-copy";
    pbpaste = "wl-paste";
  };
}
