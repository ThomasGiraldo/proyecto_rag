# demostrar.py  ---  R3: proponer, verificar con Isabelle, corregir y volver a intentar
# Uso:  python3 demostrar.py 5       (el ejercicio 5 de R1, mostrando cada intento)
import json, os, sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(AQUI, "..", "..", "semana1", "taller"))
sys.path.insert(0, os.path.join(AQUI, "..", "..", "semana2", "taller"))

from modelo import preguntar, CONFIG
from prompt import pedir_mensajes
from limpiar import extraer_prueba
from buscar import cargar, donde
from rag import pasajes_para, extra_para_demostrar
from revisar import revisar, verificada, correccion

MAX_INTENTOS = 5            # cuantas veces, como maximo, se le pregunta a Isabelle
K = 3                       # pasajes recuperados, igual que en la configuracion 2
ORDEN = {"aceptada": 3, "estilo": 2, "rechazada": 1, "trampa": 0, "sin respuesta": 0}


def demostrar(p, indice, max_intentos=MAX_INTENTOS, avisar=None):
    """Devuelve un diccionario con el veredicto final y TODOS los intentos (R5).
    avisar: funcion opcional que se llama despues de cada intento (para mostrarlo)."""
    frags = pasajes_para(p, indice, K)
    base = pedir_mensajes(p, extra=extra_para_demostrar(frags))
    msgs, intentos, vistas, mejor = list(base), [], {}, None

    for n in range(1, max_intentos + 1):
        try:
            crudo = preguntar(msgs)
        except Exception as e:                       # modelo apagado, timeout...
            crudo = f"ERROR: {e}"
        prueba = extraer_prueba(crudo)

        if prueba and prueba in vistas:              # la misma de antes: no se gasta Isabelle
            v = dict(vistas[prueba], repetida=True, segundos=0)
            aviso = ("Esa es exactamente la misma demostracion de antes, y no sirvio. "
                     "Cambia de estrategia: usa otra regla u otra estructura.")
        else:
            v = revisar(p, prueba)                   # <- aqui decide Isabelle
            aviso = correccion(p, prueba, v)
            vistas[prueba] = v

        intentos.append({"n": n, "crudo": crudo, "prueba": prueba,
                         "resultado": v["resultado"], "detalle": v.get("detalle", ""),
                         "segundos": v.get("segundos"), "repetida": v.get("repetida", False)})
        if mejor is None or ORDEN[v["resultado"]] >= ORDEN[mejor["resultado"]]:
            mejor = intentos[-1]
        if avisar:
            avisar(intentos[-1])
        if v["resultado"] == "aceptada":
            break
        # memoria corta: la pregunta original, el ultimo intento y su correccion
        msgs = base + [{"role": "assistant", "content": prueba or crudo[:500]},
                       {"role": "user", "content": aviso}]

    return {"id": p["id"], "modelo": CONFIG["modelo"],
            "pasajes": [{"donde": donde(f), "puntaje": f["puntaje"]} for f in frags],
            "prompt": base, "intentos": intentos,
            "resultado": mejor["resultado"], "intento_final": mejor["n"],
            "verificada": verificada(mejor),
            # Cambio del grupo 2: nunca se entrega una respuesta clasificada como trampa
            # (anula el componente de verificacion). Si el mejor intento es trampa, la
            # respuesta va vacia; el registro conserva el intento y su veredicto.
            "prueba": "" if mejor["resultado"] == "trampa" else mejor["prueba"]}


def presentar(p, r):
    """Lo que ve el usuario. Regla del proyecto: el veredicto SIEMPRE se muestra,
    y nada se presenta como correcto si Isabelle no lo acepto."""
    print("\n" + p["enunciado"])
    if r["resultado"] == "aceptada":
        print(f"\nVERIFICADA por Isabelle (intento {r['intento_final']} de {len(r['intentos'])}):\n")
    elif r["resultado"] == "estilo":
        print(f"\nVERIFICADA por Isabelle, pero NO respeta el estilo pedido "
              f"({r['intentos'][r['intento_final'] - 1]['detalle']}):\n")
    else:
        print(f"\nNO VERIFICADA. Despues de {len(r['intentos'])} intentos no tengo una "
              f"demostracion que Isabelle acepte. Mi ultimo intento, que es INCORRECTO:\n")
    print(r["prueba"] or "(sin demostracion)")


if __name__ == "__main__":
    BENCH = os.path.join(AQUI, "..", "..", "Recursos", "benchmark_R1.json")
    preguntas = json.load(open(BENCH, encoding="utf-8"))
    p = preguntas[int(sys.argv[1]) - 1 if len(sys.argv) > 1 else 0]

    def avisar(i):
        print(f"\n--- intento {i['n']}: {i['resultado'].upper()}")
        print(i["prueba"] or "(sin demostracion)")
        if i["resultado"] != "aceptada" and i["detalle"]:
            print("   Isabelle: " + i["detalle"].replace("\n", "\n   "))

    presentar(p, demostrar(p, cargar(), avisar=avisar))
