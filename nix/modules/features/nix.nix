{ inputs, ... }:
let
  nixPrograms =
    pkgs: with pkgs; [
      nh
    ];
in
{
  flake.nixosModules.featBase =
    { pkgs, lib, ... }:
    {
      nix = {
        settings = {
          system-features = [
            "kvm"
            "big-parallel"
            "nixos-test"
          ];
          experimental-features = [
            "nix-command"
            "flakes"
          ];
          extra-nix-path = "nixpkgs=flake:nixpkgs";
          trusted-users = [
            "root"
            "nixos"
            "@wheel"
          ];
          auto-optimise-store = lib.mkDefault true;
          warn-dirty = false;
        };
      };

      documentation = {
        nixos.enable = true;
        man = {
          enable = true;
          cache.enable = true;
        };
        doc.enable = false; # Don't install HTML in `/share/doc`
        info.enable = false;
      };

      # TODO: split it into the different modules
      nixpkgs.config.allowUnfreePredicate =
        pkg:
        builtins.elem (lib.getName pkg) [
          "steam"
          "steam-unwrapped"
          "parsec-bin"
        ];

      programs = {
        nix-ld.enable = true;
        nix-index.enable = true;
        command-not-found.enable = false;
      };

      environment.systemPackages = [
        inputs.nix-alien.packages.${pkgs.stdenv.hostPlatform.system}.default
      ]
      ++ nixPrograms pkgs;
    };

  flake.homeModules.featBase =
    { pkgs, ... }:
    {
      home.packages = nixPrograms pkgs;
    };
}
