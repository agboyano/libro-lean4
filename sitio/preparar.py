"""Prepara el sitio web del libro.

Copia los capítulos, los apéndices y las soluciones a `sitio/build/docs/`,
escribe la portada (`index.md`) a partir del README y genera
`sitio/build/mkdocs.yml`, que hereda de `sitio/mkdocs.yml` y añade la
navegación. El orden de los capítulos sale del índice del README, que es
así la única fuente.

Uso, desde la raíz del repositorio:

    uv run --project sitio python sitio/preparar.py
    uv run --project sitio mkdocs build -f sitio/build/mkdocs.yml
"""

import json
import re
import shutil
import sys
from pathlib import Path
from typing import NoReturn

ROOT = Path(__file__).resolve().parent.parent
SITE = ROOT / "sitio"
BUILD = SITE / "build"
DOCS = BUILD / "docs"

BOOK_FILE = re.compile(r"^(\d\d-.+|[A-E]-.+|F-soluciones-\d\d)\.md$")
LINK = re.compile(r"\[([^\]]+)\]\(([^)]+\.md)\)")


def fail(message: str) -> NoReturn:
    print(f"preparar.py: {message}", file=sys.stderr)
    sys.exit(1)


def book_files() -> list[Path]:
    return sorted(p for p in ROOT.iterdir() if p.is_file() and BOOK_FILE.match(p.name))


def readme_sections() -> tuple[str, list[str]]:
    """Devuelve la introducción del README y las líneas de su índice."""
    lines = (ROOT / "README.md").read_text(encoding="utf-8").splitlines()
    try:
        start = lines.index("## Índice")
    except ValueError:
        fail("el README no tiene la sección «## Índice»")
    end = next((i for i in range(start + 1, len(lines)) if lines[i].startswith("## ")), len(lines))
    intro_end = next(i for i, line in enumerate(lines) if line.startswith("## "))
    intro = [line for line in lines[1:intro_end] if not line.startswith("**Estado:**")]
    return "\n".join(intro).strip(), lines[start + 1 : end]


def build_nav(index_lines: list[str], solutions: list[str]) -> list[object]:
    """Convierte el índice del README en la navegación de MkDocs."""
    nav: list[object] = []
    current: list[object] | None = None
    for line in index_lines:
        if line.startswith("### "):
            current = []
            nav.append({line[4:].strip(): current})
            continue
        link = LINK.search(line)
        target = current if current is not None else nav
        if link:
            target.append(link.group(2))
        elif line.lstrip("- ").startswith("F."):
            target.append({"F. Soluciones de los ejercicios": solutions})
    return nav


def nav_files(nav: list[object]) -> list[str]:
    files: list[str] = []
    for item in nav:
        if isinstance(item, str):
            files.append(item)
        elif isinstance(item, dict):
            for value in item.values():
                files.extend(nav_files(value))
    return files


def index_page(intro: str, index_lines: list[str], first_solution: str) -> str:
    body = []
    for line in index_lines:
        if line.lstrip("- ").startswith("F."):
            line = f"- [F. Soluciones de los ejercicios]({first_solution}): una página por capítulo"
        body.append(line.replace("### ", "## "))
    return "# Lean 4 desde Curry-Howard: programas que son pruebas\n\n" + intro + "\n\n" + "\n".join(body).strip() + "\n"


def main() -> None:
    files = book_files()
    if not files:
        fail("no se ha encontrado ningún capítulo")
    solutions = [p.name for p in files if p.name.startswith("F-soluciones-")]

    intro, index_lines = readme_sections()
    nav = build_nav(index_lines, solutions)

    listed = nav_files(nav)
    missing = [name for name in listed if not (ROOT / name).is_file()]
    if missing:
        fail(f"el índice del README enlaza archivos que no existen: {missing}")
    unlisted = sorted({p.name for p in files} - set(listed))
    if unlisted:
        fail(f"archivos del libro que no están en el índice del README: {unlisted}")

    if BUILD.exists():
        shutil.rmtree(BUILD)
    DOCS.mkdir(parents=True)
    for path in files:
        shutil.copy2(path, DOCS / path.name)
    shutil.copytree(SITE / "extra", DOCS / "extra")
    (DOCS / "index.md").write_text(index_page(intro, index_lines, solutions[0]), encoding="utf-8")

    # YAML es un superconjunto de JSON: la navegación se escribe como JSON.
    config = (
        "# Generado por sitio/preparar.py; no editar.\n"
        "INHERIT: ../mkdocs.yml\n"
        "docs_dir: docs\n"
        "site_dir: site\n"
        f"nav: {json.dumps(['index.md', *nav], ensure_ascii=False)}\n"
    )
    (BUILD / "mkdocs.yml").write_text(config, encoding="utf-8")
    print(f"preparar.py: {len(files)} archivos del libro y la portada en {DOCS.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
