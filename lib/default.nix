# CNR library — utility functions shared across all categories.
# Import: import ./lib { lib = pkgs.lib; }
{ lib }:

{
  # ---------------------------------------------------------------------------
  # callPackagesByName
  #
  # Auto-discovers every sub-directory inside `dir` that contains a
  # `package.nix` file, and calls it via `pkgs.callPackage`.
  #
  # This mirrors the nixpkgs `pkgs/by-name` convention:
  #   dir/
  #     foo/package.nix   → pkgs.foo
  #     bar/package.nix   → pkgs.bar
  #
  # Usage:
  #   (callPackagesByName pkgs ./pkgs/by-name)
  #   # => { foo = <drv>; bar = <drv>; }
  # ---------------------------------------------------------------------------
  callPackagesByName = pkgs: dir:
    lib.mapAttrs
      (name: _: pkgs.callPackage (dir + "/${name}/package.nix") { })
      (lib.filterAttrs (_: type: type == "directory") (builtins.readDir dir));

  # ---------------------------------------------------------------------------
  # callPackagesByNameWith
  #
  # Like callPackagesByName but forwards extra arguments to every callPackage.
  # Useful when all packages in a directory share a common argument
  # (e.g. a browser version, or a custom stdenv).
  #
  # Usage:
  #   callPackagesByNameWith pkgs ./extensions/firefox/by-name { browser = firefox; }
  # ---------------------------------------------------------------------------
  callPackagesByNameWith = pkgs: dir: extraArgs:
    lib.mapAttrs
      (name: _: pkgs.callPackage (dir + "/${name}/package.nix") extraArgs)
      (lib.filterAttrs (_: type: type == "directory") (builtins.readDir dir));
}
