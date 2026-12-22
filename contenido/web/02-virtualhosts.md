---
titulo: Varias webs en un servidor
resumen: VirtualHosts y la cabecera Host.
---

Varias webs pueden compartir una sola IP. El navegador envía el nombre del sitio en la cabecera `Host`, y Apache elige el **VirtualHost** que corresponde.

```bash
sudo mkdir -p /var/www/ejemplo.com/public_html
echo "Hola desde ejemplo.com" | sudo tee /var/www/ejemplo.com/public_html/index.html
```

Crea `/etc/apache2/sites-available/ejemplo.com.conf`:

```text
<VirtualHost *:80>
    ServerName www.ejemplo.com
    ServerAlias ejemplo.com
    DocumentRoot /var/www/ejemplo.com/public_html

    <Directory /var/www/ejemplo.com/public_html>
        Options -Indexes +FollowSymLinks
        AllowOverride None
        Require all granted
    </Directory>

    ErrorLog ${APACHE_LOG_DIR}/ejemplo.com-error.log
    CustomLog ${APACHE_LOG_DIR}/ejemplo.com-access.log combined
</VirtualHost>
```

`-Indexes` evita que se vea la lista de archivos de una carpeta sin página de inicio.

```bash
sudo a2ensite ejemplo.com
sudo apachectl configtest && sudo systemctl reload apache2
sudo apachectl -S
```

`apachectl -S` muestra qué sitio atiende cada nombre y cuál responde por defecto.

## Probar sin tener el dominio

```bash
curl -H "Host: ejemplo.com" http://localhost
```

## Practica

Crea un segundo sitio y comprueba con `curl` que cada nombre devuelve su página.

---

Para ir más a fondo: [módulo de Virtual Hosting del Manual de servidores Linux](https://github.com/davidzabalaasir-create/manual-servidores-linux/blob/main/docs/03-virtualhosts.md).
