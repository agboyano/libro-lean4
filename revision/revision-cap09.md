Archivo de trabajo; no forma parte del libro.

# Revisión independiente — Capítulo 9 (`09-recursion-y-totalidad.md`, `F-soluciones-09.md`)

Entorno: Lean 4.36.0 (`lake lean` dentro de `codigo/`), Python 3.14.10, mypy `--strict`, pyright, `tsc --strict --noEmit --target es2022`, Node 26.13.1. Las referencias de línea son de `09-recursion-y-totalidad.md` salvo que se indique otro archivo.

Resumen: 9 hallazgos (0 graves, 3 medios, 6 leves). El capítulo está en buen estado. Todas las salidas de `#eval`/`#check`/`#print` y los doce mensajes de error impresos o citados coinciden con lo que escribe Lean 4.36.0, y todas las remisiones a otras secciones contienen lo que se dice. Los tres hallazgos medios son afirmaciones generales que el propio Lean desmiente en casos que el lector puede encontrar con el material del capítulo.

## Regla de exposición

Sin hallazgos que sean violaciones. Lo comprobado:

- Las 14 filas que `REGISTRO.md` atribuye al capítulo 9 (líneas 194–207) se explican en la sección indicada.
- Nombres de biblioteca y operadores usados: `max`, `Nat.gcd` (registro, 7.1/7.7), `^`, `%`, `/` (6.5, 7.7), `≤`, `<` (7.4), `fun` (7.3), `where`, `let` (7.4), `&&`/`||` y su cortocircuito (7.6, usado en la solución 9.2), `sorry` (7.9), `#print` (7.2), `#check (f)` (7.2), `deriving Repr` (8.6), `nomatch`, `Impossible` (8.7), `MyList.headOr` (8.5, l. 829 del capítulo 8). Todos están en el registro antes del capítulo 9.
- No hay polimorfismo, `Option`, `List`, tácticas, `theorem`, `omega` ni `decreasing_by` escritos en código. `Prop` no aparece.
- Remisiones abiertas y cotejadas: 1.5 (`converse_loop`), 4.6 (definición de función total, «tres exigencias en una», la proposición «un lenguaje total cuyo tipo vacío no tiene valores es consistente», `false_by_recursion`, `noProofs[0]`, el problema de la parada en l. 788), 4.7 (el «precio»), 7.2 (l. 145, nombres definidos antes), 7.3 (lectura lógica), 7.4 (`n < m` como proposición), 7.6 (razonamiento ecuacional), 7.7 (`7 / 0`, l. 597, con promesa al capítulo 9), 8.4 (l. 607, «lo que se rompería sin ella»), 8.5 (l. 819, valores finitos; l. 892, la receta y `MyList.length`), 8.7 (l. 1096, «función honrada»), motivación del capítulo 8 (`loose_area(typo)`, `raise` «por si acaso»). Hacia delante: 10.2 (`Option`), 12.6 (`for`), 21.8 (`gcdMod` con `decreasing_by`: `apply Nat.mod_lt; omega`, una línea), 22.1 (inducción como función recursiva), 24 (otra ordenación). Todas contienen lo que el capítulo dice.

Adelantos deliberados y señalados en el texto, que considero aceptables:

- `=` en el bloque de `bits` (l. 559), explicado en la caja inmediatamente posterior (l. 569), en versión mínima y con remisión al capítulo 18.
- «well-founded recursion» en los mensajes de 9.3 (l. 455), con remisión expresa a 9.4 (l. 458).
- `have`, `decreasing_by`, «tactic» dentro de los mensajes (l. 593–595): «tres sugerencias, que por ahora no podemos seguir» (l. 603); `decreasing_by` vuelve en l. 703, solo nombrado y con remisión al capítulo 21.
- `¬`, `⊢`, `h✝` (l. 597–598): explicados línea a línea en l. 605–607, antes de volver a usarse (l. 664, 717, 739).
- «un procedimiento automático […] que estudiaremos en el capítulo 21» (l. 579): `omega` no se nombra.
- `False` (l. 501), como anuncio de la Parte III. La solución 9.4 (`F-soluciones-09.md`, l. 99–103) lo muestra dentro de un mensaje (`⊢ False`) y lo glosa en el sitio («tendría que demostrar lo falso»): aceptable.
- `nonempty` en el mensaje de l. 784–786, glosado en l. 789.

## Afirmaciones técnicas dudosas

### T1. La definición de recursión estructural admite, leída al pie de la letra, funciones que Lean rechaza y que no terminan — media

- Línea 93: «Una función es *recursiva estructural* (structurally recursive) si cada llamada recursiva recibe, en el lugar de uno de sus argumentos, una parte de ese argumento obtenida con un patrón. Lean acepta toda definición recursiva estructural sin pedir ninguna justificación.» Se repite en el resumen (l. 1031).
- Falta exigir que sea **el mismo argumento en todas las llamadas**. Tal como está, esta función cumple la definición (la primera llamada recibe `n`, parte del primer argumento; la segunda recibe `m`, parte del segundo) y Lean la rechaza; además no termina (`g 2 2` llama a `g 1 3`, que llama a `g 2 2`):

  ```lean
  def g : Nat → Nat → Nat
    | 0, _ => 0
    | _, 0 => 0
    | n + 1, m + 1 => g n (m + 2) + g (n + 2) m
  ```

  El texto lo da a entender después («la recursión es estructural en el segundo», l. 124), pero la definición es la que el lector aplicará en el ejercicio 9.4.
- Propuesta: «…si hay un argumento, el mismo para todas las llamadas recursivas, en cuyo lugar cada una recibe una parte suya obtenida con un patrón.» Y en el resumen: «…si cada llamada recursiva recibe, siempre en el lugar del mismo argumento, una parte de él».
- Comprobado por ejecución: `g` se rechaza con `failed to infer structural recursion: Cannot use parameter #1 … Cannot use parameter #2 … Could not find a decreasing measure`.

### T2. «Una función recursiva de cola no gasta pila» es falso para la recursión mutua, que es el ejemplo de 9.1 — media

- Líneas 328–330: «Una función es *recursiva de cola* (tail recursive) si todas sus llamadas recursivas están en posición de cola.» / «Una llamada en posición de cola no necesita guardar nada para la vuelta, y Lean la ejecuta como un salto: una función recursiva de cola no gasta pila, por muchas vueltas que dé.» También en el resumen (l. 1032) y en el registro.
- Lean solo convierte en salto la llamada de cola de una función **a sí misma**. `isEven`/`isOdd` (l. 175–183) son recursivas de cola según la definición —y 9.1 llama «llamada» recursiva también a la que va «a la compañera» (l. 189)—, y agotan la pila igual que `sumTo`:
  - `#eval isEven 1000000` responde `true`;
  - `#eval isEven 10000000` aborta el proceso con el mismo `deep recursion was detected at 'interpreter'` y una traza `#1 isOdd`, `#2 isEven`, …
- Importa más adelante: el analizador del capítulo 13 es un bloque `mutual`.
- Propuesta, tras la frase de l. 330: «Esto vale para la llamada de una función a sí misma, que es el caso de `go`. En un bloque `mutual`, las llamadas a la compañera no reciben ese trato: `isEven 10000000` agota la pila aunque todas sus llamadas estén en posición de cola.» O, más breve, acotar la definición: «…si todas las llamadas que se hace a sí misma están en posición de cola».
- Comprobado por ejecución (las dos órdenes de arriba; `sumToAcc 10000000` sí responde `50000005000000`).
- Nota menor ligada a esto: la única evidencia que da el capítulo es `#eval`, es decir, el intérprete; el mensaje de l. 340 lo dice (`at 'interpreter'`). La conclusión es la misma en código compilado, pero el texto no distingue.

### T3. La condición de `partial`: no es que el tipo «del resultado» tenga habitantes, ni basta con que los tenga — media

- Línea 1036 (resumen): «Solo se admite si el tipo del resultado tiene habitantes.» Línea 789: «Lean necesita saber por otra vía que el tipo tiene algún habitante. `Nat → Nat` los tiene. `Nat → Impossible` no tiene ninguno».
- Dos desajustes, los dos comprobados:
  1. El tipo que cuenta es el de la función entera, no el del resultado. `partial def pImp (i : Impossible) : Impossible := pImp i` **se acepta** (`#print` da `opaque pImp : Impossible → Impossible`), aunque el tipo del resultado esté vacío: `Impossible → Impossible` está habitado por la identidad. La línea 789 y la solución 9.7.4 lo dicen bien; el resumen, no.
  2. No basta con que el tipo esté habitado: Lean tiene que *encontrar* un habitante con unas pocas estrategias automáticas. `partial def pTree (n : Nat) : Tree := pTree (n + 1)` **se rechaza** con el mismo mensaje que `anything` (`could not prove that the type Nat → Tree is nonempty`), y `Tree` tiene habitantes de sobra. Con `MyList` pasa igual. Son los tipos del propio capítulo: el lector que pruebe `partial` con ellos recibe el error de `anything` y, con la explicación de l. 789, concluirá que su tipo «no tiene ninguno». El capítulo 13 (13.5, «`partial` exige un tipo habitado», `deriving Inhabited`) da el remedio, pero el 9 no avisa.
- Propuesta para l. 789, al final del párrafo: «“Saber” es literal: Lean busca el habitante por su cuenta, con unos pocos métodos, y si no lo encuentra rechaza la definición aunque el tipo esté habitado. Con `Nat → Tree` ocurre: el mensaje es el mismo, y su última línea propone un remedio que veremos en el capítulo 11.» Para el resumen: «Solo se admite si Lean sabe que el tipo de la función tiene algún habitante.»
- Comprobado por ejecución (los dos `partial def` de arriba, más `partial def pList (l : MyList) (n : Nat) : MyList`, que se acepta porque un parámetro tiene el tipo del resultado).

### T4. «De `collatzSteps` no se podrá demostrar nada»: con `native_decide` sí — leve

- Línea 769: «De `collatzSteps` no se podrá demostrar nada: ni que `collatzSteps 27` vale 111, ni siquiera que `collatzSteps 1` vale 0». Línea 791: «no permite demostrar con ellos nada». Resumen, l. 1036.
- `theorem t1 : collatzSteps 1 = 0 := by native_decide` se acepta en 4.36.0; `#print axioms t1` muestra `[t1._native.native_decide.ax_1_1]`. Es coherente con lo que el propio libro cuenta en 25.8 (`native_decide` «deja como axioma la afirmación “el programa compilado respondió `true`”»), pero contradice la frase tal como está. Sí fallan `rfl`, `by decide` y `unfold` (comprobado).
- Propuesta: «El kernel no podrá demostrar nada que dependa de su cuerpo» o añadir «(salvo fiándose del compilador, que es añadir un axioma: capítulo 25)». Lo mismo vale para 13.1, l. 80, que cita esta sección.
- Comprobado por ejecución.

### T5. «Las únicas salvedades» de la totalidad no son las únicas — leve

- Línea 432: «Las únicas salvedades van marcadas en el código: `sorry`, que deja un aviso, y la palabra `partial`».
- `unsafe def u (n : Nat) : Impossible := u n` se acepta sin aviso (comprobado); también existen `axiom` e `implemented_by`. Todas van marcadas en el código, que es lo que importa, pero no son dos. El capítulo 25 presenta los axiomas, así que la frase quedará desmentida por el propio libro.
- Propuesta: «Las salvedades van todas marcadas en el código. Las dos que usa este libro por ahora son `sorry`, que deja un aviso, y la palabra `partial`…».

### T6. `decreasing_by` no está en la «tercera línea» del mensaje — leve

- Línea 703: «El mensaje sugiere el remedio en su tercera línea: una cláusula `decreasing_by`».
- En el mensaje impreso (l. 692–695) `decreasing_by` está en la cuarta línea; es la tercera *sugerencia* (así las llama la l. 603).
- Propuesta: «en su tercera sugerencia».

Comprobado y sin objeción: los mensajes de `half`, `loop`, `anything`, `fromCoin`, `bitsBool`, `gcdMod`, `grow`, `collatz`, `partial def anything` y `search` con `mid` (l. 664) son literales; `bits` y `countFrom` se aceptan sin cláusula y `termination_by?` responde `hi - lo`; `gcdSub` sin sus dos primeras ramas se rechaza (`⊢ b - a < b`); `divide` sin la rama `d = 0` se rechaza (`⊢ n - d < n`); sin `termination_by`, el mensaje de `gcdMod` es en efecto más largo (tabla de medidas); `isEven`/`isOdd` se compilan por recursión estructural (`Nat.brecOn`); `r3` y `r4` van por recursión bien fundada (`WellFounded.Nat.fix`); una `def` corriente que llama a `collatzSteps` se acepta y se evalúa; `#print collatzSteps` da `opaque collatzSteps : Nat → Nat`; `sumTo 1000000` responde y `sumTo 10000000` aborta con 1.525.001 líneas de salida.

## Código sospechoso

### C1. `cap09.py`: el comentario con el mensaje de `ZeroDivisionError` depende de la versión de Python — leve

- `codigo/cap09.py`, última línea: `# ZeroDivisionError: integer division or modulo by zero`.
- Con Python 3.14.10 (el instalado en esta máquina) el programa escribe `ZeroDivisionError: division by zero`. La cabecera del archivo dice «Requiere Python 3.12 o posterior», y la autoverificación se hizo con 3.13. El texto del capítulo (l. 541) solo nombra la excepción y no está afectado.
- Propuesta: dejar el comentario en `# ZeroDivisionError: …` con una nota («el texto cambia en Python 3.14»), o imprimir solo `type(error).__name__`.
- Comprobado por ejecución.

Sin más hallazgos. Lo comprobado:

- `lake lean Cap09.lean`: 41 salidas, todas iguales a sus comentarios y a las del capítulo. `lake lean Cap09_Soluciones.lean`: 33 salidas, todas iguales. `lake lean Cap09_Ejercicios.lean`: 16 avisos `declaration uses sorry` y nada más.
- Coincidencia literal, línea a línea, de todos los bloques `lean`, `python`, `typescript` y `text` del capítulo y de las soluciones con los archivos de `codigo/`; las únicas líneas sin correspondencia son los cinco cálculos a mano (`factorial 3`, `sumToAcc 3`, `loop 0 = loop 0 + 1`, las dos ecuaciones de `sumTo`, `sumOdds 3`), que he repasado y son correctos.
- `mypy --strict` y pyright sobre `cap09.py` y `cap09_ejercicios.py`: sin errores. `tsc --strict --noEmit --target es2022 cap09.ts`: sin errores. Ejecución: `405450`, `RecursionError` en `sum_to(10000)` y en `sum_to_acc(10000)`, `50000005000000`; `12502500` y dos `RangeError` (en Node 26; el texto dice «Node 22», no lo he podido reproducir en esa versión).
- Soluciones: los mensajes de `isMultipleOfThree` incompleta, `r2` y `r5` acaban como se dice; `smallTree.mirror.contains 1` da `false`; `(chain 1000).depth` da `1000`; `(Tree.build 0 1000).depth`, `10`. Todas las soluciones responden a su enunciado. Los tiempos de `r1 30` y `r1 33` son aquí el doble (1,2 s y 4,2 s, contando el arranque de `lake`); el texto dice «en la máquina del libro».

## Otros

- **Ejercicio 9.4, mensajes no vistos (leve).** `r2` y `r5` producen una forma de mensaje que el capítulo no enseña: `failed to infer structural recursion: Cannot use parameter #1: failed to eliminate recursive application`, seguido de `failed to prove termination` con `⊢ False`. La solución cita solo el final. Bastaría una frase en la solución: «La primera mitad del mensaje dice que la recursión no es estructural (“failed to eliminate recursive application”); la segunda, que tampoco ha servido el segundo método».
- **Línea 340.** El bloque acaba en «`flag).`», pero la primera línea real sigue («This flag can be set in the `weakLeanArgs` field…»). El texto dice «el mensaje empieza así», de modo que no lo cuento como defecto; quedaría más claro con unos puntos suspensivos al final del bloque.
- **Línea 813**, «total y transparente»: «transparente» no se ha definido (es el antónimo evidente de «opaca», de l. 767). El capítulo 13 lo reutiliza (objetivos, l. 10). Una aposición bastaría: «transparente: la lógica ve su cuerpo».
- No se menciona que las definiciones por recursión bien fundada son `@[irreducible]` (`#print bits` lo muestra). No es un error del capítulo —no afirma lo contrario—, y el capítulo 21 lo trata (`simp [bits]`); lo anoto porque la frase de l. 460, «una definición es una ecuación, y permite sustituir cada lado por el otro», el lector la aplicará a `bits` en el capítulo 18.
