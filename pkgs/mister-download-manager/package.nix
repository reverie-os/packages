# The maker's own build, made to run on NixOS. (source.json is written by ../../update.)
{ lib, stdenv, fetchurl, dpkg, autoPatchelfHook, makeBinaryWrapper, writeShellScriptBin
, libGL, vulkan-loader, wayland, libxkbcommon, libx11, libxcb, libxcursor, libxi, libxrandr, gtk3, fontconfig
, yt-dlp, ffmpeg-headless, deno, xdg-utils, cacert }:

let
  source = lib.importJSON ./source.json;
  inherit (stdenv.hostPlatform) system;

  # It asks pacman whether a package manager owns the program. A yes means: say that there is a new version, but
  # never replace the program (which is Nix's to do, and could not work).
  owned = writeShellScriptBin "pacman" ''
    case "$*" in "--query --owns ${builtins.storeDir}/"*) exit 0 ;; esac
    echo "pacman: there is none here" >&2
    exit 1
  '';
in
stdenv.mkDerivation {
  pname = "mister-download-manager";
  inherit (source) version;
  src = fetchurl source.files.${system};

  nativeBuildInputs = [ dpkg autoPatchelfHook makeBinaryWrapper ];
  buildInputs = [ stdenv.cc.cc.lib ];
  # These it opens by name while it runs.
  runtimeDependencies = [ libGL vulkan-loader wayland libxkbcommon libx11 libxcb libxcursor libxi libxrandr gtk3 ];

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall
    mkdir -p $out
    cp -r usr/* etc $out/

    # The helper that browsers start. Also in share/, for browsers that look in XDG_DATA_DIRS (Edith).
    find $out -path '*native-messaging-hosts*' -name '*.json' -exec sed -i "s|/usr/bin/|$out/bin/|" {} +
    grep -q "$out/bin/misterdownloadmanager-nmhost" $out/etc/chromium/native-messaging-hosts/*.json
    mkdir -p $out/share/chromium
    cp -r $out/etc/chromium/native-messaging-hosts $out/share/chromium/

    # The copies of these it would download by itself do not run on NixOS; it takes those on the PATH.
    wrapProgram $out/bin/misterdownloadmanager \
      --suffix PATH : ${lib.makeBinPath [ yt-dlp ffmpeg-headless deno fontconfig xdg-utils owned ]} \
      --set-default SSL_CERT_FILE ${cacert}/etc/ssl/certs/ca-bundle.crt
    runHook postInstall
  '';

  # It starts, and so does what browsers talk to.
  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck
    export HOME=$TMPDIR
    $out/bin/misterdownloadmanager-cli --version | grep -F "${source.version}"
    printf '\013\000\000\000"mdm-check"' | $out/bin/misterdownloadmanager-nmhost chrome-extension://ejoleppdfgjdndddcjoehopknmlglojp/ | grep -a '"ok"'
    runHook postInstallCheck
  '';

  meta = {
    description = "Download manager that takes over the browser's downloads";
    homepage = "https://misterdownloadmanager.com";
    license = lib.licenses.gpl3Plus;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = lib.attrNames source.files;
    mainProgram = "misterdownloadmanager";
  };
}
