# Ordenamiento por inserción: del argumento informal a los lemas

Formalización propia del proyecto final de Razonamiento Automático
(Isabelle2025-2). Archivos:

- `Insercion_enunciados.thy`: los 10 ejercicios, terminados en `oops`.
- `Insercion_soluciones.thy`: los mismos lemas, demostrados.
- `bench_INS.json`: el benchmark construido con `construir_benchmark.py`.

El tema no se vio en clase: ninguna teoría de `ConjuntoDatos/` define
ordenamiento por inserción. (La máquina de pila, `T7.thy`, y el espejo de
árboles, `T6.thy`, sí aparecen en el corpus, y por eso se descartaron.)

## 1. Qué se quiere demostrar

**Teorema.** Para toda lista de naturales `xs`, la lista `ordena xs`
(a) está ordenada y (b) es una permutación de `xs`.

Las dos partes son necesarias. Una función que devuelve siempre `[]`
cumple (a) y no (b); la identidad cumple (b) y no (a).

En Isabelle:

| Idea informal | Definición formal |
|---|---|
| «insertar `x` en su lugar» | `inserta x xs`: recorre `xs` y pone `x` antes del primer elemento que no es menor que él |
| «ordenar por inserción» | `ordena (x # xs) = inserta x (ordena xs)` |
| «está ordenada» | `ordenada`: cada elemento es `≤` que el siguiente |
| «es permutación» | para todo valor `a`, `cuenta a (ordena xs) = cuenta a xs` |

Decisión: la permutación se expresa contando apariciones (`cuenta`), y no
con multiconjuntos (`mset`). Así todo queda definido en el mismo archivo,
con funciones recursivas simples, como en las teorías del curso.

## 2. Parte (b): ordenar es una permutación

**Argumento informal.**

1. Insertar `x` en una lista agrega exactamente una copia de `x` y no
   cambia cuántas veces aparecen los demás valores. Se ve por inducción
   en la lista: `inserta` o pone `x` al frente, o deja la cabeza en su
   sitio y sigue en la cola.
2. Entonces `ordena (x # xs) = inserta x (ordena xs)` tiene una copia más
   de `x` que `ordena xs`, que por hipótesis de inducción tiene las mismas
   copias que `xs`. Eso es exactamente lo que tiene `x # xs`.

| Paso | Lema | Dificultad | Cómo se demuestra |
|---|---|---|---|
| 1 | `ejercicio_4`: `cuenta a (inserta x xs) = (if a = x then Suc (cuenta a xs) else cuenta a xs)` | [**] | inducción en `xs` |
| 2 | `ejercicio_5`: `cuenta a (ordena xs) = cuenta a xs` | [**] | inducción en `xs`, usando el ejercicio 4 |

Consecuencias más débiles, que sirven de calentamiento:

| Lema | Dice | Dificultad |
|---|---|---|
| `ejercicio_1` | insertar suma uno a la longitud | [*] |
| `ejercicio_2` | ordenar conserva la longitud (usa el 1) | [*] |
| `ejercicio_3` | `set (inserta x xs) = insert x (set xs)`: no se pierden ni se inventan elementos | [*] |

El ejercicio 3 no basta para la permutación: `[1, 1, 2]` y `[1, 2, 2]`
tienen el mismo conjunto de elementos. Por eso hace falta `cuenta`.

## 3. Parte (a): el resultado está ordenado

**Argumento informal.**

1. Si `xs` está ordenada, `inserta x xs` también. Sea `xs = y # resto`.
   - Si `x ≤ y`, el resultado es `x # y # resto`: `x ≤ y` y lo demás ya
     estaba ordenado.
   - Si `y < x`, el resultado es `y # inserta x resto`. Por hipótesis de
     inducción la cola está ordenada. Falta ver que `y` es menor o igual
     que el primer elemento de la cola, que es `x` o la cabeza de `resto`;
     las dos cosas son ciertas (`y < x`, y `xs` estaba ordenada).
2. `ordena xs` está ordenada, por inducción en `xs`: la lista vacía lo
   está, y `ordena (x # xs)` es insertar en `ordena xs`, que por hipótesis
   de inducción está ordenada; se aplica el paso 1.

| Paso | Lema | Dificultad | Cómo se demuestra |
|---|---|---|---|
| 1 | `ejercicio_6`: `ordenada xs ⟹ ordenada (inserta x xs)` | [***] | inducción con la regla `ordenada.induct` |
| 2 | `ejercicio_7`: `ordenada (ordena xs)` | [**] | inducción en `xs`, usando el ejercicio 6 |

**Por qué el ejercicio 6 es [***].** En el paso 1 del argumento hay que
mirar dos elementos a la vez: `y` y el que viene después. La inducción
estructural sobre `xs` solo da la hipótesis para la cola y no dice nada
del segundo elemento, así que la prueba se atasca. La salida es inducir
con la regla que Isabelle genera para `ordenada`, que tiene los casos
`[]`, `[x]` y `x # y # zs`, los mismos del argumento informal. Encontrar
esa regla es la dificultad del ejercicio.

Con (a) y (b), el teorema queda demostrado.

## 4. Propiedades adicionales

| Lema | Argumento informal | Dificultad |
|---|---|---|
| `ejercicio_8`: `ordenada xs ⟹ ordena xs = xs` | Si la lista ya está ordenada, cada `inserta` deja el elemento al frente. Inducción con `ordenada.induct`: en el caso `x # y # zs` se tiene `x ≤ y`, la cola ya ordenada no cambia (hipótesis de inducción) y `inserta x (y # zs) = x # y # zs`. | [**] |
| `ejercicio_9`: `ordena (ordena xs) = ordena xs` | `ordena xs` está ordenada (ejercicio 7) y ordenar una lista ordenada no la cambia (ejercicio 8). | [**] |
| `ejercicio_10`: `inserta x (inserta y xs) = inserta y (inserta x xs)` | Da lo mismo insertar primero `x` o primero `y`. Se separa en los casos `x ≤ y` y `y < x`, y en cada uno se hace inducción en `xs` comparando ambos con la cabeza de la lista. | [***] |

**Por qué el ejercicio 10 es [***].** La inducción directa sobre `xs`
deja muchos casos (cómo se comparan `x`, `y` y la cabeza de la lista), y
el caso `x = y` necesita antisimetría. Lo que la hace manejable es
separar primero `x ≤ y` de `y < x` y hacer la inducción dentro de cada
caso.

## 5. Resumen de la dificultad

| Nivel | Ejercicios |
|---|---|
| [*] | 1, 2, 3 |
| [**] | 4, 5, 7, 8, 9 |
| [***] | 6, 10 |

Los ejercicios se pueden usar en orden: en el benchmark construido desde
el archivo de soluciones, el contexto de cada pregunta trae los
anteriores ya demostrados.
