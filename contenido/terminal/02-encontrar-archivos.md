---
titulo: Encontrar archivos
resumen: find, comodines y la estructura de carpetas.
---

`find` recorre una carpeta y todo lo que hay dentro:

```bash
find . -name "*.log"           # por nombre
find . -iname "foto*"          # sin distinguir mayúsculas
find . -type d -name src       # solo carpetas
find . -size +100M             # de más de 100 MB
find . -mtime -7               # modificados en los últimos 7 días
```

Pon el patrón entre comillas. Si no, la shell puede sustituir el `*` antes de que `find` lo reciba.

> `find` puede borrar con `-delete`. Ejecuta antes la misma búsqueda **sin** esa opción y revisa la lista.

## Dónde buscar

| Carpeta | Contiene |
| --- | --- |
| `/etc` | Configuración del sistema |
| `/usr/bin` | Programas |
| `/var/log` | Registros |
| `/tmp` | Archivos temporales |
| `/proc` | Información del kernel y los procesos |

## Practica

Busca en `/etc` los archivos que terminan en `.conf` y descarta los errores de permiso con `2>/dev/null`.
