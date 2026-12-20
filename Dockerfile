# OpenCode web dashboard for DockHosting.
# Base = official OpenCode image (verified from the registry:
# Alpine, Entrypoint ["opencode"], binary at /usr/local/bin/opencode).
#
# First-deploy hardening:
# - No `apk add` step: the build is a single public-image pull, nothing
#   that can fail midway.
# - Fixed port 4096 (never $PORT): DockHosting may inject PORT=3000 for
#   Docker apps while routing to EXPOSE — a fixed port + EXPOSE + an
#   explicit Settings → Port = 4096 can never mismatch (no 502).
# - Direct exec-form ENTRYPOINT, no shell in between.
FROM ghcr.io/anomalyco/opencode:2.6.6

WORKDIR /workspace
COPY . /workspace

EXPOSE 4096

# Password: read from OPENCODE_PASSWORD env (DockHosting → Variables).
# Never bake secrets into the image or git.
ENTRYPOINT ["opencode", "serve", "--hostname", "0.0.0.0", "--port", "4096"]
