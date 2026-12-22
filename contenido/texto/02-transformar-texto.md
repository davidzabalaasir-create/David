---
titulo: Transformar texto
resumen: cut, sort, uniq, sed y awk.
---

Cada herramienta hace una cosa. La potencia está en combinarlas.

| Comando | Qué hace |
| --- | --- |
| `cut -d: -f1` | Saca la columna 1 usando `:` como separador |
| `sort -rn` | Ordena números de mayor a menor |
| `uniq -c` | Cuenta líneas repetidas seguidas |
| `sed 's/viejo/nuevo/g'` | Sustituye texto |
| `awk '{print $1}'` | Imprime la primera columna |

`uniq` solo ve repeticiones **consecutivas**, por eso casi siempre va detrás de `sort`.

## Un ejemplo real

Las 10 direcciones IP que más visitan una web:

```bash
sudo cut -d' ' -f1 /var/log/apache2/access.log | sort | uniq -c | sort -rn | head
```

Los usuarios normales del sistema, que suelen tener un UID de 1000 en adelante:

```bash
awk -F: '$3 >= 1000 {print $1}' /etc/passwd
```

También saldrá `nobody` (UID 65534), que es una cuenta del sistema.

> `sed` muestra el resultado sin tocar el archivo. Con `-i` lo modifica. Con `-i.bak` lo modifica y guarda una copia.

## Practica

Cuenta cuántos usuarios de `/etc/passwd` usan `/usr/sbin/nologin`.
