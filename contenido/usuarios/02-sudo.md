---
titulo: Repartir permisos con sudo
resumen: visudo y el mínimo privilegio.
---

`sudo` ejecuta un comando como administrador y deja constancia. Compartir la contraseña de root no permite saber quién hizo qué.

```bash
sudo -l        # qué puedo ejecutar
sudo -i        # abrir una sesión de root
```

## Dar solo lo necesario

Una persona que reinicia la web no necesita ser administradora de todo. Crea una regla con `visudo`, que revisa la sintaxis antes de guardar:

```bash
sudo visudo -f /etc/sudoers.d/web
```

```text
ana ALL=(root) /usr/bin/systemctl restart apache2
```

> No edites estos archivos con un editor normal: un error de sintaxis puede dejarte sin `sudo`.

Evita dar permiso sobre editores o programas como `vim`, `less` o `find`. Desde ellos se puede abrir una shell de root.

## Quién ha entrado

```bash
who
last
sudo journalctl _COMM=sudo
```

En Debian 13, `last` ya no viene instalado: está en el paquete `wtmpdb`.

## Practica

En una máquina virtual, permite a un usuario de prueba reiniciar un solo servicio. Comprueba con `sudo -l` que no puede hacer nada más.
