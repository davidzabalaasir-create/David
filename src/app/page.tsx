import Link from "next/link";
import { TarjetaTema } from "@/components/tarjeta-tema";
import { lecciones, leccionesDe } from "@/lib/lecciones";
import { niveles, temas } from "@/lib/temas";

export default function Inicio() {
  const primera = lecciones[0];
  return (
    <>
      <section className="bg-hero px-4 py-16 text-center text-white sm:py-24">
        <div aria-hidden className="mx-auto max-w-md overflow-hidden rounded-xl bg-[#111828] text-left shadow-xl">
          <div className="flex gap-2 bg-[#202938] px-4 py-3">
            <span className="size-3 rounded-full bg-[#f0567d]" />
            <span className="size-3 rounded-full bg-[#ffc928]" />
            <span className="size-3 rounded-full bg-[#4ade80]" />
          </div>
          <pre className="px-4 py-5 text-sm leading-7 text-gray-200">
            <span className="text-[#4ade80]">tu@linux</span>:~$ whoami{"\n"}
            futuro administrador{"\n"}
            <span className="text-[#4ade80]">tu@linux</span>:~$ <span className="bg-gray-200"> </span>
          </pre>
        </div>
        <h1 className="mt-10 text-5xl font-bold text-white sm:text-6xl">Aprende Linux</h1>
        <p className="mt-4 text-xl sm:text-2xl">De tu primer comando a tu primer servidor.</p>
        <Link
          href={`/${primera.tema}/${primera.slug}`}
          className="mt-8 inline-block rounded-md bg-[#eff6ff] px-6 py-3 font-ui font-bold text-[#1d4ed8] hover:bg-white"
        >
          Empezar por el principio
        </Link>
      </section>

      {niveles.map((nivel) => (
        <section key={nivel.id} id={nivel.id} className="scroll-mt-16 px-4 py-16 even:bg-bg-alt">
          <div className="mx-auto max-w-6xl">
            <h2 className="text-center text-4xl font-bold">{nivel.titulo}</h2>
            <p className="mx-auto mt-3 max-w-2xl text-center">{nivel.descripcion}</p>
            <ul className="mt-10 grid gap-8 sm:grid-cols-2 lg:grid-cols-4">
              {temas
                .filter((t) => t.nivel === nivel.id)
                .map((t) => (
                  <li key={t.id}>
                    <TarjetaTema tema={t} total={leccionesDe(t.id).length} />
                  </li>
                ))}
            </ul>
          </div>
        </section>
      ))}
    </>
  );
}
