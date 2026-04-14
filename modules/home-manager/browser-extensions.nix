# Home Manager module — per-user browser extension configuration.
#
# Adds CNR extensions to Firefox profiles managed by Home Manager and
# configures Chromium with the extension loaded from the Nix store.
#
# Requires the CNR overlay:
#   nixpkgs.overlays = [ inputs.cnr.overlays.extensions ];  # or .default
#
# Firefox prerequisite: programs.firefox.enable = true; must be set elsewhere.
# Chromium prerequisite: programs.chromium.enable = true; must be set.

{ config, lib, pkgs, ... }:

let
  cfg = config.cnr.browserExtensions;
in
{
  options.cnr.browserExtensions = {

    chatgptbox = {
      firefox = {
        enable = lib.mkEnableOption "ChatGPTBox Firefox extension (per-user profile)";

        profile = lib.mkOption {
          type        = lib.types.str;
          default     = "default";
          description = ''
            Name of the Firefox profile (as declared under
            programs.firefox.profiles) to install the extension into.
          '';
        };

        package = lib.mkOption {
          type        = lib.types.package;
          default     = pkgs.chatgptbox-firefox;
          defaultText = lib.literalExpression "pkgs.chatgptbox-firefox";
          description = "The ChatGPTBox Firefox extension package.";
        };
      };

      chromium = {
        enable = lib.mkEnableOption "ChatGPTBox Chromium extension (per-user)";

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
      programs.firefox.profiles.${cfg.chatgptbox.firefox.profile}.extensions.packages =
        [ cfg.chatgptbox.firefox.package ];
    })

    # ── Chromium ─────────────────────────────────────────────────────────────
    # Home Manager's programs.chromium.extensions only supports Chrome Web
    # Store IDs.  For our local build we write a user-level managed-policy
    # JSON instead, which Chromium picks up automatically.
    (lib.mkIf cfg.chatgptbox.chromium.enable {
      xdg.configFile."chromium/policies/managed/cnr-extensions.json".text =
        builtins.toJSON {
          ExtensionInstallForcelist = [
            "chatgptbox@extension;file://${cfg.chatgptbox.chromium.package}/share/chromium/extensions/chatgptbox/update.xml"
          ];
          ExtensionInstallAllowlist = [ "chatgptbox@extension" ];
        };
    })

  ];
}
