{ lib, ... }:
{
  den.aspects.science = {
    homeManager = { pkgs, ... }: {
      # On darwin, zotero has no cached nixpkgs build for aarch64-darwin and
      # compiles from source (hours); it's installed as a Homebrew cask on
      # the host instead (see hosts/ECS-196025/default.nix).
      home.packages = lib.optionals pkgs.stdenv.hostPlatform.isLinux [ pkgs.zotero ];
    };
  };
}
