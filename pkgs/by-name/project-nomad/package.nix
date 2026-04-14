# Project N.O.M.A.D. — offline-first knowledge and education server.
# https://github.com/Crosstalk-Solutions/project-nomad
#
# This package fetches the upstream Docker Compose configuration and creates a
# `project-nomad` wrapper script that delegates to `docker compose`.
# For declarative NixOS service management use the companion module:
#   inputs.cnr.nixosModules.projectNomad
#
# ── Hash update ─────────────────────────────────────────────────────────────
# After bumping `version`, run:
#   nix-prefetch-github Crosstalk-Solutions project-nomad --rev vVERSION
# and paste the resulting sha256 into `hash`.
# ────────────────────────────────────────────────────────────────────────────

{ lib
, stdenvNoCC
, fetchFromGitHub
, makeWrapper
, docker-compose
}:

stdenvNoCC.mkDerivation rec {
  pname = "project-nomad";
  version = "1.31.0";

  src = fetchFromGitHub {
    owner = "Crosstalk-Solutions";
    repo  = "project-nomad";
    rev   = "v${version}";
    hash  = "sha256-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=";
    # ^ Placeholder — nix build will print the correct hash on first run.
  };

  nativeBuildInputs = [ makeWrapper ];

  dontBuild   = true;
  dontFixup   = true;

  installPhase = ''
    runHook preInstall

    # Install the Compose configuration and any supporting assets
    install -Dm644 docker-compose.yml \
      "$out/share/project-nomad/docker-compose.yml"

    # Copy optional supporting files when present
    for f in .env.example README.md; do
      [ -f "$f" ] && install -Dm644 "$f" "$out/share/project-nomad/$f"
    done

    # Wrapper: `project-nomad up`, `project-nomad down`, etc. all work as
    # drop-in aliases for `docker compose -f <path> …`
    mkdir -p "$out/bin"
    makeWrapper "${docker-compose}/bin/docker-compose" "$out/bin/project-nomad" \
      --add-flags "-f $out/share/project-nomad/docker-compose.yml"

    runHook postInstall
  '';

  meta = with lib; {
    description = "Offline-first knowledge and education server with local AI, Wikipedia, maps and more";
    longDescription = ''
      Project N.O.M.A.D. bundles Ollama (AI), Qdrant (vector DB), Kiwix (offline Wikipedia),
      Kolibri (education), ProtoMaps, CyberChef and FlatNotes into a single Docker Compose
      stack designed to run without internet access.
    '';
    homepage    = "https://github.com/Crosstalk-Solutions/project-nomad";
    license     = licenses.mit; # verify against upstream LICENSE file
    maintainers = [ ];
    platforms   = platforms.linux;
    mainProgram = "project-nomad";
  };
}
