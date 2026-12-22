---
titulo: Tu primer servidor web
resumen: Instalar Apache y entender sus carpetas.
---

Apache escucha en los puertos 80 (HTTP) y 443 (HTTPS) y responde con archivos o con el resultado de un programa.

```bash
sudo apt install apache2
sudo ufw allow 80/tcp
systemctl status apache2
curl -I http://localhost
```

Si ves `200 OK`, funciona. La página está en `/var/www/html/`.

## Disponible y activado

En Debian y Ubuntu, la configuración de `/etc/apache2/` va por parejas:

| Disponible | Activado | Se gestiona con |
| --- | --- | --- |
| `sites-available` | `sites-enabled` | `a2ensite`, `a2dissite` |
| `mods-available` | `mods-enabled` | `a2enmod`, `a2dismod` |
| `conf-available` | `conf-enabled` | `a2enconf`, `a2disconf` |

Apache solo lee lo activado, que son enlaces simbólicos. Así desactivas un sitio sin borrar su configuración.

## Antes de recargar

```bash
sudo apachectl configtest && sudo systemctl reload apache2
```

`reload` aplica los cambios sin cortar las visitas. Si `configtest` falla, no llega a ejecutarse.

## Practica

Cambia la página de inicio por una tuya y ábrela desde otro equipo de la red.

---

Para ir más a fondo: [módulo de Apache del Manual de servidores Linux](https://github.com/davidzabalaasir-create/manual-servidores-linux/blob/main/docs/02-apache.md).
