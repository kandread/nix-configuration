# The bemenu launcher and styled menu shared by kwm and niri. The leading underscore keeps
# import-tree from loading this file as a flake module.
{ pkgs, lib }:
let
  # bemenu asks for its -W width and assumes the compositor has answered
  # by the end of a roundtrip. river 0.4 configures layer surfaces
  # asynchronously, so bemenu's first render re-requested the full
  # output width and the menu spanned the whole screen.
  bemenu = pkgs.bemenu.overrideAttrs (old: {
    patches = (old.patches or [ ]) ++ [ ./kwm/bemenu-async-width.patch ];
  });

  # bemenu-run keeps no history, so the launcher is this wrapper
  # (carried over from dwl.nix): recently run commands first, then every
  # other executable on PATH. History holds the last 50 distinct entries.
  bemenu-recent = pkgs.writeShellScript "bemenu-recent" ''
    hist="''${XDG_CACHE_HOME:-$HOME/.cache}/bemenu-recent"
    mkdir -p "$(dirname "$hist")"
    touch "$hist"

    sel=$(
      {
        cat "$hist"
        IFS=:
        # shellcheck disable=SC2086
        find -L $PATH -maxdepth 1 -type f -executable -printf '%f\n' 2>/dev/null | sort -u
      } | awk 'NF && !seen[$0]++' | ${bemenu}/bin/bemenu "$@"
    ) || exit
    [ -n "$sel" ] || exit

    { printf '%s\n' "$sel"; grep -vxF -- "$sel" "$hist"; } | head -n 50 > "$hist.tmp"
    mv "$hist.tmp" "$hist"

    exec ${pkgs.runtimeShell} -c "$sel"
  '';

  # Same look as dwl: centered, vertical list, gigavolt palette.
  menuStyle = [
    "-i" "-c" "-l" "10" "-W" "0.35" "-B" "2" "-R" "8"
    "--fn" "MesloLGS Nerd Font 12"
    "--bdr" "#40bfff"
    "--tb" "#202126" "--tf" "#40bfff"
    "--fb" "#202126" "--ff" "#e9e7e1"
    "--nb" "#202126" "--nf" "#e9e7e1"
    "--ab" "#202126" "--af" "#e9e7e1"
    "--hb" "#5a576e" "--hf" "#f2fbff"
    "--sb" "#5a576e" "--sf" "#f2fbff"
    "--cb" "#e9e7e1" "--cf" "#202126"
    "--fbb" "#202126" "--fbf" "#e9e7e1"
  ];
in
{
  launcher = pkgs.writeShellScript "bemenu-launcher" ''
    exec ${bemenu-recent} ${lib.escapeShellArgs menuStyle} -p Run
  '';

  # Plain bemenu in the same look: entries on stdin, extra arguments appended.
  menu = pkgs.writeShellScript "bemenu-menu" ''
    exec ${bemenu}/bin/bemenu ${lib.escapeShellArgs menuStyle} "$@"
  '';
}
