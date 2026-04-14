# Browser extensions — Firefox and Chromium variants exposed in one namespace.
# Firefox packages:  chatgptbox-firefox
# Chromium packages: chatgptbox-chromium
#
# Package names follow the pattern: <extension-name>-<browser>
{ pkgs }:

let
  cnrLib   = import ../lib { inherit (pkgs) lib; };
  firefox  = cnrLib.callPackagesByNameWith pkgs ./firefox/by-name  { };
  chromium = cnrLib.callPackagesByNameWith pkgs ./chromium/by-name { };
in
  # Merge both sets; names must not collide (enforced by the -<browser> suffix).
  firefox // chromium
