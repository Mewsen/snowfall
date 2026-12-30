{ den, lib, ... }:
{
  den.aspects.apps.vr = {
    server = { host, ... }: {
      nixos =
        { config, ... }:
        lib.mkMerge [
          {
            services.wivrn = {
              steam.enable = config.programs.steam.enable;
              enable = true;
              openFirewall = true;
            };
          }

          (lib.mkIf (host.hasAspect den.aspects.apps.steam) {
            programs.steam.remotePlay.openFirewall = true;
            services.wivrn.steam = {
              inherit (config.programs.steam) package;
              importOXRRuntimes = config.programs.steam.enable;
            };
          })
        ];

      provides.to-users.homeManager =
        { pkgs, ... }:
        lib.mkMerge [
          {
            home.packages = [
              pkgs.wayvr
              pkgs.xrizer
            ];
          }

          (lib.mkIf (host.hasAspect den.aspects.apps.steam) {
            systemd.user.tmpfiles.rules = [
              "L %h/.local/share/Steam/steamrt32/steam-runtime - - - - ../steamapps/common/LegacySteamRuntime/steam-runtime"
            ];
          })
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
