import type { Metadata } from "next";
import Link from "next/link";
import { notFound } from "next/navigation";
import Markdown from "react-markdown";
import remarkGfm from "remark-gfm";
import { BloqueCodigo } from "@/components/bloque-codigo";
import { buscarLeccion, lecciones } from "@/lib/lecciones";
import { buscarTema } from "@/lib/temas";

type Props = { params: Promise<{ tema: string; leccion: string }> };

export const dynamicParams = false;

export function generateStaticParams() {
  return lecciones.map((l) => ({ tema: l.tema, leccion: l.slug }));
}

export async function generateMetadata({ params }: Props): Promise<Metadata> {
  const p = await params;
  const l = buscarLeccion(p.tema, p.leccion);
  return { title: l?.titulo, description: l?.resumen };
}

export default async function PaginaLeccion({ params }: Props) {
  const p = await params;
  const leccion = buscarLeccion(p.tema, p.leccion);
  const tema = buscarTema(p.tema);
  if (!leccion || !tema) notFound();

  const i = lecciones.indexOf(leccion);
  const anterior = lecciones[i - 1];
  const siguiente = lecciones[i + 1];

  return (
    <article className="mx-auto max-w-3xl px-4 py-12">
      <nav aria-label="Ruta" className="text-sm text-muted">
        <Link href="/" className="hover:text-link">Temas</Link>
        <span aria-hidden> / </span>
        <Link href={`/${tema.id}`} className="hover:text-link">{tema.titulo}</Link>
      </nav>
      <h1 className="mt-4 text-4xl font-bold">{leccion.titulo}</h1>
      <div className="leccion mt-8">
        <Markdown
          remarkPlugins={[remarkGfm]}
          components={{
            pre: ({ children }) => <BloqueCodigo>{children}</BloqueCodigo>,
            table: ({ children }) => (
              <div className="overflow-x-auto"><table>{children}</table></div>
            ),
          }}
        >
          {leccion.contenido}
        </Markdown>
      </div>
      <nav aria-label="Lecciones" className="mt-16 grid gap-4 sm:grid-cols-2">
        {anterior && (
          <Link
            href={`/${anterior.tema}/${anterior.slug}`}
            className="rounded-lg border border-line p-4 hover:border-link"
          >
            <span className="block text-sm text-muted">Anterior</span>
            <span className="font-semibold text-heading">{anterior.titulo}</span>
          </Link>
        )}
        {siguiente && (
          <Link
            href={`/${siguiente.tema}/${siguiente.slug}`}
            className="rounded-lg bg-primary p-4 text-white hover:bg-primary-hover sm:col-start-2 sm:text-right"
          >
            <span className="block text-sm">Siguiente</span>
            <span className="font-semibold">{siguiente.titulo}</span>
          </Link>
        )}
      </nav>
    </article>
  );
}
