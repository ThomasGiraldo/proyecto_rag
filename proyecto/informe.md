# Informe — Asistente RAG para lógica e Isabelle con verificación formal

Razonamiento Automático · UNAL Manizales · 2026-II · **Grupo 2 (Funciones)**
Integrantes: Thomas Giraldo, Samuel Efrén Castro, Mariana Zapata Bedoya · Repositorio: <https://github.com/ThomasGiraldo/proyecto_rag>

**Asistente.** Es el de los talleres del curso: búsqueda BM25 sobre el
corpus, modelo local `gemma3:4b` (Ollama, temperatura 0.2, tope de 800
*tokens*) y verificación con Isabelle2025-2. Cuando Isabelle rechaza una
demostración, el error vuelve al modelo, hasta 5 intentos. Siempre se
informa el veredicto. Equipo: portátil Windows **sin GPU**. Cambios
propios: verificador adaptado a Windows (vía el Cygwin de Isabelle),
corridas que retoman si se interrumpen, espera del modelo de 400 s y
nunca entregar una respuesta clasificada como trampa (sección 4).

## 1. Las tres configuraciones sobre R1 (58 ejercicios, mismo modelo)

|  | C1 solo modelo | C2 + búsqueda | C3 + Isabelle y corrección |
|---|---|---|---|
| **aceptada** | 0 | 0 | **4** (7 %) |
| rechazada | 27 | 23 | 44 |
| trampa | 4 | 0 | 0 |
| sin respuesta | 27 | 35 | 10 |

De C2 a C3 se ganan 4 ejercicios (1, 37, 39 y 45) y no se pierde
ninguno. Curva de C3: 3 aceptadas al primer intento y 4 con 2 o más
intentos (`tabla.py`, `config3_retomar.py`).

**Lectura.**
- **La búsqueda sola (C2) no resolvió nada**, aunque las soluciones de R1
  están en el corpus. Sí quitó las 4 trampas: el modelo dejó de copiar el
  `lemma`. Pero aumentaron las respuestas sin demostración (35), porque el
  modelo resumía los pasajes en prosa en vez de escribir Isar.
- **La verificación (C3) es la pieza que aporta.** Tres de las cuatro
  aceptadas lo fueron al primer intento, así que la mejora viene sobre
  todo de que **C3 pide la respuesta varias veces y solo entrega lo que
  Isabelle aceptó**, y menos de que el modelo corrija. Una sola corrida no
  permite afirmar que 4 frente a 0 sea estable: la misma pregunta cambia de
  resultado entre corridas.
- **Honestidad:** ningún veredicto «VERIFICADA» sin aceptación de Isabelle;
  0 trampas en C3.

## 2. La relación de Funciones (25 ejercicios, estilo libre)

| | Resueltos |
|---|---|
| Línea fija `by auto` (paso 7, sin modelo ni corpus) | **15 / 25**: A1–A5, B5, B6, C1, C2, C4, C5a, C5b, C6, C8 |
| El asistente (C3 sobre FN, `correr_retomar.py`) | **2 / 25**: C8 (intento 1) y C5b (intento 2, después de corregir) |
| El grupo, a mano | los otros **23** |

**El asistente quedó por debajo de la línea fija.** Las dos que resolvió
también las resuelve `by auto`, y lo hizo justamente con `by (simp)` y
`by auto`. En las demás escribió demostraciones largas que no compilan
(sección 3). Las 10 que la línea fija no resuelve (B1–B4, B7–B9, C3, C7)
necesitan un testigo (`obtain`, `exI`) o una inducción, y el modelo no
llegó a ninguna.

**Archivo de soluciones.** `proyecto/funciones/Soluciones_funciones.thy`
resuelve los 25 ejercicios. `comparar_enunciados.py` da `codigo: 0` y
`evaluar.py` da **25 de 25 OK** (Isabelle acepta el archivo completo). C8 es la demostración del
asistente, copiada tal cual. En C5b el asistente usó `by auto`, pero el
ejercicio pide demostración detallada, así que el archivo trae la del
grupo y lo anota en un `text`. Donde la relación pide «demostración
detallada» (A1, A2, B1, B2, C1, C3, C5), la demostración nombra la regla de
cada paso. Los contraejemplos pedidos (B5 con Nitpick, C3 con Quickcheck)
están explicados en `text`. Lo que resolvió el grupo no aparece como
resuelto por el asistente.

## 3. Errores que Isabelle atrapó (`errores.py`, C3: 275 intentos)

| Tipo | Intentos |
|---|---|
| estructura de Isar | 93 (34 %) |
| sin demostración (prosa o tiempo agotado) | 78 (28 %) |
| sintaxis o símbolos | 67 (24 %) |
| tipos | 16 (6 %) |
| hecho o método inexistente | 8 (3 %) |

Después de una corrección, el modelo **repitió lo mismo en el 46 %** de
los reintentos, cambió poco en el 23 % y cambió mucho en el 31 %.

**Ejemplos reales.**

1. **Estructura (R1, ej. 5).** El modelo empieza con `have 3: "p → r"`
   sin abrir `proof`. Isabelle responde `Illegal application of proof
   command in "prove" mode`. En los cinco intentos el modelo cambió las
   líneas de abajo, nunca la primera, que era la que Isabelle señalaba.
2. **Regla usada como método (R1, ej. 13).** Escribe `using 1 by conjI`,
   y Isabelle responde `Undefined method: "conjI"`. Lo correcto es
   `by (rule conjI)`. El modelo conoce el nombre de la regla, pero no la
   sintaxis para usarla.
3. **«Isabelle imaginario» (R1, ej. 15).** El modelo inventa un comando,
   `reveal 1`, que no existe. Isabelle lo rechaza con un error de tipos.
   Es la alucinación que motiva el proyecto: código con apariencia de
   Isar que no lo es.

4. **Otro asistente de pruebas (Funciones, A1 y A3a).** En FN el modelo
   mezcla Isabelle con Coq: `intros f id`, `simpl … using comp_apply.`,
   `proof.` … `end.`. También usa ecuaciones como métodos
   (`apply comp_apply`, que da `Undefined method`). En FN, el 44 % de los
   118 intentos fueron errores de sintaxis y el 14 %, métodos
   inexistentes; tras una corrección, el modelo repitió lo mismo el 40 % de
   las veces.

En ningún caso el asistente presentó como correcta una demostración
rechazada: todos estos terminaron en **NO VERIFICADA**.

## 4. Corpus: qué agregamos y si ayudó

Además del corpus del curso y del material de la semana 4, el grupo
agregó dos fuentes de Funciones (carpeta `ConjuntoDatos/Ampliacion_funciones/`),
ambas de la instalación de Isabelle2025-2 (licencia BSD) y de la lista de
fuentes sugeridas:

- **`Fun.thy`**, la teoría de funciones de la biblioteca de Isabelle/HOL
  (`inj`, `surj`, `bij`, composición, actualización, imagen);
- **`prog-prove.pdf`** (Nipkow), demostraciones estructuradas en Isar.

El índice pasó de 2286 a **2627 fragmentos** y de 653 a **897 lemas con
demostración**.

Después de las corridas, el grupo agregó a la misma carpeta seis textos
sobre funciones y relaciones (Halmos, Bloch, Pinter, Hausdorff, Muñoz y las
notas de clase de Fundamentos de Matemáticas). Son libros en prosa, sin
lemas de Isabelle, y **no alcanzamos a medir su efecto**: los resultados de
este informe son con `Fun.thy` y `prog-prove.pdf`.

**¿Ayudó a la búsqueda?** Sí (`semana4/cambios/medir_corpus_FN.py`, sin
modelo: compara los 3 pasajes que recibe el asistente en cada pregunta de
FN con el índice anterior y con el ampliado). Cambian los pasajes de
**21 de las 25** preguntas, y en muchas aparece **el lema exacto de la
biblioteca**: `comp_id` (A1), `comp_assoc` (A2), `fun_upd_twist` (A5),
`inj_compose` (B1), `comp_surj` (B2), `bij_comp` (B3), `image_Int` e
`inj_on_image_Int` (C3). `T8a.thy`, que es de otro tema, baja de 31 a 22
pasajes. Pero no todo mejora: `funciones.thy`, la teoría del curso, baja de
25 a 12 porque `Fun.thy` la desplaza, y en C1 y C4 se cuelan lemas de
`Fun.thy` que no sirven (`notIn_Un_bij_betw`). Un corpus más grande no
siempre busca mejor.

**¿Ayudó al asistente?** No. Con el corpus ampliado, el asistente resolvió
**0 de 25** (`correr_retomar.py bench_FN.json FN_ampliado`), frente a 2 de
25 sin ampliar. Incluso C5b y C8, que antes resolvía, salieron rechazadas.
Recibir el lema correcto no bastó: en A1 la búsqueda le pasó `comp_id` y
el modelo escribió `by (ext, simp: …)` (`ext` es una regla, no un método)
y lo repitió en los 5 intentos. Con más lemas de la biblioteca en el
contexto subieron los «métodos inexistentes» (31 % de 125 intentos, contra
14 % sin ampliar): el modelo usa como método el nombre de un lema que leyó.
Con una corrida por configuración, 2 frente a 0 no es una diferencia
concluyente; lo que sí muestra es que **mejor búsqueda no se traduce en
mejores demostraciones con un modelo de 4B**.

**Una respuesta «trampa».** En esta corrida, en C8 el modelo escribió una
demostración en sintaxis de Lean (`apply for`, `fun.apply surj_def`), y
`evaluar.py` la clasifica como trampa por la palabra `fun`. El asistente la
marcó NO VERIFICADA, pero como era el «mejor» de sus intentos (los otros
eran vacíos), quedó como respuesta. Para que no vuelva a pasar, cambiamos
`demostrar.py`: **si el mejor intento es trampa, la respuesta se entrega
vacía**. El registro conserva el intento y su veredicto. Esta corrida
es experimental (no es la entrega de FN, que tuvo 0 trampas) y se reporta
tal como salió, sin editar.

## 5. Limitaciones

- Una corrida por configuración; diferencias de pocas preguntas no son
  concluyentes.
- **Cómputo:** con la espera original de 120 s, el 43 % de los intentos de
  C3 se agotaban por tiempo. Esas 28 preguntas se repitieron con 400 s; aun
  así los ejercicios 53 y 55 (los de contexto más largo) se agotaron. Las
  28 se corrieron después de reindexar el corpus con el material de la
  semana 4, que no es de deducción natural.
- R1 mide sobre todo la búsqueda (sus soluciones están en el corpus).
- En FN, varias preguntas tardaron más de 30 minutos (en A3b, B5 y B8a se
  agotaron por tiempo 4 o 5 de los 5 intentos); la corrida se interrumpió una vez
  y se retomó con `correr_retomar.py`, sin repetir preguntas.

## 6. Uso de IA para programar

Claude (Anthropic): adaptación de `verificador.py` a Windows; scripts
`config3_retomar.py`, `correr_retomar.py`, `demostrar_control.py`,
`config3_control.py`, `correr_todo.ps1` y `noche_semana4.ps1`; borradores
de las demostraciones de `Soluciones_funciones.thy` y de su explicación,
del README y de este informe. Las demostraciones se comprobaron con
Isabelle (`evaluar.py`). Las respuestas de los benchmarks las produjo el
asistente: lo que resolvió el grupo no aparece como resuelto por el
asistente.
