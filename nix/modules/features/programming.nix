{
  flake.nixosModules.featProgramming =
    { pkgs, ... }:
    {
      environment.systemPackages = with pkgs; [
        gnumake
        cmake
        gcc
        gfortran
        clang
        flang
        openmpi
        openmpi.dev # Get the compilers
      ];
    };
}
