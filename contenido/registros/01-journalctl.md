---
titulo: Leer los registros
resumen: journalctl y /var/log.
---

Cuando algo falla, el registro suele decir por qué. systemd guarda los suyos en el **journal**:

```bash
sudo journalctl -u ssh             # de un servicio
sudo journalctl -f                 # en vivo
sudo journalctl -p err -b          # errores desde el último arranque
sudo journalctl --since "1 hour ago"
```

Otros programas escriben en `/var/log`. Por ejemplo, Nginx usa `/var/log/nginx/`.

## Método

1. Anota la hora del fallo.
2. Filtra por servicio y por hora.
3. Busca el **primer** error: los siguientes suelen ser consecuencia.

## Practica

Falla a propósito una contraseña al entrar por SSH en una máquina virtual y localiza el intento con `sudo journalctl -u ssh | grep Failed`.
