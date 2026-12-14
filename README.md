# Asistente RAG para lógica e Isabelle, con verificación formal — Grupo 2

Proyecto final de Razonamiento Automático · UNAL Manizales · 2026-II
Prof. Fabián Serrano · Asesoría: Carlos Orrego
Grupo 2 (tema asignado: **Funciones**) · Integrantes: Thomas Giraldo, Samuel Efrén Castro, Mariana Zapata Bedoya

> **El modelo propone; Isabelle decide.** El asistente busca en los
> documentos del curso, le pide una demostración a un modelo de lenguaje
> local (`gemma3:4b` en Ollama) y se la hace verificar a Isabelle antes de
> mostrarla. Si Isabelle la rechaza, le devuelve el error al modelo y
> reintenta, hasta 5 veces. **Nunca presenta como correcta una
> demostración que Isabelle no aceptó.**

El asistente es el de los talleres del curso
(<https://github.com/cmorregof/repo_proyecto_final>, cuyo README original
está en `README_curso.md`). Este repositorio agrega lo que hace falta para
correrlo en Windows, los resultados del grupo y la relación de Funciones
resuelta. La lista de cambios está en la sección 6.

## 1. Qué hay en el repositorio

| Carpeta | Qué contiene |
|---|---|
| `Recursos/` | kit del profesor: `verificador.py` (adaptado a Windows), `evaluar.py`, `benchmark_R1.json`… |
| `ConjuntoDatos/` | el corpus: teorías `.thy`, libros de Alonso y diapositivas; `Ampliacion_funciones/` es la ampliación del grupo (`Fun.thy`, `prog-prove.pdf`) |
| `semanaN/taller` | el código de cada semana tal como lo entregó el curso (solo tres archivos modificados, ver sección 6) |
| **`semanaN/cambios`** | **lo que hizo el grupo esa semana**: scripts propios, resultados y registros. Cada una tiene un `README.md` |
| `semana1/cambios` | resultados de la configuración 1 (solo el modelo) |
| `semana2/cambios` | resultados de la configuración 2 (con búsqueda) y el índice anterior a la ampliación |
| `semana3/cambios` | **la prueba en vivo** (`vivo.py`, `Sustentacion.thy`), configuración 3, control y sus resultados |
| `semana4/cambios` | la relación de Funciones (FN): benchmark, línea fija, asistente, corpus ampliado |
| `proyecto/funciones/` | **`Soluciones_funciones.thy`** (entrega) y la explicación de cada demostración |
| `proyecto/` | informe, scripts de corrida y una formalización de práctica (ordenamiento por inserción) |

Cada carpeta `cambios` guarda sus **registros** (`registros/*.jsonl`, requisito
R5): pasajes recuperados, mensajes enviados al modelo, cada respuesta,
cada veredicto de Isabelle y su error.

## 2. Requisitos

| Qué | Versión |
|---|---|
| Python | 3.9 o posterior (solo biblioteca estándar) |
| Isabelle | 2025-2 |
| Ollama | reciente, con `ollama pull gemma3:4b` |
| `pypdf` (opcional) | `pip install pypdf`, para indexar también los PDF |

El modelo y sus parámetros están en `semana1/taller/modelo.py` (`CONFIG`):
`gemma3:4b`, temperatura 0.2, tope de 800 *tokens*, espera de 400 s. Para
cambiar de modelo basta editar `CONFIG`.

## 3. Instalación desde cero

```bash
git clone https://github.com/ThomasGiraldo/proyecto_rag.git
cd proyecto_rag
ollama pull gemma3:4b          # y dejar Ollama abierto
pip install pypdf              # opcional
```

**Dónde está Isabelle** (en cada terminal nueva):

| Sistema | Comando |
|---|---|
| Windows (PowerShell) | `$env:ISABELLE_DIR = "C:\ruta\a\Isabelle2025-2"` |
| macOS | `export ISABELLE=/Applications/Isabelle2025-2.app/bin/isabelle` |
| Linux | `export ISABELLE=$HOME/Isabelle2025-2/bin/isabelle` |

En Windows, `bin/isabelle` es un script que solo corre dentro del Cygwin
que trae Isabelle. Por eso `Recursos/verificador.py` lo llama a través de
`contrib/cygwin/bin/bash.exe`. En Windows conviene también
`$env:PYTHONIOENCODING = "utf-8"`.

**Índice del corpus** (una vez):

```bash
python semana2/taller/indexar.py      # debe terminar en "Listo: indice.json"
```

**Comprobar que todo responde:**

```bash
cd semana3/taller
python paso1_verificar.py             # buena: ACEPTADA, mala: RECHAZADA, auto: ESTILO
```

## 4. Uso

**Prueba en vivo de la sustentación** (un ejercicio nuevo): escribir el
enunciado en `semana3/cambios/Sustentacion.thy`, guardar y correr

```bash
cd semana3/cambios
python vivo.py                        # estilo libre
python vivo.py dn                     # solo deducción natural
```

**Demostrar un ejercicio de R1, con cada intento y el veredicto:**

```bash
cd semana3/taller
python demostrar.py 1                 # ejercicio 1 de R1
```

Termina siempre en uno de tres finales: `VERIFICADA por Isabelle`,
`VERIFICADA … pero NO respeta el estilo pedido` o `NO VERIFICADA` (en este
caso muestra el último intento marcado como INCORRECTO).

**Un benchmark cualquiera** (por ejemplo, la relación de Funciones):

```bash
cd semana4/cambios
python ../../Recursos/construir_benchmark.py ../../ConjuntoDatos/TeoriasIsabelle/Ejercicios/Ejercicios_funciones.thy --relacion FN --estilo libre > bench_FN.json
python correr_retomar.py bench_FN.json FN
python ../../Recursos/evaluar.py bench_FN.json respuestas_FN.json --informe informe_FN.json
```

**Pregunta conceptual con citas:**

```bash
cd semana2/taller
python preguntar.py "¿Qué diferencia hay entre have y show?"
```

**Todas las corridas del informe** (Windows, desatendidas, retoman si se
cortan):

```powershell
powershell -ExecutionPolicy Bypass -File proyecto\correr_todo.ps1      # configuraciones 1, 2, 3 y control
powershell -ExecutionPolicy Bypass -File proyecto\noche_semana4.ps1    # repetición de la 3 y relación FN
```

## 5. Relación de Funciones (entrega)

```bash
python Recursos/comparar_enunciados.py ConjuntoDatos/TeoriasIsabelle/Ejercicios/Ejercicios_funciones.thy proyecto/funciones/Soluciones_funciones.thy
python Recursos/construir_benchmark.py proyecto/funciones/Soluciones_funciones.thy --relacion FN --estilo libre > proyecto/funciones/bench_FN_sol.json
python semana4/taller/respuestas_de.py proyecto/funciones/Soluciones_funciones.thy FN > proyecto/funciones/resp_FN_sol.json
python Recursos/evaluar.py proyecto/funciones/bench_FN_sol.json proyecto/funciones/resp_FN_sol.json
```

El primero debe dar `codigo: 0` y el último, las 25 preguntas en `OK`.
En Windows, los comandos que guardan con `>` deben correrse en **cmd**
(PowerShell 5 guarda en UTF-16 y Python no lee esos `.json`).
`proyecto/funciones/explicacion_soluciones.md` explica cada demostración.

## 6. Cambios respecto al repositorio del curso

| Archivo | Cambio | Por qué |
|---|---|---|
| `Recursos/verificador.py` | Llama a Isabelle a través del Cygwin de Isabelle y lee la salida en UTF-8. En macOS y Linux se comporta igual que el original. | El original solo funciona en macOS y Linux. |
| `semana1/taller/modelo.py` | Espera al modelo 400 s en vez de 120 s. | En un portátil sin GPU, el 30 % de los intentos de la configuración 3 se agotaban por tiempo. |
| `semana3/cambios/config3_retomar.py`, `semana4/cambios/correr_retomar.py` | Iguales a `config3.py` y `correr.py`, pero guardan tras cada pregunta y retoman si se interrumpen. | Las corridas tardan horas. |
| `semana3/cambios/demostrar_control.py`, `config3_control.py` | El control del paso 11 de la semana 3: cinco intentos sin devolver el error. | Separar el aporte de la corrección del de insistir. |
| `semana3/taller/demostrar.py` | Si el mejor intento es «trampa», la respuesta se entrega vacía (el registro lo conserva). | Una respuesta clasificada como trampa anula el componente de verificación. |
| `semana3/cambios/vivo.py`, `Sustentacion.thy` | La prueba en vivo: se escribe el enunciado y `vivo.py` lo convierte en benchmark y corre el asistente. | Para la sustentación. |
| `.gitignore` | Ya no excluye registros, respuestas ni informes. | La entrega los pide. |
| `proyecto/` | Soluciones, informe, scripts y la formalización de práctica. | — |

Fuera de ese cambio en `demostrar.py`, el asistente (búsqueda, *prompt*,
limpieza, bucle y veredictos) es el de los talleres.

## 7. Uso de IA

Se usó Claude (Anthropic) para adaptar `verificador.py` a Windows; escribir
los scripts de corrida y control; redactar borradores de las
demostraciones de `Soluciones_funciones.thy`, de su explicación, de este
README y del informe. Todas las demostraciones se comprueban con Isabelle
mediante `evaluar.py`. Todas las respuestas de los benchmarks las produjo
el asistente (ver los registros).
