{ config, lib, pkgs, ... }:

{
  # Explicitly set the OCI container backend to Docker
  virtualisation.oci-containers.backend = "docker";

  # Traefik Reverse Proxy
  #
  # Traefik uses the file provider only. It does not read the Docker API and
  # therefore does not need access to /var/run/docker.sock or a socket proxy.
  # Routes are declared in traefik/dynamic/routes.yaml.
  #
  # It shares the host network namespace so it can reach services published on
  # host loopback (hydr4-agent, hydr4-gateway, mihomo). Entrypoints bind
  # explicitly to 127.0.0.1, never 0.0.0.0, to keep ingress loopback-only.
  virtualisation.oci-containers.containers.traefik = {
    image = "traefik:v3.7";
    cmd = [
      "--api.insecure=true"
      "--entrypoints.web.address=127.0.0.1:80"
      "--entrypoints.traefik.address=127.0.0.1:8080"
      "--log.level=INFO"
      # File provider: static routes for hydr4 and mihomo
      "--providers.file.directory=/etc/traefik/dynamic"
      "--providers.file.watch=true"
    ];
    extraOptions = [
      "--network=host"
      "--security-opt=no-new-privileges:true"
    ];
    # Монтируем папку с нашими yaml-файлами
    volumes = [
      "/home/nixos/l3rn4-nix/traefik/dynamic:/etc/traefik/dynamic:ro"
    ];
  };
}

