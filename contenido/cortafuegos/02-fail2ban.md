---
titulo: Frenar ataques con Fail2ban
resumen: Bloquear las IP que fallan demasiadas veces.
---

Un servidor público recibe intentos de acceso a todas horas. Fail2ban lee los registros y bloquea durante un tiempo las IP que fallan demasiado.

```bash
sudo apt install fail2ban
```

Crea `/etc/fail2ban/jail.local`. No edites `jail.conf`, porque una actualización puede sobrescribirlo.

```text
[DEFAULT]
ignoreip = 127.0.0.1/8 ::1
bantime  = 1h
findtime = 10m
maxretry = 5

[sshd]
enabled  = true
backend  = systemd
maxretry = 3
```

Con esto, tres fallos de SSH en 10 minutos cuestan una hora de bloqueo.

```bash
sudo fail2ban-client -t
sudo systemctl enable --now fail2ban
sudo systemctl restart fail2ban
sudo fail2ban-client status sshd
```

## Si te bloqueas a ti mismo

Entra por la consola de la máquina y ejecuta:

```bash
sudo fail2ban-client set sshd unbanip 192.168.1.20
```

Fail2ban es una capa más. No sustituye a las claves SSH ni al cortafuegos.

## Practica

En dos máquinas virtuales, provoca el bloqueo, compruébalo con `status sshd` y quítalo.
