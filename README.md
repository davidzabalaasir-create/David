# David

## gamebash

Mini juegos para practicar comandos de Linux en una terminal real: desde cero hasta nivel avanzado.

```bash
./gamebash.sh
```

| Juego | Comando | En qué consiste |
|---|---|---|
| Primeros pasos | `./gamebash.sh inicio [N]` | 10 niveles guiados para empezar desde cero |
| Misiones | `./gamebash.sh misiones [N]` | 28 retos: grep, awk, sed, find, permisos, procesos, tar, inodos, scripts, redes y API... |
| Taller | `./gamebash.sh taller [N]` | 8 scripts con errores clásicos que tienes que arreglar |
| Quiz | `./gamebash.sh quiz` | 10 preguntas de un banco de 90, con repaso espaciado |
| Contrarreloj | `./gamebash.sh contrarreloj` | 8 retos de una línea de un banco de 24, 45 segundos cada uno |
| Aventura | `./gamebash.sh aventura` | *El servidor fantasma*: 10 capítulos de investigación, con guardado |
| Examen | `./gamebash.sh examen` | Simulacro de 30 minutos sin pistas, con nota y lista de repaso |
| Sesión diaria | `./gamebash.sh diario` | 5 preguntas y 3 retos, para jugar un rato cada día |

`./gamebash.sh puntos` muestra tu rango, tu racha, tus récords y tus logros. `./gamebash.sh chuleta [palabra]` muestra tus apuntes. En el menú, Enter te lleva al siguiente paso recomendado.

### Cómo te ayuda a aprender

- **Practicas de verdad:** las misiones validan el resultado, así que vale cualquier solución correcta.
- **Lección tras cada misión:** una solución de referencia y la idea clave.
- **Chuleta propia:** reúne las soluciones e ideas de lo que ya has resuelto, y puedes buscar en ella.
- **Repaso espaciado:** cada pregunta acertada vuelve al cabo de 1, 3, 7, 14 y 30 días; las falladas, el mismo día. Las misiones y el taller también vuelven, con datos nuevos.

### Órdenes

Dentro de las misiones, el taller y la aventura tienes estas órdenes: `mision` (repite el enunciado), `pista` (-20 puntos) y `abandonar`. En las misiones y el taller, además, `comprobar` y `reiniciar`; en la aventura, `resolver <clave>`.

### Seguridad

**No es un entorno aislado:** los comandos se ejecutan de verdad, con tus permisos. Cada partida usa una carpeta temporal que se borra al salir; no trabajes fuera de ella. Por eso el juego no arranca como root (salvo con `--permitir-root`; el quiz sí funciona).

### Requisitos

Linux o WSL con Bash 4 o superior y las herramientas habituales. Las misiones de red (23 a 27) necesitan además `python3`, `curl` y `ss` o `lsof`; usan un servidor que solo escucha en tu equipo. En macOS harían falta un Bash más reciente y GNU coreutils; no está probado.

El progreso se guarda en `~/.local/share/gamebash/`.

### Pruebas

```bash
bash tests/test.sh
```
