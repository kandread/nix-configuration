{ lib, ... }:
{
  den.aspects.utilities = {
    homeManager = { pkgs, ... }: {
      home.packages = with pkgs; [
        gnupg
        coreutils
        unzip
        zip
        bat
        ripgrep
        fd
        fzf
        jq
        eza
        btop
        rsync
        wget
bubblewrap
socat
        vim
      ] ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [
        # GTK pinentry and laptop-backlight control: no darwin equivalent
        # needed (gpg.nix wires up pinentry_mac there instead).
        pinentry-gnome3
        brightnessctl
      ];
    };
  };
}
