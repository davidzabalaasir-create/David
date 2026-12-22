---
titulo: Copiar archivos por SSH
resumen: scp, rsync, SFTP y el archivo config.
---

Con SSH también puedes mover archivos cifrados:

```bash
scp informe.pdf ana@192.168.1.50:/home/ana/
rsync -avz web/ ana@192.168.1.50:/home/ana/web/
sftp ana@192.168.1.50
```

`rsync` solo envía lo que ha cambiado, así que es mejor para carpetas grandes.

La barra final importa: `web/` copia el contenido, y `web` copia la carpeta entera.

> `rsync --delete` borra en el destino lo que ya no existe en el origen. Pruébalo antes con `--dry-run`.

## Atajos para tus servidores

Añade esto a `~/.ssh/config`:

```text
Host laboratorio
    HostName 192.168.1.50
    User ana
    IdentityFile ~/.ssh/id_ed25519
```

Ahora basta con `ssh laboratorio`, y también funciona con `scp` y `rsync`.

## Practica

Sincroniza una carpeta con otra máquina, cambia un archivo y vuelve a ejecutar `rsync`. Fíjate en lo que envía la segunda vez.
