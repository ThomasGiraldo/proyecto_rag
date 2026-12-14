# correr_retomar.py  ---  correr.py del profesor, pero guarda tras CADA pregunta y,
# si se interrumpe, retoma donde iba (lee registros/ETIQUETA.jsonl). Mismo asistente.
# Uso:  python3 correr_retomar.py bench_AB.json AB        (todas las preguntas)
#       python3 correr_retomar.py bench_AB.json AB 3      (solo las 3 primeras, para probar)
# Deja: respuestas_AB.json (para evaluar.py), veredictos_AB.json y registros/AB.jsonl
# Es config3.py de la semana 3 con dos cambios: el benchmark y la etiqueta
# entran por la linea de comandos.
import json, os, sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(AQUI, "..", "..", "semana3", "taller"))
from demostrar import demostrar, MAX_INTENTOS      # el mismo bucle de la semana 3
from utilidades import registrar
from buscar import cargar

if len(sys.argv) < 3:
    sys.exit("Uso: python3 correr_retomar.py benchmark.json ETIQUETA [n]")
preguntas = json.load(open(sys.argv[1], encoding="utf-8"))
etiqueta = sys.argv[2]
if len(sys.argv) > 3:
    preguntas = preguntas[:int(sys.argv[3])]

os.makedirs("registros", exist_ok=True)
indice = cargar()
REG = f"registros/{etiqueta}.jsonl"


def resumen(r):
    return {"resultado": r["resultado"], "verificada": r["verificada"],
            "intentos": len(r["intentos"]), "intento_final": r["intento_final"]}


def guardar():
    json.dump(respuestas, open(f"respuestas_{etiqueta}.json", "w", encoding="utf-8"),
              ensure_ascii=False, indent=1)
    json.dump(veredictos, open(f"veredictos_{etiqueta}.json", "w", encoding="utf-8"),
              ensure_ascii=False, indent=1)


respuestas, veredictos = {}, {}
if os.path.exists(REG):                                       # retomar
    for linea in open(REG, encoding="utf-8"):
        try:
            r = json.loads(linea)
        except json.JSONDecodeError:
            continue
        if "prueba" in r and "intentos" in r:
            respuestas[r["id"]] = r["prueba"]
            veredictos[r["id"]] = resumen(r)
    print(f"Retomando: {len(respuestas)} preguntas ya hechas en {REG}")

for i, p in enumerate(preguntas, 1):
    if p["id"] in respuestas:
        continue
    r = demostrar(p, indice)
    registrar(REG, **r)                                       # R5
    respuestas[p["id"]] = r["prueba"]
    veredictos[p["id"]] = resumen(r)
    guardar()
    camino = " ".join(x["resultado"][:3].upper() for x in r["intentos"])
    print(f"[{i}/{len(preguntas)}] {p['id']:<26} {r['resultado']:<10} {camino}", flush=True)

guardar()

n = len(preguntas)
print("\nAceptadas segun el numero de intentos permitidos")
for k in range(1, MAX_INTENTOS + 1):
    a = sum(1 for q in preguntas if q["id"] in veredictos and veredictos[q["id"]]["resultado"] == "aceptada"
            and veredictos[q["id"]]["intento_final"] <= k)
    print(f"  hasta {k} intento(s): {a:>3} de {n}   " + "#" * a)
print(f"\nListo: respuestas_{etiqueta}.json y veredictos_{etiqueta}.json")
