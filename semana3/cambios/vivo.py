# vivo.py  ---  para la sustentacion: el asistente sobre un ejercicio nuevo, en un solo paso.
# 1) Escriba el enunciado en Sustentacion.thy (lemma ejercicio_1: "..."  oops) y guarde.
# 2) Desde semana3/taller:
#       python vivo.py                      (Sustentacion.thy, estilo libre)
#       python vivo.py dn                   (si piden deduccion natural)
#       python vivo.py Otro.thy libre       (otro archivo)
# Convierte el .thy en benchmark con construir_benchmark.py del profesor y corre el
# asistente (demostrar.py, sin cambios) mostrando cada intento y el veredicto final.
import json, os, re, subprocess, sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(AQUI, "..", "taller"))   # el asistente de clase
args = sys.argv[1:]
estilo = "dn" if "dn" in args else "libre"
archivos = [a for a in args if a.endswith(".thy")]
thy = os.path.join(AQUI, archivos[0] if archivos else "Sustentacion.thy")

texto = open(thy, encoding="utf-8").read()
nombre = os.path.splitext(os.path.basename(thy))[0]
if not re.search(rf"^\s*theory\s+{re.escape(nombre)}\b", texto, re.M):
    sys.exit(f"Error: la primera linea debe ser  theory {nombre}  (igual al nombre del archivo).")
if "ENUNCIADO" in texto:
    sys.exit("Error: falta escribir el enunciado en el archivo (todavia dice ENUNCIADO AQUI).")

construir = os.path.join(AQUI, "..", "..", "Recursos", "construir_benchmark.py")
r = subprocess.run([sys.executable, construir, thy, "--relacion", "VIVO", "--estilo", estilo],
                   capture_output=True, text=True, encoding="utf-8")
if r.returncode != 0 or not r.stdout.strip():
    sys.exit("Error al leer el ejercicio:\n" + (r.stderr or r.stdout))
preguntas = json.loads(r.stdout)
if not preguntas:
    sys.exit("No encontre ningun 'lemma ejercicio_...' terminado en oops.")
json.dump(preguntas, open(os.path.join(AQUI, "vivo.json"), "w", encoding="utf-8"),
          ensure_ascii=False, indent=1)

from demostrar import demostrar, presentar          # el asistente de clase, sin cambios
from buscar import cargar
from utilidades import registrar

indice = cargar()
os.makedirs(os.path.join(AQUI, "registros"), exist_ok=True)


def avisar(i):
    print(f"\n--- intento {i['n']}: {i['resultado'].upper()}", flush=True)
    print(i["prueba"] or "(sin demostracion)")
    if i["resultado"] != "aceptada" and i["detalle"]:
        print("   Isabelle: " + i["detalle"].replace("\n", "\n   "))


for p in preguntas:
    print("=" * 70 + f"\nEjercicio {p['id']} (estilo {p['estilo']})\n" + "=" * 70, flush=True)
    res = demostrar(p, indice, avisar=avisar)
    registrar(os.path.join(AQUI, "registros", "vivo.jsonl"), **res)      # R5: queda registro
    presentar(p, res)
