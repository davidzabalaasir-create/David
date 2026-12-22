# shellcheck shell=bash
# Certificado final: una página HTML en la carpeta actual, lista para imprimir.

escapar_html() {
  local t=$1
  t=${t//&/\&amp;} t=${t//</\&lt;} t=${t//>/\&gt;} t=${t//\"/\&quot;}
  echo "$t"
}

fecha_larga() {
  local meses=('' enero febrero marzo abril mayo junio julio agosto septiembre octubre noviembre diciembre) d m a
  read -r d m a < <(date '+%d %m %Y')
  echo "$((10#$d)) de ${meses[10#$m]} de $a"
}

hacer_certificado() { # [NOMBRE]
  local nombre=${1:-} archivo=$PWD/certificado-bashgames.html nota niveles=0 total=0 r i logros=0 estrella marca='<!-- certificado de BashGames -->'
  nota=$(leer_punto examen)
  if ((nota < 50)); then
    mal "Para conseguirlo tienes que aprobar el examen (50 o más). Tu mejor nota: $nota."
    echo "Prepárate y preséntate con: ./bashgames.sh examen"
    return 1
  fi
  # Solo se sobrescribe un certificado anterior, nunca otro archivo.
  if [[ -e $archivo ]] && ! grep -qF "$marca" "$archivo"; then
    mal "Ya existe otro archivo en $archivo. Muévelo o ejecútame desde otra carpeta."
    return 1
  fi
  if [[ ! -w $PWD ]]; then mal "No puedo escribir en $PWD. Ejecútame desde otra carpeta."; return 1; fi
  if [[ -z $nombre ]]; then read -r -p '¿A nombre de quién? ' nombre || { echo; return 1; }; fi
  if [[ -z ${nombre//[[:space:]]/} ]]; then mal "Hace falta un nombre."; return 1; fi
  for r in "inicio $TOTAL_INICIO" "mision $TOTAL_MISIONES" "permisos $TOTAL_PERMISOS" "sistemas $TOTAL_SISTEMAS" "seguridad $TOTAL_SEGURIDAD" "git $TOTAL_GIT" "docker $TOTAL_DOCKER" "taller $TOTAL_TALLER"; do
    contar_hechos "${r% *}" "${r#* }"
    niveles=$((niveles + HECHOS)) total=$((total + ${r#* }))
  done
  guardar certificado 1
  calcular_rango
  calcular_logros
  for i in "${CUMPLIDOS[@]}"; do logros=$((logros + i)); done
  estrella=$(estrellas $((nota >= 90 ? 100 : nota >= 70 ? 80 : 50)))
  if ! cat > "$archivo" <<FIN_HTML
<!DOCTYPE html>
$marca
<html lang="es">
<meta charset="utf-8">
<meta name="viewport" content="width=device-width">
<title>Certificado de BashGames</title>
<style>
  @page { size: A4 landscape; margin: 0 }
  * { box-sizing: border-box; -webkit-print-color-adjust: exact; print-color-adjust: exact }
  body { margin: 0; min-height: 100vh; display: grid; place-items: center; background: #11121a; color: #c0caf5; font: 18px/1.5 ui-monospace, "DejaVu Sans Mono", Menlo, Consolas, monospace }
  main { width: min(1000px, 94vw); margin: 3vh 0; padding: clamp(24px, 5vw, 56px); background: #1a1b26; border: 2px solid #7dcfff; border-radius: 14px; text-align: center }
  .orden { color: #9ece6a; text-align: left; margin: 0 0 32px }
  h1 { margin: 0; font-size: 20px; font-weight: 400 }
  .nombre { margin: 12px 0; font-size: clamp(28px, 5vw, 46px); font-weight: 700; color: #7dcfff; overflow-wrap: anywhere }
  .estrellas { font-size: 32px; color: #e0af68 }
  dl { display: flex; flex-wrap: wrap; justify-content: center; gap: 16px 48px; margin: 28px 0 }
  dt { font-size: 14px; color: #9aa3c4 } dd { margin: 0; font-size: 24px; font-weight: 700 }
  footer { font-size: 13px; color: #9aa3c4 }
</style>
<main>
  <p class="orden">\$ ./bashgames.sh certificado</p>
  <h1>Este certificado reconoce a</h1>
  <p class="nombre">$(escapar_html "$nombre")</p>
  <p>por aprobar el examen de BashGames, resolviendo problemas de Linux en una terminal de verdad.</p>
  <p class="estrellas">$estrella</p>
  <dl>
    <div><dt>Examen</dt><dd>$nota/100</dd></div>
    <div><dt>Rango</dt><dd>$RANGO</dd></div>
    <div><dt>Niveles</dt><dd>$niveles/$total</dd></div>
    <div><dt>Logros</dt><dd>$logros/${#LOGROS[@]}</dd></div>
  </dl>
  <footer>$(fecha_larga) · Certificado personal de aprendizaje, sin validez oficial</footer>
</main>
</html>
FIN_HTML
  then
    mal "No he podido guardar el certificado."
    return 1
  fi
  titulo "Certificado de $nombre"
  printf '  %s%s%s  Examen %d/100 · %s · %d/%d niveles\n\n' "$AMARILLO" "$estrella" "$FIN" "$nota" "$RANGO" "$niveles" "$total"
  bien "Guardado en $archivo"
  echo "Ábrelo con el navegador. Desde ahí puedes imprimirlo o guardarlo como PDF."
}
