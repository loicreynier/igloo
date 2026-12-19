{ inputs, ... }:
{
  flake.nixosModules.featDesktop =
    { pkgs, ... }:
    {
      environment.systemPackages = with pkgs; [
        inputs.nixpkgs-unstable.legacyPackages.${pkgs.stdenv.hostPlatform.system}.ghostty
        vlc
      ];

      services.flatpak = {
        packages = [
          "org.mozilla.firefox"
          "org.mozilla.thunderbird"
          "com.parsecgaming.parsec"
          "io.freetubeapp.FreeTube"
        ];

        overrides = {
          "org.mozilla.firefox" = {
            Context = {
              # Still doesn't use user DBus address, see:
              # flatpak run --command=sh org.mozilla.firefox -c 'echo $DBUS_SESSION_BUS_ADDRESS'
              # sockets = [ "session-bus" ];
              filesystems = [
                "/nix/store:ro"
                "~/.gnupg" # Must be writable for lock files
                "xdg-data/password-store:ro"
                "xdg-run/gnupg:ro"
              ];
            };
          };
        };
      };
      systemd = {
        # Create link between Browserpass and Firefox Flatpak
        user.tmpfiles.rules = [
          "L %h/.var/app/org.mozilla.firefox/.mozilla/native-messaging-hosts/com.github.browserpass.native.json - - - - ${pkgs.browserpass}/lib/browserpass/hosts/firefox/com.github.browserpass.native.json"
        ];

        # HACK: Link Flatpak DBus address to user address
        # FIXME: don't hardcore UID=1000 to make it work for different users
        tmpfiles.rules = [
          "d /run/flatpak 0755 root root -"
          "L+ /run/flatpak/bus - - - - /run/user/1000/bus"
        ];
      };

      fonts = {
        packages = with pkgs; [
          nerd-fonts.fira-code
          nerd-fonts.droid-sans-mono
          nerd-fonts.sauce-code-pro
        ];
      };
    };
}
