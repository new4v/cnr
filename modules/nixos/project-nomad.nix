# NixOS module — Project N.O.M.A.D. service.
#
# Runs the full NOMAD stack (Ollama, Qdrant, Kiwix, Kolibri, ProtoMaps,
# CyberChef, FlatNotes + the TypeScript frontend) as OCI containers managed
# by NixOS's virtualisation.oci-containers subsystem.
#
# Requires either Docker or Podman (configured automatically below).
#
# Quick start:
#   services.project-nomad.enable = true;
#   # then visit http://localhost:8080

{ config, lib, pkgs, ... }:

let
  cfg  = config.services.project-nomad;
  name = "project-nomad";
in
{
  options.services.project-nomad = {

    enable = lib.mkEnableOption "Project N.O.M.A.D. offline knowledge server";

    version = lib.mkOption {
      type        = lib.types.str;
      default     = "1.31.0";
      description = "Docker image tag to pull for project-nomad.";
    };

    port = lib.mkOption {
      type        = lib.types.port;
      default     = 8080;
      description = "Host port to bind the NOMAD web interface on.";
    };

    dataDir = lib.mkOption {
      type        = lib.types.str;
      default     = "/var/lib/project-nomad";
      description = "Host directory used for persistent data volumes.";
    };

    openFirewall = lib.mkOption {
      type        = lib.types.bool;
      default     = false;
      description = "Open the NOMAD port in the NixOS firewall.";
    };

    # Advanced: override the full container image reference
    image = lib.mkOption {
      type        = lib.types.str;
      default     = "ghcr.io/crosstalk-solutions/project-nomad:v${cfg.version}";
      defaultText = lib.literalExpression
        ''"ghcr.io/crosstalk-solutions/project-nomad:v\${config.services.project-nomad.version}"'';
      description = ''
        OCI image reference for the project-nomad container.
        Override if you mirror the image locally or use a different registry.
        Verify the exact image name at:
          https://github.com/Crosstalk-Solutions/project-nomad/pkgs/container/project-nomad
      '';
    };

  };

  config = lib.mkIf cfg.enable {

    # ── Container backend ────────────────────────────────────────────────────
    # Use Docker by default; switch to Podman by setting:
    #   virtualisation.oci-containers.backend = "podman";
    virtualisation.docker.enable = lib.mkDefault true;

    # ── Persistent storage ───────────────────────────────────────────────────
    systemd.tmpfiles.rules = [
      "d ${cfg.dataDir}             0750 root docker -"
      "d ${cfg.dataDir}/data        0750 root docker -"
      "d ${cfg.dataDir}/ollama      0750 root docker -"
      "d ${cfg.dataDir}/qdrant      0750 root docker -"
      "d ${cfg.dataDir}/kiwix       0750 root docker -"
    ];

    # ── OCI containers ───────────────────────────────────────────────────────
    virtualisation.oci-containers.containers = {

      ${name} = {
        image   = cfg.image;
        autoStart = true;

        ports = [ "${toString cfg.port}:8080" ];

        volumes = [
          "${cfg.dataDir}/data:/app/data"
          "${cfg.dataDir}/ollama:/root/.ollama"
          "${cfg.dataDir}/qdrant:/qdrant/storage"
          "${cfg.dataDir}/kiwix:/data/library"
        ];

        environment = {
          # Expose host ports so NOMAD's internal services can be reached.
          # Adjust if you run the dependent services on non-default ports.
          OLLAMA_HOST = "http://host.docker.internal:11434";
        };

        # Allow the container to reach host-side Ollama if it is running
        # natively (e.g. via services.ollama.enable = true).
        extraOptions = [ "--add-host=host.docker.internal:host-gateway" ];
      };

    };

    # ── Firewall ─────────────────────────────────────────────────────────────
    networking.firewall.allowedTCPPorts = lib.mkIf cfg.openFirewall [ cfg.port ];

  };
}
