---
titulo: Cómo funciona el DNS
resumen: De un nombre a una IP, registros y dig.
---

El DNS traduce nombres a direcciones. Al visitar `www.ejemplo.com`:

1. Tu equipo pregunta a un **resolvedor**, como el de tu operador o `1.1.1.1`.
2. El resolvedor pregunta a los servidores raíz, que le envían a los de `.com`.
3. Los de `.com` le envían al servidor **autoritativo** del dominio.
4. Ese servidor da la IP, y el resolvedor la guarda durante el tiempo que marca el **TTL**.

Por eso un cambio de DNS puede tardar en verse.

## Registros más usados

| Tipo | Para qué sirve |
| --- | --- |
| A | Un nombre a una IPv4 |
| AAAA | Un nombre a una IPv6 |
| CNAME | Un alias de otro nombre |
| MX | Qué servidor recibe el correo |
| TXT | Texto, por ejemplo para SPF y DKIM |
| PTR | Una IP a un nombre |

Un MX apunta siempre a un nombre, nunca a una IP.

## Consultar

`dig` viene en el paquete `bind9-dnsutils`.

```bash
dig +short debian.org A
dig +short debian.org MX
dig @1.1.1.1 debian.org
```

Para probar un nombre solo en tu equipo, añádelo a `/etc/hosts`.

## Practica

Haz dos veces seguidas `dig debian.org` y compara el TTL. ¿Por qué baja?
