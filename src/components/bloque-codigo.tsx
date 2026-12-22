"use client";

import { useRef, useState } from "react";
import { Check, Copy } from "lucide-react";

export function BloqueCodigo({ children }: { children: React.ReactNode }) {
  const ref = useRef<HTMLPreElement>(null);
  const [copiado, setCopiado] = useState(false);

  async function copiar() {
    try {
      await navigator.clipboard.writeText(ref.current?.textContent?.trimEnd() ?? "");
      setCopiado(true);
      setTimeout(() => setCopiado(false), 1500);
    } catch {
      // Sin permiso para el portapapeles: se puede seleccionar a mano.
    }
  }

  return (
    <div className="relative">
      <pre ref={ref} tabIndex={0}>{children}</pre>
      <button
        type="button"
        onClick={copiar}
        aria-label={copiado ? "Copiado" : "Copiar código"}
        className="absolute top-2 right-2 grid size-9 cursor-pointer place-items-center rounded-md bg-[#202938] text-gray-300 hover:text-white"
      >
        {copiado ? <Check size={16} aria-hidden /> : <Copy size={16} aria-hidden />}
      </button>
    </div>
  );
}
