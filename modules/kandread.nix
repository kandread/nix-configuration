{ den, lib, ... }:
{
  # Parametric on `host` so this aspect can branch per platform: everything in
  # `linuxOnly` is Linux/Wayland-specific (or depends on GTK packages with no
  # darwin build) and is skipped on darwin hosts. Move an aspect from
  # `linuxOnly` to the always-on list once it's been checked for darwin
  # compatibility.
  den.aspects.kandread =
    { host, ... }:
    let
      isDarwin = host.class == "darwin";
      linuxOnly = [
        den.aspects.emacs
        den.aspects.email
        den.aspects.davmail
        den.aspects.writing
        den.aspects.utilities
        den.aspects.comms
        den.aspects.kitty
        den.aspects.alacritty
        den.aspects.foot
        den.aspects.calendar
        den.aspects.llm
        den.aspects.pdf
        den.aspects.media
        den.aspects.gimp
        den.aspects.firefox
        den.aspects.librewolf
        den.aspects.qutebrowser
        den.aspects.chromium
        den.aspects.science
        den.aspects.theming
        den.aspects.wayland
        den.aspects.desktop
        den.aspects.sway
        den.aspects.waybar
        den.aspects.river
        den.aspects.kwm
        den.aspects.dwl
        den.aspects.niri
      ];
    in
    {
      includes = [
        den.aspects.git
        den.aspects.ssh
        den.aspects.fish
        den.aspects.direnv
        den.aspects.tmux
        den.aspects.syncthing
        den.aspects.devel
        den.aspects.gpg
      ] ++ lib.optionals (!isDarwin) linuxOnly;

      user =
        { ... }:
        {
          description = "Kostas Andreadis";
        }
        // lib.optionalAttrs (!isDarwin) {
          extraGroups = [ "networkmanager" "wheel" ];
        };
    };
}
