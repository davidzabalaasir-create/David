---
titulo: Una copia de seguridad completa
resumen: La regla 3-2-1 y un script sencillo.
---

La regla **3-2-1**: tres copias de los datos, en dos soportes distintos y una fuera de casa.

## Preparar la carpeta

Crea un usuario que solo servirá para descargar las copias, y una carpeta que pueda leer:

```bash
sudo adduser --disabled-password copias
sudo install -d -o root -g copias -m 2750 /var/backups/servidor
```

El `2` inicial es SGID: todo lo que se cree dentro será del grupo `copias`.

## Un script de copia

Guárdalo como `/usr/local/sbin/copia-servidor`:

```bash
#!/bin/bash
set -euo pipefail
umask 027

destino="/var/backups/servidor/$(date +%F)"
mkdir -p "$destino"

mariadb-dump --single-transaction --all-databases | gzip > "$destino/bases.sql.gz"
tar -czf "$destino/archivos.tar.gz" /etc /var/www

cd "$destino"
sha256sum -- *.gz > SHA256SUMS
```

- `set -euo pipefail` detiene el script si algo falla, también dentro de una tubería.
- `umask 027` hace que root escriba, el grupo `copias` lea y nadie más entre.
- `SHA256SUMS` permite detectar una copia dañada.

```bash
sudo chmod 700 /usr/local/sbin/copia-servidor
sudo copia-servidor
```

Este script no borra las copias antiguas: vigila el espacio con `df -h`.

## Sacarla del servidor

Es mejor que **otro** equipo descargue las copias. Así, si alguien entra en tu servidor, no puede borrar las de fuera. Desde el equipo de copias:

```bash
rsync -az copias@servidor:/var/backups/servidor/ /srv/copias/servidor/
```

El usuario `copias` no tiene contraseña: añade la clave pública del equipo de copias a `/home/copias/.ssh/authorized_keys` en el servidor.

> Estas copias incluyen los hashes de `/etc/shadow` y las claves privadas de `/etc`. Protege el equipo de copias tanto como el servidor.

## Practica

Ejecuta el script en una máquina virtual, comprueba las sumas con `sudo sh -c 'cd /var/backups/servidor/$(date +%F) && sha256sum -c SHA256SUMS'` y restaura un archivo.

---

Para ir más a fondo: [módulo de seguridad y mantenimiento del Manual de servidores Linux](https://github.com/davidzabalaasir-create/manual-servidores-linux/blob/main/docs/12-seguridad.md).
