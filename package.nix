{ lib
, stdenv
, fetchurl
, makeWrapper
, makeDesktopItem
, copyDesktopItems
, winePackages
  # Not called "wine", or callPackage would fill in the stable 11.0.
, winePackage ? (if lib.versionAtLeast winePackages.stable.version "11.21" then winePackages.stable else winePackages.unstable)
, coreutils
, findutils
, gnugrep
, gnused
, libnotify
, p7zip
, util-linux
, xdotool
  # Where the game is kept, e.g. "$HOME/Games/FreddyInSpace3".
  # null: ~/.local/share/freddy-in-space-3
, gameFolder ? null
}:

let
  # Only its d3d9.dll, for 32-bit programs
  dxvk = fetchurl {
    url = "https://github.com/doitsujin/dxvk/releases/download/v2.7.1/dxvk-2.7.1.tar.gz";
    hash = "sha256-2Fznx59X7NdlqqG55wB8uHXm/en20zHfeZvOc9UTzoc=";
  };

  wrapperArgs = [
    "--set" "FREDDYINSPACE3_PACKAGED" "1"
    "--prefix" "PATH" ":" (lib.makeBinPath [
      winePackage coreutils findutils gnugrep gnused libnotify p7zip util-linux xdotool
    ])
  ] ++ lib.optionals (gameFolder != null) [
    # Double quotes, so that $HOME in it works.
    "--run" ''export FREDDYINSPACE3_DIR="''${FREDDYINSPACE3_DIR:-${gameFolder}}"''
  ];
in
stdenv.mkDerivation {
  pname = "freddy-in-space-3";
  version = "1.0.0";

  src = lib.fileset.toSource {
    root = ./.;
    fileset = lib.fileset.unions [ ./freddy-in-space-3 ./icon.png ];
  };

  nativeBuildInputs = [ makeWrapper copyDesktopItems ];
  dontConfigure = true;
  dontBuild = true;

  desktopItems = [
    (makeDesktopItem {
      name = "freddy-in-space-3";
      desktopName = "Freddy in Space 3: Chica in Space";
      comment = "Chica saves her friends";
      exec = "freddy-in-space-3";
      icon = "freddy-in-space-3";
      categories = [ "Game" ];
      startupWMClass = "freddy in space 3.exe";
    })
  ];

  installPhase = ''
    runHook preInstall
    install -Dm755 freddy-in-space-3 $out/bin/freddy-in-space-3
    install -Dm644 icon.png $out/share/icons/hicolor/256x256/apps/freddy-in-space-3.png
    mkdir -p $out/share/freddy-in-space-3
    tar -xzf ${dxvk} -C $out/share/freddy-in-space-3 --strip-components=2 dxvk-2.7.1/x32/d3d9.dll
    runHook postInstall
  '';

  postFixup = ''
    wrapProgram $out/bin/freddy-in-space-3 ${lib.escapeShellArgs wrapperArgs} --set FREDDYINSPACE3_DXVK $out/share/freddy-in-space-3/d3d9.dll
  '';

  meta = {
    description = "Setup and launcher for Freddy in Space 3: Chica in Space (2023) with Wine; the game itself is not included";
    homepage = "https://github.com/KaleniG/freddy-in-space-3";
    license = lib.licenses.mit;
    mainProgram = "freddy-in-space-3";
    platforms = [ "x86_64-linux" ];
  };
}
