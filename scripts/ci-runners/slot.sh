#!/bin/bash
set -euo pipefail
source /etc/openbot-ci/config
EXECUTOR_BACKEND=${EXECUTOR_BACKEND:-vm}
if [ "${PREBOOT:-0}" = 1 ]; then
  [ "$EXECUTOR_BACKEND" = vm ] || { echo "PREBOOT is supported only by the VM backend" >&2; exit 64; }
  exec /opt/openbot-ci/preboot-slot.sh "$@"
fi
source /opt/openbot-ci/slot-lib.sh
SLOT=$1
if [ "$SLOT" -gt "$SLOTS" ]; then
  echo "Slot $SLOT is above SLOTS=$SLOTS" >&2
  exit 64
fi
VMS="$STATE/vms"
OVERLAY="$VMS/slot$SLOT.qcow2"
ENVFILE="$VMS/slot$SLOT.env"
RESULT_FILE="$VMS/slot$SLOT.result"
NAME="$RUNNER_PREFIX-s$SLOT-$(date -u +%Y%m%d%H%M%S)"
mkdir -p "$VMS"
FAILURES_FILE="$VMS/slot$SLOT.failures"
FAILURES=$(cat "$FAILURES_FILE" 2>/dev/null || echo 0)
VM_RAN=0

record_result() {
  if [ "$1" -eq 0 ] && [ "$VM_RAN" -eq 1 ]; then
    rm -f "$FAILURES_FILE"
  elif [ "$1" -ne 143 ] && [ "$1" -ne 64 ]; then
    echo $((FAILURES + 1)) > "$FAILURES_FILE"
  fi
}

cleanup() {
  local status=$?
  rm -f "$OVERLAY" "$ENVFILE" "$RESULT_FILE"
  if [ "$EXECUTOR_BACKEND" = docker ]; then
    docker rm -f "$NAME" >/dev/null 2>&1 || true
  fi
  delete_runner "$VM_RAN"
  record_result "$status"
}
trap cleanup EXIT
trap 'exit 143' TERM INT

[ "$FAILURES" -gt 0 ] && wait_after_failures
T_START=$(date +%s.%2N)
slot_size

if [ "$EXECUTOR_BACKEND" = docker ]; then
  : "${RUNNER_IMAGE:?RUNNER_IMAGE is required for the Docker executor}"
  : "${DOCKER_NETWORK:?DOCKER_NETWORK is required for the Docker executor}"
  : "${DOCKER_SUBNET:?DOCKER_SUBNET is required for the Docker executor}"
  : "${DOCKER_CPU_LIMIT:?DOCKER_CPU_LIMIT is required for the Docker executor}"
  DOCKER_GUARD_PATH=${DOCKER_GUARD_PATH:-/opt/openbot-ci/job-guard.sh}
  DOCKER_PIDS_LIMIT=${DOCKER_PIDS_LIMIT:-4096}
  [ -r "$DOCKER_GUARD_PATH" ] || { echo "Docker runner guard is missing: $DOCKER_GUARD_PATH" >&2; exit 1; }
  /opt/openbot-ci/net.sh check
  [ "$(docker info --format '{{.CgroupDriver}}')" = systemd ] \
    || { echo "Docker cgroup driver must be systemd" >&2; exit 1; }
  RUNNER_IMAGE_ID=$(docker image inspect --format '{{.Id}}' "$RUNNER_IMAGE")
  [[ "$RUNNER_IMAGE_ID" =~ ^sha256:[0-9a-f]{64}$ ]] || { echo "Invalid local runner image ID" >&2; exit 1; }
  network=$(docker network inspect "$DOCKER_NETWORK" \
    --format '{{.Driver}}|{{range .IPAM.Config}}{{.Subnet}},{{end}}|{{.EnableIPv6}}')
  [ "$network" = "bridge|$DOCKER_SUBNET,|false" ] \
    || { echo "Docker runner network mismatch: $network" >&2; exit 1; }
  RUNNER_WORK_FOLDER=_work
  register_runner "$NAME"
  T_JIT=$(date +%s.%2N)
  echo "docker slot: runner=$NAME network=$DOCKER_NETWORK cpus=$DOCKER_CPU_LIMIT memory=${VM_MEMORY_MB}m pids=$DOCKER_PIDS_LIMIT"
  set +e
  printf '%s\n' "$JIT" | timeout "$JOB_TIMEOUT" docker run --rm --init --interactive --pull=never \
    --name "$NAME" --network "$DOCKER_NETWORK" \
    --cpus "$DOCKER_CPU_LIMIT" --memory "${VM_MEMORY_MB}m" --pids-limit "$DOCKER_PIDS_LIMIT" \
    --cgroup-parent=openbot-ci.slice \
    --cap-drop ALL --security-opt no-new-privileges --user 1001:1001 \
    --sysctl net.ipv6.conf.all.disable_ipv6=1 \
    --mount "type=bind,src=$DOCKER_GUARD_PATH,dst=/usr/local/sbin/openbot-ci-job-guard.sh,readonly" \
    --env ACTIONS_RUNNER_HOOK_JOB_STARTED=/usr/local/sbin/openbot-ci-job-guard.sh \
    --entrypoint /bin/bash "$RUNNER_IMAGE_ID" \
    -c 'IFS= read -r JIT_CONFIG || exit 64; exec ./run.sh --jitconfig "$JIT_CONFIG"'
  STATUS=$?
  set -e
  unset JIT
  T_END=$(date +%s.%2N)
  [ "$STATUS" -eq 0 ] && VM_RAN=1
  echo "docker stats: runner=$NAME lifetime=$(awk -v a="$T_START" -v b="$T_END" 'BEGIN { printf "%.1f", b-a }')s exit=$STATUS"
  exit "$STATUS"
fi

[ "$EXECUTOR_BACKEND" = vm ] || { echo "Unknown EXECUTOR_BACKEND=$EXECUTOR_BACKEND" >&2; exit 64; }
register_runner "$NAME"
T_JIT=$(date +%s.%2N)

BASE=$(readlink -f "$STATE/images/base.qcow2")
rm -f "$OVERLAY" "$RESULT_FILE"
qemu-img create -q -f qcow2 -b "$BASE" -F qcow2 "$OVERLAY"
( umask 077; printf 'IP=%s.%d\nGATEWAY=%s\nDNS=%s\nJIT=%s\n' "${GATEWAY%.*}" "$((10 + SLOT))" "$GATEWAY" "$DNS" "$JIT" > "$ENVFILE" )
truncate -s 16K "$ENVFILE"
T_QEMU=$(date +%s.%2N)

timeout "$JOB_TIMEOUT" qemu-system-x86_64 -name "$NAME" -machine q35,accel=kvm -cpu host \
  -smp "$VCPUS" -m "$VM_MEMORY_MB" -no-reboot \
  -drive "file=$OVERLAY,if=virtio,cache=unsafe,discard=unmap" \
  -netdev "tap,id=n0,ifname=ocitap$SLOT,script=no,downscript=no" \
  -device "virtio-net-pci,netdev=n0,mac=52:54:00:88:00:$(printf %02x "$SLOT")" \
  -device virtio-balloon-pci,free-page-reporting=on \
  -drive "file=$ENVFILE,if=virtio,format=raw,readonly=on" \
  -display none -monitor none -serial "file:$VMS/slot$SLOT.console.log" -serial "file:$RESULT_FILE" &
VM_PID=$!
STARTED=$SECONDS
watch_vm "$VM_PID"
T_END=$(date +%s.%2N)
RESULT=$(tr -d '\0\r' 2>/dev/null < "$RESULT_FILE" || true)
VM_RAN=$(vm_ran "$RESULT" $((SECONDS - STARTED)))
log_vm "$NAME" "$RESULT" "$T_START" "$T_JIT" "$T_QEMU" "$T_END" $((SECONDS - STARTED))
