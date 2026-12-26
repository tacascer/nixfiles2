{ pkgs, ... }:
let
  inherit (pkgs) lib;
in
pkgs.stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "calibre-bin";
  version = "9.21.0";
  src = pkgs.fetchurl {
    url = "https://github.com/kovidgoyal/calibre/releases/download/v${finalAttrs.version}/calibre-${finalAttrs.version}-x86_64.txz";
    hash = "sha256-Fw6dkvUiqfoPnU9mWY0EMev1/tgcSHQTERfRMvLUcN4=";
  };

  nativeBuildInputs = with pkgs; [
    autoPatchelfHook
    xdg-utils
  ];
  buildInputs = with pkgs; [
    libice
    libsm
    flite
    libinput
    mtdev
    ncurses
    libpulseaudio
    speechd
    xcb-util-cursor
    libxcb-wm
    libxcb-image
    libxcb-render-util
    stdenv.cc.cc.lib
    zlib
    glib
    libGL
    libx11
    libxext
    libxrender
    libxcb
    libxkbcommon
    fontconfig
    freetype
    dbus
    libxcomposite
    libxdamage
    libxfixes
    libxrandr
    libxi
    libxtst
    libxkbfile
    alsa-lib
    cups
    nss
    nspr
    expat
    libdrm
    mesa
    libxshmfence
    libxau
    libxdmcp
  ];
  # Upstream ships optional plugins without the corresponding Qt modules.
  autoPatchelfIgnoreMissingDeps = [
    "libQt6EglFSDeviceIntegration.so.6"
    "libQt6EglFsKmsGbmSupport.so.6"
    "libQt6EglFsKmsSupport.so.6"
    "libQt6Pdf.so.6"
    "libQt6QuickControls2.so.6"
    "libQt6SvgWidgets.so.6"
    "libQt6Test.so.6"
    "libQt6WlShellIntegration.so.6"
  ];
  dontUnpack = true;
  dontStrip = true;
  installPhase = ''
    mkdir -p "$out/opt/calibre" "$out/bin"
    cd "$out/opt/calibre"
    tar xf "$src"
  '';
  dontAutoPatchelf = true;
  appendRunpaths = [ "${lib.getLib pkgs.vulkan-loader}/lib" ];
  postFixup = ''
    autoPatchelf "$out/opt/calibre"
    export PYTHONTZPATH="${pkgs.tzdata}/share/zoneinfo" HOME="$TMPDIR" QT_QPA_PLATFORM=offscreen
    "$out/opt/calibre/calibre-debug" -c '
    from calibre.linux import PostInstall
    from types import SimpleNamespace
    import os
    PostInstall(SimpleNamespace(fatal_errors=True, prefix="/usr", staging_root=os.environ["out"],
                                staging_bindir=None, staging_sharedir=None))
    '
    test -s "$out/share/applications/calibre-gui.desktop"
    "$out/bin/calibre" --version
  '';
  meta = {
    mainProgram = "calibre";
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
})
