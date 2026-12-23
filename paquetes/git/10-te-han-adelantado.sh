# shellcheck shell=bash disable=SC2034
NOMBRE='Te han adelantado (pull)'
TEXTO='En proyecto/ tienes un commit listo para enviar. Pero Eva ha enviado otro antes, y
el servidor rechaza tu git push: perdería el suyo.
Trae el trabajo de Eva, únelo con el tuyo y envíalo. En la rama main del servidor
deben quedar los dos commits. Nada de --force: borraría el de Eva.'
PISTAS=('git pull trae lo nuevo y lo une. Como las dos historias se han separado, pide elegir: --rebase o --no-rebase.'
  'git pull --rebase pone tu commit detrás del de Eva. Después, git push ya funciona.')
SOLUCION="cd proyecto
git pull --rebase
git push"
LECCION='git push --force pisa lo que haya en el servidor. Si algún día lo necesitas en una rama tuya, usa --force-with-lease.'

preparar() {
  local juego=$PWD
  crear_servidor
  echo 'version=1' > app.txt
  guarda 'Base'
  git push -q "$SERVIDOR" main
  git clone -q "$SERVIDOR" "$juego/proyecto"
  echo 'Teléfono: 555 0101' > contacto.txt
  git add -A
  git -c user.name=Eva commit -qm 'Añade el contacto'
  git push -q "$SERVIDOR" main
  git rev-parse HEAD > "$GB_ESTADO/eva"
  cd "$juego/proyecto" || return 1
  echo 'Abrimos de 9 a 18' > horario.txt
  guarda 'Añade el horario'
}
comprobar() {
  local servidor=$PWD/servidor.git
  en_repo || return 1
  git -C "$servidor" merge-base --is-ancestor "$(< "$GB_ESTADO/eva")" main 2> /dev/null ||
    { mal 'El commit de Eva ha desaparecido del servidor. Usa "reiniciar".'; return 1; }
  [[ $(git -C "$servidor" show main:horario.txt 2> /dev/null) == 'Abrimos de 9 a 18' ]] ||
    { mal 'Tu commit todavía no está en el servidor.'; return 1; }
  [[ $(git -C "$servidor" show main:contacto.txt 2> /dev/null) == 'Teléfono: 555 0101' ]] ||
    { mal 'Falta contacto.txt, el archivo de Eva.'; return 1; }
}
