---
titulo: Copiar y restaurar una base de datos
resumen: mariadb-dump y una prueba de verdad.
---

```bash
sudo mkdir -p /var/backups/mariadb
sudo chmod 700 /var/backups/mariadb
sudo sh -c 'mariadb-dump --single-transaction --databases web1_db | gzip > /var/backups/mariadb/web1_db.sql.gz'
```

- `--single-transaction` hace una foto coherente sin bloquear las tablas InnoDB.
- `--databases` incluye la orden que crea la base, así que la copia se basta sola.
- La carpeta es `700` porque la copia contiene todos los datos.

## Revisar la copia

```bash
sudo zcat /var/backups/mariadb/web1_db.sql.gz | head -n 40
```

## Restaurar

```bash
sudo sh -c 'zcat /var/backups/mariadb/web1_db.sql.gz | mariadb'
```

> Restaurar **sustituye** las tablas que ya existen con el mismo nombre. Practica en una máquina virtual.

La copia no incluye los usuarios de MariaDB, que se guardan en otra base llamada `mysql`.

## Practica

En tu laboratorio, haz una copia, borra la base con `DROP DATABASE web1_db;` y recupérala. Una copia que nunca has restaurado no es de fiar.
