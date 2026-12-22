# shellcheck shell=bash
# Funciones comunes de las misiones de administración de sistemas.
existe() { [[ -f $1 ]] || { mal "No encuentro $1."; return 1; }; }
# Quita comentarios, líneas vacías y espacios sobrantes.
limpio() { sed -e 's/#.*//' "$1" | awk 'NF {$1 = $1; print}'; }
