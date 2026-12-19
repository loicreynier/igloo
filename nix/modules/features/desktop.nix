{ inputs, ... }:
{
  flake.nixosModules.featDesktop =
    { pkgs, ... }:
    {
      environment.systemPackages = with pkgs; [
        firefox
        inputs.nixpkgs-unstable.legacyPackages.${pkgs.stdenv.hostPlatform.system}.ghostty
        parsec-bin
        thunderbird
        vlc
      ];

      fonts = {
        packages = with pkgs; [
          nerd-fonts.fira-code
          nerd-fonts.droid-sans-mono
          nerd-fonts.sauce-code-pro
        ];
      };
    };
}
