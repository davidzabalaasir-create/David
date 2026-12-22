---
titulo: Pedir ayuda a la terminal
resumen: Partes de un comando, man y atajos de teclado.
---

Un comando tiene hasta tres partes: el nombre, las opciones y los argumentos.

```bash
ls -l -a /home
ls -la /home     # las opciones cortas se pueden juntar
ls --all /home   # las largas llevan dos guiones
```

## Dónde mirar

- `man ls` abre el manual completo. Busca con `/palabra` y sal con `q`.
- `ls --help` da un resumen de opciones.
- `type cd` te dice si algo es un programa, un alias o parte de la propia shell.

## Atajos que ahorran tiempo

| Tecla | Efecto |
| --- | --- |
| Tab | Autocompleta |
| Flecha arriba | Repite comandos anteriores |
| Ctrl+R | Busca en el historial |
| Ctrl+C | Cancela lo que se está ejecutando |
| Ctrl+A y Ctrl+E | Va al inicio o al final de la línea |

## Practica

Busca en `man ls` cómo ordenar por fecha y cómo mostrar los tamaños en K, M o G. Combina las dos opciones.
