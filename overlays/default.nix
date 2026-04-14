# CNR default overlay — exposes every CNR package directly in the pkgs namespace.
#
# Apply in your flake:
#   nixpkgs.overlays = [ inputs.cnr.overlays.default ];
#
# After applying you can reference CNR packages like any nixpkgs package:
#   pkgs.uthmanic-hafs-font
#   pkgs.chatgptbox-firefox
#   pkgs.chatgptbox-chromium
#   pkgs.project-nomad

final: _prev:
  # Merge all CNR categories into the top-level pkgs namespace.
  # Each category's default.nix returns an attrset keyed by package name.
  (import ../pkgs        { pkgs = final; })
  // (import ../fonts     { pkgs = final; })
  // (import ../extensions { pkgs = final; })
  # future: // (import ../themes          { pkgs = final; })
  # future: // (import ../gnome-extensions { pkgs = final; })
  # future: // (import ../wallpapers       { pkgs = final; })
