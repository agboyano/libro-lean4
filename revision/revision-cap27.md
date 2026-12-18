# Revisión del capítulo 27 («Cómo seguir»)

Archivo de trabajo; no forma parte del libro.

Fecha de la comprobación: 18-12-2026. Revisor independiente del autor. Archivo revisado: `27-como-seguir.md` (238 líneas). No se ha modificado ningún archivo del libro.

**Método.** Cada dirección del capítulo se pidió con `curl` (peticiones genéricas, sin datos del proyecto) y se leyó el texto de la página y, cuando hacía falta, sus subpáginas, el PDF del libro o el repositorio asociado. Las referencias internas («sección N.M», «el capítulo N dijo…») se cotejaron abriendo el capítulo citado y `REGISTRO.md`. No se ejecutó ninguna actualización de Lean: la sección 27.9 se contrastó con el manual de referencia y con el `lakefile.lean` de Mathlib `v4.36.0`.

**Resultado en una línea.** De 78 afirmaciones comprobables sobre recursos externos: 62 verificadas, 5 falsas o desfasadas, 4 imprecisas, 7 no comprobables. Las 22 direcciones responden con 200, pero 2 son páginas «Page Moved». Hay 1 defecto grave (traducción de *Software Foundations* a Lean), 6 medios y 12 leves.

## Resumen de defectos

| N.º | Línea | Defecto | Gravedad |
|---|---|---|---|
| D1 | 109, 217, 233 | Existe *Software Foundations in Lean*, del grupo de los propios autores, con dos volúmenes completos; el capítulo dice que solo hay traducciones comunitarias «sin el respaldo de los autores» | grave |
| D2 | 94 | Falta un autor de la *Hitchhiker's Guide* (Xavier Généreux) | media |
| D3 | 94 | Hay edición de 2026 de la *Hitchhiker's Guide*; el capítulo enlaza la de 2025 como si fuera la vigente | media |
| D4 | 90 | Dos direcciones responden, pero son avisos de «Page Moved» hacia `mathlib.org` | media |
| D5 | 99 | «la pregunta que el capítulo 24 dejó abierta: cómo se razona sobre programas con estado»: el capítulo 24 no plantea esa pregunta | media |
| D6 | 180–188 | `lake update` también puede reescribir `lean-toolchain` y lanza por sí solo la descarga de la caché; el capítulo no lo dice | media |
| D7 | 109 | «El plan de este libro mencionaba…»: remite a `PLAN.md`, que el lector no tiene | media |
| D8 | 84 | *The Mechanics of Proof* no usa «una biblioteca propia» en lugar de Mathlib: usa Mathlib con una capa propia; además está fijado a Lean v4.3.0 | leve |
| D9 | 54 | En TPIL los *tipos* mutuos están en el capítulo de tipos inductivos (7.9); el de inducción y recursión trata la *recursión* mutua (8.7) | leve |
| D10 | 96–100 | En la *Hitchhiker's Guide*, mónadas y metaprogramación van antes de la semántica, no después | leve |
| D11 | 56 | «estos libros se actualizan con las versiones de Lean»: no todos; conviene decir que cada uno fija su versión | leve |
| D12 | 176, 180 | El ejemplo `v4.40.0` no existe (la última es v4.37.1) | leve |
| D13 | 117 | «por qué la comprobación de tipos es decidible» no es algo que el libro haya dejado «sin demostrar»; y no consta que Nederpelt y Geuvers demuestren las tres cosas | leve |
| D14 | 148 | El editor en línea usa por defecto una versión candidata, y permite elegir otras | leve |
| D15 | 156 | No hay un canal de Zulip dedicado «a la programación con Lean» con ese sentido; el de anuncios no se pudo comprobar | leve |
| D16 | 64 | «El capítulo 12 presentó `Option`, `Except` e `IO` y la notación `do`»: también presentó la clase `Monad` (12.4) | leve |
| D17 | 31 | `rintro` no aparece en ningún capítulo; la frase lo empareja con `rcases` como si se hubiera visto | leve |
| D18 | 113–115 | «en papel»: también hay edición electrónica | leve |
| D19 | 158–164 | De las «tres costumbres que la comunidad pide expresamente», la página de la comunidad pide dos | leve |

## Afirmaciones sobre recursos externos

Veredictos: **verificada**, **falsa** (o desfasada), **imprecisa** (cierta en lo esencial, con un detalle incorrecto), **no comprobable** (no se pudo contrastar con una fuente).

### Direcciones

Las 22 direcciones del capítulo devolvieron HTTP 200 sin redirección HTTP el 18-12-2026, lo que confirma la frase de la línea 17 en sentido literal. Dos de ellas, sin embargo, ya no sirven el contenido (D4).

| Dirección (línea) | Estado |
|---|---|
| `https://lean-lang.org/theorem_proving_in_lean4/` (50) | 200, contenido correcto |
| `https://lean-lang.org/functional_programming_in_lean/` (60) | 200, contenido correcto |
| `https://leanprover-community.github.io/lean4-metaprogramming-book/` (70) | 200, contenido correcto |
| `https://leanprover-community.github.io/mathematics_in_lean/` (74) | 200, contenido correcto |
| `https://hrmacbeth.github.io/math2001/` (82) | 200, contenido correcto |
| `https://adam.math.hhu.de/` (86) | 200, aplicación JavaScript; contenido comprobado por `/api/games` |
| `https://leanprover-community.github.io/undergrad.html` (90) | 200, **«Page Moved»** → `https://mathlib.org/undergrad.html` (200) |
| `https://leanprover-community.github.io/contribute/naming.html` (90) | 200, **«Page Moved»** → `https://mathlib.org/contribute/naming.html` (200) |
| `https://github.com/lean-forward/logical_verification_2025` (94) | 200, contenido correcto; existe `…_2026` |
| `https://softwarefoundations.cis.upenn.edu/` (105) | 200, contenido correcto |
| `https://github.com/digama0/lean-type-theory/releases` (123) | 200, contenido correcto |
| `https://ammkrn.github.io/type_checking_in_lean4/` (124) | 200, contenido correcto |
| `https://lean-lang.org/doc/reference/latest/` (142) | 200, contenido correcto |
| `https://leanprover-community.github.io/mathlib4_docs/` (144) | 200, contenido correcto |
| `https://loogle.lean-lang.org/` (146) | 200, contenido correcto |
| `https://leansearch.net/` (146) | 200, contenido correcto |
| `https://live.lean-lang.org/` (148) | 200, aplicación JavaScript; comprobado por `/api/projects` |
| `https://leanprover-community.github.io/` (152) | 200, contenido correcto |
| `https://lean-lang.org/learn/` (152) | 200, contenido correcto |
| `https://leanprover.zulipchat.com/` (156) | 200, «Public view of Lean» |
| `https://lean-lang.org/doc/reference/latest/releases/` (199) | 200, contenido correcto |
| `https://github.com/leanprover/lean4/releases` (199) | 200, contenido correcto |

### Afirmaciones, recurso por recurso

| N.º | Recurso | Afirmación del capítulo (línea) | Veredicto | Fuente |
|---|---|---|---|---|
| 1 | *Theorem Proving in Lean 4* | Autores: Avigad, de Moura, Kong, Ullrich (50) | verificada | https://lean-lang.org/theorem_proving_in_lean4/ |
| 2 | TPIL | «introducción oficial a Lean como demostrador» (52) | verificada: está en `lean-lang.org`, sección «Core documentation» | https://lean-lang.org/learn/ |
| 3 | TPIL | Usa Lean 4 (título, 50) | verificada: «assumes you're using Lean 4 (specifically 4.33.0)» | misma portada |
| 4 | TPIL | Temas: teoría de tipos dependientes, proposiciones y pruebas, cuantificadores e igualdad, tácticas, tipos inductivos, inducción y recursión, estructuras, clases, axiomas y cómputo (52) | verificada (capítulos 2–5, 7–10, 12; el capítulo omite, sin decir nada falso, el 6 «Interacting with Lean» y el 11 «The Conversion Tactic Mode») | índice de la portada |
| 5 | TPIL | El capítulo de inducción y recursión explica la recursión bien fundada (54) | verificada (8.5) | https://lean-lang.org/theorem_proving_in_lean4/Induction-and-Recursion/ |
| 6 | TPIL | …«los tipos mutuos» (54) | **imprecisa** (D9): 8.7 es «Mutual Recursion»; «Mutual and Nested Inductive Types» es 7.9, en el capítulo de tipos inductivos | ídem y https://lean-lang.org/theorem_proving_in_lean4/Inductive-Types/ |
| 7 | TPIL | …«y los patrones dependientes» (54) | verificada (8.8 «Dependent Pattern Matching») | ídem |
| 8 | TPIL | El de tipos inductivos trata las familias inductivas (54) | verificada (7.7) | https://lean-lang.org/theorem_proving_in_lean4/Inductive-Types/ |
| 9 | TPIL | El de axiomas y cómputo desarrolla los cocientes (54) | verificada (12.4 «Quotients») | https://lean-lang.org/theorem_proving_in_lean4/Axioms-and-Computation/ |
| 10 | TPIL | Explica argumentos implícitos, secciones, espacios de nombres, notación (54) | verificada (2.6, 2.7, 2.9; 6.3, 6.4, 6.6, 6.7) | https://lean-lang.org/theorem_proving_in_lean4/Interacting-with-Lean/ |
| 11 | Todos | «estos libros se actualizan con las versiones de Lean» (56) | **imprecisa** (D11): TPIL y FPIL están en 4.33.0 y MIL en v4.34.0, pero *Mechanics of Proof* sigue en v4.3.0 y la *Hitchhiker's Guide* 2025 en v4.14.0 | portadas; `lean-toolchain` de cada repositorio |
| 12 | *Functional Programming in Lean* | Autor: David Thrane Christiansen (60) | verificada | https://lean-lang.org/functional_programming_in_lean/ |
| 13 | FPIL | «libro oficial sobre Lean como lenguaje de programación» (62) | verificada («the main resource for programmers who want to learn Lean») | https://lean-lang.org/learn/ |
| 14 | FPIL | Primeros capítulos: expresiones, estructuras, tipos inductivos, polimorfismo, `IO`, clases (62) | verificada (cap. 1: 1.1–1.6; cap. 2 «Hello, World!»; cap. 3 «Overloading and Type Classes») | índices de los capítulos |
| 15 | FPIL | Mónadas: clase `Monad`, mónadas de estado y de lectura, transformadores, funtores aplicativos (64) | verificada (caps. 4, 5, 6; `State` en 4.1; `ReaderT` y `StateT` en 6.1–6.2) | https://lean-lang.org/functional_programming_in_lean/Monads/ y siguientes |
| 16 | FPIL | Tipos dependientes: familias indexadas, vectores con la longitud en el tipo, tablas con el esquema en el tipo (65) | verificada (7.1 «Indexed Families», `Vect`; 7.3 «Worked Example: Typed Queries») | https://lean-lang.org/functional_programming_in_lean/Programming-with-Dependent-Types/ |
| 17 | FPIL | «Programas, pruebas y rendimiento»: recursión de cola, arrays y pruebas de índices, terminación (66) | verificada (cap. 8: 8.1 «Tail Recursion», 8.3 «Arrays and Termination») | https://lean-lang.org/functional_programming_in_lean/Programming___-Proving___-and-Performance/ |
| 18 | *Metaprogramming in Lean 4* | Texto de la comunidad, en esa dirección (70) | verificada | https://leanprover-community.github.io/lean4-metaprogramming-book/ |
| 19 | *Metaprogramming* | Explica `Expr`, elaboración, `MetaM`, `TacticM`, sintaxis nueva (70) | verificada (capítulos «Expressions», «MetaM», «Syntax», «Macros», «Elaboration», «Tactics») | ídem, y `main/09_tactics.html` |
| 20 | *Metaprogramming* | (68) «las tácticas están escritas en una mónada» | verificada (`TacticM`) | ídem |
| 21 | *Mathematics in Lean* | Autores: Avigad y Massot (74) | verificada | https://leanprover-community.github.io/mathematics_in_lean/ |
| 22 | MIL | «Es el tutorial de Mathlib» (76) | verificada («This tutorial is based on … Mathlib») | `C01_Introduction.html` |
| 23 | MIL | Repositorio con archivos de ejercicios; cada sección se lee con el archivo abierto (76) | verificada («Each section in this book has an associated Lean file with examples and exercises») | ídem |
| 24 | MIL | Empieza por el cálculo con `rw`, `ring` y `linarith` (76) | verificada (cap. 2 «Basics»: 2.1 «Calculating»; `linarith` aparece en 2.3 y siguientes) | `C02_Basics.html` |
| 25 | MIL | Lógica con `push Not`, «que en muchas ediciones verás como `push_neg`» (76) | verificada: la edición actual (v4.34.0) ya usa `push Not` en 3.3 | `C03_Logic.html` |
| 26 | MIL | Recorre conjuntos y funciones, teoría elemental de números, estructuras, jerarquías, topología, cálculo diferencial e integración (76) | verificada (caps. 4, 5, 7, 8, 11, 12, 13); la lista omite «Discrete Mathematics» (6), «Groups and Rings» (9) y «Linear algebra» (10), lo que no la hace falsa | índice |
| 27 | MIL | Usa `rcases` (78) | verificada | `C03_Logic.html` |
| 28 | *The Mechanics of Proof* | Autora: Heather Macbeth; dirección (82) | verificada | https://hrmacbeth.github.io/math2001/ |
| 29 | *Mechanics* | «curso de primer año de matemáticas» (84) | verificada con matiz: «early university level»; «a first- or second-year university student» | `00_Introduction.html` |
| 30 | *Mechanics* | Temas: desigualdades, divisibilidad, paridad, inducción, funciones, conjuntos, relaciones (84) | verificada | índice |
| 31 | *Mechanics* | «Cada demostración aparece en prosa y en Lean, lado a lado» (84) | verificada («presented both in standard mathematical prose and in Lean»; «“bilingual” presentation, juxtaposing») | `00_Introduction.html` |
| 32 | *Mechanics* | «Usa una biblioteca propia, con tácticas más restringidas que las de Mathlib» (84) | **imprecisa** (D8): el proyecto depende de Mathlib (`require mathlib`) y añade una capa propia de tácticas debilitadas (`numbers`, `rel`, `addarith`, `extra`, `cancel`) | `Mainstream_Lean.html`; `lakefile.lean` del repositorio `hrmacbeth/math2001` |
| 33 | *Natural Number Game* | Dirección; juego de navegador (86, 88) | verificada | https://adam.math.hhu.de/api/games |
| 34 | NNG | «creado por Kevin Buzzard y otros» (88) | verificada (créditos: Buzzard y Eugster; versión de Lean 3, Buzzard y Pedramfar) | `Game.lean` del repositorio `leanprover-community/NNG4` |
| 35 | NNG | Construye la aritmética de los naturales desde los axiomas de Peano (88) | verificada («you recreate the natural numbers ℕ from the Peano axioms») | `/api/games` |
| 36 | NNG | «Es la introducción a Lean más conocida» (88) | no comprobable (valoración; `lean-lang.org/learn` lo recomienda a principiantes) | — |
| 37 | NNG | En el mismo sitio hay juegos sobre conjuntos, lógica y otros temas (86, 88) | verificada («Set Theory Game», «A Lean Intro to Logic», «Real Analysis, The Game», «Robo»…) | `/api/games` |
| 38 | Páginas de la comunidad | Lista de matemáticas de grado formalizadas, en `…/undergrad.html` (90) | **falsa en la dirección** (D4): la página es un aviso de traslado; el contenido está en `https://mathlib.org/undergrad.html` | ambas direcciones |
| 39 | Páginas de la comunidad | Guía de convenciones de nombres, en `…/contribute/naming.html` (90) | **falsa en la dirección** (D4): trasladada a `https://mathlib.org/contribute/naming.html` | ambas direcciones |
| 40 | *Hitchhiker's Guide* | Autores: Baanen, Bentkamp, Blanchette, Hölzl, Limperg (94) | **falsa** (D2): la portada de 2025 (y la de 2026) añade a Xavier Généreux | PDF `hitchhikers_guide_2025_desktop.pdf` del repositorio |
| 41 | HG | Texto y archivos de Lean se distribuyen desde el repositorio del curso (94) | verificada (dos PDF y carpeta `lean`) | https://github.com/lean-forward/logical_verification_2025 |
| 42 | HG | «la edición de 2025 está en…» (94) | verificada, pero **desfasada** (D3): existe `logical_verification_2026`, edición fechada el 30-01-2026 | https://github.com/lean-forward/logical_verification_2026 |
| 43 | HG | «libro de un curso de máster» (96) | verificada («companion to the MSc-level course Logical Verification») | prefacio del PDF |
| 44 | HG | Usa Lean 4 (implícito) | verificada (`lean-toolchain`: v4.14.0 en 2025, v4.24.0 en 2026; depende de Mathlib) | `lean/lean-toolchain`, `lean/lakefile.lean` |
| 45 | HG | Primeras partes: tipos y términos, pruebas hacia atrás y hacia delante, programación funcional, predicados inductivos (96) | verificada (caps. 1, 3, 4, 5, 6) | índice del PDF |
| 46 | HG | Lenguaje imperativo con asignaciones y bucles; semántica de paso grande y de paso pequeño (98) | verificada (cap. 9: «A Minimalistic Imperative Language», 9.3, 9.5) | ídem |
| 47 | HG | «Demuestra que las dos coinciden» (98) | verificada («the equivalence between the big-step and the small-step semantics», 9.6) | texto del PDF |
| 48 | HG | Lógica de Hoare: triples, invariantes de bucle, generador de condiciones de verificación (99) | verificada (cap. 10: 10.1, 10.6) | índice y texto |
| 49 | HG | «Semántica denotacional, mónadas y metaprogramación», presentadas como lo que viene «después» (96, 100) | **imprecisa** (D10): existen (caps. 11, 7 y 8), pero mónadas y metaprogramación están en la Parte II, antes de la semántica | índice |
| 50 | HG | Fundamentos lógicos: axiomas, cocientes y subtipos (101) | verificada (cap. 12: universos, `Prop`, axioma de elección, subtipos, cocientes) | índice |
| 51 | *Software Foundations* | «Benjamin C. Pierce y otros»; dirección (105) | verificada | https://softwarefoundations.cis.upenn.edu/ |
| 52 | SF | Temas de la serie (107) | verificada (vols. 1–3 y 6) | ídem |
| 53 | SF | Escrita para Rocq, «el asistente antes llamado Coq» (107) | verificada (la página dice «Rocq proof assistant») | ídem |
| 54 | SF | Vol. 1 *Logical Foundations*; vol. 2 *Programming Language Foundations*: semántica, tipos y lógica de Hoare (109) | verificada («operational semantics, Hoare logic, and static type systems») | ídem |
| 55 | SF en Lean | «Hay traducciones a Lean 4 hechas por la comunidad, de alcance desigual y sin el respaldo de los autores» (109) | **falsa** (D1): `plclub/sf-in-lean` es del grupo de Pierce en Pensilvania, nombra a Mike Hicks y Benjamin Pierce como contactos, y declara completos dos volúmenes | https://github.com/plclub/sf-in-lean ; https://www.engineering.upenn.edu/~cis5000/current/textbooks.html |
| 56 | Nederpelt y Geuvers | Título, autores, Cambridge University Press, 2014 (113) | verificada («First published 2014») | https://assets.cambridge.org/97811070/36505/copyright/9781107036505_copyright_info.pdf |
| 57 | N. y G. | «libro de texto, en papel» (115) | **imprecisa** (D18): también hay edición electrónica en Cambridge Core | https://www.cambridge.org/core/books/type-theory-and-formal-proof/0472640AAD34E045C7F140B46A57A67C |
| 58 | N. y G. | Empieza por el cálculo lambda sin tipos y con tipos simples (115) | verificada (caps. 1 y 2) | índice en Cambridge Core |
| 59 | N. y G. | Las tres extensiones: términos que dependen de tipos, tipos que dependen de tipos, tipos que dependen de términos; cálculo de construcciones; cubo lambda (115) | verificada (caps. 3, 4, 5, 6; 6.2 «The λ-cube») | índice (frontmatter) |
| 60 | N. y G. | La segunda mitad desarrolla matemáticas dentro del sistema, con definiciones y axiomas (115) | verificada (caps. 8–15) | ídem |
| 61 | N. y G. | «hay ejercicios» (117) | no comprobable con las fuentes abiertas (no se accedió al cuerpo del libro) | — |
| 62 | N. y G. | «Responde… por qué la comprobación de tipos es decidible, qué dice exactamente la normalización fuerte, por qué el sistema es consistente» (117) | no comprobable (D13). El prefacio dice del capítulo 6 que las propiedades «are listed», no que se demuestren | frontmatter |
| 63 | N. y G. | «No trata los tipos inductivos como primitivos» (117) | verificada («we do not have inductive definitions as a basic concept») | prefacio (frontmatter) |
| 64 | Carneiro | *The Type Theory of Lean*, tesis de máster, 2019, en esa dirección (123) | verificada (versión v1.0, «MS Thesis version»; la *Hitchhiker's Guide* la cita como «MSc thesis, Carnegie Mellon University, 2019») | https://github.com/digama0/lean-type-theory/releases |
| 65 | Carneiro | Reglas, universos, tipos inductivos, cocientes, axiomas; «escrita para Lean 3» (123) | no comprobable (no se leyó el PDF); la fecha es anterior a Lean 4 | — |
| 66 | *Type Checking in Lean 4* | Describe el kernel: representación de expresiones, igualdad definicional, declaraciones inductivas (124) | verificada (caps. 7, 8, 8.1, 10) | https://ammkrn.github.io/type_checking_in_lean4/ |
| 67 | Manual de referencia | Descripción sistemática y oficial; no es un tutorial (142) | verificada («a reference work… rather than a tutorial») | https://lean-lang.org/doc/reference/latest/ |
| 68 | Manual | Contiene teoría de tipos, elaboración, tácticas, `simp`, tipos básicos, clases, mónadas, Lake (142) | verificada (caps. 2, 4, 10, 14, 15, 19, 21, 26) | índice |
| 69 | Manual | «Incluye las notas de cada versión» (142, 199) | verificada | https://lean-lang.org/doc/reference/latest/releases/ |
| 70 | Documentación de Mathlib | Documenta también la biblioteca estándar de Lean (144) | verificada (`Init/Data/List/Basic.html` existe; «Includes reference information for Lean core, the Lean standard library, Mathlib») | https://lean-lang.org/learn/ |
| 71 | Loogle | Busca por la forma del enunciado (146) | verificada («By subexpression», patrones) | https://loogle.lean-lang.org/ |
| 72 | LeanSearch | Acepta lenguaje natural (146) | verificada («Find theorems in Mathlib4 using natural language query») | https://leansearch.net/ |
| 73 | `live.lean-lang.org` | Editor con Lean y Mathlib, sin instalar; genera un enlace con el código dentro (148) | verificada (argumentos `code=`/`codez=` de la URL) | `doc/Usage.md` de `leanprover-community/lean4web` |
| 74 | `live.lean-lang.org` | «Usa la versión más reciente, no la de este libro» (148) | **imprecisa** (D14): el proyecto por defecto es «Latest Mathlib with Lean v4.38.0-rc1», una versión candidata; hay otros proyectos elegibles | https://live.lean-lang.org/api/projects |
| 75 | Página de la comunidad | Reúne instalación, recursos de aprendizaje, guías de Mathlib (152) | verificada (las guías de estilo enlazan ya a `mathlib.org`) | https://leanprover-community.github.io/ |
| 76 | Zulip | Público; se puede leer sin cuenta (156) | verificada («Public view of Lean»; «You can browse public discussions… without registering») | https://leanprover.zulipchat.com/ ; `meet.html` |
| 77 | Zulip | Canales: `new members`, Mathlib, programación con Lean, anuncios (156) | `new members` y `mathlib4`, verificados; «programación con Lean», **impreciso** (D15); anuncios, no comprobable sin cuenta | https://leanprover-community.github.io/archive/ |
| 78 | Zulip | La comunidad pide un MWE, con sus `import`, y el código entre tres acentos graves (160–162) | verificada | https://leanprover-community.github.io/mwe.html |
| 79 | Zulip | La tercera costumbre, «qué esperabas y qué ha pasado», como petición expresa (164) | no comprobable (D19): no está en la página de MWE | ídem |
| 80 | Lean 3 | `begin … end`, comas, `nat.succ` en minúscula (168) | no comprobable en las páginas visitadas, salvo la última (la guía de nombres dice «Unlike Lean 3…») | https://mathlib.org/contribute/naming.html |
| 81 | Versiones | «Lean publica una versión cada mes, aproximadamente» (172) | verificada (4.33.0 el 10-08, 4.34.0 el 14-09, 4.35.0 el 12-10, 4.36.0 el 16-11, 4.37.0 el 14-12-2026) | https://lean-lang.org/doc/reference/latest/releases/ |
| 82 | Versiones | Las etiquetas de Mathlib con nombre de versión declaran la toolchain del mismo nombre (180) | verificada para `v4.36.0`, `v4.37.0` y `v4.37.1` | `lean-toolchain` de cada etiqueta de `leanprover-community/mathlib4` |
| 83 | Versiones | El nombre obsoleto sigue funcionando «unos meses» (194) | verificada para Mathlib («Deprecated declarations can be deleted after 6 months») | https://mathlib.org/contribute/style.html |
| 84 | Versiones | En las notas, «los cambios que rompen código vienen señalados» (199) | verificada (apartado «Breaking Changes» en las de 4.36.0 y 4.37.0) | `…/releases/v4.37.0/` |

Recuento (cada fila cuenta una vez; las filas 38 y 39 se cuentan como falsas por la dirección, la 42 como desfasada): 84 filas, de las cuales 6 son valoraciones o afirmaciones que no se pudieron contrastar (36, 61, 62, 65, 79, 80) y la 77 es mixta. Sobre las 78 restantes más la 77: **62 verificadas, 5 falsas o desfasadas (38, 39, 40, 42, 55), 4 imprecisas con defecto asociado en el contenido (6, 32, 49, 74), más 4 imprecisiones menores (11, 57, 77 y el matiz de 29), y 7 no comprobables** contando la parte de anuncios de la 77.

### Defectos de esta sección

**D1 — grave. Línea 109** (y resumen, línea 217; conceptos, línea 233).

> «Hay traducciones a Lean 4 hechas por la comunidad, de alcance desigual y sin el respaldo de los autores; no hemos comprobado el estado de ninguna y por eso no enlazamos una en concreto.»

Es falso hoy. El repositorio `https://github.com/plclub/sf-in-lean` («Software Foundations in Lean») pertenece al grupo de lenguajes de programación de la Universidad de Pensilvania, el de los autores de la serie; su `README` pide escribir a «Mike Hicks and/or Benjamin Pierce», y dice: «SF-in-Lean now comprises two complete volumes, *Logical Foundations* and *Hoare Logic*. These are ready for use. The third volume, *Type Systems*, is drafted». Último envío: 14-12-2026; toolchain `leanprover/lean4:v4.34.0`. La versión navegable está en `https://www.engineering.upenn.edu/~cis5000/current/textbooks.html` (200), que es el texto del curso CIS 5000. Existen además traducciones comunitarias parciales (`sec-bit/software-foundations-lean4`; `PnVDiscord/software-foundations-lean`, que se declara sustituida por la anterior), pero no son ya lo principal.

La consecuencia es de fondo: la recomendación de la sección 27.4 («leer el original en Rocq y traducir mentalmente») deja de ser la mejor, y el volumen *Hoare Logic* en Lean es justamente lo que la sección dice que falta.

Corrección propuesta para el párrafo de la línea 109:

> «Desde 2026 existe además *Software Foundations in Lean*, una traducción de la serie hecha en el propio grupo de los autores (`https://github.com/plclub/sf-in-lean`; versión para leer en `https://www.engineering.upenn.edu/~cis5000/current/textbooks.html`). En diciembre de 2026 tenía dos volúmenes completos, *Logical Foundations* y *Hoare Logic*, y un tercero, *Type Systems*, en borrador. El primero se solapa mucho con este libro. El segundo es el que aporta: la semántica de un lenguaje imperativo y la lógica de Hoare, en Lean. Los demás volúmenes siguen solo en Rocq, y con lo que sabes puedes leerlos en el original.»

Y en la línea 217: «…y *Software Foundations* (en Rocq, y en parte ya en Lean)». Conviene además revisar el párrafo de la línea 107, que presenta la serie solo como texto de Rocq.

**D2 — media. Línea 94.**

> «Anne Baanen, Alexander Bentkamp, Jasmin Blanchette, Johannes Hölzl y Jannis Limperg»

La portada de la edición de 2025 (la que enlaza el capítulo) y la de 2026 dan seis autores: Anne Baanen, Alexander Bentkamp, Jasmin Blanchette, Xavier Généreux, Johannes Hölzl y Jannis Limperg. La lista del capítulo corresponde a ediciones anteriores. Corrección: añadir «Xavier Généreux» entre Blanchette y Hölzl.

**D3 — media. Línea 94.**

> «la edición de 2025 está en `https://github.com/lean-forward/logical_verification_2025`»

Es cierto, pero hay edición de 2026 (`https://github.com/lean-forward/logical_verification_2026`, 200; PDF fechado el 30-01-2026; toolchain v4.24.0, frente a v4.14.0 en la de 2025). Los capítulos son los mismos. Corrección: «la edición de 2026 está en `https://github.com/lean-forward/logical_verification_2026`; cada año hay un repositorio nuevo, con el año en el nombre».

**D4 — media. Línea 90.**

> «(`https://leanprover-community.github.io/undergrad.html`)» y «(`https://leanprover-community.github.io/contribute/naming.html`)»

Las dos responden con 200, pero su contenido es «Page Moved. This webpage… has moved to mathlib's webpage», con una redirección por `<meta http-equiv="refresh">`. Un navegador llega al destino; la dirección impresa ya no es la del recurso, y la frase de la línea 17 («respondían el 18 de diciembre de 2026») es cierta solo en sentido literal. Corrección: `https://mathlib.org/undergrad.html` y `https://mathlib.org/contribute/naming.html` (ambas 200, con el contenido esperado). Conviene comprobar si la sección 26.6 cita alguna de estas direcciones; en los capítulos 1–26 no se encontró ninguna otra de `leanprover-community.github.io`.

**D8 — leve. Línea 84.**

> «Usa una biblioteca propia, con tácticas más restringidas que las de Mathlib, para que el estudiante tenga que escribir los pasos.»

El proyecto depende de Mathlib y añade una capa propia. El apéndice «Transitioning to mainstream Lean» habla de un «dialecto» y de versiones deliberadamente debilitadas de tácticas de Mathlib (`numbers` por `norm_num`, `addarith` por `linarith`, `rel` por `gcongr`). Además, el repositorio fija `leanprover/lean4:v4.3.0` (finales de 2023) y el libro lleva copyright 2022–2024: no se actualiza. Corrección: «Está escrito sobre Mathlib, pero en un dialecto propio: sustituye varias tácticas por versiones deliberadamente más débiles, para que el estudiante tenga que escribir los pasos. Su código está fijado a una versión antigua de Lean (v4.3.0); se trabaja en su propio proyecto o en la nube, no en el tuyo.»

**D9 — leve. Línea 54.**

> «el capítulo sobre inducción y recursión explica la recursión bien fundada, los tipos mutuos y los patrones dependientes»

En TPIL, 8.7 es «Mutual Recursion» (funciones); los tipos mutuos y anidados son la sección 7.9, del capítulo de tipos inductivos. Corrección: «…explica la recursión bien fundada, la recursión mutua y los patrones dependientes; el de tipos inductivos trata las familias inductivas con más generalidad y los tipos mutuos y anidados».

**D10 — leve. Líneas 96–100.**

> «Después entra en lo que aquí no se ha tratado: … **Semántica denotacional**, mónadas y metaprogramación.»

En el libro, «Effectful Programming» (cap. 7) y «Metaprogramming» (cap. 8) están en la Parte II, antes de la semántica operacional (cap. 9); el orden de la lista sugiere lo contrario. Además, la Parte IV tiene dos capítulos que el capítulo no menciona: «Basic Mathematical Structures» y «Rational and Real Numbers». Corrección: mover «mónadas y metaprogramación» a la frase sobre las primeras partes («…predicados inductivos, y también mónadas y metaprogramación, que aquí no hemos visto») y dejar el punto como «**Semántica denotacional.**».

**D11 — leve. Línea 56.**

> «estos libros se actualizan con las versiones de Lean. Encontrarás pequeñas diferencias de sintaxis o de mensajes con lo que has visto en v4.36.0.»

Vale para TPIL y FPIL (4.33.0) y MIL (v4.34.0). No vale para *The Mechanics of Proof* (v4.3.0) ni para la *Hitchhiker's Guide* (v4.14.0 o v4.24.0), donde las diferencias no son pequeñas (`push_neg`, nombres de lemas). Y falta el consejo práctico: cada uno de estos libros trae su propio `lean-toolchain`. Corrección: «Cada uno de estos libros fija su propia versión de Lean, casi siempre algo anterior a la v4.36.0, y alguno bastante anterior. Haz sus ejercicios en el proyecto que trae cada libro, no en el tuyo: elan instalará la versión que pida (sección 6.2).»

**D14 — leve. Línea 148.**

> «Usa la versión más reciente, no la de este libro.»

El proyecto por defecto era, el día de la comprobación, «Latest Mathlib with Lean v4.38.0-rc1»: una versión candidata, más nueva que la última estable (v4.37.1). El menú ofrece otros proyectos («Stable Release (v4.37.1 with mathlib, cslib)», «Nightly Testing», algunas versiones anteriores con Mathlib). Corrección: «Por defecto usa el Mathlib más reciente, a veces sobre una versión candidata de Lean, y no la versión de este libro; un menú permite elegir otras.»

**D15 — leve. Línea 156.**

> «hay uno dedicado a principiantes (`new members`), otro a Mathlib, otro a la programación con Lean, otro a los anuncios»

En el archivo público figuran `new members`, `general`, `lean4`, `mathlib4`, `Is there code for X?`, `Program verification`, entre otros. `lean4` trata de Lean 4 en general, no de «la programación con Lean». El canal de anuncios no aparece en el archivo y no se pudo confirmar sin cuenta. Corrección: «hay uno dedicado a principiantes (`new members`), uno general, otro sobre Lean 4 (`lean4`), otro sobre Mathlib (`mathlib4`) y otro para preguntar si algo existe ya en la biblioteca (`Is there code for X?`)».

**D18 — leve. Línea 115.** «Es un libro de texto, en papel»: también se vende en edición electrónica (Cambridge Core, ISBN en línea 9781139567725). Corrección: «Es un libro de texto, de pago (no está en la web)».

**D19 — leve. Líneas 158–164.** «tres costumbres, que la comunidad pide expresamente»: la página `mwe.html` pide el ejemplo mínimo con sus `import` y el código entre tres acentos graves. No pide de forma expresa «qué esperabas y qué ha pasado». Corrección: «conviene seguir tres costumbres; las dos primeras las pide expresamente la comunidad (`https://leanprover-community.github.io/mwe.html`)». De paso, esa dirección merece citarse: es la fuente de la sección.

## Regla de exposición

Se cotejaron contra `REGISTRO.md` todos los términos, tácticas y nombres de Lean del capítulo, y se abrió cada sección citada.

**Referencias internas comprobadas y correctas:** capítulo 9 y medidas (9.4); `Array` (10.5); `Option`, `Except`, `IO`, `do` (capítulo 12); cocientes solo nombrados (25.3; también 15.8); capítulos 16 y 17 (familias, `Vec`); verificación intrínseca (24.6); «una táctica es un programa que construye un término» (19.1; antes 4.7); `rcases` es un `match` (19.4, línea 1216 del capítulo 19); jerarquía de clases de Mathlib insinuada en 26.3; convenciones de nombres y Loogle (26.6); `BigStep` (23.7); cálculo lambda sin tipos y con tipos simples (capítulo 3); Wadler y Sørensen–Urzyczyn (5.7: son exactamente las dos lecturas recomendadas); el «párrafo» (15.8); base de confianza y enunciado (24.7); `#print axioms` y su tabla (25.8); el analizador `partial` fuera de los teoremas (24.7); los irracionales $a$ y $b$ (26.8, que remite precisamente «para después del capítulo 27»); `lean-toolchain` (6.2); las dos versiones (6.6); `push_neg` obsoleto (26.5); recomendación de `simp only` (21.4); `induction … generalizing` (22.5); `omega` (21.5); ir a la definición (26.6); Python y los habitantes de un tipo (capítulo 1); Euclides (26.7); las Partes (prefacio y `README.md`).

**Términos no explicados que el capítulo nombra como «lo que encontrarás fuera»** (correcto según la regla): `StateM`, `ReaderT`, transformadores, `Setoid`, `Quotient`, `conv`, `aesop`, `simp_all`, lógica de Hoare, invariantes de bucle, semántica de paso pequeño, semántica denotacional, funtores aplicativos, `Expr`, `MetaM`, `TacticM`, cubo lambda, Rocq (nombrado ya en 15.8).

Defectos:

**D5 — media. Línea 99.**

> «Es la respuesta a la pregunta que el capítulo 24 dejó abierta: cómo se razona sobre programas con estado.»

El capítulo 24 no plantea esa pregunta. Lo único que dice al respecto está en 24.7 («Lo que queda fuera»): que el analizador `partial` y `main` e `IO` quedan sin verificar. La palabra «estado» solo aparece allí como estado de una prueba. Además, la lógica de Hoare de la *Hitchhiker's Guide* razona sobre un lenguaje imperativo definido dentro de Lean, no sobre programas de Lean escritos en `IO`, de modo que tampoco es la respuesta a lo que 24.7 dejó fuera. Corrección: «El capítulo 24 solo verificó funciones puras. Esta es la técnica clásica para razonar sobre programas con estado: aquí, los de un pequeño lenguaje imperativo definido dentro de Lean.»

**D7 — media. Línea 109.**

> «El plan de este libro mencionaba «*Software Foundations* en Lean».»

«El plan» es `PLAN.md` (línea 390), que `README.md` clasifica como archivo de trabajo que no forma parte del libro. El lector no lo ha visto, y el prefacio no lo reproduce. La frase desaparece con la corrección de D1. (La sección 26.5, línea 348, tiene el mismo problema: «en el plan de este libro, esta táctica se llama `push_neg`». Queda fuera de este encargo; se anota para la revisión del capítulo 26.)

**D13 — leve. Línea 117.**

> «Responde a las preguntas que este libro ha tenido que contestar con «no lo demostraremos»: por qué la comprobación de tipos es decidible, qué dice exactamente la normalización fuerte, por qué el sistema es consistente.»

Dos problemas. Primero, el libro no ha planteado la decidibilidad de la comprobación de tipos como resultado sin demostrar: la normalización fuerte sí figura como «enunciado sin demostración» (3.6) y la consistencia se deriva de ella (2.7, 4.6), pero de la comprobación de tipos solo se dice, en 18.3 (línea 296), que «tiene que ser un procedimiento mecánico, que termine». Segundo, no se pudo comprobar que Nederpelt y Geuvers *demuestren* esos resultados; su prefacio dice del capítulo 6 que las propiedades «are listed and contrasted with earlier results», lo que apunta a enunciados precisos más que a demostraciones completas. Corrección: «Enuncia con precisión, sistema por sistema, las propiedades que aquí solo hemos nombrado: la normalización fuerte, la decidibilidad de la comprobación de tipos, la consistencia. Para las demostraciones completas remite, como nosotros, a textos más avanzados (Sørensen y Urzyczyn, sección 5.7).» Si el autor tiene el libro, debe confirmar esta última frase antes de escribirla.

**D16 — leve. Línea 64.**

> «El capítulo 12 presentó `Option`, `Except` e `IO` y la notación `do`. Christiansen desarrolla la abstracción completa: la clase `Monad`, …»

La sección 12.4 ya presentó la mónada, la clase `Monad`, `pure` y `bind` (fila «mónada; `Monad`, `pure`, `bind`» del registro). Tal como está, la frase da a entender que `Monad` es nueva. Corrección: «El capítulo 12 presentó `Option`, `Except` e `IO`, la notación `do` y la clase `Monad`. Christiansen desarrolla lo demás: las mónadas de estado y de lectura, …».

**D17 — leve. Línea 31.**

> «los patrones anidados de `rcases` y `rintro`»

`rintro` no aparece en ningún capítulo ni en el registro; `rcases` y sus patrones anidados sí (19.4, donde se dice «los patrones se anidan»). La frase los empareja como si los dos fueran conocidos, y afirma que los patrones anidados de `rcases` quedaron fuera, cuando 19.4 los presenta. Corrección: «`rintro` y los patrones más elaborados de `rcases`».

**Observación, sin defecto. Línea 205.** «El prefacio prometía… y que eso no es una metáfora»: el prefacio dice «en Lean son la misma: una demostración es un programa y un enunciado es un tipo». La palabra «metáfora» no está, pero la paráfrasis es fiel.

## Afirmaciones técnicas dudosas

La sección 27.9 se contrastó con el manual de referencia (capítulo de Lake, «Automatic Toolchain Updates» y «Post-Update Hooks») y con `lakefile.lean` de Mathlib `v4.36.0`. No se ejecutó ninguna actualización. **No se encontró ningún consejo incorrecto ni peligroso**: el procedimiento descrito funciona tal como está escrito. Hay una omisión relevante y un ejemplo mejorable.

**D6 — media. Líneas 180–188.**

> «Se elige la revisión de Mathlib, se pone en `rev` dentro de `lakefile.toml`, y se pone en `lean-toolchain` la versión de Lean que esa revisión declara en su propio `lean-toolchain`.»
>
> «`lake update` vuelve a resolver las dependencias y reescribe `lake-manifest.json`. `lake exe cache get` trae la caché de la revisión nueva; no la olvides, o `lake build` se pondrá a compilar Mathlib.»

Falta decir dos cosas que el lector verá en pantalla:

1. `lake update` no solo reescribe el manifiesto. Según el manual: «By default, `lake update` also attempts to update the root package's toolchain file when a new version of a dependency specifies an updated toolchain… it updates the workspace's `lean-toolchain` file accordingly and restarts the `lake update` using the new toolchain's Lake». Se desactiva con `--keep-toolchain`. Por tanto, editar `lean-toolchain` a mano es redundante al subir de versión (no perjudica), y, sobre todo, si `rev` apunta a una rama (`master`, `stable`) en lugar de a una etiqueta, `lake update` puede cambiar `lean-toolchain` a una versión candidata sin que el lector lo haya pedido. El capítulo debería avisarlo.
2. Mathlib declara un gancho posterior a `lake update` («update its toolchain to match Mathlib's and fetch the new cache») que ejecuta `cache get` por sí solo cuando la versión de Lake coincide con la toolchain del proyecto; si no coincide, imprime «You should run `lake exe cache get` manually». La sección 6.6 ya cuenta esto para la creación del proyecto. Repetir `lake exe cache get` es inofensivo, de modo que el consejo «no la olvides» es prudente, pero el texto no debe dar a entender que sin esa orden no hay caché.

Corrección propuesta, tras el bloque de órdenes:

> «`lake update` vuelve a resolver las dependencias y reescribe `lake-manifest.json`. Hace además dos cosas por su cuenta. Si la revisión nueva de Mathlib declara una toolchain más reciente que la tuya, lake cambia tu `lean-toolchain` y vuelve a empezar con ella: por eso, si has puesto bien los dos valores, no notarás nada, y si has puesto en `rev` una rama en lugar de una etiqueta, te encontrarás con la versión de Lean que esa rama tenga ese día (el problema de la sección 6.6). Y, al terminar, Mathlib lanza la descarga de la caché, como al crear el proyecto. `lake exe cache get` la pide de nuevo; repetirla no cuesta nada, y sin caché `lake build` se pondría a compilar Mathlib. Antes de compilar, mira con `git diff` qué ha cambiado en `lean-toolchain` y en `lake-manifest.json`.»

**D12 — leve. Líneas 176 y 180.**

> «por ejemplo `leanprover/lean4:v4.40.0`» y «`v4.40.0` y `leanprover/lean4:v4.40.0`»

La versión 4.40.0 no existe: la última estable es v4.37.1 (17-12-2026) y la candidata es v4.38.0-rc1. Quien copie el ejemplo obtendrá un error de elan. Corrección: usar `v4.37.0`, que existe en Lean y como etiqueta de Mathlib (comprobado: su `lean-toolchain` dice `leanprover/lean4:v4.37.0`), o advertir «(una versión que, al escribir esto, aún no existe)».

**Comprobado y correcto:**

- `codigo/` no tiene dependencias (`lake-manifest.json` con `"packages": []`); su versión está solo en `lean-toolchain` (línea 176).
- Cadencia mensual (línea 172): 4.33.0 a 4.37.0, entre agosto y diciembre de 2026, una por mes.
- Las etiquetas de Mathlib y las toolchains coinciden (línea 180): comprobado en `v4.36.0`, `v4.37.0` y `v4.37.1`.
- Los nombres obsoletos duran «unos meses» (línea 194): seis en Mathlib, por norma. Para el núcleo de Lean no se buscó la norma equivalente.
- Las notas de versión señalan los cambios incompatibles (línea 199): apartado «Breaking Changes».
- El manual documenta `simp`, `grind`, las tácticas y Lake (línea 142).

**No comprobado** (habría que ejecutar la actualización): que tras subir de v4.36.0 a una versión posterior el proyecto del libro compile «con avisos, con algún error, o con las dos cosas» (línea 192), y que cambie la salida de `#print axioms` (línea 197). Son afirmaciones plausibles y están formuladas con cautela; el propio capítulo declara, en la línea 172, que no se hizo la prueba, lo cual es correcto y debe mantenerse.

## Otros

- **Línea 17.** «Las direcciones web que aparecen respondían el 18 de diciembre de 2026»: confirmado para las 22, con la salvedad de D4. La frase siguiente («Los títulos y los autores permiten encontrar cada recurso aunque la dirección cambie») es una buena salvaguarda; por eso mismo importa D2.
- **Línea 124.** *Type Checking in Lean 4* se cita sin autor, a diferencia de los demás recursos. La página no lo destaca en la portada; no es un defecto.
- **Línea 86.** Podría añadirse que el *Natural Number Game* está traducido a varios idiomas (alemán, francés, italiano, portugués, ruso, chino…), aunque no al español; otros juegos del sitio («Set Theory Game», «Robo») sí tienen versión en español. Es información útil para un lector hispanohablante, no una corrección.
- **Línea 76.** El índice de *Mathematics in Lean* incluye también «Discrete Mathematics», «Groups and Rings» y «Linear algebra». La lista del capítulo no pretende ser completa.
- **Sección «Conceptos introducidos» (líneas 229–238) y resumen (213–223).** Deben actualizarse si se aceptan D1 (Software Foundations en Lean) y D6 (`lake update`).
- No se revisó la redacción ni la ortografía más allá de lo necesario para citar.
