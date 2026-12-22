# David

## gamebash

Mini juegos para practicar comandos de Linux (nivel avanzado) en una terminal real.

```bash
./gamebash.sh
```

| Juego | Comando | En qué consiste |
|---|---|---|
| Misiones | `./gamebash.sh misiones [N]` | 16 retos: grep, awk, sed, find, permisos, procesos, tar, join, redirecciones, scripts... |
| Quiz | `./gamebash.sh quiz` | 10 preguntas de un banco de 60, con repaso espaciado |
| Contrarreloj | `./gamebash.sh contrarreloj` | 8 retos de una línea de un banco de 24, 45 segundos cada uno |
| Aventura | `./gamebash.sh aventura` | *El servidor fantasma*: 10 capítulos de investigación, con guardado |

`./gamebash.sh puntos` muestra tu rango, tu racha y tus récords. En el menú, Enter te lleva al siguiente paso recomendado.

### Cómo te ayuda a aprender

- **Practicas de verdad:** las misiones validan el resultado, así que vale cualquier solución correcta.
- **Lección tras cada misión:** una solución de referencia y la idea clave.
- **Repaso espaciado:** cada pregunta acertada vuelve al cabo de 1, 3, 7, 14 y 30 días; las falladas, el mismo día.

### Órdenes

Dentro de las misiones y la aventura tienes estas órdenes: `mision` (repite el enunciado), `pista` (-20 puntos) y `abandonar`. En las misiones, además, `comprobar` y `reiniciar`; en la aventura, `resolver <clave>`.

### Seguridad

**No es un entorno aislado:** los comandos se ejecutan de verdad, con tus permisos. Cada partida usa una carpeta temporal que se borra al salir; no trabajes fuera de ella. Por eso el juego no arranca como root (salvo con `--permitir-root`; el quiz sí funciona).

### Requisitos

Linux o WSL con Bash 4 o superior y las herramientas habituales. En macOS harían falta un Bash más reciente y GNU coreutils; no está probado.

El progreso se guarda en `~/.local/share/gamebash/`.

### Pruebas

```bash
bash tests/test.sh
```
