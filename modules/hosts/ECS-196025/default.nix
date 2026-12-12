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
    };
  };
}
