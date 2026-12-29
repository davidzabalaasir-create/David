# David

## BashGames

Mini juegos para aprender Linux en una terminal de verdad: desde cero hasta nivel avanzado.

![Una partida: del puerto a resolver un conflicto de Git y subir de rango](docs/demo.gif)

1. [Descarga el ZIP](https://github.com/davidzabalaasir-create/bashgames/releases/latest/download/bashgames.zip) y descomprímelo.
2. Abre una terminal en la carpeta `bashgames`.
3. Arranca el juego:

```bash
bash bashgames.sh
```

Muévete con las flechas y Enter, o escribe el número. `q` vuelve atrás.

| | Juego | Comando | En qué consiste |
|---|---|---|---|
| **Aprender** | Primeros pasos | `inicio [N]` | 10 niveles guiados para empezar desde cero |
| | Misiones | `misiones [N]` | 28 retos: grep, awk, sed, find, procesos, tar, scripts, redes y API... |
| | Permisos especiales | `permisos [N]` | 8 misiones de SUID, SGID, sticky bit y umask |
| | Administrar sistemas | `sistemas [N]` | 12 misiones: cuentas, grupos, cron, systemd, registros, sudo, logrotate, discos, nginx y memoria |
| | SSH y cortafuegos | `seguridad [N]` | 8 misiones: claves, authorized_keys, config, known_hosts, sshd, intrusos e iptables |
| | Git | `git [N]` | 12 misiones: ramas, conflictos, reflog, revert, bisect, stash, push, pull, rebase... |
| | Docker | `docker [N]` | 12 misiones: contenedores, imágenes, volúmenes, redes, seguridad y Docker Compose |
| | Taller | `taller [N]` | 8 scripts con errores clásicos que tienes que arreglar |
| **Jugar** | Modo historia | `historia` | Una campaña de 8 capítulos que une todos los juegos y se va desbloqueando |
| | Quiz | `quiz` | 10 preguntas de un banco de 145, con repaso espaciado |
| | Contrarreloj | `contrarreloj` | 8 retos de una línea de un banco de 48, 45 segundos cada uno |
| | El servidor fantasma | `aventura 1` | 10 capítulos de investigación, con guardado |
| | El faro apagado | `aventura 2` | 6 capítulos de redes y scripts, con guardado |
| | La puerta trasera | `aventura 3` | 8 capítulos: investiga un ataque por SSH y ciérralo |
| | Reto del día | `reto` | 3 preguntas y 2 retos, iguales para todos, con un resultado para compartir |
| | Simulacro de avería | `averia` | Una tienda que no arranca, con 9 causas posibles y 10 minutos para dar con ella |
| | Duelo | `duelo` | Dos personas por turnos, con los mismos retos |
| **Progreso** | Sesión diaria | `diario` | 5 preguntas y 3 retos, para jugar un rato cada día |
| | Repaso de fallos | `fallos` | Lo que has fallado, hasta que lo domines, y los niveles que superaste con pistas |
| | Examen | `examen` | Simulacro de 30 minutos sin ayudas, con nota y lista de repaso |
| | Progreso y logros | `puntos` | Tu rango, racha, récords y logros |
| | Certificado | `certificado [nombre]` | Tu diploma en HTML, para imprimir. Hay que aprobar el examen |
| | Chuleta | `chuleta [palabra]` | Las soluciones e ideas de lo que ya has resuelto |
| | Diccionario | `comandos [palabra]` | Qué hace cada comando |
| | Ajustes | `ajustes` | Cuatro temas de color y animaciones sí o no |
| **Crear** | Tus misiones | `mias` | Crea, prueba y comparte tus propias misiones |

Cada comando va detrás de `bash bashgames.sh`, por ejemplo `bash bashgames.sh git 3`. En el menú, Enter te lleva al siguiente paso recomendado.

### Punta Negra

La portada es el puerto donde transcurre la historia, y cambia contigo: cada nivel superado acerca la siguiente luz de los edificios, y el faro vuelve a girar al terminar *El faro apagado*. La escena aparece en terminales de al menos 74 columnas y 23 filas.

Durante una partida, el prompt es tu marcador: qué juegas, las estrellas que conservas, el tiempo que llevas y el código de error si falla la última orden. Al superar un nivel ves tu mejor tiempo, y al subir de rango, Elvira te lo hace saber.

Si prefieres una pantalla quieta, quita las animaciones en `ajustes` o arranca con `GB_SIN_ANIMACIONES=1`. Con `NO_COLOR=1` no hay colores. Los temas Fósforo, Ámbar y Neón están pensados para fondos oscuros.

![Portada, misión, ajustes y final de partida](docs/captura.png)

### Jugar en Docker (lo más seguro)

```bash
bash jugar-en-docker.sh            # igual que bashgames.sh, dentro de un contenedor
bash jugar-en-docker.sh --quitar   # borra la imagen y conserva tu progreso
```

El contenedor no tiene red, ni privilegios, ni acceso a tus archivos: si te equivocas, solo se estropea él. La primera vez descarga unos 100 MB. El progreso se guarda en el volumen `progreso-bashgames`, separado del que tengas fuera. Lo único que no se puede jugar ahí son las misiones de Docker.

Para sacar tu certificado:

```bash
docker run --rm --entrypoint cat -v progreso-bashgames:/d:ro bashgames /d/certificado-bashgames.html > certificado.html
```

### Instalar

```bash
./instalar.sh            # instala o actualiza, sin root
./instalar.sh --quitar   # desinstala y conserva tu progreso
```

Después basta con escribir `bashgames` en cualquier carpeta, y el tabulador completa los juegos (con el paquete `bash-completion`). Se instala en `~/.local/lib/bashgames`; no modifica tu `.bashrc` ni toca nada que no haya creado.

### Cómo te ayuda a aprender

- **Comandos explicados:** cada nivel empieza con una lista de los comandos que te servirán y qué hace cada uno.
- **Practicas de verdad:** las misiones validan el resultado, así que vale cualquier solución correcta.
- **Lección tras cada misión:** una solución de referencia y la idea clave.
- **Repaso espaciado:** cada pregunta acertada vuelve al cabo de 1, 3, 7, 14 y 30 días; las falladas, el mismo día. Las misiones también vuelven, con datos nuevos.

### Órdenes

Dentro de una partida: `mision` (repite el enunciado), `comandos` (la lista explicada), `pista` (-20 puntos) y `abandonar`. En las misiones y el taller, además, `comprobar` y `reiniciar`; en las aventuras, `resolver <clave>`.

### Crea tus misiones

```bash
bash bashgames.sh mias nueva mis-gatos    # crea un ejemplo que ya funciona
bash bashgames.sh mias probar mis-gatos   # comprueba que tiene solución
bash bashgames.sh mias mis-gatos          # juégala
bash bashgames.sh mias instalar ARCHIVO   # añade la de otra persona
```

El ejemplo explica cada parte. Las misiones de Git, Docker, sistemas, seguridad y permisos (`paquetes/`) usan el mismo formato.

### Seguridad

**Fuera de Docker no hay aislamiento:** los comandos se ejecutan de verdad, con tus permisos. Cada partida usa una carpeta temporal que se borra al salir; no trabajes fuera de ella. Por eso el juego no arranca como root (salvo con `--permitir-root`; el quiz sí funciona).

**Las misiones de administración** trabajan con copias de los archivos del sistema: no tocan tus usuarios, servicios ni discos.

**Las misiones de SSH y cortafuegos** no abren conexiones ni tocan tu cortafuegos: las reglas se prueban con un simulador. Dentro de la partida, `ssh-keygen` exige `-f` para no escribir en tu `~/.ssh` real.

**Las misiones de Docker** crean contenedores, imágenes, redes y volúmenes reales, todos con nombres `bashgames-*`. Al empezar y al salir se borra todo lo que se llame así; no uses ese prefijo para lo tuyo.

**Una misión de otra persona es un programa:** léela antes de instalarla. `mias instalar` te la enseña y pide confirmación.

### Requisitos

Linux o WSL con Bash 4 o superior y las herramientas habituales. Las misiones de Git necesitan `git`. Tres de las de SSH, `openssh-client`. Las de Docker, el servicio en marcha y que tu usuario pueda usarlo; la primera vez descargan la imagen `alpine` (unos 4 MB), que se queda instalada. Las 9 a 12 usan Docker Compose 2. Las de red (23 a 27) y *El faro apagado* necesitan `python3`, `curl` y `ss` o `lsof`; usan servidores que solo escuchan en tu equipo. En macOS hacen falta un Bash más reciente y las herramientas GNU: `brew install bash coreutils findutils gawk gnu-sed gnu-tar grep`, con sus carpetas `gnubin` al principio del `PATH`.

El progreso y tus misiones se guardan en `~/.local/share/bashgames/`. Si jugabas cuando se llamaba gamebash, tu progreso se copia solo la primera vez.

### Pruebas

```bash
bash tests/test.sh
bash tests/instalar.sh
bash tests/ui.sh
bash tests/docker.sh       # estas dos, solo con Docker en marcha
bash tests/contenedor.sh
```

GitHub las ejecuta con cada cambio, en Linux y en macOS (`.github/workflows/pruebas.yml`).

### Licencia

© 2026 David Zabala. Publicado bajo licencia [MIT](LICENSE).
