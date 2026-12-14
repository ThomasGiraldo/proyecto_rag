#!/usr/bin/env bash
# correr_todo.sh  ---  corre las configuraciones del benchmark publico R1 y las califica.
# Pensado para dejarlo corriendo de noche en un PC lento: va en orden, una cosa a la vez,
# y guarda la salida de cada paso en un .txt al lado de sus resultados.
#
# Uso (desde la raiz del repositorio):
#   bash proyecto/correr_todo.sh                 # todo
#   bash proyecto/correr_todo.sh c1 c2           # solo algunos (tambien vale c1,c2)
#
# Pasos:  c1 = configuracion 1 (solo el modelo)        -> semana1/cambios
#         c2 = configuracion 2 (con busqueda)           -> semana2/cambios
#         c3 = configuracion 3 (busqueda + Isabelle)    -> semana3/cambios (config3_retomar.py)
#         control = paso 11 (insistir sin corregir)     -> semana3/cambios (config3_control.py)
# Antes: Ollama abierto, y el portatil conectado y sin suspension.

export PYTHONIOENCODING="utf-8"

# Pasos a correr: argumentos separados por espacios o comas; por defecto, todos
if [ "$#" -eq 0 ]; then
    pasos=(c1 c2 c3 control)
else
    IFS=', ' read -r -a pasos <<< "$*"
fi

raiz="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
bench="$raiz/Recursos/benchmark_R1.json"
evaluar="$raiz/Recursos/evaluar.py"

cyan=$'\033[36m'
verde=$'\033[32m'
reset=$'\033[0m'

hora() { date '+%Y-%m-%d %H:%M'; }

# Uso: paso NOMBRE CARPETA SCRIPT RESPUESTAS INFORME
paso() {
    local nombre="$1" carpeta="$2" script="$3" respuestas="$4" informe="$5"
    printf '\n%s===== %s  (%s) =====%s\n' "$cyan" "$nombre" "$(hora)" "$reset"
    pushd "$raiz/$carpeta" > /dev/null
    python3 "$script" 2>&1 | tee "salida_$nombre.txt"
    printf '\n%s--- calificando %s con evaluar.py ---%s\n' "$cyan" "$respuestas" "$reset"
    python3 "$evaluar" "$bench" "$respuestas" --paralelo 1 --informe "$informe" 2>&1 |
        tee "resumen_$nombre.txt"
    popd > /dev/null
}

# Devuelve 0 si el paso fue pedido
pedido() {
    local p
    for p in "${pasos[@]}"; do
        [ "$p" = "$1" ] && return 0
    done
    return 1
}

pedido c1      && paso "c1"      "semana1/cambios" "../taller/config1.py"         "respuestas_config1.json"  "informe_c1.json"
pedido c2      && paso "c2"      "semana2/cambios" "../taller/config2.py"         "respuestas_config2.json"  "informe_c2.json"
pedido c3      && paso "c3"      "semana3/cambios" "config3_retomar.py" "respuestas_config3.json"  "informe_c3.json"
pedido control && paso "control" "semana3/cambios" "config3_control.py" "respuestas_control.json"  "informe_control.json"

printf '\n%sListo (%s). Los resumenes quedaron en resumen_*.txt de cada carpeta cambios.%s\n' "$verde" "$(hora)" "$reset"
