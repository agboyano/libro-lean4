#!/usr/bin/env python3
"""Genera el código del capítulo 13 a partir de los bloques `lean` del texto.

Archivo de trabajo; no forma parte del libro. Uso (desde la carpeta del libro):

    python3 revision/cap13-generar.py

Escribe:
  codigo/Cap13.lean              todo lo puro, en `namespace Evaluator`, con los #eval
  codigo/Cap13Main.lean          el programa (sección 13.7), con `import Cap13`
  codigo/Cap13_Ejercicios.lean   las plantillas de la sección «Ejercicios»
  codigo/cap13-calculadora/      el proyecto del lector (sección 13.1), sin #eval en los módulos

Así el código de los archivos coincide literalmente con el del texto. Si cambias un
bloque del capítulo, vuelve a ejecutar este guion y después `lake build`.
`Cap13_Soluciones.lean`, `Cap13_SolucionModulo.lean`, `cap13.py` y `cap13.ts` se
mantienen a mano.
"""
import os
import re

BASE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MD = os.path.join(BASE, "13-mini-proyecto-evaluador.md")
CODE = os.path.join(BASE, "codigo")
PROJ = os.path.join(CODE, "cap13-calculadora")


def blocks(text):
    """Lista de (sección, lenguaje, bloque); quita el prefijo `> ` de las cajas."""
    out, cur, lang, section = [], None, None, ""
    for line in text.split("\n"):
        l = line
        if l.startswith("> "):
            l = l[2:]
        elif l == ">":
            l = ""
        if cur is None and line.startswith("## "):
            section = line[3:].strip()
        m = re.match(r"^```(\w*)\s*$", l)
        if m:
            if cur is None:
                cur, lang = [], m.group(1)
            else:
                out.append((section, lang, "\n".join(cur)))
                cur = None
        elif cur is not None:
            cur.append(l)
    return out


def split_evals(block):
    """Separa un bloque en (definiciones, órdenes #eval/#print con sus comentarios)."""
    defs, evals, in_eval = [], [], False
    for line in block.split("\n"):
        if line.startswith("#eval") or line.startswith("#print"):
            in_eval = True
            evals.append(line)
        elif in_eval and line.strip() and (line.startswith("--") or line.startswith(" ")):
            evals.append(line)
        else:
            in_eval = False
            defs.append(line)
    clean = "\n".join(defs).strip("\n")
    clean = re.sub(r"\n{3,}", "\n\n", clean)
    return clean, "\n".join(evals)


ERRORS = {
    "def sampleEnv": """-- ERROR ESPERADO: un entorno es una función, y no se puede mostrar.
-- #eval sampleEnv
--   error: could not synthesize a `Repr` or `ToString` instance for type
--     Env""",
    "partial def parseExpr": """-- ERROR ESPERADO: sin `partial` en las cinco funciones, Lean no encuentra
-- la manera de justificar la terminación (el mensaje sigue con una tabla):
--   error: fail to show termination for
--     Evaluator.parseExpr
--     Evaluator.parseExprRest
--     Evaluator.parseTerm
--     Evaluator.parseTermRest
--     Evaluator.parseFactor
--   with errors
--   failed to infer structural recursion:
--
-- ERROR ESPERADO: sin `Inhabited` en el `deriving` de `ParseError`:
--   error: failed to compile 'partial' definition `Evaluator.parseExpr`, could not prove that the type
--     List Token → Except ParseError (Expr × List Token)
--   is nonempty.""",
}

text = open(MD, encoding="utf-8").read()
main_part, rest = text.split("\n## Ejercicios\n")
exercise_part = rest.split("\n## Resumen\n")[0]

body, main, root_imports, main_imports = [], [], "", ""
last_section = None
for section, lang, block in blocks(main_part):
    if lang != "lean":
        continue
    if block.startswith("import Calculadora.Expr"):
        root_imports = block
    elif block.startswith("import Calculadora"):
        main_imports = block
    elif "def processLine" in block or "partial def loop" in block:
        main.append(block)
    else:
        if section != last_section:
            body.append(("header", section, f"-- --- {section} ---"))
            last_section = section
        body.append(("block", section, block))
        for key, comment in ERRORS.items():
            if key in block:
                body.append(("block", section, comment))


def comment(block):
    return "\n".join(("-- " + l) if l.strip() else "--" for l in block.split("\n"))


cap13 = f"""-- Capítulo 13 — Mini-proyecto: un evaluador de expresiones como programa completo
-- Comprobar con:  lake build   (desde la carpeta codigo/)
--            o:   lake lean Cap13.lean   (para ver la salida de #eval y #print)
-- Requiere la toolchain leanprover/lean4:v4.36.0 (archivo lean-toolchain).
--
-- Todo lo puro del capítulo está aquí, dentro de `namespace Evaluator`, en el orden
-- del texto. Los capítulos 23 y 24 lo reutilizan con `import Cap13`.
--   · El programa (sección 13.7) está en `Cap13Main.lean`:
--       lake -q exe cap13 < cap13-sesion.txt
--       lake -q exe cap13 --pila < cap13-sesion.txt
--   · La carpeta `cap13-calculadora/` contiene este mismo código repartido en
--     módulos, como propone la sección 13.1; es un proyecto de Lake aparte:
--       cd cap13-calculadora && lake exe calculadora < sesion.txt
--
-- Este archivo se genera a partir del texto con `revision/cap13-generar.py`.
-- Los bloques que fallan a propósito van comentados, tras la marca ERROR ESPERADO
-- y el mensaje real del compilador.
--
-- En el proyecto del lector, el archivo raíz `Calculadora.lean` contiene (sección 13.1):
{comment(root_imports)}

namespace Evaluator
"""
for kind, section, block in body:
    cap13 += "\n" + block + "\n"
cap13 += "\nend Evaluator\n"
open(os.path.join(CODE, "Cap13.lean"), "w", encoding="utf-8").write(cap13)

cap13main = f"""-- Capítulo 13 — El programa de la sección 13.7
-- Construir y ejecutar (desde la carpeta codigo/):
--   lake build cap13
--   lake -q exe cap13 < cap13-sesion.txt
--   lake -q exe cap13 --pila < cap13-sesion.txt
-- En el proyecto del lector, `Main.lean` empieza con estas dos líneas:
{comment(main_imports)}
-- Aquí la biblioteca es el módulo `Cap13`.
import Cap13
open Evaluator

""" + "\n\n".join(main) + "\n"
open(os.path.join(CODE, "Cap13Main.lean"), "w", encoding="utf-8").write(cap13main)

# --- Ejercicios ---
exercises = """-- Capítulo 13 — Ejercicios
-- Cada `sorry` es un hueco que debes sustituir por una expresión. Mientras
-- queden huecos, `lake build` y `lake -q lean Cap13_Ejercicios.lean` muestran el aviso
--   warning: declaration uses `sorry`
-- por cada declaración incompleta. Las órdenes `#eval` de comprobación están
-- comentadas porque Lean se niega a evaluar una definición con `sorry`:
-- quita los guiones cuando hayas rellenado el hueco.
-- Este archivo importa `Cap13`: tienes a mano todas las definiciones del capítulo.
-- El ejercicio 13.8 se hace en el proyecto `Calculadora` (carpeta `cap13-calculadora/`).
import Cap13

namespace Evaluator
"""
number = 0
for line_block in re.split(r"\n(?=\*\*Ejercicio 13\.)", exercise_part):
    m = re.match(r"\*\*Ejercicio (13\.\d+)", line_block)
    if not m:
        continue
    lean_blocks = [b for _, lang, b in blocks(line_block) if lang == "lean"]
    if not lean_blocks:
        continue
    exercises += f"\n-- --- Ejercicio {m.group(1)} ---\n"
    for b in lean_blocks:
        exercises += "\n" + b + "\n"
exercises += "\nend Evaluator\n"
open(os.path.join(CODE, "Cap13_Ejercicios.lean"), "w", encoding="utf-8").write(exercises)

# --- Proyecto del lector ---
MODULES = {
    "13.2": "Expr", "13.3": "Expr", "13.4": "Parser", "13.5": "Parser", "13.6": "Machine",
}
HEAD = {
    "Expr": "-- El árbol de sintaxis, el entorno y el evaluador (secciones 13.2 y 13.3).\n",
    "Parser": "-- Los analizadores léxico y sintáctico (secciones 13.4 y 13.5).\nimport Calculadora.Expr\n",
    "Machine": "-- El simplificador y la máquina de pila (sección 13.6).\nimport Calculadora.Expr\n",
}
modules = {name: [] for name in HEAD}
tests = []
for kind, section, block in body:
    if kind != "block" or block.startswith("-- ERROR ESPERADO"):
        continue
    number = section.split(" ")[0]
    defs, evals = split_evals(block)
    if number in MODULES and "def showSimplified" not in block:
        if defs:
            modules[MODULES[number]].append(defs)
        if evals:
            tests.append((section, evals))
    else:
        tests.append((section, block))

os.makedirs(os.path.join(PROJ, "Calculadora"), exist_ok=True)
for name, parts in modules.items():
    content = HEAD[name] + "\nnamespace Evaluator\n\n" + "\n\n".join(parts) + "\n\nend Evaluator\n"
    open(os.path.join(PROJ, "Calculadora", name + ".lean"), "w", encoding="utf-8").write(content)
open(os.path.join(PROJ, "Calculadora.lean"), "w", encoding="utf-8").write(
    "-- Archivo raíz de la biblioteca: la lista de sus módulos.\n" + root_imports + "\n")
open(os.path.join(PROJ, "Main.lean"), "w", encoding="utf-8").write(
    main_imports + "\n\n" + "\n\n".join(main) + "\n")
pruebas = ("-- Las órdenes #eval del capítulo 13, fuera de los módulos de la biblioteca.\n"
           "-- Ejecutar con:  lake lean Pruebas.lean\n"
           "import Calculadora\nopen Evaluator\n")
last = None
for section, evals in tests:
    if section != last:
        pruebas += f"\n-- --- {section} ---\n"
        last = section
    pruebas += "\n" + evals + "\n"
open(os.path.join(PROJ, "Pruebas.lean"), "w", encoding="utf-8").write(pruebas)
print("generado")
