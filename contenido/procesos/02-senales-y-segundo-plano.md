---
titulo: Señales y segundo plano
resumen: SIGTERM, SIGKILL, jobs y prioridades.
---

`kill` no mata: envía una **señal**. El programa decide qué hacer con casi todas.

| Señal | Número | Efecto |
| --- | --- | --- |
| SIGHUP | 1 | Muchos servicios recargan su configuración |
| SIGINT | 2 | Lo que envía Ctrl+C |
| SIGKILL | 9 | Muerte inmediata, no se puede evitar |
| SIGTERM | 15 | Pide terminar bien. Es la señal por defecto |

## Cerrar un programa colgado

```bash
pgrep -a firefox   # 1. ver qué hay
kill 1234          # 2. pedir que termine
kill -9 1234       # 3. forzar, solo si no responde
```

## Segundo plano

- `comando &` lo lanza en segundo plano
- Ctrl+Z pausa el actual
- `jobs` los lista, `bg` los reanuda detrás y `fg` los trae delante
- `nohup comando &` sigue aunque cierres la terminal

## Procesos zombi

Aparecen con una `Z` en `ps`. Ya han terminado, así que no se pueden matar. Hay que actuar sobre el proceso padre, que no ha recogido su resultado.

## Practica

Lanza `sleep 300`, páusalo, reanúdalo en segundo plano y ciérralo con `kill %1`.
