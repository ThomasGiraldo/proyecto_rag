#!/usr/bin/env bash
# noche_semana4.sh  ---  lo que corre de noche para la semana 4 (grupo 2: Funciones).
# Uso (desde la raiz del repositorio):
#   bash proyecto/noche_semana4.sh
# Si se corta, se vuelve a lanzar igual: cada paso retoma donde iba.
#
#  1. Configuracion 3 de R1: repite solo las 28 preguntas que se agotaron por tiempo
#     (ahora el modelo tiene 400 s en vez de 120). Con el indice VIEJO, para que sea
#     comparable con las configuraciones 1 y 2. Luego califica con evaluar.py.
#  2. Reconstruye el indice con el material nuevo (conjuntos, funciones, arboles).
#  3. Benchmark de Funciones (FN, 25 preguntas) y el control de la linea fija "by auto".
#  4. El asistente completo sobre FN (correr_retomar.py) y su calificacion.

export PYTHONIOENCODING="utf-8"

# Directorio raiz = carpeta padre de la carpeta donde esta este script
raiz="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
evaluar="$raiz/Recursos/evaluar.py"

hora() { date '+%Y-%m-%d %H:%M'; }

# Colores ANSI (equivalente a -ForegroundColor)
cyan=$'\033[36m'
verde=$'\033[32m'
reset=$'\033[0m'

# ---- 1. configuracion 3 (solo las que faltan) ----
printf '\n%s===== 1. Configuracion 3, preguntas pendientes (%s) =====%s\n' "$cyan" "$(hora)" "$reset"
pushd "$raiz/semana3/cambios" > /dev/null
python3 config3_retomar.py 2>&1 | tee salida_c3_repeticion.txt
python3 "$evaluar" ../../Recursos/benchmark_R1.json respuestas_config3.json --paralelo 1 --informe informe_c3.json 2>&1 |
    tee resumen_c3.txt
popd > /dev/null

# ---- 2. indice nuevo ----
printf '\n%s===== 2. Indice con el material nuevo (%s) =====%s\n' "$cyan" "$(hora)" "$reset"
pushd "$raiz/semana2/taller" > /dev/null
python3 indexar.py 2>&1 | tail -n 2
popd > /dev/null

# ---- 3. benchmark FN y linea fija ----
printf '\n%s===== 3. Benchmark FN y linea fija "by auto" (%s) =====%s\n' "$cyan" "$(hora)" "$reset"
pushd "$raiz/semana4/cambios" > /dev/null
python3 ../../Recursos/construir_benchmark.py ../../ConjuntoDatos/TeoriasIsabelle/Ejercicios/Ejercicios_funciones.thy --relacion FN --estilo libre > bench_FN.json
python3 ../taller/respuesta_fija.py bench_FN.json "by auto" > fija_FN.json
python3 "$evaluar" bench_FN.json fija_FN.json --paralelo 1 --informe informe_fija_FN.json 2>&1 |
    tee resumen_fija_FN.txt

# ---- 4. el asistente sobre FN ----
printf '\n%s===== 4. Asistente completo sobre FN (%s) =====%s\n' "$cyan" "$(hora)" "$reset"
python3 correr_retomar.py bench_FN.json FN 2>&1 | tee salida_FN.txt
python3 "$evaluar" bench_FN.json respuestas_FN.json --paralelo 1 --informe informe_FN.json 2>&1 |
    tee resumen_FN.txt
popd > /dev/null

printf '\n%sListo (%s).%s\n' "$verde" "$(hora)" "$reset"
