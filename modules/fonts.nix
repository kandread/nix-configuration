{ ... }:
{
  den.aspects.fonts = {
    # `os` forwards to both nixos and darwin: nix-darwin has the same
    # fonts.packages option, it just installs into /Library/Fonts/Nix
    # Fonts instead of the fontconfig dirs.
    os = { pkgs, ... }: {
 nixpkgs.config = {
        joypixels.acceptLicense = true;
      };
      fonts.packages = with pkgs; [
        nerd-fonts.meslo-lg
        nerd-fonts.inconsolata-lgc
        nerd-fonts.roboto-mono
        nerd-fonts.symbols-only
        nerd-fonts.geist-mono
        nerd-fonts.jetbrains-mono
        fg-virgil
        font-awesome
        gyre-fonts
        fira
        fira-math
        fira-code
        hack-font
        raleway
        lato
        joypixels
        aporetic
      ];
    };
  };
}
