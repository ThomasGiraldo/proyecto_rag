# noche_semana4.ps1  ---  lo que corre de noche para la semana 4 (grupo 2: Funciones).
# Uso (desde la raiz del repositorio):
#   powershell -ExecutionPolicy Bypass -File proyecto\noche_semana4.ps1
# Si se corta, se vuelve a lanzar igual: cada paso retoma donde iba.
#
#  1. Configuracion 3 de R1: repite solo las 28 preguntas que se agotaron por tiempo
#     (ahora el modelo tiene 400 s en vez de 120). Con el indice VIEJO, para que sea
#     comparable con las configuraciones 1 y 2. Luego califica con evaluar.py.
#  2. Reconstruye el indice con el material nuevo (conjuntos, funciones, arboles).
#  3. Benchmark de Funciones (FN, 25 preguntas) y el control de la linea fija "by auto".
#  4. El asistente completo sobre FN (correr_retomar.py) y su calificacion.

$env:PYTHONIOENCODING = "utf-8"
[Console]::OutputEncoding = [Text.Encoding]::UTF8   # leer bien la salida UTF-8 de Python
$utf8 = New-Object Text.UTF8Encoding $false            # escribir .json en UTF-8 sin BOM
$raiz = Split-Path -Parent $PSScriptRoot
$evaluar = Join-Path $raiz "Recursos\evaluar.py"
function Hora { Get-Date -Format 'yyyy-MM-dd HH:mm' }

# ---- 1. configuracion 3 (solo las que faltan) ----
Write-Host "`n===== 1. Configuracion 3, preguntas pendientes ($(Hora)) =====" -ForegroundColor Cyan
Push-Location (Join-Path $raiz "semana3\cambios")
python config3_retomar.py 2>&1 | Tee-Object -FilePath "salida_c3_repeticion.txt"
python $evaluar ..\..\Recursos\benchmark_R1.json respuestas_config3.json --paralelo 1 --informe informe_c3.json 2>&1 |
    Tee-Object -FilePath "resumen_c3.txt"
Pop-Location

# ---- 2. indice nuevo ----
Write-Host "`n===== 2. Indice con el material nuevo ($(Hora)) =====" -ForegroundColor Cyan
Push-Location (Join-Path $raiz "semana2\taller")
python indexar.py 2>&1 | Select-Object -Last 2
Pop-Location

# ---- 3. benchmark FN y linea fija ----
Write-Host "`n===== 3. Benchmark FN y linea fija 'by auto' ($(Hora)) =====" -ForegroundColor Cyan
Push-Location (Join-Path $raiz "semana4\cambios")
$b = python ..\..\Recursos\construir_benchmark.py ..\..\ConjuntoDatos\TeoriasIsabelle\Ejercicios\Ejercicios_funciones.thy --relacion FN --estilo libre
[IO.File]::WriteAllLines((Join-Path $PWD "bench_FN.json"), $b, $utf8)
$f = python ..\taller\respuesta_fija.py bench_FN.json "by auto"
[IO.File]::WriteAllLines((Join-Path $PWD "fija_FN.json"), $f, $utf8)
python $evaluar bench_FN.json fija_FN.json --paralelo 1 --informe informe_fija_FN.json 2>&1 |
    Tee-Object -FilePath "resumen_fija_FN.txt"

# ---- 4. el asistente sobre FN ----
Write-Host "`n===== 4. Asistente completo sobre FN ($(Hora)) =====" -ForegroundColor Cyan
python correr_retomar.py bench_FN.json FN 2>&1 | Tee-Object -FilePath "salida_FN.txt"
python $evaluar bench_FN.json respuestas_FN.json --paralelo 1 --informe informe_FN.json 2>&1 |
    Tee-Object -FilePath "resumen_FN.txt"
Pop-Location

Write-Host "`nListo ($(Hora))." -ForegroundColor Green
