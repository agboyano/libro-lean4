Archivo de trabajo; no forma parte del libro.

# Revisión independiente — Capítulo 24 (Especificar y verificar funciones)

Archivos revisados: `24-verificacion.md`, `F-soluciones-24.md`, `codigo/Cap24.lean`, `codigo/Cap24_Ejercicios.lean`, `codigo/Cap24_Soluciones.lean`, contrastados con `REGISTRO.md`, `13-mini-proyecto-evaluador.md`, `codigo/Cap13.lean` y los capítulos citados (10, 12, 17, 19, 21, 22, 23). Lean 4.36.0; las comprobaciones se hicieron en un archivo temporal `codigo/RevTmp24.lean`, ya borrado. No se ha modificado ningún archivo existente.

Resumen: 3 hallazgos de exposición (1 media, 2 leves), 11 de afirmaciones técnicas (4 medias, 7 leves), ninguno de código que no compile o de estados falsos, y 3 notas menores. Ninguno grave.

## Regla de exposición

**E1. `List.cons_append`, usado sin explicar — media — comprobado con Lean**

- Línea 397: «`rw [List.cons_append, run, run]`».
- El lema no está en el registro (la fila de 20.6 lista `List.length_append`, `List.reverse_append`, `List.append_assoc`…, no este) ni aparece en ningún capítulo anterior (`grep` en los capítulos 00–23: cero apariciones). La prosa que sigue (línea 403: «tras desplegar `run` a los dos lados») no lo menciona. Y no es un adorno: sin él, `rw [run]` no despliega el lado izquierdo, porque `(instr :: rest) ++ is₂` no tiene sintácticamente la forma `instr :: …` (comprobado: la prueba sin `List.cons_append` falla con la meta `run env (instr :: rest ++ is₂) stack = …` sin tocar).
- Corrección propuesta: una frase tras el bloque, del tipo «`List.cons_append : (a :: as) ++ bs = a :: (as ++ bs)` es la ecuación de `++` para una lista no vacía; hace falta para que el argumento de `run` empiece por `instr ::` y `rw [run]` pueda desplegarlo». Alternativa sin lema nuevo, comprobada: sustituir por `show run env (instr :: (rest ++ is₂)) stack = _` seguido de `rw [run, run]` (`show` es de 20.4).

**E2. `Except.pure` y el `rfl` que queda tras `simp` — leve — comprobado con Lean**

- Líneas 127, 133 y 313: «`simp [bind, Except.bind, pure, Except.pure]`». `Except.pure` no figura en el registro (12.3 solo da `Except.bind`). La línea 202 lo cubre a medias («con las definiciones de `>>=` y `pure` para `Except`»), sin decir por qué hay que dar dos nombres para cada cosa (el método de la clase y la función de la instancia).
- Líneas 223–224 y 509–510: `simp [eval, bind, Except.bind, hy]` seguido de `rfl`. El texto no dice por qué `simp` no cierra. La meta que deja en `eval_mkDiv` es `Except.ok (x / y) = pure (x / y)`: falta desplegar `pure`.
- Corrección propuesta: una frase en 24.2 («`bind` y `pure` son los métodos de `Monad`; `Except.bind` y `Except.pure`, las funciones con que la instancia de `Except` los implementa; `simp` necesita los cuatro para llegar a los `match`»). En `eval_mkDiv`, o bien mostrar la meta residual, o bien usar `simp [eval, bind, Except.bind, pure, Except.pure, hy]`, que cierra el caso sin `rfl` (comprobado).

**E3. `cases e with` sobre una expresión, sin ecuación — leve — comprobado contra los capítulos 19–23**

- Línea 125: «`cases eval env b with`» (y 131, 311, 398, 487, 492…). Hasta aquí `cases` se había aplicado a variables e hipótesis, y a expresiones solo en la forma `cases h : e with` de 23.8. La explicación es una frase (línea 174: «`cases` lo pregunta») y los estados muestran el efecto, pero no se dice lo que distingue esta forma de la de 23.8: sustituye `eval env b` en la meta por cada constructor y no deja ecuación en el contexto (por eso en `star_of_run`, línea 604, sí hace falta `hs :`).
- Corrección propuesta: añadir a la línea 174 «…sustituyendo `eval env b` por cada resultado posible en la meta. A diferencia de `cases h : e with` (sección 23.8), no guarda la ecuación: aquí no hace falta».

Menciones adelantadas correctas, que no se cuentan como defecto: `fun_cases` (línea 121) y `@cons …` (línea 823) se explican inmediatamente después del bloque en que aparecen; los tres axiomas (línea 1022) remiten expresamente al capítulo 25 y ya estaban nombrados en 21.7; `List.Perm` (línea 698), CompCert, seL4, CakeML y Coq solo se nombran. «Semántica de paso pequeño» (línea 593) estaba nombrada y descrita en 23.7.

## Afirmaciones técnicas dudosas

**T1. «Una simplificación puede reordenar» es falso para este `eval` — media — comprobado con Lean**

- `F-soluciones-24.md`, línea 84: «La regla general es que una simplificación puede reordenar o precalcular, pero no eliminar una subexpresión que podría dar un error.»
- `eval` evalúa de izquierda a derecha y devuelve el primer error (13.3). Reordenar operandos cambia *qué* error sale: `eval Env.empty (.add (.var "z") (.div (.num 1) (.num 0)))` da `unboundVar "z"` y con los sumandos intercambiados da `divByZero`; la desigualdad se demuestra con `intro h; cases h`. Una regla `a + b → b + a` violaría `simplify_correct`. Son además los dos `#eval` de `Cap13.lean`, líneas 132–134.
- Corrección propuesta: «…una simplificación puede precalcular, pero no eliminar una subexpresión que podría dar un error, ni cambiar el orden en que se evalúan dos que podrían darlo».

**T2. La procedencia de los axiomas no es la que dice el texto — media — comprobado con Lean**

- Línea 1022: «Son los dos que traen `simp` y `omega`.»
- Dos imprecisiones, ambas comprobadas con `#print axioms`:
  1. `compile_correct` y `evaluate_eq` no usan `omega` y dependen de `Quot.sound`. Según 21.7 («`simp`: `propext`; `omega`: `propext`, `Quot.sound`») el lector esperaría solo `propext`. `Quot.sound` entra por `simp only […, ihb, …]` al reescribir *dentro* del `fun next => …`: para eso `simp` usa `funext`, que depende de `Quot.sound`. Aislando el paso: reescribir solo con `iha` (fuera del ligador) da `[propext]`; reescribir con `ihb` (bajo el ligador) da `[propext, Quot.sound]`. Es justo el precio de lo que la línea 515 presenta como ventaja («`rw` no reescribe… `simp` sí»).
  2. `propext` no viene solo de las tácticas: lo traen las propias *definiciones* del capítulo 13. `#print axioms Evaluator.step`, `Evaluator.run`, `Evaluator.simplify` y `Evaluator.mkMulBad` dan `[propext]` (los `match` con alternativas que se solapan), mientras que `eval`, `compile`, `Sorting.insert` no dependen de ninguno. Por eso `mkMulBad_wrong` (solo `intro` y `cases`), `run_append`, `star_of_run` y hasta `theorem … : step env .add [] = .error .stackUnderflow := rfl` dependen de `propext`, y el `run_of_star` de las soluciones (línea 372, `[propext]` sin ningún `simp`) queda sin explicación.
- Corrección propuesta: «Son `propext` y `Quot.sound`, los mismos que vimos con `simp` y `omega`. No siempre llegan por donde uno espera: `Quot.sound` aparece en `compile_correct` porque `simp` reescribe bajo un `fun` (usa `funext`), y `propext` está ya en algunas definiciones del capítulo 13, como `step`, por la manera en que Lean compila sus `match`. `#print axioms` es la única forma fiable de saberlo.» Y en el punto 2 de la línea 1002, «los que la prueba *y las definiciones del enunciado* hayan usado».

**T3. «El elaborador puede tener errores, y no importa» es demasiado fuerte — media — no comprobado (argumento)**

- Línea 1001: «Las tácticas, `simp`, `omega` y el elaborador pueden tener errores, y no importa: lo que producen es un término, y el kernel lo comprueba».
- Vale para la *prueba*, no para el *enunciado*. El kernel comprueba el término que el elaborador produjo a partir del texto del enunciado; si el elaborador (o una notación, una coerción, un implícito, una instancia) convierte `eval env (simplify e) = eval env e` en algo distinto de lo que el lector entiende, el kernel lo aceptará igual. El elaborador y la presentación del enunciado sí forman parte de lo que se confía, y es coherente con la tesis del capítulo («lo que falla es el enunciado»).
- Corrección propuesta: «…pueden tener errores sin que eso permita demostrar algo falso: lo que producen es un término, y el kernel lo comprueba. (El elaborador sí interviene en otra cosa: es quien traduce el enunciado que lees al término que el kernel ve. Es una razón más para escribir enunciados sencillos.)»

**T4. La lista de «lo que hay que revisar» está incompleta — media — no comprobado (argumento)**

- Línea 986: «las que un usuario desconfiado tiene que revisar son los enunciados de cuatro teoremas y las definiciones de `Sorted`, `Perm` y `BigStep`.»
- No se dice cuáles son los cuatro teoremas (el capítulo tiene al menos cinco con nombre propio: `simplify_correct`, `compile_correct`, `evalCompiled_eq`, `evaluate_eq`, `insertionSort_correct`). Y faltan definiciones de las que depende el significado de esos enunciados: `compile_correct` mide `compile` contra `run`, de modo que `run` y `step` (la semántica de la máquina) son especificación y hay que leerlas; `BigStep` solo sirve si además se lee el enunciado de `bigStep_iff_eval` (capítulo 23), o bien hay que leer `eval`; y en todos los casos `Expr`, `Env`, `EvalError` y `Star`/`MStep` si se quiere `star_of_run`. La frase anterior («basta con entender las definiciones que menciona») es correcta; la enumeración no la cumple.
- Corrección propuesta: nombrar los teoremas y completar la lista, por ejemplo: «los enunciados de `simplify_correct`, `compile_correct`, `evaluate_eq` e `insertionSort_correct`, y las definiciones que mencionan y no son el programa que se verifica: `Expr`, `Env` y `eval` (o `BigStep` y el enunciado de `bigStep_iff_eval`), `step` y `run`, `Sorted` y `Perm`».

**T5. Las muestras de 13.8 sí detectan la regla mala — leve — comprobado con Lean**

- Línea 348: «Ninguna de las diez expresiones de muestra de la sección 13.8 habría detectado la regla mala si entre ellas no hubiera habido una con un error multiplicado por cero.»
- La frase es una tautología redactada como si fuera un fallo de las muestras, y deja la impresión contraria a la realidad: entre las diez está `"(1 / 0) * 0"`. Con un `simplifyBad` que usa `mkMulBad`, `holdsForSamples fun e => sameResult (eval sampleEnv (simplifyBad e)) (eval sampleEnv e)` da `false`.
- Corrección propuesta: «Las diez muestras de la sección 13.8 habrían detectado esta regla, pero solo porque una de ellas, `(1 / 0) * 0`, se puso a propósito. La demostración no depende de que a alguien se le ocurra el caso: obliga a pasar por todos.»

**T6. La propiedad 4 de 13.8 queda sin cobrar, y la frase sobre `stackUnderflow` atribuye al teorema lo que no dice — leve — comprobado con Lean**

- Líneas 33 y 21: la motivación anuncia «cinco propiedades» como deuda. El capítulo demuestra la 1, la 2 y la 3, y deja la 5 como ejercicio 24.3. La 4 («`eval` nunca devuelve `stackUnderflow`») no se demuestra, no se propone y no se menciona.
- Línea 569: «La rama `stackUnderflow` existe en el programa y no se toma nunca: el teorema lo demuestra de paso.» El enunciado `evalCompiled env e = eval env e` no dice eso por sí solo (sería compatible con que ambos lados dieran `stackUnderflow`); lo que lo muestra es `compile_correct` con la pila `[]` (el resultado es `[v]` o el error de `eval`). Que `evalCompiled` no devuelva nunca `stackUnderflow` necesita además la propiedad 4.
- Corrección propuesta: cambiar «el teorema lo demuestra de paso» por «`compile_correct` lo demuestra de paso: la pila final es siempre `[v]`», y añadir la propiedad 4 como ejercicio (o una frase que diga que queda sin hacer). Es demostrable con lo del capítulo: `theorem eval_ne_underflow (env : Env) (e : Expr) : eval env e ≠ .error .stackUnderflow`, por inducción sobre `e` con `cases ha : eval env a with` (comprobado: compila, unas cuarenta líneas).

**T7. Referencia cruzada: `evaluate` es de 13.6, no de 13.7 — leve — comprobado**

- Línea 571: «La función `evaluate` de la sección 13.7 elegía entre dos caminos…».
- `evaluate` se define al final de 13.6 (`13-mini-proyecto-evaluador.md`, línea 917, antes del título de 13.7), y así lo dice el registro y la propia lista de prerrequisitos (línea 21). En 13.7 se usa.
- Corrección propuesta: «La función `evaluate` de la sección 13.6, que el programa de la 13.7 usa para elegir…».

**T8. «Ya sabemos que no podía ser de otra manera, para ninguna sesión» — leve — no comprobado (argumento)**

- Línea 581. `evaluate_eq` habla de `evaluate` sobre valores `Expr`; una *sesión* pasa además por el analizador `partial`, por `IO` y por el código compilado, que la sección 24.7 declara fuera del teorema. La frase afirma aquí más de lo que el capítulo sostiene cuatro secciones después.
- Corrección propuesta: «Ya sabemos por qué: para cualquier expresión y cualquier entorno, los dos caminos calculan lo mismo. (Lo que el teorema no cubre de una sesión real se ve en la sección 24.7.)»

**T9. La cadena de ejecución: entorno «escrito en C» y compilador de C omitido; qué entra en la «base de confianza» — leve — no comprobado con Lean**

- Línea 1003: «el código que el compilador de Lean genera […], enlazado con un entorno de ejecución escrito en C y ejecutado por un procesador». El entorno de ejecución de Lean está escrito sobre todo en C++; lo que es C es el código que Lean genera (12.8). Y entre ese C y el ejecutable hay un compilador de C, que tampoco está verificado y falta en la lista. Cabría añadir que el código compilado no ejecuta las definiciones de `Nat` e `Int` que ve el kernel, sino implementaciones nativas.
- Línea 1024 frente a 1121: «Esta lista se llama *base de confianza*» se refiere a la lista numerada (kernel, axiomas, compilador y entorno de ejecución); el resumen dice «La base de confianza: el enunciado, el kernel, los axiomas usados, y el compilador…». O el enunciado está dentro o no; además, para la *verdad del teorema* el compilador no cuenta (solo para el comportamiento del ejecutable), y la definición única lo mezcla.
- Corrección propuesta: «…el código C que el compilador de Lean genera, traducido por un compilador de C, enlazado con un entorno de ejecución (escrito en C++) y ejecutado por un procesador». Y unificar: «kernel y axiomas para creer el teorema; además compilador y entorno de ejecución para creer que el ejecutable se comporta como la definición; el enunciado hay que leerlo aparte».

**T10. `Fin n` no es un subtipo; «imposible: no compila» — leve — comprobado con Lean (`#print Fin`)**

- Línea 972: «…y subtipos en las fronteras donde interesa que un invariante no se pueda olvidar. Ya has usado uno: `Fin n`». `Fin` es una estructura propia (`Fin.mk`, `Fin.val`, `Fin.isLt`), no un `Subtype`; el registro (17.2) lo dice así: «estructura propia con la forma de `{ k : Nat // k < n }`». En la misma frase, `a[i]` (21.8) no usa `Fin`: pide una prueba `i < a.size` aparte.
- Líneas 939 y 969: «`badSort` no compilaría» y «olvidarse de probar | imposible: no compila». Con `sorry` compila, con un aviso (19.9); la garantía es «no compila sin `sorry` ni axiomas».
- Corrección propuesta: «Ya has usado algo con la misma forma: `Fin n`, una estructura con un natural y la prueba de que es menor que `n`»; y en la tabla, «imposible sin `sorry`: no compila».

**T11. «El único punto de toda la prueba» — leve — comprobado con Lean**

- Línea 202: «Este es el único punto de toda la prueba en el que interviene un hecho de aritmética». En `eval_mkAdd` hay dos: `0 + y = y` en `case2` y `x + 0 = x` en `case4`, cerrados por el mismo `simp` (`simp?` da `Int.zero_add` en el primero).
- Corrección propuesta: «Este punto y su simétrico del cuarto caso (`x + 0 = x`) son los únicos de la prueba en los que…».

## Código sospechoso

Sin hallazgos de código que no compile ni de salidas inventadas. Comprobado:

- `Cap24.lean` y `Cap24_Soluciones.lean` compilan sin errores ni avisos (importados desde el archivo temporal); `Cap24_Ejercicios.lean` coincide con los enunciados del capítulo.
- Todos los bloques `lean` del capítulo y de las soluciones están literalmente en `Cap24.lean`, `Cap24_Ejercicios.lean`, `Cap24_Soluciones.lean`, `Cap13.lean` o `Cap10.lean` (las «citas» de los capítulos 10 y 13 son exactas).
- Los 24 estados de prueba del capítulo y los 12 de las soluciones coinciden línea a línea con la salida de Lean 4.36.0 (ejecutando `revision/cap24-estados*.lean`, y de forma independiente los de `eval_mkAdd`, `eval_mkDiv`, `run_append` y el intento con `rw`). El mensaje de error de `eval_mkMulBad` (líneas 319–334) es el real, salvo el nombre y la línea del archivo, que dependen de dónde se ejecute.
- «`rw` no reescribe bajo un `fun`» (línea 515): cierto; el error es `Did not find an occurrence of the pattern run env (compile b) ?stack`.
- Las seis salidas de `#print axioms` (líneas 1008–1019) y la de las soluciones (línea 372) son exactas. Ninguna declaración del capítulo ni de las soluciones depende de `Classical.choice`. El capítulo no llama «constructiva» a ninguna prueba.
- `List.Perm` tiene, en efecto, los cuatro constructores `nil`, `cons`, `swap`, `trans` (línea 698).
- Las soluciones responden a lo que se pide en los ocho ejercicios. La única objeción es de prosa (T1).

Dos observaciones que no llegan a defecto:

- El test de la línea 46 (`eval sampleEnv (simplify sample) = eval sampleEnv sample`) es poco expresivo: `sample` es `1 + x * 3` y `simplify` no la cambia. Un test con `2 * 3 + x` o `x + (5 - 5)`, que ya salen en 13.6, ejercitaría alguna regla.
- La solución 24.8 imprime `[propext]` para una prueba sin `simp` y no lo comenta; ver T2.

## Otros

- Prerrequisitos (líneas 17–25): la lista «del registro de conceptos, este capítulo usa» omite los capítulos 18–20, de los que el código usa `rw`, `rw … at`, `subst`, `exact`, `intro`, `cases`, `≠`, y la prosa, el kernel como juez (19.8), el elaborador (15.8), el borrado de pruebas (12.8) y `IO` (12.10). Leve.
- Línea 751: «el teorema sobre `insertionSort`, que es una inducción de dos líneas». `insertionSort_sorted` lo es; `insertionSort_perm` tiene cuatro. Leve.
- Línea 1026: «el asistente Coq». Desde 2025 se llama Rocq; bastaría «Coq (hoy Rocq)». Leve.
