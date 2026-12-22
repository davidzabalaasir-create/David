import Link from "next/link";

export default function NoEncontrada() {
  return (
    <div className="mx-auto max-w-2xl px-4 py-24 text-center">
      <h1 className="text-4xl font-bold">No such file or directory</h1>
      <p className="mt-4">Esta página no existe o ha cambiado de sitio.</p>
      <Link href="/" className="mt-6 inline-block text-link underline">
        Ver todos los temas
      </Link>
    </div>
  );
}
