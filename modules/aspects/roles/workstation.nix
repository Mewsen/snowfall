{ den, lib, ... }:
{
  den.aspects.roles.workstation = { host, ... }: {
    includes = with den.aspects; [
      # keep-sorted start
      apps.appimage
      apps.ausweisapp
      apps.firefox
      apps.gaming
      apps.gnupg
      core.time
      core.unfree
      desktop.plasma
      network.networkmanager
      services.printing
      services.sshd
      virtualization.containers
      virtualization.libvirt
      # keep-sorted end
    ];

    provides.to-users.includes = with den.aspects; [
      # keep-sorted start
      apps.cli
      apps.development
      apps.dotfiles
      apps.emacs
      apps.neovim
      apps.workstation
      # keep-sorted end
    ];

    nixos = {
      hardware = {
        bluetooth.enable = true;
        enableRedistributableFirmware = true;
      };
      programs.nix-ld.enable = true;
      security.rtkit.enable = true;
      services = {
        flatpak.enable = true;
        pipewire.alsa.enable = true;
        tuned = {
          enable = true;
          ppdSupport = true;
          ppdSettings.main.default = lib.mkDefault "balanced";
        };
      };
      zramSwap.enable = true;

      virtualisation.vmVariant = lib.mkMerge [
        {
          virtualisation = {
            cores = 4;
            memorySize = 4096;
          };
        }

        (lib.mkIf (host.hasAspect den.aspects.disk.disko) {
          disko.enableConfig = lib.mkForce false;
        })

        (lib.mkIf (host.hasAspect den.aspects.disk.btrfs-scrub) {
          services.btrfs.autoScrub.enable = lib.mkForce false;
        })

        (lib.mkIf (host.hasAspect den.aspects.disk.btrfs-snapshots) {
          services.snapper.configs = lib.mkForce { };
        })
      ];
    };
  };
}
