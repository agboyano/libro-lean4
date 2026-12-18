Archivo de trabajo; no forma parte del libro.

# Revisión independiente del capítulo 7

Archivos revisados: `07-expresiones-y-funciones.md` (1120 líneas), `F-soluciones-07.md` (301 líneas), `codigo/Cap07.lean`, `Cap07_Ejercicios.lean`, `Cap07_Soluciones.lean`, `cap07.py`, `cap07.ts`. Contraste con `REGISTRO.md` (filas 7.1–7.9, filas del capítulo 6 y «Conocimientos que se asumen») y con los pasajes citados de los capítulos 1, 2, 3 y 6.

Entorno de las comprobaciones: Lean 4.36.0 (`lake lean` dentro de `codigo/`, archivo temporal `RevTmp07.lean`, ya borrado), mypy `--strict`, pyright, tsc `--strict`, Node. Para la sección 7.8 se creó un proyecto `MiProyecto` nuevo con `lake +leanprover/lean4:v4.36.0 new` en `/tmp/claude-1000/s/497971668716/scratchpad/rev07/`. No se ha tocado ningún archivo del repositorio salvo este informe.

**Balance:** ningún hallazgo grave. 1 hallazgo medio (lo que el texto dice de `where`) y 7 leves. Todas las salidas de `#eval`, `#check` y `#print` del capítulo y de las soluciones, y los once mensajes de error o aviso impresos, coinciden con lo que escribe Lean 4.36.0, con una sola excepción de número de línea (hallazgo C1).

## Regla de exposición

Comprobado: cada término, nombre de biblioteca y notación del capítulo contra el registro y contra el propio orden del capítulo. Las 31 filas que el registro atribuye al capítulo (7.1–7.9) están explicadas en la sección indicada, con las dos salvedades del hallazgo E1. Las remisiones a capítulos anteriores contienen lo que se dice: `curry`/`uncurry` derivados en el capítulo 2 (l. 355–424 de `02-…`), currificación y convenios de asociatividad en 3.1 y 3.4, «Python y TypeScript reducen siempre el argumento antes de hacer la llamada» y confluencia en 3.3, tipo unit en 3.5, `7 / 2` y la promesa del `3.5` en 6.5 (l. 449), `"Lean".length` leído como método (l. 439), `s!"…"` y `main : IO Unit` en la plantilla (l. 299–307), módulo = ruta con puntos (l. 292).

Menciones hacia delante, todas señaladas en el texto y por tanto aceptables: `Nat → Nat` en la l. 104 («como veremos en la sección 7.2»); `Repr`, `ToString` e «instance» dentro de mensajes de error (l. 99 y 328), glosados como «no sabe mostrar» y remitidos al capítulo 11 (l. 332); `Type : Type 1` (l. 222, capítulo 15); pruebas con `fun` en la Parte III (l. 253); `&&` y `||` en 7.6 con «(sección 7.7)» (l. 564–565); `IO` (l. 523, capítulo 12); terminación (l. 567 y 597, capítulo 9); decidibilidad completa (l. 457, capítulo 21); `OfScientific` (l. 659, glosado en el sitio); `decide` (l. 708, solo nombrado, como dice el registro); `sorry` y teoremas (l. 965, capítulos 19 y 25). `Bool` y `true` aparecen en la l. 427 antes de 7.7, con glosa («el de los booleanos»). `==` y `<` se usan en `classify` y `larger` unas líneas antes de la frase que los presenta (l. 441); es inofensivo.

Hallazgos:

**E1. L. 689–691, 725–726, 736 y 1035; fila «funciones de biblioteca usadas» del registro.** `#eval min (0.0 : Float) (-0.0)`, `#eval 'a'.isDigit`, `#eval 'a'.toUpper`, `#eval "Lean".toUpper`; «`Nat.sub` es la resta de naturales como función».
Problema: el registro da por explicadas en «7.1, 7.7» trece funciones. De ellas, `min`, `Char.isDigit`, `Char.toUpper` y `String.toUpper` solo aparecen en bloques de código, sin una palabra en la prosa (compárese con `Nat.succ`, `Nat.gcd`, `max`, `push`, `Char.toNat`, que sí tienen su frase); `min`, además, solo dentro de un «Para profundizar» que el lector puede saltarse. Y `Nat.sub` no está ni en 7.1 ni en 7.7: solo se presenta en el enunciado del ejercicio 7.4, de modo que un capítulo posterior no puede darla por sabida.
Corrección propuesta: en la l. 730, añadir «`isDigit` dice si el carácter es una cifra y `toUpper` lo pasa a mayúscula»; en la l. 744, «`toUpper` pasa la cadena a mayúsculas»; en la l. 686, «`min` y `max` (el menor y el mayor de dos valores)». En el registro, quitar `Nat.sub` y `min` de esa fila o marcarlas «solo ejercicio 7.4» y «solo en un Para profundizar».
Severidad: leve. Comprobado a mano (búsqueda de cada nombre en el capítulo y en `06-…`).

**E2. L. 613 y l. 1112.** «**Nuevo concepto (Literal numérico polimórfico, versión mínima).**»; «`&&` y `||` en cortocircuito (sección 7.6)».
Problema: dos palabras técnicas que el texto usa como etiqueta sin decir qué significan. «Polimórfico» no aparece en los capítulos 1–6 (el polimorfismo es del capítulo 10) y la caja explica el fenómeno pero no la palabra. «Cortocircuito» solo figura en «Conceptos introducidos»: la sección 7.6 describe el comportamiento (l. 564–565) sin darle ese nombre.
Corrección propuesta: l. 613, «Un literal como `2` no pertenece a un tipo fijo; por eso se le llama *polimórfico* (polymorphic), “de muchas formas”.» L. 565, añadir «Se dice que `&&` y `||` evalúan en *cortocircuito* (short-circuit).»
Severidad: leve. Comprobado a mano (búsqueda de «polim» y «cortocircuito» en `01`–`07`).

## Afirmaciones técnicas dudosas

Comprobado por ejecución y correcto, además de todas las salidas impresas: `Type : Type 1`; `#check 2 <= 3` muestra `2 ≤ 3`; `#check 3 == 3 && 2 < 5` muestra `decide (2 < 5)`; `f f n` no tiene tipo; `(7 : Int) % -2` es `1` en Lean y `7 % -2` es `-1` en Python; `Math.trunc(-7 / 2)` y `-7 % 2` en TypeScript; `toString` funciona con los siete tipos de 7.7 (incluido `()`); la comparación de cadenas está definida sobre `toByteArray` (`Init/Data/String/Compare.lean` de la toolchain), como dice la l. 746; `lean Pruebas.lean` responde `unknown module prefix 'MiProyecto'` y `lake lean Pruebas.lean` escribe `✔ [2/4] Built MiProyecto.Geometry (…ms)` y `12`; `lake lean` sirve para archivos sin `import`; el mensaje de un `import` fuera de sitio; `variable` no sobrevive a `end Circle` y `pi` no recibe `r` aunque se defina después de `variable` (solución 7.9); `Circle.Float.squared` y su mensaje `Invalid field` en 5:20.

Hallazgos:

**T1. L. 396.** «Tras `where` van una o más definiciones, escritas como las de `def` pero sin la palabra `def`. Solo existen para la definición a la que acompañan.»
Problema: es falso. Lean guarda cada definición de un `where` como una definición global con el nombre de la principal como prefijo, y se puede usar desde cualquier sitio posterior del archivo. Ejecutado: `#eval hypotenuseSquared.square 5` responde `25`, `#check hypotenuseSquared.square` responde `hypotenuseSquared.square (n : Nat) : Nat`, y `#eval clock.pad 3` responde `"03"`. La frase, además, deja sin explicar por qué la sección 7.5 puede definir un `square` de nivel superior (l. 464) justo después de haber usado ese nombre en un `where` (l. 391): no chocan porque el primero se llama `hypotenuseSquared.square`. El capítulo 9 vuelve a apoyarse en `where` (`go`), así que la idea equivocada se arrastra.
Corrección propuesta: «Dentro de la definición se usan por su nombre corto. Fuera no estorban: Lean las guarda con el nombre de la definición principal como prefijo, `hypotenuseSquared.square`, de modo que otra definición puede llamarse `square` sin conflicto (la sección 7.8 explica estos prefijos).»
Severidad: media. Comprobado por ejecución.

**T2. L. 611 frente a l. 643 y 648.** «La notación `(e : T)` es una *adscripción de tipo* […] No convierte nada. Solo informa de lo que se espera.» / «`#eval (count : Int) - 10     -- -3`» / «La única conversión que Lean hace sin una función es la de `Nat` a `Int` […]: basta la adscripción `(count : Int)`.»
Problema: las dos frases se contradicen a treinta líneas de distancia: la adscripción «no convierte nada», y después una adscripción convierte. Tampoco es exacto que sea «sin una función»: Lean inserta una, y el lector que pregunte lo ve (`#check (count : Int) - 10` responde `↑count - 10 : Int`, con una flecha que el libro no ha presentado). Con `Float` la misma adscripción falla (`(count : Float)` da `Type mismatch`, ejecutado), lo que conviene decir para que la excepción quede acotada.
Corrección propuesta: l. 611, «Por sí sola no convierte nada: solo informa de lo que se espera (más abajo veremos la única excepción).» L. 648, «La única conversión que Lean inserta por su cuenta es la de `Nat` a `Int`, que no pierde información: basta la adscripción `(count : Int)`, y Lean pone la función de conversión (si preguntas con `#check`, la muestra como una flecha `↑`). `(count : Float)`, en cambio, es un error de tipos.»
Severidad: leve. Comprobado por ejecución.

**T3. L. 624 y l. 663 (y `F-soluciones-07.md`, l. 26).** «En la tercera, `2.5` solo puede ser un `Float`, y arrastra al `2`.» / «Un literal con punto decimal o con exponente es un `Float`.» / «`3.0` solo puede ser un `Float`».
Problema: más fuerte de lo que es cierto, y en tensión con el mensaje de la l. 653 (`OfScientific Nat`), que muestra que Lean *intenta* leer `2.5` en otro tipo. Un literal decimal es tan polimórfico como `2`: toma cualquier tipo que sepa leerlo y, sin contexto, es `Float`. Ejecutado: `#eval (2.5 : Float32)` responde `2.500000`; con Mathlib (capítulo 26) valdrá también para racionales y reales.
Corrección propuesta: l. 624, «`2.5` no puede ser un `Nat` ni un `Int`; de los tipos de este capítulo solo `Float` sabe leerlo, y arrastra al `2`.» L. 663, «Un literal con punto decimal o con exponente es un `Float` si el contexto no pide otra cosa.» Mismo ajuste en la solución 7.1.
Severidad: leve. Comprobado por ejecución.

**T4. L. 72, 426, 521 y 561.** «por eso no existe ningún `return`»; «**El `else` es obligatorio.**»; «una función de tipo `Nat → Nat` no tiene manera de imprimir un mensaje»; «Hay tres construcciones que no evalúan todo lo que contienen».
Problema: cuatro absolutos que el propio libro tendrá que matizar. (a) `return`, el `if` sin `else` y la reasignación existen dentro de la notación `do` (sección 12.6, titulada «imperativo solo en apariencia»); el capítulo 12 lo reconcilia, pero aquí no hay aviso y el resumen lo repite («No hay sentencias ni `return`»). (b) Una función `Nat → Nat` sí puede escribir en pantalla con las utilidades de depuración: ejecutado, `#eval dbgTraceVal 3 + 1` escribe `3` y responde `4`; el capítulo 10 se encontrará con la traza de `a[i]!`. (c) Tampoco se evalúa el cuerpo de un `fun` hasta que se aplica (lo decía el capítulo 3, l. 245), y el capítulo 8 añadirá `match`; «tres» vale solo para lo visto hasta aquí.
Corrección propuesta: l. 72, «…y por eso no hay ningún `return` (el capítulo 12 presentará una notación que lo imita, sin dejar de ser una expresión)». L. 521, «…no tiene manera de imprimir un mensaje ni de consultar el reloj (dejando aparte unas pocas utilidades de depuración)». L. 561, «De las construcciones vistas hasta ahora, tres no evalúan todo lo que contienen».
Severidad: leve. (b) comprobado por ejecución; (a) y (c), contra `12-efectos.md` (l. 9, 511–545) y `03-calculo-lambda.md` (l. 245).

## Código sospechoso

Comprobado por ejecución: `lake lean Cap07.lean` (126 líneas de respuesta, todas iguales a los comentarios; un único aviso, el `sorry` de `triple`), `lake lean Cap07_Soluciones.lean` (todas las respuestas coinciden con `F-soluciones-07.md`), `lake lean Cap07_Ejercicios.lean` (solo avisos de `sorry`). `revision/comprobar-bloques.py`: todos los bloques `lean` del capítulo y de las soluciones están literalmente en los archivos de código (los «no encontrados» son bloques `text` de mensajes, con otra sangría, y los cálculos a mano). Los seis bloques de Python y TypeScript están literalmente en `cap07.py` y `cap07.ts`; `mypy --strict`, `pyright` y `tsc --strict` no dan errores y la ejecución imprime los valores de los comentarios (`3`, `6`, `7`, `7`, `7`). Los once mensajes impresos (`Nat.succ(5)`, `5.succ`, `answer` duplicado, `Type mismatch`, `add 3`, `expected 'else'`, `Application type mismatch`, `OfScientific Nat`, aviso y error de `sorry`, `import` fuera de sitio, `Invalid field` de la solución 7.9) se reprodujeron uno a uno.

Hallazgos:

**C1. L. 325–330.** «Para `#eval add 3`:» seguido de «`Pruebas.lean:1:0: error: could not synthesize a `Repr` or `ToString` instance for type`».
Problema: la posición `1:0` es imposible. `add` tiene que estar definida antes, así que la orden no puede estar en la línea 1 (sola en el archivo daría `Unknown identifier`). Ejecutado con `def add` en la línea 1 y `#eval add 3` en la 2: el mensaje empieza por `Pruebas.lean:2:0`. `codigo/Cap07.lean` (l. 107–108) dice precisamente `2:0`, así que el capítulo y su archivo de código discrepan. En los demás mensajes del capítulo (l. 142, 653, 952, 958) la línea sí cuenta la definición previa.
Corrección propuesta: cambiar `1:0` por `2:0` en la l. 328 y escribir «Para `#eval add 3`, en la línea siguiente a la definición de `add`:».
Severidad: leve. Comprobado por ejecución.

**C2. L. 1062 (ejercicio 7.8) y su solución.** «Después escribe `withDiscount`, que aplica un descuento dado en tanto por ciento a un precio en céntimos, redondeando hacia abajo.»
Problema: no dice qué se redondea. La solución redondea el precio final (`cents * (100 - percent) / 100`); la lectura igual de natural «redondea hacia abajo el descuento» (`cents - cents * percent / 100`) da lo mismo en el único caso de prueba (`964`) y otro resultado en general: con 1201 céntimos y un 20 %, 960 frente a 961. Como las soluciones dicen «si la tuya da los mismos resultados […] es buena», el lector no puede saber que su versión es distinta.
Corrección propuesta: «…redondeando hacia abajo el precio final», y añadir a la plantilla `-- #eval withDiscount 20 1201    -- 960`.
Severidad: leve. Aritmética comprobada a mano; el caso de prueba actual, por ejecución.

## Otros

- **`toUpper` solo trata ASCII (l. 726 y 736).** Ejecutado: `"ñandú".toUpper` da `"ñANDú"` y `'á'.toUpper` da `'á'`. El capítulo no afirma lo contrario, pero en un libro en español, que dos líneas antes usa `"año"`, el lector lo probará. `revision/PROCEDIMIENTO.md` ya lo anota como hallazgo de la versión; basta una frase: «`toUpper` solo convierte las letras sin tilde de la `a` a la `z`».
- **L. 915, «En VS Code no hay que hacer nada especial».** No se ha podido comprobar (no hay VS Code en el entorno). La sección 6.3 (l. 192) advierte de que los cambios en un archivo importado no se propagan solos y hay que reiniciar el archivo; si el lector retoca `Geometry.lean` después de abrir `Pruebas.lean`, le hará falta. Convendría recordarlo aquí con media frase.
- **`Unit` en TypeScript (l. 773 y 785).** El capítulo 3 (l. 503) decía que el tipo unit es «el tipo de `None` en Python y de `null` en TypeScript»; aquí se da `void`, `undefined`. Las dos comparaciones son defendibles, pero no son la misma; la tabla de la l. 785 podría decir `void`, `undefined`, `null`.
- **Cabecera de `codigo/Cap07.lean` (l. 3).** Recomienda `lean Cap07.lean`, cuando el capítulo enseña que desde aquí se usa `lake lean` (l. 915–926). Funciona porque el archivo no importa nada; es solo una incoherencia de estilo.
