{
  den.aspects.apps.vr = {
    server.nixos =
      { config, ... }:
      {
        programs.steam.remotePlay.openFirewall = true;

        services.wivrn = {
          enable = true;
          openFirewall = true;
          steam = {
            inherit (config.programs.steam) enable package;
            importOXRRuntimes = config.programs.steam.enable;
          };
        };
      };

    server.provides.to-users.homeManager =
      { pkgs, ... }:
      {
        home.packages = [
          pkgs.wayvr
          pkgs.xrizer
        ];

        systemd.user.tmpfiles.rules = [
          "L %h/.local/share/Steam/steamrt32/steam-runtime - - - - ../steamapps/common/LegacySteamRuntime/steam-runtime"
        ];
      };

    client.homeManager =
      {
        config,
        lib,
        pkgs,
        ...
      }:
      let
        version = "26.11";
        client =
          pkgs.runCommand "wivrn-frame-${version}"
            {
              src = ../../../packages/wivrn-frame-${version}.zip;
              nativeBuildInputs = [ pkgs.unzip ];
              meta.platforms = [ "aarch64-linux" ];
            }
            ''
              unzip -q "$src" -d "$out"
              chmod +x "$out/bin/wivrn"
              substituteInPlace "$out/share/applications/io.github.wivrn.wivrn-client.desktop" \
                --replace-fail /usr/bin/wivrn "${config.home.profileDirectory}/bin/wivrn"
            '';
      in
      {
        home.packages = [ client ];
        warnings = lib.optional (
          pkgs.wivrn.version != version
        ) "The Steam Frame has WiVRn ${version}, but the server is ${pkgs.wivrn.version}.";
      };
  };
}
