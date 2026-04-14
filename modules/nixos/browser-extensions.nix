# NixOS module — system-wide browser extension policy.
#
# This module configures managed browser policies so that custom extensions
# are automatically loaded without requiring developer-mode or manual steps.
#
# Firefox:  extensions are loaded via a policies.json file.
# Chromium: extensions are force-installed via ExtensionInstallForcelist policy.
#
# NOTE: For per-user Firefox profile management prefer the Home Manager module:
#   inputs.cnr.homeManagerModules.browserExtensions
#
# Requires the CNR overlay:
#   nixpkgs.overlays = [ inputs.cnr.overlays.extensions ];

{ config, lib, pkgs, ... }:

let
  cfg = config.cnr.browserExtensions;
in
{
  options.cnr.browserExtensions = {

    chatgptbox = {
      firefox = {
        enable = lib.mkEnableOption "ChatGPTBox extension in Firefox (system-wide policy)";
        package = lib.mkOption {
          type        = lib.types.package;
          default     = pkgs.chatgptbox-firefox;
          defaultText = lib.literalExpression "pkgs.chatgptbox-firefox";
          description = "The ChatGPTBox Firefox extension package.";
        };
      };

      chromium = {
        enable = lib.mkEnableOption "ChatGPTBox extension in Chromium/Chrome (system-wide policy)";
        package = lib.mkOption {
          type        = lib.types.package;
          default     = pkgs.chatgptbox-chromium;
          defaultText = lib.literalExpression "pkgs.chatgptbox-chromium";
          description = "The ChatGPTBox Chromium extension package.";
        };
      };
    };

  };

  config = lib.mkMerge [

    # ── Firefox ──────────────────────────────────────────────────────────────
    (lib.mkIf cfg.chatgptbox.firefox.enable {
      # Install Firefox with the managed policy pointing to our XPI.
      # The XPI file produced by the package is an unpacked-from-zip archive;
      # Firefox reads it directly when referenced in policies.json.
      programs.firefox = {
        enable = lib.mkDefault true;
        policies = {
          ExtensionSettings = {
            # Scope "default_allowed" lets the extension auto-install.
            "chatgptbox@extension" = {
              installation_mode = "force_installed";
              install_url       = "file://${cfg.chatgptbox.firefox.package}/chatgptbox.xpi";
            };
          };
        };
      };
    })

    # ── Chromium ─────────────────────────────────────────────────────────────
    (lib.mkIf cfg.chatgptbox.chromium.enable {
      # Write a managed-policy JSON that tells Chromium to load the unpacked
      # extension from the Nix store.  The ExtensionInstallForcelist key
      # expects "ID;update_url" pairs; for local/unpacked extensions we use
      # a file:// update URL pointing to an update manifest we generate.
      #
      # Alternatively, if you know the Chrome Web Store ID, replace with:
      #   programs.chromium.extensions = [ { id = "<store-id>"; } ];
      environment.etc."chromium/policies/managed/cnr-extensions.json".text =
        builtins.toJSON {
          ExtensionInstallForcelist = [
            # Format: "extension_id;update_url"
            # For a sideloaded extension the update URL points to a CRX
            # update manifest.  Adjust to your signing/hosting setup.
            "chatgptbox@extension;file://${cfg.chatgptbox.chromium.package}/share/chromium/extensions/chatgptbox/update.xml"
          ];
          ExtensionInstallAllowlist = [
            "chatgptbox@extension"
          ];
        };
    })

  ];
}
