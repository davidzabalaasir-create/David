---
titulo: Permisos especiales
resumen: SUID, SGID, sticky bit y umask.
---

Además de `rwx` hay tres permisos que cambian el comportamiento:

| Permiso | Se activa con | Efecto |
| --- | --- | --- |
| SUID | `chmod u+s` | El programa se ejecuta con los permisos de su propietario |
| SGID | `chmod g+s` | En una carpeta, lo que se crea hereda su grupo |
| Sticky bit | `chmod +t` | En una carpeta, solo borra un archivo su dueño, el de la carpeta o root |

`passwd` usa SUID para poder escribir en `/etc/shadow`. `/tmp` usa el sticky bit.

## Una carpeta compartida

```bash
sudo mkdir /srv/proyecto
sudo chown root:profes /srv/proyecto
sudo chmod 2770 /srv/proyecto
```

El `2` inicial es SGID. Todo el grupo `profes` puede trabajar dentro y nadie más entra.

> Un programa con SUID de root y un fallo puede dar control total. Revisa los que tienes con `find / -perm -4000 -type f 2>/dev/null`.

## umask

`umask` resta permisos a lo que creas. Con `022`, los archivos nacen con `644` y las carpetas con `755`.

En la carpeta compartida de antes, eso significa que tus compañeros pueden leer tus archivos, pero no modificarlos. Con `umask 002` nacen con `664` y el grupo también puede escribir.

## Practica

Crea una carpeta con SGID, añade un archivo y comprueba su grupo con `ls -l`.
