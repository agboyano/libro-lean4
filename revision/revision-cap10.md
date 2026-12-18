Archivo de trabajo; no forma parte del libro.

# Revisión independiente del capítulo 10

Archivos revisados: `10-polimorfismo.md` (1245 líneas), `F-soluciones-10.md` (254 líneas), `codigo/Cap10.lean`, `Cap10_Ejercicios.lean`, `Cap10_Soluciones.lean`, `cap10.py`, `cap10.ts`. Contraste con `REGISTRO.md` (filas 10.1–10.7 y «Conocimientos que se asumen») y con los capítulos 1–9; para las remisiones hacia delante, con los capítulos 11, 12, 21 y 24.

Entorno de las comprobaciones: Lean 4.36.0 (`lake lean` en `codigo/`, archivo temporal `RevTmp10.lean`, ya borrado), Python 3.14.10, mypy 2.3.1, pyright 1.1.414, tsc 6.0.2, Node 26.13.1. Copias de Python y TypeScript en `/tmp/claude-1000/s/497971668716/scratchpad/rev10/`. No se ha tocado ningún archivo del repositorio salvo este informe.

**Balance:** ningún hallazgo grave. 1 hallazgo medio (qué tipos admiten `a[i]!`) y 8 leves. Todo el código compila, las 135 + 54 salidas de `#eval`/`#check` coinciden con sus comentarios, y los mensajes de error citados son los que imprime Lean 4.36.0.

## Regla de exposición

Comprobado: cada término, símbolo y nombre de Lean del capítulo contra el registro y los capítulos 1–9. Las diecinueve filas que el registro atribuye al capítulo (10.1–10.7) están explicadas en la sección que dice. Todas las remisiones «sección N.M» se han abierto y contienen lo que se afirma: 7.2 (`Type`, l. 220 del cap. 7), 7.4 (decidibilidad), 7.5 (`|>`, `(· + 1)`, y `(· + ·)` con dos puntos), 7.7 (proposición decidible convertida en `Bool`, adscripción), 8.7 (`NatAndString`, `NatOrString`, `Impossible`, `nomatch`, la tabla), 8.6 (`BEq` junto a `deriving`), 9.2 (acumulador, `go` de `sumToAcc`, `MyList.reverse`, `Tree.insert`, recursión de cola), 9.3 (totalidad), 9.4 (medida, `termination_by`, `=` en condiciones, mensajes con `⊢`), 9.5 (promesa sobre `collatzFuel`), 4.2 (tipo función dependiente), 4.5 (unión con y sin etiqueta), 4.6 (`undefined` al indexar), 4.8 (`fun p => ⟨p.2, p.1⟩`), 1.4 (`pick_left`/`pick_right`, `converse`), ejercicio 7.4 (`swapArgs`, `Nat.sub`). Hacia delante: 11 (`BEq`, `Inhabited`, el orden «de siempre»), 12 (`for`, `Functor`), 21.8 (`a[i]` con prueba), 24 (`Sorting.insert`, importa `Cap10`): todas existen.

Menciones hacia delante señaladas como tales en el texto, y por tanto aceptables: `(α : Type) → α → α` («el capítulo 16 lo estudia», l. 82); `Type u_1` («hasta el capítulo 15… léelo como `Type`», l. 316; se explica cinco líneas después de su primera aparición en una salida de `#check`, mismo patrón que las cajas de `{α : Type}` y `@`); `?m.2` (glosado como «el hueco», l. 219); `[BEq α]` («cómo lo hace es el tema del capítulo 11», l. 688); `Inhabited` y las palabras `instance`/`type class`, que solo aparecen dentro de un mensaje de error citado y se glosan como «capacidad» (l. 766); `have` y `a[i]'h` dentro del mensaje de `a[i]` (l. 776–780, deuda declarada para el capítulo 21); el `for` del capítulo 12 (l. 721). No aparecen `do`, mónadas, `Type u` en código propio ni corchetes de instancia en código propio. `fun (total, result) x => …` (patrón en un `fun`) es sintaxis nueva que solo aparece en la solución 10.6, y la solución la explica.

Hallazgos:

1. **L. 447.** «`[2, 3, 5, 7]` es azúcar para `2 :: 3 :: 5 :: 7 :: []`».
   Problema: «azúcar» (sintáctico) no se ha usado ni definido en los capítulos 1–9 (búsqueda de «azúcar» en `01`–`09`: sin resultados). El libro lo define más tarde, en la l. 436 del capítulo 12: «azúcar sintáctico: una abreviatura que Lean deshace antes de comprobar los tipos».
   Corrección propuesta: «`[2, 3, 5, 7]` es una abreviatura de `2 :: 3 :: 5 :: 7 :: []`», o adelantar aquí la glosa del capítulo 12.
   Severidad: leve. Comprobado con búsqueda en los capítulos anteriores.

2. **L. 1035 y 1203 (y `F-soluciones-10.md` l. 19).** «`-- #eval swapArgs String.append "b" "a"      -- "ab"`» y «`-- #eval CurryHoward.uncurry Nat.add (3, 4)`».
   Problema: `String.append` y `Nat.add` no están en la fila «funciones de biblioteca usadas» del registro (7.1, 7.7) ni aparecen en los capítulos 6–9 (búsqueda sin resultados). `Nat.sub`, que va en la misma línea, sí se explicó en el ejercicio 7.4 («la resta de naturales como función»).
   Corrección propuesta: una frase bajo el bloque del ejercicio 10.1: «`String.append` es `++` como función, igual que `Nat.sub` era la resta», y bajo el del 10.8: «`Nat.add` es la suma como función».
   Severidad: leve. Comprobado con búsqueda; las tres órdenes funcionan (ejecutadas en `Cap10_Soluciones.lean`).

## Afirmaciones técnicas dudosas

Comprobado por ejecución, sin defecto: los cinco mensajes de error en bloque (`type expected`, `don't know how to synthesize implicit argument` con `?m.2`, `failed to prove index is valid`, `Application type mismatch` de `converse`, `Missing cases: none`) y los citados en línea (`Application type mismatch` de la lista mixta, `Type mismatch` de `first`, `failed to synthesize instance of type class Inhabited α`, `Missing cases: []`, `Missing cases: (Sum.inr _)`); `def typo (n : Nta) : Nta := n` se acepta; `#eval scores[7]!` escribe `Error: index out of bounds`, una traza y el resultado `0`, y `example : scores[7]! = 0 := rfl` se acepta («para la lógica es `0`»); `scores[1]` se acepta y `scores[4]` no; los tipos de `@List.foldl`, `@List.contains`, `@List.zip`, `@Option.getD`; los casos límite de `take`, `drop`, `head?`, `getLast?`, `zip`, `range 0`; `mypy --strict` y `tsc --strict` rechazan `head(xs) + 1` con los mensajes anotados, y `tsc --strict` acepta `const ghost: number = scores[7]`; el tipo `int | None` para `head(readings)`. Los dos cálculos a mano (`foldList`, `insertionSort [3, 1, 2]`) son correctos.

Hallazgos:

3. **L. 766.** «Con `Nat`, `String` y los demás tipos concretos de este capítulo, Lean lo encuentra solo. […] Hasta entonces, usa `a[i]!` solo con tipos concretos.»
   Problema: es falso para varios tipos concretos del propio capítulo. Con `Cap10` importado, estas cuatro definiciones se rechazan con `failed to synthesize instance of type class Inhabited …`:
   `def f1 (a : Array (MyList Nat)) : MyList Nat := a[0]!`, `def f2 (a : Array (Tree String)) : Tree String := a[0]!`, `def f3 (a : Array StringList) : StringList := a[0]!`, `def f4 (a : Array (Nat ⊕ String)) := a[0]!`.
   Sí funcionan `Nat × String`, `Option Nat` y `Nat → Nat`. La línea divisoria no es «concreto frente a genérico», sino si el tipo tiene declarado un valor por omisión; los tipos que declara el lector con `inductive` no lo tienen, y `Sum` tampoco. Un lector que siga el consejo con un `Array (Tree String)` se encuentra el mismo error sin explicación. La frase reaparece en el capítulo 11, l. 537 («Por eso funcionaba con los tipos concretos»).
   Corrección propuesta: «Con `Nat`, `String`, `Bool`, los pares y los `Option` de ellos, Lean lo encuentra solo. Con los tipos que declares tú (`MyList Nat`, `Tree String`), con `Nat ⊕ String` y en una función genérica no puede, y […]. Hasta entonces, usa `a[i]!` con los tipos básicos de la biblioteca; si aparece ese mensaje, usa `a[i]?`.»
   Severidad: media. Comprobado por ejecución.

4. **L. 627.** «`foldr` sigue la forma de la propia lista […]. No es recursiva de cola. Cuando el orden no importa, como en una suma, se usa `foldl`.»
   Problema: es cierto de la definición de `List.foldr`, pero no del código que se ejecuta. La biblioteca la sustituye al compilar por `List.foldrTR` (`@[csimp] theorem List.foldr_eq_foldrTR : @List.foldr = @List.foldrTR`, que pasa por un array), y no agota la pila: `#eval (List.range 20000000).foldr (· + ·) 0` responde `199999990000000`, mientras que un `foldr` escrito a mano con la misma recursión aborta con `deep recursion was detected` para esa lista. La frase da a entender un riesgo que `List.foldr` no tiene, y que sí tienen las funciones del lector (`mapList`, `sumList`).
   Corrección propuesta: «Su definición no es recursiva de cola (la biblioteca la ejecuta con una versión que sí lo es, pero un `foldr` escrito por ti agotaría la pila con una lista muy larga). Cuando el orden no importa, como en una suma, lo habitual es `foldl`.»
   Severidad: leve. Comprobado por ejecución y en `Init/Data/List/Impl.lean` de la toolchain.

5. **L. 960.** «(El espacio de nombres evita choques con la biblioteca, que tiene sus propias versiones.)»
   Problema: no hay choque que evitar. Las versiones de la biblioteca llevan prefijo (`Prod.swap`, `Sum.swap`, `Function.curry`), y `swap`, `orSwap`, `modusPonens`, `curry` y `uncurry` definidas en la raíz, tal como están impresas pero sin `namespace`, compilan y se evalúan sin error ni aviso en 4.36.0. (Lo mismo ocurre, por cierto, con `insert` e `insertionSort` de la sección 10.6 definidas en la raíz: compilan; ahí el texto solo dice que «la biblioteca tiene ya una función llamada `insert`», lo cual es cierto y es una precaución razonable.)
   Corrección propuesta: «(El espacio de nombres las agrupa y las distingue de las versiones de la biblioteca, como `Prod.swap` y `Function.curry`.)»
   Severidad: leve. Comprobado por ejecución.

6. **L. 132.** «Si usas un nombre de tipo que no existe, Lean 4.36.0 no protesta: lo toma por una variable de tipo y la añade él mismo como argumento implícito.»
   Problema: solo ocurre en la cabecera de una definición. En el cuerpo, Lean sí protesta: `def typo5 (n : Nat) : Nat := let m : Nta := n; m` da `Unknown identifier 'Nta'`, y en el campo de una `structure` da otro error. Dicho sin esa restricción, el lector puede creer que una errata en un tipo nunca se detecta donde está.
   Corrección propuesta: «Si en la cabecera de una definición (los parámetros o el tipo del resultado) usas un nombre de tipo que no existe, Lean 4.36.0 no protesta: […]».
   Severidad: leve. Comprobado por ejecución (`#check @typo` responde `{Nta : Sort u_1} → Nta → Nta`).

7. **L. 490.** «Todas se llaman con la notación de punto, porque sus nombres completos empiezan por `List.`».
   Problema: en el bloque al que se refiere hay cuatro que no: `List.range 5` y `List.replicate 3 "eco"` se llaman con el nombre completo (su primer argumento no es una lista), y `++` y `primes[2]?` son notaciones.
   Corrección propuesta: «Casi todas se llaman con la notación de punto […]. `List.range` y `List.replicate` no reciben una lista, y se escriben con el nombre completo.»
   Severidad: leve. Comprobado por lectura del bloque (l. 472–485).

8. **L. 764.** «No es una excepción, porque no se puede capturar ni interrumpe el cálculo».
   Problema: es el comportamiento por omisión, no una propiedad fija. Con la variable de entorno `LEAN_ABORT_ON_PANIC=1`, el mismo `#eval scores[7]!` aborta el proceso (`lake lean` termina con código 134 tras el mensaje).
   Corrección propuesta: añadir «por omisión» («ni, por omisión, interrumpe el cálculo»), o una nota: «se puede pedir que un pánico detenga el programa, con la variable de entorno `LEAN_ABORT_ON_PANIC`».
   Severidad: leve. Comprobado por ejecución.

9. **L. 746.** «Lean no tiene excepciones ni puede mentir sobre el tipo».
   Problema: dicho en absoluto, choca con la sección «`throw` y `try … catch`» del capítulo 12 (l. 488), que usa esas palabras clave. El capítulo 12 lo matiza bien en su l. 44: «En Lean no hay excepciones que vuelen por encima del código».
   Corrección propuesta: «Lean no tiene excepciones que se salten el tipo del resultado, ni puede mentir sobre él».
   Severidad: leve. Comprobado abriendo el capítulo 12 (la misma frase absoluta está en la definición de totalidad de 9.3; conviene matizar las dos a la vez).

## Código sospechoso

Sin hallazgos. Lo comprobado:

- `lake lean Cap10.lean`: 0 errores, 0 avisos; las 135 salidas de `#eval`/`#check` coinciden, una a una, con el comentario que las acompaña (script propio sobre `lean --json`). `Cap10_Soluciones.lean`: 54 salidas, 0 discrepancias, 0 avisos. `Cap10_Ejercicios.lean`: solo los avisos de `sorry` y las seis respuestas del ejercicio 10.6.
- `revision/comprobar-bloques.py`: todos los bloques `lean` del capítulo y de las soluciones están literalmente en los archivos de `codigo/`; los ocho bloques `text` que el script no localiza son los mensajes de error y los dos cálculos a mano, que en los `.lean` van sangrados dentro de comentarios. Los he comparado a mano y con la salida real de Lean: coinciden.
- `cap10.py`: `mypy --strict` y `pyright` sin errores; la salida de `python3` coincide con los comentarios. `cap10.ts`: `tsc --strict --noEmit --target es2022` sin errores; la salida de Node coincide. Todos los fragmentos de Python y TypeScript del capítulo están en esos archivos.
- Ejercicios: cada solución responde a su enunciado y produce las salidas anunciadas. Casos adicionales probados: `collatzSteps? 112 27 = some 111` y `collatzSteps? 111 27 = none`; `sortsCorrectly` rechaza un resultado con elementos de más (`fun l => l ++ [0]`) y uno con repeticiones cambiadas; `longest ["sol", "mar"] = some "sol"` (empate, gana la primera). La observación de la solución 10.5 se reproduce: con `fun t x => t.insertBy lt x` y `.leaf`, Lean da `Invalid field notation: Type of t is not known` (basta con escribir completo uno de los dos nombres, `Tree.leaf` o `Tree.insertBy`; la solución escribe los dos, que también vale).

## Otros

- **L. 138–151 y 647–655.** Los fragmentos de Python usan `Callable` y `reduce` sin la línea de importación, que sí está en `cap10.py` (`from collections.abc import Callable`, `from functools import reduce`). Copiados tal cual no pasan mypy. El capítulo 1 ya presentó `Callable`, y la prosa nombra `functools.reduce`; bastaría una línea `from functools import reduce` en el segundo bloque. Leve.
- **L. 172.** «los parámetros de tipo pertenecen a un nivel aparte del lenguaje […] que solo existe para el verificador»: en TypeScript es exacto (se borran); en Python los parámetros de `def f[A]` existen al ejecutar (`f.__type_params__`), aunque no influyen en el cálculo. Matiz menor; no lo cuento como hallazgo.
- Al escribir este informe había en el árbol de trabajo cambios ajenos a esta revisión (`07-…`, `08-…`, `codigo/RevTmp09.lean`, informes de los capítulos 6–8), de otras revisiones en curso. No los he tocado.
