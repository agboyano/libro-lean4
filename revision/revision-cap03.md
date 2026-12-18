Archivo de trabajo; no forma parte del libro.

# Revisión independiente del capítulo 3

Archivos revisados: `03-calculo-lambda.md`, `F-soluciones-03.md`, `codigo/cap03.py`, `codigo/cap03.ts`, `codigo/cap03_ejercicios.*`, `codigo/cap03_soluciones.*`, y las filas del capítulo 3 en `REGISTRO.md` (líneas 61–88). No se ha modificado ningún archivo existente.

Resumen: 8 hallazgos, ninguno grave. Regla de exposición: 3 leves. Afirmaciones técnicas: 2 medias y 2 leves. Código: ninguno. Otros: 1 leve.

## Regla de exposición

Comprobado: todos los términos y símbolos del capítulo contra las filas `escrito` de los capítulos 1 y 2 y contra «Conocimientos que se asumen»; las 28 filas que el registro atribuye al capítulo 3 (cada una está explicada en la sección que indica); y todas las referencias cruzadas «sección N.M» del capítulo y de las soluciones, abriendo la sección citada (1.1, 1.2, 1.4, 1.5, 1.6, ejercicio 1.1 y su solución, 2.1, 2.2, 2.3, 2.5, 2.6, 2.7, y las internas 3.2–3.6). Todas las referencias cruzadas son correctas; en particular, las listas de `compose`, `curry`, `uncurry` y `or_swap` de la sección 2.6 coinciden línea por línea con las de las soluciones 3.4 y 3.6, como estas afirman.

Menciones hacia delante que están avisadas en el texto y son aceptables: «la sección 3.5 añadirá cuatro formas más» (l. 288), «la sección 3.6 demuestra que…» (l. 402), «el capítulo 4 vuelve sobre estas definiciones con más calma» (l. 499), «justo lo flexible que necesitará el capítulo 4» (l. 245), y las remisiones finales al capítulo 4 y a la Parte II. También es aceptable $\mathsf{int} \to \mathsf{int} \to \mathsf{int}$ en la l. 91, antes de los tipos simples: se apoya expresamente en la notación del capítulo 1 y en el convenio de 2.2.

### E1. Precedencia de $\times$ y $+$ frente a $\to$ nunca enunciada — leve

- Línea 555 (primer uso en el capítulo): «$\vdash \lambda p.\, \langle \pi_2\, p, \pi_1\, p \rangle : A \times B \to B \times A$». También l. 565, 567, 569, 685 («$A + B \to B + A$»), 687, y en las soluciones l. 170 y 200 («$(A \to B) \times A \to B$»).
- Problema: la l. 286 solo recuerda que la flecha asocia a la derecha. El convenio del capítulo 2 (l. 89 de `02-deduccion-natural.md`) es sobre $\land$ y $\lor$, no sobre $\times$ y $+$; el capítulo 1 (l. 210) usó $A \times B \to B \times A$ sin enunciar convenio, y $+$ es nuevo en este capítulo. El lector tiene que adivinar que $A + B \to B + A$ no es $A + (B \to B) + A$.
- Corrección propuesta: añadir al principio de 3.5, tras presentar las cuatro formas de tipo: «Como $\land$ y $\lor$ en el capítulo 2, $\times$ y $+$ ligan más fuerte que la flecha: $A \times B \to C$ es $(A \times B) \to C$, y $A + B \to B + A$ es $(A + B) \to (B + A)$.»
- Comprobado a mano (búsqueda de «liga» y de `\times … \to` en los capítulos 1–3).

### E2. Construcciones de Python y TypeScript sin explicar en el bloque de las sumas — leve

- Líneas 445 y 458–468: «`type Either<A, B> = { tag: "left"; value: A } | { tag: "right"; value: B };`», «`@dataclass(frozen=True)`», «`s: Left[A] | Right[B]`».
- Problema: el texto explica `dataclass`, el campo `tag`, `match` y el patrón `Left(value=x)`, pero no tres cosas que aparecen por primera vez en el libro: la unión de tipos con `|` (en los dos lenguajes; el registro la sitúa en 4.5, «unión discriminada… por qué `A | B` no es ∨»), el alias `type … = …` de TypeScript (el de Python sí se explica, en el ejercicio 3.8, l. 708) y `frozen=True`. Puede defenderse como «nivel de usuario», y la l. 499 avisa de que el capítulo 4 vuelve sobre ello; aun así, la unión es justo la pieza que hace que `Either` sea una suma.
- Corrección propuesta: una frase tras los bloques, por ejemplo: «`type` da nombre a un tipo; la barra `|` se lee «o»: un `Either<A, B>` es un objeto de la primera forma o de la segunda, y el parámetro `s` de `case_of`, un `Left[A]` o un `Right[B]`. `frozen=True` solo impide modificar el campo después de crear el valor.»
- Comprobado a mano (los capítulos 1 y 2 no usan `|`, `type` ni `dataclass`).

### E3. `cast` en el enunciado del ejercicio 3.8 — leve

- Línea 710: «Comprueba que el verificador las acepta sin `Any`, sin `cast` y sin excepciones.»
- Problema: según el registro (fila «trampas», 1.5), `cast` y `as any` aparecen «solo en el ejercicio 1.7», y lo que aparece solo en un ejercicio no puede darse por sabido. La sección 1.5 habla de «conversiones forzadas de tipo» sin nombrar `cast`.
- Corrección propuesta: «…sin `Any`, sin conversiones forzadas de tipo y sin excepciones.»
- Comprobado a mano.

## Afirmaciones técnicas dudosas

Comprobado a mano, paso a paso: las definiciones de variable libre y ligada, α-equivalencia y sustitución (incluido el caso límite en que el nombre nuevo coincide con $x$: sigue siendo correcto); todas las cadenas de reducción del capítulo (l. 225–229, 255, 348, 559) y de las soluciones (3.3.1–3.3.4, 3.6.2, 3.6.3), con sus formas normales; todas las derivaciones de tipado (identidad, aplicación currificada, `pick_left`/`pick_right`, `swap`, y las de las soluciones 3.4, 3.6.1 y los seis casos de 3.7) regla por regla contra las once reglas; la coincidencia entre el LaTeX de las reglas, la prosa y la tabla reunida (once reglas de tipado, cinco de reducción); y los enunciados de confluencia, sustitución, preservación, normalización fuerte, «Ω no tiene tipo» (demostración correcta) y formas canónicas (verdadera tal como está enunciada, también con $\mathsf{case}$ y $\mathsf{absurd}$ sin conversiones conmutativas; la demostración de la solución 3.9.1 es correcta). El texto distingue bien lo demostrado de lo solo enunciado, salvo el matiz de T4. Las atribuciones históricas (Church y Rosser 1936, Turing 1937, Tait 1967) son correctas.

No hay errores en reducciones ni en derivaciones. Hallazgos:

### T1. «Se pasa por términos distintos»: en el ejemplo elegido son el mismo término — media

- Línea 239: «En $(\lambda x.\, x)\ ((\lambda y.\, y)\ a)$ hay dos: el término entero y el argumento. Empezando por uno o por otro se pasa por términos distintos, y se llega al mismo sitio.»
- Problema: reduciendo el redex exterior se obtiene $(\lambda y.\, y)\ a$; reduciendo el interior, $(\lambda x.\, x)\ a$. Son α-equivalentes, y la l. 172 acaba de establecer que «consideraremos iguales los términos α-equivalentes». Con el convenio del propio capítulo los dos caminos pasan por el mismo término, así que el ejemplo no ilustra lo que dice (y un lector atento lo notará, porque es justo lo que se le ha enseñado dos páginas antes).
- Corrección propuesta: cambiar el ejemplo por uno cuyos intermedios difieran de verdad: «En $(\lambda x.\, g\ x)\ ((\lambda y.\, y)\ a)$ hay dos: el término entero y el argumento. Empezando por el primero se pasa por $g\ ((\lambda y.\, y)\ a)$; empezando por el segundo, por $(\lambda x.\, g\ x)\ a$. Son términos distintos, y de los dos se llega a $g\ a$.»
- Comprobado a mano.

### T2. El primer paso de `swap` no deja «un término más largo» — media

- Línea 595: «En el ejemplo de `swap`, el primer paso copió el argumento y dejó un término más largo que el de partida, con dos redex donde había uno.»
- Problema: el paso es $(\lambda p.\, \langle \pi_2\, p, \pi_1\, p \rangle)\ \langle x, y \rangle \leadsto \langle \pi_2\, \langle x, y \rangle, \pi_1\, \langle x, y \rangle \rangle$. El término de llegada es más corto con cualquier medida razonable: 9 nodos de árbol sintáctico frente a 10 (se pierden la aplicación, la $\lambda$ y dos apariciones de $p$; se ganan dos copias de un par de 3 nodos menos el original), y 15 símbolos escritos frente a 17. Lo de «dos redex donde había uno» sí es cierto. La frase sostiene la intuición de por qué la normalización fuerte no es evidente, así que conviene que el ejemplo sea verdadero.
- Corrección propuesta: «En el ejemplo de `swap`, el primer paso copió el argumento y dejó dos redex donde había uno; con un argumento mayor que $\langle x, y \rangle$ habría dejado, además, un término más largo que el de partida.» (O bien elegir un argumento mayor en el ejemplo de 3.5, lo que obligaría a rehacer la cadena.)
- Comprobado a mano (recuento de nodos y de símbolos).

### T3. «El único habitante» de $\mathbf{0} \to A$ solo lo es con el criterio del ejercicio 1.1 — leve

- Línea 513: «Con él se escribe una función desde el vacío hacia cualquier tipo, $\lambda x.\, \mathsf{absurd}\ x$, de tipo $\mathbf{0} \to A$: es el único habitante que el ejercicio 1.1 encontró en `Callable[[Never], bool]`.»
- Problema: el ejercicio 1.1 contaba «considerando iguales dos funciones que devuelven lo mismo para cada argumento». En el cálculo, donde la l. 375 define habitante como término cerrado, $\mathbf{0} \to A$ puede tener varios habitantes distintos en forma normal: $\mathbf{0} \to \mathbf{1}$ tiene $\lambda x.\, \mathsf{absurd}\ x$ y $\lambda x.\, \langle\rangle$, y la propia solución 3.9.3 usa el segundo. Leída con la definición de 3.4, la frase sugiere una unicidad que no se da.
- Corrección propuesta: «…de tipo $\mathbf{0} \to A$: corresponde al habitante que el ejercicio 1.1 encontró en `Callable[[Never], bool]` (que era único con el criterio de aquel ejercicio: dos funciones son la misma si devuelven lo mismo para cada argumento).»
- Comprobado a mano.

### T4. «Tres resultados» en una sección que enuncia cinco; estado de la proposición de sustitución — leve

- Línea 575: «Son tres resultados; los dos primeros los enunciamos sin demostrarlos.»
- Problema: la sección 3.6 contiene cinco enunciados en caja: Sustitución (solo «la idea»), Preservación (sin demostración), Normalización fuerte (sin demostración), «Ω no tiene tipo» (demostrada) y Formas canónicas (demostración en el ejercicio 3.9). No queda claro cuál es el tercero ni qué estado tiene la proposición de sustitución, que no lleva la marca «enunciado sin demostración» ni se demuestra. Además, la idea que se da (l. 583) omite que la derivación de $s$ hay que copiarla en contextos con más declaraciones (bajo cada $\lambda$ y cada rama), es decir, el debilitamiento para juicios de tipado, que el capítulo no enuncia; la versión paralela de 2.7 sí lo menciona.
- Corrección propuesta: «Son tres resultados: la preservación de tipos y la normalización fuerte, que enunciamos sin demostrar, y las formas canónicas, cuya demostración es el ejercicio 3.9. Por el camino demostramos que $\Omega$ no tiene tipo.» Y en la l. 583: «…cada uso de (Var) sobre $x$ se reemplaza por la derivación de $s$, con las declaraciones de más que haga falta (añadir declaraciones a un contexto no estropea una derivación, igual que en la sección 2.3). No lo demostramos con detalle.»
- Comprobado a mano.

## Código sospechoso

Sin hallazgos. Comprobado por ejecución (copias en `/tmp/claude-1000/s/497971668716/scratchpad/rev03/`; mypy 2.3.1, pyright 1.1.414, tsc 6.0.2, Python 3.14.10, Node 26.13.1):

- `mypy --strict` y `pyright` sobre `cap03.py`, `cap03_ejercicios.py`, `cap03_soluciones.py`: 0 errores. `tsc --strict --noEmit --target es2022` sobre los tres `.ts`: 0 errores.
- Salidas de `cap03.py` y `cap03_soluciones.py`: coinciden con todos los comentarios (`3 3 5 5 12 11 10 a b 4 5`; `ababab 4 abab`). Las de TypeScript comprobadas con Node en los ejemplos de `constFn`, `caseOf` y la autoaplicación.
- Mensajes citados: el de mypy de la l. 389 es literal; el de tsc de la l. 399 es la primera línea literal del mensaje real (tsc añade una segunda línea, omitida); `RecursionError: maximum recursion depth exceeded` y `RangeError: Maximum call stack size exceeded` (l. 269) son literales.
- Ejercicio 3.8: `SelfFn` pasa los tres verificadores sin `Any`; también pasa una «implementación» de la firma de `converse` con esa técnica en ambos lenguajes; en TypeScript `selfApplyRec(selfApplyRec)` pasa incluso sin `<number>`. La afirmación de la solución sobre `-> Never` es cierta: mypy da «Return statement in function which does not return» y pyright «Function with declared return type "NoReturn" cannot include a return statement».
- Correspondencia texto–código: un script comprobó que todas las líneas de los bloques `python`, `typescript` y `text` del capítulo y de las soluciones figuran en los archivos de `codigo/` (activas o comentadas tras `ERROR ESPERADO`). Sin discrepancias.
- Los enunciados de los ejercicios de programación (3.5, 3.8) no son ambiguos y sus soluciones son correctas; las firmas de las plantillas coinciden con los tipos indicados.

## Otros

### O1. Los «adornos» numéricos no desaparecen del todo en 3.4 — leve

- Línea 136: «No forman parte del cálculo: son adornos, y desaparecen en la sección 3.4.» Línea 292 (sección 3.4): «El tipo de $x + 1$ depende del tipo de $x$.»
- Problema: la frase que motiva los juicios de tipado usa precisamente el adorno que se había dicho que desaparecía, y lo hace justo antes de un sistema de tipos en el que $x + 1$ no tiene regla.
- Corrección propuesta: en la l. 292, «El tipo de $f\ x$ depende de los tipos de $f$ y de $x$.», que además enlaza con el ejemplo de la l. 300.
- Comprobado a mano.

Observación sin carácter de defecto: los comentarios `ERROR ESPERADO` de `cap03.py` y `cap03.ts` citan «Python 3.13» y «Node 22»; con Python 3.14 y Node 26 los mensajes son idénticos.
