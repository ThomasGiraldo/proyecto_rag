theory Practica
imports Main
begin

text \<open>Ejercicio 1. Demostrar que de p y q se sigue q o p.\<close>
lemma ejercicio_1: "p \<and> q \<longrightarrow> q \<or> p"
  oops

text \<open>Ejercicio 2. Componer con la identidad por la izquierda no cambia la funcion.\<close>
lemma ejercicio_2: "id \<circ> f = f"
  oops

end
