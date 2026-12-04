let
  stateVersion = "26.11";
in
{
  flake.homeModules.base = {
    home = { inherit stateVersion; };
  };

  flake.nixosModules.base = {
    system = { inherit stateVersion; };
  };
}
