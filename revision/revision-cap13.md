Archivo de trabajo; no forma parte del libro.

# Revisión del capítulo 13 (`13-mini-proyecto-evaluador.md` y `F-soluciones-13.md`)

Revisión independiente, con Lean v4.36.0. Las líneas citadas son las del archivo `.md` correspondiente.

**Lo comprobado sin hallazgos**, para que no haya que repetirlo:

- `lake build` de `Cap13`, `Cap13Main`, `Cap13_Ejercicios`, `Cap13_Soluciones` y `Cap13_SolucionModulo`: sin errores; los únicos avisos son los `sorry` de las plantillas.
- Las salidas de `lake lean Cap13.lean`, `Cap13_Soluciones.lean` y `Cap13_SolucionModulo.lean` coinciden una a una con los comentarios del texto y de las soluciones.
- Los 49 bloques `lean` del capítulo están literalmente en `Cap13.lean`, `Cap13Main.lean`, `Cap13_Ejercicios.lean` o el proyecto `cap13-calculadora`. Los bloques de `F-soluciones-13.md` están en los dos archivos de soluciones.
- Los tres mensajes de error citados se reproducen exactamente, incluidas las posiciones `Cap13.lean:243:6` (sin `partial`) y `Cap13.lean:242:0` (sin `Inhabited`), y también el de `#eval sampleEnv`.
- Copia de `cap13-calculadora` en un directorio temporal: `lake build` correcto (17 trabajos; el orden y los tiempos varían, como es normal). Con `sesion.txt`, la salida coincide con la del libro con y sin `--pila`, y bajo un terminal (`script`) también coincide el entrelazado de las salidas estándar y de errores. `lake new Calculadora` con la v4.36.0 crea la plantilla que describe la sección 13.1. `lake exe cap13` sin `-q` repite las salidas de los `#eval`, como dice la línea 1062.
- Casos límite del analizador, todos razonables: `2 - 3 - 4` → `((2 - 3) - 4)`; `2 * 3 + 4` → `((2 * 3) + 4)`; paréntesis anidados; tabuladores; línea vacía, `2 +` y `x =` → «incompleta»; `2 3` → «sobra «3»»; `(1 + 2))` → «sobra «)»»; `()`, `2 + -3` y `= 3` → «esperaba…»; `año` → «carácter «ñ» … columna 2»; enteros de 23 cifras. Robustez: líneas de 10⁶ sumandos y anidamientos de 10⁶ paréntesis, por la izquierda y por la derecha, se calculan con y sin `--pila`, sin desbordar la pila.
- Simplificador: `0 * (1/0)`, `(1/0) * 0` y `0 + (1/0)` conservan el error, porque solo se eliminan `+ 0`, `0 +`, `* 1` y `1 *`. Lo que el texto dice de esto en las líneas 801–816 es exacto. Pruebas exhaustivas sobre los 90 150 árboles de profundidad ≤ 2 con hojas `0, 1, -2, 3, x, z` y cuatro entornos (vacío, `sampleEnv`, `x=0,z=-3` y `x=-7,z=2`): se cumplen las propiedades 1, 3 y 5, `evaluate true = evaluate false` y la idempotencia de `simplify`. Sobre los árboles sin literales negativos, la vuelta `parse ∘ render` y la vuelta `parse ∘ pretty` (solución 13.3) devuelven el mismo árbol.
- Terminación: el analizador usa `partial`, no combustible, y el texto lo describe bien (pero véase B2). `tokenizeFrom`, `eval`, `simplify`, `compile` y `run` son estructurales, como dice la tabla de la sección 13.1.
- La afirmación de la solución 13.8 sobre el caso olvidado de `step` es exacta. Quitada esa línea de `Cap13_SolucionModulo.lean`, con `x = 17` la línea `x % 5` da `2` con `eval` y `stackUnderflow` con la máquina, y `17 % 5` sigue dando `2` con la máquina porque el simplificador lo pliega.
- Python y TypeScript: `mypy --strict`, `pyright` y `tsc --strict --noEmit --target es2022` sin errores.
- Remisiones: las secciones 7.4, 7.7, 7.8, 8.5, 9.1, 9.2, 9.3, 9.5, 9.6, 12.3, 12.6 y 12.8 y el ejercicio 12.5 contienen lo que se les atribuye. El capítulo 23 prueba `bigStep_iff_eval`. El 24 prueba `simplify_correct`, `compile_correct` (con pila cualquiera, y explica por qué en las líneas 432–473), `evalCompiled_eq` y `evaluate_eq`. El 22 (línea 719) presenta la inducción estructural.

## Código y comportamiento

### A1. El error «falta un paréntesis de cierre» aparece cuando el paréntesis sí está (leve; comprobado por ejecución)

Líneas 597–601 (`parseFactor`) y 432: `| _ => throw .missingParen` / `.missingParen => "falta un paréntesis de cierre"`.

Tras la expresión interior, `parseFactor` lanza `missingParen` ante *cualquier* token que no sea `)`, aunque el paréntesis de cierre venga después. Resultados reales:

- `showParse "(1 2)"` → `"error: falta un paréntesis de cierre"`;
- `showParse "(1 + 2 3)"` → lo mismo;
- `showParse "(2x)"` → lo mismo.

En los tres casos el paréntesis está, y lo que sobra es `2`, `3` o `x`. Fuera de paréntesis, el mismo defecto da el mensaje correcto: `2 3` → «sobra «3» y lo que le sigue». El primer objetivo del capítulo (línea 9) promete «errores que digan qué ha fallado».

**Corrección propuesta.** La mínima, que solo cambia un mensaje: `.missingParen => "esperaba «)»"`, que es verdad en los dos casos. Hay que actualizar la línea 653 (`"(1 + 2"` → `"error: esperaba «)»"`) y `Cap13.lean`. La alternativa es distinguir los dos casos en `parseFactor`: `| [] => throw .missingParen` y `| token :: _ => throw (.trailing token)`. Con ella, `(1 2)` daría «sobra «2» y lo que le sigue»; es menos exacto, porque lo que le sigue incluye el `)`, que es legítimo.

### A2. Las versiones de Python y TypeScript no dividen como Lean con divisor negativo (leve; comprobado por ejecución)

Línea 380: «Esta versión es la de Lean con la propagación escrita a mano». Línea 335: «Es `evalOrZero`, casi línea por línea».

Lean usa la división euclídea: `(7 : Int) / (-2)` da `-3`. En cambio, `7 // -2` en Python y `Math.floor(7 / -2)` en TypeScript dan `-4`. Con divisor positivo coinciden, porque `-7 / 2` es `-4` en los tres. El capítulo menciona la convención de Lean en la línea 287, pero no dice que las comparaciones se separan de ella, y la línea 380 afirma que el TypeScript *es* la versión de Lean. La sección 7.7 ya avisa de que con divisor negativo Python no coincide con Lean.

**Corrección propuesta.** Añadir tras la línea 380, o tras la 335: «(Con un divisor negativo, `//` y `Math.floor` no redondean como Lean: `7 / -2` es `-3` en Lean y `-4` en Python y TypeScript; véase la sección 7.7. Para esta comparación da igual.)»

## Regla de exposición

**Sin hallazgos de peso.** Comprobé que estos nombres están presentados antes del capítulo 13 o en él mismo antes de usarse:

- `String.ofList`, `String.toList`, `trimAscii`, `IO.getStdin`, `IO.FS.Stream`, `getLine`, `IO.eprintln`, `IO UInt32` y `(← …)`, en el capítulo 12;
- `Char.isDigit` y `Char.toNat`, en la sección 7.7 y el ejercicio 12.5;
- `List.reverse`, `Option.getD`, `Option.map`, `List.all`, `List.find?`, `List.filter`, `List.toArray`, `Array.push`, `Array.toList` y `let (a, b) := …`, en el capítulo 10;
- `#print` y `opaque`, en las secciones 7.2 y 9.5; `mutual`, en la 9.1; `where`, en la 7.4; `Inhabited`, en el capítulo 11;
- la conversión de `Nat` a `Int`, en la sección 7.7, que usa la misma fórmula de «la única conversión»;
- `Char.isAlpha`, `Char.isWhitespace`, `Except.map`, `String.intercalate` y `fun` como último argumento, presentados en el capítulo, junto a su primer uso.

El vocabulario de análisis se define donde se usa por primera vez fuera de los objetivos: token, *lexer* y *parser* en la línea 57; AST en la 138; precedencia y asociatividad en la 540; gramática en la 542; descenso recursivo en la 556; plegado de constantes, constructor inteligente, pila y notación postfija en la sección 13.6.

La sección 13.8 no usa `theorem` ni sintaxis de la Parte III. Las menciones del capítulo 21 (línea 83: `Decidable`, que existe en la sección 21.2), de los capítulos 18, 22, 23 y 24 y de las tácticas de la Parte IV van marcadas como anticipos.

Las filas del registro atribuidas a las secciones 13.1–13.8 están explicadas donde se indica, salvo la última frase de la fila 282 (véase B4).

Única observación menor: «autómata finito» (línea 505) no se explica en ningún capítulo anterior. Se puede contar como conocimiento asumido («algoritmos»), pero va junto a la imprecisión de B5.

## Afirmaciones técnicas dudosas

### B1. La hipótesis que se da para la vuelta `parse ∘ render` es insuficiente (media; comprobado por ejecución)

Línea 1143: «La propiedad necesita una hipótesis, que el árbol no tenga literales negativos, y nadie se habría dado cuenta mirando las muestras, porque todas salen del analizador.»

No basta. `Expr.var` admite cualquier `String`, y un nombre que no sea un identificador del léxico rompe también la vuelta:

- `parse (Expr.var "2").render` → `Except.ok (Expr.num 2)`, otro árbol;
- `parse (Expr.var "").render` → `unexpectedEnd`;
- `parse (Expr.var "a b").render` → `trailing (ident "b")`.

El párrafo existe para enseñar que «enunciar bien es la mitad del trabajo de verificar», y enuncia mal justo la hipótesis. La solución 13.3 (`F-soluciones-13.md`, línea 104) repite el defecto: «es falsa para los árboles con literales negativos».

**Corrección propuesta.**

- Línea 1143: «La propiedad necesita hipótesis: que el árbol no tenga literales negativos y que cada variable tenga un nombre que el léxico lea como un identificador (una letra seguida de letras o cifras; `Expr.var "2"` se escribe `2` y vuelve como un número). Nadie se habría dado cuenta mirando las muestras, porque todas salen del analizador.»
- Solución 13.3: «es falsa para los árboles con literales negativos o con nombres de variable que no son identificadores».

### B2. «Toda función de análisis que acaba bien ha consumido al menos un token» es falso para las funciones `…Rest` (leve; comprobado por ejecución)

Línea 677: «El analizador termina siempre: toda función de análisis que acaba bien ha consumido al menos un token, así que…»

`parseExprRest` y `parseTermRest`, dos de las «cinco funciones», acaban bien sin consumir nada en su última alternativa. Por ejemplo, `parseExprRest (.num 1) []` da `Except.ok (num 1, [])`. El argumento de terminación es correcto si se dice de las funciones de las reglas.

**Corrección propuesta.** «El analizador termina siempre: `parseExpr`, `parseTerm` y `parseFactor`, cuando acaban bien, han consumido al menos un token, y cada vuelta de los bucles `…Rest` consume además su operador; así que cada vuelta y cada bajada a un paréntesis trabaja con una lista más corta.»

### B3. «Lo mismo vale para `parseAll` y `parse`» exagera (leve; comprobado por ejecución)

Línea 686: «no se puede demostrar nada sobre ella […] Lo mismo vale para `parseAll` y `parse`, que son definiciones corrientes pero dependen de ella.»

`parse` es transparente, y cuando el léxico falla no llega a llamar a `parseExpr`. Lean acepta esto:

```lean
example : parse "$" = .error (.unexpectedChar '$' 1) := rfl
```

Lo que no se puede demostrar es todo lo que pase por `parseExpr`, como el propio ejemplo del texto, `parse "1 + 2"`. Lo mismo exagera el Resumen (línea 1341: «nada se podrá demostrar sobre él»), aunque ahí se habla del analizador sintáctico, y la frase es defendible.

**Corrección propuesta.** «Lo mismo vale para `parseAll` y `parse` en cuanto llegan a llamarla: son definiciones corrientes, pero todo lo que dependa de `parseExpr` queda fuera del alcance de una demostración.»

### B4. El Resumen y el registro prometen que se demostrarán todas las propiedades (media; comprobado leyendo los capítulos 23 y 24)

Línea 1344 (Resumen): «Las del evaluador se demostrarán en los capítulos 23 y 24, y para eso `eval`, `simplify`, `compile` y `run` son totales…». `REGISTRO.md`, fila 282 (sección 13.8): «Se demuestran en 23 y 24».

El cuerpo de la sección 13.8 es exacto (línea 1151: «el capítulo 24 demostrará las propiedades 1, 2 y 3»), y las líneas 41 y 1076 también lo son. Pero el Resumen dice «las del evaluador», sin restricción, y la sección enumera cinco. En el libro:

- la propiedad 4 (`eval` nunca da `stackUnderflow`) **no se demuestra en ninguna parte**: `24-verificacion.md`, línea 569, lo dice expresamente;
- la propiedad 5 solo aparece como ejercicio 24.3 (`evalOrZero_of_bigStep` / `eval_refines`, resuelto en `F-soluciones-24.md`);
- en el capítulo 23 no se demuestra ninguna de las cinco. Lo que se demuestra allí es que `eval` coincide con la semántica `BigStep`, que no figura en la lista de la sección 13.8;
- las dos conjeturas de la sección 13.8, la idempotencia de `simplify` y la vuelta `parse ∘ render`, tampoco se retoman. La idempotencia es verdadera: se cumple en los 90 150 árboles probados y se demuestra por inducción, porque cada constructor inteligente devuelve un árbol que él mismo deja igual.

**Corrección propuesta.**

- Línea 1344: «Las propiedades 1, 2 y 3 se demostrarán en el capítulo 24, y la 5 será un ejercicio suyo; el capítulo 23 comparará `eval` con una definición por reglas. Para eso, `eval`, `simplify`, `compile` y `run` son totales, estructurales y sin `partial`.»
- Fila 282 del registro: cambiar «Se demuestran en 23 y 24» por «1–3 se demuestran en 24; la 5, en el ejercicio 24.3; la 4 queda sin demostrar».
- Opcional: añadir la propiedad 4 como ejercicio del capítulo 24, como ya sugiere `revision-libro.md`.

### B5. «Es un autómata finito con tres estados» (leve; comprobado leyendo `Pending`)

Línea 505. Los estados de `Pending` llevan datos no acotados: `number (value : Nat)` y `word (reversed : List Char)`. El conjunto de estados es infinito, y no es un autómata finito en el sentido técnico: son tres *clases* de estado, cada una con su dato acumulado. Un lector que sepa qué es un autómata finito lo notará. El Resumen (línea 1340: «un autómata que consume un carácter por paso») no tiene el problema.

**Corrección propuesta.** «Es un autómata con tres clases de estado, dos de ellas con un dato acumulado (el valor leído o las letras leídas). El analizador completo es la función que lo hace avanzar por la lista:».

### B6. «En consecuencia» omite que hace falta también la propiedad 1 (leve; comprobado leyendo `evaluate` y el capítulo 24)

Línea 1072: «3. Los dos caminos coinciden. Para todo `env` y toda `e`, `evalCompiled env e` es igual a `eval env e`. En consecuencia, también `evaluate true env e` y `evaluate false env e`.»

`evaluate true env e` es `evalCompiled env (simplify e)`, y no `evalCompiled env e`. De la propiedad 3 sale `evaluate true env e = eval env (simplify e)`, y para llegar a `eval env e` hace falta la propiedad 1. El capítulo 24 lo hace así: `simp [evaluate, evalCompiled_eq, simplify_correct]`, en su línea 578.

**Corrección propuesta.** «Junto con la propiedad 1, también coinciden `evaluate true env e` y `evaluate false env e`.»

## Otros

- **Salidas estándar y de errores al redirigir** (leve; comprobado). Si el lector redirige las dos salidas a un archivo (`lake exe calculadora < sesion.txt > salida.txt 2>&1`), los cinco errores salen al principio, porque la salida estándar va con búfer y la de errores no. En el terminal, el orden es el que muestra el libro. Se podría añadir una frase en la sección 13.7 tras «La salida es idéntica, carácter por carácter»: «(Si la rediriges a un archivo junto con los errores, estos pueden aparecer antes: las dos salidas se escriben por separado.)»
- **Un contraejemplo más natural para la vuelta de `render`** (sugerencia). El simplificador fabrica literales negativos a partir de textos que el analizador sí acepta: `showSimplified "x * (1 - 2)"` da `"(x * -1)"`, que no se puede volver a analizar. Podría reforzar la línea 1143: la hipótesis no es solo teórica, porque la cadena `parse → simplify → render` la viola.
- **Cita entre comillas que no es literal** (leve). La línea 1076 cita «el código de una expresión añade su valor a la pila que encuentre» como si fuera de la sección 13.6, pero allí dice otra cosa: «deja su valor en la cima de la pila y no toca lo que había debajo» (línea 861) y «añade su valor, 16, a la pila que encuentra» (línea 901). Basta con quitar las comillas o citar la línea 861.
