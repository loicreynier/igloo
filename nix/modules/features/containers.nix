{
  flake.nixosModules.featContainers =
    { pkgs, ... }:
    {
      virtualisation.podman = {
        enable = true;
        dockerCompat = true;
      };

      environment.systemPackages = with pkgs; [
        distrobox
      ];
    };
}
