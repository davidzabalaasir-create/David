#!/usr/bin/env bash
# Pruebas de jugar-en-docker.sh (necesita Docker): bash tests/contenedor.sh
# Usa una copia con otros nombres para no tocar tu imagen ni tu progreso.
RAIZ=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)
N=prueba-bg-$$
COPIA=$(mktemp -d "${TMPDIR:-/tmp}/bg copia.XXXXXX") || exit 1
trap 'docker rmi "$N" > /dev/null 2>&1; docker volume rm "$N" > /dev/null 2>&1; rm -rf "$COPIA"' EXIT
cp -R "$RAIZ"/{bashgames.sh,README.md,lib,juegos,paquetes} "$COPIA"/ || exit 1
sed "s/^IMAGEN=.*/IMAGEN=$N/; s/^VOLUMEN=.*/VOLUMEN=$N/" "$RAIZ/jugar-en-docker.sh" > "$COPIA/jugar-en-docker.sh"
find "$COPIA" -type f -exec chmod 600 {} + # como si viniera de un ZIP sin permisos

ok=0 ko=0
espera() { # DESCRIPCIÓN PATRÓN TEXTO
  if grep -qE "$2" <<< "$3"; then ok=$((ok + 1)); else ko=$((ko + 1)); printf 'FALLO: %s\n%s\n' "$1" "$3"; fi
}
juega() { bash "$COPIA/jugar-en-docker.sh" "$@" 2>&1; }

espera "arranca" 'BASHGAMES' "$(juega puntos)"
salida=$(printf '%s\n' 'echo "soy:$(id -un)"' 'echo "red:$(ls /sys/class/net | tr "\n" " ")"' "ls '$COPIA' '$HOME/.ssh' > /dev/null 2>&1 || echo aislado" \
  'mv informe.txt documentos/' "$(bash -c "source '$RAIZ/juegos/inicio.sh'; printf %s \"\${I_SOLUCIONES[1]}\"")" comprobar abandonar | juega inicio 1)
espera "no es root" 'soy:jugador' "$salida"
espera "sin red" 'red:lo $' "$salida"
espera "no ve tus archivos" '^(.*\$ )?aislado' "$salida"
espera "se puede completar un nivel" 'Paso 1 completado' "$salida"
espera "conserva el progreso" 'Primeros pasos.* 1/10' "$(juega puntos)"
espera "sugiere la orden correcta" 'bash jugar-en-docker.sh examen' "$(juega certificado Ana)"
docker run --rm --entrypoint sh -v "$N:/d" "$N" -c 'echo "examen 90" >> /d/puntos'
juega certificado Ana > /dev/null
espera "el certificado se puede sacar" 'Ana' "$(docker run --rm --entrypoint cat -v "$N:/d:ro" "$N" /d/certificado-bashgames.html 2>&1)"
espera "--quitar borra la imagen" 'progreso sigue guardado' "$(juega --quitar)"
espera "--quitar conserva el progreso" "$N" "$(docker volume ls -q)"

echo "Pruebas del contenedor: $ok correctas, $ko fallidas"
((ko == 0))
