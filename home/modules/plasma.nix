{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.racketeer.replacePlasmaPanel = lib.mkEnableOption "replacement of Plasma's panel and desktop widget layout";

  config = {
    home.packages = [ pkgs.papirus-icon-theme ];

    programs.plasma = {
      enable = true;
      overrideConfig = false;
      workspace = {
        colorScheme = "Win11OSDark";
        iconTheme = "Papirus-Dark";
        cursor = {
          theme = "Win10OS-cursors";
          size = 24;
        };
        wallpaper = "${pkgs.fetchurl {
          url = "https://w.wallhaven.cc/full/p9/wallhaven-p91jx9.png";
          hash = "sha256-351BOSgHRpgXiQlG6re80Q0/jwx2y0HuJsvDHBDcBg4=";
        }}";
      };

      shortcuts = {
        "KDE Keyboard Layout Switcher"."Switch to Next Keyboard Layout" = [
          "Meta+Alt+K"
          "Meta+Space"
        ];
        kwin = {
          Expose = "Ctrl+F9";
          ExposeAll = [
            "Launch (C)"
            "Ctrl+F10"
          ];
          ExposeClass = "Ctrl+F7";
          "Switch to Desktop 1" = "Ctrl+F1";
          "Switch to Desktop 2" = "Ctrl+F2";
          "Switch to Desktop 3" = "Ctrl+F3";
          "Switch to Desktop 4" = "Ctrl+F4";
          "Walk Through Windows" = "Alt+Tab";
          "Walk Through Windows (Reverse)" = "Alt+Shift+Tab";
          "Walk Through Windows of Current Application" = "Alt+`";
          "Walk Through Windows of Current Application (Reverse)" = "Alt+~";
        };
        plasmashell = {
          "activate widget 65" = [ ];
          "activate application launcher" = "Meta";
          "next activity" = "Meta+Tab";
          "previous activity" = "Meta+Shift+Tab";
          clipboard_action = "Meta+Ctrl+X";
          repeat_action = "Meta+Ctrl+R";
        };
      };

      powerdevil.AC = {
        autoSuspend.action = "nothing";
        dimDisplay.enable = false;
        turnOffDisplay = {
          idleTimeout = 300;
          idleTimeoutWhenLocked = 20;
        };
      };

      configFile = {
        kdeglobals.General = {
          AccentColor = "146,110,228";
          TerminalApplication = "kitty";
          TerminalService = "kitty.desktop";
        };
        kwinrc = {
          Desktops = {
            Number = 4;
            Rows = 2;
            Name_3 = "Desktop 4";
            Name_4 = "Desktop 5";
          };
          NightColor = {
            Active = true;
            NightTemperature = 5500;
          };
          TabBox.LayoutName = "compact";
          Windows.RollOverDesktops = true;
          Windows_HDR = {
            MaxLuminance = 600;
            Reference = 250;
          };
          Xwayland.Scale = "1.25";
          "org.kde.kdecoration2" = {
            ButtonsOnLeft = "M";
            ShowToolTips = false;
            library = "org.kde.kwin.aurorae.v2";
            theme = "__aurorae__svg__WillowDarkShader";
          };
        };
        kxkbrc.Layout = {
          LayoutList = "us,ca";
          Use = true;
          VariantList = ",";
        };
        kcminputrc = {
          "Libinput/1133/49298/Logitech G203 LIGHTSYNC Gaming Mouse".PointerAcceleration = "-0.900";
          Mouse.X11LibInputXAccelProfileFlat = true;
        };
        kwinrulesrc."3c2f4eae-fceb-40e5-bd04-0240557b0087" = {
          Description = "Window settings for Discord";
          clientmachine = "localhost";
          decorationpolicy = "none";
          decorationpolicyrule = 3;
          title = {
            value = null;
          };
          types = 1;
          windowrole = "browser-window";
          windowrolematch = 1;
          wmclass = "discord discord";
          wmclasscomplete = true;
          wmclassmatch = 1;
        };
        kwinrulesrc.General.Order = "3c2f4eae-fceb-40e5-bd04-0240557b0087";
        dolphinrc = {
          MainWindow.MenuBar = "Disabled";
          "KFileDialog Settings" = {
            "Places Icons Auto-resize" = false;
            "Places Icons Static Size" = 22;
          };
        };
        spectaclerc = {
          Annotations.freehandShadow = false;
          GuiConfig.captureMode = 3;
        };
      };

      # Plasma Manager deletes the existing applet config when applying a panel
      panels = lib.optionals config.racketeer.replacePlasmaPanel [
        {
          location = "bottom";
          height = 44;
          widgets = [
            "org.kde.plasma.kickoff"
            "org.kde.plasma.marginsseparator"
            "org.kde.plasma.activitypager"
            {
              iconTasks.launchers = [
                "preferred://browser"
                "preferred://filemanager"
                "applications:steam.desktop"
                "applications:discord.desktop"
                "applications:cider-2.desktop"
                "applications:kitty.desktop"
                "applications:dev.zed.Zed.desktop"
                "applications:ai.elementlabs.lmstudio.desktop"
                "applications:io.gitlab.news_flash.NewsFlash.desktop"
              ];
            }
            "org.kde.plasma.marginsseparator"
            {
              systemTray.items = {
                extra = [
                  "org.kde.plasma.cameraindicator"
                  "org.kde.plasma.clipboard"
                  "org.kde.plasma.devicenotifier"
                  "org.kde.plasma.manage-inputmethod"
                  "org.kde.plasma.mediacontroller"
                  "org.kde.kscreen"
                  "org.kde.plasma.brightness"
                  "org.kde.plasma.keyboardlayout"
                  "org.kde.plasma.networkmanagement"
                  "org.kde.plasma.printmanager"
                  "org.kde.plasma.volume"
                  "org.kde.plasma.weather"
                  "org.kde.plasma.notifications"
                  "org.kde.plasma.keyboardindicator"
                  "org.kde.plasma.battery"
                  "org.kde.plasma.dwellclicker"
                ];
                hidden = [ "org.kde.plasma.battery" ];
                shown = [ "org.kde.plasma.notifications" ];
              };
            }
            "org.kde.plasma.digitalclock"
            "org.kde.plasma.showdesktop"
          ];
        }
      ];
    };
  };
}
