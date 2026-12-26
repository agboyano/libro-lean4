# PLAN.md — Plan del libro

Archivo de trabajo; no forma parte del libro. Contiene: (1) decisiones ya fijadas, (2) índice detallado, (3) grafo de dependencias, (4) ciclos detectados y cómo se resuelven, (5) decisiones abiertas.

Título de trabajo: **Lean 4 desde Curry-Howard: programas que son pruebas**.

## 1. Decisiones fijadas

Vienen del encargo y no se reabren en cada capítulo.

| Id | Decisión |
|---|---|
| F1 | Todo el código Lean compila con Lean 4 **v4.36.0** (`leanprover/lean4:v4.36.0`). Mathlib, tag `v4.36.0`, solo en la Parte VII. |
| F2 | Partes I–VI: solo el núcleo (lo que trae la toolchain). Ni Mathlib ni Batteries. |
| F3 | Parte I sin código Lean (solo Python, TypeScript y reglas formales). Única excepción: caja «Vista previa» con `swap` al final del capítulo 4. La introducción, que queda fuera de la Parte I, muestra tres fragmentos de Lean copiados de los capítulos 16, 21 y 24, sin explicarlos. |
| F4 | ∀ y ∃ en la tabla del capítulo 4: ejemplo informal en notación matemática y una frase que explica por qué no hay código. Desarrollo real en los capítulos 16 y 17. |
| F5 | Partes II y III sin tácticas. Recursión estructural o `termination_by` sin `decreasing_by`; arrays con `a[i]?`, `a[i]!` o iteración; pruebas como términos. |
| F6 | `Decidable` en dos tiempos: nota de dos líneas en el primer `if n < m` (capítulo 7); tratamiento completo en el capítulo 21; contraste con la lógica clásica en el 25. |
| F7 | `by_contra` no se usa hasta el capítulo 26. En el 25: `Classical.byContradiction` y `by_cases`. |
| F8 | Nada experimental (`ensures`/`throws`, `vcgen`) como base de un capítulo; a lo sumo en «Para profundizar». |
| F9 | No se llama «constructiva» a ninguna prueba sin haber mirado la salida de `#print axioms`. |
| F10 | Ningún nombre de biblioteca sin comprobar; si no se puede comprobar, se define o demuestra en el libro, o se marca `-- VERIFICAR:`. |
| F11 | Estructura fija de capítulo: objetivos, prerrequisitos, motivación, desarrollo, cajas, ejercicios (5–10, ★ a ★★★), resumen, conceptos introducidos. Soluciones en `F-soluciones-NN.md`. |
| F12 | Markdown GFM sin HTML; matemáticas en LaTeX; reglas con `\frac{}{}`. |
| F13 | Todos los identificadores del código en inglés (Lean, Python y TypeScript); comentarios en español. |

### Ejemplos que recorren el libro

Los ocho ejemplos obligatorios de Curry-Howard aparecen con el mismo nombre en Python, TypeScript (capítulos 1, 4 y 5) y Lean (capítulo 14):

| Nombre | Proposición | Tipo |
|---|---|---|
| `modus_ponens` | $(A \to B) \to A \to B$ | aplicación |
| `swap` | $A \land B \to B \land A$ | intercambio de tupla |
| `or_swap` | $A \lor B \to B \lor A$ | análisis por casos |
| `absurd` | $\bot \to A$ | función desde el tipo vacío |
| `curry`, `uncurry` | $(A \land B \to C) \leftrightarrow (A \to B \to C)$ | currificación |
| `compose` | $(A \to B) \to (B \to C) \to (A \to C)$ | composición |
| `contrapositive` | $(A \to B) \to (\lnot B \to \lnot A)$ | composición con $B \to \bot$ |
| `excluded_middle` | $A \lor \lnot A$ | intento fallido |

Otros hilos: el **evaluador de expresiones** (se construye en el 13, se le da semántica relacional en el 23 y se verifica en el 24) y la **ordenación por inserción** (se programa en el 10 y se verifica en el 24).

## 2. Índice detallado

### Prefacio — `00-prefacio.md`

A quién va dirigido y qué se asume; cómo leer el libro (en orden, tecleando); versión fijada y por qué importa; convenciones tipográficas y significado de cada caja; cómo están organizados el código y las soluciones.

### Introducción — `00-introduccion.md`

Añadida el 26-12-2026 tras la lectura de un revisor externo (sección 7). Sin numerar y sin ejercicios. Tres deseos que Python y TypeScript no cumplen (índice en rango, longitudes iguales, ordenación que ordena); las tres condiciones que organizan el libro (lenguaje total, tipos que hablan de valores, verificador fiable) y qué Parte se ocupa de cada una; los tres deseos en Lean como vista previa; para qué sirve; por qué Lean. Código en `codigo/intro.py` e `intro.ts`. El primer capítulo de cada Parte (1, 6, 14, 19, 22, 24, 26) empieza con una caja «Dónde estamos» que remite a este mapa.

### Parte I — Programas que son pruebas

#### Capítulo 1 — Tipos habitados: la pregunta de Curry-Howard — `01-tipos-habitados.md`

Arranca con dos preguntas de programador: ¿qué significa que un tipo esté habitado? y, si una función genérica compila, ¿qué he demostrado? Sin formalismo todavía: el lector descubre con `swap`, `compose` y un tipo imposible de habitar que las firmas genéricas se comportan como enunciados. Deja planteado qué hay que precisar (qué lógica, qué lenguaje) y por qué Python y TypeScript «hacen trampas».

1. Una firma que solo admite una implementación
2. Tipos habitados y tipos vacíos (`Never`, `never`)
3. Genéricos en Python (PEP 695) y TypeScript; lectura de una firma como enunciado
4. Tres firmas: una con un habitante, una con varios, una con ninguno ($A \to B$, `impossible`, y la conversa); el argumento del tipo vacío; «Para profundizar»: genérico, total, paramétrico
5. Primera señal de alarma: `raise`, bucles infinitos y `Any`; $A \to B$ como piedra de toque (si `impossible` se puede escribir, toda firma está habitada)
6. Qué viene: mapa de la Parte I; nota histórica breve (Curry, Howard, BHK, Gentzen, Church)

#### Capítulo 2 — Lógica proposicional como reglas: deducción natural — `02-deduccion-natural.md`

Cambia la pregunta «¿es verdadera?» (tablas de verdad) por «¿qué cuenta como prueba?». Explica la notación de reglas de inferencia antes de usarla y presenta la deducción natural intuicionista con juicios $\Gamma \vdash A$: introducción y eliminación de $\to$, $\land$, $\lor$, $\top$, $\bot$; $\lnot A$ como abreviatura de $A \to \bot$. Sin programas: solo lógica.

1. De las tablas de verdad a las pruebas; interpretación BHK informal
2. Cómo se lee una regla de inferencia; juicios e hipótesis; contexto $\Gamma$
3. Implicación: introducción (descarga de hipótesis) y eliminación (modus ponens)
4. Conjunción, disyunción, verdadero
5. Falso, ex falso quodlibet y negación
6. Árboles de derivación completos: los ocho ejemplos como derivaciones (salvo el tercero excluido)
7. Rodeos: una introducción seguida de su eliminación (se retoma en el capítulo 4)

#### Capítulo 3 — El cálculo lambda simplemente tipado — `03-calculo-lambda.md`

El lenguaje de programación más pequeño posible. Sintaxis (variables, abstracción, aplicación), variables libres y ligadas, sustitución, β-reducción y formas normales, primero sin tipos y con ejemplos en paralelo con funciones flecha de TypeScript y `lambda` de Python. Después los tipos simples y las reglas de tipado $\Gamma \vdash e : \tau$, extendidas con productos, sumas, unit y vacío.

1. Funciones anónimas: lo que el lector ya conoce
2. Sintaxis, ligadura, α-equivalencia y sustitución
3. β-reducción, forma normal; un término que no termina ($\Omega$)
4. Tipos simples y juicios de tipado; reglas Var, Abs, App
5. Productos, sumas, unit y vacío: reglas de tipado y de reducción
6. Propiedades (enunciadas, no demostradas): preservación de tipos y normalización fuerte; por qué $\Omega$ no tiene tipo

#### Capítulo 4 — La correspondencia — `04-la-correspondencia.md`

El capítulo central de la Parte I. Superpone las reglas del capítulo 2 y las del 3 y muestra que son las mismas, fila a fila: la tabla completa con un ejemplo por fila en Python y TypeScript. Normalización de pruebas = evaluación de programas, con un rodeo eliminado por β-reducción. Sección honesta de limitaciones con «pruebas falsas» que mypy, pyright y tsc aceptan. Cierra describiendo en prosa el papel de la correspondencia en Lean y con la vista previa de `swap`.

1. Las dos columnas, lado a lado: borrar los términos de una regla de tipado
2. La tabla de correspondencias (12 filas)
3. Ejemplos en paralelo: los ocho de la tabla de ejemplos, en Python y TypeScript
4. Disyunción: por qué `A | B` no etiquetada es un modelo imperfecto; `match` con `assert_never`; `switch` con rama `never`
5. Normalización = evaluación: un rodeo y su β-reducción
6. ∀ y ∃: lo que los genéricos no alcanzan (ejemplos informales)
7. Limitaciones: no totalidad, `Any`/`any`, casts, `None`/`null`, `# type: ignore`/`@ts-ignore`; una prueba de falso en cada lenguaje
8. Qué exige Lean para que la analogía sea una correspondencia: totalidad y `Prop` (en prosa)
9. Vista previa: `swap` en Lean, leído símbolo a símbolo

#### Capítulo 5 — Lógica intuicionista y lógica clásica — `05-intuicionista-y-clasica.md`

Por qué no se puede escribir un programa total y genérico de tipo $A \lor \lnot A$ ni de $\lnot\lnot A \to A$, y qué sí se puede ($\lnot\lnot(A \lor \lnot A)$, $A \to \lnot\lnot A$, tercero excluido para proposiciones decidibles concretas). Equivalencias entre principios clásicos. Mención acotada de call/cc. Situación histórica y lecturas recomendadas (Wadler; Sørensen y Urzyczyn).

1. El intento fallido de `excluded_middle`, analizado
2. Lo que significa «o» para un intuicionista: una prueba decide
3. Qué sí es demostrable: doble negación del tercero excluido (con programa)
4. Tercero excluido, doble negación y ley de Peirce: equivalencias (derivaciones)
5. Lo clásico como efecto de control: call/cc, de forma informal
6. Qué hará Lean: constructivo por defecto, clásico como axioma (en prosa; desarrollo en el capítulo 25)
7. Nota histórica y lecturas

### Parte II — Lean como lenguaje de programación

#### Capítulo 6 — Instalación y entorno — `06-instalacion-y-entorno.md`

`elan`, `lake`, VS Code con la extensión de Lean y el Infoview. El archivo `lean-toolchain` y por qué fija la versión. `lake new MiProyecto` (plantilla por defecto: biblioteca más ejecutable, `lakefile.toml`, `lake exe miproyecto`). El proyecto con Mathlib se crea aquí pero no se usa hasta el capítulo 26, con las dos órdenes (la que fija `v4.36.0` y la de la documentación de la comunidad, con su advertencia). Primer archivo: `#eval` y `#check`.

1. Qué se instala: elan, la toolchain, lake
2. Instalar elan; `lean --version`; toolchains y `lean-toolchain`
3. VS Code, la extensión y el Infoview
4. Primer proyecto con `lake new`; anatomía (`lakefile.toml`, `Main.lean`, biblioteca); `lake build`, `lake exe`
5. Primeros pasos: `#eval`, `#check`; cómo leer un mensaje de error
6. Proyecto con Mathlib (para más adelante): `lake +leanprover/lean4:v4.36.0 new MiProyecto math`, `lake exe cache get`, qué queda escrito en `lean-toolchain` y en `lakefile.toml`
7. Escribir símbolos Unicode (remite al Apéndice E)

`main` aparece en la plantilla antes de explicarse `IO`: se trata como caja negra con una explicación mínima («punto de entrada; su tipo se explica en el capítulo 12»).

#### Capítulo 7 — Expresiones, funciones y tipos básicos — `07-expresiones-y-funciones.md`

Todo es una expresión; evaluación estricta; inmutabilidad y pureza y por qué permiten razonar por sustitución. `def`, `fun`, `let`, anotaciones e inferencia, currificación y aplicación parcial, `if` como expresión, `where`, `|>`, `<|`, `(· + 1)`. Tipos básicos y sus sorpresas (resta truncada en `Nat`, literales polimórficos, `Float`). Organización: `namespace`, `open`, `section`, `variable`, `import`. Primera aparición de `sorry` (en los ejercicios) y de la nota sobre `Decidable`.

1. Expresiones y valores; `#eval`, `#check`, `#print`
2. `def`, anotaciones de tipo, inferencia; `Type` como «el tipo de los tipos» (explicación mínima)
3. Funciones: `fun`, varios argumentos, currificación y aplicación parcial
4. `let`, `where`, `if … then … else`; nota: `n < m` es una proposición y Lean debe poder decidirla
5. `|>`, `<|`, `∘`, `(· + 1)`
6. Pureza e inmutabilidad; razonamiento ecuacional
7. Tipos básicos: `Nat`, `Int`, `Float`, `Bool`, `Char`, `String`, `Unit`; interpolación `s!"…"`
8. Organización del código: `namespace`, `open`, `section`, `variable`, módulos e `import`
9. `sorry`: un hueco que el compilador acepta con aviso

#### Capítulo 8 — Datos: estructuras, tipos inductivos y patrones — `08-datos.md`

`structure` (campos, proyecciones, constructor anónimo `⟨…⟩`, `{ s with … }`), `inductive` (enumeraciones, sumas con datos, tipos recursivos), `match` exhaustivo, `deriving Repr, BEq`. Comparación con clases de datos de Python y uniones discriminadas de TypeScript. Lectura lógica breve: estructura ↔ conjunción, tipo suma ↔ disyunción.

1. Estructuras; proyecciones; notación de punto; `{ s with … }`
2. Enumeraciones
3. Tipos suma con datos; constructores
4. `match` y exhaustividad; patrones anidados y comodín
5. Tipos recursivos: una lista y un árbol propios
6. `deriving` (explicación mínima: «pide a Lean que genere código»; las clases llegan en el capítulo 11)
7. Lectura lógica de los datos

#### Capítulo 9 — Recursión y totalidad — `09-recursion-y-totalidad.md`

Recursión estructural sobre `Nat`, listas y árboles; por qué Lean exige terminación y cobertura (conexión explícita con las pruebas falsas del capítulo 4: una función que no termina habita cualquier tipo). `termination_by` con ejemplos que Lean resuelve solo; `partial` y lo que se pierde. Recursión estructural ↔ inducción (anuncio).

1. Recursión estructural; definiciones por ecuaciones (`| 0 => … | n + 1 => …`)
2. Recursión sobre listas y árboles; acumuladores y recursión de cola
3. Qué pasaría sin totalidad: el bucle que demuestra lo falso
4. Cuando la recursión no es estructural: `termination_by`
5. `partial`: la vía de escape y su precio
6. Lectura lógica: función total ↔ prueba válida; recursión ↔ inducción

#### Capítulo 10 — Polimorfismo y funciones de orden superior — `10-polimorfismo.md`

Funciones y tipos genéricos; argumentos implícitos `{α : Type}` (caja «Nuevo concepto»); `Option`, `Prod`, `Sum`, `List`, `Array`; `map`, `filter`, `foldl`; acceso a arrays con `a[i]?` y `a[i]!`. Se programa la ordenación por inserción que se verificará en el capítulo 24.

1. Funciones genéricas; argumentos explícitos e implícitos; `@`
2. Tipos genéricos: `Option`, `Prod`, `Sum`
3. `List`: construcción, patrones, funciones propias y de la biblioteca
4. Funciones de orden superior: `map`, `filter`, `foldl`
5. `Array`: literales, `push`, `a[i]?`, `a[i]!`, iteración; por qué `a[i]` a secas pide una prueba (se retoma en el 21)
6. Ejemplo mayor: ordenación por inserción sobre `List Nat`
7. Lectura lógica: una función polimórfica es una prueba para toda proposición

#### Capítulo 11 — Clases de tipos — `11-clases-de-tipos.md`

El problema: `+` para tipos propios, imprimir con `#eval`, comparar. `class`, `instance`, argumentos de instancia `[…]`, resolución de instancias. `Add`, `ToString`, `Repr`, `BEq`, `Ord`, `OfNat`, `Inhabited`. Qué hace realmente `deriving`. Comparación con `Protocol` de Python e `interface` de TypeScript: la instancia va aparte del tipo y la elige el compilador por el tipo.

1. Sobrecarga sin clases: el problema
2. `class` e `instance`; una clase es una estructura, una instancia es un valor
3. Argumentos de instancia; resolución
4. Clases de la biblioteca: `Add`, `ToString`, `Repr`, `BEq`, `Ord`, `OfNat`, `Inhabited`
5. Instancias que dependen de otras (`[BEq α] → BEq (Tree α)`)
6. `deriving`, de nuevo; `a[i]!` e `Inhabited`
7. Comparación con interfaces y protocolos

#### Capítulo 12 — Efectos: `Except`, mónadas, `do` e `IO` — `12-efectos.md`

Parte de un problema: encadenar operaciones que pueden fallar. Primero a mano con `match` sobre `Option`, luego se extrae el patrón (`bind`), se pasa a `Except` y se presenta `Monad` como la clase que captura ese patrón; `Functor` y `<$>`. Notación `do`, `←`, `let mut`, `for`, `return`. `IO`: por qué los efectos aparecen en el tipo. Programas con `main`, argumentos, `lake build`/`lake exe`; compilación a nativo vía C y borrado de pruebas.

1. Encadenar fallos con `Option`: la escalera de `match`
2. Extraer el patrón: `bind` y `>>=`
3. `Except ε α`: errores con información
4. `Functor` y `Monad` como clases; `<$>`, `pure`
5. Notación `do`: `←`, `let`, `return`; traducción a `>>=`
6. `let mut`, `for`, `if` sin `else`: imperativo solo en apariencia
7. `IO`: efectos en el tipo; `IO.println`, lectura de entrada
8. `def main`; argumentos; construir y ejecutar; qué se compila
9. Analogía parcial con `async`/`await`, y dónde se rompe

#### Capítulo 13 — Mini-proyecto: un evaluador de expresiones — `13-mini-proyecto-evaluador.md`

Un programa completo con `lake`: tipo `Expr` (literales, variables, suma, resta, producto, división), analizador léxico, analizador sintáctico descendente, evaluador `eval : Env → Expr → Except EvalError Int` (división por cero, variable no definida), simplificador de constantes y compilador a una máquina de pila. Bucle de lectura-evaluación en `main`. Se diseña pensando en los capítulos 23 y 24: `eval`, `simplify`, `compile` y `run` son totales y estructurales; el analizador sintáctico es `partial` (ver decisión abierta D3).

1. Diseño: módulos y tipos
2. `Expr` y el evaluador
3. Errores con `Except`
4. Analizador léxico
5. Analizador sintáctico
6. Simplificador y máquina de pila
7. `main`: el programa completo; construir y ejecutar
8. Qué querríamos demostrar (lista de propiedades para el capítulo 24)

### Parte III — Lean como lógica: proposiciones y pruebas como términos

#### Capítulo 14 — La Parte I, en Lean — `14-conectivas-en-lean.md`

Los ocho ejemplos de la Parte I, con los mismos nombres, ahora en Lean y sin trampas. `Prop` (explicación mínima: «el tipo de las proposiciones»; el capítulo 15 profundiza), `theorem`, `example`. `→`, `∧` (`And.intro`, `.1`/`.2`, `⟨_, _⟩`), `∨` (`Or.inl`, `Or.inr`, `match`, `Or.elim`), `True`, `False` (`False.elim`, `nomatch`), `¬`, `↔`. Cada conectiva se muestra con su definición (`#print`): son las estructuras y los tipos inductivos del capítulo 8. El intento fallido del tercero excluido y el mensaje de error real.

1. Proposiciones son tipos; `theorem` es `def`
2. Implicación: `modus_ponens`, `compose`
3. Conjunción: `swap`; `And` es una estructura
4. Disyunción: `or_swap`; `Or` es un tipo inductivo
5. `True`, `False` y `absurd`
6. Negación: `contrapositive`
7. `↔`: `curry` y `uncurry`
8. `excluded_middle`: el intento fallido
9. Normalización, otra vez: `#reduce` sobre una prueba con rodeo
10. `have` y `show` en modo término; `fun ⟨a, b⟩ => …`

Los ejemplos van dentro de `namespace CH`, porque `absurd` y otros nombres ya existen en el núcleo.

#### Capítulo 15 — Universos: `Prop`, `Type` y `Sort` — `15-universos.md`

Motivación: ¿qué tipo tiene `Type`? Paradoja de Girard de forma informal; jerarquía `Sort u`, `Prop = Sort 0`, `Type u = Sort (u+1)`; polimorfismo de universos. Qué distingue a `Prop`: irrelevancia de pruebas definicional e impredicatividad, con motivación para cada una. Consecuencia: borrado de pruebas al compilar. Sitúa a Lean: Cálculo de Construcciones Inductivas con universos, tipos inductivos y cocientes.

1. `#check Type`: una torre
2. Por qué no `Type : Type`
3. `Sort u`, `Prop`, `Type u`; `universe u`
4. Irrelevancia de pruebas: qué dice, por qué se quiere, cómo verla (`rfl`, mínima)
5. Impredicatividad de `Prop`
6. `Prop` frente a `Bool`, primer contacto (se cierra en el capítulo 21)
7. La teoría de Lean en un párrafo; el kernel como verificador de tipos

#### Capítulo 16 — Tipos función dependientes y `∀` — `16-funciones-dependientes.md`

Motivación: una función cuyo tipo de retorno depende del valor del argumento. Tipos dependientes y familias (`Vec α n` propio); tipo Π; `→` como caso particular; `∀` es Π con codominio en `Prop`. Predicados `α → Prop`. Reglas de introducción y eliminación de ∀ como abstracción y aplicación. Argumentos implícitos, ahora entendidos del todo.

1. Familias de tipos: tipos indexados por valores
2. Funciones dependientes: `(x : α) → β x`; regla de tipado
3. `→` es un Π que no usa su variable
4. Predicados y `∀`; ejemplos como términos
5. Igualdades que se cumplen calculando: `rfl` (explicación mínima; el capítulo 18 profundiza)
6. Implícitos e implícitos estrictos; `∀ {α}`
7. Los genéricos de la Parte I, revisitados: cuantificar sobre proposiciones

#### Capítulo 17 — Pares dependientes, subtipos y `∃` — `17-pares-dependientes.md`

Tipo Σ (`Sigma`, `(x : α) × β x`), subtipos (`Subtype`, `{ x : α // p x }`), `Fin n`, y `∃` (`Exists`). Los tres son «un testigo y algo sobre él»; difieren en el universo. Por qué `∃` vive en `Prop` y la restricción de eliminación: no se puede extraer el testigo para computar. `Nonempty` frente a `Inhabited`.

1. Un par cuyo segundo tipo depende del primero: `Sigma`
2. Subtipos: dato más prueba; `Fin n`
3. `∃`: `Exists.intro`, `⟨w, h⟩`, eliminación con `match`
4. Tres variantes, tres universos: tabla comparativa
5. La restricción de eliminación: el mensaje de error y su porqué
6. Eliminación de singleton: por qué `False`, `And` y `Eq` sí pueden eliminar hacia `Type`
7. ∀ y ∃ juntos: ejemplos como términos

#### Capítulo 18 — La igualdad — `18-igualdad.md`

`Eq` como tipo inductivo con un solo constructor, `rfl`. Igualdad definicional (por cómputo: β, δ, ι, η) frente a proposicional. `▸` y `Eq.subst`; simetría, transitividad y `congrArg` demostradas a partir de la sustitución. Por qué `n + 0 = n` es `rfl` y `0 + n = n` no; primera prueba recursiva como término (anuncio de la inducción). `==` frente a `=`. Mención de `HEq`, `propext` y `funext` (se desarrollan en el 25).

1. ¿Qué es una prueba de `a = b`?
2. `Eq` y `rfl`; `#print Eq`
3. Igualdad definicional: lo que el kernel calcula
4. Sustituir iguales por iguales: `Eq.subst` y `▸`
5. `Eq.symm`, `Eq.trans`, `congrArg`
6. Donde `rfl` no llega: `0 + n = n` como función recursiva
7. `=` frente a `==`; `≠`
8. `calc` en modo término

### Parte IV — Tácticas: metaprogramas que construyen pruebas

#### Capítulo 19 — Del término a la táctica — `19-tacticas-basicas.md`

`by`: metas, hipótesis y el Infoview. Cada táctica se presenta junto al término del capítulo 14, 16 o 17 que construye: `intro` (↔ `fun`), `exact`, `apply`, `constructor`, `cases`, `rcases`, `obtain`, `left`/`right`, `exfalso`, `contradiction`, `exists`, `·`, `<;>`, `assumption`. Las tácticas son metaprogramas; el kernel comprueba el término final. `show_term` y `#print` para verlo.

1. El estado de prueba: metas e hipótesis
2. `intro`, `exact`, `apply`, `assumption`
3. `constructor`, `·`; `And` e `Iff`
4. `cases … with`, `rcases`, `obtain`; `left`, `right`
5. `exfalso`, `contradiction`; negación
6. `∀` y `∃` con tácticas: `intro`, `exists`, `obtain`
7. Los ocho ejemplos, con tácticas
8. Qué construye una táctica: `show_term`, `#print`; el kernel como juez
9. Mezclar términos y tácticas; `sorry` y `sorryAx`

#### Capítulo 20 — Reescritura y cálculo — `20-reescritura-y-calculo.md`

`rw [h]`, `rw [← h]`, `rw … at`; lo que hace por debajo (`▸`, `congrArg`). `calc` para cadenas de igualdades y desigualdades. `have`, `show`, `exact`, `subst`, `congr`, `unfold`. Lemas del núcleo sobre `Nat` y `List`: cómo encontrarlos (`#check`, autocompletado, convenciones de nombres).

1. `rw`: reescribir la meta y las hipótesis
2. Errores típicos de `rw` (patrón no encontrado, dirección, `motive is not type correct` mencionado)
3. `calc`
4. `have` y `show`: estructurar una prueba
5. `unfold`, `subst`
6. Buscar lemas en el núcleo; convenciones de nombres
7. Ejemplo mayor: una identidad algebraica sobre `Nat` paso a paso

#### Capítulo 21 — Automatización y procedimientos de decisión — `21-automatizacion.md`

`rfl` como táctica. `Decidable` como clase de tipos: qué significaba aquel `if n < m` del capítulo 7; `Bool` frente a `Prop`; `decide`. `simp` (conjunto de lemas, `simp only`, `simp at`, `@[simp]`, `simp?`), `omega` (aritmética lineal sobre `Nat` e `Int`), `grind`. Para cada una: qué decide, cuándo falla, cómo es el término que genera. Primera aparición de `#print axioms`: la automatización puede introducir axiomas. Se cierra lo pendiente: `a[i]` con prueba de cota y `decreasing_by`.

1. `rfl`, la táctica
2. `Decidable`: definición, instancias, `if` y `decide`; `DecidableEq`
3. `Bool` y `Prop`: coerción, `==` y `=`, `decide`
4. `simp`
5. `omega`
6. `grind`
7. Qué hay dentro: `#print axioms` (explicación mínima de «axioma»)
8. Deudas saldadas: `a[i]` y `decreasing_by`
9. Cuál usar: tabla de decisión

### Parte V — Inducción

#### Capítulo 22 — Inducción como recursión dependiente — `22-induccion.md`

La inducción es la recursión del capítulo 9 con un tipo de retorno dependiente. El recursor `Nat.rec` leído de las dos maneras. La táctica `induction … with`; hipótesis de inducción; `generalizing`. Ejemplos sobre `Nat` (aritmética), `List` (`append`, `reverse`, `length`, `map`) y árboles (`mirror`, tamaño). Inducción estructural frente a recursión en el término; `fun_induction` (por verificar su estado en v4.36.0).

1. De la prueba recursiva del capítulo 18 al principio de inducción
2. El recursor: `Nat.rec`, su tipo, sus dos lecturas
3. La táctica `induction`
4. Inducción sobre listas
5. Generalizar la hipótesis: `generalizing`; lemas auxiliares
6. Inducción sobre árboles
7. Inducción siguiendo la forma de una función
8. Ejemplo mayor: `reverse (reverse xs) = xs` con una implementación propia

#### Capítulo 23 — Proposiciones definidas inductivamente — `23-predicados-inductivos.md`

`inductive … : … → Prop`: una proposición definida por sus reglas de prueba, que son exactamente las reglas de inferencia del capítulo 2. `IsEven` (propio, para no chocar con `Even` de Mathlib), `≤` sobre `Nat` tal como lo define el núcleo, cierre reflexivo-transitivo. Inducción sobre derivaciones e inversión (`cases`). Semántica de paso grande para `Expr` del capítulo 13 y equivalencia con `eval`.

1. Un predicado definido por reglas: `IsEven`
2. Construir derivaciones; `IsEven` frente a una función `isEven : Nat → Bool`
3. Inducción sobre la derivación; inversión con `cases`
4. Familias indexadas: parámetros e índices
5. Relaciones: `Nat.le`; cierre reflexivo-transitivo
6. Las conectivas, otra vez: todo eran tipos inductivos
7. Semántica relacional de `Expr`
8. `eval` es correcta y completa respecto a la semántica

### Parte VI — Verificación de programas y lógica clásica

#### Capítulo 24 — Especificar y verificar funciones — `24-verificacion.md`

Qué es una especificación y qué no demuestra una prueba. Propiedades del evaluador del capítulo 13: `simplify` preserva la semántica; el compilador a la máquina de pila es correcto. Ordenación por inserción del capítulo 10: el resultado está ordenado y es una permutación de la entrada. Verificación extrínseca (teoremas aparte) frente a intrínseca (subtipos). Qué queda fuera: el analizador `partial` y `IO`.

1. Especificaciones: tests, propiedades, teoremas
2. `simplify` preserva `eval`
3. Corrección del compilador a la máquina de pila (generalización de la hipótesis de inducción)
4. Ordenación: definir «ordenada» y «permutación»
5. La ordenación por inserción es correcta
6. Verificación intrínseca: devolver un subtipo
7. Qué confía uno al final: enunciado, kernel, compilador

#### Capítulo 25 — Lógica clásica en Lean — `25-logica-clasica.md`

Vuelve al capítulo 5, ahora dentro de Lean. Los tres axiomas (`propext`, `Quot.sound`, `Classical.choice`); `funext` a partir de cocientes; `Classical.em` como teorema (Diaconescu, idea de la prueba). `Classical.byContradiction`, `by_cases`. `Decidable` frente a lo clásico: `Classical.propDecidable`, `open Classical`. `noncomputable`. `#print axioms` a fondo, con pares de pruebas constructiva/clásica del mismo enunciado y la advertencia sobre `grind` y `omega`.

1. Lo que no pudimos demostrar en el capítulo 14
2. Axiomas en Lean: `axiom`, y los tres del núcleo
3. `propext` y `funext`
4. `Classical.choice` y el teorema de Diaconescu
5. Demostrar por contradicción: `Classical.byContradiction`, `by_cases`
6. `Decidable` frente a `Classical.em`: computar o solo saber
7. `noncomputable`
8. Auditar: `#print axioms`; `sorryAx`; lo que añaden las tácticas automáticas
9. ¿Cuándo importa ser constructivo?

### Parte VII — Hacia la práctica

#### Capítulo 26 — Mathlib — `26-mathlib.md`

Único capítulo con dependencias externas, señalado como tal. Qué es Mathlib y cómo se organiza; el proyecto creado en el capítulo 6; `import Mathlib`. Tácticas que aporta: `by_contra`, `push_neg`, `ring`, `linarith`, `norm_num`, `use`, `ext`. Buscar lemas: `exact?`, `apply?`, `rw?`, documentación, convenciones de nombres. Un ejemplo de matemáticas de principio a fin (propuesta: infinitud de los primos o irracionalidad de $\sqrt{2}$, según lo que compile limpiamente).

#### Capítulo 27 — Cómo seguir — `27-como-seguir.md`

Recursos comentados (para qué sirve cada uno y en qué orden): *Theorem Proving in Lean 4*, *Functional Programming in Lean*, *Mathematics in Lean*, *The Mechanics of Proof*, *The Hitchhiker's Guide to Logical Verification*, *Natural Number Game*, *Software Foundations* en Lean, Nederpelt y Geuvers. Comunidad (Zulip), manual de referencia, cómo actualizar de versión. Sin ejercicios.

### Apéndices

| Archivo | Contenido |
|---|---|
| `A-glosario.md` | Glosario español–inglés de todos los términos del registro |
| `B-tabla-curry-howard.md` | La tabla completa: lógica, cálculo lambda, Python, TypeScript, Lean |
| `C-chuleta-tacticas.md` | Cada táctica: qué hace, término que construye, capítulo |
| `D-chuleta-lenguaje.md` | Sintaxis de Lean frente a Python y TypeScript |
| `E-unicode.md` | Abreviaturas del editor (`\to`, `\and`, `\forall`…) |
| `F-soluciones-NN.md` | Soluciones, un archivo por capítulo (01–26) |

## 3. Grafo de dependencias

«Depende de» lista los capítulos cuyos conceptos se usan directamente (las dependencias transitivas se omiten). Todas las dependencias apuntan a capítulos anteriores.

| Cap. | Introduce | Depende de |
|---|---|---|
| 1 | tipo habitado, tipo vacío, genéricos, firma como enunciado | — |
| 2 | regla de inferencia, juicio, contexto, deducción natural, introducción/eliminación, ⊥, ¬, BHK, rodeo | 1 (motivación) |
| 3 | términos λ, sustitución, β-reducción, forma normal, tipos simples, juicio de tipado, productos/sumas/unit/vacío, normalización fuerte | 2 (notación de reglas) |
| 4 | correspondencia de Curry-Howard, tabla, normalización = evaluación, unión etiquetada, totalidad, consistencia, límites de Python/TS | 1, 2, 3 |
| 5 | lógica intuicionista vs. clásica, tercero excluido, doble negación, Peirce, call/cc | 2, 4 |
| 6 | elan, lake, toolchain, `lean-toolchain`, Infoview, `#eval`, `#check` | — |
| 7 | expresión, `def`, `fun`, `let`, `where`, `if`, currificación, pureza, tipos básicos, `Type` (mínimo), `namespace`/`open`/`section`/`variable`/`import`, `sorry`, nota de decidibilidad | 6; 3 (currificación, β) |
| 8 | `structure`, `inductive`, constructor, `match`, exhaustividad, `deriving` (mínimo), `⟨⟩` | 7; 4 (lectura lógica) |
| 9 | recursión estructural, totalidad, `termination_by`, `partial` | 7, 8; 4 (pruebas falsas) |
| 10 | polimorfismo, argumento implícito, `Option`, `Prod`, `Sum`, `List`, `Array`, orden superior, ordenación por inserción | 8, 9 |
| 11 | clase de tipos, instancia, argumento de instancia, resolución, clases estándar | 8, 10 |
| 12 | `Except`, `bind`, `Functor`, `Monad`, `do`, `←`, `let mut`, `for`, `IO`, `main` | 10, 11; 6 (lake) |
| 13 | evaluador: `Expr`, `eval`, analizadores, `simplify`, máquina de pila | 8–12 |
| 14 | `Prop` (mínimo), `theorem`, `example`, conectivas en Lean, `absurd`, `¬`, `↔`, `have`/`show` en términos | 2, 4, 5 (enunciados); 7, 8, 10 (lenguaje) |
| 15 | universos, `Sort`, irrelevancia de pruebas, impredicatividad, CIC, kernel | 14; 4 |
| 16 | tipo dependiente, familia, Π, `∀`, predicado, `rfl` (mínimo) | 14, 15; 10 (implícitos) |
| 17 | Σ, `Subtype`, `Fin`, `∃`, restricción de eliminación, `Nonempty` | 15, 16; 8, 11 |
| 18 | `Eq`, `rfl`, igualdad definicional/proposicional, `▸`, `congrArg`, `calc` (términos), prueba recursiva | 16, 17; 9 |
| 19 | táctica, meta, `by`, tácticas básicas, `show_term`, `sorryAx` | 14, 16, 17, 18; 6 (Infoview) |
| 20 | `rw`, `calc` (tácticas), `have`, `show`, `unfold`, `subst` | 18, 19 |
| 21 | `Decidable`, `decide`, `simp`, `omega`, `grind`, `#print axioms` (mínimo), `a[i]`, `decreasing_by` | 19, 20; 11 (clases); 7, 9, 10 (deudas) |
| 22 | recursor, principio de inducción, `induction`, `generalizing` | 9, 16, 18, 19–21 |
| 23 | predicado inductivo, índices, inducción sobre derivaciones, inversión, semántica relacional | 22; 2 (reglas); 13 (`Expr`, `eval`) |
| 24 | especificación, corrección de `simplify`, del compilador y de la ordenación; verificación intrínseca | 13, 10, 17, 21, 22, 23 |
| 25 | axiomas, `propext`, `Quot.sound`, `funext`, `Classical.choice`, `Classical.em`, `byContradiction`, `by_cases`, `noncomputable` | 5, 14, 15, 17, 21 |
| 26 | Mathlib, `by_contra`, `ring`, `linarith`, `exact?`… | 6, 19–22, 25 |
| 27 | — | todo |

Archivos de código que un capítulo necesita de otro: el 14 necesita `cap04.py`/`cap04.ts` (para mantener los nombres); el 23 y el 24 necesitan `Cap13.lean`; el 24 necesita además `Cap10.lean` (ordenación) y `Cap23.lean` (semántica).

## 4. Ciclos y tensiones detectados, y su resolución

El grafo anterior es acíclico, pero solo porque los siguientes pares, que tiran en sentidos opuestos, se resuelven con una «explicación mínima ahora, desarrollo después». Cada uno queda anotado aquí para aplicarlo igual en todos los capítulos.

| N.º | Tensión | Resolución |
|---|---|---|
| C1 | `if n < m` (cap. 7) necesita `Decidable` (cap. 21), que necesita clases (11) y `Prop` (14–15). | Fijada (F6): nota de dos líneas en el 7; completo en el 21. |
| C2 | Los ejercicios de la Parte II usan `sorry`, que es un concepto de pruebas. | En el 7 se explica como «hueco de cualquier tipo que el compilador acepta con un aviso». Su lectura lógica (`sorryAx`) llega en el 19 y se audita en el 25. |
| C3 | `Type` aparece en `{α : Type}` (cap. 10) y en `#check` (cap. 7) antes que los universos (15). | En el 7: «`Type` es el tipo de los tipos de datos». Lo que falta (¿qué tipo tiene `Type`?) es justo la motivación del 15. |
| C4 | `#eval` necesita `Repr`/`ToString` (cap. 11) para mostrar valores de tipos propios (cap. 8). | En el 8: `deriving Repr` como «pide a Lean que genere el código para mostrar valores». Completo en el 11. |
| C5 | `a[i]!` exige `Inhabited` (cap. 11) y se usa en el 10. | En el 10 solo sobre tipos concretos (donde la instancia existe sin que el lector la vea) y con una frase que lo avisa; el 11 lo explica. |
| C6 | La plantilla de `lake new` (cap. 6) contiene `def main : IO Unit`, que es del 12. | Caja negra con explicación mínima en el 6; no se modifica `main` hasta el 12. |
| C7 | `Prop` se usa en el 14 antes de explicarse como universo en el 15. | En el 14: «`Prop` es el tipo cuyos habitantes son proposiciones». El 15 se motiva preguntando qué lo distingue de `Type`. Invertir el orden (universos antes que conectivas) dejaría al lector sin ejemplos sobre los que hablar de irrelevancia. |
| C8 | Los ejemplos de `∀`/`∃` (16, 17) necesitan enunciados atómicos, y el natural es `=` (cap. 18). | En el 16, sección 5: `=` y `rfl` con explicación mínima («igualdades que se cumplen calculando»). Los ejemplos de 16 y 17 solo usan igualdades cerradas por `rfl` y predicados definidos en el propio capítulo. Alternativa descartada: adelantar la igualdad al 15½, porque `Eq` es una familia indexada y un ejemplo de `Prop` que elimina hacia `Type`, cosas que se entienden mejor tras 16 y 17. |
| C9 | La inducción es el capítulo 22, pero el 18 necesita mostrar que `0 + n = n` no sale con `rfl`. | En el 18 se demuestra con una función recursiva estructural (cap. 9) cuyo tipo es un `∀` (cap. 16). No se usa la palabra «táctica» ni `induction`; el 22 parte de ese ejemplo. |
| C10 | `termination_by` (cap. 9) genera obligaciones de prueba que son tácticas (19+). | Fijada (F5): solo ejemplos que Lean cierra solo; `decreasing_by` en el 21. Cada ejemplo se comprueba compilando. |
| C11 | `#print axioms` es del 25, pero el 21 debe avisar de que `grind` y `omega` introducen axiomas. | En el 21: explicación mínima («un axioma es una constante que se acepta sin prueba; esta orden lista los que usa un teorema») y los dos ejemplos del encargo con su salida. Completo en el 25. |
| C12 | El analizador sintáctico del 13 no es estructuralmente recursivo y la Parte II no tiene tácticas. | Ver decisión abierta D3. |
| C13 | El capítulo 4 describe el papel de Curry-Howard en Lean sin poder mostrar Lean. | Fijada (F3): en prosa, más la vista previa de `swap`. |
| C14 | La restricción de eliminación (cap. 17) se formula con universos (15) y se aprecia del todo con recursores (22). | En el 17 se explica con `match` y el mensaje de error real; el 22 la reformula con el tipo del recursor de `Exists` en una frase. |
| C15 | Nombres de los ocho ejemplos: `absurd`, `curry` o `swap` ya existen en el núcleo. | En el 14 van dentro de `namespace CH`; al final de cada sección se señala el nombre que tiene en el núcleo el resultado equivalente. |

## 5. Decisiones confirmadas en la Fase 1

Confirmadas por el autor del encargo; ya no están abiertas.

| Id | Decisión |
|---|---|
| D1 | `REGISTRO.md` lista los conceptos planificados con una columna «Estado»; solo las filas `escrito` cuentan como sabidas. |
| D2 | Todos los identificadores del código en inglés (ver F13). Comentarios y mensajes en español. `MiProyecto` se conserva. |
| D3 | El analizador sintáctico del capítulo 13 se escribe con `partial`, y se dice abiertamente. |
| D4 | `codigo/` es un proyecto de Lake (se crea con el primer archivo Lean, en el capítulo 4); el código del capítulo 26 va en `codigo-mathlib/`. |
| D5 | El capítulo 23 usa el `Expr` del capítulo 13 para la semántica relacional. |
| D6 | Ejemplo del capítulo 26: infinitud de los primos, sujeto a que compile contra Mathlib `v4.36.0`. |
| D7 | Predicado inductivo `IsEven` (no `Even`), y `isEven : Nat → Bool` para la función. |
| D8 | El libro dice «Python 3.12 o posterior» y usa solo sintaxis de 3.12; se verifica con 3.13. `TypeIs` (3.13), como mucho, en un «Para profundizar» del capítulo 4. |
| D9 | Entrega: prefacio y capítulos en orden; apéndices A–E al final. |
| D10 | Mathlib (capítulo 26): si en el entorno de escritura no se puede instalar Mathlib con su caché, basta con que el código del capítulo se pueda ejecutar en https://live.lean-lang.org/. En ese caso el capítulo y su autoverificación deben decirlo expresamente: código «no compilado contra Mathlib `v4.36.0`; pensado para ejecutarse en live.lean-lang.org», con la advertencia de que ese sitio usa la versión de Lean y Mathlib que tenga ese día, no necesariamente la del libro. Los nombres de Mathlib no comprobados llevan `-- VERIFICAR:`. |

## 6. Hallazgos al verificar (afectan a capítulos posteriores)

| Hallazgo | Consecuencia |
|---|---|
| `mypy --strict` rechaza toda firma cuyo tipo de retorno sea una variable de tipo que no aparece en los argumentos (`[type-var]`); pyright da un aviso. Afecta a `def impossible[A, B](a: A) -> B` y a `def absurd[A](x: Never) -> A`. | Capítulo 1: `impossible` se escribe solo en TypeScript, y el rechazo de mypy se cuenta en el texto (desde el 26-12-2026; antes el ejemplo era solo `converse`, $(A \to B) \to (B \to A)$, que sí supera la heurística y sigue como segundo ejemplo). Capítulo 4: `absurd` en Python debe escribirse de otro modo (candidato: `def absurd(x: Never) -> Never`, que sirve como cualquier `A` porque `Never` es subtipo de todo); se decide compilando. |
| Con `mypy --strict`, devolver un valor `Any` desde una función genérica da `[no-any-return]`. | La «prueba falsa» con `Any` del capítulo 4 debe pasar por `cast` o por otra vía que se compruebe. |

## 7. Lectura externa de la Parte I y de los capítulos 7–9 (26-12-2026)

Un revisor que programa en C++ y en lenguajes funcionales leyó la Parte I y los capítulos 7 a 9. Sus notas no se conservan aparte: esta sección recoge lo que decían, qué se hizo con cada una y qué queda sin usar. El criterio del autor para los cambios: riguroso pero pedagógico; el lector construye una visión desde arriba, con conceptos generales claros.

### 7.1 Reglas de exposición

Valen para todo el libro desde esta fecha, y están también en `revision/PROCEDIMIENTO.md`.

| Id | Regla | Dónde se aplicó primero |
|---|---|---|
| R1 | El mapa antes que el terreno: las tres condiciones de 4.7 se adelantan a la introducción y se retoman al abrir cada Parte («Dónde estamos») | `00-introduccion.md`; capítulos 1, 6, 14, 19, 22, 24, 26; tabla de las lógicas en 5.7 |
| R2 | El concepto antes que el azúcar sintáctico: primero la forma explícita, después la abreviatura | 9.1: `factorial` con `.zero`/`.succ k` antes que con `0`/`k + 1` |
| R3 | Un ejemplo que junta varios conceptos los nombra, en una lista corta | 9.1 (`power`), 9.2 (`go` de `sumToAcc`) |

### 7.2 Observaciones del revisor y qué se hizo

| Observación | Qué se hizo |
|---|---|
| El principio es muy teórico, «parece un libro universitario matemático». Falta una sección inicial: «nos gustaría poder hacer esto, y esto, y esto; no podemos», con intentos en Python y TypeScript | `00-introduccion.md`: los tres deseos, con salida real de los verificadores |
| Decir al principio que tiene utilidad práctica, más allá de las matemáticas: núcleos de sistemas operativos, criptografía, uso por modelos de lenguaje | Introducción, «Para qué sirve» |
| Nombrar a los parientes (Idris, Coq) y por qué Lean; algo sobre el autor y los logros | Introducción, «Por qué Lean» |
| $A \to B$ aparece casi como una nota «y es la clave»; puede ser el hilo del capítulo 1 | Capítulo 1: `impossible` en la motivación, en 1.4 y en 1.5; ejercicio 1.9; frase de vuelta en 4.6 |
| Genérico y paramétrico no son lo mismo; las plantillas de C++ son genéricas y no paramétricas | 1.4, «Para profundizar» (genérico, total, paramétrico), con tabla y un ejemplo en Python; C++ solo en prosa; el nombre «parametricidad», en 5.1 |
| La lógica intuicionista tiene como aplicación la computación: «construir algoritmos de demostración con piezas componibles». Conviene un ejemplo | 2.1 (una frase) y 5.2 (la prueba constructiva de «toda lista tiene una ordenada» es un algoritmo de ordenación) |
| «La diferencia entre lógica proposicional y de primer orden con la intuicionista es la clave» (línea ambigua) | Leída como dos ejes: qué se puede enunciar y qué cuenta como demostración. Tabla 2×2 en 5.7 |
| A quien le interese la diferencia entre suma con etiqueta y unión le interesarán los sistemas de tipos basados en conjuntos (Elixir) | 4.5, «Para profundizar» |
| Muy importantes: la definición de proposición decidible (5.2) y la intuición «no hay que elegir bando» (5.6) | Sin cambio en su sitio; la segunda se cita además en la introducción |
| `1 / 0 = 0` y `7 - 9 = 0`: «un clásico, peligroso» | 7.7: cómo se convive con ello (`Int`, `Option`, la prueba de que el divisor no es cero) y dónde está el riesgo |
| El capítulo 9 «empieza muy duro y ni se nota». El patrón `k + 1` tiene «mucha magia»: destacarlo comparándolo con la solución habitual | 9.1 reordenada; contraste con `factorial(n - 1)` en Python |
| La definición de recursión estructural «es vital, pero no está bien explicada»; ayudaría el ejemplo con tipos inductivos además de con `k + 1`. «El azúcar sintáctico es muy bueno una vez entiendes el concepto; antes, solo dificulta» | 9.1: definición de «parte de un valor», definición nueva y tabla de casos; de aquí sale R2 |
| «`power` recibe dos parámetros»: no exactamente, por la currificación; el ejemplo mezcla recursión estructural, currificación y patrones inductivos | 9.1: desglose en tres puntos y `#check power 2`; de aquí sale R3. En 7.3 se declara que «función de dos argumentos» es una manera de hablar |
| La recursión de cola no es explícita ni se puede exigir; un cambio pequeño la quita sin aviso | 9.2: advertencia. Comprobado en v4.36.0: no hay ninguna anotación para exigirla |

Con R2 y R3 se repasaron además los capítulos 7, 8 y 10 (26-12-2026). Lo corregido: un `Bool` como condición de `if` y la precedencia de `|>` (7); el patrón anidado con `Segment.mk (Point.mk …)` antes que con `⟨…⟩` y la advertencia sobre constructores sin punto (8); `Prod` declarado antes que sus abreviaturas, la precisión de la notación de punto (`primes.map f` es `List.map f primes`) y la precedencia de `::` (10). 

Los capítulos 11 a 27 se repasaron con las mismas reglas el 26-12-2026 (un informe por capítulo, cada hallazgo comprobado en Lean antes de aplicarlo; el 27 no necesitó cambios). Lo de más peso:

| Cap. | Qué se corrigió |
|---|---|
| 11 | Tres búsquedas de instancia en `combineAll`, no dos; `ltOfOrd` tiene un argumento de instancia; «receta» e «instancia» reconciliadas; `nat_lit` |
| 12 | `try … catch` con su `match` explícito; `if` sin `else` es `else pure ()`; `Id` frente a `Option` en `firstNegative?`; mensajes de error que no correspondían al código del texto |
| 13 | `let (a, b) ← …` explicado antes del bloque `mutual`; `Env` como nombre de un tipo; «no hay piezas nuevas» |
| 14 | `⟨a, b⟩` y `.1`/`.2` anunciados antes de `And`; la implicación sí viene con el lenguaje; condición de `partial def` |
| 15 | Dos numeraciones de «piso»; `imax` con los niveles de `Sort`; qué deduce Lean en cada `idSort …` |
| 16 | `Vec.cons` ya era una función dependiente; `∀ x y` es `∀ x, ∀ y`; criterio de los argumentos implícitos |
| 17 | `Sigma` y `Exists` nombrados antes de usar su notación; por qué Lean descarta solo el caso `k < 0`; «`∃` no tiene proyecciones» acotado |
| 18 | `▸` sobre datos con su `match`; `bits 5 = 3` es cosa del elaborador y no del kernel; ejemplo de `Vec.cast` sin `.symm` |
| 19 | `exists w` cierra con `trivial`; `left`/`right` táctica frente a etiqueta; guion de `not_ex_iff` explicado |
| 20 | `rw [f]` con una función recursiva (ejemplo `sumTo`); qué demuestra el `show`; orden de búsqueda de `rw` |
| 21 | `omega` no es un procedimiento de decisión completo; `gcdBeq` con `decreasing_by`; límite real de `decide` (200 casos, no 100); `a[i]'h` |
| 22 | Caso `nil` que no sale por `rfl`; `halve` y `Nat.brecOn`; constructores impresos con notación de punto |
| 23 | Argumentos implícitos en las alternativas; `cases` también falla; criterio parámetro/índice; `<` definido |
| 24 | `SortedList.ofList` solo garantiza media especificación; `simp` con los cuatro nombres de `Except`; `evaluate_eq` con `show` y `rw` |
| 25 | Diaconescu: `u = v` por irrelevancia de pruebas; `Classical.choose` a partir de `Classical.choice` (`rootSub`); `by_cases` abre `Classical`; `noncomputable` |
| 26 | `ℝ` es `Real`; la tabla de nombres; `use` sobre `ℕ` y sobre `ℝ`; los reales «no se ejecutan», matizado |

Queda sin tocar un desajuste anterior a esta revisión: el bloque del ejercicio 13.7 (`NegExpr`) no aparece literalmente en `codigo/Cap13_Ejercicios.lean`.

### 7.3 Observaciones que no cambian el texto

El revisor las anotó como opinión sobre el lenguaje, no sobre el libro: la currificación cuesta buenos mensajes de error; la notación de punto y las tuberías le gustan («aunque no componen»); los literales polimórficos no siempre convienen (compárese con OCaml); la inferencia de tipos no es completa; `Float` es IEEE 754, bueno para el rendimiento y peligroso; el tipo de la función va mezclado con los parámetros, y Lean tiene otra forma de escribirlo (ya se enseña en 9.1); la sintaxis le parece muy clara para esto. Una frase sobre cómo construye Rust los tipos «específicos» quedó cortada en la nota.

### 7.4 Pendiente y material sin usar

- **12.7, «Para profundizar», opcional y sin escribir.** El revisor: la mónada `IO`, como en Haskell, se llama función pura «pero no lo parece», y los lenguajes funcionales recientes exploran otros diseños de efectos. Cabría un párrafo que los nombre.
- **`impossible` en C++, con código.** El libro lo cuenta en prosa. La versión con código: una plantilla `template <class A, class B> B impossible(A a)` que, con `if constexpr`, devuelve `a` si `A` es convertible a `B`, `B{}` si `B` se puede construir por omisión, y lanza una excepción en otro caso. Enseña las tres maneras de habitar la firma: no volver (`throw`, `std::abort`), mirar los tipos (`if constexpr`, especializaciones, `std::is_…`) y forzar la memoria (`reinterpret_cast`, `std::bit_cast`). Los `concepts` de C++20 limitan con qué tipos se usa una plantilla, pero no le impiden mirarlos. No se incluye porque el libro no usa C++ (regla F3).
- **Tabla de parametricidad por lenguaje**, tampoco incluida: Haskell, casi del todo (`seq` es una excepción menor); Scala y Java, en parte (`isInstanceOf`/`instanceof` y las conversiones forzadas la rompen); C++, no.
- **La parametricidad no es necesaria para la consistencia.** Un sistema puede analizar por casos un universo de códigos de tipos y seguir siendo consistente; `impossible` sigue sin poder escribirse porque tendría que valer también para el tipo vacío. El capítulo 1 usa ese argumento, pero no menciona los universos de códigos.
- **Longitud.** Tras estos cambios superan las 8.000 palabras sin código del encargo los capítulos 7 (8.759), 9 (9.301), 11 (8.162), 12 (8.560), 13 (8.579), 14 (9.039), 16 (8.726), 17 (9.199) y 18 (8.908); 2, 4 y 5 ya las superaban, igual que 12 a 14 y 16 a 18 antes del repaso.

## 8. Cotejo con «The Curry–Howard Game» (26-12-2026)

Se estudió el repositorio `jserranohidalgo/curry-howard-game` (v0.4.0; el código fuente no está publicado: se leyeron la especificación, el historial y el texto de las charlas) para ver qué aportaba al libro desde el punto de vista pedagógico o conceptual. Su primer juego usa las once reglas del capítulo 2 y los ejemplos con nombre del libro.

### 8.1 Lo que el libro ya tenía, y se deja como está

Reglas de introducción y eliminación como constructores y destructores (4.2, 4.3); normalización = reducción (2.7, 4.3, 14.9); filas sin regla de $\top$ y $\bot$ (2.5); las tres clases de fórmula (2.6, ejercicio 5.1); lógica clásica y continuaciones (5.5); «no demostrable» no es «falso» (2.6).

El juego refuta agotando la búsqueda y cortando ciclos por «pregunta repetida». El libro no lo adopta: eso solo es una demostración apoyado en la normalización, y 2.6 y 2.7 lo dicen con más rigor. Fuera de alcance: cálculo de secuentes, lógica lineal, modos de ayuda, reloj, tutor.

### 8.2 Lo que se incorporó

| Idea | Dónde | Qué se hizo |
|---|---|---|
| Pasos reversibles y decisiones | 2.6, ejercicio 2.10, 19.4, 19.7, C.1 | Recuadro y tabla en 2.6: la receta de búsqueda pasa a ser consecuencia de un concepto. Las pruebas, en el ejercicio 2.10. En 19.7, la misma tabla con tácticas, tras el intento fallido de `excluded_middle` |
| El término se construye con huecos | 4.1, 14.10, 19.1 | Tabla de `swap` en cinco pasos y definición de hueco en 4.1; `_` en 14.10 con el mensaje real de Lean; frase de enlace en 19.1 |
| Razonamiento hacia delante | 20.4, 19.2 | Recuadro en 20.4 con `compose` en los dos sentidos. 20.1 ya lo nombraba en una frase, con `rw … at`; faltaban el recuadro, el ejemplo y la entrada del glosario |
| Lo que vio Curry | ejercicio 4.10, 5.7 | $\mathsf{K}$, $\mathsf{S}$ y los axiomas de Hilbert, como ejercicio con solución y código |
| El juego como práctica | 5.7 | Entrada en las lecturas, con dos avisos |

### 8.3 Desviaciones respecto de lo previsto

- En 5.7, el segundo aviso sobre el juego no es el de la notación de su vista en Lean (`×`, `⊕`, `Empty`), que un lector de la Parte I no puede aprovechar, sino el de las refutaciones.
- La fila de `omega` del apéndice C no se tocó: dice «decide», igual que la definición de 21.5. Solo se alineó la de `linarith` con 26.4.
- El texto añadido a los capítulos 2 y 4 es más largo de lo estimado: unas 250 y 330 palabras, sin contar los ejercicios. Quedan en 10.832 y 12.912 palabras sin código.
- `k_combinator` produce un aviso de pyright («`TypeVar "B" appears only once`»), que la solución explica. No es un error.
- El ejercicio 2.10 es de dos estrellas y va detrás de dos de tres, para no renumerar.

