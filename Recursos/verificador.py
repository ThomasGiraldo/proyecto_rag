#!/usr/bin/env python3
"""Verificador: le pregunta a Isabelle si un texto de teoría es correcto.

Es la pieza central del proyecto. El modelo de lenguaje propone; Isabelle
decide. Ninguna demostración se le muestra al usuario como correcta si no
pasó por aquí.

Uso como biblioteca:

    from verificador import verificar
    r = verificar('''
    theory Prueba imports Main begin
    lemma "p \\<and> q \\<Longrightarrow> q \\<and> p" by auto
    end
    ''')
    r.ok         # True si Isabelle la acepta
    r.errores    # los mensajes de error de Isabelle, si los hay
    r.segundos   # cuánto tardó

Uso desde la terminal:

    python3 verificador.py archivo.thy

Requiere Isabelle2025-2 instalado.

  macOS / Linux: si el ejecutable no está en el PATH, indique su ruta en la
  variable de entorno ISABELLE, por ejemplo
    export ISABELLE=/Applications/Isabelle2025-2.app/bin/isabelle      (macOS)
    export ISABELLE=$HOME/Isabelle2025-2/bin/isabelle                  (Linux)

  Windows (ADAPTACIÓN): en Windows `bin/isabelle` es un script que solo corre
  dentro del Cygwin que trae Isabelle. Esta versión lo llama a través de
  contrib/cygwin/bin/bash.exe y convierte las rutas. Indique la carpeta de
  Isabelle en la variable ISABELLE_DIR (PowerShell):
    $env:ISABELLE_DIR = "C:\\ruta\\a\\Isabelle2025-2"
  o edite el valor por defecto de ISABELLE_DIR más abajo.

Cómo funciona: escribe la teoría en un directorio temporal junto con un
archivo ROOT que declara una sesión sobre HOL, ejecuta `isabelle build`, y
lee los mensajes que empiezan por '***'. Cada verificación usa una sesión
de nombre único, de modo que se pueden lanzar varias en paralelo, y al
terminar borra los registros que Isabelle guarda de esa sesión.

Cambios respecto al verificador original del curso (declarados en el informe):
  - soporte para Windows vía el Cygwin de Isabelle (funciones _comando,
    _a_cygwin, _a_windows);
  - la salida de Isabelle se lee siempre como UTF-8 (en Windows Python usaría
    cp1252 y fallaría con los símbolos).
En macOS y Linux el comportamiento es idéntico al original.
"""
from __future__ import annotations

import glob
import os
import re
import shlex
import shutil
import subprocess
import sys
import tempfile
import time
import uuid
from dataclasses import dataclass, field
from functools import lru_cache

EN_WINDOWS = os.name == "nt"

# macOS / Linux: el ejecutable de Isabelle.
ISABELLE = os.environ.get("ISABELLE", "isabelle")

# Windows: la carpeta donde está instalado Isabelle.
ISABELLE_DIR = os.environ.get(
    "ISABELLE_DIR", r"C:\Users\thoma\OneDrive\Desktop\Isabelle2025-2")
_CYGWIN_BIN = os.path.join(ISABELLE_DIR, "contrib", "cygwin", "bin")
_BASH = os.path.join(_CYGWIN_BIN, "bash.exe")
_CYGPATH = os.path.join(_CYGWIN_BIN, "cygpath.exe")


@dataclass
class Resultado:
    ok: bool
    errores: list[str] = field(default_factory=list)
    segundos: float = 0.0
    agotado: bool = False          # True si se acabó el tiempo

    def __str__(self) -> str:
        if self.ok:
            return f"Correcta ({self.segundos:.1f} s)"
        motivo = "tiempo agotado" if self.agotado else "rechazada"
        return f"{motivo.capitalize()} ({self.segundos:.1f} s)\n" + "\n".join(self.errores)


# --------------------------------------------------------------------------
# Llamar a Isabelle (en Windows, a través del Cygwin de Isabelle)
# --------------------------------------------------------------------------

def _a_cygwin(ruta: str) -> str:
    r"""C:\Users\x\algo -> /cygdrive/c/Users/x/algo"""
    ruta = os.path.abspath(ruta)
    unidad, resto = os.path.splitdrive(ruta)
    return "/cygdrive/" + unidad[0].lower() + resto.replace("\\", "/")


def _a_windows(ruta: str) -> str:
    r"""/cygdrive/c/Users/x -> C:\Users\x (usa cygpath para los casos raros)."""
    m = re.match(r"^/cygdrive/([a-zA-Z])(/.*)?$", ruta)
    if m:
        return m.group(1).upper() + ":" + (m.group(2) or "/").replace("/", "\\")
    try:
        salida = subprocess.run([_CYGPATH, "-w", ruta], capture_output=True,
                                text=True, check=True)
        return salida.stdout.strip()
    except Exception:
        return ruta


def _comando(argumentos: list[str]) -> list[str]:
    """Arma la orden para ejecutar `isabelle <argumentos>` en este sistema."""
    if not EN_WINDOWS:
        return [ISABELLE] + argumentos
    isabelle = _a_cygwin(os.path.join(ISABELLE_DIR, "bin", "isabelle"))
    orden = " ".join(shlex.quote(a) for a in [isabelle] + argumentos)
    return [_BASH, "-l", "-c", orden]


def _ejecutar(argumentos: list[str], **kw) -> subprocess.CompletedProcess:
    return subprocess.run(_comando(argumentos), capture_output=True, text=True,
                          encoding="utf-8", errors="replace", **kw)


# --------------------------------------------------------------------------
# Símbolos: los modelos de lenguaje escriben ∧, ⟶, ∀ ... pero en un archivo
# de teoría Isabelle exige la forma ASCII \<and>, \<longrightarrow>, \<forall>.
# Un solo símbolo crudo produce "Inner lexical error".
# --------------------------------------------------------------------------

def _getenv(variable: str) -> str:
    salida = _ejecutar(["getenv", "-b", variable], check=True)
    valor = salida.stdout.strip().splitlines()[-1].strip()
    return _a_windows(valor) if EN_WINDOWS else valor


def _isabelle_home() -> str:
    if EN_WINDOWS:
        return ISABELLE_DIR
    return _getenv("ISABELLE_HOME")


@lru_cache(maxsize=1)
def tabla_simbolos() -> dict[str, str]:
    """Carácter Unicode -> nombre ASCII de Isabelle, según etc/symbols."""
    ruta = os.path.join(_isabelle_home(), "etc", "symbols")
    tabla: dict[str, str] = {}
    with open(ruta, encoding="utf-8") as f:
        for linea in f:
            m = re.match(r"(\\<[^>]+>)\s+code:\s*(0x[0-9a-fA-F]+)", linea.strip())
            if m:
                tabla.setdefault(chr(int(m.group(2), 16)), m.group(1))
    return tabla


def a_ascii(texto: str) -> str:
    """Convierte cada símbolo Unicode de Isabelle a su forma \\<nombre>.

    Los acentos y la ñ no se tocan: no son símbolos de Isabelle.
    """
    tabla = tabla_simbolos()
    return "".join(tabla.get(c, c) for c in texto)


# --------------------------------------------------------------------------
# Verificación
# --------------------------------------------------------------------------

def _nombre_teoria(texto: str) -> str | None:
    m = re.search(r"^\s*theory\s+([A-Za-z][A-Za-z0-9_']*)", texto, re.M)
    return m.group(1) if m else None


def _errores(salida: str) -> list[str]:
    """Agrupa las líneas '*** ...' de la salida en mensajes."""
    mensajes, actual = [], []
    for linea in salida.splitlines():
        if linea.startswith("***"):
            contenido = linea[3:].strip()
            if contenido:
                actual.append(contenido)
            elif actual:
                mensajes.append("\n".join(actual)); actual = []
        elif actual:
            mensajes.append("\n".join(actual)); actual = []
    if actual:
        mensajes.append("\n".join(actual))
    # quitar el ruido final de build ("The error(s) above occurred ...")
    utiles = [m for m in mensajes
              if not m.startswith("The error(s) above occurred")
              and not m.startswith("Unfinished session")]
    return utiles or mensajes


def _limpiar_rutas(mensaje: str, desfase: int) -> str:
    """'(line 7 of "/tmp/.../X.thy")' -> '(línea 3)', en líneas del texto original."""
    def cambio(m: re.Match) -> str:
        return f"(línea {max(1, int(m.group(1)) - desfase)})"
    return re.sub(r'\(line (\d+) of "[^"]*"\)', cambio, mensaje)


def _borrar_registros(sesion: str) -> None:
    try:
        heaps = _getenv("ISABELLE_HEAPS")
    except Exception:
        return
    for ruta in glob.glob(os.path.join(heaps, "*", "log", sesion + "*")):
        try:
            os.remove(ruta)
        except OSError:
            pass


def verificar(teoria: str, tiempo_max: int = 120, convertir_simbolos: bool = True) -> Resultado:
    """Compila `teoria` con Isabelle y devuelve el veredicto.

    `teoria` puede ser una teoría completa (theory X imports ... begin ...
    end) o solo su cuerpo; en ese caso se envuelve en una teoría que
    importa Main.
    """
    if convertir_simbolos:
        teoria = a_ascii(teoria)
    nombre = _nombre_teoria(teoria)
    desfase = 0
    if nombre is None:                     # solo el cuerpo: se envuelve
        nombre = "Verificacion"
        teoria = f"theory {nombre}\n  imports Main\nbegin\n\n{teoria}\n\nend\n"
        desfase = 4

    sesion = "V_" + uuid.uuid4().hex[:12]
    directorio = tempfile.mkdtemp(prefix="verificador_")
    dir_isabelle = _a_cygwin(directorio) if EN_WINDOWS else directorio
    inicio = time.time()
    try:
        with open(os.path.join(directorio, nombre + ".thy"), "w",
                  encoding="utf-8", newline="\n") as f:
            f.write(teoria)
        with open(os.path.join(directorio, "ROOT"), "w",
                  encoding="utf-8", newline="\n") as f:
            f.write(f'session {sesion} = HOL +\n'
                    f'  options [timeout = {tiempo_max}]\n'
                    f'  theories\n    {nombre}\n')
        try:
            proceso = _ejecutar(["build", "-d", dir_isabelle, sesion],
                                timeout=tiempo_max + 60)
        except subprocess.TimeoutExpired:
            return Resultado(False, ["Tiempo agotado"], time.time() - inicio, agotado=True)
        salida = (proceso.stdout or "") + (proceso.stderr or "")
        segundos = time.time() - inicio
        if proceso.returncode == 0:
            return Resultado(True, [], segundos)
        agotado = "Timeout" in salida or "timeout" in salida
        errores = [_limpiar_rutas(e, desfase) for e in _errores(salida)]
        return Resultado(False, errores or [salida.strip()[-2000:]],
                         segundos, agotado=agotado)
    finally:
        shutil.rmtree(directorio, ignore_errors=True)
        _borrar_registros(sesion)


if __name__ == "__main__":
    if len(sys.argv) != 2:
        print(__doc__)
        sys.exit(2)
    with open(sys.argv[1], encoding="utf-8") as f:
        resultado = verificar(f.read())
    print(resultado)
    sys.exit(0 if resultado.ok else 1)
