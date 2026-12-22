---
titulo: Procesos y servicios
resumen: ps, kill y systemctl.
---

Cada programa en marcha es un **proceso** con un número, el PID.

```bash
ps aux | grep firefox
top            # en vivo; se sale con q
kill 1234      # pide al proceso que termine
kill -9 1234   # lo mata sin dejarle guardar
```

Prueba siempre primero `kill` sin `-9`.

## Servicios

Un servicio funciona en segundo plano. En la mayoría de distribuciones los gestiona **systemd**:

```bash
systemctl status ssh
sudo systemctl restart ssh
sudo systemctl enable --now ssh
```

`start` lo arranca ahora y `enable` hace que arranque con el sistema. Con `enable --now` haces las dos cosas.

## Practica

Ejecuta `sleep 300 &`, busca su PID con `pgrep sleep` y termínalo con `kill`.
