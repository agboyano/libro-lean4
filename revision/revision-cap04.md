Archivo de trabajo; no forma parte del libro.

# Revisión independiente del capítulo 4

Archivos revisados: `04-la-correspondencia.md`, `F-soluciones-04.md`, `codigo/cap04.py`, `codigo/cap04.ts`, `codigo/cap04_ejercicios.*`, `codigo/cap04_soluciones.*`, `codigo/Cap04.lean` y las filas del capítulo 4 en `REGISTRO.md` (líneas 89–110). No se ha modificado ningún archivo existente. Versiones usadas: mypy 2.3.1, pyright 1.1.414, tsc 6.0.2, Python 3.13.3 (ejecución), Node 26.13.1, Lean 4.36.0.

Resumen: 13 hallazgos, ninguno grave. Regla de exposición: 4 leves. Afirmaciones técnicas: 1 media y 5 leves. Código: 1 leve. Otros: 2 leves, más el juicio sobre la longitud.

## Regla de exposición

Comprobado: los términos y símbolos del capítulo contra las filas `escrito` de los capítulos 1–3 y contra «Conocimientos que se asumen»; las 22 filas que el registro atribuye al capítulo 4 (todas están explicadas en la sección que indican); y todas las referencias cruzadas del capítulo y de las soluciones, abriendo el lugar citado: 1.2 (`x: Never = 0`), 1.3 (tabla del diccionario), 1.4 (`impossible`, proposición), 1.5 (`converse_loop`, `converse_raise`), ejercicio 1.4 (`apply`), 2.1, 2.2 (esquema), 2.3 (las dos derivaciones de `modus_ponens`), 2.4 ($A \lor A \to A$), 2.5 (no contradicción, «este caso no puede ocurrir», tabla de reglas), 2.6 (lista de nombres, `swap`, `compose` líneas 2, 3 y 5, `or_swap` líneas 3 y 5, corrección, búsqueda hacia atrás del tercero excluido), 2.7 (las tres derivaciones, citas literales, consistencia, tercero excluido), ejercicios 2.2, 2.5, 2.7, 2.8, 2.9 y sus soluciones, 3.3 («lo flexible»), 3.4 (árbol de `modus_ponens`, hipótesis con nombre, «el término dicta la derivación»), 3.5 (tabla, `swap`, cadena de reducción, `curry`/`uncurry`), 3.6 (los tres resultados, «El precio»), ejercicios 3.4, 3.6, 3.8, 3.9. Salvo E4, todas son correctas. Las tres derivaciones anotadas de 4.3 coinciden línea por línea con las de 2.7, y los términos de sus últimas líneas, con la cadena de 3.5. Las remisiones hacia delante (capítulos 5, 6, 8, 9, 10, 12, 14, 15, 16–17, 18) apuntan a capítulos que, según el registro, tratan lo anunciado.

Sección 4.8: es el único bloque `lean` de los capítulos 0–5 (comprobado con `grep`), va dentro de una caja «Vista previa», el párrafo anterior lo declara excepción y dice que no hace falta ejecutarlo, y nada posterior del capítulo (ejercicios, resumen) se apoya en su sintaxis. Lo doy por correctamente señalado. Única sugerencia, que no cuento como hallazgo: el registro dice que la vista previa «no cuenta como explicado», pero el texto no se lo dice al lector; bastaría añadir al final de la l. 857 «Todo lo que aparece en él se volverá a explicar desde cero en las Partes II y III».

No son violaciones: «problema de la parada» (l. 788) se explica en la misma frase; «subtipo» (l. 451), «alias» (l. 375) y `assert_never` (l. 468/476) se explican en el sitio; $\mathbb{N}$ entra en lo asumido.

### E1. «unión discriminada» en la tabla de 4.2, antes de definirse en 4.5 — leve

- Línea 133: «`Left[A]`, `Right[B]`, `match` | unión discriminada, `switch` | `or_swap`».
- Problema: el término se define en la l. 369 («En TypeScript era una *unión discriminada* (discriminated union)…»). El capítulo 3 construyó el tipo sin darle ese nombre (comprobado: no aparece en los capítulos 1–3).
- Corrección propuesta: en la celda, «objetos con campo `tag`, `switch`», que es como lo presentó la sección 3.5.
- Comprobado a mano (`grep`).

### E2. «tipo recursivo» nunca se introduce con ese nombre — leve

- Línea 19: «el tipo recursivo `SelfFn` del ejercicio 3.8»; l. 974: «comentarios de supresión, tipos recursivos e incluso errores del verificador»; l. 994; soluciones l. 318: «gracias a un tipo recursivo, que el cálculo no tiene».
- Problema: el capítulo 3 y el cuerpo de 4.6 (l. 762) dicen siempre «tipo definido en función de sí mismo»; «tipo recursivo» aparece solo en prerrequisitos, resumen, lista de conceptos y soluciones, sin presentación.
- Corrección propuesta: en la l. 762, «con un tipo definido en función de sí mismo (un *tipo recursivo*)».
- Comprobado a mano (`grep` en los capítulos 3 y 4).

### E3. «instancia el parámetro» — leve

- Línea 570: «El verificador instancia el parámetro `C` de `compose` con el tipo vacío, y no hay más que hacer.»
- Problema: «instanciar» un parámetro de tipo no se ha usado ni explicado en los capítulos 1–3 (comprobado con `grep`); el capítulo 1 dice que los tipos «los elige quien llama».
- Corrección propuesta: «El verificador elige el tipo vacío para el parámetro `C` de `compose`, y no hay más que hacer.»
- Comprobado a mano.

### E4. La tabla BHK de 2.1 no tiene filas para los cuantificadores — leve

- Línea 149: «La interpretación BHK de la sección 2.1 tiene una fila para cada uno:».
- Problema: la tabla de la sección 2.1 tiene seis filas ($\land$, $\lor$, $\to$, $\top$, $\bot$, $\lnot$) y ninguna para $\forall$ o $\exists$. La frase se lee como una remisión a algo ya visto, y las dos filas son nuevas.
- Corrección propuesta: «La interpretación BHK, de la que la sección 2.1 dio las filas proposicionales, tiene además una fila para cada uno:».
- Comprobado a mano (sección 2.1, l. 52–59 de `02-deduccion-natural.md`).

## Afirmaciones técnicas dudosas

Comprobado y correcto: la tabla de borrado de 4.1 (las diez filas más (Case), contra las tablas de 2.5 y 3.5, símbolo por símbolo); la tabla de `swap`; el teorema, partes 1 y 2, y el corolario con su recíproco falso; el «Para profundizar» de la l. 110 ($(\lambda x.\, y)\ (\lambda z.\, z)$ admite $x : C \to C$ para todo $C$); las filas 1–10 de la tabla de 4.2; la derivación del silogismo disyuntivo (siete líneas, reglas y términos); todos los términos de prueba de las soluciones (4.1, 4.2, 4.3, 4.4, 4.5, 4.8), tipados a mano con las reglas de 3.5; las dos reducciones de la solución 4.5; la proposición «total ⇒ consistente»; y las afirmaciones sobre Lean de 4.7 que admiten prueba directa (una definición recursiva sin argumento decreciente se rechaza; `partial def … : False` se rechaza; dos pruebas de una proposición son iguales por `rfl`; el mismo término con `Type` y `×` se ejecuta: `("uno", 1)`). La distinción teorema/analogía está bien marcada (l. 102, 122, 805–807).

### T1. «No se puede expresar» es demasiado fuerte para TypeScript — media

- Línea 162: «en Python y en TypeScript el tipo de retorno de una función no puede mencionar el *valor* de su argumento, ni el tipo de una componente de una tupla, el valor de otra». Líneas 140–141 de la tabla: «no se puede expresar» en las dos columnas.
- Problema: con tipos literales y genéricos, TypeScript sí hace depender el tipo del resultado del valor del argumento, en casos limitados. Este código pasa `tsc --strict` salvo la línea marcada, que falla como debe:
  ```typescript
  function dep<N extends number>(n: N): N extends 0 ? "cero" : "otro" { … }
  const r1: "cero" = dep(0);   // aceptado
  const r2: "cero" = dep(5);   // error TS2322: Type '"otro"' is not assignable to type '"cero"'
  ```
  (En Python, `Literal` con `@overload` da algo parecido.) Un lector que conozca TypeScript tendrá el contraejemplo a mano. Lo que sigue siendo cierto, y basta para el argumento, es que eso solo funciona con valores escritos literalmente en el código, no con un `n` cualquiera en ejecución, y que `n + 0 == n` no es un tipo.
- Corrección propuesta: en la l. 162, «en Python y en TypeScript el tipo de retorno de una función no puede mencionar el *valor* de su argumento, salvo en casos muy limitados (los tipos literales, que solo alcanzan a valores escritos tal cual en el código), ni el tipo de una componente de una tupla, el valor de otra». En la tabla, «no se puede expresar en general».
- Comprobado por ejecución (`tsc --strict`).

### T2. La parte 3 del teorema solo es exacta con hipótesis etiquetadas — leve

- Línea 96: «cada rodeo de la derivación es un redex del término y viceversa, y eliminar el rodeo como indica la sección 2.7 es dar el paso de reducción correspondiente».
- Problema: con contextos-conjunto, la operación de 2.7 («se borra $A$ de todos los contextos» y se injerta la derivación en «los usos de (Hip) que concluían $A$») no coincide siempre con el paso β. Ejemplo: $z : A \vdash (\lambda x.\, z)\ d : A$, con $d$ un término de tipo $A$ distinto de $z$. El paso β da $z$. Al borrar, el contexto $A, A$ es $A$, el uso de (Hip) que era $z$ «concluye $A$», y la receta de 2.7 lo sustituye por la derivación de $d$. El apartado «Lo que el borrado pierde» (l. 104–110) da la precisión necesaria, pero la refiere solo a las partes 1 y 2 («Poner esas etiquetas es justo lo que hace la parte 2»).
- Corrección propuesta: añadir al final de la l. 108: «Lo mismo vale para la parte 3: el paso de reducción sustituye solo los usos de la hipótesis etiquetada con la variable ligada, no los de otra hipótesis que tenga la misma fórmula.»
- Comprobado a mano.

### T3. «Las cinco últimas filas emparejan teoremas» — leve

- Línea 239: «Las cinco últimas filas emparejan teoremas, y eso tiene una consecuencia práctica: no eran diez resultados, sino cinco, vistos desde dos lados.»
- Problema: la quinta fila empezando por el final es «derivación sin rodeos | término en forma normal», que empareja dos nociones, no dos teoremas. Los teoremas emparejados son las cuatro últimas filas y la de sustitución (la séptima). Además, en la fila de normalización los dos lados no son el mismo resultado: 2.7 enuncia que *existe* una secuencia de eliminaciones que termina, y 3.6, que terminan *todas*; el propio párrafo lo dice bien a continuación («se sigue de»).
- Corrección propuesta: «La fila de la sustitución y las cuatro últimas emparejan resultados, y eso tiene una consecuencia práctica: no eran diez, sino cinco, vistos desde dos lados (con un matiz en la normalización: el capítulo 3 afirma algo más fuerte, y el del capítulo 2 se sigue de él).» y suprimir el «Por ejemplo,» que abre la frase siguiente.
- Comprobado a mano (recuento de filas, l. 222–237).

### T4. `curry` y `uncurry` «deshacen uno lo que hace el otro»: no por reducción — leve

- Línea 143: «`curry` y `uncurry` no solo existen, sino que deshacen uno lo que hace el otro».
- Problema: en el cálculo del capítulo 3, $\mathsf{uncurry}\ (\mathsf{curry}\ f)$ se reduce a $\lambda p.\, f\ \langle \pi_1\, p, \pi_2\, p \rangle$, y $\mathsf{curry}\ (\mathsf{uncurry}\ g)$, a $\lambda x.\, \lambda y.\, g\ x\ y$; ambos están en forma normal y ninguno es $f$ ni $g$. La afirmación es cierta sobre el comportamiento (aplicados a los mismos argumentos dan lo mismo), no como igualdad de términos con las cinco reglas de reducción. La solución 4.1 sí hace esa distinción («aunque se comportan igual»).
- Corrección propuesta: «…sino que deshacen uno lo que hace el otro: `uncurry(curry(f))` se comporta como `f` con cualquier argumento».
- Comprobado a mano (reducción completa de los dos términos).

### T5. La unión sin etiqueta como «disyunción de las tablas de verdad» — leve

- Línea 437: «La unión sin etiqueta dice «es una de las dos cosas», que es la disyunción de las tablas de verdad. La suma dice «es esta, y aquí la tienes», que es la de las pruebas.»
- Problema: es una imagen, y el texto la da como identificación. Tomada al pie de la letra es falsa: con la unión tampoco se habita `A | Not[A]` sin trampas, así que no se recupera la lógica clásica. Justo en un capítulo que separa con cuidado teorema y analogía, conviene marcarla.
- Corrección propuesta: «La unión sin etiqueta dice «es una de las dos cosas», y en eso se parece a la disyunción de las tablas de verdad, que tampoco dice cuál. La suma dice…».
- Comprobado a mano.

### T6. Fila «valores nulos» del catálogo: `null` no es una rendija en modo estricto — leve

- Línea 726: «| valores nulos | `None` (ver abajo) | `undefined`, `null` | el valor no es del tipo anunciado |».
- Problema: con `--strict`, `const u: never = null;` y `const v: never = undefined;` se rechazan (`TS2322`), como dice el propio párrafo de la l. 735. La única rendija que el capítulo muestra es `undefined` al indexar un array; `null` en la celda sugiere otra que no existe. En la columna de Python, `None` tampoco es una vía en modo estricto.
- Corrección propuesta: «| valores nulos | no en modo estricto (ver abajo) | `undefined` al indexar un array | el valor no es del tipo anunciado |».
- Comprobado por ejecución (`tsc --strict`; `mypy --strict` rechaza `x: Never = None` y lo acepta con `--no-strict-optional`, como dice el texto).

## Código sospechoso

Comprobado por ejecución:

- `cap04.py`, `cap04_ejercicios.py`, `cap04_soluciones.py` pasan `mypy --strict` y `pyright`; los tres `.ts` pasan `tsc --strict --noEmit --target es2022`; `Cap04.lean` pasa `lake lean`.
- Cada línea de cada bloque `python` y `typescript` del capítulo y de las soluciones está en el archivo de código correspondiente (comparación automática, incluidos los bloques comentados como error esperado). Las firmas de los ejercicios coinciden con las plantillas.
- Salidas impresas: `12`, `12`, `izquierda`, `derecha` (Python y Node); las cuatro de las soluciones 4.3 y 4.6 en los dos lenguajes.
- Mensajes de error citados, reproducidos literalmente: `[type-var]` de `absurd[A]` (l. 461); «Return statement in function which does not return» (l. 475); `[arg-type]` de `or_swap_incomplete` (l. 523) y `TS2345` (l. 538); `[arg-type]` y `TS2345` de `excluded_middle` (l. 631, 641); el mensaje de pyright de la l. 797; `AssertionError: Expected code to be unreachable, but got: 'yo tampoco'` (l. 755); `TypeError: fakeInverse is not a function` (l. 758); `TypeError: g is not a function` y `RecursionError` (soluciones 4.7).
- Afirmaciones sobre los verificadores: la versión de `excluded_middle` con `lambda` pasa `mypy --strict` 2.3.1 y pyright la rechaza (l. 790–797); la variante de `de_morgan` con `lambda a: a` de la solución 4.4, igual; fuera de un constructor genérico mypy sí detecta el mismo error (comprobado con `f: Callable[[int], Never] = lambda a: a` y con `return lambda a: absurd(a)`), de modo que el diagnóstico de la l. 797 es exacto. `any` no se asigna a `never` en TypeScript (l. 731); `no-any-return` (l. 731); el código tras una llamada `-> Never` no se revisa y `disjunctive_syllogism` pasa sin `absurd` (l. 477); sin rama final, falta un caso da «Missing return statement» y `TS2366` (l. 541); `int | int` es `int` para pyright (l. 395).

### C1. «pyright en modo estricto» — leve

- Línea 247: «mypy 2.3.1 y pyright 1.1.414 en modo estricto»; l. 464: «La formulación que sí pasa mypy y pyright en modo estricto es esta».
- Problema: el libro ejecuta pyright sin opciones (`pyright cap04.py`, cabecera del archivo y sección 1.1), que es su modo básico; el capítulo 1 solo habla de `--strict` para mypy y tsc. Con el modo estricto de pyright (`# pyright: strict`), `cap04.py` pasa, pero `cap04_soluciones.py` da dos errores `reportUnknownArgumentType` en los `print(distribute(...))` de las l. 70–71. La frase promete, pues, algo que no se comprueba con la orden indicada y que las soluciones no cumplen.
- Corrección propuesta: l. 247, «mypy 2.3.1 en modo estricto, pyright 1.1.414 y TypeScript 6.0.2 con `--strict`»; l. 464, «La formulación que sí pasa `mypy --strict` y pyright es esta».
- Comprobado por ejecución.

## Otros

### O1. «lema» en dos sentidos — leve

- Línea 100: «se resume en tres lemas que oirás a menudo»; l. 168: «la que justifica el tercer lema»; l. 216: «Aplicar un lema a un caso concreto es llamar a una función. Desplegar el lema…».
- Problema: en las dos primeras «lema» es una consigna; en la tercera, un resultado auxiliar. En un libro de demostraciones el lector entenderá el segundo sentido en todas, y en la l. 168 «el tercer lema» parece un enunciado por demostrar.
- Corrección propuesta: l. 100, «tres consignas que oirás a menudo»; l. 168, «la tercera consigna»; l. 216, «Aplicar un resultado general a un caso concreto… Desplegar ese resultado…», que es además como lo dijo la sección 2.7.
- Comprobado a mano.

### O2. Dos citas entre comillas que no son literales — leve

- Línea 670: «pedía una función que «termina y devuelve un resultado, sin usar ninguno de los recursos de la sección 1.5»». El original (cap. 1, l. 476) dice «…ninguno de los recursos que veremos en la sección 1.5».
- Línea 239: «que el ejercicio 3.9 te hizo escribir «siguiendo paso a paso» la de la sección 2.7». El original (cap. 3, l. 619) dice «que sigue paso a paso».
- Corrección propuesta: sacar de las comillas la parte adaptada («…«termina y devuelve un resultado», sin usar ninguno de los recursos de la sección 1.5»; «…te hizo escribir siguiendo «paso a paso» la de…»).
- Comprobado a mano. Las demás citas literales (l. 186, 199) son exactas.

### Longitud

`wc -w` da 13.025 palabras, tablas y código incluidos; unas 5.000 por encima de la pauta. Reparto: 4.1, 2.050; 4.2, 1.090; 4.3, 1.320; 4.4, 900; 4.5, 2.290; 4.6, 1.850; 4.7, 940; 4.8, 490; ejercicios, 880.

Ninguna sección es redundante entera. Lo que sí repite:

- «Lo que los genéricos no alcanzan» (l. 799–801, unas 100 palabras) repite la advertencia de la l. 164 y el párrafo de la l. 162. Se puede suprimir dejando una frase en «Balance»; no se pierde nada.
- 4.4: `swap` y `compose` ya estaban programados en el capítulo 1, y `modus_ponens` es el `apply` del ejercicio 1.4. La sección podría quedarse en una tabla «nombre, término, cuerpo en Python» más `curry`/`uncurry` y `trivial` con sus advertencias (ahorro: unas 400 palabras). Se perdería la lectura línea a línea de `compose` (l. 347), que es prescindible.
- 4.3: la segunda y la tercera tabla repiten las de 2.7 con una columna más; bastaría la primera completa y, de las otras dos, solo la columna de términos (ahorro: unas 200).
- 4.7, «Totalidad» (l. 815–824): los cuatro puntos adelantan los capítulos 8, 9, 10 y 12 y podrían reducirse a una frase cada uno. La sección no se puede quitar: el capítulo 5 se apoya en ella (l. 618, «la separación que anunció la sección 4.7», y el núcleo).

Todo eso suma poco más de 1.000 palabras. Para acercarse a 8.000 la única vía es partir el capítulo, y el corte natural es tras 4.5: las secciones 4.6–4.8 (unas 3.300 palabras) forman una unidad («por qué no basta con Python y TypeScript, y qué exige Lean») que no usa nada de 4.3 y solo los ejemplos de 4.4–4.5. Exigiría renumerar y tocar las remisiones a 4.6 y 4.7 de los capítulos 5 y 9; no lo recomiendo salvo que la pauta de longitud sea firme, porque el capítulo se lee bien tal como está y su longitud se debe sobre todo a tablas y código.
