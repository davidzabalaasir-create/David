---
titulo: Buscar y encadenar comandos
resumen: less, grep, tuberías y redirecciones.
---

En Linux, casi toda la configuración es texto. Para leerlo:

```bash
less /etc/services    # se sale con q
head -n 5 /etc/passwd
tail -n 5 /etc/passwd
```

## Buscar con grep

```bash
grep ssh /etc/services
grep -i error archivo.log   # sin distinguir mayúsculas
grep -rn "Port" /etc/ssh    # en toda una carpeta, con número de línea
```

## Tuberías y redirecciones

La tubería `|` pasa la salida de un comando al siguiente:

```bash
cut -d: -f7 /etc/passwd | sort | uniq -c
```

Ese ejemplo cuenta cuántas cuentas usan cada shell.

- `>` guarda la salida en un archivo y **borra lo que tenía**
- `>>` la añade al final
- `2>` guarda solo los errores

## Practica

Guarda en `usuarios.txt` la lista de nombres de `/etc/passwd` ordenada alfabéticamente.
