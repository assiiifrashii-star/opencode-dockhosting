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

# Chronlink: Import from GitHub, set Container Port = 4096 in the
# wizard (matches EXPOSE above). Env vars sync on next deploy/restart.
# Persistent always-on containers with native WebSocket/SSE support.
# No HEALTHCHECK here: platforms probe the port themselves, and a
# wget-based directive can break compose-generated healthchecks.
ENTRYPOINT ["opencode"]

# Listen on $PORT when the platform provides it (Render/Railway/
# Hostless/EthioDeploy assign it; Chronlink compose overrides CMD).
# Fall back to EXPOSE 4096 (DockHosting-style routing).
CMD ["/bin/sh", "-c", "echo \"PORT=$PORT\"; exec opencode serve --hostname 0.0.0.0 --port ${PORT:-4096}"]

# Password: read from OPENCODE_PASSWORD env
# (DockHosting → Variables / Hostless → Environment). Never commit secrets.
