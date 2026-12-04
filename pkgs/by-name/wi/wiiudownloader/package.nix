{
  lib,
  buildGoModule,
  curl,
  fetchFromGitHub,
  gobject-introspection,
  gtk4,
  libadwaita,
  librsvg,
  pkg-config,
  wrapGAppsHook4,
  nix-update-script,
}:

buildGoModule (finalAttrs: {
  pname = "wiiudownloader";
  version = "3.2";

  src = fetchFromGitHub {
    owner = "Xpl0itU";
    repo = "WiiUDownloader";
    tag = "v${finalAttrs.version}";
    hash = "sha256-mCiYRoEwWtDQwQy9gFOAlcnsMyB4I1jW5h6NIIRLjGg=";
  };

  patches = [ ./runtime-titledb.patch ];

  modRoot = "cmd/WiiUDownloader";
  vendorHash = "sha256-V75zyp1SoUiI0Uk+CcxVC90A3wLT7NfK1Y6UDCkH4rc=";

  subPackages = [ "." ];

  doCheck = false;

  nativeBuildInputs = [
    gobject-introspection
    pkg-config
    wrapGAppsHook4
  ];

  buildInputs = [
    gtk4
    libadwaita
    librsvg
  ];

  postInstall = ''
    mv $out/bin/WiiUDownloader $out/bin/wiiudownloader.tmp
    mv $out/bin/wiiudownloader.tmp $out/bin/wiiudownloader

    cat > $out/bin/wiiudownloader-update-db <<EOF
#!/bin/sh
set -eu
${lib.getExe curl} -4 --compressed -fsSL \
  -H 'User-Agent: NUSspliBuilder/2.2' \
  'https://napi.v10lator.de/db?t=go' | "$out/bin/wiiudownloader" --import-db -
EOF
    chmod +x $out/bin/wiiudownloader-update-db

    install -Dm644 ../../packaging/flatpak/io.github.xpl0itu.wiiudownloader.desktop \
      $out/share/applications/io.github.xpl0itu.wiiudownloader.desktop
    install -Dm644 ../../packaging/flatpak/io.github.xpl0itu.wiiudownloader.metainfo.xml \
      $out/share/metainfo/io.github.xpl0itu.wiiudownloader.metainfo.xml
    install -Dm644 ../../data/WiiUDownloader.svg \
      $out/share/icons/hicolor/scalable/apps/io.github.xpl0itu.wiiudownloader.svg
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Cross-platform Wii U NUS downloader";
    homepage = "https://github.com/Xpl0itU/WiiUDownloader";
    changelog = "https://github.com/Xpl0itU/WiiUDownloader/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ hughobrien ];
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
    mainProgram = "wiiudownloader";
  };
})
