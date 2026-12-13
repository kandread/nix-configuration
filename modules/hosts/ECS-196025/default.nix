{ den, ... }:
{
  den.aspects."ECS-196025" = {
    darwin = { ... }: {
      networking.hostName = "ECS-196025";
      networking.computerName = "ECS-196025";
      nixpkgs.hostPlatform = "aarch64-darwin";

      # Determinate Nix already manages the daemon/installation on this
      # machine; let nix-darwin leave it alone rather than taking it over.
      nix.enable = false;

      # Used for backwards compatibility, read the changelog before changing.
      # $ darwin-rebuild changelog
      system.stateVersion = 7;

      # GUI apps that are slow/impractical to build from source via nixpkgs
      # on darwin (no cached binary) go through Homebrew instead. No
      # onActivation.cleanup: this machine already has casks/formulae
      # installed outside this config, and cleanup would uninstall/zap
      # anything not declared here.
      homebrew = {
        enable = true;
        casks = [
          "zotero"
          "davmail-app"
        ];
      };
    };
  };
}
