---
titulo: Renovar sin sustos
resumen: El temporizador de Certbot y cómo probarlo.
---

Los certificados de Let's Encrypt duran poco a propósito, así que la renovación tiene que ser automática. El paquete `certbot` instala un temporizador que lo intenta dos veces al día.

```bash
systemctl list-timers | grep certbot
sudo certbot certificates
```

El segundo comando muestra los dominios y la fecha de caducidad.

## Ensayar la renovación

```bash
sudo certbot renew --dry-run
```

Hace todo el proceso contra un servidor de pruebas, sin guardar nada. Repítelo si cambias el DNS, el cortafuegos o la carpeta de la web.

## Avisar a otros servicios

Un programa puede seguir usando el certificado antiguo hasta que se recarga. Los scripts ejecutables de `/etc/letsencrypt/renewal-hooks/deploy/` se lanzan tras cada renovación:

```bash
#!/bin/sh
systemctl reload apache2
```

> No confíes en recibir un correo antes de que caduque. Vigila la fecha tú mismo.

## Practica

Escribe un comando que muestre solo la fecha de caducidad del certificado de una web. Pista: `openssl x509 -noout -enddate`.
