{
  flake.nixosModules.featLab =
    { pkgs, ... }:
    {
      environment.systemPackages = with pkgs; [
        paraview
      ];
    };
}
