# ChatGPTBox — Chromium/Chrome extension build
# Integrates AI assistants (ChatGPT, Gemini, Claude, …) into any webpage.
# Upstream: https://github.com/aaaAlexanderaaa/chatGPTBox
#
# The built extension directory is installed to:
#   $out/share/chromium/extensions/chatgptbox/
#
# To load it in Chromium/Brave/Edge via NixOS policy see:
#   modules/nixos/browser-extensions.nix
#
# ── Hash update ─────────────────────────────────────────────────────────────
# Same as the Firefox variant — see that package for instructions.
# ────────────────────────────────────────────────────────────────────────────

{ lib
, buildNpmPackage
, fetchFromGitHub
}:

buildNpmPackage rec {
  pname   = "chatgptbox-chromium";
  version = "3.1.1";

  src = fetchFromGitHub {
    owner = "aaaAlexanderaaa";
    repo  = "chatGPTBox";
    rev   = "v${version}";
    hash  = "sha256-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=";
  };

  npmDepsHash = "sha256-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=";

  buildPhase = ''
    runHook preBuild
    npm run build
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    # Install the unpacked Chromium extension.
    # Chromium can load extensions from a directory via managed-storage policy
    # (see modules/nixos/browser-extensions.nix).
    install -d "$out/share/chromium/extensions"
    cp -r build/chromium "$out/share/chromium/extensions/chatgptbox"

    runHook postInstall
  '';

  dontNpmInstall = true;

  meta = with lib; {
    description = "Integrates AI assistants into any webpage — Chromium extension";
    homepage    = "https://github.com/aaaAlexanderaaa/chatGPTBox";
    license     = licenses.mit;
    maintainers = [ ];
    platforms   = platforms.linux ++ platforms.darwin;
  };
}
