#!/bin/bash
# Docker/Podman entrypoint: bootstrap config files into the mounted volume, then run rawclaw.
set -e

RAWCLAW_HOME="${RAWCLAW_HOME:-/opt/data}"
INSTALL_DIR="/opt/rawclaw"

# --- Privilege dropping via gosu ---
# When started as root (the default for Docker, or fakeroot in rootless Podman),
# optionally remap the rawclaw user/group to match host-side ownership, fix volume
# permissions, then re-exec as rawclaw.
if [ "$(id -u)" = "0" ]; then
    if [ -n "$RAWCLAW_UID" ] && [ "$RAWCLAW_UID" != "$(id -u rawclaw)" ]; then
        echo "Changing rawclaw UID to $RAWCLAW_UID"
        usermod -u "$RAWCLAW_UID" rawclaw
    fi

    if [ -n "$RAWCLAW_GID" ] && [ "$RAWCLAW_GID" != "$(id -g rawclaw)" ]; then
        echo "Changing rawclaw GID to $RAWCLAW_GID"
        # -o allows non-unique GID (e.g. macOS GID 20 "staff" may already exist
        # as "dialout" in the Debian-based container image)
        groupmod -o -g "$RAWCLAW_GID" rawclaw 2>/dev/null || true
    fi

    actual_rawclaw_uid=$(id -u rawclaw)
    if [ "$(stat -c %u "$RAWCLAW_HOME" 2>/dev/null)" != "$actual_rawclaw_uid" ]; then
        echo "$RAWCLAW_HOME is not owned by $actual_rawclaw_uid, fixing"
        # In rootless Podman the container's "root" is mapped to an unprivileged
        # host UID — chown will fail.  That's fine: the volume is already owned
        # by the mapped user on the host side.
        chown -R rawclaw:rawclaw "$RAWCLAW_HOME" 2>/dev/null || \
            echo "Warning: chown failed (rootless container?) — continuing anyway"
    fi

    echo "Dropping root privileges"
    exec gosu rawclaw "$0" "$@"
fi

# --- Running as rawclaw from here ---
source "${INSTALL_DIR}/.venv/bin/activate"

# Create essential directory structure.  Cache and platform directories
# (cache/images, cache/audio, platforms/whatsapp, etc.) are created on
# demand by the application — don't pre-create them here so new installs
# get the consolidated layout from get_rawclaw_dir().
# The "home/" subdirectory is a per-profile HOME for subprocesses (git,
# ssh, gh, npm …).  Without it those tools write to /root which is
# ephemeral and shared across profiles.  See issue #4426.
mkdir -p "$RAWCLAW_HOME"/{cron,sessions,logs,hooks,memories,skills,skins,plans,workspace,home}

# .env
if [ ! -f "$RAWCLAW_HOME/.env" ]; then
    cp "$INSTALL_DIR/.env.example" "$RAWCLAW_HOME/.env"
fi

# config.yaml
if [ ! -f "$RAWCLAW_HOME/config.yaml" ]; then
    cp "$INSTALL_DIR/cli-config.yaml.example" "$RAWCLAW_HOME/config.yaml"
fi

# SOUL.md
if [ ! -f "$RAWCLAW_HOME/SOUL.md" ]; then
    cp "$INSTALL_DIR/docker/SOUL.md" "$RAWCLAW_HOME/SOUL.md"
fi

# Sync bundled skills (manifest-based so user edits are preserved)
if [ -d "$INSTALL_DIR/skills" ]; then
    python3 "$INSTALL_DIR/tools/skills_sync.py"
fi

# Final exec: two supported invocation patterns.
#
#   docker run <image>                 -> exec `rawclaw` with no args (legacy default)
#   docker run <image> chat -q "..."   -> exec `rawclaw chat -q "..."` (legacy wrap)
#   docker run <image> sleep infinity  -> exec `sleep infinity` directly
#   docker run <image> bash            -> exec `bash` directly
#
# If the first positional arg resolves to an executable on PATH, we assume the
# caller wants to run it directly (needed by the launcher which runs long-lived
# `sleep infinity` sandbox containers — see tools/environments/docker.py).
# Otherwise we treat the args as a rawclaw subcommand and wrap with `rawclaw`,
# preserving the documented `docker run <image> <subcommand>` behavior.
if [ $# -gt 0 ] && command -v "$1" >/dev/null 2>&1; then
    exec "$@"
fi
exec rawclaw "$@"
