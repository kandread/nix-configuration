{ lib, den, inputs, ... }:
{
  den.default.nixos.system.stateVersion = "25.11";
  den.default.nixos.nixpkgs.overlays = [ inputs.nur.overlays.default ];
  den.default.nixos.home-manager.backupFileExtension = "hm-bak";
  den.default.darwin.home-manager.backupFileExtension = "hm-bak";
  den.default.homeManager.home.stateVersion = "25.11";
  den.default.homeManager.nixpkgs.overlays = [ inputs.nur.overlays.default ];
  den.schema.user.classes = lib.mkDefault [ "homeManager" ];
  den.schema.host.includes = [ den.batteries.user-aspects ];
  den.default.nixos.nix.settings = {
    sandbox = "relaxed";
    experimental-features = [ "nix-command" "flakes" ];
    substituters = [ "https://nix-community.cachix.org" ];
    trusted-public-keys = [
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
    ];
  };
  den.default.nixos.nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 30d";
  };
  den.default.includes = [
    den.aspects.fonts
    den.aspects.tailscale
    den.aspects.audio
    den.aspects.networking
    den.aspects.locale
    den.aspects.sops
    den.aspects.nix-ld
    (den.batteries.unfree [
      "zoom"
      "joypixels"
      "firefox-esr-140-bin-unwrapped"
      "claude-code"
      "canon-cups-ufr2"
      "cups-toshiba-estudio"
      "nvidia-x11"
      "nvidia-kernel-modules"
      "nvidia-settings"
      "nvidia-persistenced"
      "broadcom-bt-firmware"
      "b43-firmware"
      "xone-dongle-firmware"
      "facetimehd-calibration"
      "facetimehd-firmware" ])
    (den.batteries.insecure [
      "electron-39.8.10"
      "firefox-esr-140-bin-unwrapped-140.17.0esr"
    ])
    den.batteries.define-user
  ];
}
