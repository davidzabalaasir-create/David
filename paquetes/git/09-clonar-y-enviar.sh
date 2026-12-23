# shellcheck shell=bash disable=SC2034
NOMBRE='Llevar tu trabajo al servidor (clone y push)'
TEXTO='servidor.git hace de GitHub: es un repositorio remoto, aunque esté en tu carpeta.
  - Clónalo en una carpeta llamada proyecto.
  - Añade a tareas.txt la línea: probar el pago
  - Guárdalo en un commit en main y envíalo al servidor.
Un commit que no se envía solo existe en tu equipo.'
PISTAS=('git clone ORIGEN CARPETA descarga el repositorio. Tras el commit, git push lo envía.'
  'git clone servidor.git proyecto, entra, echo "probar el pago" >> tareas.txt, git commit -am "..." y git push')
SOLUCION="git clone servidor.git proyecto
cd proyecto
echo 'probar el pago' >> tareas.txt
git commit -am 'Añade la prueba del pago'
git push"
LECCION='El clon recuerda de dónde viene con el nombre origin (git remote -v). git status te dice si tienes commits sin enviar.'

preparar() {
  crear_servidor
  printf 'revisar el logo\ncorregir el menú\n' > tareas.txt
  guarda 'Lista de tareas'
  git push -q "$SERVIDOR" main
}
comprobar() {
  local servidor=$PWD/servidor.git tareas
  en_repo || return 1
  tareas=$(contenido main:tareas.txt)
  [[ $tareas == $'revisar el logo\ncorregir el menú\nprobar el pago' ]] ||
    { mal 'tareas.txt no está como se pide en ningún commit de main.'; return 1; }
  [[ $(git -C "$servidor" show main:tareas.txt 2> /dev/null) == "$tareas" ]] ||
    { mal 'El commit está en tu copia, pero no ha llegado al servidor.'; return 1; }
}
