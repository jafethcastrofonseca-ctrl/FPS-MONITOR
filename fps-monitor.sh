#!/usr/bin/env bash
# FPS-MONITOR PLUS — Android shell metrics helper
# Honest reporting: this script does NOT claim CPU load/display refresh are app FPS.
set -u

INTERVAL="${1:-1}"
OUT_FILE="${2:-}"
APP_PKG="${3:-}"

usage() {
  echo "FPS-MONITOR PLUS"
  echo "Uso: $0 [intervalo_seg] [archivo_log] [paquete_app]"
  echo "Ejemplos:"
  echo "  $0 1"
  echo "  $0 1 fps_log.txt"
  echo "  $0 1 fps_log.txt com.dts.freefireth"
}

if [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then usage; exit 0; fi

if ! [[ "$INTERVAL" =~ ^[0-9]+([.][0-9]+)?$ ]] || awk -v x="$INTERVAL" 'BEGIN{exit !(x>0)}'; then
  :
else
  echo "Error: intervalo debe ser un número mayor que 0." >&2
  exit 1
fi

log_line() {
  local line="$1"
  printf '%s\n' "$line"
  if [[ -n "$OUT_FILE" ]]; then printf '%s\n' "$line" >> "$OUT_FILE"; fi
}

get_metrics() {
  local result="Sin métricas FPS fiables disponibles en esta shell."
  if command -v dumpsys >/dev/null 2>&1; then
    if [[ -n "$APP_PKG" ]]; then
      local gfx
      gfx="$(dumpsys gfxinfo "$APP_PKG" framestats 2>/dev/null | head -n 35)"
      if [[ -n "$gfx" ]]; then
        result="gfxinfo disponible para $APP_PKG (datos brutos limitados; no calcula FPS instantáneos)."
      fi
    fi
    local display_info
    display_info="$(dumpsys display 2>/dev/null | grep -m 1 -oE 'fps=[0-9]+([.][0-9]+)?|refreshRate=[0-9]+([.][0-9]+)?' || true)"
    if [[ -n "$display_info" ]]; then
      result="$result Frecuencia/info pantalla: $display_info (no equivale a FPS del juego)."
    fi
  fi
  if [[ -r /proc/loadavg ]]; then
    local load
    load="$(awk '{print $1}' /proc/loadavg)"
    result="$result Carga CPU (1m): $load."
  fi
  echo "$result"
}

trap 'log_line "Monitor detenido."; exit 0' INT TERM
log_line "╔══════════════════════════════════════════╗"
log_line "║          FPS-MONITOR PLUS               ║"
log_line "╚══════════════════════════════════════════╝"
log_line "Intervalo: ${INTERVAL}s | App: ${APP_PKG:-no especificada}"
log_line "Aviso: métricas de sistema no son FPS exactos de Free Fire."
log_line "Presiona Ctrl+C para detener."

while true; do
  ts="$(date '+%H:%M:%S' 2>/dev/null || echo '--:--:--')"
  info="$(get_metrics)"
  log_line "[$ts] $info"
  sleep "$INTERVAL"
done
