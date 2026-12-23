# shellcheck shell=bash
# Entorno común de las misiones de Git: aislado de tu configuración personal.
unset GIT_DIR GIT_WORK_TREE GIT_INDEX_FILE GIT_AUTHOR_NAME GIT_AUTHOR_EMAIL GIT_COMMITTER_NAME GIT_COMMITTER_EMAIL
if [[ -n ${GB_ESTADO:-} && -d $GB_ESTADO ]]; then
  export GIT_CONFIG_GLOBAL=$GB_ESTADO/gitconfig GIT_CONFIG_NOSYSTEM=1 GIT_CEILING_DIRECTORIES=$GB_TMP LESSHISTFILE=-
  if [[ ! -f $GIT_CONFIG_GLOBAL ]]; then
    printf '[user]\n\tname = Jugador\n\temail = jugador@example.com\n[init]\n\tdefaultBranch = main\n' > "$GIT_CONFIG_GLOBAL"
  fi
fi

crear_repo() { mkdir proyecto && cd proyecto && git init -q; }
guarda() { git add -A && git commit -qm "$1"; }
en_repo() {
  cd proyecto 2> /dev/null && git rev-parse -q --verify HEAD > /dev/null 2>&1 ||
    { mal 'No encuentro el repositorio en proyecto/, o no tiene commits.'; return 1; }
}
contenido() { git show "$1" 2> /dev/null; } # REVISIÓN:ARCHIVO
contiene() { git merge-base --is-ancestor "$1" main 2> /dev/null; } # ¿está en la historia de main?
# Repositorio remoto en servidor.git. Deja la ruta en SERVIDOR y entra en una copia
# de trabajo que el jugador no ve, para preparar la historia.
crear_servidor() {
  SERVIDOR=$PWD/servidor.git
  git init -q --bare "$SERVIDOR" && rm -rf "$GB_ESTADO/copia" && mkdir "$GB_ESTADO/copia" &&
    cd "$GB_ESTADO/copia" && git init -q
}
