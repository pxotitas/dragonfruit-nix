{ lib
, rustPlatform
, fetchFromGitHub
, cmake
, ninja
, pkg-config
, qt6
, autoPatchelfHook
, libxkbcommon
, wayland
, libdrm
, libinput
, seatd
, systemd
, udev
, mesa
, fontconfig
, freetype
, dbus
, pipewire
}:

let
  src = fetchFromGitHub {
    owner = "binbuf";
    repo = "dragonfruit";
    rev = "ca90ae4af90dad9be5b6231ebd70043e9c6131ed";
    hash = "sha256-+FDZtjwQVPTURgwx9Zr0fMJXCTgMpkobCGVHlFKHIT8=";
  };
in
rustPlatform.buildRustPackage {
  pname = "dragonfruit";
  version = "0.3.0-unstable-20261125";

  inherit src;

  cargoHash = "sha256-zWgjjmOezwao9496bWiDM82THl9wqeLzoPNHwpGoBqE=";
  cargoBuildFlags = [ "--workspace" ];
  doCheck = false;

  # Keep buildRustPackage's Cargo phase separate from the CMake build.
  dontUseCmakeConfigure = true;
  dontUseCmakeBuild = true;
  dontUseNinjaBuild = true;

  nativeBuildInputs = [
    cmake
    ninja
    pkg-config
    qt6.wrapQtAppsHook
    autoPatchelfHook
  ];

  buildInputs = [
    qt6.qtbase
    qt6.qtdeclarative
    qt6.qtwayland
    libxkbcommon
    wayland
    libdrm
    libinput
    seatd
    systemd
    udev
    mesa
    fontconfig
    freetype
    dbus
    pipewire
  ];

  postBuild = ''
    cmake -S . -B build-release -G Ninja \
      -DCMAKE_BUILD_TYPE=Release \
      -DDF_BUILD_TESTS=OFF
    cmake --build build-release --parallel "$NIX_BUILD_CORES"
  '';

  installPhase = ''
    runHook preInstall

    scripts/stage-install.sh \
      --destdir "$TMPDIR/dragonfruit-stage" \
      --prefix /usr \
      --profile release \
      --no-build \
      --no-strip

    mkdir -p "$out"
    cp -a "$TMPDIR/dragonfruit-stage/usr/." "$out/"
    rmdir "$TMPDIR/dragonfruit-stage/usr" "$TMPDIR/dragonfruit-stage"

    # The upstream install layout targets /usr. In NixOS every executable
    # must resolve to this package's immutable store path instead.
    for file in \
      "$out"/share/wayland-sessions/*.desktop \
      "$out"/lib/systemd/user/* \
      "$out"/share/dbus-1/services/*.service \
      "$out"/bin/dragonfruit-session-entry; do
      [ -f "$file" ] && sed -i "s|/usr/bin|$out/bin|g" "$file"
    done

    runHook postInstall
  '';

  meta = {
    description = "A macOS-inspired Wayland desktop environment";
    homepage = "https://github.com/binbuf/dragonfruit";
    license = lib.licenses.gpl3Plus;
    platforms = [ "x86_64-linux" ];
    mainProgram = "dragonfruit-compositor";
  };
}
