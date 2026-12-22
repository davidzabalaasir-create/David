---
titulo: Instalar software con apt
resumen: Buscar, instalar, actualizar y eliminar.
---

Un **paquete** contiene un programa y la lista de lo que necesita. `apt` lo descarga de los repositorios y resuelve las dependencias.

```bash
sudo apt update          # actualiza la lista de paquetes
sudo apt upgrade         # instala las versiones nuevas
apt search nmap
sudo apt install nmap
sudo apt remove nmap     # deja la configuración
sudo apt purge nmap      # borra también la configuración del sistema
```

`update` no instala nada: solo consulta qué hay disponible.

## Paquetes sueltos

Para instalar un `.deb` descargado, usa `apt` para que resuelva las dependencias:

```bash
sudo apt install ./programa.deb
```

## Practica

Averigua a qué paquete pertenece el comando `ls` con `dpkg -S /bin/ls`. Si no lo encuentra, prueba con `/usr/bin/ls`.
