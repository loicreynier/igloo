{ inputs, ... }:
{
  flake.nixosModules.featBase =
    { pkgs, ... }:
    {
      environment.systemPackages = [
        inputs.nixpkgs-unstable.legacyPackages.${pkgs.stdenv.hostPlatform.system}.mise
      ];
    };
}
