# Autoverificación del capítulo 12

Archivo de trabajo; no forma parte del libro. Corresponde a `12-efectos.md`, `F-soluciones-12.md` y al código `codigo/Cap12*.lean`, `codigo/cap12.py`, `codigo/cap12.ts` y `codigo/cap12-pedidos/`.

## 1. Orden de exposición

Términos, símbolos y nombres nuevos, con la sección donde se explican (antes de usarse o en la prosa inmediata al bloque):

| Elemento | Sección |
|---|---|
| `List.lookup` | motivación, bajo el primer bloque |
| escalera de `match`; `andThen` | 12.1, 12.2 |
| `Option.bind`, `>>=` («bind») | 12.2 |
| `Except ε α`, `.ok`, `.error`, letra `ε` (`\e`) | 12.3, caja «Nuevo concepto» |
| `OrderError`, `Except … Unit`, `Except.bind` | 12.3 |
| constructor de tipos; clase sobre `Type → Type` | 12.4, caja «Nuevo concepto» |
| `Functor`, `Functor.map`, `<$>` | 12.4 |
| mónada, `Monad`, `pure`, `bind` | 12.4, caja «Definición» |
| `List.mapM` | 12.4 |
| `LawfulMonad` y las leyes | 12.4, «Para profundizar» (prescindible) |
| `do`, `let x ← e` (`\l`, `<-`), paso suelto, `return`, azúcar sintáctico | 12.5, lista y caja «Definición (Traducción de `do`)» |
| `(← e)` | 12.5 |
| `throw`, `try … catch` con alternativas | 12.5 |
| `let mut`, `x := e`, `for … in … do` con patrón | 12.6 |
| `Id`, `Id.run` | 12.6 (tras el mensaje real que lo sugiere) |
| `if` sin `else`, ramas como bloques, `return` anticipado; `break`, `continue`, `while` (nombrados) | 12.6 |
| `String.toList`, `String.ofList` | 12.6 |
| efecto, `IO α`, acción | 12.7, caja «Nuevo concepto» |
| `IO.println`, `IO.print`, `IO.eprintln`, salida estándar y de errores | 12.7 |
| `IO.Error`, `IO.userError`, `try … catch e =>` en `IO` | 12.7 |
| `IO.getStdin`, `IO.FS.Stream`, `getLine`, entrada estándar, `lean --run`, `trimAscii`, `.toString` | 12.7 |
| `IO.RealWorld`, `EIO` | 12.7, «Para profundizar» |
| tipos de `main`, `UInt32`, código de salida, argumentos | 12.8 |
| `String.splitOn`, `\n`, `String.isEmpty`, `summary ← acción`, anotación en `let mut x : T` | 12.8 |
| `echo $?`, redirecciones `<` y `2>`, Ctrl+D | 12.8 (se describen al usarlas) |
| compilación a C, borrado de tipos y de pruebas | 12.8 |
| `Promise`, `then`, `async`/`await`, corrutina | 12.9 (el lector las conoce; se glosan) |

Tomados del registro: `Option`, `none`/`some`, `Option.getD`, `String.toNat?`, `×`, patrones de pares, `⊕`, `List`, `Array`, `push`, `List.range`, `filter`, `foldl`, `match`, `structure`, `{ s with … }`, `inductive`, `deriving Repr`, `class`/`instance`/`[C α]`/`#synth`, `ToString`, `OfNat`, `Monoid.empty` (método sin argumento), `fun`, `fun _`, `let`, `let x := v; e`, `if`, `≤`, `!=`, `(· + 1)`, `s!"…"`, `Unit` y `()`, `Char.isDigit`, `String.push`, ocultación de nombres, pureza, razonamiento ecuacional, acumuladores, `partial`, `termination_by` (solo citado), `a[i]` con prueba (solo citado), `Impossible`, `lake new`/`build`/`exe`, `lakefile.toml`, `[[lean_exe]]`, los pasos `:c.o`.

Recorrido hecho en orden, texto y código. Puntos que revisé con más cuidado:

- `>>=` se usa en 12.2 y 12.3 como «el operador de `Option.bind`/`Except.bind`» antes de decir, en 12.4, que es el método de una clase. Es deliberado (el plan lo pide así: primero el patrón, luego la clase); 12.3 termina señalando que es el mismo operador y 12.4 arranca de ahí.
- `pure` no aparece hasta 12.4 (`lineCostBind` termina en `.ok (…)`).
- `throw` y `checkStock` con `if` sin `else`: no se usa `if` sin `else` antes de 12.6.
- `Id.run` no aparece en ningún bloque antes de explicarse.
- El `main` de `Saludo.lean` (12.7) va antes de la sección de `main` (12.8). El lector conoce `main` como «lo que se ejecuta» desde 6.4, y 12.7 ya ha explicado `IO Unit` y `do`; 12.8 añade los otros tipos y los argumentos.
- En las plantillas de ejercicios: `l[0]?` (10.3), `String.splitOn` (12.8), `String.toInt?` (se nombra en el enunciado 12.8; es la análoga de `toNat?`), `'0'.toNat` (`Char.toNat`, 7.7), `!c.isDigit` (7.7).

## 2. Lean

- Toolchain: `Lean (version 4.36.0, x86_64-unknown-linux-gnu, commit 611c117b…, Release)`, lake de esa toolchain.
- `cd codigo && lake build`: `Build completed successfully (60 jobs)` (incluye los módulos de los demás capítulos presentes en `roots` en ese momento). Solo avisos `declaration uses sorry` de los archivos de ejercicios.
- `lean Cap12.lean`: sin errores ni avisos. Un script compara cada comentario de salida con la salida real de `lean --json`: 76 órdenes, 2 «discrepancias» que son de formato (en JSON hay una línea en blanco entre lo que escribe una acción y el valor que produce; en la terminal, no; el texto sigue a la terminal).
- `lean Cap12_Soluciones.lean`: sin errores ni avisos; 43 órdenes, 1 discrepancia del mismo tipo.
- `lean Cap12_Ejercicios.lean`: 14 avisos `declaration uses sorry`, ningún error.
- `lean Cap12Saludo.lean` sin avisos; `lean --run Cap12Saludo.lean` ejecutado en un pseudoterminal: la salida del texto (`¿Cómo te llamas? Ana` / `Hola, Ana.`) es la real.
- Proyecto de 12.8: creado de verdad con `lake new Pedidos` en el directorio temporal; `Pedidos/Basic.lean` se generó extrayendo las definiciones de `Cap12.lean`, y la copia está en `codigo/cap12-pedidos/`. `lake build` (11 jobs), `lake exe pedidos …` con argumentos, con `< pedido.txt`, con `2> errores.txt`, y `echo $?`: todas las salidas del texto vienen de esas ejecuciones. Las que mezclan salida estándar y de errores se capturaron con `script` (pseudoterminal), porque por una tubería el orden cambia (la salida estándar va con búfer). `lake build sumar` y `lake exe sumar < numeros.txt` (ejercicio 12.8): salida real.
- Mensajes de error (6 bloques `text`, todos de ejecuciones reales con un `Pruebas.lean`): `Functor (Option Nat)`, `HMul Nat (Option Nat) ?m.9`, `Variable sum cannot be mutated`, `invalid do notation`, `ToString (IO String)`, `main function must have type …`, y el `Type mismatch` de un paso sin recoger (este solo descrito en prosa; el mensaje completo está en `Cap12.lean`).
- Un script comprueba que los 42 bloques `lean` del capítulo y los 11 de las soluciones aparecen literalmente en `Cap12.lean`, `Cap12_Ejercicios.lean`, `Cap12Saludo.lean`, `cap12-pedidos/Main.lean`, `cap12-pedidos/Pedidos/Basic.lean`, `Cap12_Soluciones.lean` o `cap12-pedidos/Sumar.lean` (descomentados, o comentados tras `ERROR ESPERADO`): 0 ausentes.
- `-- VERIFICAR:` ninguno. `sorry` solo en `Cap12_Ejercicios.lean`.
- Nombres de biblioteca comprobados con `#check`/`#synth`/`#eval`: `List.lookup`, `Option.bind`, `Except.bind`, `Except.ok/error`, `Functor.map`, `<$>`, `pure`, `>>=`, `instFunctorOption`, `List.instFunctor`, `instMonadOption`, `Except.instMonad`, `instMonadEIO`, `List.mapM`, `LawfulMonad`, `Id.run`, `String.toList`, `String.ofList`, `String.trimAscii`, `String.Slice.toString`, `String.splitOn`, `String.isEmpty`, `String.toInt?`, `IO.println`, `IO.print`, `IO.eprintln`, `IO.getStdin`, `IO.FS.Stream.getLine`, `IO.userError`, `throw`, `try … catch`, `UInt32`.
- Declaraciones «en esencia» (`Except`, `Functor`, `Monad` y las dos instancias) compilan dentro de `namespace Sketch`/`SketchMonad` en `Cap12.lean`; el texto dice que son simplificaciones y que la real se ve con `#print Monad`.
- No comprobado por ejecución: que el ejecutable funcione copiado a otra máquina (solo he mirado con `ldd` que no depende de ninguna biblioteca de Lean); el comportamiento en Windows y PowerShell (`echo $LASTEXITCODE`, Ctrl+Z); la interacción tecleando en una terminal real (se ha simulado con un pseudoterminal).

## 3. Python y TypeScript

- `mypy --strict cap12.py` (mypy 2.3.1): `Success: no issues found in 1 source file`. `pyright cap12.py` (1.1.414): `0 errors, 0 warnings, 0 informations`. `python3 cap12.py` (3.13.18): las salidas citadas (`todavía nada`, `eco`, `RuntimeError: cannot reuse already awaited coroutine`, etc.) son las reales.
- `tsc --strict --noEmit --target es2022 cap12.ts` (TypeScript 6.0.2): sin errores. `node --experimental-strip-types cap12.ts` (Node 22.23): salidas reales (`150.00`, `undefined`, `eco` antes de `ya se ha escrito`).
- Los 3 bloques `python` y los 5 `typescript` del capítulo están literalmente en esos archivos.

## 4. Elementos obligatorios

- Motivación: «Tres pasos que pueden fallar», antes de 12.1.
- Ejemplo trabajado completo: la línea de pedido, de la escalera (12.1) al programa `pedidos` (12.8).
- Advertencias con mensajes reales: `Functor (Option Nat)` (12.4), `:=` por `←` (12.5 y 12.7), más los mensajes de `mut` y de `do` sin mónada (12.6) y el del tipo de `main` (12.8).
- Ejercicios: 8 (★ ×2, ★★ ×5, ★★★ ×1), con solución en `F-soluciones-12.md`.
- Resumen de 10 puntos y «Conceptos introducidos».

## 5. Analogías y resultados formales

- Definiciones: `Except` (caja), constructor de tipos (caja), mónada (caja), traducción de `do` (caja con tabla), `IO`/acción (caja).
- Marcado como simplificación: las declaraciones «en esencia» de `Except`, `Functor` y `Monad`; «esto es, en esencia, lo que Lean escribe» para `orderTotalLoop` (la traducción real de `for` usa otra función de la biblioteca y una tupla con las variables `mut`).
- Marcado como intuición: «imperativo solo en apariencia» (12.6), «una acción es una receta» (12.7, con la frase «es una imagen para pensar, no la definición de `IO`»), «una acción no es una prueba» (12.10).
- Marcado como analogía: toda la sección 12.9 («Es una analogía, y se rompe en cuatro puntos»); `Result` de TypeScript y `?.` en 12.2–12.3.
- La lectura lógica de `Except`/`Option`/`bind` (12.10) es una lectura sobre `Type`, como las de los capítulos 8 y 10; no se afirma ningún teorema.
- Las leyes de las mónadas se enuncian sin prueba en un «Para profundizar».

## 6. Pasaje más difícil

La sección 12.4: que el parámetro de la clase sea `Option` y no `Option Nat`, y que `Except ε` sea una aplicación parcial entre tipos. Se apoya en `MyList : Type → Type` de 10.2, en la tabla de los tres `map` y en el mensaje de error real de `Functor (Option Nat)`. Creo que se entiende sin fuentes externas, pero es el punto donde un lector puede necesitar una segunda lectura. El segundo candidato es «una acción es un valor» (12.7); tiene cuatro ejemplos evaluables (`twiceIO`, la lista de acciones, `doubleQuietly` y el ejercicio 12.7).

## 7. Markdown

Comprobado con un script: sin HTML, un solo `#`, sin saltos de nivel, todos los bloques cerrados y etiquetados (`lean`, `python`, `typescript`, `bash`, `text`, y un `toml`, como en el capítulo 6), enlaces relativos existentes. La caja de la traducción de `do` contiene una tabla dentro de una cita en bloque (GFM lo admite).

Longitud: unas 8.050 palabras sin contar el código (6.800 hasta los ejercicios). Está en el límite alto.

## 8. `#eval` y `main`

- Cada `#eval`, `#check` y `#synth` del capítulo lleva su salida como comentario, comprobada contra la ejecución. Las salidas de varias líneas van en comentarios debajo.
- Programas con `main`: `Saludo.lean` con `lean --run Saludo.lean` y su salida; `pedidos` con `lake new`, `lake build` (salida real), cuatro ejecuciones de `lake exe pedidos` con sus salidas y el código de salida; `sumar` (ejercicio 12.8) con la declaración en `lakefile.toml`, `lake exe sumar` y su salida.

## Desviaciones del plan y avisos para capítulos posteriores

- **Sección 12.10 añadida** («Lectura lógica: lo que un efecto no demuestra»), para el hilo de Curry-Howard. El plan tenía nueve secciones.
- **`throw` y `try … catch`** se presentan (12.5 para `Except`, 12.7 para `IO`); el plan no los citaba.
- **`Id.run`** se presenta en 12.6 (necesario para `let mut`/`for` en código puro).
- **`lean --run`** se presenta en 12.7, para poder ejecutar un programa que lee del teclado antes de montar el proyecto.
- **El programa no está en `codigo/lakefile.toml`.** Vive en `codigo/cap12-pedidos/`, un proyecto de Lake aparte creado con `lake new Pedidos` (sin `.github`, `README.md` ni `.git`). Motivo: los bloques del texto (`import Pedidos`, `Pedidos/Basic.lean`) coinciden literalmente con los archivos, y no se toca el `lakefile.toml` compartido más que para añadir cuatro módulos a `roots` (`Cap12`, `Cap12Saludo`, `Cap12_Ejercicios`, `Cap12_Soluciones`). `lake build` en `codigo/` **no** construye ese proyecto: hay que hacer `cd codigo/cap12-pedidos && lake build && lake build sumar`. `Cap12.lean` repite las definiciones puras para poder evaluarlas.
- **Prefacio y procedimiento** dicen que el código de cada capítulo son `CapNN*.lean`; este añade una carpeta y `Cap12Saludo.lean`. Convendría una línea en la sección de convenciones de `PROCEDIMIENTO.md` (no lo he tocado).
- **No presentado**: transformadores de mónadas (`ExceptT`, `StateT`), `Applicative` y `<*>`, `Monad List` (no existe en el núcleo de v4.36.0), `Option.orElse`/`<|>`, `if let`, `match ← e with`, `unless`, `for i in [0:n]`, `IO.FS.readFile` y archivos, `IO.Process.exit`, `IO.getStdout`/`flush`, `StateM`, `ReaderT`, `liftM`/`MonadLift` (el texto usa `← IO.getStdin`, que es `BaseIO`, sin comentar la elevación), `dbg_trace`, `unsafe`.
- **Hallazgos de v4.36.0.**
  - `String.trim` no existe (ya anotado en el 7): es `String.trimAscii`, que devuelve `String.Slice`; hace falta `.toString` para pasarlo a una función que espere `String` (en una interpolación `s!"{s.trimAscii}"` funciona sin él). `String.splitOn` sí devuelve `List String`; `String.split` devuelve un iterador de rebanadas (no usar). `String.mk` y `List.asString` están obsoletos: `String.ofList`.
  - `" 42".toNat?` es `none` y `"1_000".toNat?` es `some 1000`.
  - `#synth Monad List` falla: el núcleo no tiene esa instancia. `Functor List` y `Functor Array` sí.
  - `#check (Except String)` responde `Type u_1 → Type u_1`; `#check (IO)` responde `IO : Type → Type`; `#synth Monad IO` es `instMonadEIO`.
  - `#print Monad` es largo (padres `Applicative` y `Bind`, campos con valores por omisión); el texto no lo reproduce.
  - Un `while` dentro de `Id.run do` compila sin prueba de terminación y `#print axioms` de la función muestra `propext`, `Classical.choice`, `Quot.sound`. No sé qué construcción usa por dentro; el texto se limita a decir que no lo usaremos.
  - El tipo de `main` solo puede ser `(List String →)? IO (UInt32 | Unit | PUnit)`; `Array String` se rechaza con ese mensaje.
  - Un error de `IO` sin capturar en un programa compilado escribe `uncaught exception: …` y termina con código 1; en `#eval` aparece como `error: …`.
  - `#eval` de una acción muestra también lo escrito con `IO.eprintln`.
  - `IO.print "> "` seguido de `getLine` muestra la invitación antes de leer, sin `flush`, tanto con `lean --run` como compilado (comprobado en un pseudoterminal).
  - Con la salida redirigida a una tubería, lo escrito en la salida de errores aparece antes que lo de la salida estándar (búfer); en una terminal el orden es el natural.
  - Errores útiles: `invalid do notation, expected type is not a monad application … Id.run do`; `Variable … cannot be mutated`.
  - `lean --run Archivo.lean args` funciona con archivos sueltos; dentro de un proyecto, `lake env lean --run Main.lean args`.

### Para el capítulo 13

- **Lo que el lector tiene.** `Except` con un tipo de error propio (inductivo con datos, `deriving Repr`, `ToString` a mano con una función `message`); `do` con `←`, `(← e)`, `return`, `throw`, `try … catch` (con alternativas por patrones en `Except`); `let mut`, `for x in lista/array` con patrones, `if` sin `else`, `return` anticipado; `Id.run do`; `mapAll`/`List.mapM`; `IO` con `println`/`print`/`eprintln`; lectura con `IO.getStdin` y `getLine` (línea con su `\n`; `""` al final de la entrada); bucle de entrada como función recursiva `partial` con el estado en los argumentos (`readOrder`); `main (args : List String) : IO UInt32`; añadir un `[[lean_exe]]` (ejercicio 12.8).
- **Cadenas.** Presentado: `String.toList`, `String.ofList`, `trimAscii.toString`, `splitOn`, `isEmpty`, `toNat?`, `toInt?` (este solo en el ejercicio 12.8), `Char.isDigit`, `c.toNat - '0'.toNat` (ejercicio 12.5, `digitsToNat`: es un analizador de números a mano con `for` sobre `s.toList`). **No presentado**: `Char.isAlpha`, `Char.isWhitespace`, `Char.isAlphanum` (existen `isAlpha` e `isWhitespace`; comprobados con `#check`), `String.singleton`, `String.front`. El analizador léxico del 13 trabajará sobre `List Char`: conviene recursión estructural sobre la lista (el lector la domina) más que índices.
- **`throw` en `Except` funciona** tal cual (`throw (.badQuantity text)`), y `try … catch | pat => … | other => throw other` también. Un `match` como último paso de un bloque, con ramas `return …`/`throw …`, compila (solución 12.3).
- **Dos mónadas a la vez.** El lector no conoce `ExceptT` ni ninguna elevación. En `main`, un `Except` se consume con `match` (así lo hace `processLine`). Si el 13 quiere algo más corto, `IO.ofExcept : [ToString ε] → Except ε α → IO α` existe (comprobado con `#check`, no presentado).
- **Bucle de lectura-evaluación.** El patrón de `readOrder` sirve directamente. Para una invitación `> `, `IO.print "> "` antes de `getLine` (no hizo falta `flush` en mis pruebas; si se quiere asegurar, `(← IO.getStdout).flush` existe y compila). Las salidas de sesiones interactivas pueden capturarse con `script -qc '…' /dev/null` o con un pseudoterminal de Python.
- **Dónde poner el código del 13.** `Cap13.lean` debe poder importarse desde los capítulos 23 y 24, así que tiene que estar en `roots` de `codigo/lakefile.toml` y en un espacio de nombres propio. Para el ejecutable lo más simple es un `[[lean_exe]]` en ese mismo `lakefile.toml` (por ejemplo `name = "cap13"`, `root = "Cap13Main"`, con `import Cap13`); no lo he probado. Un módulo con `def main` puede estar además en `roots` (lo está `Cap12Saludo`). No conviene que `Cap13.lean` contenga `#eval` de acciones que lean de la entrada estándar: `lake build` se quedaría esperando.
- **Nombres ocupados por `Cap12.lean`** (no hay que importarlo): `menu`, `stock`, `OrderError`, `priceOf`, `parseQuantity`, `checkStock`, `lineCost`, `orderTotal`, `mapAll`, `squares`, `onlyDigits`, `greet`, `euros`, `splitLine`, `Summary`. No se usa `Expr`, `Env`, `eval`, `EvalError` ni `Token`.
- **Promesas hechas al lector**: «recorrer un texto carácter a carácter … lo haremos a fondo en el capítulo 13» (12.6). El capítulo 15 debe explicar por qué Lean puede borrar las pruebas (12.8 lo anuncia), y el 24 demostrará propiedades de la parte pura (12.10).
- **Para el 24**: 12.10 dice que lo que se demuestra es la parte pura y que `main` «se queda fuera»; encaja con «qué queda fuera: el analizador `partial` e `IO`».
