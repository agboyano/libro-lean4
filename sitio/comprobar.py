"""Comprueba el sitio generado en `sitio/build/site/`.

- Hay una página por archivo del libro, más la portada.
- No se han colado archivos de trabajo (PLAN, REGISTRO, revision, README).
- No queda en la prosa ninguna fórmula sin convertir: un `$` o una orden
  de LaTeX fuera del código y fuera de las fórmulas marcadas.

Uso, desde la raíz del repositorio, después de construir el sitio:

    uv run --project sitio python sitio/comprobar.py
"""

import re
import sys
from html.parser import HTMLParser
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SITE = ROOT / "sitio" / "build" / "site"
DOCS = ROOT / "sitio" / "build" / "docs"

DELIMITED = re.compile(r"\\\(.*?\\\)|\\\[.*?\\\]", re.S)
LATEX = re.compile(r"\$|\\(?:vdash|to|lambda|land|lor|lnot|frac|dfrac|mathsf|Gamma)\b")
SKIP = {"code", "pre", "script", "style"}


class ProseText(HTMLParser):
    """Recoge el texto de la página que no es código ni fórmula."""

    def __init__(self) -> None:
        super().__init__()
        self.stack: list[tuple[str, bool]] = []
        self.chunks: list[str] = []

    def skipping(self) -> bool:
        return any(skip for _, skip in self.stack)

    def handle_starttag(self, tag: str, attrs: list[tuple[str, str | None]]) -> None:
        if tag in {"br", "img", "hr", "input", "meta", "link"}:
            return
        classes = (dict(attrs).get("class") or "").split()
        self.stack.append((tag, tag in SKIP or "arithmatex" in classes))

    def handle_endtag(self, tag: str) -> None:
        for i in range(len(self.stack) - 1, -1, -1):
            if self.stack[i][0] == tag:
                del self.stack[i:]
                break

    def handle_data(self, data: str) -> None:
        if not self.skipping():
            self.chunks.append(data)


def main() -> None:
    problems: list[str] = []
    expected = {p.stem for p in DOCS.glob("*.md")}
    pages = {p.parent.name if p.name == "index.html" and p.parent != SITE else "index": p for p in SITE.rglob("index.html")}
    pages.pop("404", None)
    missing = expected - set(pages)
    extra = set(pages) - expected
    if missing:
        problems.append(f"faltan páginas: {sorted(missing)}")
    if extra:
        problems.append(f"páginas que no son del libro: {sorted(extra)}")
    for name in pages:
        if re.match(r"(PLAN|REGISTRO|README|revision)", name):
            problems.append(f"archivo de trabajo publicado: {name}")

    for name, page in sorted(pages.items()):
        parser = ProseText()
        parser.feed(page.read_text(encoding="utf-8"))
        # Lo que ya está entre \( \) o \[ \] lo dibuja KaTeX (también en el índice lateral).
        main_text = DELIMITED.sub("", "".join(parser.chunks))
        for match in LATEX.finditer(main_text):
            start = max(0, match.start() - 40)
            context = main_text[start : match.end() + 40].replace("\n", " ")
            problems.append(f"{name}: fórmula sin convertir: …{context}…")

    if problems:
        print("\n".join(problems))
        sys.exit(1)
    print(f"comprobar.py: {len(pages)} páginas; sin archivos de trabajo ni fórmulas sin convertir")


if __name__ == "__main__":
    main()
