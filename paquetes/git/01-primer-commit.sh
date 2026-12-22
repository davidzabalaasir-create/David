# shellcheck shell=bash disable=SC2034
NOMBRE='Tu primer commit (init, add y .gitignore)'
TEXTO='La carpeta proyecto/ todavía no es un repositorio.
  - Conviértela en uno.
  - Crea un .gitignore para que secreto.env NUNCA se guarde.
  - Haz un commit con todo lo demás, incluido el .gitignore.'
PISTAS=('git init crea el repositorio. .gitignore es un archivo de texto con un nombre por línea.'
  'echo secreto.env > .gitignore, después git add . y git commit -m "Primer commit"')
SOLUCION='cd proyecto
git init
echo secreto.env > .gitignore
git add .
git commit -m "Primer commit"'
LECCION='Crea el .gitignore ANTES del primer commit: lo que entra en la historia cuesta mucho sacarlo.'

preparar() {
  mkdir proyecto
  echo 'echo hola' > proyecto/app.sh
  echo 'Mi proyecto' > proyecto/leeme.txt
  echo "CLAVE=$RANDOM" > proyecto/secreto.env
}
comprobar() {
  local f
  [[ -d proyecto/.git ]] || { mal 'proyecto/ aún no es un repositorio.'; return 1; }
  en_repo || return 1
  if [[ -n $(git log --all --format=%h -- secreto.env) ]]; then
    mal 'secreto.env está en la historia. Usa "reiniciar".'
    return 1
  fi
  for f in app.sh leeme.txt .gitignore; do
    contenido "HEAD:$f" > /dev/null || { mal "Falta $f en el commit."; return 1; }
  done
  [[ -f secreto.env ]] || { mal 'secreto.env debe seguir en la carpeta.'; return 1; }
  git check-ignore -q secreto.env || { mal 'Git todavía no ignora secreto.env.'; return 1; }
}
