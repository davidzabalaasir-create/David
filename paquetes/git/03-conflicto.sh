# shellcheck shell=bash disable=SC2034
NOMBRE='Resolver un conflicto (merge)'
TEXTO='En proyecto/, las ramas main y tema cambian la misma línea de config.txt.
Fusiona tema en main y resuelve el conflicto para que quede así:
    color=verde
    tamano=20
(el color de tema y el tamaño de main). No deben quedar marcas de conflicto.'
PISTAS=('Tras git merge tema, abre config.txt: Git marca las dos versiones. Deja solo lo que quieres.'
  'Cuando el archivo esté bien: git add config.txt y git commit')
SOLUCION="cd proyecto
git merge tema
printf 'color=verde\ntamano=20\n' > config.txt
git add config.txt
git commit -m 'Fusiona tema'"
LECCION='Un conflicto no es un error: es Git pidiéndote que decidas. git merge --abort lo deja todo como estaba.'

preparar() {
  crear_repo
  printf 'color=azul\ntamano=10\n' > config.txt
  guarda 'Base'
  git switch -qc tema
  printf 'color=verde\ntamano=10\n' > config.txt
  guarda 'Color verde'
  git switch -q main
  printf 'color=rojo\ntamano=20\n' > config.txt
  guarda 'Color rojo y más tamaño'
  git rev-parse main > "$GB_ESTADO/main"
  git rev-parse tema > "$GB_ESTADO/tema"
}
comprobar() {
  en_repo || return 1
  if [[ -f .git/MERGE_HEAD ]]; then mal 'La fusión está a medias: falta el commit.'; return 1; fi
  contiene "$(< "$GB_ESTADO/tema")" || { mal 'tema no está fusionada en main.'; return 1; }
  contiene "$(< "$GB_ESTADO/main")" || { mal 'Se ha perdido el commit de main. Usa "reiniciar".'; return 1; }
  [[ $(contenido main:config.txt) == $'color=verde\ntamano=20' ]] || { mal 'config.txt no ha quedado como se pide.'; return 1; }
}
