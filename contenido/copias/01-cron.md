---
titulo: Programar tareas con cron
resumen: Las cinco columnas y los errores típicos.
---

`cron` ejecuta comandos a la hora que le digas. Edita tus tareas con `crontab -e` y míralas con `crontab -l`.

```text
# minuto  hora  día del mes  mes  día de la semana  comando
30        3     *            *    *                 /home/ana/copia.sh
```

Esa línea ejecuta el script todos los días a las 3:30.

| Expresión | Cuándo |
| --- | --- |
| `*/15 * * * *` | Cada 15 minutos |
| `0 8 * * 1-5` | De lunes a viernes a las 8:00 |
| `0 4 1 * *` | El día 1 de cada mes a las 4:00 |

En el día de la semana, tanto `0` como `7` son domingo. En los archivos de `/etc/cron.d/` hay una columna más, antes del comando, con el usuario que lo ejecuta.

## Por qué funciona a mano y no en cron

- cron tiene un `PATH` muy corto: escribe rutas completas.
- No carga tu `.bashrc`.
- No ves los errores: guárdalos en un archivo.

```text
30 3 * * * /home/ana/copia.sh >> /home/ana/copia.log 2>&1
```

## Practica

Programa una tarea que añada la fecha a un archivo cada minuto. Compruébala y luego bórrala.
