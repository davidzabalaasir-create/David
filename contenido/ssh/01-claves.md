---
titulo: Entrar con claves SSH
resumen: Más cómodo y más seguro que una contraseña.
---

SSH abre una terminal cifrada en otra máquina:

```bash
ssh ana@192.168.1.50
```

## Crear tu clave

```bash
ssh-keygen -t ed25519
ssh-copy-id ana@192.168.1.50
```

Se crean dos archivos. La clave **pública** (`.pub`) se copia a los servidores. La **privada** no sale nunca de tu equipo.

## Desactivar las contraseñas

Cuando compruebes que entras con la clave, edita `/etc/ssh/sshd_config` en el servidor:

```text
PasswordAuthentication no
PermitRootLogin no
```

Comprueba la configuración y recarga:

```bash
sudo sshd -t && sudo systemctl reload ssh
```

> No cierres la sesión actual hasta comprobar en otra terminal que puedes entrar. Si no, podrías quedarte fuera. Revisa también `/etc/ssh/sshd_config.d/`, porque sus archivos pueden tener prioridad.

## Practica

Conéctate entre dos máquinas virtuales usando solo claves.
