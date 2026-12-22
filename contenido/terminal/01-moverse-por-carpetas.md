---
titulo: Moverse por carpetas
resumen: pwd, ls, cd y las rutas.
---

La terminal siempre está situada en una carpeta. Estos tres comandos te ubican:

```bash
pwd         # dónde estoy
ls -la      # qué hay aquí, incluidos los archivos ocultos
cd /var/log # ir a otra carpeta
```

## Rutas absolutas y relativas

Una ruta **absoluta** empieza por `/` y funciona desde cualquier sitio. Una **relativa** parte de donde estás.

- `.` es la carpeta actual
- `..` es la carpeta superior
- `~` es tu carpeta personal

## Crear, copiar y borrar

```bash
mkdir pruebas
touch pruebas/nota.txt
cp pruebas/nota.txt pruebas/copia.txt
mv pruebas/copia.txt pruebas/final.txt
rm -i pruebas/nota.txt
```

> **Cuidado:** `rm` no usa la papelera. Con `-i` te pregunta antes de borrar cada archivo.

## Practica

Crea una carpeta `asir` con dos subcarpetas usando un solo comando. Pista: mira la opción `-p` en `man mkdir`.
