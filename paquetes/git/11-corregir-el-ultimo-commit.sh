# shellcheck shell=bash disable=SC2034
NOMBRE='Corregir el último commit (amend)'
TEXTO='En proyecto/, tu último commit tiene dos fallos: el mensaje dice "Añade el
formulraio" y se te olvidó incluir validar.txt, que está en la carpeta.
Corrígelo SIN crear otro commit: debe quedar uno solo, con los dos archivos y el
mensaje "Añade el formulario". Aún no lo has enviado a nadie, así que puedes.'
PISTAS=('git commit --amend sustituye el último commit por uno nuevo, con lo que hayas añadido con git add.'
  'git add validar.txt y git commit --amend -m "Añade el formulario"')
SOLUCION="cd proyecto
git add validar.txt
git commit --amend -m 'Añade el formulario'"
LECCION='amend no edita: crea un commit nuevo, con otro hash. Por eso no conviene usarlo con algo que ya has enviado.'

preparar() {
  crear_repo
  echo '<h1>Tienda</h1>' > index.html
  guarda 'Página de inicio'
  git rev-parse HEAD > "$GB_ESTADO/base"
  echo '<form></form>' > formulario.html
  guarda 'Añade el formulraio'
  echo 'el correo es obligatorio' > validar.txt
}
comprobar() {
  en_repo || return 1
  contiene "$(< "$GB_ESTADO/base")" || { mal 'Se ha perdido el primer commit. Usa "reiniciar".'; return 1; }
  [[ $(git rev-list --count main) == 2 ]] || { mal "main debe tener 2 commits y tiene $(git rev-list --count main)."; return 1; }
  [[ $(git log -1 --format=%s main) == 'Añade el formulario' ]] || { mal 'El mensaje del último commit no es el que se pide.'; return 1; }
  [[ $(contenido main:validar.txt) == 'el correo es obligatorio' ]] || { mal 'validar.txt no está en el commit.'; return 1; }
  [[ $(contenido main:formulario.html) == '<form></form>' ]] || { mal 'Falta formulario.html en el commit.'; return 1; }
}
