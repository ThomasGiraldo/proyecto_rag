(* Ordenamiento por insercion y su correccion --- soluciones.
   Formalizacion propia del proyecto final de Razonamiento Automatico.
   Autora: Tatiana Valencia. Isabelle2025-2.
   Dificultad: [*] basico, [**] medio, [***] avanzado. *)

theory Insercion_soluciones
imports Main
begin

chapter \<open>Ordenamiento por insercion\<close>

text \<open>
  El ordenamiento por insercion toma los elementos de una lista uno a uno
  y los inserta en su lugar dentro de una lista que ya esta ordenada.
  Para que sea correcto hay que demostrar dos cosas: que el resultado
  esta ordenado y que es una permutacion de la lista original (tiene
  los mismos elementos, con las mismas repeticiones).
\<close>

section \<open>Definiciones\<close>

text \<open>
  \<open>inserta x xs\<close> coloca \<open>x\<close> antes del primer elemento de \<open>xs\<close> que no
  es menor que el. Si \<open>xs\<close> esta ordenada, el resultado tambien.
\<close>
fun inserta :: "nat \<Rightarrow> nat list \<Rightarrow> nat list" where
  "inserta x [] = [x]"
| "inserta x (y # ys) = (if x \<le> y then x # y # ys else y # inserta x ys)"

text \<open>\<open>ordena xs\<close> inserta, de derecha a izquierda, cada elemento.\<close>
fun ordena :: "nat list \<Rightarrow> nat list" where
  "ordena [] = []"
| "ordena (x # xs) = inserta x (ordena xs)"

text \<open>\<open>ordenada xs\<close>: cada elemento es menor o igual que el siguiente.\<close>
fun ordenada :: "nat list \<Rightarrow> bool" where
  "ordenada [] = True"
| "ordenada [x] = True"
| "ordenada (x # y # zs) = (x \<le> y \<and> ordenada (y # zs))"

text \<open>\<open>cuenta a xs\<close>: cuantas veces aparece \<open>a\<close> en \<open>xs\<close>.\<close>
fun cuenta :: "nat \<Rightarrow> nat list \<Rightarrow> nat" where
  "cuenta a [] = 0"
| "cuenta a (x # xs) = (if a = x then Suc (cuenta a xs) else cuenta a xs)"

text \<open>Ejemplos:\<close>
value "inserta 3 [1, 2, 4, 5]"       \<comment> \<open>= [1, 2, 3, 4, 5]\<close>
value "ordena [3, 1, 2, 1]"          \<comment> \<open>= [1, 1, 2, 3]\<close>
value "ordenada [1, 1, 2, 3]"        \<comment> \<open>= True\<close>
value "cuenta 1 [3, 1, 2, 1]"        \<comment> \<open>= 2\<close>

section \<open>Longitud\<close>

text \<open>
  Ejercicio 1 [*]. Insertar un elemento aumenta la longitud en uno.
\<close>
lemma ejercicio_1: "length (inserta x xs) = Suc (length xs)"
by (induct xs) auto

text \<open>
  Ejercicio 2 [*]. Ordenar no cambia la longitud.
\<close>
lemma ejercicio_2: "length (ordena xs) = length xs"
by (induct xs) (simp_all add: ejercicio_1)

section \<open>Los elementos se conservan\<close>

text \<open>
  Ejercicio 3 [*]. Los elementos de \<open>inserta x xs\<close> son \<open>x\<close> y los de \<open>xs\<close>.
\<close>
lemma ejercicio_3: "set (inserta x xs) = insert x (set xs)"
by (induct xs) auto

text \<open>
  Ejercicio 4 [**]. Insertar \<open>x\<close> suma una aparicion de \<open>x\<close> y no cambia las demas.
\<close>
lemma ejercicio_4:
  "cuenta a (inserta x xs) = (if a = x then Suc (cuenta a xs) else cuenta a xs)"
by (induct xs) auto

text \<open>
  Ejercicio 5 [**]. Ordenar es una permutacion: cada valor aparece en \<open>ordena xs\<close> tantas
  veces como en \<open>xs\<close>.
\<close>
lemma ejercicio_5: "cuenta a (ordena xs) = cuenta a xs"
by (induct xs) (auto simp add: ejercicio_4)

section \<open>El resultado esta ordenado\<close>

text \<open>
  Ejercicio 6 [***]. Insertar en una lista ordenada da una lista ordenada. (Pista: no basta
  la induccion estructural sobre \<open>xs\<close>; la definicion de \<open>ordenada\<close> mira
  dos elementos a la vez.)
\<close>
lemma ejercicio_6:
  assumes "ordenada xs"
  shows   "ordenada (inserta x xs)"
using assms by (induct xs rule: ordenada.induct) auto

text \<open>
  Ejercicio 7 [**]. El resultado de \<open>ordena\<close> siempre esta ordenado.
\<close>
lemma ejercicio_7: "ordenada (ordena xs)"
by (induct xs) (simp_all add: ejercicio_6)

section \<open>Propiedades adicionales\<close>

text \<open>
  Ejercicio 8 [**]. Ordenar una lista que ya esta ordenada no la cambia.
\<close>
lemma ejercicio_8:
  assumes "ordenada xs"
  shows   "ordena xs = xs"
using assms
proof (induct xs rule: ordenada.induct)
  case 1
  show ?case by simp
next
  case (2 x)
  show ?case by simp
next
  case (3 x y zs)
  from "3.prems" have xy: "x \<le> y" and resto: "ordenada (y # zs)" by simp_all
  from resto have h: "ordena (y # zs) = y # zs" by (rule "3.hyps")
  have "ordena (x # y # zs) = inserta x (ordena (y # zs))" by simp
  also have "\<dots> = inserta x (y # zs)" by (simp only: h)
  also have "\<dots> = x # y # zs" using xy by simp
  finally show ?case .
qed

text \<open>
  Ejercicio 9 [**]. Ordenar dos veces es lo mismo que ordenar una vez.
\<close>
lemma ejercicio_9: "ordena (ordena xs) = ordena xs"
by (rule ejercicio_8[OF ejercicio_7])

text \<open>
  Ejercicio 10 [***]. El orden en que se insertan dos elementos no importa.
\<close>
lemma ejercicio_10: "inserta x (inserta y xs) = inserta y (inserta x xs)"
by (cases "x \<le> y") (induct xs, auto)+

end
