# demostrar_bench.py  ---  como demostrar.py, pero sobre CUALQUIER benchmark, no solo R1.
# Sirve para la sustentacion: el ejercicio nuevo se pone en un .thy, se convierte en
# benchmark con construir_benchmark.py y se le pasa aqui. Muestra cada intento, el error
# de Isabelle y el veredicto final (mismas funciones de demostrar.py).
# Uso (desde semana3/taller):
#   python demostrar_bench.py ..\..\semana4\cambios\bench_FN.json C8      (por nombre)
#   python demostrar_bench.py nuevo.json 1                              (por numero)
import json, os, sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(AQUI, "..", "taller"))   # el asistente de clase
from demostrar import demostrar, presentar        # tambien deja listas las rutas
from buscar import cargar

if len(sys.argv) < 2:
    print(__doc__ or "Uso: python demostrar_bench.py benchmark.json [numero | nombre]")
    sys.exit(2)

preguntas = json.load(open(sys.argv[1], encoding="utf-8"))
cual = sys.argv[2] if len(sys.argv) > 2 else "1"
if cual.isdigit():
    p = preguntas[int(cual) - 1]
else:
    candidatos = [q for q in preguntas if q["id"].endswith("_" + cual) or q["id"] == cual]
    if not candidatos:
        print("No encuentro", cual, "en", sys.argv[1], "- hay:", ", ".join(q["id"] for q in preguntas))
        sys.exit(1)
    p = candidatos[0]

print("Ejercicio:", p["id"], "| estilo:", p["estilo"])


def avisar(i):
    print(f"\n--- intento {i['n']}: {i['resultado'].upper()}")
    print(i["prueba"] or "(sin demostracion)")
    if i["resultado"] != "aceptada" and i["detalle"]:
        print("   Isabelle: " + i["detalle"].replace("\n", "\n   "))


presentar(p, demostrar(p, cargar(), avisar=avisar))
