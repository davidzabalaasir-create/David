import fs from "node:fs";
import path from "node:path";
import matter from "gray-matter";
import { temas } from "./temas";

export type Leccion = {
  tema: string;
  slug: string;
  titulo: string;
  resumen: string;
  contenido: string;
};

const raiz = path.join(process.cwd(), "contenido");

// Los archivos se llaman 01-nombre.md: el número da el orden y no sale en la URL.
function leerTema(tema: string): Leccion[] {
  const carpeta = path.join(raiz, tema);
  if (!fs.existsSync(carpeta)) return [];
  return fs
    .readdirSync(carpeta)
    .filter((f) => f.endsWith(".md"))
    .sort()
    .map((f) => {
      const { data, content } = matter(fs.readFileSync(path.join(carpeta, f), "utf8"));
      if (!data.titulo) throw new Error(`Falta "titulo" en contenido/${tema}/${f}`);
      return {
        tema,
        slug: f.replace(/^\d+-/, "").replace(/\.md$/, ""),
        titulo: String(data.titulo),
        resumen: String(data.resumen ?? ""),
        contenido: content,
      };
    });
}

export const lecciones = temas.flatMap((t) => leerTema(t.id));

export const leccionesDe = (tema: string) => lecciones.filter((l) => l.tema === tema);

export const buscarLeccion = (tema: string, slug: string) =>
  lecciones.find((l) => l.tema === tema && l.slug === slug);
