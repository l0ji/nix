{ config, pkgs, ... }:
let
  home = config.home.homeDirectory;
  gtkSettings = {
    gtk-cursor-blink = true;
    gtk-cursor-blink-time = 1000;
    gtk-decoration-layout = "icon:minimize,maximize,close";
    gtk-enable-animations = true;
    gtk-font-name = "Noto Sans,  10";
    gtk-modules = "colorreload-gtk-module";
    gtk-primary-button-warps-slider = true;
    gtk-sound-theme-name = "ocean";
    gtk-xft-dpi = 122880;
  };
in
{
  gtk = {
    enable = true;
    iconTheme = {
      name = "Papirus-Dark";
      package = pkgs.papirus-icon-theme;
    };
    colorScheme = "dark";
    gtk3.extraConfig = gtkSettings // {
      gtk-button-images = true;
      gtk-menu-images = true;
      gtk-toolbar-style = 3;
    };
    gtk4.extraConfig = gtkSettings;
    cursorTheme = {
      name = "Win10OS-cursors";
      size = 24;
      package = pkgs.callPackage ./plasma-theme.nix { };
    };
  };

  xdg = {
    userDirs = {
      enable = true;
      desktop = "${home}/dash";
      documents = "${home}/docs";
      download = "${home}/downloads";
      music = "${home}/music";
      pictures = "${home}/photos";
      publicShare = "${home}/public";
      templates = "${home}/templates";
      videos = "${home}/videos";
      projects = "${home}/Projects";
      setSessionVariables = true;
    };
    autostart = {
      enable = true;
      entries = [ "${pkgs.trayscale}/share/applications/dev.deedles.Trayscale.desktop" ];
    };
    mimeApps = {
      enable = true;
      defaultApplications = {
        "x-scheme-handler/abc" = [ "plexamp.desktop" ];
        "x-scheme-handler/cider" = [ "cider-2.desktop" ];
        "x-scheme-handler/codex" = [ "codex-desktop.desktop" ];
        "x-scheme-handler/geo" = [ "openstreetmap-geo-handler.desktop" ];
        "x-scheme-handler/itms" = [ "cider-2.desktop" ];
        "x-scheme-handler/itmss" = [ "cider-2.desktop" ];
        "x-scheme-handler/itunes" = [ "cider-2.desktop" ];
        "x-scheme-handler/jetbrains" = [ "jetbrainsd.desktop" ];
        "x-scheme-handler/lmstudio" = [ "ai.elementlabs.lmstudio.desktop" ];
        "x-scheme-handler/music" = [ "cider-2.desktop" ];
        "x-scheme-handler/obsidian" = [ "md.obsidian.Obsidian.desktop" ];
        "x-scheme-handler/sgnl" = [ "signal.desktop" ];
        "x-scheme-handler/signalcaptcha" = [ "signal.desktop" ];
      };
    };
    configFile."fontconfig/conf.d" = {
      source = ./lucidglyph;
      recursive = true;
    };
  };
}
