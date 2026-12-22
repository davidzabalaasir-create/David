---
titulo: Crear usuarios y grupos
resumen: adduser, grupos y sudo.
---

El usuario **root** puede hacerlo todo. Por eso se trabaja con una cuenta normal y se usa `sudo` solo cuando hace falta.

```bash
sudo adduser ana
sudo addgroup profes
sudo usermod -aG profes ana
id ana
```

> No olvides la `-a` de `usermod -aG`. Sin ella, el usuario sale de sus otros grupos adicionales. El cambio se aplica al volver a iniciar sesión.

## Dónde se guardan

- `/etc/passwd`: las cuentas
- `/etc/shadow`: los hashes de las contraseñas, que solo root puede leer
- `/etc/group`: los grupos

Para dar permisos de administrador en Debian, Ubuntu o Mint se añade el usuario al grupo `sudo`.

## Practica

En una máquina virtual, crea un usuario de prueba, bloquéalo con `sudo usermod -L nombre` y mira qué cambia en `/etc/shadow`.
