{ config, lib, ... }:
{
  xdg = {
    enable = true;

    userDirs =
      let
        home = config.home.homeDirectory;
      in
      {
        enable = true;
        createDirectories = true;
        setSessionVariables = true;

        desktop = home;
        templates = home;
        publicShare = home;
        documents = home + "/documents";
        download = home + "/downloads";
        music = home + "/music";
        pictures = home + "/pictures";
        videos = home + "/videos";
      };

    configFile."mimeapps.list" = lib.mkIf config.xdg.mimeApps.enable { force = true; };

    mimeApps =
      let
        file-manager = "nautilus.desktop";
        browser = "firefox.desktop";
        associations = {
          # Browser
          "text/html" = [ browser ];
          "x-scheme-handler/http" = [ browser ];
          "x-scheme-handler/https" = [ browser ];
          "x-scheme-handler/chrome" = [ browser ];
          "application/x-extension-htm" = [ browser ];
          "application/x-extension-html" = [ browser ];
          "application/x-extension-shtml" = [ browser ];
          "application/xhtml+xml" = [ browser ];
          "application/x-extension-xhtml" = [ browser ];
          "application/x-extension-xht" = [ browser ];

          # Folders
          "inode/directory" = [ file-manager ];
        };
      in
      {
        enable = true;
        defaultApplications = associations // {
          "x-scheme-handler/discord" = [ "vesktop.desktop" ];
        };
        associations.added = associations;
      };
  };
}
