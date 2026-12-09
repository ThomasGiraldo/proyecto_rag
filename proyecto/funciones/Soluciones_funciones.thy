(* Funciones --- soluciones del grupo 2.
   Relacion de ejercicios del profesor Fabian Serrano, resuelta por el grupo.
   Los enunciados son identicos a Ejercicios_funciones.thy
   (comprobado con Recursos/comparar_enunciados.py).
   Basados en la teoría vista en clase isabelle/funciones.thy.
   Dificultad: [*] básico, [**] medio, [***] avanzado. *)

theory Soluciones_funciones
  imports Main
begin

chapter \<open>Funciones --- soluciones\<close>

text \<open>
  Instrucciones:
  \<^item> Sustituya cada \<open>oops\<close> por una demostración.
  \<^item> Antes de demostrar, pruebe el enunciado con \<open>quickcheck\<close> (o con
    \<open>nitpick\<close>, donde se indique).
  \<^item> Donde se pida \<^bold>\<open>demostración detallada\<close>, nombre la regla o la
    ecuación de cada paso, como en las demostraciones detalladas de
    clase. Para ver una regla, escriba \<open>thm\<close> y su nombre.
  \<^item> Donde no se pida, puede usar \<open>simp\<close>, \<open>auto\<close> o \<open>blast\<close>.
  \<^item> Puede usar, en cualquier ejercicio, los lemas de ejercicios
    anteriores.
\<close>

section \<open>Parte A --- Extensionalidad, composición y actualización\<close>

text \<open>
  Reglas y ecuaciones de esta parte:
  \<^item> \<open>ext\<close>: dos funciones son iguales si coinciden en cada punto;
  \<^item> \<open>comp_apply\<close>: \<open>(f \<circ> g) x = f (g x)\<close>;
  \<^item> \<open>id_apply\<close>: \<open>id x = x\<close>;
  \<^item> \<open>fun_upd_apply\<close>: \<open>(f(x := y)) z = (if z = x then y else f z)\<close>.
\<close>

text \<open>
  Ejercicio A1 [*]. La identidad es neutra para la composición.
  Demostración detallada: \<open>proof (rule ext)\<close> y, en cada paso,
  \<open>simp only:\<close> con \<open>comp_apply\<close> o \<open>id_apply\<close>.
\<close>
lemma ejercicio_A1: "f \<circ> id = f"
proof (rule ext)
  fix x
  have "(f \<circ> id) x = f (id x)" by (simp only: comp_apply)
  also have "\<dots> = f x" by (simp only: id_apply)
  finally show "(f \<circ> id) x = f x" .
qed

text \<open>
  Ejercicio A2 [*]. La composición es asociativa (en la biblioteca es
  \<open>o_assoc\<close>; aquí no se puede usar). Demostración detallada, como A1.
\<close>
lemma ejercicio_A2: "(f \<circ> g) \<circ> h = f \<circ> (g \<circ> h)"
proof (rule ext)
  fix x
  have "((f \<circ> g) \<circ> h) x = (f \<circ> g) (h x)" by (simp only: comp_apply)
  also have "\<dots> = f (g (h x))" by (simp only: comp_apply)
  also have "\<dots> = f ((g \<circ> h) x)" by (simp only: comp_apply)
  also have "\<dots> = (f \<circ> (g \<circ> h)) x" by (simp only: comp_apply)
  finally show "((f \<circ> g) \<circ> h) x = (f \<circ> (g \<circ> h)) x" .
qed

text \<open>
  Ejercicio A3 [*]. Las dos propiedades básicas de la actualización: en
  el punto actualizado vale el valor nuevo (A3a) y en los demás puntos
  no cambia nada (A3b). Use \<open>fun_upd_apply\<close>.
\<close>
lemma ejercicio_A3a: "(f(x := y)) x = y"
by (simp add: fun_upd_apply)

lemma ejercicio_A3b: "a \<noteq> x \<Longrightarrow> (f(x := y)) a = f a"
by (simp add: fun_upd_apply)

text \<open>
  Ejercicio A4 [**]. Actualizar con el valor que ya tenía no cambia la
  función. Use \<open>ext\<close> y, para cada punto \<open>a\<close>, distinga casos con
  \<open>cases "a = x"\<close>.
\<close>
lemma ejercicio_A4: "f(x := f x) = f"
proof (rule ext)
  fix a
  show "(f(x := f x)) a = f a"
  proof (cases "a = x")
    case True
    then show ?thesis by (simp add: fun_upd_apply)
  next
    case False
    then show ?thesis by (simp add: fun_upd_apply)
  qed
qed

text \<open>
  Ejercicio A5 [**]. Si se actualizan dos puntos \<^bold>\<open>distintos\<close>, el orden no
  importa (en la biblioteca es \<open>fun_upd_twist\<close>; aquí no se puede usar).
  \<questiondown>Dónde se usa la hipótesis \<open>a \<noteq> c\<close>?
\<close>
lemma ejercicio_A5: "a \<noteq> c \<Longrightarrow> m(a := b, c := d) = m(c := d, a := b)"
proof -
  assume ac: "a \<noteq> c"
  show "m(a := b, c := d) = m(c := d, a := b)"
  proof (rule ext)
    fix z
    show "(m(a := b, c := d)) z = (m(c := d, a := b)) z"
      using ac by (auto simp add: fun_upd_apply)
  qed
qed


section \<open>Parte B --- Inyectivas, sobreyectivas y biyectivas\<close>

text \<open>
  Reglas de esta parte:
  \<^item> \<open>injI\<close>: \<open>(\<And>x y. f x = f y \<Longrightarrow> x = y) \<Longrightarrow> inj f\<close>;
  \<^item> \<open>injD\<close>: \<open>\<lbrakk>inj f; f x = f y\<rbrakk> \<Longrightarrow> x = y\<close>;
  \<^item> \<open>surj_def\<close>: \<open>surj f \<longleftrightarrow> (\<forall>y. \<exists>x. y = f x)\<close>; para demostrar
    \<open>surj f\<close>, empiece con \<open>unfolding surj_def\<close>;
  \<^item> \<open>surjD\<close>: \<open>surj f \<Longrightarrow> \<exists>x. y = f x\<close>; el testigo se saca con
    \<open>obtain\<close> y \<open>exE\<close>;
  \<^item> \<open>bijI\<close>, \<open>bij_is_inj\<close>, \<open>bij_is_surj\<close>;
  \<^item> \<open>inv_f_f\<close>: \<open>inj f \<Longrightarrow> inv f (f x) = x\<close>.
\<close>

text \<open>
  Ejercicio B1 [*]. La composición de inyectivas es inyectiva.
  Demostración detallada, con \<open>injI\<close> e \<open>injD\<close>.
\<close>
lemma ejercicio_B1: "\<lbrakk>inj f; inj g\<rbrakk> \<Longrightarrow> inj (f \<circ> g)"
proof -
  assume f: "inj f" and g: "inj g"
  show "inj (f \<circ> g)"
  proof (rule injI)
    fix x y
    assume "(f \<circ> g) x = (f \<circ> g) y"
    then have "f (g x) = f (g y)" by (simp only: comp_apply)
    with f have "g x = g y" by (rule injD)
    with g show "x = y" by (rule injD)
  qed
qed

text \<open>
  Ejercicio B2 [**]. La composición de sobreyectivas es sobreyectiva.
  Demostración detallada, con \<open>surjD\<close>, \<open>exE\<close> y \<open>exI\<close>.
\<close>
lemma ejercicio_B2: "\<lbrakk>surj f; surj g\<rbrakk> \<Longrightarrow> surj (f \<circ> g)"
proof -
  assume f: "surj f" and g: "surj g"
  show "surj (f \<circ> g)"
    unfolding surj_def
  proof
    fix z
    from f have "\<exists>y. z = f y" by (rule surjD)
    then obtain y where zy: "z = f y" by (rule exE)
    from g have "\<exists>x. y = g x" by (rule surjD)
    then obtain x where yx: "y = g x" by (rule exE)
    have "z = (f \<circ> g) x" using zy yx by (simp only: comp_apply)
    then show "\<exists>x. z = (f \<circ> g) x" by (rule exI)
  qed
qed

text \<open>
  Ejercicio B3 [*]. La composición de biyectivas es biyectiva. Sin
  repetir las demostraciones: use B1, B2 y las reglas de \<open>bij\<close>.
\<close>
lemma ejercicio_B3: "\<lbrakk>bij f; bij g\<rbrakk> \<Longrightarrow> bij (f \<circ> g)"
proof -
  assume f: "bij f" and g: "bij g"
  show "bij (f \<circ> g)"
  proof (rule bijI)
    show "inj (f \<circ> g)"
      using bij_is_inj[OF f] bij_is_inj[OF g] by (rule ejercicio_B1)
    show "surj (f \<circ> g)"
      using bij_is_surj[OF f] bij_is_surj[OF g] by (rule ejercicio_B2)
  qed
qed

text \<open>
  Ejercicio B4 [**]. Si \<open>f \<circ> g\<close> es inyectiva, \<open>g\<close> lo es.
\<close>
lemma ejercicio_B4: "inj (f \<circ> g) \<Longrightarrow> inj g"
proof -
  assume fg: "inj (f \<circ> g)"
  show "inj g"
  proof (rule injI)
    fix x y
    assume "g x = g y"
    then have "(f \<circ> g) x = (f \<circ> g) y" by (simp only: comp_apply)
    with fg show "x = y" by (rule injD)
  qed
qed

text \<open>
  Ejercicio B5 [**]. \<questiondown>Y \<open>f\<close>? Aquí \<open>quickcheck\<close> no encuentra el
  contraejemplo: pruebe con \<open>nitpick\<close>, que busca contraejemplos en
  dominios finitos, y explique en un \<open>text\<close> el que encuentre.
\<close>
lemma "inj (f \<circ> g) \<Longrightarrow> inj f"
  nitpick
  oops

text \<open>
  Contraejemplo (el de Nitpick tiene esta forma). Sea \<open>g\<close> una funcion
  que va de un conjunto con un solo elemento a \<open>bool\<close>, y \<open>f\<close> una funcion
  constante de \<open>bool\<close> en \<open>bool\<close>. Entonces \<open>f \<circ> g\<close> es inyectiva, porque su
  dominio tiene un solo elemento y no hay dos puntos distintos que puedan
  chocar; pero \<open>f\<close> no lo es, porque \<open>f True = f False\<close>. La composicion
  solo "usa" \<open>f\<close> en la imagen de \<open>g\<close>, y fuera de ella \<open>f\<close> puede repetir
  valores. Por eso de \<open>inj (f \<circ> g)\<close> solo se deduce \<open>inj g\<close> (ejercicio B4).
\<close>

text \<open>Lo que sí es cierto, para sobreyectivas:\<close>
lemma ejercicio_B5: "surj (f \<circ> g) \<Longrightarrow> surj f"
proof -
  assume fg: "surj (f \<circ> g)"
  show "surj f"
    unfolding surj_def
  proof
    fix z
    from fg have "\<exists>x. z = (f \<circ> g) x" by (rule surjD)
    then obtain x where "z = (f \<circ> g) x" by (rule exE)
    then have "z = f (g x)" by (simp only: comp_apply)
    then show "\<exists>y. z = f y" by (rule exI)
  qed
qed

text \<open>
  Ejercicio B6 [**]. La inversa de una inyectiva deshace la función.
  Use \<open>ext\<close> e \<open>inv_f_f\<close>.
\<close>
lemma ejercicio_B6: "inj f \<Longrightarrow> inv f \<circ> f = id"
proof -
  assume h: "inj f"
  show "inv f \<circ> f = id"
  proof (rule ext)
    fix x
    have "(inv f \<circ> f) x = inv f (f x)" by (simp only: comp_apply)
    also have "\<dots> = x" using h by (rule inv_f_f)
    also have "\<dots> = id x" by (simp only: id_apply)
    finally show "(inv f \<circ> f) x = id x" .
  qed
qed

text \<open>
  Ejercicio B7 [***]. En clase se demostró que una función inyectiva
  se puede cancelar por la izquierda:
    \<open>inj f \<Longrightarrow> (f \<circ> g = f \<circ> h) = (g = h)\<close>.
  Demuestre el resultado dual: una sobreyectiva se cancela por la
  derecha. Sugerencia: para ver que \<open>g y = h y\<close>, saque con \<open>surjD\<close> un
  \<open>x\<close> tal que \<open>y = f x\<close>.
\<close>
lemma ejercicio_B7:
  assumes "surj f"
  shows "(g \<circ> f = h \<circ> f) = (g = h)"
proof
  assume e: "g \<circ> f = h \<circ> f"
  show "g = h"
  proof (rule ext)
    fix y
    from assms have "\<exists>x. y = f x" by (rule surjD)
    then obtain x where yx: "y = f x" by (rule exE)
    have "g y = g (f x)" using yx by (simp only:)
    also have "\<dots> = (g \<circ> f) x" by (simp only: comp_apply)
    also have "\<dots> = (h \<circ> f) x" using e by (rule fun_cong)
    also have "\<dots> = h (f x)" by (simp only: comp_apply)
    also have "\<dots> = h y" using yx by (simp only:)
    finally show "g y = h y" .
  qed
next
  assume "g = h"
  then show "g \<circ> f = h \<circ> f" by (simp only:)
qed

text \<open>
  Ejercicio B8 [**]. Duplicar es inyectivo en los naturales (B8a), pero
  no sobreyectivo (B8b): \<questiondown>qué número no es el doble de ninguno?
\<close>
lemma ejercicio_B8a: "inj (\<lambda>n::nat. 2 * n)"
proof (rule injI)
  fix x y :: nat
  assume "2 * x = 2 * y"
  then show "x = y" by simp
qed

lemma ejercicio_B8b: "\<not> surj (\<lambda>n::nat. 2 * n)"
proof
  assume "surj (\<lambda>n::nat. 2 * n)"
  then have "\<exists>n::nat. 1 = 2 * n" by (rule surjD)
  then obtain n :: nat where "1 = 2 * n" by (rule exE)
  then show False by presburger
qed

text \<open>
  Ejercicio B9 [**]. Sumar 1 es biyectivo en los enteros. \<questiondown>Lo es en
  los naturales?
\<close>
lemma ejercicio_B9: "bij (\<lambda>x::int. x + 1)"
proof (rule bijI)
  show "inj (\<lambda>x::int. x + 1)"
  proof (rule injI)
    fix x y :: int
    assume "x + 1 = y + 1"
    then show "x = y" by simp
  qed
next
  show "surj (\<lambda>x::int. x + 1)"
    unfolding surj_def
  proof
    fix y :: int
    have "y = (y - 1) + 1" by simp
    then show "\<exists>x. y = x + 1" by (rule exI)
  qed
qed

text \<open>
  En los naturales no es biyectiva: \<open>\<lambda>n::nat. n + 1\<close> es inyectiva, pero no
  sobreyectiva, porque \<open>0\<close> no es el siguiente de ningun natural.
\<close>

lemma "\<not> surj (\<lambda>n::nat. n + 1)"
proof
  assume "surj (\<lambda>n::nat. n + 1)"
  then have "\<exists>n::nat. 0 = n + 1" by (rule surjD)
  then obtain n :: nat where "0 = n + 1" by (rule exE)
  then show False by simp
qed


section \<open>Parte C --- Imagen e imagen inversa\<close>

text \<open>
  Reglas de esta parte:
  \<^item> \<open>imageI\<close>: \<open>x \<in> A \<Longrightarrow> f x \<in> f ` A\<close>;
  \<^item> \<open>image_eqI\<close>: \<open>\<lbrakk>y = f x; x \<in> A\<rbrakk> \<Longrightarrow> y \<in> f ` A\<close>;
  \<^item> \<open>imageE\<close>: de \<open>y \<in> f ` A\<close> se obtiene \<open>x\<close> con \<open>y = f x\<close> y
    \<open>x \<in> A\<close> (con \<open>obtain\<close>);
  \<^item> \<open>vimageI2\<close>: \<open>f a \<in> B \<Longrightarrow> a \<in> f -` B\<close>;
  \<^item> \<open>vimageD\<close>: \<open>a \<in> f -` B \<Longrightarrow> f a \<in> B\<close>.
\<close>

text \<open>
  Ejercicio C1 [**]. La imagen distribuye sobre la unión (en la
  biblioteca es \<open>image_Un\<close>; aquí no se puede usar). Demostración
  detallada, con \<open>imageE\<close>, \<open>image_eqI\<close> y las reglas de la unión.
\<close>
lemma ejercicio_C1: "f ` (A \<union> B) = f ` A \<union> f ` B"
proof (rule equalityI)
  show "f ` (A \<union> B) \<subseteq> f ` A \<union> f ` B"
  proof (rule subsetI)
    fix y
    assume "y \<in> f ` (A \<union> B)"
    then obtain x where yx: "y = f x" and x: "x \<in> A \<union> B" by (rule imageE)
    from x show "y \<in> f ` A \<union> f ` B"
    proof (rule UnE)
      assume "x \<in> A"
      with yx have "y \<in> f ` A" by (rule image_eqI)
      then show ?thesis by (rule UnI1)
    next
      assume "x \<in> B"
      with yx have "y \<in> f ` B" by (rule image_eqI)
      then show ?thesis by (rule UnI2)
    qed
  qed
next
  show "f ` A \<union> f ` B \<subseteq> f ` (A \<union> B)"
  proof (rule subsetI)
    fix y
    assume "y \<in> f ` A \<union> f ` B"
    then show "y \<in> f ` (A \<union> B)"
    proof (rule UnE)
      assume "y \<in> f ` A"
      then obtain x where yx: "y = f x" and x: "x \<in> A" by (rule imageE)
      from x have "x \<in> A \<union> B" by (rule UnI1)
      with yx show ?thesis by (rule image_eqI)
    next
      assume "y \<in> f ` B"
      then obtain x where yx: "y = f x" and x: "x \<in> B" by (rule imageE)
      from x have "x \<in> A \<union> B" by (rule UnI2)
      with yx show ?thesis by (rule image_eqI)
    qed
  qed
qed

text \<open>
  Ejercicio C2 [*]. Con la intersección solo vale una inclusión.
\<close>
lemma ejercicio_C2: "f ` (A \<inter> B) \<subseteq> f ` A \<inter> f ` B"
by auto

text \<open>
  Ejercicio C3 [***]. Compruebe con \<open>quickcheck\<close> que la otra inclusión
  es falsa, y explique el contraejemplo.
\<close>
lemma "f ` (A \<inter> B) = f ` A \<inter> f ` B"
  quickcheck
  oops

text \<open>
  Contraejemplo: \<open>f\<close> constante, \<open>A = {0}\<close> y \<open>B = {1}\<close>. Como \<open>A\<close> y \<open>B\<close>
  son disjuntos, \<open>f ` (A \<inter> B) = f ` {} = {}\<close>; pero \<open>f ` A = f ` B = {f 0}\<close>,
  asi que \<open>f ` A \<inter> f ` B = {f 0}\<close>, que no es vacio. Falla porque dos
  puntos distintos, uno de \<open>A\<close> y otro de \<open>B\<close>, tienen la misma imagen. Si
  \<open>f\<close> es inyectiva eso no puede pasar, y entonces si vale la igualdad.
\<close>

text \<open>
  Con \<open>f\<close> inyectiva sí vale la igualdad (en la biblioteca es
  \<open>image_Int\<close>). Demostración detallada: en la inclusión difícil, saque
  con \<open>imageE\<close> un \<open>a \<in> A\<close> y un \<open>b \<in> B\<close> con la misma imagen, y use
  \<open>injD\<close> para ver que son el mismo.
\<close>
lemma ejercicio_C3: "inj f \<Longrightarrow> f ` (A \<inter> B) = f ` A \<inter> f ` B"
proof -
  assume inj: "inj f"
  show "f ` (A \<inter> B) = f ` A \<inter> f ` B"
  proof (rule equalityI)
    show "f ` (A \<inter> B) \<subseteq> f ` A \<inter> f ` B" by (rule ejercicio_C2)
  next
    show "f ` A \<inter> f ` B \<subseteq> f ` (A \<inter> B)"
    proof (rule subsetI)
      fix y
      assume y: "y \<in> f ` A \<inter> f ` B"
      from y have yA: "y \<in> f ` A" by (rule IntD1)
      from y have yB: "y \<in> f ` B" by (rule IntD2)
      from yA obtain a where ya: "y = f a" and a: "a \<in> A" by (rule imageE)
      from yB obtain b where yb: "y = f b" and b: "b \<in> B" by (rule imageE)
      from ya yb have "f a = f b" by simp
      with inj have ab: "a = b" by (rule injD)
      from b ab have "a \<in> B" by simp
      with a have "a \<in> A \<inter> B" by (rule IntI)
      with ya show "y \<in> f ` (A \<inter> B)" by (rule image_eqI)
    qed
  qed
qed

text \<open>
  Ejercicio C4 [*]. La imagen inversa sí distribuye sobre la unión.
\<close>
lemma ejercicio_C4: "f -` (A \<union> B) = f -` A \<union> f -` B"
by auto

text \<open>
  Ejercicio C5 [**]. Imagen e imagen inversa no son inversas una de la
  otra, pero se cumplen estas dos inclusiones. Demostración detallada.
  \<questiondown>Por qué no son igualdades? Busque contraejemplos con \<open>quickcheck\<close>.
\<close>
lemma ejercicio_C5a: "f ` (f -` B) \<subseteq> B"
proof (rule subsetI)
  fix y
  assume "y \<in> f ` (f -` B)"
  then obtain x where yx: "y = f x" and x: "x \<in> f -` B" by (rule imageE)
  from x have "f x \<in> B" by (rule vimageD)
  with yx show "y \<in> B" by (simp only:)
qed

text \<open>
  C5b: el asistente la resolvió con \<open>by auto\<close> (intento 2), que Isabelle
  acepta; pero el ejercicio pide demostración detallada, así que aquí va la
  del grupo.
\<close>
lemma ejercicio_C5b: "A \<subseteq> f -` (f ` A)"
proof (rule subsetI)
  fix x
  assume "x \<in> A"
  then have "f x \<in> f ` A" by (rule imageI)
  then show "x \<in> f -` (f ` A)" by (rule vimageI2)
qed

text \<open>
  Por que no son igualdades. En C5a: si \<open>f\<close> es constante igual a \<open>0\<close> y
  \<open>B = {0, 1}\<close>, entonces \<open>f ` (f -` B) = {0}\<close>, que es menor que \<open>B\<close>: la
  imagen solo alcanza los puntos de \<open>B\<close> que estan en el rango de \<open>f\<close>. En
  C5b: con la misma \<open>f\<close> y \<open>A = {0}\<close>, \<open>f -` (f ` A) = f -` {0}\<close> es todo el
  universo, mayor que \<open>A\<close>: la imagen inversa recoge todos los puntos con
  la misma imagen. (Igualdades: la primera si \<open>f\<close> es sobreyectiva; la
  segunda si \<open>f\<close> es inyectiva.)
\<close>

text \<open>
  Ejercicio C6 [*]. La imagen por una composición. Búsquelo con
  \<open>find_theorems\<close> o demuéstrelo con \<open>auto\<close>.
\<close>
lemma ejercicio_C6: "(f \<circ> g) ` A = f ` (g ` A)"
by auto

text \<open>
  Ejercicio C7 [***]. En clase se vio \<open>card_imagen\<close>:
  \<open>card (f ` A) \<le> card A\<close>. Con \<open>f\<close> inyectiva sobre \<open>A\<close> vale la
  igualdad. Inducción sobre conjuntos finitos, como \<open>card_imagen\<close>; en el
  paso, la hipótesis \<open>inj_on f (insert x F)\<close> llega como
  \<open>insert.prems\<close> y hay que ver que \<open>f x \<notin> f ` F\<close>.
\<close>
lemma ejercicio_C7:
  assumes "finite A" and "inj_on f A"
  shows "card (f ` A) = card A"
using assms
proof (induct A rule: finite_induct)
  case empty
  show ?case by simp
next
  case (insert x F)
  from insert.prems have injF: "inj_on f F" by (simp add: inj_on_insert)
  from insert.prems insert.hyps(2) have fx: "f x \<notin> f ` F"
    by (auto simp add: inj_on_insert)
  have "card (f ` insert x F) = card (insert (f x) (f ` F))" by simp
  also have "\<dots> = Suc (card (f ` F))" using insert.hyps(1) fx by simp
  also have "\<dots> = Suc (card F)" using insert.hyps(3) injF by simp
  also have "\<dots> = card (insert x F)" using insert.hyps(1,2) by simp
  finally show ?case .
qed

text \<open>
  Ejercicio C8 [*]. Ser sobreyectiva es tener como rango todo el
  universo.
\<close>
lemma ejercicio_C8: "surj f \<longleftrightarrow> range f = UNIV"
by (simp)

text \<open>
  C8: demostración del asistente (configuración 3, intento 1), copiada de
  \<open>semana4/taller/respuestas_FN.json\<close>.
\<close>

end
