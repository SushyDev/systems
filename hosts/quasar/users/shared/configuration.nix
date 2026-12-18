{ lib, pkgs, ... }:
{
  # The state version is required and should stay at the version you
  # originally installed.
  home.stateVersion = "25.05";

  # Disable Claude Code's co-author trailers on commits/PRs. Merged into the
  # existing settings.json instead of home.file so Claude can still write to it.
  home.activation.claudeCodeAttribution = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    settings="$HOME/.claude/settings.json"
    run mkdir -p "$HOME/.claude"
    [ -f "$settings" ] || run sh -c "echo '{}' > \"$settings\""
    tmp="$(mktemp)"
    ${pkgs.jq}/bin/jq '.attribution = { commit: "", pr: "" }' "$settings" > "$tmp" \
      && run sh -c "cat \"$tmp\" > \"$settings\""
    rm -f "$tmp"
  '';

  # A user who isn't logged in has no gui/<uid> launchd domain, so
  # home-manager's `launchctl bootstrap gui/<uid>` of a changed agent fails and
  # fails the whole switch. The plist is already in ~/Library/LaunchAgents by
  # then, and launchd loads it at that user's next login, so skip just that call.
  home.activation.skipGuiBootstrapWithoutSession =
    lib.hm.dag.entryBetween [ "setupLaunchAgents" ] [ "onFilesChange" ] ''
      if ! /bin/launchctl print "gui/$UID" >/dev/null 2>&1; then
        eval "_runBeforeGuiCheck() $(declare -f run | tail -n +2)"
        run() {
          if [[ "$1" == /bin/launchctl && "$2" == bootstrap && "$3" == "gui/$UID" ]]; then
            verboseEcho "No GUI session for $USER; launchd loads $4 at next login"
            return 0
          fi
          _runBeforeGuiCheck "$@"
        }
      fi
    '';
}
