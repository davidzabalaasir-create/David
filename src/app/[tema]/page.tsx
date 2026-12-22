import type { Metadata } from "next";
import Link from "next/link";
import { notFound } from "next/navigation";
import { ChevronRight } from "lucide-react";
import { IconoTema } from "@/components/icono-tema";
import { leccionesDe } from "@/lib/lecciones";
import { buscarTema, temas } from "@/lib/temas";

type Props = { params: Promise<{ tema: string }> };

export const dynamicParams = false;

export function generateStaticParams() {
  return temas.map((t) => ({ tema: t.id }));
}

export async function generateMetadata({ params }: Props): Promise<Metadata> {
  const tema = buscarTema((await params).tema);
  return { title: tema?.titulo, description: tema?.descripcion };
}

export default async function PaginaTema({ params }: Props) {
  const tema = buscarTema((await params).tema);
  if (!tema) notFound();

  return (
    <div className="mx-auto max-w-3xl px-4 py-16">
      <div className="text-center">
        <IconoTema tema={tema} />
        <h1 className="mt-6 text-4xl font-bold">{tema.titulo}</h1>
        <p className="mt-3 text-lg">{tema.descripcion}</p>
      </div>
      <ol className="mt-10 space-y-4">
        {leccionesDe(tema.id).map((l) => (
          <li key={l.slug}>
            <Link
              href={`/${tema.id}/${l.slug}`}
              className="flex items-center gap-4 rounded-xl border border-line bg-surface p-6 transition hover:border-link"
            >
              <span className="flex-1">
                <span className="block font-semibold text-heading">{l.titulo}</span>
                <span className="block text-sm text-muted">{l.resumen}</span>
              </span>
              <ChevronRight className="shrink-0 text-muted" aria-hidden />
            </Link>
          </li>
        ))}
      </ol>
    </div>
  );
}
