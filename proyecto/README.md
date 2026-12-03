# Asistente RAG para lógica e Isabelle, con verificación formal

Proyecto final de Razonamiento Automático (UNAL Manizales, 2026-II).
Autora: Tatiana Valencia.

> **El modelo propone; Isabelle decide.** El asistente busca en los
> documentos del curso, le pide una demostración a un modelo de lenguaje
> local y se la hace verificar a Isabelle antes de mostrarla. Si Isabelle
> la rechaza, le devuelve el error al modelo y reintenta, hasta 5 veces.
> Nunca presenta como correcta una demostración que Isabelle no aceptó.

Este repositorio parte del repositorio del curso
(<https://github.com/cmorregof/repo_proyecto_final>, kit del profesor
Fabián Serrano y talleres de Carlos Orrego) y agrega lo que está en
`proyecto/` y los cambios listados en la sección 5.

## 1. Requisitos

| Qué | Versión | Para qué |
|---|---|---|
| Isabelle | 2025-2 | verificar las demostraciones |
| Python | 3.9 o posterior | todo el código (solo biblioteca estándar) |
| Ollama | cualquiera reciente | el modelo de lenguaje, local y gratuito |
| `pypdf` (opcional) | — | indexar también los PDF del corpus: `pip install pypdf` |

Modelo usado en las tres configuraciones: **`gemma3:4b`**, temperatura
0.2, tope de 800 *tokens* de salida (`semana1/taller/modelo.py`). Se cambia
de modelo editando `CONFIG` en ese archivo.

## 2. Instalación desde cero

```bash
git clone <URL de este repositorio>
cd repo_proyecto_final
ollama pull gemma3:4b
```

Indicar dónde está Isabelle:

- **macOS / Linux**: `export ISABELLE=/ruta/a/Isabelle2025-2/bin/isabelle`
- **Windows** (PowerShell): `$env:ISABELLE_DIR = "C:\ruta\a\Isabelle2025-2"`.
  En Windows, `bin/isabelle` es un script que solo corre dentro del Cygwin
  que trae Isabelle; `Recursos/verificador.py` (versión adaptada, ver la
  sección 5) lo llama a través de `contrib/cygwin/bin/bash.exe`.

Construir el índice del corpus (una sola vez):

```bash
cd semana2/taller
python indexar.py            # crea indice.json
python medir_recuperacion.py # comprueba que la búsqueda encuentra las soluciones
```

Comprobar que Isabelle responde:

```bash
cd ../../semana3/taller
python paso1_verificar.py    # buena: ACEPTADA, mala: RECHAZADA, auto: ESTILO
```

## 3. Uso

**Demostrar un ejercicio del benchmark, mostrando cada intento y el veredicto:**

```bash
cd semana3/taller
python demostrar.py 5
```

**Pregunta conceptual con citas (R1, R2):**

```bash
cd semana2/taller
python preguntar.py "¿Qué diferencia hay entre have y show?"
```

**Las tres configuraciones del informe, calificadas con `evaluar.py`:**

```powershell
# Windows: de noche, una tras otra
powershell -ExecutionPolicy Bypass -File proyecto\correr_todo.ps1
```

| Configuración | Script | Resultado |
|---|---|---|
| 1. Solo el modelo | `semana1/taller/config1.py` | `respuestas_config1.json`, `informe_c1.json` |
| 2. + búsqueda | `semana2/taller/config2.py` | `respuestas_config2.json`, `informe_c2.json` |
| 3. + Isabelle y corrección | `semana3/taller/config3_retomar.py` | `respuestas_config3.json`, `informe_c3.json` |
| Control (paso 11) | `semana3/taller/config3_control.py` | `respuestas_control.json`, `informe_control.json` |

Los registros (requisito R5) quedan en `registros/*.jsonl` de cada
carpeta `taller`: pasajes recuperados, mensajes enviados al modelo, cada
respuesta, cada veredicto de Isabelle y su error.

## 4. Formalización propia

`proyecto/formalizacion/`: **ordenamiento por inserción y su
corrección**, 10 ejercicios (3 [*], 5 [**], 2 [***]).

```bash
python Recursos/comparar_enunciados.py proyecto/formalizacion/Insercion_enunciados.thy proyecto/formalizacion/Insercion_soluciones.thy
python Recursos/verificador.py proyecto/formalizacion/Insercion_soluciones.thy
python Recursos/construir_benchmark.py proyecto/formalizacion/Insercion_soluciones.thy --relacion INS --estilo libre > proyecto/formalizacion/bench_INS.json
```

El argumento informal y su correspondencia con cada lema están en
`proyecto/formalizacion/informe_informal_formal.md`.

## 5. Cambios respecto al repositorio del curso

| Archivo | Cambio | Por qué |
|---|---|---|
| `Recursos/verificador.py` | Llama a Isabelle a través del Cygwin de Isabelle en Windows y lee la salida en UTF-8. En macOS y Linux se comporta igual que el original. | El original solo funciona en macOS y Linux. |
| `semana3/taller/config3_retomar.py` | Igual que `config3.py`, pero guarda tras cada pregunta y retoma si se interrumpe. Usa `demostrar()` sin cambios. | Una corrida de 58 preguntas tarda horas en un portátil sin GPU. |
| `semana3/taller/demostrar_control.py`, `config3_control.py` | El control del paso 11: cinco intentos sin devolver el error de Isabelle. | Separar lo que aporta la corrección de lo que aporta insistir. |
| `proyecto/` | Formalización, script de corridas, README e informe. | — |

El asistente (búsqueda, *prompt*, limpieza, bucle de verificación y
veredictos) es el de los talleres del curso, sin cambios.

## 6. Uso de IA para programar

Se usó Claude (Anthropic) para: adaptar `verificador.py` a Windows,
escribir `config3_retomar.py`, `demostrar_control.py`,
`config3_control.py` y `correr_todo.ps1`, y redactar borradores de la
formalización y de la documentación. Las demostraciones de la
formalización se comprueban con Isabelle (`verificador.py`), y las
respuestas de los benchmarks las produce el asistente (ver los registros).
