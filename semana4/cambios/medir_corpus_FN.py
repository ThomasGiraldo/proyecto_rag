# medir_corpus_FN.py  ---  ¿la ampliacion del corpus cambia lo que la busqueda le da al
# asistente en los ejercicios de Funciones?  Compara dos indices sin usar el modelo:
# para cada pregunta, los K=3 pasajes que recibiria demostrar.py, y de donde vienen.
# Uso (desde semana4/taller):
#   python medir_corpus_FN.py bench_FN.json ..\..\semana2\cambios\indice_antes.json ..\..\semana2\taller\indice.json
import collections, json, os, re, sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(AQUI, "..", "..", "semana2", "taller"))
from buscar import cargar, donde
from rag import pasajes_para

K = 3
bench, arch_a, arch_b = sys.argv[1], sys.argv[2], sys.argv[3]
preguntas = json.load(open(bench, encoding="utf-8"))


def archivo(f):
    return re.split(r"[,:]", donde(f))[0].replace("\\", "/").split("/")[-1].strip()


def corrida(ruta):
    ind = cargar(ruta)
    por_pregunta, cuenta = {}, collections.Counter()
    for p in preguntas:
        fs = pasajes_para(p, ind, K)
        por_pregunta[p["id"]] = [f"{archivo(f)} ({f.get('nombre') or f['tipo']})" for f in fs]
        cuenta.update(archivo(f) for f in fs)
    return por_pregunta, cuenta


a, ca = corrida(arch_a)
b, cb = corrida(arch_b)
total = len(preguntas) * K
print(f"{len(preguntas)} preguntas, {K} pasajes por pregunta ({total} pasajes)\n")
print(f"{'archivo':<34} {'antes':>6} {'despues':>8}")
for nombre in sorted(set(ca) | set(cb), key=lambda n: -(cb[n] + ca[n])):
    print(f"{nombre[:34]:<34} {ca[nombre]:>6} {cb[nombre]:>8}")
cambian = [i for i in a if a[i] != b[i]]
print(f"\nPreguntas cuyos pasajes cambian con la ampliacion: {len(cambian)} de {len(preguntas)}")
for i in cambian:
    print(f"\n{i}\n  antes:   " + " | ".join(a[i]) + "\n  despues: " + " | ".join(b[i]))
