# shellcheck shell=bash disable=SC2034
NOMBRE='El relevo de cron (temporizadores)'
TEXTO='systemd también lanza tareas a su hora, con un archivo .timer. Ya existe
copia.service, que hace la copia. Escribe copia.timer para que:
  - la lance cada día a las 03:30     (OnCalendar, en [Timer])
  - si el equipo estaba apagado a esa hora, la haga al encenderse (Persistent=true)
  - arranque con el sistema:          WantedBy=timers.target, en [Install]
OnCalendar se escribe así: AÑO-MES-DÍA HORA:MINUTO:SEGUNDO, con * para "todos".'
COMANDOS=('cat copia.service|mira qué hace el servicio que vas a lanzar' 'nano copia.timer|escribe el archivo (o vim, el que prefieras)' '[Timer]|cuándo se lanza (OnCalendar, Persistent)' '[Install]|cuándo se activa (WantedBy)')
PISTAS=('Cada día es *-*-*, y detrás va la hora: 03:30:00.'
  'Cinco líneas: [Timer], OnCalendar=*-*-* 03:30:00, Persistent=true, [Install] y WantedBy=timers.target')
SOLUCION="cat > copia.timer << 'FIN'
[Unit]
Description=Copia de seguridad diaria

[Timer]
OnCalendar=*-*-* 03:30:00
Persistent=true

[Install]
WantedBy=timers.target
FIN"
LECCION='El .timer lanza el .service del mismo nombre. systemctl enable --now copia.timer lo activa y systemctl list-timers dice cuándo toca.'

preparar() {
  printf '%s\n' '[Unit]' 'Description=Copia de seguridad' '' '[Service]' 'Type=oneshot' 'ExecStart=/opt/copia.sh' > copia.service
}
comprobar() {
  local lista cuando
  existe copia.timer || return 1
  lista=$(limpio copia.timer | sed 's/ *= */=/' | awk '/^\[/ {s = $0; next} {print s $0}')
  cuando=$(sed -n 's/^\[Timer\]OnCalendar=//p' <<< "$lista")
  [[ $cuando =~ ^((\*-)?\*-\*\ )?0?3:30(:00?)?$ ]] || { mal 'OnCalendar, en [Timer], no es cada día a las 03:30.'; return 1; }
  grep -qxE '\[Timer\]Persistent=(true|yes|on|1)' <<< "$lista" || { mal 'Falta Persistent=true en la sección [Timer].'; return 1; }
  grep -qxF '[Install]WantedBy=timers.target' <<< "$lista" || { mal 'Falta WantedBy=timers.target en la sección [Install].'; return 1; }
}
