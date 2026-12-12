# Autoverificación — Capítulo 9 (Recursión y totalidad)

Archivo de trabajo; no forma parte del libro.

Entorno de la verificación: Linux x86_64, elan 4.5.0, toolchain `leanprover/lean4:v4.36.0`, Python 3.13, mypy 2.3.1, pyright 1.1.414, TypeScript 6.0.2, Node 22.23.5. Sin interfaz gráfica.

## 1. Orden de exposición

Términos, símbolos y construcciones nuevos, y dónde se explican:

| Elemento | Sección |
|---|---|
| función recursiva; patrones `0` y `k + 1` (y `.zero`/`.succ k`, `n + 2`) | 9.1, caja «Nuevo concepto» tras `factorial` |
| recursión estructural (definición) y por qué termina | 9.1, «Por qué Lean la acepta» |
| definición por ecuaciones; parámetros antes de `:`; varios patrones con comas | 9.1 (caja) y 9.2 (`MyList.append`) |
| `mutual … end` | 9.1, solo presentado |
| árbol binario de búsqueda | 9.2, ejemplo trabajado |
| acumulador; recursión de cola; `where` con una auxiliar recursiva | 9.2 |
| totalidad en Lean (definición, remite a 4.6) | 9.3 |
| lectura del mensaje `fail to show termination`; «well-founded recursion» nombrada | 9.3, explicada en 9.4 |
| `=` en la condición de un `if` (mínimo) | 9.4, caja antes de usarse en la explicación de `bits` |
| recursión bien fundada, medida, `termination_by` | 9.4 |
| `⊢`, `¬`, `h✝` en los mensajes `failed to prove termination` | 9.4, tras la primera advertencia |
| `decreasing_by` | 9.4, solo nombrado como remedio (cap. 21) |
| `partial def`, `opaque`, combustible | 9.5 |
| hipótesis de inducción, caso base, paso inductivo | 9.6 (la inducción informal es conocimiento asumido) |

Del registro se toman: `def`, `if`, `let`, `where`, `fun`, comparaciones, `max`, `Nat.gcd`, razonamiento ecuacional, `n / 0 = 0`, resta truncada, `#eval`/`#check`/`#print` (cap. 7); `inductive`, `match`, exhaustividad y `Missing cases`, `MyList`, `Tree`, `Nat.zero`/`Nat.succ`, `Impossible`, `nomatch`, `MyList.headOr` (cap. 8); función y lenguaje total, consistencia, catálogo de pruebas de lo falso, problema de la parada (4.6); trampas de 1.5; juicio $\Gamma \vdash A$ (2.2).

Dudas honestas:

- **`bits` usa `=` en su primer bloque y la caja que lo explica va justo después del bloque**, no antes. Es el mismo patrón que usa el capítulo 8 con `deriving Repr`. La alternativa (`0 < n`, que no necesita concepto nuevo) funciona, pero entonces no se podría contar la trampa de `==`, que es real y frecuente.
- **`=` proposicional se presenta aquí, antes de lo previsto** (el registro decía «no presentado»). Solo como condición de un `if`. Sin ello no hay casi ningún ejemplo de `termination_by` que Lean cierre solo: con `n == 0` falla (ver hallazgos).
- En 9.3 se usan las palabras «well-founded recursion» del mensaje de error antes de explicarlas (9.4); el texto lo dice y remite.
- Los mensajes reales contienen `have`, `decreasing_by`, `well-founded relation`, `h✝`, `(non-fixed)`: se leen operativamente. De las tres sugerencias del mensaje, el texto dice que «por ahora no podemos seguirlas».
- 9.3 nombra `False` («habrá uno, `False`, que hará el papel de `Impossible`») como anuncio de la Parte III, sin usarlo.
- La sección 9.3 dice que «una definición es una ecuación» que la lógica de Lean puede usar. Es cierto, pero el lector no tiene todavía cómo comprobarlo (cap. 18); se presenta como explicación, apoyada en el razonamiento ecuacional de 7.6.

## 2. Lean

- `lake build` en `codigo/` con `Cap09`, `Cap09_Ejercicios` y `Cap09_Soluciones` añadidos a `roots`: `Build completed successfully (28 jobs)`.
- Script propio (`lean --json`, comparación línea a línea): `Cap09.lean`, 41 salidas de `#eval`/`#check`/`#print`, 0 discrepancias, 0 errores, 0 avisos; `Cap09_Soluciones.lean`, 33 salidas, 0 discrepancias, 0 errores, 0 avisos.
- `lean Cap09_Ejercicios.lean`: 16 avisos `declaration uses sorry` y nada más.
- `sorry` solo en `Cap09_Ejercicios.lean` y en los enunciados. Ningún `-- VERIFICAR:`.
- Sin tácticas, sin `theorem`, sin `decreasing_by`. Todas las definiciones con `termination_by` del capítulo y de las soluciones (`bits`, `gcdSub`, `divide`, `search`, `countDigits.go`, `digitSum`, `sumRange`, `Tree.build`) compilan sin ayuda; `countFrom` compila sin cláusula.
- Nombres de biblioteca: `Nat.gcd`, `max` (ya en el registro). Nada más.
- Mensajes de error (9 bloques `text` de salida en el capítulo y 2 en las soluciones, más tres citados en línea: `grow`, `search` con `mid` y `r5`): cada uno copiado de `lean Pruebas.lean` sobre un archivo mínimo con el contenido que indica el texto; los números de línea son los de ese archivo. Se reproducen enteros salvo: el de `collatz` (solo las cuatro últimas líneas; el texto lo dice), el de `partial def anything` (tres primeras líneas; el texto dice que continúa), el de la recursión profunda (primera línea, recortada antes de la mención al manual; el texto dice que sigue), y los de `grow`, `search` con `mid`, `r2` y `r5`, de los que se cita solo el final (la línea `⊢ …`, con sus hipótesis en el caso de `r2`).
- Comprobado fuera del texto: `sumTo 1000000` funciona y `sumTo 10000000` aborta el proceso (profundidad alcanzada, 1.524.994 llamadas); `sumToAcc 10000000` funciona. `fib 30` tarda 0,6 s y `fib 33`, 2 s (base de «no acabaría en toda una vida» para `fib 100`). Una `def` corriente que llama a `collatzSteps` se acepta y se evalúa. `example : collatzSteps 1 = 0 := rfl`, `by decide` y `by unfold collatzSteps` fallan los tres (base de «no se podrá demostrar ni siquiera…»).
- Script de coincidencia literal: los 68 bloques de `09-recursion-y-totalidad.md` y los 10 de `F-soluciones-09.md` aparecen literalmente (descomentados o comentados) en los archivos de `codigo/`, con cinco excepciones, todas bloques `text` de razonamiento a mano y no salidas: los cálculos de `factorial 3`, `sumToAcc 3` y `sumOdds 3`, la ecuación `loop 0 = loop 0 + 1` y las dos ecuaciones de `sumTo` en 9.6.
- No se afirma que nada sea constructivo.

## 3. Python y TypeScript

- `mypy --strict cap09.py cap09_ejercicios.py`: `Success: no issues found in 2 source files`. `pyright`: `0 errors, 0 warnings, 0 informations`. Ejecutados con `python3`; las salidas coinciden con los comentarios (`RecursionError: maximum recursion depth exceeded`, límite 1000, `405450`, `50000005000000`, `ZeroDivisionError`).
- `tsc --strict --noEmit --target es2022 cap09.ts`: sin errores. Ejecutado con `node --experimental-strip-types`: `3`, `12502500` y tres `RangeError: Maximum call stack size exceeded`.
- No hay errores esperados de verificador en este capítulo: lo que se muestra es justo que los verificadores aceptan el código y falla la ejecución.
- La profundidad a la que Node desborda depende de la máquina y de la versión; el texto dice «en Node 22» y da solo dos puntos comprobados (5000 funciona, 100000 no).

## 4. Elementos obligatorios

- Motivación: `half` en Python y TypeScript, que pasa los verificadores y no responde para los impares.
- Ejemplo trabajado completo: «Ordenar con un árbol» (9.2).
- Advertencias: totalidad no es rapidez ni memoria (9.2); `=` y no `==` (9.4); una medida no arregla una función que no termina (9.4).
- Ejercicios: 8 (dos ★, cinco ★★, uno ★★★), con solución en `F-soluciones-09.md` y `Cap09_Soluciones.lean`. El 9.7 no pide código.
- Promesas cumplidas: por qué `7 / 0 = 0` (9.3, y de nuevo con `divide` en 9.4); qué se rompería sin exhaustividad (9.3, `fromCoin`); por qué se acepta `MyList.length` (9.2); la exigencia de terminación anunciada en 7.6 y 4.7.
- Enlace expreso con la Parte I: motivación (1.5), 9.3 (1.5 y 4.6: `converse_loop`, `false_by_recursion`, definición de total, proposición «total ⇒ consistente»), 9.5.

## 5. Analogías y resultados formales

- Marcadas como «Intuición»: no terminar ↔ razonar en círculo (9.3); función total ↔ prueba válida (9.6); recursión estructural ↔ inducción (9.6, «por ahora es una analogía de forma», con remisión al 22).
- Descripciones del lenguaje, no teoremas: «Lean acepta toda definición recursiva estructural»; «toda función aceptada con `def` es total»; el comportamiento de `partial`/`opaque`. La segunda es una afirmación fuerte sobre Lean que el libro no demuestra; se apoya en la proposición de 4.6 y se enuncia como propiedad del diseño. Las salvedades (`sorry`, `partial`) se nombran; `unsafe`, los axiomas y `implemented_by` no se mencionan.
- Argumento informal, presentado como tal: de `loop 0 = loop 0 + 1` se sigue una contradicción. No se formaliza.
- Hecho matemático citado sin demostrar: la conjetura de Collatz es un problema abierto.
- «Una llamada de cola se ejecuta como un salto» se apoya solo en el experimento (`sumToAcc 10000000` no desborda).

## 6. Pasaje más difícil

9.4, desde `bits` hasta la lectura del mensaje con `⊢`: el lector tiene que aceptar que Lean «demuestra un pequeño teorema» sin haber visto ninguna demostración, y leer un estado de prueba por primera vez. Se sostiene con tres apoyos: la comprobación a mano de `gcdSub`, la lectura línea a línea del mensaje, y que los enunciados son aritmética escolar. Es comprensible sin fuentes externas. El segundo candidato es 9.5, la separación entre el programa que se ejecuta y la definición con la que se razona: `#print` mostrando `opaque` es la única evidencia que el lector puede ver por sí mismo.

## 7. Markdown

Un solo `#`; secciones `## 9.1`–`## 9.6` con `###` debajo, sin saltos; sin HTML (comprobado: ningún `<` fuera de código); 68 bloques, todos cerrados y con etiqueta `lean`, `python`, `typescript` o `text`. Unas 8.000 palabras sin contar código (7.996 con mi contador, que incluye enunciados de ejercicios, resumen, tablas y lista de conceptos; unas 7.000 hasta «Ejercicios»). Está en el límite superior.

## 8. `#eval` y `main`

Todos los `#eval`, `#check` y `#print` muestran su salida en un comentario, en la misma línea o debajo. Los de las plantillas van comentados con su salida esperada. No hay programas con `main`.

## Desviaciones del plan y avisos para capítulos posteriores

- **`=` en condiciones se adelanta a 9.4** (versión mínima). Motivo: hallazgo siguiente. Reflejado en REGISTRO.md. El capítulo 18 debe explicar la igualdad de verdad; el 14 puede encontrarse con que el lector ya ha escrito `n = 0`.
- **Hallazgo (C10).** La terminación se prueba sola con condiciones proposicionales (`if n = 0`, `if lo < hi`) y **no** con booleanas: `if n == 0 then 0 else 1 + f (n / 2)` falla con la hipótesis `¬(n == 0) = true`, y `if 0 < d && d ≤ n` también. Quien escriba recursiones bien fundadas en los capítulos 10–13 debe usar `=`, `<`, `≤` en las condiciones.
- **Hallazgo (C10).** El mcd con `%` (`gcdMod b (a % b)`, medida `b`) **no** se prueba solo: queda `⊢ a % b < b`. Tampoco `n / base` con `base` variable. Sí: `n / 2`, `n / 10`, `n - d` con `d ≠ 0`, `hi - lo` con `lo + 1` o con punto medio, `a + b`. El capítulo usa el mcd por restas (`gcdSub`) como ejemplo que funciona y **deja `gcdMod` como deuda expresa para el capítulo 21** («el capítulo 21 la saldará con una línea»): el 21 debe mostrar `gcdMod` con `decreasing_by` (previsiblemente `Nat.mod_lt`; no lo he compilado).
- **Hallazgo.** Lean adivina la medida si no hay `termination_by` (`bits`, `countFrom`, `r3`, `r4` se aceptan sin cláusula). El capítulo lo cuenta y fija la convención de escribir siempre la cláusula. `termination_by?` existe y responde `Try this: termination_by hi - lo`; no se ha puesto en el texto porque para `gcdSub` sugiere una tupla, `(a, b)`.
- **Hallazgo.** `r1 n + r1 n` no es exponencial al ejecutar (el compilador calcula una sola vez la llamada repetida: `2^25` al instante). Para un ejemplo de coste exponencial hay que usar dos llamadas distintas, como en `fib`.
- **Hallazgo.** La recursión profunda no estructural-de-cola aborta el proceso `lean` entero (más de un millón de líneas de traza), no da un error recuperable. Ningún archivo de `codigo/` debe contener un `#eval` así; en `Cap09.lean` va comentado.
- **Hallazgo.** `partial def x : T := x` sin argumentos da otro error (`invalid use of partial, … is not a function`); por eso `anything` lleva un argumento `Nat`.
- **Hallazgo.** `#print` de una definición por recursión bien fundada muestra `@[irreducible] def … WellFounded.Nat.fix …`: no se desenrolla por cálculo. **Capítulos 18 y 21**: `rfl` y `decide` sobre `bits`, `gcdSub`, `divide` o `search` pueden fallar aunque `#eval` funcione; las estructurales (`factorial`, `sumTo`, `MyList.append`…) sí se reducen. No está dicho en el texto del capítulo 9.
- **Recursión anidada**: no se trata. **Recursión mutua**: un ejemplo (`isEven`/`isOdd`), solo presentada.
- **Capítulo 10.** Disponibles: definiciones por ecuaciones, `where go` con acumulador, `MyList.append`/`reverse`/`sum`/`sort` y `Tree.insert`/`toList` (monomórficos) como candidatos a generalizar. 9.3 y 9.5 prometen para el 10 «un tipo para los resultados que pueden faltar» (alternativa a `7 / 0 = 0` y al combustible). La ordenación por inserción del 10 es estructural y no choca con la ordenación por árbol de aquí.
- **Capítulo 12.** 9.2 dice que la notación con `for` y variables «que parecen mutables» sigue siendo, por debajo, funciones puras; 9.5 pone como usos legítimos de `partial` un servidor o un bucle que lee del teclado.
- **Capítulo 21.** Deudas: `decreasing_by` con `gcdMod`; el «procedimiento automático para desigualdades sencillas entre naturales» (es `omega`, no nombrado); por qué `==` no sirve donde `=` sí.
- **Capítulo 22.** 9.6 promete que las pruebas por inducción «se escribirán primero como funciones recursivas, con las mismas alternativas `0` y `n + 1`». La solución 9.1 deja caer que `sumOdds n = n * n` es un buen primer ejemplo de inducción.
- **Capítulo 24.** 9.2 dice que Lean no garantiza que `MyList.sort` ordene y que el 24 demostrará esa propiedad «con otro algoritmo de ordenación».
- **Módulos.** `Cap09.lean` no importa `Cap08`: repite `MyList`, `Tree`, `Impossible`, `oneTwoThree`, `smallTree` y `MyList.length`. Los archivos de ejercicios y soluciones repiten lo que necesitan.
- **Capítulo 4.** Se cotejó con `04-la-correspondencia.md` tal como estaba al escribir (secciones 4.6 y 4.7 presentes): la definición de «total» de 9.3 cita la suya, con las mismas tres exigencias, y 4.7 enlaza a este capítulo. Si 4.6 cambia de numeración, hay que revisar las referencias «sección 4.6» (aparecen en prerrequisitos, motivación, 9.3, 9.6 y ejercicio 9.7).
- No se ha tocado ningún otro capítulo ni PLAN.md. En `codigo/lakefile.toml` solo se han añadido tres entradas al final de `roots`. En REGISTRO.md solo se han sustituido las 5 filas planificadas del capítulo 9 por 14 filas `escrito`.
