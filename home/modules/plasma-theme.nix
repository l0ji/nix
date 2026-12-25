{ fetchFromGitHub, runCommand }:
let
  cursor = fetchFromGitHub {
    owner = "yeyushengfan258";
    repo = "Win10OS-cursors";
    rev = "79d13bb90eb9346a40a2da5a1f5cb24cb919f256";
    hash = "sha256-fwnTC1jZl88orC4sBsMglmMlA2N1SlD/6qT5FBPpL4c=";
  };
  willow = fetchFromGitHub {
    owner = "doncsugar";
    repo = "willow-theme";
    rev = "bbe8db547b76012a64dbdff730256cf7517b541d";
    hash = "sha256-kUrUGgNlOdQ8IOfpTZA+1O1cqVW6q78pfzpFp+BHU6k=";
  };
  colors = fetchFromGitHub {
    owner = "yeyushengfan258";
    repo = "Win11OS-kde";
    rev = "9f021c3e71da7baf59a0614ab858d53b1e455fd5";
    hash = "sha256-R1l0YG+UEfFKPJd/pQJ3aJzWKg1ru0gWasW7zStK1Ig=";
  };
in
runCommand "racketeer-plasma-theme" { } ''
  mkdir -p "$out/share/icons" "$out/share/color-schemes" "$out/share/aurorae/themes"
  cp -r ${cursor}/dist "$out/share/icons/Win10OS-cursors"
  cp ${colors}/color-schemes/Win11OSDark.colors "$out/share/color-schemes/"

  cp -r ${willow}/aurorae-themes willow
  chmod -R u+w willow
  cd willow
  mkdir -p output
  bash genThemes.sh
  cp -r output/WillowDarkShader "$out/share/aurorae/themes/"
''
