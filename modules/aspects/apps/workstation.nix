{ inputs, ... }:
{
  den.aspects.apps.workstation.homeManager =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.claude-desktop
        inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.chatgpt
        # keep-sorted start
        btop
        bubblewrap
        chromium
        electrum
        hyfetch
        monero-cli
        monero-gui
        moonlight-qt
        mpv
        mullvad-browser
        netcat-openbsd
        obs-studio
        pangolin-cli
        powertop
        proton-vpn
        qpwgraph
        signal-desktop
        tcpdump
        vesktop
        vscode
        waypipe
        wireguard-tools
        yt-dlp
        # keep-sorted end
      ];
    };
}
