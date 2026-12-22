import type { Metadata } from "next";
import Link from "next/link";
import { SquareTerminal } from "lucide-react";
import "@fontsource-variable/inter";
import "@fontsource-variable/nunito";
import "./globals.css";
import { BotonTema } from "@/components/boton-tema";
import { niveles } from "@/lib/temas";

export const metadata: Metadata = {
  title: { default: "Aprende Linux", template: "%s | Aprende Linux" },
  description: "Apuntes de Linux y administración de sistemas en español, paso a paso.",
};

// Se ejecuta antes del primer pintado para que no parpadee el tema.
const scriptTema = `try{var t=localStorage.getItem("tema")}catch(e){}
document.documentElement.dataset.theme=t||(matchMedia("(prefers-color-scheme: dark)").matches?"dark":"light")`;

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="es" data-theme="light" suppressHydrationWarning>
      <head>
        <script dangerouslySetInnerHTML={{ __html: scriptTema }} />
      </head>
      <body className="flex min-h-screen flex-col antialiased">
        <header className="sticky top-0 z-10 border-b border-line bg-bg font-ui">
          <div className="mx-auto flex h-16 max-w-6xl items-center gap-6 px-4">
            <Link href="/" className="flex items-center gap-2 text-lg font-bold whitespace-nowrap text-heading">
              <SquareTerminal className="text-link" aria-hidden />
              Aprende Linux
            </Link>
            <nav aria-label="Niveles" className="hidden gap-6 text-sm font-semibold md:flex">
              {niveles.map((n) => (
                <Link key={n.id} href={`/#${n.id}`} className="hover:text-link">
                  {n.titulo}
                </Link>
              ))}
            </nav>
            <div className="ml-auto">
              <BotonTema />
            </div>
          </div>
        </header>
        <main className="flex-1">{children}</main>
        <footer className="border-t border-line bg-bg-alt">
          <p className="mx-auto max-w-6xl px-4 py-8 text-sm text-muted">
            Aprende Linux: apuntes de ASIR, escritos en Markdown.
          </p>
        </footer>
      </body>
    </html>
  );
}
