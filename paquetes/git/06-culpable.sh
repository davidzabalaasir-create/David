# shellcheck shell=bash disable=SC2034,SC2016
NOMBRE='¿Quién lo rompió? (bisect)'
TEXTO='En proyecto/ hay 40 commits, y en alguno se rompió suma.sh. La etiqueta "buena"
marca un commit en el que funcionaba, y ./prueba.sh termina con 0 si todo va bien.
Encuentra el commit que lo rompió y guarda su hash en culpable.txt, en la carpeta
inicial (fuera de proyecto/).'
PISTAS=('git bisect busca por mitades: con 40 commits bastan unas 6 pruebas.'
  'git bisect start HEAD buena, y después git bisect run ./prueba.sh')
SOLUCION='cd proyecto
git bisect start HEAD buena
git bisect run ./prueba.sh
git rev-parse refs/bisect/bad > ../culpable.txt
git bisect reset'
LECCION='bisect encuentra el fallo entre 1000 commits en unas 10 pruebas. Con commits pequeños es aún más útil.'

preparar() {
  local i roto=$((RANDOM % 25 + 10))
  crear_repo
  echo 'echo $(($1 + $2))' > suma.sh
  printf '#!/bin/bash\n[ "$(bash suma.sh 2 3)" = 5 ]\n' > prueba.sh
  chmod +x prueba.sh
  guarda 'Cambio 1'
  git tag buena
  for ((i = 2; i <= 40; i++)); do
    echo "línea $i" >> notas.txt
    if ((i == roto)); then echo 'echo $(($1 - $2))' > suma.sh; fi
    guarda "Cambio $i"
    if ((i == roto)); then git rev-parse HEAD > "$GB_ESTADO/culpable"; fi
  done
}
comprobar() {
  local hash
  [[ -f culpable.txt ]] || { mal 'No encuentro culpable.txt en la carpeta inicial.'; return 1; }
  hash=$(awk 'NR == 1 {print $1}' culpable.txt)
  en_repo || return 1
  [[ $hash =~ ^[0-9a-f]{4,40}$ && $(git rev-parse -q --verify "$hash^{commit}" 2> /dev/null) == "$(< "$GB_ESTADO/culpable")" ]] ||
    { mal 'Ese no es el commit culpable.'; return 1; }
}
