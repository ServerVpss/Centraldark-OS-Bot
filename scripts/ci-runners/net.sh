#!/bin/bash
set -euo pipefail
source /etc/openbot-ci/config
MODE=${1:-apply}
[ "$MODE" = apply ] || [ "$MODE" = check ] || { echo "Usage: $0 [apply|check]" >&2; exit 64; }
WAN=$(ip route show default | awk '{print $5; exit}')
EXECUTOR_BACKEND=${EXECUTOR_BACKEND:-vm}
case "$EXECUTOR_BACKEND" in
  vm | docker) ;;
  *) echo "Unknown EXECUTOR_BACKEND=$EXECUTOR_BACKEND" >&2; exit 64 ;;
esac

if [ "$EXECUTOR_BACKEND" = docker ]; then
  : "${DOCKER_NETWORK:?DOCKER_NETWORK is required for the Docker executor}"
  : "${DOCKER_SUBNET:?DOCKER_SUBNET is required for the Docker executor}"
  : "${DOCKER_CPU_LIMIT:?DOCKER_CPU_LIMIT is required for the Docker executor}"
  : "${DOCKER_CPU_BUDGET:?DOCKER_CPU_BUDGET is required for the Docker executor}"
  : "${SLICE_MEMORY_MAX:?SLICE_MEMORY_MAX is required for the Docker executor}"
  docker_cgroup_driver=$(docker info --format '{{.CgroupDriver}}')
  [ "$docker_cgroup_driver" = systemd ] \
    || { echo "Docker cgroup driver must be systemd, got ${docker_cgroup_driver:-unknown}" >&2; exit 1; }
  [[ "$DOCKER_CPU_LIMIT" =~ ^[1-9][0-9]*$ ]] || { echo "DOCKER_CPU_LIMIT must be a positive integer" >&2; exit 64; }
  [[ "$DOCKER_CPU_BUDGET" =~ ^[1-9][0-9]*$ ]] || { echo "DOCKER_CPU_BUDGET must be a positive integer" >&2; exit 64; }
  [[ "$SLOTS" =~ ^[1-9][0-9]*$ && "${BIG_SLOTS:-0}" =~ ^[0-9]+$ ]] \
    || { echo "SLOTS and BIG_SLOTS must be non-negative integers (SLOTS > 0)" >&2; exit 64; }
  [ "$BIG_SLOTS" -le "$SLOTS" ] || { echo "BIG_SLOTS exceeds SLOTS" >&2; exit 64; }
  [[ "$MEMORY_MB" =~ ^[1-9][0-9]*$ && "$BIG_MEMORY_MB" =~ ^[1-9][0-9]*$ ]] \
    || { echo "slot memory limits must be positive integers" >&2; exit 64; }
  [ "$BIG_MEMORY_MB" -ge "$MEMORY_MB" ] || { echo "BIG_MEMORY_MB is below MEMORY_MB" >&2; exit 64; }
  cpu_count=$(nproc)
  [ "$DOCKER_CPU_BUDGET" -lt "$cpu_count" ] \
    || { echo "DOCKER_CPU_BUDGET must leave at least one host CPU unallocated" >&2; exit 1; }
  [ "$((SLOTS * DOCKER_CPU_LIMIT))" -le "$DOCKER_CPU_BUDGET" ] \
    || { echo "configured Docker slots exceed DOCKER_CPU_BUDGET" >&2; exit 1; }
  big_count=$BIG_SLOTS
  small_count=$((SLOTS - big_count))
  slot_memory_bytes=$(((small_count * MEMORY_MB + big_count * BIG_MEMORY_MB) * 1024 * 1024))
  slice_memory_bytes=$(numfmt --from=iec "$SLICE_MEMORY_MAX")
  available_memory_bytes=$(awk '/^MemAvailable:/ {printf "%.0f", $2 * 1024}' /proc/meminfo)
  [ "$slot_memory_bytes" -le "$slice_memory_bytes" ] \
    || { echo "configured Docker slots exceed SLICE_MEMORY_MAX" >&2; exit 1; }
  [ "$slice_memory_bytes" -le "$available_memory_bytes" ] \
    || { echo "SLICE_MEMORY_MAX exceeds current MemAvailable; refusing to start slots" >&2; exit 1; }
  EGRESS_CHAIN=${DOCKER_EGRESS_CHAIN:-CD-BOT-RUNNER}
  INGRESS_CHAIN=${DOCKER_INGRESS_CHAIN:-CD-BOT-RUNNER-IN}
  network=$(docker network inspect "$DOCKER_NETWORK" \
    --format '{{.Driver}}|{{range .IPAM.Config}}{{.Subnet}},{{end}}|{{.EnableIPv6}}') || {
    echo "Docker runner network $DOCKER_NETWORK is missing" >&2
    exit 1
  }
  [ "$network" = "bridge|$DOCKER_SUBNET,|false" ] || {
    echo "Docker runner network mismatch: expected bridge|$DOCKER_SUBNET,|false, got $network" >&2
    exit 1
  }
  iptables -L DOCKER-USER -n >/dev/null
  public_ip=$(ip -4 -o addr show "$WAN" | awk '{split($4, a, "/"); print a[1]; exit}')
  [ -n "$public_ip" ] || { echo "Could not determine the host IPv4 address on $WAN" >&2; exit 1; }
  if [ "$MODE" = check ]; then
    iptables -C DOCKER-USER -s "$DOCKER_SUBNET" -j "$EGRESS_CHAIN"
    iptables -C INPUT -s "$DOCKER_SUBNET" -j "$INGRESS_CHAIN"
    iptables -C "$EGRESS_CHAIN" -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
    for cidr in 0.0.0.0/8 10.0.0.0/8 100.64.0.0/10 127.0.0.0/8 \
      169.254.0.0/16 172.16.0.0/12 192.168.0.0/16 224.0.0.0/3; do
      iptables -C "$EGRESS_CHAIN" -d "$cidr" -j DROP
    done
    iptables -C "$EGRESS_CHAIN" -d "$public_ip" -j DROP
    iptables -C "$EGRESS_CHAIN" -j RETURN
    iptables -C "$INGRESS_CHAIN" -m conntrack --ctstate ESTABLISHED,RELATED -j RETURN
    iptables -C "$INGRESS_CHAIN" -j DROP
    actual_memory_max=$(systemctl show -p MemoryMax --value openbot-ci.slice)
    expected_memory_max=$(numfmt --from=iec "$SLICE_MEMORY_MAX")
    [ "$actual_memory_max" = "$expected_memory_max" ] \
      || { echo "openbot-ci.slice MemoryMax mismatch: expected $expected_memory_max, got $actual_memory_max" >&2; exit 1; }
    echo "Docker runner isolation and capacity preflight passed without changes"
  else
    if iptables -S "$EGRESS_CHAIN" >/dev/null 2>&1 || iptables -S "$INGRESS_CHAIN" >/dev/null 2>&1; then
      echo "Docker runner firewall chains already exist; refusing non-atomic replacement. Use check mode and keep slots stopped until reviewed." >&2
      exit 1
    fi
    iptables -N "$EGRESS_CHAIN"
    iptables -A "$EGRESS_CHAIN" -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
    for cidr in 0.0.0.0/8 10.0.0.0/8 100.64.0.0/10 127.0.0.0/8 \
      169.254.0.0/16 172.16.0.0/12 192.168.0.0/16 224.0.0.0/3; do
      iptables -A "$EGRESS_CHAIN" -d "$cidr" -j DROP
    done
    iptables -A "$EGRESS_CHAIN" -d "$public_ip" -j DROP
    iptables -A "$EGRESS_CHAIN" -j RETURN
    iptables -N "$INGRESS_CHAIN"
    iptables -A "$INGRESS_CHAIN" -m conntrack --ctstate ESTABLISHED,RELATED -j RETURN
    iptables -A "$INGRESS_CHAIN" -j DROP
    iptables -C DOCKER-USER -s "$DOCKER_SUBNET" -j "$EGRESS_CHAIN" 2>/dev/null \
      || iptables -I DOCKER-USER 1 -s "$DOCKER_SUBNET" -j "$EGRESS_CHAIN"
    iptables -C INPUT -s "$DOCKER_SUBNET" -j "$INGRESS_CHAIN" 2>/dev/null \
      || iptables -I INPUT 1 -s "$DOCKER_SUBNET" -j "$INGRESS_CHAIN"
    systemctl set-property openbot-ci.slice MemoryMax="$SLICE_MEMORY_MAX"
    echo "Docker runner network isolation applied to $DOCKER_NETWORK ($DOCKER_SUBNET)"
  fi
  echo "Docker runner capacity verified: slots=$SLOTS cpus=$((SLOTS * DOCKER_CPU_LIMIT))/$DOCKER_CPU_BUDGET memory=$((slot_memory_bytes / 1048576))MiB/$SLICE_MEMORY_MAX"
  exit 0
fi

[ "$MODE" = apply ] || { echo "Read-only preflight mode is implemented only for the Docker backend" >&2; exit 64; }
ip link show "$BRIDGE" >/dev/null 2>&1 || ip link add "$BRIDGE" type bridge
sysctl -qw "net.ipv6.conf.$BRIDGE.disable_ipv6=1"
ip addr replace "$GATEWAY/24" dev "$BRIDGE"
ip link set "$BRIDGE" up
add_tap() {
  local tap=$1
  ip link show "$tap" >/dev/null 2>&1 || ip tuntap add "$tap" mode tap
  sysctl -qw "net.ipv6.conf.$tap.disable_ipv6=1"
  ip link set "$tap" master "$BRIDGE"
  bridge link set dev "$tap" isolated on
  ip link set "$tap" up
}
for i in $(seq 0 "$SLOTS"); do add_tap "ocitap$i"; done
if [ "${PREBOOT:-0}" = 1 ]; then
  for i in $(seq 1 "$SLOTS"); do add_tap "ocitap$((i + 128))"; done
fi
sysctl -qw net.ipv4.ip_forward=1
if [ -n "${SLICE_MEMORY_MAX:-}" ]; then
  systemctl set-property openbot-ci.slice MemoryMax="$SLICE_MEMORY_MAX"
fi

iptables -N OPENBOT-CI-IN 2>/dev/null || iptables -F OPENBOT-CI-IN
iptables -A OPENBOT-CI-IN -i "$BRIDGE" -m conntrack --ctstate ESTABLISHED,RELATED -j RETURN
iptables -A OPENBOT-CI-IN -i "$BRIDGE" -j DROP
iptables -C INPUT -j OPENBOT-CI-IN 2>/dev/null || iptables -I INPUT 1 -j OPENBOT-CI-IN

iptables -N OPENBOT-CI-FWD 2>/dev/null || iptables -F OPENBOT-CI-FWD
iptables -A OPENBOT-CI-FWD -o "$BRIDGE" -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
iptables -A OPENBOT-CI-FWD -i "$BRIDGE" -d 0.0.0.0/8,10.0.0.0/8,100.64.0.0/10,127.0.0.0/8,169.254.0.0/16,172.16.0.0/12,192.168.0.0/16,224.0.0.0/3 -j DROP
iptables -A OPENBOT-CI-FWD -i "$BRIDGE" -o "$WAN" -j ACCEPT
iptables -A OPENBOT-CI-FWD -i "$BRIDGE" -j DROP
iptables -A OPENBOT-CI-FWD -o "$BRIDGE" -j DROP
iptables -C FORWARD -j OPENBOT-CI-FWD 2>/dev/null || iptables -I FORWARD 1 -j OPENBOT-CI-FWD
if iptables -L DOCKER-USER -n >/dev/null 2>&1; then
  iptables -C DOCKER-USER -i "$BRIDGE" -j OPENBOT-CI-FWD 2>/dev/null || iptables -I DOCKER-USER 1 -i "$BRIDGE" -j OPENBOT-CI-FWD
fi

iptables -t nat -C POSTROUTING -s "$SUBNET" -o "$WAN" -j MASQUERADE 2>/dev/null \
  || iptables -t nat -A POSTROUTING -s "$SUBNET" -o "$WAN" -j MASQUERADE
