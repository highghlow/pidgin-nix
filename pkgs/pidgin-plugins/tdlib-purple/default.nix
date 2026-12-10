{
  lib,
  stdenv,
  fetchFromGitHub,
  cmake,
  libwebp,
  pidgin,
  tdlib,
  openssl,
  pkg-config,
  gettext,
  python3,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "tdlib-purple";
  version = "2.1.1";

  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "highghlow";
    repo = "tdlib-purple";
    rev = "b731684fce1d8d31160b072c3d2299f6b8a40b04";
    hash = "sha256-/TqUTD9HVZIFWoqFFxEazoInACYFqSBfSyeX5S4ZI5c=";
  };

  preConfigure = ''
    sed -i -e 's|DESTINATION.*PURPLE_PLUGIN_DIR}|DESTINATION "lib/purple-2|' CMakeLists.txt
    sed -i -e 's|DESTINATION.*PURPLE_DATA_DIR}|DESTINATION "share|' CMakeLists.txt
  '';

  strictDeps = true;

  nativeBuildInputs = [
    pkg-config
    cmake
    libwebp
    gettext
    python3
  ];

  buildInputs = [
    libwebp
    pidgin
    tdlib
    openssl
  ];

  cmakeFlags = [ "-DNoVoip=True" ]; # libtgvoip required

  env.NIX_CFLAGS_COMPILE = toString (
    lib.optionals (stdenv.hostPlatform.isDarwin && stdenv.hostPlatform.isAarch64) [ "-U__ARM_NEON__" ]
  );

  meta = {
    homepage = "https://github.com/adrighem/tdlib-purple";
    description = "libpurple Telegram plugin using tdlib";
    changelog = "https://github.com/adrighem/tdlib-purple/blob/v${finalAttrs.version}/CHANGELOG.md";
    license = lib.licenses.gpl2Plus;
    maintainers = with lib.maintainers; [ highghlow ];
    platforms = lib.platforms.unix;
  };
})
