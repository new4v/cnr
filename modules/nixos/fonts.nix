# NixOS module — system-wide CNR font installation.
#
# Requires the CNR overlay to be active so that the font packages are
# available in `pkgs`:
#   nixpkgs.overlays = [ inputs.cnr.overlays.fonts ];  # or .default
#
# Options:
#   cnr.fonts.enable           — install all CNR fonts
#   cnr.fonts.uthmanic-hafs    — install the UthmanicHafs font individually

{ config, lib, pkgs, ... }:

let
  cfg = config.cnr.fonts;
in
{
  options.cnr.fonts = {
    enable = lib.mkEnableOption "Install all CNR custom fonts system-wide";

    uthmanic-hafs = {
      enable = lib.mkEnableOption "KFGQPC HAFS Uthmanic Script font (Madinah Mushaf)";

      package = lib.mkOption {
        type        = lib.types.package;
        default     = pkgs.uthmanic-hafs-font;
        defaultText = lib.literalExpression "pkgs.uthmanic-hafs-font";
        description = "The uthmanic-hafs font package to install.";
      };
    };
  };

  config = lib.mkMerge [
    # Enable all fonts when the top-level toggle is set
    (lib.mkIf cfg.enable {
      cnr.fonts.uthmanic-hafs.enable = lib.mkDefault true;
    })

    # Install uthmanic-hafs when requested (directly or via `enable`)
    (lib.mkIf cfg.uthmanic-hafs.enable {
      fonts.packages = [ cfg.uthmanic-hafs.package ];
    })
  ];
}
