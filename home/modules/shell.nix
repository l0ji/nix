{ config, ... }:
{
  home.sessionPath = [
    "${config.home.homeDirectory}/.local/bin"
    "${config.home.homeDirectory}/.npm-global/bin"
    "${config.home.homeDirectory}/.local/share/JetBrains/Toolbox/scripts"
    "${config.home.homeDirectory}/.lmstudio/bin"
  ];

  programs.zsh = {
    enable = true;
    enableCompletion = false;
    defaultKeymap = "emacs";
    history = {
      path = "${config.home.homeDirectory}/.histfile";
      size = 1000;
      save = 1000;
    };
    initContent = ''
      setopt beep nomatch notify
    '';
  };
}
