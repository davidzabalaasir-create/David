"use client";

import { Moon, Sun } from "lucide-react";

export function BotonTema() {
  function cambiar() {
    const raiz = document.documentElement;
    const nuevo = raiz.dataset.theme === "dark" ? "light" : "dark";
    raiz.dataset.theme = nuevo;
    try {
      localStorage.setItem("tema", nuevo);
    } catch {
      // Sin almacenamiento, el tema dura hasta recargar.
    }
  }

  return (
    <button
      type="button"
      onClick={cambiar}
      aria-label="Cambiar entre modo claro y oscuro"
      className="grid size-10 cursor-pointer place-items-center rounded-md hover:bg-bg-alt"
    >
      <Moon className="icono-luna" size={20} aria-hidden />
      <Sun className="icono-sol" size={20} aria-hidden />
    </button>
  );
}
