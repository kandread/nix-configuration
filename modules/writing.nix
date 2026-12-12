{ lib, ... }:
{
  den.aspects.writing = {
    homeManager = { pkgs, ... }: {
      home.packages = with pkgs; [
        pandoc
        texliveFull
        texlab
        texpresso
        typst
        tinymist
        math-preview
        mermaid-cli
        mathjax-node-cli
        hunspell
        hunspellDicts.en_US-large
      ] ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [
        libreoffice-stable # no darwin build in nixpkgs
      ];
    };
  };
}
