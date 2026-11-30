#!/usr/bin/env bash
set -Eeuo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck source=../config/build.env
source "$ROOT_DIR/config/build.env"

WORK_DIR="${WORK_DIR:-$ROOT_DIR/work/android}"
OUT_DIR="${OUT_DIR:-$ROOT_DIR/out}"
PATCH_URL="${PATCH_URL:-}"
GSI_MANIFEST_URL="${GSI_MANIFEST_URL:-}"
GSI_MANIFEST_BRANCH="${GSI_MANIFEST_BRANCH:-}"
JOBS="${JOBS:-$(nproc)}"

mkdir -p "$WORK_DIR" "$OUT_DIR"
cd "$WORK_DIR"

if [[ -z "$GSI_MANIFEST_URL" || -z "$GSI_MANIFEST_BRANCH" ]]; then
  echo "::error::GSI_MANIFEST_URL and GSI_MANIFEST_BRANCH are required."
  echo "The crDroid 13.0 manifest alone is a device-ROM source tree, not a complete GSI build setup."
  exit 2
fi
if [[ -z "$PATCH_URL" ]]; then
  echo "::error::PATCH_URL is required (verified Android 13 A64 conversion patch)."
  echo "Do not blindly reuse the Android 16 A64 patch."
  exit 2
fi

if ! command -v repo >/dev/null 2>&1; then
  mkdir -p "$HOME/bin"
  curl -fsSL https://storage.googleapis.com/git-repo-downloads/repo -o "$HOME/bin/repo"
  chmod a+x "$HOME/bin/repo"
  export PATH="$HOME/bin:$PATH"
fi

if [[ ! -d .repo ]]; then
  repo init -u "$ROM_MANIFEST_URL" -b "$ROM_BRANCH" --git-lfs --no-clone-bundle
fi

"$ROOT_DIR/scripts/drive.sh" pull-cache || true
mkdir -p .repo/local_manifests
if [[ ! -d .repo/local_manifests/.git ]]; then
  git clone --depth=1 --branch "$GSI_MANIFEST_BRANCH" "$GSI_MANIFEST_URL" .repo/local_manifests
else
  git -C .repo/local_manifests fetch --depth=1 origin "$GSI_MANIFEST_BRANCH"
  git -C .repo/local_manifests checkout -f FETCH_HEAD
fi

repo sync -c --force-sync --no-clone-bundle -j"$JOBS"
"$ROOT_DIR/scripts/drive.sh" push-cache

PATCH_FILE="$WORK_DIR/android13-a64.patch"
curl -fL --retry 3 "$PATCH_URL" -o "$PATCH_FILE"
git apply --check "$PATCH_FILE"
git apply "$PATCH_FILE"

source build/envsetup.sh
breakfast "$BUILD_TARGET"
m "$BUILD_PRODUCT" -j"$JOBS"

mkdir -p "$OUT_DIR"
find "$WORK_DIR/out/target/product" -type f \( -name 'system.img' -o -name 'system.img.gz' -o -name 'system.img.xz' \) -print -exec cp -f {} "$OUT_DIR/" \;

if ! find "$OUT_DIR" -maxdepth 1 -type f -name 'system.img*' | grep -q .; then
  echo "::error::Build finished but no system.img artifact was found."
  exit 1
fi

(
  cd "$OUT_DIR"
  sha256sum system.img* > SHA256SUMS
)
"$ROOT_DIR/scripts/drive.sh" push-artifacts
