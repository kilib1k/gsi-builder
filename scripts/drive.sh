#!/usr/bin/env bash
set -Eeuo pipefail

# Optional Google Drive integration. RCLONE_CONFIG is provided as a GitHub
# Actions secret containing a complete rclone INI config with remote "gdrive".
if [[ -z "${RCLONE_CONFIG:-}" ]]; then
  echo "RCLONE_CONFIG is not set; skipping Google Drive sync."
  exit 0
fi

mkdir -p "$HOME/.config/rclone"
umask 077
printf '%s\n' "$RCLONE_CONFIG" > "$HOME/.config/rclone/rclone.conf"
chmod 600 "$HOME/.config/rclone/rclone.conf"

if ! command -v rclone >/dev/null 2>&1; then
  curl -fsSL https://rclone.org/install.sh | sudo bash
fi

REMOTE_ROOT="${GDRIVE_REMOTE_ROOT:-gdrive:gsi-builder}"
MODE="${1:-push-artifacts}"
case "$MODE" in
  pull-cache)
    mkdir -p "$WORK_DIR/.repo"
    rclone copy "$REMOTE_ROOT/cache/" "$WORK_DIR/.repo/" --create-empty-src-dirs --transfers 8 --checkers 16 || true
    ;;
  push-cache)
    if [[ -d "$WORK_DIR/.repo" ]]; then
      rclone copy "$WORK_DIR/.repo/" "$REMOTE_ROOT/cache/" --transfers 8 --checkers 16
    fi
    ;;
  push-artifacts)
    if [[ -d "$OUT_DIR" ]]; then
      rclone copy "$OUT_DIR/" "$REMOTE_ROOT/artifacts/$GITHUB_RUN_NUMBER/" --transfers 8 --checkers 16
    fi
    ;;
  *)
    echo "Unknown Drive operation: $MODE" >&2
    exit 2
    ;;
esac
