{ den, ... }:
{
  den.aspects.hardware.steam-frame-adapter = { host, ... }: {
    includes = with den.aspects; [ core.kernel-latest ];

    nixos =
      {
        config,
        lib,
        pkgs,
        ...
      }:
      let
        helper = pkgs.callPackage ../../../packages/holo-realtek-firmware-toggles.nix { };

        steamHelper = pkgs.writeTextFile {
          name = "holo-polkit-helpers";
          executable = true;
          destination = "/bin/holo-polkit-helpers/holo-realtek-firmware-toggles";
          text = ''
            #!${pkgs.runtimeShell}
            case "$*" in
              "set-low-latency-mode on" | "set-low-latency-mode off")
                exec ${pkgs.systemd}/bin/systemctl start "holo-realtek-low-latency@$2.service"
                ;;
            esac
            echo "Unsupported arguments: $*" >&2
            exit 1
          '';
        };
      in
      lib.mkMerge [
        {
          boot = {
            extraModulePackages = [
              (config.boot.kernelPackages.callPackage ../../../packages/rtw89-debugfs.nix { })
            ];
          };

          systemd.network.links."10-steamframe" = {
            matchConfig = {
              Driver = "rtw89_8852cu";
              Property = "ID_VENDOR_ID=28de ID_MODEL_ID=2432";
            };
            linkConfig.Name = "steamframe0";
          };

          environment.systemPackages = [
            helper
            pkgs.iw
          ];
        }

        (lib.mkIf (host.hasAspect den.aspects.apps.steam) {
          programs.steam.extraPackages = [ steamHelper ];

          systemd.services."holo-realtek-low-latency@" = {
            description = "Steam Frame adapter low-latency mode: %i";
            serviceConfig = {
              Type = "oneshot";
              ExecStart = "${lib.getExe helper} set-low-latency-mode %i";
            };
          };

          security.polkit.extraConfig = ''
            polkit.addRule(function(action, subject) {
              var units = [
                "holo-realtek-low-latency@on.service",
                "holo-realtek-low-latency@off.service"
              ];
              if (action.id == "org.freedesktop.systemd1.manage-units" &&
                  units.indexOf(action.lookup("unit")) >= 0 &&
                  action.lookup("verb") == "start" &&
                  subject.local && subject.active && subject.isInGroup("wheel")) {
                return polkit.Result.YES;
              }
            });
          '';
        })
      ];
  };
}
