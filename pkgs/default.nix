# Custom packages not available in nixpkgs or NUR.
# Each package lives in ./by-name/<name>/package.nix.
# Adding a new package: create by-name/<name>/package.nix — it is picked up automatically.
{ pkgs }:

let cnrLib = import ../lib { inherit (pkgs) lib; };
in cnrLib.callPackagesByName pkgs ./by-name
