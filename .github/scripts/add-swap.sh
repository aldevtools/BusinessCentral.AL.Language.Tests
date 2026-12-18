#!/usr/bin/env bash
# Adds a swap file to a throwaway CI runner, before BC starts (bc-leg.yml, bc-linux input pre_compile_script).
#
# Why: publishing the full al-language.app keeps about 11.2 GB of live managed memory in the NST and takes it to 12.7 GB
# (measured on BC 28.5, 2026-12-18). With SQL Server next to it, the 16 GB runner and its 3 GB of swap are not always
# enough: the kernel kills the NST in some jobs. A cap on the GC heap does not help, it ends in OutOfMemoryException.
#
# usage: add-swap.sh [SIZE_GB]   (default 8)
set -euo pipefail
size_gb="${1:-8}"
need_kb=$(( (size_gb + 5) * 1024 * 1024 ))   # leave 5 GB of the disk for the job itself

# The file goes to the disk with the most free space: some runner images have a second disk at /mnt.
dir=/
if mountpoint -q /mnt && [ "$(df --output=avail /mnt | tail -1)" -gt "$(df --output=avail / | tail -1)" ]; then dir=/mnt; fi
free_kb="$(df --output=avail "$dir" | tail -1)"
echo "add-swap: $dir has $((free_kb / 1024 / 1024)) GB free"
if [ "$free_kb" -lt "$need_kb" ]; then
  echo "::error::add-swap: $dir has no room for ${size_gb} GB of swap"
  exit 1
fi
file="${dir%/}/corpus-ci-swapfile"
if swapon --show=NAME --noheadings | grep -qxF "$file"; then echo "add-swap: $file is already in use"; exit 0; fi
sudo fallocate -l "${size_gb}G" "$file"
sudo chmod 600 "$file"
sudo mkswap "$file"
sudo swapon "$file"
free -m
