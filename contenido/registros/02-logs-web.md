---
titulo: Leer los registros de una web
resumen: access.log, error.log y códigos de respuesta.
---

Apache guarda dos registros en `/var/log/apache2/`:

- `access.log`: una línea por cada petición
- `error.log`: qué ha fallado y por qué

```bash
sudo tail -f /var/log/apache2/error.log
sudo awk '$9 == 404 {print $7}' /var/log/apache2/access.log | sort | uniq -c | sort -rn
```

El segundo comando cuenta las direcciones que dan error 404.

## Qué significa cada código

| Código | Significado | Causa típica |
| --- | --- | --- |
| 200 | Correcto | |
| 301 y 302 | Redirección | Paso de HTTP a HTTPS |
| 403 | Prohibido | Permisos o configuración |
| 404 | No existe | Ruta mal escrita |
| 500 | Error interno | Fallo en el código |
| 502 y 503 | Servicio no disponible | PHP-FPM parado |

Los que empiezan por 4 suelen ser de la petición. Los que empiezan por 5, del servidor.

## Practica

Con Apache instalado, pide una página que no exista con `curl -I http://localhost/nada` y localiza la petición en `access.log`.
