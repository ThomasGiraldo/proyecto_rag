# config3_control.py  ---  PASO 11: corre el control (demostrar_control.py) sobre las
# mismas preguntas que la configuracion 3, para comparar las dos tablas de intentos.
# Guarda despues de cada pregunta y retoma donde iba (registros/control.jsonl).
# Uso:  python config3_control.py        (las 58)
#       python config3_control.py 10     (solo las 10 primeras)
import json, os, sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(AQUI, "..", "taller"))   # el asistente de clase
from demostrar import MAX_INTENTOS                # tambien deja listas las rutas
from demostrar_control import demostrar_control
from utilidades import registrar
from buscar import cargar

BENCH = os.path.join(AQUI, "..", "..", "Recursos", "benchmark_R1.json")
REGISTRO = "registros/control.jsonl"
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
    json.dump(respuestas, open("respuestas_control.json", "w", encoding="utf-8"),
              ensure_ascii=False, indent=1)
    json.dump(veredictos, open("veredictos_control.json", "w", encoding="utf-8"),
              ensure_ascii=False, indent=1)


for i, p in enumerate(preguntas, 1):
    if p["id"] in respuestas:
        continue
    r = demostrar_control(p, indice)
    registrar(REGISTRO, **r)                         # R5: cada intento y cada veredicto
    respuestas[p["id"]] = r["prueba"]
    veredictos[p["id"]] = resumen(r)
    guardar()                                        # se guarda despues de cada pregunta
    camino = " ".join(x["resultado"][:3].upper() for x in r["intentos"])
    print(f"[{i}/{len(preguntas)}] {p['id']:<18} {r['resultado']:<10} {camino}", flush=True)

guardar()
ids = [p["id"] for p in preguntas]
n = len(ids)
print("\nCONTROL (sin corregir): aceptadas segun el numero de intentos permitidos")
for k in range(1, MAX_INTENTOS + 1):
    a = sum(1 for i in ids if i in veredictos and veredictos[i]["resultado"] == "aceptada"
            and veredictos[i]["intento_final"] <= k)
    print(f"  hasta {k} intento(s): {a:>3} de {n}   " + "#" * a)
print("\nListo: respuestas_control.json (para evaluar.py) y veredictos_control.json")
