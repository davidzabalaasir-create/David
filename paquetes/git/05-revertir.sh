# shellcheck shell=bash disable=SC2034
NOMBRE='Deshacer sin borrar la historia (revert)'
TEXTO='En proyecto/, el commit "Aplica el descuento" puso el precio a 0. Ya está
publicado, así que no puedes reescribir la historia.
Deshaz ese cambio con un commit NUEVO, sin perder los posteriores.'
PISTAS=('git log --oneline te da su hash. git revert crea un commit con el cambio contrario.'
  'git revert --no-edit HASH')
SOLUCION="cd proyecto
git revert --no-edit \"\$(git log --format=%h --grep=descuento)\""
LECCION='En ramas compartidas, revert; reset y rebase, solo para lo que aún no has publicado.'

preparar() {
  crear_repo
  echo 100 > precio.txt
  guarda 'Precio inicial'
  echo 0 > precio.txt
  guarda 'Aplica el descuento'
  echo manual > manual.txt
  guarda 'Añade el manual'
  echo ayuda > ayuda.txt
  guarda 'Añade la ayuda'
  git rev-parse HEAD > "$GB_ESTADO/original"
}
comprobar() {
  en_repo || return 1
  contiene "$(< "$GB_ESTADO/original")" || { mal 'Has reescrito la historia publicada. Usa "reiniciar".'; return 1; }
  [[ $(contenido main:precio.txt) == 100 ]] || { mal 'En main, el precio todavía no es 100.'; return 1; }
  [[ $(contenido main:manual.txt) == manual && $(contenido main:ayuda.txt) == ayuda ]] || { mal 'Se han perdido cambios posteriores.'; return 1; }
}
