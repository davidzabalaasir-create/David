---
titulo: Empaquetar y comprimir con tar
resumen: Crear, revisar y extraer archivos .tar.gz.
---

`tar` junta muchos archivos en uno. Con `z` además lo comprime.

```bash
tar -czvf copia.tar.gz carpeta/
tar -tzvf copia.tar.gz
tar -xzvf copia.tar.gz -C /destino
```

| Letra | Significado |
| --- | --- |
| `c` | Crear |
| `t` | Ver el contenido sin extraer |
| `x` | Extraer |
| `z` | Usar gzip |
| `v` | Mostrar cada archivo |
| `f` | Nombre del archivo, que va justo después |

Mira siempre el contenido con `t` antes de extraer algo que no has creado tú. La carpeta de `-C` tiene que existir.

## Archivos zip

```bash
zip -r copia.zip carpeta/
unzip -l copia.zip
unzip copia.zip
```

## Practica

Comprime tu carpeta `asir`, extráela en `/tmp/prueba` y compara las dos con `diff -r`.
