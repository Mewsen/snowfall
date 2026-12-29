{ den, ... }:
{
  den.hosts.x86_64-linux.avalanche.users.mewsen = { };

  den.aspects.avalanche = {
    includes = with den.aspects; [
      # keep-sorted start
      apps.steam
      apps.vr.server
      core.boot.systemd-boot
      disk.btrfs-scrub
      disk.btrfs-snapshots
      disk.btrfs-subvolumes
      disk.gpt-efi-btrfs
      disk.smart
      hardware.cpu.intel
      hardware.graphics.amd
      hardware.steam-frame-adapter
      network.thunderbolt.to-laptop
      network.thunderbolt.to-mac
      roles.workstation
      # keep-sorted end
    ];

    provides.to-users.includes = with den.aspects; [ apps.unity ];

    nixos = { pkgs, ... }: {
      networking = {
        hostName = "avalanche";
        hosts = {
          "10.255.255.2" = [ "icicle" ];
          "10.255.254.2" = [ "flurry" ];
        };
      };

      programs.steam.package = pkgs.steam.override {
        extraArgs = "-pipewire";
        extraEnv.DRI_PRIME = "pci-0000_04_00_0";
      };

      zramSwap.memoryPercent = 200;
      services.tuned.ppdSettings.main.default = "performance";

      services.udev.extraRules = ''
        SUBSYSTEM=="net", ENV{ID_USB_VENDOR_ID}=="05ac", ENV{ID_USB_MODEL_ID}=="1905", ENV{ID_USB_DRIVER}=="cdc_ncm", ENV{NM_UNMANAGED}="1"
      '';
    };
  };
}
