# Lean 4 desde Curry-Howard: programas que son pruebas

Libro introductorio a Lean 4, en español, para lectores con formación de grado en Ciencias de la Computación. Presenta Lean en sus dos facetas —lenguaje de programación funcional y asistente de pruebas— con la correspondencia de Curry-Howard como hilo conductor.

**Versión fijada:** Lean 4 **v4.36.0** (toolchain `leanprover/lean4:v4.36.0`). Las Partes I–VI usan solo el núcleo de Lean; Mathlib (tag `v4.36.0`) aparece únicamente en la Parte VII. Lean publica una versión menor aproximadamente cada mes: para reproducir los ejemplos hay que usar exactamente esta toolchain.

**Estado:** escritos el prefacio, la introducción, los capítulos 1–27 y los apéndices A–E. El libro está completo en primera versión; queda la revisión de conjunto.

## Archivos de trabajo (no forman parte del libro)

- [PLAN.md](PLAN.md): índice detallado, grafo de dependencias y decisiones.
- [REGISTRO.md](REGISTRO.md): registro acumulativo de conceptos.

## Índice

- [Prefacio](00-prefacio.md)
- [Introducción: lo que un tipo no llega a decir](00-introduccion.md)

### Parte I — Programas que son pruebas

1. [Tipos habitados: la pregunta de Curry-Howard](01-tipos-habitados.md)
2. [Lógica proposicional como reglas: deducción natural](02-deduccion-natural.md)
3. [El cálculo lambda simplemente tipado](03-calculo-lambda.md)
4. [La correspondencia](04-la-correspondencia.md)
5. [Lógica intuicionista y lógica clásica](05-intuicionista-y-clasica.md)

### Parte II — Lean como lenguaje de programación

6. [Instalación y entorno](06-instalacion-y-entorno.md)
7. [Expresiones, funciones y tipos básicos](07-expresiones-y-funciones.md)
8. [Datos: estructuras, tipos inductivos y patrones](08-datos.md)
9. [Recursión y totalidad](09-recursion-y-totalidad.md)
10. [Polimorfismo y funciones de orden superior](10-polimorfismo.md)
11. [Clases de tipos](11-clases-de-tipos.md)
12. [Efectos: `Except`, mónadas, `do` e `IO`](12-efectos.md)
13. [Mini-proyecto: un evaluador de expresiones](13-mini-proyecto-evaluador.md)

### Parte III — Lean como lógica: proposiciones y pruebas como términos

14. [La Parte I, en Lean: conectivas y términos de prueba](14-conectivas-en-lean.md)
15. [Universos: `Prop`, `Type` y `Sort`](15-universos.md)
16. [Tipos función dependientes y `∀`](16-funciones-dependientes.md)
17. [Pares dependientes, subtipos y `∃`](17-pares-dependientes.md)
18. [La igualdad](18-igualdad.md)

### Parte IV — Tácticas: metaprogramas que construyen pruebas

19. [Del término a la táctica](19-tacticas-basicas.md)
20. [Reescritura y cálculo](20-reescritura-y-calculo.md)
21. [Automatización y procedimientos de decisión](21-automatizacion.md)

### Parte V — Inducción

22. [Inducción como recursión dependiente](22-induccion.md)
23. [Proposiciones definidas inductivamente](23-predicados-inductivos.md)

### Parte VI — Verificación de programas y lógica clásica

24. [Especificar y verificar funciones](24-verificacion.md)
25. [Lógica clásica en Lean](25-logica-clasica.md)

### Parte VII — Hacia la práctica

26. [Mathlib](26-mathlib.md)
27. [Cómo seguir](27-como-seguir.md)

### Apéndices

- [A. Glosario español–inglés](A-glosario.md)
- [B. Tabla de Curry-Howard](B-tabla-curry-howard.md)
- [C. Chuleta de tácticas](C-chuleta-tacticas.md)
- [D. Chuleta de Lean como lenguaje](D-chuleta-lenguaje.md)
- [E. Símbolos Unicode en el editor](E-unicode.md)
- F. Soluciones de los ejercicios: un archivo por capítulo, `F-soluciones-01.md` … `F-soluciones-26.md`

## Sitio web

`sitio/` genera una versión web del libro con [MkDocs](https://www.mkdocs.org/) y el tema Material, instalados con [uv](https://docs.astral.sh/uv/). Publica los capítulos, los apéndices y las soluciones; no los archivos de trabajo. Desde la raíz del repositorio:

```bash
uv run --project sitio python sitio/preparar.py                   # copia los capítulos y genera la navegación
uv run --project sitio mkdocs serve -f sitio/build/mkdocs.yml     # vista previa en http://127.0.0.1:8000
uv run --project sitio mkdocs build -f sitio/build/mkdocs.yml     # sitio estático en sitio/build/site
uv run --project sitio python sitio/comprobar.py                  # comprueba el sitio construido
```

El orden de los capítulos sale del índice de este README. El flujo `.github/workflows/sitio.yml` construye y publica el sitio en GitHub Pages en cada envío a `main`.

## Código

Cada capítulo se entrega con sus archivos en `codigo/`:

| Archivo | Contenido |
|---|---|
| `codigo/CapNN.lean` | Todos los bloques Lean del capítulo, en orden, compilable de principio a fin |
| `codigo/CapNN_Ejercicios.lean` | Plantillas de los ejercicios, con `sorry` |
| `codigo/CapNN_Soluciones.lean` | Soluciones |
| `codigo/capNN.py`, `codigo/capNN.ts` | Ejemplos de Python y TypeScript, cuando los hay |
| `codigo/intro.py`, `codigo/intro.ts` | Ejemplos de la introducción |

Comprobación (propuesta, ver decisión D4 de [PLAN.md](PLAN.md)):

```bash
lean codigo/Cap07.lean                  # capítulos de un solo archivo, sin dependencias
mypy --strict codigo/cap04.py && pyright codigo/cap04.py
tsc --strict --noEmit codigo/cap04.ts
```
