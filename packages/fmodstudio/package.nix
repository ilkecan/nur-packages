{
  lib,
  stdenv,
  callPackage,
  autoPatchelfHook,
  dpkg,
  qt6,
  wrapGAppsHook3,
  requireFile,
  icu56,
}:

let
  deepbindShimHook = callPackage ./deepbind-shim-hook.nix { };
in
stdenv.mkDerivation (finalAttrs: {
  pname = "fmodstudio";
  version = "2.03.16";

  src = requireFile {
    url = "https://www.fmod.com/download#fmodstudio";
    name = "fmodstudio${lib.replaceString "." "" finalAttrs.version}linux64-installer.deb";
    hash = "sha256-ZOowNGS9Tp+Zr/alj3Gvu2TmqATSgyC7YkGXGzUFhiM=";
  };

  __structuredAttrs = true;
  strictDeps = true;

  nativeBuildInputs = [
    autoPatchelfHook
    deepbindShimHook
    dpkg
    qt6.wrapQtAppsHook
    wrapGAppsHook3 # GSettings schemas for GTK file dialogs (Qt's GTK theme)
  ];

  buildInputs = [
    qt6.qtbase
    qt6.qtwebengine
    (lib.getLib stdenv.cc.cc)
    icu56
  ];

  installPhase = ''
    runHook preInstall

    mkdir -p $out/bin
    for exe in fmodstudio fmodstudiocl; do
      install -Dm755 opt/fmodstudio/$exe $out/share/fmodstudio/$exe
      ln -s $out/share/fmodstudio/$exe $out/bin/$exe
    done

    install -Dm755 -t $out/lib opt/fmodstudio/lib/{libstudio.so,libfsbvorbis.so}

    cp -r -t $out/share/fmodstudio opt/fmodstudio/{Plugins,Scripts,documentation,examples,extras}

    cp -r -t $out/share usr/share/*
    substituteInPlace $out/share/applications/fmodstudio.desktop \
      --replace-fail /opt/fmodstudio/ $out/bin/

    runHook postInstall
  '';

  dontWrapGApps = true;
  deepbindShimLibraries = [
    "libfsbvorbis"
  ];

  preFixup = ''
    qtWrapperArgs+=(
      "''${gappsWrapperArgs[@]}"
      --prefix LD_LIBRARY_PATH : "$out/lib"
    )
  '';

  # nixpkgs-update: no auto update
  passthru.updateScript = ./update.nu;

  meta = {
    description = "Desktop application for creation of adaptive audio";
    homepage = "https://www.fmod.com/studio";
    changelog = "https://www.fmod.com/docs/${lib.versions.majorMinor finalAttrs.version}/studio/welcome-to-fmod-studio-revision-history.html";
    license = lib.licenses.unfree;
    platforms = [ "x86_64-linux" ];
    hydraPlatforms = [ ]; # requireFile used as src
    mainProgram = "fmodstudio";
    maintainers = with lib.maintainers; [ ilkecan ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
})
