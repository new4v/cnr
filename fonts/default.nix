# Custom fonts not available in nixpkgs.
# Each font lives in ./by-name/<name>/package.nix.
# Adding a new font: create by-name/<name>/package.nix — it is picked up automatically.
{ pkgs }:

let cnrLib = import ../lib { inherit (pkgs) lib; };
in cnrLib.callPackagesByName pkgs ./by-name
