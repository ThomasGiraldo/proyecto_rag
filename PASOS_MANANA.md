# Pasos para la mañana (unos 15 minutos)

Todo desde la carpeta del proyecto, en **PowerShell**:

```powershell
cd C:\Users\thoma\OneDrive\Desktop\repo_proyecto_final
$env:PYTHONIOENCODING = "utf-8"
```

## 1. Comprobar que la corrida terminó

```powershell
Get-Content semana4\taller\resumen_FN.txt -Tail 8
```

Debe mostrar el `Resumen` de 25 preguntas. Si el archivo no existe o
sigue diciendo `sin respuesta 25`, avísale a Claude antes de seguir.

## 2. Verificar las soluciones de Funciones con Isabelle (≈ 1 min)

```powershell
python Recursos\verificador.py proyecto\funciones\Soluciones_funciones.thy
```

Debe decir **`Correcta`**. Si dice `Rechazada`, copia el mensaje
completo y pégaselo a Claude: trae la línea del error y se corrige ahí
mismo.

## 3. Comprobarlas como las ve el evaluador (≈ 10 min)

Esto va en **cmd**, no en PowerShell (en PowerShell 5, `>` guarda los
archivos en UTF-16 y Python no puede leerlos). Abre cmd y pega:

```
cd C:\Users\thoma\OneDrive\Desktop\repo_proyecto_final
set PYTHONIOENCODING=utf-8
python Recursos\comparar_enunciados.py ConjuntoDatos\TeoriasIsabelle\Ejercicios\Ejercicios_funciones.thy proyecto\funciones\Soluciones_funciones.thy
python Recursos\construir_benchmark.py proyecto\funciones\Soluciones_funciones.thy --relacion FN --estilo libre > proyecto\funciones\bench_FN_sol.json
python semana4\taller\respuestas_de.py proyecto\funciones\Soluciones_funciones.thy FN > proyecto\funciones\resp_FN_sol.json
python Recursos\evaluar.py proyecto\funciones\bench_FN_sol.json proyecto\funciones\resp_FN_sol.json --paralelo 1
```

- El primero: `enunciados: 25   soluciones: 25` y nada más.
- El último: las 25 en `OK`. Si alguna sale `NO`, pégale a Claude el
  bloque de esa pregunta.

## 4. Subir todo a GitHub

```powershell
git add -A
git commit -m "Resultados semana 4, soluciones de Funciones e informe"
git push
```

## 5. Escribirle a Claude

Con «listo» basta: Claude revisa los resultados y termina el informe.
