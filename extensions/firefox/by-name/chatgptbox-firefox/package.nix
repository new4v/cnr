# ChatGPTBox — Firefox extension build
# Integrates AI assistants (ChatGPT, Gemini, Claude, …) into any webpage.
# Upstream: https://github.com/aaaAlexanderaaa/chatGPTBox
#
# ── Hash update ─────────────────────────────────────────────────────────────
# 1. Source hash — run:
#      nix-prefetch-github aaaAlexanderaaa chatGPTBox --rev vVERSION
#    paste result into `src.hash`.
#
# 2. npm deps hash — run:
#      prefetch-npm-deps path/to/checked-out/package-lock.json
#    paste result into `npmDepsHash`.
# ────────────────────────────────────────────────────────────────────────────

{ lib
, buildNpmPackage
, fetchFromGitHub
, zip
}:

buildNpmPackage rec {
  pname   = "chatgptbox-firefox";
  version = "3.1.1";

  src = fetchFromGitHub {
    owner = "aaaAlexanderaaa";
    repo  = "chatGPTBox";
    rev   = "v${version}";
    hash  = "sha256-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=";
  };

  # SHA-256 of the npm dependency tree (package-lock.json).
  # See the Hash update section above.
  npmDepsHash = "sha256-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=";

  nativeBuildInputs = [ zip ];

  # The upstream build script (build.mjs) emits:
  #   build/firefox/   — unpacked extension ready to load
  #   build/chromium/  — not used here
  buildPhase = ''
    runHook preBuild
    npm run build
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    # Home Manager's programs.firefox.profiles.<n>.extensions expects a
    # package whose root contains the extension's manifest.json (unpacked)
    # OR a single *.xpi file.  We zip to XPI so the extension ID in the
    # manifest is preserved and Firefox auto-installs it correctly.
    mkdir -p "$out"
    (cd build/firefox && zip -r "$out/chatgptbox.xpi" .)

    runHook postInstall
  '';

  # Skip the default npm install step — buildNpmPackage handles deps via
  # the offline cache; the actual build is handled in buildPhase above.
  dontNpmInstall = true;

  meta = with lib; {
    description = "Integrates AI assistants into any webpage — Firefox extension";
    homepage    = "https://github.com/aaaAlexanderaaa/chatGPTBox";
    license     = licenses.mit;
    maintainers = [ ];
    # Extensions are architecture-independent; restrict to platforms where
    # Firefox is available.
    platforms   = platforms.linux ++ platforms.darwin;
  };
}
