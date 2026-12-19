{ inputs, ... }:
{
  flake.nixosModules.featDesktop =
    { ... }:
    {
      imports = [ inputs.nix-flatpak.nixosModules.nix-flatpak ];
      services.flatpak = {
        enable = true;
      };
    };
}
