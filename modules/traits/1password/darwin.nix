{ lib, ... }:
{
  # Older generations symlinked this into the store, which rsync can't write through.
  system.activationScripts.applications.text = lib.mkBefore ''
    if [ -L /Applications/1Password.app ]; then
      rm /Applications/1Password.app
    fi
  '';

  # Lets root (darwin-switch fetching git+ssh inputs) reach the user's 1Password agent.
  security.sudo.extraConfig = ''
    Defaults env_keep += "SSH_AUTH_SOCK"
  '';
}
