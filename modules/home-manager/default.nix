# CNR Home Manager modules — single import entry point.
# Usage in your Home Manager flake:
#
#   inputs.cnr.url = "github:new4v/cnr";
#
#   homeConfigurations.user = home-manager.lib.homeManagerConfiguration {
#     modules = [
#       inputs.cnr.homeManagerModules.default
#       {
#         nixpkgs.overlays = [ inputs.cnr.overlays.default ];
#         cnr.fonts.enable = true;
#         cnr.browserExtensions.chatgptbox.firefox.enable = true;
#       }
#     ];
#   };

{ ... }:
{
  imports = [
    ./fonts.nix
    ./browser-extensions.nix
  ];
}
