---
titulo: Diagnosticar la red
resumen: ip, ping, ss y un orden para no perderse.
---

```bash
ip a            # tus direcciones
ip route        # tu puerta de enlace
sudo ss -tulpn  # puertos en escucha y qué programa los usa
```

## Cuando no hay conexión

Ve de cerca a lejos. El primer paso que falle te dice dónde está el problema:

1. ¿Tienes dirección IP? `ip a`
2. ¿Llegas al router? `ping -c 3 192.168.1.1` (usa la IP que aparece tras `default via` en `ip route`)
3. ¿Sales a Internet? `ping -c 3 1.1.1.1`
4. ¿Funciona el DNS? `getent hosts debian.org`

Si falla solo el paso 4, el problema es el DNS. Ten en cuenta que algunos equipos bloquean el ping aunque funcionen.

## Practica

Ejecuta `sudo ss -tulpn` e identifica un servicio que escuche solo en `127.0.0.1`. ¿Se puede acceder a él desde otro equipo?
