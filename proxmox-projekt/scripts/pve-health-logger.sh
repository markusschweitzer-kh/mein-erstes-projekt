#!/usr/bin/env bash
set -u
LOG="/var/log/pve-health.log"

lxc_mem() {
  local id="$1"
  local dir="/sys/fs/cgroup/lxc/${id}"
  if [ -r "$dir/memory.current" ]; then
    local cur max sw
    cur=$(( $(cat "$dir/memory.current" 2>/dev/null || echo 0) / 1048576 ))
    max=$(( $(cat "$dir/memory.max" 2>/dev/null || echo 0) / 1048576 ))
    sw=$(( $(cat "$dir/memory.swap.current" 2>/dev/null || echo 0) / 1048576 ))
    printf '%s/%sMB(sw:%sMB)' "$cur" "$max" "$sw"
  else
    printf 'stopped'
  fi
}

vm_ha_status() {
  local st mem max http info
  info=$(qm status 103 --verbose 2>/dev/null)
  st=$(printf '%s\n' "$info" | awk '/^status:/ {print $2}')
  if [ "$st" = "running" ]; then
    mem=$(printf '%s\n' "$info" | awk '/^mem:/ {printf "%d", $2/1048576}')
    max=$(printf '%s\n' "$info" | awk '/^maxmem:/ {printf "%d", $2/1048576}')
    http=$(curl -s -m 1 -o /dev/null -w '%{http_code}' http://192.168.178.3:80 2>/dev/null || echo "000")
    printf 'running(%s/%sMB,http:%s)' "${mem:-?}" "${max:-?}" "$http"
  else
    printf '%s' "${st:-unknown}"
  fi
}

while true; do
  TS=$(date '+%Y-%m-%d %H:%M:%S')
  LOAD=$(awk '{print $1","$2","$3}' /proc/loadavg)
  MEM=$(free -m | awk '/^Mem:/ {print $3"/"$2"MB(avail:"$7"MB)"}')
  SWAP=$(free -m | awk '/^Swap:/ {print $3"/"$2"MB"}')

  CPU_T="n/a"
  for z in /sys/class/thermal/thermal_zone*; do
    if [ "$(cat "$z/type" 2>/dev/null)" = "x86_pkg_temp" ]; then
      CPU_T="$(( $(cat "$z/temp" 2>/dev/null || echo 0) / 1000 ))C"
      break
    fi
  done

  USB_MNT=$(findmnt -n -o SOURCE /mnt/usb5tb 2>/dev/null || echo "UNMOUNTED")
  TOP_PROC=$(ps -eo comm,%cpu,%mem --no-headers --sort=-%cpu | head -n 1 | awk '{print $1"("$2"%cpu,"$3"%mem)"}')

  VM103=$(vm_ha_status)
  LXC106=$(lxc_mem 106)
  LXC108=$(lxc_mem 108)

  printf '%s | load=%s | mem=%s | swap=%s | cpu=%s | usb=%s | vm103=%s | lxc106=%s | lxc108=%s | top=%s\n' \
    "$TS" "$LOAD" "$MEM" "$SWAP" "$CPU_T" "$USB_MNT" "$VM103" "$LXC106" "$LXC108" "$TOP_PROC" >> "$LOG"
  sync "$LOG"
  sleep 30
done
