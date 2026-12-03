{ ... }:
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
        libreoffice-stable
      ];
    };
  };
}
