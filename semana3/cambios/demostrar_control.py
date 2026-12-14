# demostrar_control.py  ---  PASO 11 (el control): insistir SIN corregir.
# Copia de demostrar.py con los dos cambios que pide el manual de la semana 3:
#   1) en cada vuelta el modelo recibe SOLO la pregunta original (msgs = base):
#      nunca ve el error de Isabelle;
#   2) se quita el bloque de las repetidas: TODAS las demostraciones van a
#      Isabelle y cuentan como intento.
# Todo lo demas (modelo, pasajes, limpieza, revision, MAX_INTENTOS) es igual.
import os, sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(AQUI, "..", "taller"))   # el asistente de clase
sys.path.insert(0, os.path.join(AQUI, "..", "..", "semana1", "taller"))
sys.path.insert(0, os.path.join(AQUI, "..", "..", "semana2", "taller"))

from modelo import preguntar, CONFIG
from prompt import pedir_mensajes
from limpiar import extraer_prueba
from buscar import donde
from rag import pasajes_para, extra_para_demostrar
from revisar import revisar, verificada
from demostrar import MAX_INTENTOS, K, ORDEN


def demostrar_control(p, indice, max_intentos=MAX_INTENTOS):
    frags = pasajes_para(p, indice, K)
    base = pedir_mensajes(p, extra=extra_para_demostrar(frags))
    msgs, intentos, mejor = list(base), [], None

    for n in range(1, max_intentos + 1):
        try:
            crudo = preguntar(msgs)
        except Exception as e:                       # modelo apagado, timeout...
            crudo = f"ERROR: {e}"
        prueba = extraer_prueba(crudo)
        v = revisar(p, prueba)                       # siempre a Isabelle, aunque se repita

        intentos.append({"n": n, "crudo": crudo, "prueba": prueba,
                         "resultado": v["resultado"], "detalle": v.get("detalle", ""),
                         "segundos": v.get("segundos")})
        if mejor is None or ORDEN[v["resultado"]] >= ORDEN[mejor["resultado"]]:
            mejor = intentos[-1]
        if v["resultado"] == "aceptada":
            break
        msgs = base                                  # <- el control: sin devolver el error

    return {"id": p["id"], "modelo": CONFIG["modelo"], "control": True,
            "pasajes": [{"donde": donde(f), "puntaje": f["puntaje"]} for f in frags],
            "prompt": base, "intentos": intentos,
            "resultado": mejor["resultado"], "intento_final": mejor["n"],
            "verificada": verificada(mejor), "prueba": mejor["prueba"]}
