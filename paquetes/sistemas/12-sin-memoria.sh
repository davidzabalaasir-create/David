# shellcheck shell=bash disable=SC2034,SC2016
NOMBRE='Se acabó la memoria (OOM killer)'
TEXTO='Hay programas que desaparecen sin dejar error en sus registros. Cuando no queda
memoria, el núcleo de Linux elige un proceso y lo mata. nucleo.txt es la salida de
dmesg, donde queda escrito así:
    Out of memory: Killed process 812 (NOMBRE) total-vm:9000kB, anon-rss:7000kB, ...
anon-rss es la memoria que ocupaba de verdad; total-vm, solo la que había pedido.
Quien aparece en "invoked oom-killer" pidió memoria en mal momento: no es el muerto.

Guarda en muertos.txt cada programa matado y su anon-rss, sin kB, de más a menos.
Ejemplo de línea:  informes 7000'
COMANDOS=("sed -nE 's/.../\\1 \\2/p'|saca de cada línea solo los trozos entre paréntesis" 'grep|muestra las líneas que coinciden' 'sort -k2,2nr|ordena por la segunda columna, como número y al revés')
PISTAS=('Solo cuentan las líneas con "Killed process". Con sed -nE, captura el nombre y el número de anon-rss.'
  "sed -nE 's/.*Killed process [0-9]+ \\(([^)]+)\\).*anon-rss:([0-9]+)kB.*/\\1 \\2/p' nucleo.txt | sort -k2,2nr")
SOLUCION="sed -nE 's/.*Killed process [0-9]+ \\(([^)]+)\\).*anon-rss:([0-9]+)kB.*/\\1 \\2/p' nucleo.txt | sort -k2,2nr > muertos.txt"
LECCION='En un servicio de systemd, MemoryMax=500M pone un tope: si se pasa, cae él y no el resto del equipo.'

preparar() {
  local i n=0 t=100 pid rss orden
  barajar informes buscador miniaturas correo indexador copias
  # 4 muertos con cifras distintas, desordenados; los otros 2 solo piden memoria.
  local nombres=("${BARAJADO[@]}")
  barajar 0 1 2 3
  orden=("${BARAJADO[@]}")
  {
    for i in "${orden[@]}"; do
      pid=$((RANDOM % 9000 + 1000)) rss=$(((i + 1) * 90000 + RANDOM % 50000)) t=$((t + 40))
      echo "[$t.10] eth0: link up"
      echo "[$t.20] ${nombres[4 + n % 2]} invoked oom-killer: gfp_mask=0x140dca, order=0"
      echo "[$t.31] Out of memory: Killed process $pid (${nombres[i]}) total-vm:$((2000000 - rss))kB, anon-rss:${rss}kB, file-rss:$((RANDOM % 900 + 100))kB, shmem-rss:0kB"
      echo "[$t.45] oom_reaper: reaped process $pid (${nombres[i]}), now anon-rss:0kB, file-rss:0kB, shmem-rss:0kB"
      echo "${nombres[i]} $rss" >> "$GB_ESTADO/sin_orden"
      n=$((n + 1))
    done
  } > nucleo.txt
  sort -k2,2nr "$GB_ESTADO/sin_orden" > "$GB_ESTADO/esperado"
  rm "$GB_ESTADO/sin_orden"
}
comprobar() {
  existe muertos.txt || return 1
  [[ $(awk 'NF {$1 = $1; print}' muertos.txt) == "$(< "$GB_ESTADO/esperado")" ]] || { mal 'muertos.txt no es correcto.'; return 1; }
}
