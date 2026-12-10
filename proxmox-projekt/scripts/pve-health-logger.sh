#!/usr/bin/env bash
set -u
LOG="/var/log/pve-health.log"

all_lxc_mem() {
  local out="" dir id cur max sw
  for dir in $(ls -d /sys/fs/cgroup/lxc/[0-9]* 2>/dev/null | sort -V); do
    if [ -r "$dir/memory.current" ]; then
      id=$(basename "$dir")
      cur=$(( $(cat "$dir/memory.current" 2>/dev/null || echo 0) / 1048576 ))
      max=$(( $(cat "$dir/memory.max" 2>/dev/null || echo 0) / 1048576 ))
      sw=$(( $(cat "$dir/memory.swap.current" 2>/dev/null || echo 0) / 1048576 ))
      out="${out}${out:+ | }lxc${id}=${cur}/${max}MB(sw:${sw}MB)"
    fi
  done
  printf '%s' "${out:-lxc=none}"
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
  DATA_MNT=$(findmnt -n -o SOURCE /mnt/pve/data-1tb 2>/dev/null || echo "UNMOUNTED")
  TOP_PROC=$(ps -eo comm,%cpu,%mem --no-headers --sort=-%cpu | head -n 1 | awk '{print $1"("$2"%cpu,"$3"%mem)"}')

  VM103=$(vm_ha_status)
  LXCS=$(all_lxc_mem)

  printf '%s | load=%s | mem=%s | swap=%s | cpu=%s | usb=%s | data1tb=%s | vm103=%s | %s | top=%s\n' \
    "$TS" "$LOAD" "$MEM" "$SWAP" "$CPU_T" "$USB_MNT" "$DATA_MNT" "$VM103" "$LXCS" "$TOP_PROC" >> "$LOG"
  sync "$LOG"
  sleep 30
done
