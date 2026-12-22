@AGENTS.md

# Aprende Linux

Web de apuntes de Linux y ASIR en español. Next.js (App Router, exportación estática), Tailwind CSS 4 y lecciones en Markdown.

## Comandos

- `npm run dev`: desarrollo en http://localhost:3000
- `npm run build`: genera la web en `out/`
- `npm run lint`: revisa el código

## Estructura

- `contenido/<tema>/NN-nombre.md`: lecciones. `titulo` es obligatorio y `resumen` es opcional. El número da el orden.
- `src/lib/temas.ts`: niveles y temas (color, icono, descripción). El `id` coincide con la carpeta de `contenido/`.
- `src/lib/lecciones.ts`: lee el Markdown durante la compilación.
- `src/app/globals.css`: tokens de diseño, en claro y oscuro.

## Convenciones

- Textos e identificadores en español. Trato de tú, frases cortas.
- Los comandos de las lecciones son para Debian, Ubuntu y Linux Mint. Avisa antes de cualquier comando destructivo.
- Cada lección termina con un apartado `## Practica`.
- Usa los colores de los tokens (`bg-surface`, `text-heading`...), no colores sueltos, para que funcione el modo oscuro.
- El estilo se inspira en labex.io/linuxjourney. No copies sus textos, logo ni ilustraciones.
- La web es estática (`output: "export"`): no hay rutas de API ni código de servidor en tiempo de petición.

## Estado

- Hecho: portada, páginas de tema y lección, modo oscuro, copiar código y dos lecciones por tema (16 temas, 32 lecciones).
- Hecho: primer repaso técnico de las 32 lecciones.
- Pendiente: decidir si el proyecto pasa a un repositorio propio `aprende-linux` y publicar la web.
- Fuentes de las lecciones: apuntes privados de ASIR (no copies datos personales) y el repositorio público `manual-servidores-linux`.
