---
titulo: MariaDB con permisos mínimos
resumen: Una base de datos y un usuario por aplicación.
---

```bash
sudo apt install mariadb-server
sudo mariadb-secure-installation
sudo ss -tlnp | grep 3306
```

El último comando debe mostrar `127.0.0.1:3306`: la base de datos solo se ve desde el propio servidor.

## Una cuenta para cada web

Entra con `sudo mariadb` y escribe:

```sql
CREATE DATABASE web1_db CHARACTER SET utf8mb4;
CREATE USER 'web1_user'@'localhost' IDENTIFIED BY 'una-clave-larga';
GRANT SELECT, INSERT, UPDATE, DELETE ON web1_db.* TO 'web1_user'@'localhost';
SHOW GRANTS FOR 'web1_user'@'localhost';
```

Si alguien ataca esa web, no podrá tocar las bases de datos de las demás.

| Privilegio | ¿Para una aplicación? |
| --- | --- |
| `SELECT`, `INSERT`, `UPDATE`, `DELETE` | Sí |
| `CREATE`, `ALTER`, `DROP` | Solo si gestiona sus tablas, como WordPress |
| `ALL PRIVILEGES` | Mejor no |
| `GRANT OPTION`, `SUPER`, `FILE` | Nunca |

## Practica

Crea dos bases de datos con dos usuarios y comprueba que uno no puede leer la del otro.

---

Para ir más a fondo: [módulo de MariaDB del Manual de servidores Linux](https://github.com/davidzabalaasir-create/manual-servidores-linux/blob/main/docs/04-mariadb.md).
