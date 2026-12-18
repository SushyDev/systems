{
  lib,
  pkgs,
  ...
}:
let
  traits = import ../../../../modules/traits { inherit lib; };
in
{
  imports = [
    ../../../../modules/shared/user/git.nix
  ]
  ++ (with traits; [
    useDirenv
    useDotfiles
    useSsh
  ]);

  home.packages = [
    pkgs.mpv
  ];

  # The state version is required and should stay at the version you
  # originally installed
  home.stateVersion = "25.05";
}
