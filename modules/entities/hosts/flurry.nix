{ den, ... }:
{
  den.hosts.x86_64-linux.flurry.users.mewsen = { };

  den.aspects.flurry = {
    includes = with den.aspects; [
      # keep-sorted start
      apps.steam
      core.boot.systemd-boot
      core.kernel-latest
      disk.btrfs-scrub
      disk.btrfs-snapshots
      disk.btrfs-subvolumes
      disk.gpt-efi-luks-btrfs
      disk.smart
      hardware.cpu.intel
      hardware.framework.intel-ultra-3
      hardware.graphics.intel
      network.networkmanager.stable-ssid
      network.thunderbolt.to-desktop
      roles.workstation
      # keep-sorted end
    ];

    nixos = {
      networking = {
        hostName = "flurry";
        hosts."10.255.254.1" = [ "avalanche" ];
      };

      services.openssh.settings.AllowUsers = [ "mewsen" ];
    };
  };
}
