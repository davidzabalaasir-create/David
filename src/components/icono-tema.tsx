import type { Tema } from "@/lib/temas";

export function IconoTema({ tema }: { tema: Tema }) {
  const Icono = tema.icono;
  return (
    <span
      className="mx-auto grid size-28 place-items-center rounded-full text-white"
      style={{ backgroundColor: tema.color }}
    >
      <Icono size={52} strokeWidth={1.75} aria-hidden />
    </span>
  );
}
