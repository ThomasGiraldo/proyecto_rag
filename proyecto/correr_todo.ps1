# correr_todo.ps1  ---  corre las configuraciones del benchmark publico R1 y las califica.
# Pensado para dejarlo corriendo de noche en un PC lento: va en orden, una cosa a la vez,
# y guarda la salida de cada paso en un .txt al lado de sus resultados.
#
# Uso (desde la raiz del repositorio):
#   powershell -ExecutionPolicy Bypass -File proyecto\correr_todo.ps1                 # todo
#   powershell -ExecutionPolicy Bypass -File proyecto\correr_todo.ps1 -Pasos c1,c2    # solo algunos
#
# Pasos:  c1 = configuracion 1 (solo el modelo)        -> semana1\cambios
#         c2 = configuracion 2 (con busqueda)           -> semana2\cambios
#         c3 = configuracion 3 (busqueda + Isabelle)    -> semana3\cambios (config3_retomar.py)
#         control = paso 11 (insistir sin corregir)     -> semana3\cambios (config3_control.py)
# Antes: Ollama abierto, y el portatil conectado y sin suspension.

param([string[]]$Pasos = @("c1", "c2", "c3", "control"))

$env:PYTHONIOENCODING = "utf-8"
$raiz = Split-Path -Parent $PSScriptRoot
$bench = Join-Path $raiz "Recursos\benchmark_R1.json"
$evaluar = Join-Path $raiz "Recursos\evaluar.py"

function Paso($nombre, $carpeta, $script, $respuestas, $informe) {
    Write-Host "`n===== $nombre  ($(Get-Date -Format 'yyyy-MM-dd HH:mm')) =====" -ForegroundColor Cyan
    Push-Location (Join-Path $raiz $carpeta)
    python $script 2>&1 | Tee-Object -FilePath "salida_$nombre.txt"
    Write-Host "`n--- calificando $respuestas con evaluar.py ---" -ForegroundColor Cyan
    python $evaluar $bench $respuestas --paralelo 1 --informe $informe 2>&1 |
        Tee-Object -FilePath "resumen_$nombre.txt"
    Pop-Location
}

if ($Pasos -contains "c1")      { Paso "c1"      "semana1\cambios" "..\taller\config1.py"         "respuestas_config1.json"  "informe_c1.json" }
if ($Pasos -contains "c2")      { Paso "c2"      "semana2\cambios" "..\taller\config2.py"         "respuestas_config2.json"  "informe_c2.json" }
if ($Pasos -contains "c3")      { Paso "c3"      "semana3\cambios" "config3_retomar.py" "respuestas_config3.json"  "informe_c3.json" }
if ($Pasos -contains "control") { Paso "control" "semana3\cambios" "config3_control.py" "respuestas_control.json"  "informe_control.json" }

Write-Host "`nListo ($(Get-Date -Format 'yyyy-MM-dd HH:mm')). Los resumenes quedaron en resumen_*.txt de cada carpeta cambios." -ForegroundColor Green
