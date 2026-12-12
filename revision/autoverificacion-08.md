# Autoverificación — Capítulo 8 (Datos: estructuras, tipos inductivos y coincidencia de patrones)

Archivo de trabajo; no forma parte del libro.

Entorno de la verificación: Linux x86_64, elan 4.5.0, toolchain `leanprover/lean4:v4.36.0` (Lean 4.36.0, commit 611c117), Python 3.13.18, mypy 2.3.1, pyright 1.1.414, TypeScript 6.0.2, Node 22. Sin interfaz gráfica.

## 1. Orden de exposición

Términos, símbolos y construcciones nuevos, y dónde se explican:

| Elemento | Sección |
|---|---|
| `structure … where`, campo; aclaración de que este `where` no es el de 7.4 | 8.1, bajo el primer bloque |
| `deriving Repr` (lectura de una frase: «genera el código para mostrar valores») | 8.1, mismo párrafo; completo en 8.6 |
| `{ x := …, y := … }`; error `Fields missing` | 8.1 |
| proyección `Point.x`, `p.x` como caso de la notación de punto | 8.1 |
| constructor `Point.mk`; constructor anónimo `⟨…⟩` (`\<`, `\>`); error de tipo esperado desconocido | 8.1 |
| `def Point.f` sobre estructuras (ya en el registro, 7.8) | 8.1 |
| `{ s with … }`, con rutas | 8.1 |
| tipos nominales (`Point` frente a `Velocity`) | 8.1 |
| `inductive … where`, constructor, tipo inductivo, enumeración | 8.2 |
| `.south` (nombre con punto inicial) | 8.2 |
| `match … with`, alternativa, patrón, `=>` en alternativas | 8.2 |
| `Bool.true`, `Bool.false` | 8.2 |
| tipo suma; constructores con argumentos; variables de patrón; `_` como argumento sin nombre | 8.3 |
| regla de cálculo de `match` | 8.3 |
| exhaustividad, `Missing cases` | 8.4 |
| comodín como patrón completo; `\| p \| q =>`; `Redundant alternative`; aviso de constructor sin punto | 8.4 |
| `match a, b with`; literales como patrones; patrones anidados; `⟨…⟩` como patrón | 8.4 |
| tipo recursivo; `MyList`, `Tree`; por qué «inductivo» | 8.5 |
| función recursiva (`MyList.length`), anunciada como adelanto | 8.5 |
| `Nat.zero`, `Nat.succ` | 8.5 |
| «kernel», ocurrencia no positiva | 8.5, solo en «Para profundizar» |
| `deriving`, `Repr`, `BEq`, `deriving instance … for`, igualdad estructural | 8.6 |
| tipo sin constructores, `nomatch` | 8.7 |

Del registro se toman: `def`, `fun`, `let`, `if`, tipos básicos, notación de punto, `namespace`/`open`, `#eval`/`#check`/`#print`, `s!"…"`, `sorry`, adscripción `(e : T)`, conversión `Nat` → `Int` (cap. 7); `Unknown identifier` (cap. 6); producto, suma, $\mathsf{case}$, inyecciones, $\mathbf{0}$, `Left`/`Right`/`Either`, advertencia sobre tipos recursivos de Python/TS (cap. 3); reglas de ∧, ∨, ⊥ y derivaciones de `swap`/`or_swap` (cap. 2); ejercicio 1.1 (en una solución).

Dudas honestas:

- **Dependencia del capítulo 4, escrito a la vez.** Los prerrequisitos y 8.3–8.4 citan la «unión discriminada» y la rama final `assert_never`/`absurd` del capítulo 4. Al terminar, `04-la-correspondencia.md` ya existía y se cotejó con él (sección 4.5 y sus filas del registro): los nombres coinciden. El código del capítulo 8 no usa `assert_never`.
- `deriving Repr` aparece en el primer bloque (8.1) y se explica de verdad en 8.6. Es la resolución que PLAN.md da a C4; la frase de 8.1 basta para leer el código.
- `match` se introduce en 8.2 (forma básica), no en 8.4 como dice el plan; ver «Desviaciones».
- Los mensajes reales contienen `lean.redundantMatchAlt`, `x✝`, `Float.ofModel`, `kernel`, `Hint`: se leen operativamente, sin explicar qué son.
- `MyList.headOr` y `Tree.rootOr` reciben un valor de reserva porque `Option` es del capítulo 10; el texto lo dice.

## 2. Lean

- `lake build` en `codigo/` (con `Cap08`, `Cap08_Ejercicios` y `Cap08_Soluciones` añadidos a `roots`): `Build completed successfully (22 jobs)`.
- `lean Cap08.lean` y `lean Cap08_Soluciones.lean`: 0 errores, 0 avisos. Todas las salidas de `#eval`, `#check` y `#print` escritas en los comentarios y en el `.md` se han cotejado con la salida real.
- `lean Cap08_Ejercicios.lean`: 16 avisos `declaration uses sorry` y nada más.
- `sorry` solo aparece en `Cap08_Ejercicios.lean` (y en el enunciado de los ejercicios). No hay ningún `-- VERIFICAR:`.
- Nombres de biblioteca usados: `Float.sqrt`, `Nat.succ`, `Nat.zero`, `Bool.true`, `Bool.false`, `Point.mk` (generado); todos pasan por `#check`/`#print` en el archivo.
- Los mensajes de error del capítulo (10 bloques `text`, más los citados en línea) y los 4 de las soluciones vienen de ejecuciones reales, cada uno en un `Pruebas.lean` con el contexto mínimo; los números de línea son los de ese archivo de prueba. En `Fields missing`, en el aviso del constructor sin punto y en los mensajes de las soluciones se reproduce solo una parte del mensaje, y el texto o el comentario del archivo lo dicen (se omiten un `Hint` con caracteres de subrayado, una `Note` sobre cómo desactivar el aviso y el prefijo `archivo:línea:columna`).
- Sin tácticas, sin `theorem`, sin `=` proposicional. No se afirma que nada sea constructivo.
- Comprobación con script: los 84 bloques de código de `08-datos.md` y los 13 de `F-soluciones-08.md` aparecen literalmente (descomentados o comentados) en los archivos de `codigo/`. La única excepción es el bloque `text` de 8.3 con la cadena de igualdades de `door.area`, que es un razonamiento a mano y no una salida.

## 3. Python y TypeScript

- `mypy --strict cap08.py cap08_ejercicios.py`: `Success: no issues found in 2 source files`. `pyright`: `0 errors, 0 warnings, 0 informations`. `python3 cap08.py` y `python3 cap08_ejercicios.py` producen las salidas anotadas.
- `tsc --strict --noEmit --target es2022 cap08.ts`: sin errores. Ejecutado con `node --experimental-strip-types`; las salidas coinciden con las anotadas.
- Errores esperados comprobados descomentando el bloque: mypy `Property "x" defined in "Point" is read-only [misc]` y `Missing return statement [return]`; tsc `TS2540` y `TS2366`; `AssertionError` y `ValueError: figura desconocida: cirle` al ejecutar.
- No hay `cap08_soluciones.py` ni archivos `.ts` de ejercicios: el único ejercicio con Python (8.5) da un enunciado en Python y pide la solución en Lean.

## 4. Elementos obligatorios

- Motivación: «Datos que no deberían existir» (`LooseShape`).
- Ejemplo trabajado completo: «Figuras con etiqueta y posición», al final de 8.4.
- Advertencias: `⟨…⟩` sin tipo esperado (8.1); los datos de un tipo suma no se leen con punto (8.3); mensajes de `Missing cases` con `Float`/`String` (8.4); constructor sin punto es una variable (8.4).
- Ejercicios: 8, de ★ a ★★★, con solución en `F-soluciones-08.md` y `Cap08_Soluciones.lean`.
- Comparaciones con Python y TypeScript: 8.1, 8.2, 8.3, 8.4 (exhaustividad), 8.5, 8.6 (`@dataclass` genera `__repr__`/`__eq__`).

## 5. Analogías y resultados formales

- Analogía, marcada con caja «Intuición»: toda la sección 8.7 (estructura ↔ ∧, suma ↔ ∨, sin constructores ↔ ⊥). El texto dice que se convertirá en definiciones en el capítulo 14 y la Parte III; esa promesa se apoya en PLAN.md (14.3, 14.4).
- Descripciones del lenguaje, no teoremas: «todo valor de un tipo inductivo está hecho con exactamente un constructor»; la regla de cálculo de `match`; «`structure` es en esencia un `inductive` de un constructor». Se enuncian como propiedades de Lean, sin demostración.
- Afirmado sin demostrar, en «Para profundizar»: que con tipos como `Bad` se puede reconstruir la autoaplicación. Es cierto para la familia de tipos con ocurrencias negativas; para ese `Bad` concreto (`Bad → Nat`) la contradicción es un argumento diagonal más largo, que el texto no da. La frase dice «con tipos de esta clase», no «con este tipo».
- La cuenta de habitantes (producto multiplica, suma suma) está en el ejercicio 8.7 como hecho combinatorio.

## 6. Pasaje más difícil

La Advertencia de 8.4 sobre el constructor sin punto: mezcla tres cosas (patrón-variable, espacio de nombres abierto dentro de `def Direction.f`, y un mensaje con `x✝`). Es comprensible sin fuentes externas, pero es densa. El segundo candidato es 8.6: el lector ve que `#eval` muestra un tipo sin `deriving Repr` y luego falla con otro; el texto lo explica tal como se comporta v4.36.0.

## 7. Markdown

Un solo `#`; secciones `## 8.1`–`## 8.7` y `###` debajo, sin saltos de nivel; sin HTML (comprobado: no hay `<` fuera de código); 84 bloques, todos cerrados y con etiqueta `lean`, `python`, `typescript` o `text`. 7.300 palabras sin contar código (incluye enunciados de ejercicios).

## 8. `#eval` y `main`

Todos los `#eval` del capítulo muestran su salida en un comentario, en la misma línea o debajo. Los de las plantillas de ejercicios van comentados con su salida esperada. No hay programas con `main`.

## Desviaciones del plan y avisos para capítulos posteriores

- **`match` se adelanta a 8.2** (forma básica, sobre enumeraciones) y sigue en 8.3 (patrones con datos). 8.4 queda como «`match` a fondo»: exhaustividad, comodín, redundancia, varios valores, literales, patrones anidados. Motivo: sin `match` no se puede hacer nada con una enumeración, y así cada forma de tipo se presenta con su manera de construir y de usar. Reflejado en REGISTRO.md.
- **C4 no es del todo como la preveía el plan.** En v4.36.0, `#eval` muestra valores de un tipo propio *sin* `deriving Repr`: intenta derivar la instancia él mismo. Falla cuando el tipo contiene otro tipo propio sin `Repr` (`could not synthesize a Repr or ToString instance`), y `repr`, `s!"{…}"` y un `deriving Repr` del tipo contenedor fallan siempre. El capítulo pone `deriving Repr` en todos los tipos y cuenta esto en 8.6. **Capítulo 11**: debe explicar `Repr`/`BEq` de verdad, y que `s!"{p}"` pide `ToString`, no `Repr` (no se ha dicho).
- **Hallazgo (mensajes ilegibles).** `Missing cases` sobre un constructor con argumentos `Float` o `String` imprime la representación interna (`(rectangle (Float.ofModel (Float.Model.mk (UInt64.ofBitVec …`, `(Token.word (String.ofByteArray …`). Con argumentos `Nat` o de otros tipos inductivos sale limpio (`(Token.number _)`, `(Nat.succ (Nat.succ _))`), y con enumeraciones también (`south`, `west`). Los capítulos 9, 10 y 13 deberían mostrar el error de casos que faltan con tipos sin `Float`/`String` en los constructores, o avisar como hace 8.4.
- **Hallazgo.** Dentro de `def T.f`, el espacio de nombres `T` está abierto: los constructores de `T` se pueden escribir sin punto y los mensajes de error los nombran sin prefijo. Fuera, un constructor sin punto en un patrón es una variable (error `Redundant alternative` más aviso `linter.constructorNameAsVariable`). El libro escribe siempre `.constructor` en patrones; conviene mantenerlo.
- **Hallazgo.** Un literal `Float` se acepta como patrón (`| ⟨0, 0⟩ => …` sobre `Point` compila). No está en el texto; mejor no usarlo.
- **Hallazgo.** `Void` ya existe en la biblioteca (es otra cosa: `Type → Type`); el tipo sin constructores del capítulo se llama `Impossible`. `Empty` (el de la biblioteca) y `False` no se han presentado.
- **Capítulo 9.** Tiene a su disposición, definidos en 8.5 y en `codigo/Cap08.lean`:
  - `inductive MyList where | nil | cons (head : Nat) (tail : MyList)`, con `MyList.isEmpty`, `MyList.headOr`, y **`MyList.length` ya definida** (recursiva, con `match`, presentada como adelanto sin explicar por qué Lean la acepta);
  - `inductive Tree where | leaf | node (left : Tree) (value : Nat) (right : Tree)`, con `Tree.rootOr` y `Tree.leftChild`; ninguna función recursiva sobre árboles;
  - `Nat.zero`/`Nat.succ` presentados; los patrones `0` / `n + 1` y la definición por ecuaciones **no** (`match n with | 0 => … | _ => …` sí).
  - 8.4 promete que el capítulo 9 «vuelve sobre [la exhaustividad] y sobre lo que se rompería sin ella», y 8.5, que explica por qué Lean acepta `MyList.length` «que se llama a sí misma sobre un trozo de su argumento, y qué ocurre con las que no son así».
  - Los módulos de `codigo/` no se importan entre sí: si `Cap09.lean` quiere `MyList` y `Tree`, puede hacer `import Cap08` o repetir las declaraciones (los archivos de ejercicios las repiten).
- **Capítulo 10.** `MyList` y `Tree` son monomórficos (de `Nat`); 8.5 promete que el 10 enseña a definir «la lista de elementos de un tipo cualquiera» y presenta la de la biblioteca, y que da «un tipo para los resultados que pueden faltar» (`Option`) como alternativa a `headOr`. `NatAndString`/`NatOrString` (8.7) son las versiones concretas de `Prod`/`Sum`. No se han usado tuplas `(a, b)` ni `×`.
- **Capítulo 13.** No se ha usado el nombre `Expr`. El ejemplo mayor es `Shape`/`Figure`.
- **Capítulo 14.** 8.7 promete que ∧ y ∨ «están definidas exactamente así, con una estructura y un tipo inductivo de dos constructores». `nomatch` ya está presentado (sobre `Impossible`), y `⟨…⟩` como constructor y como patrón.
- **Capítulo 15.** «kernel» solo se nombra en un «Para profundizar» (8.5), con remisión al 15.
- **No presentado** (queda para quien lo necesite): valores por omisión en campos; `structure … extends`; parámetros de tipo; `if let`; `fun | pat => …`; definición por ecuaciones; `match h : e with`; `Option`; tuplas; `Ord`, `Hashable`, `DecidableEq`, `Inhabited` como clases derivables; `=` proposicional.
- No se ha tocado ningún otro capítulo ni PLAN.md. En `codigo/lakefile.toml` solo se han añadido tres entradas al final de `roots`. En REGISTRO.md solo se han sustituido las 7 filas planificadas del capítulo 8 por 19 filas `escrito`.
