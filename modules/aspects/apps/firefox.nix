{
  den.aspects.apps.firefox.nixos = {
    programs.firefox.enable = true;
    environment.sessionVariables.BROWSER = "firefox";
    xdg.mime.defaultApplications = {
      "text/html" = "firefox.desktop";
      "application/xhtml+xml" = "firefox.desktop";
      "x-scheme-handler/http" = "firefox.desktop";
      "x-scheme-handler/https" = "firefox.desktop";
    };
  };
}
