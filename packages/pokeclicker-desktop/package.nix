{
  lib,
  _experimental-update-script-combinators,
  buildNpmPackage,
  dpkg,
  electron,
  fetchFromGitHub,
  fpm,
  jq,
  makeWrapper,
  nix-update-script,
  runCommand,
}:

buildNpmPackage (finalAttrs: {
  pname = "pokeclicker-desktop";
  version = "1.2.0-unstable-2022-12-31";

  src = fetchFromGitHub {
    owner = "RedSparr0w";
    repo = "Pokeclicker-desktop";
    # The release artifacts include two follow-up icon commits made after the
    # tag. Switch to using `tag` instead of `rev` after 1.2.1+.
    rev = "0d35925a70241bb4b507ea2f606b37eb87d06220";
    hash = "sha256-sGIH8E8yZNy9kcQSjWygF3PYykIPUrlfHQxdSTTP8SE=";
  };

  npmDepsHash = "sha256-ElUydwCo1kxSBTVo9eFBWkDHbfnqLA9VoMBX1BKVLaI=";

  __structuredAttrs = true;

  env = {
    ELECTRON_SKIP_BINARY_DOWNLOAD = "1";
    USE_SYSTEM_FPM = "true";
  };

  nativeBuildInputs = [
    dpkg
    fpm
    makeWrapper
  ];

  patches = [
    # discord-rpc's optional register-scheme Git dependency requires
    # `forceGitDeps` and `makeCacheWritable`. Safe to remove because
    # discord-rpc only uses it outside Electron.
    ./remove-register-scheme.patch
  ];

  postPatch = ''
    # The application itself is updated through Nix. The separately downloaded
    # game data continues to use the upstream runtime updater.
    substituteInPlace src/main.js \
      --replace-fail 'autoUpdater.checkForUpdatesAndNotify()' '// Desktop updates are managed by Nix.'
  '';

  buildPhase = ''
    runHook preBuild

    # Build upstream's deb target so Electron Builder remains the source of
    # truth for the desktop entry and complete icon layout extracted below.
    npm exec electron-builder -- \
      --linux \
      --config.electronDist=${electron.dist} \
      --config.electronVersion=${electron.version}

    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p $out/share/pokeclicker-desktop $out/bin
    cp -r dist/*-unpacked/resources/app.asar* $out/share/pokeclicker-desktop

    deb_root=$(mktemp -d)
    dpkg-deb --extract dist/*.deb "$deb_root"
    cp -r "$deb_root/usr/share/applications" "$out/share"
    cp -r "$deb_root/usr/share/icons" "$out/share"

    substituteInPlace "$out/share/applications/pokeclicker-desktop.desktop" \
      --replace-fail '/opt/PokéClicker/pokeclicker-desktop' "$out/bin/pokeclicker-desktop"

    makeWrapper ${lib.getExe electron} $out/bin/pokeclicker-desktop \
      --add-flags $out/share/pokeclicker-desktop/app.asar \
      --add-flags "\''${NIXOS_OZONE_WL:+\''${WAYLAND_DISPLAY:+--ozone-platform-hint=auto --enable-features=WaylandWindowDecorations --enable-wayland-ime=true}}" \
      --inherit-argv0

    runHook postInstall
  '';

  passthru = {
    # Fails if any removed entry is missing, so the patch never silently
    # becomes a no-op.
    removeRegisterSchemePatch =
      runCommand "remove-register-scheme.patch" { nativeBuildInputs = [ jq ]; }
        ''
          jq '
            def drop(path):
              if getpath(path) == null then error("\(path) not found") else delpaths([path]) end;
            drop(["packages", "node_modules/register-scheme"])
            | drop(["packages", "node_modules/discord-rpc", "optionalDependencies", "register-scheme"])
            | del(.packages["node_modules/discord-rpc"].optionalDependencies | select(. == {}))
            | drop(["dependencies", "register-scheme"])
            | drop(["dependencies", "discord-rpc", "requires", "register-scheme"])
          ' ${finalAttrs.src}/package-lock.json > package-lock.json
          diff -u --label a/package-lock.json --label b/package-lock.json \
            ${finalAttrs.src}/package-lock.json package-lock.json > $out || [ $? -eq 1 ]
        '';

    # The patch has to be regenerated between updating `src` and `npmDepsHash`.
    updateScript = _experimental-update-script-combinators.sequence [
      (nix-update-script {
        extraArgs = [
          # TODO remove `--version branch` after 1.2.1+
          "--version"
          "branch"
          "--src-only"
        ];
      })
      (
        _experimental-update-script-combinators.copyAttrOutputToFile "pokeclicker-desktop.removeRegisterSchemePatch" ./remove-register-scheme.patch
        # `sequence` rejects mixing "silent" scripts with undeclared ones.
        // {
          supportedFeatures = [ ];
        }
      )
      (nix-update-script {
        extraArgs = [
          "--version"
          "skip"
        ];
      })
    ];
  };

  meta = {
    description = "Desktop client for PokeClicker";
    homepage = "https://github.com/RedSparr0w/Pokeclicker-desktop";
    changelog = "https://github.com/RedSparr0w/Pokeclicker-desktop/releases/tag/v1.2.0"; # TODO use `finalAttrs.src.tag` after 1.2.1+
    license = lib.licenses.isc;
    maintainers = with lib.maintainers; [ ilkecan ];
    platforms = lib.platforms.linux;
    mainProgram = "pokeclicker-desktop";
  };
})
