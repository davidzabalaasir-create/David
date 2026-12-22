# Aprende Linux

Apuntes de Linux y administración de sistemas en español. Hecho con Next.js y Tailwind CSS.

## Arrancar en local

Necesitas Node.js 22 o superior.

```bash
npm install
npm run dev
```

Abre <http://localhost:3000>.

## Añadir una lección

Crea un archivo Markdown en la carpeta de su tema, por ejemplo `contenido/redes/02-dns.md`:

```markdown
---
titulo: Cómo funciona DNS
resumen: De un nombre a una dirección IP.
---

Aquí va la lección.
```

El número del principio decide el orden y no aparece en la dirección.

Para crear un tema nuevo, añádelo en `src/lib/temas.ts` y crea en `contenido/` una carpeta con el mismo `id`.

## Publicar

`npm run build` deja la web lista en `out/`. Son archivos estáticos: puedes importar el repositorio en Vercel o copiar `out/` a un servidor con Nginx o Apache.

## Diseño

El estilo está inspirado en Linux Journey (labex.io/linuxjourney). Los textos y los iconos no proceden de esa web. Los colores se cambian en `src/app/globals.css`.
