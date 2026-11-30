#!/usr/bin/env bash
set -Eeuo pipefail

MIN_DISK_GB="${MIN_DISK_GB:-250}"
MIN_RAM_GB="${MIN_RAM_GB:-28}"
MIN_CPUS="${MIN_CPUS:-8}"
WORK_DIR="${WORK_DIR:-$PWD/work/android}"

mkdir -p "$WORK_DIR"
available_disk_gb="$(df -BG --output=avail "$WORK_DIR" | tail -n1 | tr -dc '0-9')"
total_ram_kb="$(awk '/MemTotal/ {print $2}' /proc/meminfo)"
total_ram_gb="$((total_ram_kb / 1024 / 1024))"
cpus="$(nproc)"

printf 'Runner: %s CPU, %s GiB RAM, %s GiB free disk\n' "$cpus" "$total_ram_gb" "$available_disk_gb"

if (( available_disk_gb < MIN_DISK_GB )); then
  echo "::error::Not enough free disk: need at least ${MIN_DISK_GB} GiB, have ${available_disk_gb} GiB."
  exit 1
fi
if (( total_ram_gb < MIN_RAM_GB )); then
  echo "::error::Not enough RAM: need at least ${MIN_RAM_GB} GiB, have ${total_ram_gb} GiB."
  exit 1
fi
if (( cpus < MIN_CPUS )); then
  echo "::error::Not enough CPU threads: need at least ${MIN_CPUS}, have ${cpus}."
  exit 1
fi
