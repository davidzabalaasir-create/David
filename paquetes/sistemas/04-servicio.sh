# shellcheck shell=bash disable=SC2034,SC2016
NOMBRE='Tu propio servicio (systemd)'
TEXTO='systemd arranca y vigila los servicios. Cada uno se describe en un archivo .service
con tres secciones: [Unit], [Service] e [Install].

Escribe web.service para que:
  - espere a la red:               After=network.target
  - ejecute /opt/web/servidor      (ExecStart)
  - lo haga como el usuario web    (User)
  - se reinicie si falla           (Restart=on-failure)
  - arranque con el sistema:       WantedBy=multi-user.target
Pon cada opción en su sección.'
COMANDOS=('nano web.service|escribe el archivo (o vim, el que prefieras)' '[Unit]|qué es y de qué depende (After, Description)' '[Service]|cómo se ejecuta (ExecStart, User, Restart)' '[Install]|cuándo se activa (WantedBy)')
PISTAS=('After va en [Unit]; ExecStart, User y Restart en [Service]; WantedBy en [Install].'
  'El archivo empieza así: [Unit], After=network.target, [Service], ExecStart=/opt/web/servidor... una cosa por línea.')
SOLUCION="cat > web.service << 'FIN'
[Unit]
Description=Servidor web
After=network.target

[Service]
ExecStart=/opt/web/servidor
User=web
Restart=on-failure

[Install]
WantedBy=multi-user.target
FIN"
LECCION='Los tuyos van en /etc/systemd/system. Tras cambiarlos: systemctl daemon-reload y systemctl enable --now web.'

preparar() { :; }
comprobar() {
  local q lista
  existe web.service || return 1
  # Cada opción, precedida de su sección.
  lista=$(limpio web.service | sed 's/ *= */=/' | awk '/^\[/ {s = $0; next} {print s $0}')
  for q in '[Unit]After=network.target' '[Service]ExecStart=/opt/web/servidor' '[Service]User=web' '[Service]Restart=on-failure' '[Install]WantedBy=multi-user.target'; do
    grep -qxF -- "$q" <<< "$lista" || { mal "Falta ${q#*]} en la sección ${q%%]*}]."; return 1; }
  done
}
