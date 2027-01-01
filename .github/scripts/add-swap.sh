#!/usr/bin/env bash
# Adds a swap file to a throwaway CI runner, before BC starts (bc-leg.yml, bc-linux input pre_compile_script).
#
# Why: publishing the full al-language.app keeps about 11.2 GB of live managed memory in the NST and takes it to 12.7 GB
# (measured on BC 28.5, 2026-12-18). With SQL Server next to it, the 16 GB runner and its 3 GB of swap are not always
# enough: the kernel kills the NST in some jobs. A cap on the GC heap does not help, it ends in OutOfMemoryException.
#
# On the smaller runners it also caps the RAM of the BC container, so the GitHub runner process keeps some. GitHub runners have
# 15983 MB or 15700 MB of RAM. Without the cap, BC took all RAM during the publish and GitHub stopped the job with "The hosted
# runner lost communication with the server": 3 jobs of run 50282627892, all with 15700 MB. Above the cap BC uses the swap, which
# is slow: with the cap on every runner, 2 of 12 full publishes ran into the publish limit of 2700 s (run 50311152803, both on
# runners with 15983 MB; the slowest publish without the cap took 2438 s). So only runners below 15850 MB get it. The cap is set
# with `docker update` once BC runs: .NET reads a container limit only at its start and would cap its heap at 75 % of it, which
# ends in OutOfMemoryException. This script runs before the container exists, so a background loop waits for it.
#
# Size of the swap: the memory of the publish grows with the app. On 2026-12-26 the source of al-language was 1.6 times that of
# 2026-12-18, and three BC 29.0 publishes were killed with 12 GB of RAM in use, most likely because the swap was full (runs 51780785114 and
# 51858097968, machines with 11 GB of swap in total). So the file is 24 GB, and BC may use all swap of the machine.
#
# usage: add-swap.sh [SIZE_GB]   (default 24)
set -euo pipefail
size_gb="${1:-24}"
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

total_mb="$(free -m | awk '/^Mem:/ {print $2}')"
if [ "$total_mb" -ge 15850 ]; then echo "add-swap: $total_mb MB of RAM, BC gets no cap"; exit 0; fi
echo "add-swap: $total_mb MB of RAM, BC gets a cap once it runs"

# 12 GB for BC leaves about 3.5 GB for SQL Server (limit 2 GB), the system and the runner process.
cap_bc() {
  local id
  for _ in $(seq 1 360); do
    id="$(docker ps -q --filter label=com.docker.compose.service=bc | head -1)"
    # "healthy" means that the server runs, so .NET has read its limits.
    if [ -n "$id" ] && [ "$(docker inspect -f '{{.State.Health.Status}}' "$id")" = healthy ]; then
      docker update --memory 12g --memory-swap -1 "$id"   # -1: no limit on the swap
      echo "add-swap: BC container $id capped at 12 GB of RAM"
      return
    fi
    sleep 5
  done
  # This loop's output goes to cap-bc.log, which no step prints. A line in the BC log with the hook's prefix is printed by the
  # job's "[StartupHook]" step, so a missed cap is visible there.
  echo "add-swap: no healthy BC container within 30 minutes, no cap set"
  [ -z "$id" ] || docker exec "$id" sh -c 'echo "[StartupHook] add-swap: BC not healthy within 30 minutes, no memory cap set" > /proc/1/fd/1' || true
}
export -f cap_bc
nohup setsid bash -c cap_bc > "${RUNNER_TEMP:-/tmp}/cap-bc.log" 2>&1 < /dev/null &
