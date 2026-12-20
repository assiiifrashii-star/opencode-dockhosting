# OpenCode web dashboard — Hostless edition (branch: hostless).
# The `main` branch keeps the DockHosting variant (fixed port 4096).
#
# Hostless contract (https://docs.hostless.cloud/app/overview):
# - Build system "docker" builds this Dockerfile.
# - The app must listen on 0.0.0.0:$PORT — Hostless assigns PORT, a fixed
#   port fails the health check. hostless.yaml sets the start command,
#   and the CMD below is an equivalent fallback.
# - The root filesystem is read-only; /root (2 GiB) and /tmp (500 MiB)
#   accept writes and are cleared on restart. The base image runs as
#   root with HOME=/root, so OpenCode data/config and the workspace
#   under /root stay writable.
FROM ghcr.io/anomalyco/opencode:2.6.6

WORKDIR /root/workspace
COPY . /root/workspace

# Clear the base image ENTRYPOINT ["opencode"] so Hostless's
# start_command from hostless.yaml runs cleanly (no double "opencode").
ENTRYPOINT []

# Fallback if no start_command is configured: same command, $PORT-aware.
CMD ["/bin/sh", "-c", "exec opencode serve --hostname 0.0.0.0 --port ${PORT:-4096}"]

# Password: read from OPENCODE_PASSWORD env
# (Hostless dashboard → app → Environment). Never bake secrets into git.
