{
  den.aspects.core.packages.nixos =
    { pkgs, ... }:
    {
      programs.git.enable = true;

      environment.systemPackages = with pkgs; [
        # keep-sorted start
        curl
        dig
        file
        htop
        jq
        lsof
        neovim
        pciutils
        ripgrep
        rsync
        tree
        unzip
        usbutils
        wget
        zip
        # keep-sorted end
      ];
    };
}
