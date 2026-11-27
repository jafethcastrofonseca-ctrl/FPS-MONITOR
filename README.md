# FPS-MONITOR PLUS

Monitor de métricas de Android desde una shell. Busca información disponible de `dumpsys` y carga del sistema, y la muestra con un registro opcional.

## Uso
```bash
chmod +x fps-monitor.sh
./fps-monitor.sh 1
./fps-monitor.sh 1 fps_log.txt
./fps-monitor.sh 1 fps_log.txt com.dts.freefireth
```

## Parámetros
- `intervalo_seg`: intervalo entre consultas (positivo).
- `archivo_log`: opcional, añade cada línea al archivo.
- `paquete_app`: opcional, nombre de paquete para consultar `gfxinfo`.

## Limitaciones y precisión
- Android limita la observación de otras apps desde shells no privilegiadas.
- `gfxinfo` no necesariamente ofrece una medición instantánea de FPS de un juego.
- Frecuencia de pantalla y carga de CPU **no son** FPS de Free Fire.
- Este script es un diagnóstico básico, no un overlay y no modifica el juego.

## Detener
Pulsa `Ctrl+C`.

## Licencia
MIT
