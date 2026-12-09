# Soluciones de Funciones: qué hace cada demostración

Guía para estudiar `Soluciones_funciones.thy` y poder explicar cualquier
ejercicio en la sustentación. Para cada uno: la idea en palabras y las
reglas que usa.

## Herramientas que se repiten

| Regla | Qué dice | Cuándo se usa |
|---|---|---|
| `ext` | dos funciones son iguales si dan lo mismo en cada punto `x` | para demostrar `f = g`: `proof (rule ext)`, `fix x` y se demuestra `f x = g x` |
| `comp_apply` | `(f ∘ g) x = f (g x)` | para «abrir» una composición |
| `id_apply` | `id x = x` | para quitar la identidad |
| `fun_upd_apply` | `(f(x := y)) z = (if z = x then y else f z)` | actualización de funciones |
| `injI` / `injD` | para **demostrar** / **usar** que `f` es inyectiva | `injI`: se toman `x`, `y` con `f x = f y` y se demuestra `x = y` |
| `surjD` + `exE` | de `surj f` sale, para cada `z`, un `x` con `z = f x` | `obtain x where "z = f x"` |
| `exI` | para demostrar `∃x. P x` basta un testigo | el último paso de las sobreyectividades |
| `imageE` / `image_eqI` | sacar / meter elementos en una imagen `f ` A` | Parte C |
| `subsetI`, `equalityI` | `A ⊆ B`: tomar `x ∈ A` y ver `x ∈ B`; `A = B` es `A ⊆ B` y `B ⊆ A` | Parte C |

El patrón `have … also have … finally show` es una cadena de igualdades:
cada `also` agrega un eslabón y `finally` las junta.

## Parte A: extensionalidad, composición y actualización

- **A1** `f ∘ id = f` [*]. Por `ext`, basta ver `(f ∘ id) x = f x`:
  `comp_apply` da `f (id x)` e `id_apply` da `f x`.
- **A2** asociatividad [*]. Igual, punto a punto: los dos lados se abren
  con `comp_apply` hasta `f (g (h x))`.
- **A3a, A3b** [*]. Son exactamente `fun_upd_apply`: en `x` el `if` da
  `y`; si `a ≠ x`, el `if` da `f a`.
- **A4** `f(x := f x) = f` [**]. Por `ext`, se distingue `a = x` (vale
  `f x` en los dos lados) y `a ≠ x` (no cambia nada).
- **A5** [**]. Por `ext`, en cada punto `z`. **La hipótesis `a ≠ c` se usa
  cuando `z = a` y `z = c` a la vez**: si `a = c`, el último valor escrito
  ganaría y el orden sí importaría.

## Parte B: inyectivas, sobreyectivas y biyectivas

- **B1** [*]. Si `(f ∘ g) x = (f ∘ g) y`, entonces `f (g x) = f (g y)`.
  Como `f` es inyectiva, `g x = g y` (`injD`), y como `g` es inyectiva,
  `x = y` (`injD` otra vez).
- **B2** [**]. Dado `z`: como `f` es sobreyectiva hay `y` con `z = f y`;
  como `g` lo es, hay `x` con `y = g x`. Entonces `z = f (g x) = (f ∘ g) x`,
  y `x` es el testigo (`exI`).
- **B3** [*]. `bijI` pide inyectiva y sobreyectiva; se sacan de B1 y B2
  usando `bij_is_inj` y `bij_is_surj`, sin repetir nada.
- **B4** [**]. Si `g x = g y`, aplicando `f`, `(f ∘ g) x = (f ∘ g) y`; como
  `f ∘ g` es inyectiva, `x = y`.
- **B5, sin nombre**: Nitpick encuentra el contraejemplo (está explicado en
  un `text` del archivo). **B5** [**]: dado `z`, la sobreyectividad de
  `f ∘ g` da `x` con `z = f (g x)`; el testigo para `f` es `g x`.
- **B6** [**]. Punto a punto: `(inv f ∘ f) x = inv f (f x) = x`
  (`inv_f_f`, que necesita `inj f`) `= id x`.
- **B7** [***]. Es un «si y solo si». (⟹) Para ver `g y = h y` se saca
  `x` con `y = f x` (porque `f` es sobreyectiva) y se encadena
  `g y = g (f x) = (g ∘ f) x = (h ∘ f) x = h (f x) = h y`; el paso del
  medio es la hipótesis aplicada en `x` (`fun_cong`). (⟸) Si `g = h`, es
  inmediato.
- **B8a** [**]. Si `2x = 2y`, entonces `x = y`.
- **B8b** [**]. Si duplicar fuera sobreyectivo, habría `n` con `1 = 2n`,
  imposible en los naturales (`presburger`). El número que no es doble
  de ninguno es **el 1** (y todos los impares).
- **B9** [**]. Inyectiva: `x + 1 = y + 1 ⟹ x = y`. Sobreyectiva: para cada
  entero `y`, el testigo es `y − 1`. **En los naturales no es biyectiva**:
  el `0` no es el siguiente de nadie (se demuestra en un lema adicional).

## Parte C: imagen e imagen inversa

- **C1** [**]. Doble inclusión. (⊆) Si `y = f x` con `x ∈ A ∪ B`, se
  separan los casos `x ∈ A` y `x ∈ B` (`UnE`). (⊇) Si `y ∈ f ` A`, sale
  `x ∈ A` con `y = f x`, y `x ∈ A ∪ B` (`UnI1`); igual con `B`.
- **C2** [*]. `by auto`: el ejercicio no pide demostración detallada.
- **C3 sin nombre**: el contraejemplo de Quickcheck está explicado en un
  `text` (`f` constante, `A = {0}`, `B = {1}`). **C3** [***]: la inclusión
  fácil es C2. Para la difícil, si `y = f a` con `a ∈ A` y `y = f b` con
  `b ∈ B`, entonces `f a = f b`, y por ser `f` inyectiva `a = b`. Así
  `a ∈ A ∩ B` e `y ∈ f ` (A ∩ B)`.
- **C4** [*]. `by auto`.
- **C5a** [**]. Si `y = f x` con `f x ∈ B` (`vimageD`), entonces `y ∈ B`.
- **C5b** [**]. Si `x ∈ A`, `f x ∈ f ` A` (`imageI`), y por definición de
  imagen inversa `x ∈ f -` (f ` A)` (`vimageI2`). El `text` explica por
  qué no son igualdades.
- **C6** [*]. `by auto`.
- **C7** [***]. Inducción sobre conjuntos finitos (`finite_induct`).
  Caso vacío: los dos lados valen 0. Paso, agregar `x ∉ F`: como `f` es
  inyectiva en `insert x F`, lo es en `F` y además `f x ∉ f ` F`. Entonces
  `card (f ` insert x F) = card (insert (f x) (f ` F)) = Suc (card (f ` F))`,
  que por hipótesis de inducción es `Suc (card F) = card (insert x F)`.
- **C8** [*]. En Isabelle, `surj f` **es por definición** `range f = UNIV`
  (una abreviatura), así que los dos lados son lo mismo: `by simp`.

## Cuáles explicar en la sustentación

Buenas candidatas para «explicar una demostración hecha a mano»:
- **B2**: muestra `surjD`, `obtain` y `exI`, la técnica básica.
- **B7**: el `[***]` más elegante.
- **C3**: usa la inyectividad para unir dos testigos.
