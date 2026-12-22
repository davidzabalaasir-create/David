---
titulo: HTTPS con Let's Encrypt
resumen: Qué demuestra un certificado y cómo obtenerlo.
---

HTTPS cifra la conexión y demuestra que hablas con el servidor de ese dominio. Let's Encrypt da certificados gratis si demuestras que controlas el dominio.

Necesitas un dominio que ya apunte a tu servidor y el puerto 80 abierto.

```bash
sudo apt install certbot python3-certbot-apache
sudo ufw allow 443/tcp
sudo certbot --apache -d ejemplo.com -d www.ejemplo.com
```

Certbot obtiene el certificado y ajusta tu VirtualHost.

## Los archivos

Están en `/etc/letsencrypt/live/ejemplo.com/`:

- `fullchain.pem`: el certificado, que es público
- `privkey.pem`: la clave privada, que no se comparte nunca

## Si falla

| Mensaje | Qué revisar |
| --- | --- |
| `Timeout during connect` | El puerto 80 está cerrado |
| `NXDOMAIN` | El registro DNS no existe todavía |
| Error 404 en `acme-challenge` | El dominio apunta a otro sitio |

> Mientras practicas, añade `--test-cert`. Let's Encrypt limita cuántos certificados reales puedes pedir.

## Practica

Mira el certificado de cualquier web:

```bash
openssl s_client -connect debian.org:443 -servername debian.org </dev/null | openssl x509 -noout -subject -issuer -dates
```

---

Para ir más a fondo: [módulo de certificados del Manual de servidores Linux](https://github.com/davidzabalaasir-create/manual-servidores-linux/blob/main/docs/10-ssl-tls.md).
