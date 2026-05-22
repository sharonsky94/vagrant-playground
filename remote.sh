#!/usr/bin/env bash
set -euo pipefail

HOST="artem@192.168.0.110"
export SSHPASS="1234"
rsh() { sshpass -e ssh -p 65432 -o StrictHostKeyChecking=no -o ConnectTimeout=10 "$HOST" "$@"; }
scp_file() { scp -P 65432 -o StrictHostKeyChecking=no -o ConnectTimeout=10 "$@"; }

# ========== функции (действия) ==========

set_hostname() {
  local name="${1:-devops-server}"
  rsh "echo '1234' | sudo -S hostnamectl set-hostname $name && echo 'HOSTNAME SET TO: $name'"
}

set_ssh_port() {
  local new_port="${1:-65433}"
  rsh "echo '1234' | sudo -S sed -i 's/^Port [0-9]\+$/Port $new_port/' /etc/ssh/sshd_config && grep -i '^Port' /etc/ssh/sshd_config && echo '1234' | sudo -S ufw allow $new_port/tcp && echo '1234' | sudo -S ufw delete allow 65434/tcp 2>/dev/null; echo '1234' | sudo -S systemctl restart sshd && echo 'SSH PORT CHANGED TO $new_port + UFW ALLOWED'"
}

check_netplan() {
  rsh "echo '--- NETPLAN FILES ---'; ls /etc/netplan/; echo '--- CONFIG ---'; echo '1234' | sudo -S cat /etc/netplan/*.yaml"
}

check_system() {
  rsh "uptime && df -h && free -m"
}

check_disk() {
  rsh "echo '=== DISK ==='; df -h && echo '=== INODES ==='; df -i"
}

list_files() {
  rsh "ls -lah '${1:-.}'"
}

check_services() {
  rsh "ss -tlnp 2>/dev/null || netstat -tlnp 2>/dev/null"
}

check_logs() {
  local pattern="${1:-error}"
  echo "Searching logs for: $pattern"
  rsh "grep -ri '$pattern' /var/log/ 2>/dev/null | tail -30 || echo 'NO MATCH'"
}

check_users() {
  rsh "who; last -5; id"
}

open_port() {
  local port="${1:-65432}"
  rsh "echo 'Checking firewall...'; if command -v ufw &>/dev/null; then echo '1234' | sudo -S ufw allow $port/tcp && echo 'UFW ALLOW $port/tcp'; elif command -v firewall-cmd &>/dev/null; then echo '1234' | sudo -S firewall-cmd --add-port=$port/tcp --permanent && echo '1234' | sudo -S firewall-cmd --reload && echo 'FIREWALLD ALLOW $port/tcp'; else echo 'NO FIREWALL TOOL FOUND'; fi"
}

deploy() {
  if [[ -f deploy.sh ]]; then
    scp_file deploy.sh "${HOST}:/tmp/deploy.sh"
    rsh "echo '1234' | sudo -S bash /tmp/deploy.sh"
    rsh "rm -f /tmp/deploy.sh"
  else
    echo "deploy.sh not found in $(pwd)"
  fi
}

setup_netplan() {
  local yaml="${1:-netplan-static.yaml}"
  if [[ ! -f "$yaml" ]]; then
    echo "File not found: $yaml"
    return 1
  fi
  scp_file "$yaml" "${HOST}:/tmp/netplan-static.yaml"
  rsh "echo '1234' | sudo -S cp /tmp/netplan-static.yaml /etc/netplan/01-static.yaml"
  rsh "echo '1234' | sudo -S netplan apply"
  rsh "echo '--- VERIFY ---'; ip addr show enp0s3; ip route"
}

fix_network() {
  cat > /tmp/fix_netplan.sh << 'INNEREOF'
#!/bin/bash
while true; do
  netplan apply 2>/dev/null
  sleep 10
done
INNEREOF
  scp_file /tmp/fix_netplan.sh "${HOST}:/tmp/fix_netplan.sh"
  rsh "echo '1234' | sudo -S bash -c 'nohup /tmp/fix_netplan.sh &>/dev/null &' && echo 'FIX NETWORK STARTED' && rm -f /tmp/fix_netplan.sh"
}

stop_fix_network() {
  rsh "pkill -f 'netplan apply' && echo 'FIX NETWORK STOPPED' || echo 'NOT RUNNING'"
}

# ========== тесты связности ==========

ping_test() {
  rsh "echo '=== PING router ===' && ping -c2 -W2 192.168.0.1 && echo '=== PING local ===' && ping -c2 -W2 192.168.0.106 && echo '=== PING google ===' && ping -c2 -W2 8.8.8.8 && echo '=== PING domain ===' && ping -c2 -W2 google.com"
}

tcp_test() {
  local target="${1:-192.168.0.106}"
  local port="${2:-22}"
  rsh "bash -c \"(echo >/dev/tcp/$target/$port) 2>&1 && echo 'OPEN' || echo 'CLOSED'\""
}

ip_conflict() {
  rsh "echo '=== ARP ALL ===' && ip neigh show && echo '=== ARP -a ===' && arp -a && echo '=== Bridge ===' && bridge fdb show dev enp0s3 2>/dev/null || echo 'no bridge'"
}

check_vbox_net() {
  rsh "echo '=== IFACE ===' && ip link show enp0s3 && echo '=== ETHTOOL ===' && ethtool enp0s3 2>/dev/null || echo 'no ethtool' && echo '=== MTU ===' && ip -br link show enp0s3 && echo '=== IP ===' && ip addr show enp0s3 | grep 'inet ' | awk '{print \$2}'"
}

raw() {
  rsh "$*"
}

# ========== парсер ==========
CMD="${1:-help}"
shift || true

case "$CMD" in
  set_ssh_port)   set_ssh_port "$@" ;;
  check_system)   check_system ;;
  check_netplan)  check_netplan ;;
  set_hostname)   set_hostname "$@" ;;
  setup_netplan)  setup_netplan "$@" ;;
  check_disk)     check_disk ;;
  list_files)     list_files "$@" ;;
  check_services) check_services ;;
  check_logs)     check_logs "$@" ;;
  check_users)    check_users ;;
  open_port)      open_port "$@" ;;
  deploy)         deploy ;;
  ping_test)      ping_test ;;
  tcp_test)       tcp_test "$@" ;;
  ip_conflict)    ip_conflict ;;
  check_vbox_net) check_vbox_net ;;
  fix_network)       fix_network ;;
  stop_fix_network)  stop_fix_network ;;
  raw)            raw "$*" ;;
  help|*)
    echo "Available commands:"
    grep -E '^\w+\(\)' "$0" | sed 's/()//' | awk '{print "  " $0}'
    echo ""
    echo "Usage: ./remote.sh <command> [args]"
    ;;
esac
