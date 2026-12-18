{ inputs, pkgs, ... }:
{
  nixpkgs.overlays = [ inputs.claude-code.overlays.default ];
  nixpkgs.config.allowUnfree = true;

  environment.systemPackages = [
    pkgs.opencode
    pkgs.ghostty
    pkgs.vivaldi
    pkgs.discord-ptb
    pkgs.spotify
    pkgs.ddev
    pkgs.mkcert
    pkgs.xdg-utils
    pkgs.dbeaver-bin
    pkgs.kdePackages.calligra
    pkgs.gh
    pkgs.claude-code
    pkgs.smartmontools
  ];

  fonts.packages = [
    pkgs.fira-code
  ];
}
