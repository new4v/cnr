{
  description = "Custom Nix Resources (CNR) — external packages, fonts, browser extensions, and NixOS/HM modules";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      # Supported platforms
      systems = [ "x86_64-linux" "aarch64-linux" "x86_64-darwin" "aarch64-darwin" ];
      eachSystem = nixpkgs.lib.genAttrs systems;

      # nixpkgs instance per system with unfree allowed for third-party assets
      pkgsFor = system: import nixpkgs {
        inherit system;
        config.allowUnfree = true;
      };

      # CNR library helpers (path-based, no extra inputs needed)
      cnrLib = import ./lib { lib = nixpkgs.lib; };
    in
    {
      # ─── Packages ──────────────────────────────────────────────────────────
      # All categories exposed in one flat namespace per system.
      # Access from a consuming flake: inputs.cnr.packages.x86_64-linux.<name>
      packages = eachSystem (system:
        let pkgs = pkgsFor system;
        in
          (import ./pkgs        { inherit pkgs; })  # custom packages
          // (import ./fonts     { inherit pkgs; })  # custom fonts
          // (import ./extensions { inherit pkgs; }) # browser extensions
          # future: // (import ./themes    { inherit pkgs; })
          # future: // (import ./gnome-extensions { inherit pkgs; })
          # future: // (import ./wallpapers { inherit pkgs; })
      );

      # ─── Overlays ──────────────────────────────────────────────────────────
      # Apply via:  nixpkgs.overlays = [ inputs.cnr.overlays.default ];
      overlays = {
        # Everything in one overlay (recommended entry point)
        default = import ./overlays;

        # Granular overlays — apply only what you need
        pkgs       = final: _: import ./pkgs        { pkgs = final; };
        fonts      = final: _: import ./fonts       { pkgs = final; };
        extensions = final: _: import ./extensions  { pkgs = final; };
        # future: themes     = final: _: import ./themes      { pkgs = final; };
        # future: gnome-ext  = final: _: import ./gnome-extensions { pkgs = final; };
      };

      # ─── NixOS Modules ─────────────────────────────────────────────────────
      # Use via:  imports = [ inputs.cnr.nixosModules.default ];
      nixosModules = {
        # Convenience: imports all NixOS modules at once
        default = import ./modules/nixos;

        # Individual modules for selective opt-in
        fonts             = import ./modules/nixos/fonts.nix;
        browserExtensions = import ./modules/nixos/browser-extensions.nix;
        projectNomad      = import ./modules/nixos/project-nomad.nix;
        # future: gnomeExtensions = import ./modules/nixos/gnome-extensions.nix;
      };

      # ─── Home Manager Modules ──────────────────────────────────────────────
      # Use via:  imports = [ inputs.cnr.homeManagerModules.default ];
      homeManagerModules = {
        default = import ./modules/home-manager;

        fonts             = import ./modules/home-manager/fonts.nix;
        browserExtensions = import ./modules/home-manager/browser-extensions.nix;
      };

      # ─── Library ───────────────────────────────────────────────────────────
      # Utility functions re-exported for consuming flakes
      lib = cnrLib;
    };
}
