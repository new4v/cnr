# CNR NixOS modules — single import entry point.
# Usage in your NixOS flake:
#
#   inputs.cnr.url = "github:new4v/cnr";
#
#   nixosConfigurations.hostname = nixpkgs.lib.nixosSystem {
#     modules = [
#       inputs.cnr.nixosModules.default   # ← imports all CNR NixOS modules
#       {
#         nixpkgs.overlays = [ inputs.cnr.overlays.default ];
#         cnr.fonts.enable = true;
#         cnr.browserExtensions.chatgptbox.firefox.enable = true;
#         services.project-nomad.enable = true;
#       }
#     ];
#   };

{ ... }:
{
  imports = [
    ./fonts.nix
    ./browser-extensions.nix
    ./project-nomad.nix
  ];
}
