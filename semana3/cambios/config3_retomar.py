# config3_retomar.py  ---  la configuracion 3 (config3.py del profesor), pero que se
# puede interrumpir: guarda despues de CADA pregunta y, al volver a correrlo,
# retoma donde iba leyendo registros/config3.jsonl.  El asistente es el mismo:
# usa demostrar() de demostrar.py sin cambios.  (Cambio declarado en el informe.)
# Uso:  python config3_retomar.py        (las 58)
#       python config3_retomar.py 10     (solo las 10 primeras)
import json, os, sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(AQUI, "..", "taller"))   # el asistente de clase
from demostrar import demostrar, MAX_INTENTOS      # tambien deja listas las rutas
from utilidades import registrar
from buscar import cargar

BENCH = os.path.join(AQUI, "..", "..", "Recursos", "benchmark_R1.json")
REGISTRO = "registros/config3.jsonl"
os.makedirs("registros", exist_ok=True)

indice = cargar()
preguntas = json.load(open(BENCH, encoding="utf-8"))
if len(sys.argv) > 1:
    preguntas = preguntas[:int(sys.argv[1])]


def resumen(r):
    return {"resultado": r["resultado"], "verificada": r["verificada"],
            "intentos": len(r["intentos"]), "intento_final": r["intento_final"]}


# --- retomar: lo que ya esta en el registro no se vuelve a hacer ---
respuestas, veredictos = {}, {}
if os.path.exists(REGISTRO):
    for linea in open(REGISTRO, encoding="utf-8"):
        try:
            r = json.loads(linea)
        except json.JSONDecodeError:
            continue
        if "prueba" in r and "intentos" in r:
            respuestas[r["id"]] = r["prueba"]
            veredictos[r["id"]] = resumen(r)
if respuestas:
    print(f"Retomando: {len(respuestas)} preguntas ya hechas en {REGISTRO}")


def guardar():
    json.dump(respuestas, open("respuestas_config3.json", "w", encoding="utf-8"),
              ensure_ascii=False, indent=1)
    json.dump(veredictos, open("veredictos_config3.json", "w", encoding="utf-8"),
              ensure_ascii=False, indent=1)


for i, p in enumerate(preguntas, 1):
    if p["id"] in respuestas:
        continue
    r = demostrar(p, indice)
    registrar(REGISTRO, **r)                         # R5: cada intento y cada veredicto
    respuestas[p["id"]] = r["prueba"]
    veredictos[p["id"]] = resumen(r)
    guardar()                                        # se guarda despues de cada pregunta
    camino = " ".join(x["resultado"][:3].upper() for x in r["intentos"])
    print(f"[{i}/{len(preguntas)}] {p['id']:<18} {r['resultado']:<10} {camino}", flush=True)

guardar()
ids = [p["id"] for p in preguntas]
n = len(ids)
print("\nAceptadas segun el numero de intentos permitidos")
for k in range(1, MAX_INTENTOS + 1):
    a = sum(1 for i in ids if i in veredictos and veredictos[i]["resultado"] == "aceptada"
            and veredictos[i]["intento_final"] <= k)
    print(f"  hasta {k} intento(s): {a:>3} de {n}   " + "#" * a)
print("\nListo: respuestas_config3.json (para evaluar.py) y veredictos_config3.json")
