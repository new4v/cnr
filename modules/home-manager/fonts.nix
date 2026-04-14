# Home Manager module — user-level CNR font installation.
#
# Installs fonts into the user's font directory (~/.local/share/fonts) without
# requiring system-level changes.  Complements the NixOS module for cases where
# only a subset of users need a particular font.
#
# Requires the CNR overlay:
#   nixpkgs.overlays = [ inputs.cnr.overlays.fonts ];  # or .default

{ config, lib, pkgs, ... }:

let
  cfg = config.cnr.fonts;
in
{
  options.cnr.fonts = {
    enable = lib.mkEnableOption "Install all CNR custom fonts for this user";

    uthmanic-hafs = {
      enable = lib.mkEnableOption "KFGQPC HAFS Uthmanic Script font";

      package = lib.mkOption {
        type        = lib.types.package;
        default     = pkgs.uthmanic-hafs-font;
        defaultText = lib.literalExpression "pkgs.uthmanic-hafs-font";
        description = "The uthmanic-hafs font package.";
      };
    };
  };

  config = lib.mkMerge [
    (lib.mkIf cfg.enable {
      cnr.fonts.uthmanic-hafs.enable = lib.mkDefault true;
    })

    (lib.mkIf cfg.uthmanic-hafs.enable {
      home.packages = [ cfg.uthmanic-hafs.package ];
    })
  ];
}
