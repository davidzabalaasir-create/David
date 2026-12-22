---
titulo: Un cortafuegos con ufw
resumen: Cerrar todo y abrir solo lo necesario.
---

La regla básica es bloquear lo que entra y permitir solo lo que ofreces. En Ubuntu y Mint, `ufw` lo hace sencillo. En Debian se instala con `sudo apt install ufw`.

```bash
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow 22/tcp
sudo ufw enable
sudo ufw status numbered
```

> Si administras el servidor por SSH, permite su puerto **antes** de `ufw enable`.

## Abrir y cerrar

```bash
sudo ufw allow 443/tcp
sudo ufw allow from 192.168.1.0/24 to any port 3306 proto tcp
sudo ufw delete 2
```

La segunda regla deja entrar a MySQL solo desde la red local. `delete 2` borra la regla número 2 de la lista.

## Practica

Instala Nginx en una máquina virtual y comprueba desde otra que la web solo carga cuando abres el puerto 80.
