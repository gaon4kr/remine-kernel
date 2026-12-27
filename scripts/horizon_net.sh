#!/system/bin/sh
# Horizon/Remine network tuning. No DNS/VPN/3rd-party. Runtime; reversible.
# Install: /data/adb/service.d/horizon_net.sh, chmod 755. Credit: gaon4kr
LOG=/data/local/tmp/horizon_net.log
echo "horizon_net $(date)" > "$LOG"

s() { # s <value> <path>
  if [ -e "$2" ]; then
    if echo "$1" > "$2" 2>>"$LOG"; then echo "OK   $2=$1" >> "$LOG"
    else echo "FAIL $2" >> "$LOG"; fi
  else
    echo "SKIP $2 (missing)" >> "$LOG"
  fi
}

s "4096 87380 16777216" /proc/sys/net/ipv4/tcp_rmem
s "4096 65536 16777216" /proc/sys/net/ipv4/tcp_wmem
s 16777216 /proc/sys/net/core/rmem_max
s 16777216 /proc/sys/net/core/wmem_max
s 0 /proc/sys/net/ipv4/tcp_slow_start_after_idle
s 1 /proc/sys/net/ipv4/tcp_mtu_probing
s 3 /proc/sys/net/ipv4/tcp_fastopen
s 2000 /proc/sys/net/core/netdev_max_backlog
s 600 /proc/sys/net/core/netdev_budget
s 1 /proc/sys/net/ipv4/tcp_low_latency

if grep -qw bbr /proc/sys/net/ipv4/tcp_available_congestion_control 2>/dev/null; then
  s bbr /proc/sys/net/ipv4/tcp_congestion_control
else
  echo "SKIP bbr (not in kernel)" >> "$LOG"
fi

if command -v iw >/dev/null 2>&1; then
  iw dev wlan0 set power_save off 2>>"$LOG" && echo "OK wlan0 ps off" >> "$LOG" || echo "FAIL wlan0 ps" >> "$LOG"
else
  echo "SKIP iw (not present)" >> "$LOG"
fi
echo "horizon_net done $(date)" >> "$LOG"
