import Link from "next/link";
import { IconoTema } from "@/components/icono-tema";
import type { Tema } from "@/lib/temas";

export function TarjetaTema({ tema, total }: { tema: Tema; total: number }) {
  return (
    <Link
      href={`/${tema.id}`}
      className="flex h-full flex-col rounded-lg bg-surface p-6 text-center shadow-card transition duration-200 hover:-translate-y-1"
    >
      <IconoTema tema={tema} />
      <h3 className="mt-6 text-xl font-bold">{tema.titulo}</h3>
      <p className="mt-2 flex-1">{tema.descripcion}</p>
      <p className="mt-4 text-sm text-muted">
        {total} {total === 1 ? "lección" : "lecciones"}
      </p>
    </Link>
  );
}
