Archivo de trabajo; no forma parte del libro.

# Revisión del capítulo 12 (`12-efectos.md`) y de sus soluciones (`F-soluciones-12.md`)

Toolchain `leanprover/lean4:v4.36.0` (Lake 5.0.0). Lo comprobado por ejecución, en resumen:

- `lake lean` sobre `Cap12.lean`, `Cap12_Ejercicios.lean`, `Cap12_Soluciones.lean` y `Cap12Saludo.lean`: compilan, y cada salida de `#eval`/`#check`/`#synth` coincide con el comentario del capítulo o de las soluciones. Los bloques `lean` del capítulo, de los ejercicios y de las soluciones coinciden con los archivos de `codigo/` (salvo los envoltorios `namespace Sketch`, que no cambian nada).
- Los mensajes de error que reproduce o describe el capítulo (líneas 334, 480, 552, 561, 745 y 770, más el `Type mismatch` que describe la 486) se han regenerado uno a uno: coinciden letra por letra, con línea y columna.
- `lake new Pedidos` con la toolchain fijada: la plantilla (`Pedidos/Basic.lean`, `Main.lean`, `defaultTargets = ["pedidos"]`) y el registro de `lake build` (las dos líneas `info:`, once trabajos) coinciden con las líneas 776–886 (cambia solo el orden de algunos pasos, que es irrelevante).
- Copia de `codigo/cap12-pedidos/` en el directorio de pruebas: `lake build`, los tres archivos `.c` de la línea 936, y las sesiones de las líneas 892–929 (`"café 2" "tostada 1"`, la de los fallos con `echo $?` → 1, `< pedido.txt`, y `2> errores.txt`), también bajo una pseudoterminal para comprobar el orden de stdout y stderr: idénticas. El ejercicio 12.8 (`lake exe sumar < numeros.txt`) da exactamente la salida y el código 1 del enunciado; `lake build` a secas solo construye `pedidos`, como dice la solución.
- `Cap12Saludo.lean` con `lake env lean --run`, con entrada `Ana`, con entrada vacía (da `Hola, .`, es decir, `getLine` devuelve `""`) y bajo pseudoterminal (el aviso aparece antes de leer). Un `main` que lanza `IO.userError` sin capturarlo escribe `uncaught exception: …` y sale con código 1.
- `cap12.py` (`mypy --strict`, `pyright`, ejecución) y `cap12.ts` (`tsc --strict --noEmit --target es2022`, ejecución con Node): sin errores; las salidas (`150.00`, `eco` antes de `ya se ha escrito`, `RuntimeError: cannot reuse already awaited coroutine`) coinciden con el capítulo, y los fragmentos del capítulo coinciden con los archivos.
- Referencias cruzadas abiertas y comprobadas: 4.6, 7.4, 7.6, 7.7, 9.2, 9.4, 9.5, 10.2 (función de `Type` en `Type`, `some none`), 10.5 (`squares` con `foldl` y la promesa del `for`; pánico), 10.7 (`Option α → α`), ejercicios 10.3 (`lookup`), 10.5 (`Tree.map`) y 10.6 (`runningTotals` con un par), sección 6.4 (plantilla y pasos `:c.o`), Apéndice E (`\l`, `\e`). Todas contienen lo que se dice.

## Regla de exposición

Se han recorrido la prosa y el código del capítulo y de las soluciones contra `REGISTRO.md`. Todas las filas que el registro atribuye al capítulo 12 (líneas 248–269 del registro) están explicadas donde se dice. Los nombres de biblioteca menos comunes están presentados antes de usarse o en la misma frase (`List.lookup`, `Option.getD` del 10.2, `List.mapM`, `Id.run`, `String.toList`/`ofList`, `trimAscii` + `toString`, `splitOn`, `isEmpty`, `IO.FS.Stream`, `UInt32`, `PUnit` con su glosa, `String.toInt?` dentro del enunciado que lo pide). `pure` y `return` se distinguen bien (línea 434). No aparecen `<*>`, `liftM`, `StateT`/`ExceptT` ni `StateM`. Las leyes de las mónadas solo están en un «Para profundizar», como permite el registro. El `EIO` de `instMonadEIO` (línea 658) es un nombre de instancia y se aclara en el «Para profundizar» de la línea 753; no lo considero defecto.

**E1. La palabra «universos» sin explicar.** Líneas 346 y 373.

- Cita (346): «Compara los tipos de las dos funciones de la biblioteca, quitándoles los universos:». Cita (373): «…porque con `pure` y `bind` se puede escribir `map`, y vale para más universos.»
- Problema: «universo» es un término del capítulo 15. Ni los capítulos 6–11 ni el registro lo introducen (`grep -i universo` sobre los capítulos 6–12 solo encuentra estas dos líneas). Lo único que se sabe es la fila «`Type u_1` (mínimo)» de la sección 10.2: «léelo como `Type`; la jerarquía es del cap. 15». La propia sección 10.2 evita la palabra y dice «escritas para valer con más tipos que los de `Type`».
- Corrección propuesta: (346) «…quitándoles los `Type u_1` y `Type u_2`, que, como en la sección 10.2, se leen `Type`:». (373) «…se puede escribir `map`, y, como las funciones de la sección 10.2, vale para más tipos que los de `Type` (el capítulo 15 explicará cuáles).»
- Gravedad: leve. Comprobado contra el registro y los capítulos 6–11 (búsqueda en el texto).

## Afirmaciones técnicas dudosas

**A1. «La única grieta es el pánico» y «No hay ninguna función de tipo `IO α → α`».** Líneas 689 y 691 (y, por arrastre, 1034, 1272 y la fila «efectos en el tipo» del registro: «salvo el pánico»).

- Citas: «En Lean, el tipo `Nat → Nat` es una garantía: esa función no lee, no escribe y no depende de nada más que de su argumento. […] (La única grieta es el pánico de la sección 10.5, que escribe un mensaje sin que el tipo lo diga…)». «No hay ninguna función de tipo `IO α → α` que «saque» el resultado de una acción.»
- Problema: hay más grietas, y en v4.36.0 se comprueban en dos líneas.
  - `dbgTrace` y `dbg_trace` se pueden usar en una definición corriente, sin `unsafe`: `def sneaky (n : Nat) : Nat := dbgTrace "calculando" fun _ => 2 * n` se acepta, y `#eval sneaky 4` escribe `calculando` y después `8`. Lo mismo pasa con `dbg_trace "hola"; 2 * n`. Es justo el `doubleQuietly` de la línea 643, pero esta vez sí escribe.
  - Existen `unsafeBaseIO : BaseIO α → α`, `unsafeIO : IO α → Except IO.Error α` y `unsafeEIO`. Están marcadas `unsafe`: una definición normal que las use se rechaza con `(kernel) invalid declaration, it uses unsafe declaration 'unsafeIO'`. Por eso la frase es cierta para el código seguro, pero no tal como está escrita.

  Un lector que conozca `unsafePerformIO` de Haskell, o que encuentre `dbg_trace` en el capítulo 13 o en Mathlib, verá la afirmación desmentida.
- Corrección propuesta: (689) «(Hay dos clases de grietas. Unas son ayudas para depurar, que escriben un mensaje sin que el tipo lo diga: el pánico de la sección 10.5 y la orden `dbg_trace`. Las otras son las funciones marcadas `unsafe`, que Lean aísla del resto y que este libro no usa. Para la lógica, ninguna existe.)» (691) «Fuera del código marcado `unsafe`, no hay ninguna función de tipo `IO α → α`…». En la línea 1272 y en el registro: «un tipo sin `IO` garantiza una función pura (salvo las ayudas para depurar y el código `unsafe`)».
- Gravedad: media. Comprobado por ejecución (`#check @unsafeBaseIO`, `#check @unsafeIO`, `#eval sneaky 4`, y el rechazo del núcleo).

**A2. `do` «se deshace antes de comprobar los tipos».** Línea 436.

- Cita: «La notación `do` es azúcar sintáctico: una abreviatura que Lean deshace antes de comprobar los tipos.»
- Problema: lo desmiente el propio capítulo trece líneas después (449: «¿Qué `bind` usa un bloque? El de la mónada que diga el tipo esperado»). También el mensaje de la línea 561, `invalid `do` notation, expected type is not a monad application`, que es un error de tipos producido al traducir el bloque. En Lean 4 la traducción de `do` la hace el elaborador, guiado por el tipo esperado. Necesita el tipo para saber cuál es la mónada, y también para tratar `let mut` y la reasignación. No es una macro previa a la comprobación de tipos.
- Corrección propuesta: «La notación `do` es azúcar sintáctico: una abreviatura que Lean traduce a `>>=` al leer el bloque, guiándose por el tipo que se espera de él.»
- Gravedad: media. Hay contradicción interna. La comprobé con el error de la línea 561, que regeneré, y con el ejemplo de `costDo` (el mismo texto da otro programa según el tipo).

**A3. `main : IO Unit` «termina con el código de salida 0».** Línea 763 (tabla del tipo de `main`).

- Cita: «| `IO Unit` | no mira sus argumentos y termina con el código de salida 0 |»
- Problema: si la acción lanza una excepción que nadie captura, el programa escribe `uncaught exception: …` (línea 717) y sale con código 1. Lo he comprobado con `def main : IO Unit := throw (IO.userError "x")` y `lean --run`: `rc=1`. Lo mismo vale para `IO UInt32`.
- Corrección propuesta: «| `IO Unit` | no mira sus argumentos y termina con el código de salida 0 (o 1, si queda una excepción sin capturar) |». Otra opción es añadir esa precisión a la frase de la línea 717: «…escribe `uncaught exception: algo ha ido mal`, y termina con el código de salida 1».
- Gravedad: leve. Comprobado por ejecución.

**A4. `?.` y `undefined`.** Línea 148.

- Cita: «El *encadenamiento opcional* `?.` aplica lo que le sigue solo si lo anterior no es `undefined`».
- Problema: `?.` también corta ante `null`. Con un `Map<string, number | null>` que guarda `null`, `m.get("café")?.toFixed(2)` da `undefined` sin lanzar nada.
- Corrección propuesta: «…solo si lo anterior no es `null` ni `undefined`».
- Gravedad: leve. Comprobado por ejecución (`tsc --strict` y Node).

No he encontrado problemas en el resto de lo que pedía revisar, y lo he comprobado:

- la traducción de `do` de la tabla de la línea 441, aplicada a `lineCost` → `lineCostBind`;
- el `return` anticipado dentro de `for` y de `if`;
- `let mut`/`for` como recursión con acumulador, presentado como «en esencia», con la mención de «seguir o ya hay resultado», que es `ForInStep`;
- `Id α` es `α` (`#print Id` da `fun type => type`);
- `IO` = `EIO IO.Error`;
- `getLine` incluye el salto de línea y da `""` al final de la entrada;
- `throw` y `try … catch` en `Except` y en `IO`;
- las formas de `main` y que los argumentos llegan sin el nombre del programa;
- los cuatro puntos en que falla la analogía con `async`/`await` (ejecutados en Node y en Python);
- la lectura lógica de la sección 12.10. La acción `partial` de tipo `IO Empty` se acepta porque `Inhabited (IO Empty)` se sintetiza.

## Código sospechoso

Todo el código compila y produce las salidas impresas. Los programas con `main` dan las sesiones impresas (ver la cabecera). Los ejercicios tienen enunciados claros, y las soluciones los responden, incluidas las preguntas de prosa (12.3, 12.4, 12.5, 12.6, 12.8). Un único hallazgo:

**C1. `lineCostShort` no es equivalente a `lineCost`: el paso incrustado cambia de sitio, y con él el error.** Líneas 464–475.

- Cita: «Cuando el resultado de un paso se usa una sola vez, se puede incrustar con `(← paso)` en mitad de una expresión, sin darle nombre: […] `return (← priceOf product) * quantity` […] Lean saca el paso incrustado a una línea propia, justo antes de la que lo contiene.»
- Problema: la última frase es exacta, pero de ella se sigue que `priceOf` se ejecuta ahora *después* de `checkStock`. El texto presenta la versión como una simple abreviatura, y el lector la tomará por equivalente. No lo es. `#eval lineCost "paella" "2"` da `Except.error (OrderError.unknownProduct "paella")`, pero `#eval lineCostShort "paella" "2"` da `Except.error (OrderError.outOfStock "paella" 0)`, es decir, «de «paella» solo quedan 0» para un producto que no existe. El ejemplo enseña, sin decirlo, a empeorar un programa. Es una ocasión perfecta para la lección contraria: en una mónada, el orden de los pasos forma parte del significado.
- Corrección propuesta: añadir tras la línea 472 `#eval lineCostShort "paella" "2"    -- Except.error (OrderError.outOfStock "paella" 0)`, y tras la 475: «Fíjate en lo que eso significa aquí: `priceOf` se da después de `checkStock`, y con un producto que no existe el error que sale primero ya no es el bueno. En una mónada, mover un paso de sitio cambia el programa: `(← …)` abrevia, pero no reordena por ti.» La otra opción es reescribir el ejemplo para que el paso incrustado sea el último de verdad, por ejemplo con `let price ← priceOf product` al principio y `return price * (← parseQuantity quantityText)`. Pero eso ya no muestra un paso que se usa una sola vez sin cambiar el orden, así que prefiero la primera.
- Gravedad: media. Comprobado por ejecución.

## Otros

- **Línea 753 («Para profundizar»).** `#print EIO` muestra en v4.36.0 `fun ε α => EST ε IO.RealWorld α`, y `EST ε σ α` es `Void σ → EST.Out ε σ α`. Lo que dice el texto es correcto en el fondo («se construye con un tipo llamado `IO.RealWorld`», «ese mundo no contiene nada»), pero el lector que ejecute la orden verá un `EST` del que el texto no habla. Propuesta: «…y `#print EIO`, que es `EST ε IO.RealWorld α`: se construye con un tipo llamado `IO.RealWorld`.» Leve; comprobado por ejecución.
- **Línea 864 y el programa `pedidos`.** Una línea en blanco en la entrada no termina la lectura, como dice el texto. Pero `processLine` la trata como un fallo: escribe `error: no entiendo «»` y el programa acaba con código 1. Es coherente con el código, pero choca con el ejercicio 12.8, que pide ignorar las líneas en blanco. Si se quiere, basta una frase: «(Una línea en blanco cuenta como una línea que no se entiende; el ejercicio 12.8 hace otra cosa.)» No es un defecto; comprobado por ejecución.
