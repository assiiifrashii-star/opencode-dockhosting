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
FROM ghcr.io/anomalyco/opencode:2.6.6

WORKDIR /root/workspace
COPY . /root/workspace

EXPOSE 4096

# Clear the base image ENTRYPOINT ["opencode"] so platform start
# commands (Hostless start_command / DockHosting CMD) run cleanly.
ENTRYPOINT []

# $PORT-aware start (Hostless assigns PORT; 4096 is the local fallback).
CMD ["/bin/sh", "-c", "echo \"PORT=$PORT\"; exec opencode serve --hostname 0.0.0.0 --port ${PORT:-4096}"]

# Password: read from OPENCODE_PASSWORD env
# (DockHosting → Variables / Hostless → Environment). Never commit secrets.
