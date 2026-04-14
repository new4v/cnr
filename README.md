# CNR — Custom Nix Resources

External flake for the NixOS config that provides assets not available in
[nixpkgs](https://github.com/NixOS/nixpkgs) or [NUR](https://github.com/nix-community/NUR):

| Category | What lives here |
|---|---|
| **Packages** | Software not packaged upstream |
| **Fonts** | Custom/proprietary typefaces |
| **Browser extensions** | Firefox & Chromium extensions (built from source) |
| **GNOME extensions** | *(planned)* Shell extensions not in nixpkgs |
| **Themes** | *(planned)* GTK / cursor / icon themes |
| **Wallpapers** | *(planned)* Curated wallpaper packages |
| **Overlays** | *(planned)* Nixpkgs patches for modified packages |
| **Templates** | *(planned)* `flake templates` for new projects |
| **NixOS modules** | System-level declarative configuration |
| **Home Manager modules** | Per-user declarative configuration |

---

## Flake outputs

```
packages.<system>.*          — all packages (pkgs + fonts + extensions merged)
overlays.default             — everything in one nixpkgs overlay
overlays.{pkgs,fonts,extensions}  — granular overlays
nixosModules.default         — all NixOS modules
nixosModules.{fonts,browserExtensions,projectNomad}
homeManagerModules.default   — all Home Manager modules
homeManagerModules.{fonts,browserExtensions}
lib                          — shared helper functions
```

---

## Quick start

```nix
# flake.nix (your NixOS config)
inputs.cnr.url = "github:new4v/cnr";

nixosConfigurations.hostname = nixpkgs.lib.nixosSystem {
  modules = [
    inputs.cnr.nixosModules.default
    {
      nixpkgs.overlays = [ inputs.cnr.overlays.default ];

      # Fonts
      cnr.fonts.enable = true;

      # Browser extensions (system-wide policy)
      cnr.browserExtensions.chatgptbox.firefox.enable  = true;
      cnr.browserExtensions.chatgptbox.chromium.enable = true;

      # Project N.O.M.A.D. service
      services.project-nomad.enable      = true;
      services.project-nomad.openFirewall = true;
    }
  ];
};
```

For **Home Manager** (per-user):

```nix
imports = [ inputs.cnr.homeManagerModules.default ];

nixpkgs.overlays = [ inputs.cnr.overlays.default ];

cnr.fonts.enable = true;
cnr.browserExtensions.chatgptbox.firefox.enable = true;
cnr.browserExtensions.chatgptbox.firefox.profile = "personal";
```

---

## Contents

### Packages

| Name | Version | Description |
|---|---|---|
| `project-nomad` | 1.31.0 | Offline-first knowledge server (Ollama, Wikipedia, maps, AI chat) |

### Fonts

| Name | Version | Description |
|---|---|---|
| `uthmanic-hafs-font` | V22 | KFGQPC HAFS Uthmanic Script — Madinah Mushaf Quranic typeface |

### Browser extensions

| Name | Browser | Description |
|---|---|---|
| `chatgptbox-firefox` | Firefox | AI assistant integration for any webpage |
| `chatgptbox-chromium` | Chromium/Chrome | AI assistant integration for any webpage |

---

## Adding a new package / font / extension

1. Create `<category>/by-name/<name>/package.nix`
2. That's it — auto-discovery picks it up via `lib.callPackagesByName`

For extensions, choose the correct browser subdirectory:
```
extensions/firefox/by-name/<name>/package.nix
extensions/chromium/by-name/<name>/package.nix
```

---

## Hash placeholders

All `hash` and `npmDepsHash` fields currently contain:

```
sha256-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=
```

Run `nix build` — Nix will fail and print the correct hash.  Paste it in.

Or use these helpers upfront:

```bash
# Source hash (fetchFromGitHub)
nix-prefetch-github <owner> <repo> --rev <ref>

# npm dependency hash (buildNpmPackage)
prefetch-npm-deps path/to/package-lock.json

# Generic URL hash (fetchurl)
nix-prefetch-url <url>
```
