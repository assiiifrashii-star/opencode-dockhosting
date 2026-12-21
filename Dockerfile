# OpenCode web dashboard — works on BOTH DockHosting and Hostless.
# Base = official OpenCode image (Alpine, binary /usr/local/bin/opencode).
#
# Hostless (docs.hostless.cloud/app/overview):
# - Build system "docker" builds this Dockerfile (see hostless.yaml).
# - App must listen on 0.0.0.0:$PORT — hostless.yaml sets
#   start_command with $PORT; the CMD below is the same fallback.
# - Root filesystem is read-only; /root accepts writes, so the
#   workspace and OpenCode data live under /root (HOME=/root).
#
# DockHosting:
# - Routes to EXPOSE / Settings → Port. Keep EXPOSE 4096 here and set
#   Variables PORT=4096 + Settings → Port = 4096 (see README).
#
# EthioDeploy (docs.ethiodeploy.com/docs/deploys):
# - Builder = Dockerfile (Settings → Build & Deploy), Start Command
#   empty so CMD below runs. PORT env is 3000 there, so the app
#   listens on 3000 regardless of EXPOSE. Free plan: 256MB, sleeps
#   after 30 min idle, health check is GET / (2xx/3xx).
FROM ghcr.io/anomalyco/opencode:2.6.6

WORKDIR /root/workspace
COPY . /root/workspace

EXPOSE 4096

# Belmo routes traffic to the EXPOSE port and uses HEALTHCHECK for
# liveness (belmo.io/deploy/docker). The web UI root answers 200
# without auth (the login prompt is client-side), so wget works.
# Chronlink: Import from GitHub, set Container Port = 4096 in the
# wizard (matches EXPOSE below). Env vars sync on next deploy/restart.
# Persistent always-on containers with native WebSocket/SSE support.
HEALTHCHECK --interval=10s --timeout=5s --start-period=20s --retries=6 \
  CMD wget -q -O /dev/null http://127.0.0.1:${PORT:-4096}/ || exit 1

# Clear the base image ENTRYPOINT ["opencode"] so platform start
# commands (Hostless start_command / DockHosting CMD) run cleanly.
ENTRYPOINT []

# Listen on $PORT (Railway/Hostless/EthioDeploy assign it; DockHosting/
# Belmo route to EXPOSE 4096, which is also the fallback when PORT is unset).
CMD ["/bin/sh", "-c", "echo \"PORT=$PORT\"; exec opencode serve --hostname 0.0.0.0 --port ${PORT:-4096}"]

# Password: read from OPENCODE_PASSWORD env
# (DockHosting → Variables / Hostless → Environment). Never commit secrets.
