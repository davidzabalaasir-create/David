---
titulo: Me quedo sin espacio
resumen: df, du y qué revisar primero.
---

Son dos comandos parecidos que responden a preguntas distintas:

- `df -h` dice cuánto queda libre en cada **sistema de archivos**.
- `du -sh carpeta` dice cuánto ocupa una **carpeta**.

Antes de copiar un archivo grande, mira `df`.

## Encontrar qué ocupa

```bash
df -h
sudo du -xh --max-depth=1 / | sort -h
sudo du -xh --max-depth=1 /var | sort -h
```

Baja carpeta a carpeta hasta dar con la culpable. La opción `-x` evita entrar en otros discos.

## Limpiar sin romper nada

```bash
sudo apt clean                      # paquetes descargados
sudo apt autoremove                 # dependencias que sobran
sudo journalctl --vacuum-size=500M  # registros antiguos
```

> Lee la lista que muestra `autoremove` antes de aceptar. `--vacuum-size` borra registros para siempre: si investigas un fallo, guárdalos antes.

## Cuando las cuentas no salen

- Si `df` indica espacio libre pero no puedes crear archivos, mira los inodos con `df -i`.
- Si has borrado algo grande y el espacio no vuelve, puede que un proceso lo tenga abierto. Búscalo con `sudo lsof +L1`.

## Practica

Encuentra las tres carpetas que más ocupan dentro de `/usr`.
