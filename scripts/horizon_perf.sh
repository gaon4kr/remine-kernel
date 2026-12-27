#!/system/bin/sh
# Horizon/Remine boot tuning (4.19). Install: /data/adb/service.d/, chmod 755.
# Runtime sysfs/sysctl only; reversible on reboot. Credit: gaon4kr
LOG=/data/local/tmp/horizon_perf.log
echo "horizon_perf $(date)" > "$LOG"

w() { # w <value> <path>
  if [ -e "$2" ]; then
    if echo "$1" > "$2" 2>>"$LOG"; then echo "OK   $2=$1" >> "$LOG"
    else echo "FAIL $2" >> "$LOG"; fi
  else
    echo "SKIP $2 (missing)" >> "$LOG"
  fi
}

# Wait for schedtune cgroup.
STUNE=/dev/stune
i=0
while [ ! -e "$STUNE/top-app/schedtune.boost" ] && [ "$i" -lt 10 ]; do sleep 1; i=$((i+1)); done

# Foreground priority (measured on 4.9: median frame 34ms->13ms).
w 1  "$STUNE/top-app/schedtune.prefer_idle"
w 10 "$STUNE/top-app/schedtune.boost"
w 1  "$STUNE/foreground/schedtune.prefer_idle"
w 5  "$STUNE/foreground/schedtune.boost"

# schedutil: instant ramp, hold freq longer (4.19 defaults to transition delay).
for p in /sys/devices/system/cpu/cpufreq/policy*; do
  w 0     "$p/schedutil/up_rate_limit_us"
  w 20000 "$p/schedutil/down_rate_limit_us"
done

# RAM: lean on zram so foreground gets physical RAM.
w 100 /proc/sys/vm/swappiness

echo "horizon_perf done $(date)" >> "$LOG"
