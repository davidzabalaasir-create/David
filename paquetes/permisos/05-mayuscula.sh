# shellcheck shell=bash disable=SC2034
NOMBRE='La S mayúscula (bits sin efecto)'
TEXTO='Mira con  ls -l : aparece una S y una T MAYÚSCULAS. Significan que está el
permiso especial, pero falta la x de debajo, así que no funciona como debería.

Añade lo que falta para que queden así, sin perder el permiso especial:
  - lanzador:  -rwsr-xr-x
  - publica/:  drwxrwxrwt'
COMANDOS=('ls -l|una S o una T mayúscula: falta la x de debajo'
  'chmod a+x|añade la x a todos (a = all)'
  'chmod o+x|añade la x solo a otros')
PISTAS=('Lo que falta es la x: al lanzador, para todos; a publica/, solo para otros.'
  'chmod a+x lanzador   y   chmod o+x publica')
SOLUCION='chmod a+x lanzador
chmod o+x publica'
LECCION='Una S o una T mayúscula en ls es un aviso: casi siempre es un chmod mal hecho.'

preparar() {
  con_modo 4644 lanzador
  mkdir publica && chmod 1776 publica
}
comprobar() { tiene_modo lanzador 4755 && tiene_modo publica 1777; }
