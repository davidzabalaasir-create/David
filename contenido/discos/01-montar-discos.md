---
titulo: Discos y puntos de montaje
resumen: El árbol de carpetas, lsblk, mount y fstab.
---

En Linux no hay `C:` ni `D:`. Todo cuelga de `/`, y cada disco se **monta** en una carpeta.

| Carpeta | Contenido |
| --- | --- |
| `/etc` | Configuración |
| `/home` | Datos de los usuarios |
| `/var` | Datos que cambian, como los registros |
| `/dev` | Dispositivos |

```bash
lsblk -f     # discos, particiones y UUID
df -h        # espacio libre
sudo du -sh /var/*
```

## Montar una partición

```bash
sudo mkdir -p /mnt/datos
sudo mount /dev/sdb1 /mnt/datos
sudo umount /mnt/datos
```

Para que se monte al arrancar, añade una línea a `/etc/fstab` con su UUID:

```text
UUID=tu-uuid  /mnt/datos  ext4  defaults,nofail  0  2
```

> Un error en `fstab` puede impedir el arranque. Haz una copia y comprueba los cambios con `sudo findmnt --verify` antes de reiniciar.

## Practica

Añade un segundo disco a una máquina virtual y localízalo con `lsblk`.
