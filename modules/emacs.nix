{ inputs, ... }:
{
  den.aspects.emacs = {
    nixos = { ... }: {
      nixpkgs.overlays = [ inputs.emacs-overlay.overlays.default ];
    };
    homeManager = { pkgs, ... }: {
      nixpkgs.overlays = [ inputs.emacs-overlay.overlays.default ];
      programs.emacs = {
        enable = true;
        # pgtk (pure-GTK, Linux-only) and emacs-unstable (built from the
        # Emacs git mirror, no binary cache) both compile from source on
        # darwin; the plain nixpkgs release has a cached aarch64-darwin
        # build with the native Cocoa GUI.
        package = if pkgs.stdenv.hostPlatform.isDarwin then pkgs.emacs else pkgs.emacs-unstable-pgtk;
        extraPackages = epkgs: [
          epkgs.pdf-tools
          epkgs.jinx
          epkgs.mu4e
          epkgs.vterm
          epkgs.treesit-grammars.with-all-grammars
          epkgs.texpresso
        ];
      };
    };
  };
}
