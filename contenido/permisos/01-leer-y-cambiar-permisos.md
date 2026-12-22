---
titulo: Leer y cambiar permisos
resumen: rwx, chmod y chown.
---

Al ejecutar `ls -l` verás algo así:

```text
-rwxr-x--- 1 ana profes 512 dic 22 09:00 copia.sh
```

El primer carácter es el tipo: `-` es un archivo y `d` una carpeta. Después hay tres grupos: **propietario**, **grupo** y **otros**.

| Letra | Valor | En un archivo | En una carpeta |
| --- | --- | --- | --- |
| r | 4 | Leer | Listar |
| w | 2 | Modificar | Crear y borrar dentro (junto con x) |
| x | 1 | Ejecutar | Entrar |

Se suman los valores de cada grupo: `rwxr-x---` es `750`.

```bash
chmod 750 copia.sh
chmod u+x copia.sh
sudo chown ana:profes copia.sh
```

> Evita `chmod 777`: permite que cualquier usuario modifique el archivo.

## Practica

¿Qué número corresponde a `rw-r--r--`? Compruébalo con `stat -c %a archivo`.
