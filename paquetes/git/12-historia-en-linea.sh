# shellcheck shell=bash disable=SC2034
NOMBRE='Una historia en línea recta (rebase)'
TEXTO='En proyecto/, la rama buscador tiene 2 commits, pero main ha avanzado desde que la
creaste. El equipo quiere una historia recta, sin commits de fusión.
  - Recoloca buscador para que parta de lo último de main.
  - Después, lleva main hasta buscador.
Al final, main debe tener todo el trabajo y ningún commit de fusión.'
PISTAS=('Desde buscador, git rebase main vuelve a aplicar tus commits sobre el último de main.'
  'git switch buscador, git rebase main, git switch main y git merge buscador (avanza sin crear un commit de fusión).')
SOLUCION="cd proyecto
git switch buscador
git rebase main
git switch main
git merge buscador"
LECCION='rebase reescribe tus commits, con otros hashes. Úsalo en ramas tuyas, no en las que ya comparten otros.'

preparar() {
  crear_repo
  echo 'inicio' > web.txt
  guarda 'Base'
  git switch -qc buscador
  echo 'caja de búsqueda' > caja.txt
  guarda 'Añade la caja de búsqueda'
  echo 'resultados' > resultados.txt
  guarda 'Muestra los resultados'
  git switch -q main
  echo 'aviso legal' > legal.txt
  guarda 'Añade el aviso legal'
  git rev-parse main > "$GB_ESTADO/main"
}
comprobar() {
  en_repo || return 1
  if [[ -d .git/rebase-merge || -d .git/rebase-apply ]]; then mal 'El rebase está a medias.'; return 1; fi
  contiene "$(< "$GB_ESTADO/main")" || { mal 'Se ha perdido o cambiado el commit de main. Usa "reiniciar".'; return 1; }
  [[ -z $(git rev-list --merges main) ]] || { mal 'main tiene un commit de fusión. Usa "reiniciar".'; return 1; }
  [[ $(git log --reverse --format=%s main) == $'Base\nAñade el aviso legal\nAñade la caja de búsqueda\nMuestra los resultados' ]] ||
    { mal 'main no tiene los 4 commits, uno detrás de otro.'; return 1; }
  [[ $(contenido main:caja.txt)$(contenido main:resultados.txt) == 'caja de búsquedaresultados' ]] ||
    { mal 'Falta trabajo de buscador en main.'; return 1; }
}
