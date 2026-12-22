import {
  Archive, BadgeCheck, Compass, Cpu, Database, FileText, Globe, HardDrive, KeyRound,
  Lock, Network, Package, ScrollText, ShieldCheck, SquareTerminal, Users, type LucideIcon,
} from "lucide-react";

export const niveles = [
  { id: "principiante", titulo: "Principiante", descripcion: "Lo básico para moverte por la terminal sin miedo." },
  { id: "administracion", titulo: "Administración", descripcion: "Usuarios, procesos, paquetes y discos: el día a día de un sistema." },
  { id: "redes", titulo: "Redes y seguridad", descripcion: "Conecta, protege y vigila tus máquinas." },
  { id: "servidores", titulo: "Servidores", descripcion: "Publica una web con HTTPS, base de datos y copias de seguridad." },
] as const;

export type Tema = {
  id: string;
  nivel: (typeof niveles)[number]["id"];
  titulo: string;
  descripcion: string;
  color: string;
  icono: LucideIcon;
};

// El id de cada tema es también el nombre de su carpeta en contenido/.
export const temas: Tema[] = [
  { id: "primeros-pasos", nivel: "principiante", titulo: "Primeros pasos", descripcion: "Qué es Linux y qué distribución elegir.", color: "#2f8f5b", icono: Compass },
  { id: "terminal", nivel: "principiante", titulo: "La terminal", descripcion: "Muévete entre carpetas y maneja archivos.", color: "#d6406b", icono: SquareTerminal },
  { id: "texto", nivel: "principiante", titulo: "Texto y filtros", descripcion: "Lee, busca y encadena comandos.", color: "#c96a12", icono: FileText },
  { id: "permisos", nivel: "principiante", titulo: "Permisos", descripcion: "Quién puede leer, escribir y ejecutar.", color: "#16877a", icono: Lock },
  { id: "usuarios", nivel: "administracion", titulo: "Usuarios y grupos", descripcion: "Crea cuentas y reparte privilegios.", color: "#6b7a2c", icono: Users },
  { id: "procesos", nivel: "administracion", titulo: "Procesos y servicios", descripcion: "Controla qué se está ejecutando.", color: "#a87708", icono: Cpu },
  { id: "paquetes", nivel: "administracion", titulo: "Paquetes", descripcion: "Instala, actualiza y elimina software.", color: "#6f68b5", icono: Package },
  { id: "discos", nivel: "administracion", titulo: "Discos y archivos", descripcion: "Cómo se organiza y se monta el almacenamiento.", color: "#2f74a6", icono: HardDrive },
  { id: "redes", nivel: "redes", titulo: "Red básica", descripcion: "Direcciones, rutas y diagnóstico.", color: "#1f7fae", icono: Network },
  { id: "ssh", nivel: "redes", titulo: "SSH", descripcion: "Entra en otras máquinas de forma segura.", color: "#8a55a8", icono: KeyRound },
  { id: "cortafuegos", nivel: "redes", titulo: "Cortafuegos", descripcion: "Decide qué tráfico entra en tu servidor.", color: "#c24a3a", icono: ShieldCheck },
  { id: "registros", nivel: "redes", titulo: "Registros", descripcion: "Averigua qué ha pasado y cuándo.", color: "#53708c", icono: ScrollText },
  { id: "web", nivel: "servidores", titulo: "Servidor web", descripcion: "Publica una o varias webs con Apache.", color: "#c25a1e", icono: Globe },
  { id: "https", nivel: "servidores", titulo: "HTTPS", descripcion: "Certificados gratis que se renuevan solos.", color: "#2f8f5b", icono: BadgeCheck },
  { id: "bases-de-datos", nivel: "servidores", titulo: "Bases de datos", descripcion: "MariaDB con los permisos justos.", color: "#2f74a6", icono: Database },
  { id: "copias", nivel: "servidores", titulo: "Copias y tareas", descripcion: "Automatiza copias que puedas recuperar.", color: "#8a55a8", icono: Archive },
];

export const buscarTema = (id: string) => temas.find((t) => t.id === id);
