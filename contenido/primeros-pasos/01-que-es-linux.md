---
titulo: Qué es Linux
resumen: Kernel, distribuciones y cómo elegir la tuya.
---

Linux es un **kernel**: el programa que reparte la memoria, el procesador y los dispositivos entre las aplicaciones. Lo que instalas en un ordenador es una **distribución**: el kernel más las herramientas, el gestor de paquetes y, a veces, un escritorio.

## Cuál elegir

| Distribución | Buena para |
| --- | --- |
| Linux Mint | Empezar en un portátil |
| Ubuntu | Escritorio y servidores, con mucha documentación |
| Debian | Servidores estables |
| Red Hat Enterprise Linux | Empresas con soporte de pago |

Mint se basa en Ubuntu y Ubuntu en Debian, así que casi todo lo que aprendas en una sirve en las otras.

## Practica

Averigua qué distribución y qué kernel tienes:

```bash
cat /etc/os-release
uname -r
```
