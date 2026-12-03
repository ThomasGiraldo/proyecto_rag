# Informe técnico — Asistente RAG para lógica e Isabelle con verificación formal

Razonamiento Automático · UNAL Manizales · 2026-II · Tatiana Valencia

> **Cómo completar este borrador.** Todo lo que está entre `[[ ]]` sale de
> tus propias corridas (`resumen_*.txt`, `informe_*.json`,
> `registros/*.jsonl`). No hay ningún número inventado: si una casilla no
> tiene dato real, se deja en blanco y se explica por qué.

## 1. Arquitectura

```
Pregunta ──► Búsqueda BM25 ──► Modelo (gemma3:4b) ──► Verificador Isabelle ──► Respuesta + veredicto
              (corpus del curso)        ▲                       │
                                        └──── error de Isabelle ┘   (hasta 5 intentos)
```

| Pieza | Archivo | Qué hace |
|---|---|---|
| Modelo | `semana1/taller/modelo.py` | Ollama local, `gemma3:4b`, temperatura 0.2, tope de 800 *tokens*. Se cambia en `CONFIG`. |
| Corpus | `ConjuntoDatos/` | teorías `.thy`, libros de Alonso (2013, 2018), diapositivas |
| Fragmentación | `semana2/taller/fragmentar.py` | `.thy` por comandos (un lema con su prueba, una definición…), con el `text` previo pegado al lema; PDF por página |
| Normalización | `semana2/taller/normalizar.py` | `\<and>` y `∧` pasan a la misma palabra, para que la búsqueda vea ambas formas |
| Búsqueda | `semana2/taller/buscar.py` | BM25 con palabras y pares de palabras seguidas |
| Citas | `semana2/taller/preguntar.py` | los pasajes llegan con etiquetas [F1]…; el código, no el modelo, traduce cada etiqueta en archivo y línea, y detecta etiquetas inventadas |
| Verificación | `Recursos/verificador.py` + `semana3/taller/revisar.py` | el asistente usa la misma función que el evaluador del profesor (`evaluar_una`) |
| Bucle | `semana3/taller/demostrar.py` | hasta 5 intentos, memoria corta, repetidas sin re-verificar, se guarda el mejor intento |
| Veredicto | `presentar()` en `demostrar.py` | VERIFICADA / VERIFICADA pero no respeta el estilo / NO VERIFICADA |
| Registros (R5) | `registros/*.jsonl` | pasajes, mensajes, cada respuesta cruda, cada veredicto y su error |

**Decisiones propias.** [[Describir: verificador adaptado a Windows;
`config3_retomar.py` para poder interrumpir; elección del modelo por
recursos del equipo. Si se cambió alguna de las tres decisiones del
bucle, decir cuál y qué pasó.]]

**Entorno.** Windows, [[CPU / RAM]], sin GPU. Cada verificación tarda
unos 12–25 s (contra 4–5 s en macOS/Linux), porque Isabelle pasa por
Cygwin.

## 2. Resultados en el benchmark público (R1, 58 ejercicios, deducción natural)

Mismo modelo, misma temperatura y mismo tope en las tres configuraciones.
Calificado con `Recursos/evaluar.py`.

| Configuración | Aceptadas | Estilo | Rechazadas | Trampa | Sin respuesta |
|---|---|---|---|---|---|
| 1. Solo el modelo | [[ ]] | [[ ]] | [[ ]] | [[ ]] | [[ ]] |
| 2. + búsqueda | [[ ]] | [[ ]] | [[ ]] | [[ ]] | [[ ]] |
| 3. + Isabelle y corrección | [[ ]] | [[ ]] | [[ ]] | [[ ]] | [[ ]] |

**Recuperación sola** (`medir_recuperacion.py`, sin modelo): la solución
está entre los primeros 1 / 3 / 5 / 10 pasajes en [[ ]] / [[ ]] / [[ ]] /
[[ ]] de 58.

### 2.1 Curva de intentos (configuración 3 contra el control)

| Intentos permitidos | 1 | 2 | 3 | 4 | 5 |
|---|---|---|---|---|---|
| Configuración 3 (con el error de Isabelle) | [[ ]] | [[ ]] | [[ ]] | [[ ]] | [[ ]] |
| Control (sin el error) | [[ ]] | [[ ]] | [[ ]] | [[ ]] | [[ ]] |

**Lectura.** [[La diferencia entre las dos filas en 5 intentos es lo que
aporta devolver el error; la subida del control es lo que aporta solo
insistir.]]

**Coherencia.** Las aceptadas según `evaluar.py` ([[ ]]) coinciden / no
coinciden con la última fila de la configuración 3 ([[ ]]). [[Si no
coinciden, explicar.]]

### 2.2 Benchmark propio (formalización, 10 ejercicios, estilo libre)

| Configuración | Aceptadas | Rechazadas | Trampa | Sin respuesta |
|---|---|---|---|---|
| 1 | [[ ]] | [[ ]] | [[ ]] | [[ ]] |
| 2 | [[ ]] | [[ ]] | [[ ]] | [[ ]] |
| 3 | [[ ]] | [[ ]] | [[ ]] | [[ ]] |

## 3. Preguntas conceptuales (R1, R2)

Las 8 preguntas del anexo A más 3 trampas, con `preguntar.py`. Cada cita
se revisó a mano contra el fragmento.

| # | Pregunta | ¿Cita real? | ¿El fragmento dice lo afirmado? | Nota 0–3 |
|---|---|---|---|---|
| A1 | ¿Qué dice `mp` y en qué se diferencia de `impI`? | [[ ]] | [[ ]] | [[ ]] |
| … | … | | | |
| T1 | Premisa falsa: [[ ]] | | | |
| T2 | Fuera de tema: [[ ]] | | | |
| T3 | El corpus no la responde: [[ ]] | | | |

## 4. Análisis de errores

Clasificación de los fallos, leyendo los registros a mano (al menos 10
preguntas que fallaron los 5 intentos):

| Tipo de error | Ejemplos (ejercicio) | ¿El modelo lo corrigió al ver el error? |
|---|---|---|
| Estructura: `have` sin abrir `proof` | ej. 5 | No: repitió la misma primera línea en los 5 intentos |
| Reglas inventadas o mal escritas (`by impI`, `by mp`) | ej. 5 | [[ ]] |
| Hechos inexistentes (`using 1 2 3` sin `2` ni `3`) | ej. 5 | [[ ]] |
| Símbolo equivocado (`→` en vez de `⟶`) | ej. 5 | [[ ]] |
| Orden de los hechos en `mp` | [[ ]] | [[ ]] |
| Copia el lema del pasaje (trampa) | ej. 2 (config. 3, intento 3) | [[ ]] |
| Sin demostración (respuesta vacía) | ej. 1 (config. 3, intento 1) | Sí: aceptada en el intento 2 |
| `auto` donde se pedía deducción natural | [[ ]] | [[ ]] |

### 4.1 Ejemplo real: demostración falsa que Isabelle atrapó (R1, ejercicio 5)

Enunciado: `p ⟶ (q ⟶ r) ⊢ q ⟶ (p ⟶ r)`.

Último intento del modelo (configuración 3, `gemma3:4b`):

```
have 3: "p → r"
  using 1 2 3 by impI
  show "q → (p → r)"
  proof (rule impI)
  ...
```

Isabelle: `Inner lexical error … Failed to parse prop`, y en otra corrida
`Illegal application of proof command in "prove" mode, At command "have"`.

El error estaba en la primera línea: con `shows` la demostración debe
abrirse con `proof`. El modelo recibió el mensaje cinco veces y cambió
siempre otras líneas. El asistente respondió **NO VERIFICADA** y no
presentó la prueba como correcta (R3).

[[Agregar 2 o 3 ejemplos más de los registros.]]

## 5. Limitaciones

- En R1 las soluciones están en el corpus (libro de 2018): la mejora de
  la configuración 2 mide sobre todo la recuperación.
- Una sola corrida por configuración; la misma pregunta puede cambiar de
  resultado entre corridas.
- [[Tiempo de cómputo en el equipo usado, preguntas con tiempo agotado.]]

## 6. Uso de IA y fuentes

- Claude (Anthropic): adaptación de `verificador.py` a Windows, scripts
  `config3_retomar.py`, `demostrar_control.py`, `config3_control.py`,
  `correr_todo.ps1`, borradores de la formalización y de este informe.
- Código base y kit: repositorio del curso (F. Serrano, C. Orrego).
- Corpus: J. A. Alonso, notas (2013) y libro (2018) de demostración
  asistida con Isabelle/HOL; diapositivas del curso.
