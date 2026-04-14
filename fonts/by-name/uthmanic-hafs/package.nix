# KFGQPC HAFS Uthmanic Script font (UthmanicHafs V22)
# Produced by the King Fahd Glorious Qur'an Printing Complex (KFGQPC).
# Matches the official Madinah Mushaf layout with full Uthmani diacritics.
# Source: https://qul.tarteel.ai/resources/font/245
#
# ── Hash update ─────────────────────────────────────────────────────────────
# Run:  nix-prefetch-url https://static-cdn.tarteel.ai/qul/fonts/UthmanicHafs_V22.ttf
# Paste the resulting sha256 into `hash` below.
# ────────────────────────────────────────────────────────────────────────────

{ lib
, stdenvNoCC
, fetchurl
}:

stdenvNoCC.mkDerivation {
  pname   = "uthmanic-hafs-font";
  version = "22";

  src = fetchurl {
    url  = "https://static-cdn.tarteel.ai/qul/fonts/UthmanicHafs_V22.ttf";
    hash = "sha256-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=";
    # ^ Placeholder — nix build will print the correct hash on first run.
  };

  dontUnpack = true;
  dontBuild  = true;
  dontFixup  = true;

  installPhase = ''
    runHook preInstall
    install -Dm644 "$src" \
      "$out/share/fonts/truetype/UthmanicHafs_V22.ttf"
    runHook postInstall
  '';

  meta = with lib; {
    description  = "KFGQPC HAFS Uthmanic Script font for Quranic text (Madinah Mushaf)";
    longDescription = ''
      The official King Fahd Glorious Qur'an Printing Complex (KFGQPC) typeface
      for the Hafs narration of the Uthmanic script.  It supports the full range
      of Uthmani orthography including all tashkeel and diacritical marks, and
      matches the Madinah Mushaf page layout exactly.
    '';
    homepage     = "https://qul.tarteel.ai/resources/font/245";
    # The font is distributed freely for non-commercial Quranic use.
    # Verify the exact licence terms at the URL above before redistribution.
    license      = licenses.unfreeRedistributable;
    maintainers  = [ ];
    platforms    = platforms.all;
  };
}
