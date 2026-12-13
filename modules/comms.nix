{ lib, ... }:
{
  den.aspects.comms = {
    homeManager = { pkgs, ... }: {
      # zulip has no darwin build in nixpkgs. zoom-us does, but this machine
      # already has the native Zoom.app installed (corporate push), so skip
      # both on darwin rather than duplicate/conflict with it.
      home.packages = with pkgs; lib.optionals pkgs.stdenv.hostPlatform.isLinux [
        zulip
        zoom-us
      ];
    };
  };
}
