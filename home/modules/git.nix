{
  programs.git = {
    enable = true;
    settings = {
      user.name = "penny";
      user.email = "penny@hexmani.ac";
      user.signingKey = "~/.ssh/github_sign";
      commit.gpgsign = true;
      tag.gpgSign = true;
      gpg.format = "ssh";
      init = {
        defaultBranch = "main";
      };
    };
  };
}
