let
  stateVersion = "26.11";
in
{
  flake.homeModules.featBase = {
    home = { inherit stateVersion; };
  };

  flake.nixosModules.featBase = {
    system = { inherit stateVersion; };
  };
}
