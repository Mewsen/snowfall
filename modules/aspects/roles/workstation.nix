{ den, lib, ... }:
{
  den.aspects.roles.workstation = {
    includes = with den.aspects; [
      # keep-sorted start
      apps.appimage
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

      virtualisation.vmVariant = {
        disko.enableConfig = lib.mkForce false;
        services.btrfs.autoScrub.enable = lib.mkForce false;
        services.snapper.configs = lib.mkForce { };
        virtualisation = {
          cores = 4;
          memorySize = 4096;
        };
      };
    };
  };
}
