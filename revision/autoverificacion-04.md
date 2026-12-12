# Autoverificación del capítulo 4

Archivo de trabajo; no forma parte del libro. Corresponde a `04-la-correspondencia.md`, `F-soluciones-04.md`, `codigo/cap04*.py`, `codigo/cap04*.ts` y `codigo/Cap04.lean`.

## 1. Orden de exposición

Tomado del registro (filas `escrito` de los capítulos 1–3): tipo habitado y vacío, `Never`/`never`; genéricos; `swap`, `identity`, `compose`, `pick_left`/`pick_right`; proposición de 1.4; trampas y pacto (1.5); BHK (2.1); juicios, las once reglas, derivaciones en lista (2.2–2.5); derivaciones con nombre, corrección, tercero excluido no derivable (2.6–2.7); rodeo, sustitución, normalización, consistencia mínima, ejemplo de `swap` sobre las hipótesis $A$, $B$ (2.7); términos, sustitución, reducción, las once reglas de tipado y las cinco de reducción (3.2–3.5); `Left`, `Right`, `Either` (TS), `case_of`, patrón `Left(value=x)` (3.5); preservación, normalización fuerte, formas canónicas, «el término dicta la derivación», hipótesis con nombre (3.4, 3.6); `SelfFn` (ejercicio 3.8); `Any`/`any` mínimos (3.3).

Nuevo, con el lugar donde se explica (antes del primer uso o en la misma frase / justo debajo del bloque):

| Término o símbolo | Dónde |
|---|---|
| borrado; traducción tipos ↔ fórmulas | 4.1 «Borrar los términos» (definición) |
| término de prueba | 4.1 (caja «Nuevo concepto») |
| correspondencia de Curry-Howard (teorema, tres partes) | 4.1 «El teorema» |
| hipótesis etiquetadas | 4.1 «Lo que el borrado pierde» |
| anotación $\lambda x : A.\, e$ | 4.1, solo en un «Para profundizar» |
| cuantificadores, $\forall$, $\exists$, testigo, $\mathbb{N}$ (se da por conocido) | 4.2 «Para todo y existe» |
| tipo función dependiente, $\Pi$; par dependiente, $\Sigma$; tipos dependientes | 4.2 |
| convenio «varios parámetros = hipótesis sucesivas» | 4.4, primer párrafo |
| `Callable[[tuple[A, B]], C]` frente a `Callable[[A, B], C]` | 4.4, bajo `curry` |
| unión discriminada; tipo literal `"left"` | 4.5 «Sumas con etiqueta» |
| instrucción `type` (alias) | 4.5, en la frase que precede al bloque (ya vista en el ejercicio 3.8) |
| patrón `Left()` sin campos | 4.5, en la frase que precede a `side` |
| subtipo | 4.5 «Falso y `absurd`», en la frase donde aparece |
| `assert_never` | 4.5, advertencia inmediatamente debajo del bloque donde aparece |
| `case _`, `default`; exhaustividad | 4.5 «`or_swap`» |
| `Not` | 4.5 «Negación» |
| función total, lenguaje total; consistencia de un sistema de tipos | 4.6 (definiciones) |
| `cast`, `as`, `# type: ignore[...]`, `// @ts-ignore`, argumentos de tipo explícitos `coerce<string, never>` | 4.6, en los párrafos que siguen al bloque |
| problema de la parada | 4.6; se da por conocido (formación de grado) |
| `Prop`, `Type` (mínimo, «familias de tipos»); núcleo (kernel); táctica | 4.7, en la frase donde aparecen |
| `theorem`, `(A B : Prop)`, `:`, `:=`, `fun p =>`, `⟨ , ⟩`, `p.1`, `p.2`, `∧`, `→` en Lean | 4.8, lista «símbolo a símbolo» justo debajo del bloque |

Referencias hacia delante, todas con explicación mínima en el sitio: capítulo 5 (qué lógica es), 8, 9, 10 y 12 (cómo cumple Lean cada exigencia), 14 (los ejemplos en Lean), 15 (`Prop`/`Type`), 16–17 (Π y Σ), 18 (computar al comprobar tipos), 6 (instalar y teclear símbolos).

Posible objeción: «familia» para `Prop` y `Type` es una palabra deliberadamente vaga (no se dice «universo» ni «tipo de tipos»); el capítulo 14 dirá «`Prop` es el tipo cuyos habitantes son proposiciones» (C7), que es compatible.

## 2. Lean

- `codigo/Cap04.lean`: un único teorema, `swap`, idéntico al bloque de 4.8. `lean Cap04.lean` sin salida ni errores; `lake build` en `codigo/`: «Build completed successfully». Lean 4.36.0 (toolchain `leanprover/lean4:v4.36.0`).
- En el directorio temporal comprobé además `#print axioms swap` («does not depend on any axioms»; el texto no afirma nada al respecto) y que `def bad : False := bad` se rechaza («fail to show termination»), que es lo que respalda la frase de 4.7 «una definición como `false_by_recursion` se rechaza».
- Sin `-- VERIFICAR:`, sin `sorry`, sin nombres de biblioteca (solo `∧`, `→`, `fun`, constructor anónimo y proyecciones `.1`/`.2`).
- No hay `Cap04_Ejercicios.lean` ni `Cap04_Soluciones.lean`: los ejercicios de la Parte I son de lápiz y de Python/TypeScript. `roots` en `lakefile.toml` no se ha tocado (ya contenía `Cap04`).
- El resto de afirmaciones sobre Lean de 4.7 están en prosa y no se han ejecutado: que Lean comprueba exhaustividad, que no hay `Any`, que las pruebas se borran al compilar, que el núcleo es pequeño, que lo definido con vías de escape (`partial`, `unsafe`) no sirve como demostración. Son las del encargo (<papel_en_lean>) y conviene que los capítulos 8, 9, 15 las confirmen con código. Matiz conocido: `sorry` también es una vía de escape «marcada» (aviso); por eso la caja de 4.8 dice «Lean no lo daría por bueno» y no «lo rechazaría».

## 3. Python y TypeScript

Ejecutado con Python 3.13.18, mypy 2.3.1, pyright 1.1.414, TypeScript 6.0.2, Node 22:

| Archivo | `mypy --strict` | `pyright` | `tsc --strict --noEmit --target es2022` |
|---|---|---|---|
| `cap04.py` / `cap04.ts` | sin errores | 0 errores, 0 avisos | sin errores |
| `cap04_ejercicios.py` / `.ts` | sin errores | 0 errores, 0 avisos | sin errores |
| `cap04_soluciones.py` / `.ts` | sin errores | 0 errores, 0 avisos | sin errores |

- `cap04.py`, `cap04_soluciones.py` y los `.ts` compilados se han ejecutado; las salidas coinciden con los comentarios.
- Un script comprueba que los 46 bloques `python`/`typescript`/`lean` del capítulo y los 17 de las soluciones aparecen literalmente en los archivos de código (descomentados o comentados), y que cada línea de los 6 bloques `text` figura en un comentario `ERROR ESPERADO`.
- Cada bloque `ERROR ESPERADO` se ha descomentado por separado y se ha vuelto a pasar el verificador: los mensajes citados son los reales. (Al descomentar la firma «natural» de `absurd` junto a la buena, mypy añade un `no-redef` que el texto no cita; con la firma sola, el único error es `[type-var]`.)
- Mensajes de ejecución: `AssertionError: Expected code to be unreachable, but got: 'yo tampoco'` (Python, llamando a `converse_fake(len)`), `TypeError: fakeInverse is not a function` y `TypeError: g is not a function` (Node), `RecursionError` para `converse_omega` y `RangeError` para `falseBySelfApplication`: todos obtenidos ejecutando.
- **`absurd` en Python.** Se confirma el hallazgo de PLAN.md: `def absurd[A](x: Never) -> A` da `[type-var]` en mypy (y un aviso en pyright). Queda `def absurd(x: Never) -> Never: assert_never(x)`, que pasa los dos y se usa con tipo `B` en `disjunctive_syllogism`. Hallazgos añadidos: (a) mypy **y** pyright rechazan `return x` en una función `-> Never`; mypy rechaza además `return not_b(f(a))` (pyright lo tolera), así que dentro de funciones `-> Never` las llamadas van como instrucción suelta; (b) `def f[A, B](not_a: Not[A], a: A) -> B` vuelve a dar `[type-var]`: en Python no se puede escribir $\lnot A \to A \to B$ con `B` solo en el retorno, y por eso el ejemplo que usa `absurd` con un tipo arbitrario es el silogismo disyuntivo, donde `B` aparece en un argumento.
- **Pruebas falsas, comprobadas una a una.** Python: recursión, `raise`, `Any` asignado a una variable `Never`, `cast(Never, …)`, `# type: ignore[assignment]`, `SelfFn` (`converse_omega`). TypeScript: recursión, `throw`, `any` a través de `coerce`, `as never`, `noProofs[0]` sobre `never[]`, `@ts-ignore`, `SelfFn` con `never`. Lo que **no** pasa y el texto evita o menciona: devolver `Any` desde una función anotada (`[no-any-return]`); asignar `any` directamente a `never` en TypeScript; `x: Never = None` en modo estricto (sí pasa con `--no-strict-optional`, comprobado); en Python, `c: Never = self_apply_rec(self_apply_rec)` pasa mypy pero no pyright, por lo que la versión Python de la trampa de `SelfFn` es `converse_omega` y no una prueba directa de `Never`.
- **Hallazgo nuevo (importante para los capítulos 5 y 14).** `mypy --strict` 2.3.1 no detecta errores en el cuerpo de una `lambda` cuando esta es argumento de una llamada genérica (constructor de clase de datos genérica, función genérica, y también dentro de una tupla o lista devuelta): acepta `def excluded_middle[A]() -> Either[A, Not[A]]: return Right(lambda a: absurd(a))` y hasta `def h() -> Right[Callable[[int], str]]: return Right(lambda a: a)`. pyright sí los rechaza. Las `lambda` en posición de `return` directo (como en `curry`, `uncurry`, `compose`) sí se comprueban (verificado con mutantes). El capítulo lo cuenta en 4.6 como una fuente más de «pruebas falsas»; en las soluciones de Python las funciones interiores van con `def` anotado.

Parte formal (no compilable): LaTeX comprobado con el `check.js` de capítulos anteriores (MathJax 3): 358 fórmulas en el capítulo, 138 en las soluciones, 0 errores, sin `|` dentro de fórmulas ni `$` pegados a letras. Las tablas de 4.1 y 4.3 se han cotejado a mano, línea por línea, con las reglas y listas de 2.5, 2.6, 2.7, 3.5 y de `F-soluciones-02/03.md`. No hay verificador automático para ellas.

## 4. Motivación, ejemplo trabajado, advertencia, ejercicios

- Motivación: «Motivación: demasiadas coincidencias».
- Ejemplos trabajados completos: `swap` superpuesto en cinco líneas (4.1); el rodeo de 2.7 anotado en sus tres derivaciones (4.3); el silogismo disyuntivo con derivación, término y código (4.5).
- Advertencias: genéricos frente a ∀ (4.2); `None` no es lo falso (4.4); `A | B` no es ∨ (4.5); tres rarezas de `Never` en Python, con el mensaje real de mypy (4.5); analogía y resultado (4.6). Mensajes de error típicos: exhaustividad olvidada y `excluded_middle` en los dos lenguajes.
- Ejercicios: nueve (dos ★, cinco ★★, dos ★★★), todos con solución; 4.2, 4.3, 4.4, 4.6, 4.7 y 4.8 con plantilla y solución en código.

## 5. Analogías y resultados formales

Resultados formales, marcados como tales: el borrado regla a regla (tabla de 4.1, comprobable a la vista); el teorema de correspondencia (4.1; partes 1 y 2 con «idea de la demostración» por inducción sobre la derivación, parte 3 ilustrada con un ejemplo en 4.3, no demostrada en general); el corolario «habitado ⇒ tautología» (4.1, demostrado a partir del teorema y de 2.6); que $p + (p \to \mathbf{0})$ no tiene habitantes; «el cálculo es total» y «total ⇒ consistente» (4.6, demostrados a partir de los teoremas enunciados en 3.6); que la normalización de 2.7 se sigue de la normalización fuerte (4.3, argumento en tres líneas).

Analogías, marcadas: todo lo que se dice de Python y TypeScript (columnas de la tabla, «`match` es ($\lor\text{E}$)», etc.); la advertencia final de 4.6 lo dice con esas palabras. Las filas 11 y 12 de la tabla se presentan como idea informal fuera de los dos sistemas. La sección 4.2 dice expresamente qué filas son teorema, cuáles consecuencia y cuáles anuncio.

Dudas técnicas honestas:

- (a) El teorema se enuncia con contextos-conjunto en la lógica y contextos con nombre en el cálculo; la parte 2 («el borrado de su derivación de tipado es la derivación de partida») es correcta con esa lectura, pero un especialista pediría el enunciado como biyección entre derivaciones etiquetadas y derivaciones de tipado. El texto lo dice en prosa y en un «Para profundizar» (sistema a la Curry: el término no fija todos los tipos intermedios).
- (b) La parte 3 identifica «eliminar un rodeo como en 2.7» con un paso β. Es exacto para las tres clases de rodeo que 2.7 define; el capítulo 2 no trata conversiones permutativas, y el 3 tampoco.
- (c) «`curry` y `uncurry` deshacen uno lo que hace el otro» es cierto salvo η (no hay regla η en el cálculo del capítulo 3): `uncurry(curry(f))` se comporta como `f`, pero el término no se reduce a `f`. El texto lo dice de pasada, sin el símbolo ≅.
- (d) La definición de «lenguaje total» es semántica e informal para lenguajes reales («todo programa que el verificador acepta…»); es rigurosa para el cálculo.
- (e) La descripción del fallo de mypy con las `lambda` se limita a lo observado («en esta versión… cuando la `lambda` se pasa como argumento a un constructor genérico como `Right`»); no he buscado si es un comportamiento documentado.

## 6. Pasaje más difícil

La sección 4.3: seguir tres tablas de derivaciones anotadas y verlas como una cadena de reducción exige tener frescas 2.7 y 3.5. Se ha escrito citando literalmente las frases de ambos capítulos y repitiendo las tres listas con una columna más, para que no haga falta volver atrás. El segundo candidato es la advertencia sobre `Never` en Python (4.5), que es una rareza del lenguaje y no de la teoría. Todo es comprensible sin fuentes externas.

## 7. Formato

Sin HTML. Un solo `#`; secciones `## 4.1`–`## 4.8`; subsecciones `###`; ningún `####`. 52 bloques de código, todos cerrados y etiquetados (`python`, `typescript`, `text`, `lean`). El bloque `lean` va dentro de la caja «Vista previa» (cita en bloque con cerca de código), que es GFM válido. Cajas `> **Definición (…).**`, etc. Enlaces relativos a 01, 02, 03, 06 y soluciones (existen) y a 05, 09 y 14 (todavía no existen; nombres tomados de PLAN.md).

Longitud: 13.000 palabras según `wc` con todo; 12.000 sin bloques de código; unas 10.900 contando cada fórmula en línea como una palabra y descartando las fórmulas en bloque. **Supera con claridad el objetivo de 8.000**, más que los capítulos 2 y 3. El exceso viene de que el capítulo carga con casi todos los requisitos de <requisitos_curry_howard> y <ejemplos_python_typescript>, de las tablas (la de reglas de 4.1 y las de 4.3 son casi todo fórmulas) y de la sección 4.7. Si hay que recortar, los candidatos son: el ejemplo del silogismo disyuntivo (4.5), el «Para profundizar» de 4.1 y la subsección «Totalidad» de 4.7 (que el capítulo 9 repetirá).

## 8. `#eval` y programas

No aplica (Parte I).

## Desviaciones del plan y avisos para capítulos posteriores

1. **Orden de las secciones.** El plan era: 4.3 ejemplos, 4.4 disyunción, 4.5 normalización, 4.6 ∀/∃, 4.7 limitaciones, 4.8 exigencias de Lean, 4.9 vista previa. El capítulo queda: 4.1 columnas y teorema; 4.2 tabla (con ∀/∃ como subsección); 4.3 normalización = evaluación; 4.4 ejemplos (→, ∧, ⊤); 4.5 ejemplos (∨, ⊥, ¬, `excluded_middle`); 4.6 limitaciones (incluye totalidad, consistencia y «lo que los genéricos no alcanzan»); 4.7 Lean y el papel de la correspondencia; 4.8 vista previa. Motivos: el encargo pide las limitaciones «inmediatamente después de los ejemplos», y la normalización es parte del teorema (parte 3), así que va con la teoría, antes del código. El registro refleja las secciones reales.
2. **`absurd` en Python** es `def absurd(x: Never) -> Never`, no la firma genérica. La versión de TypeScript sí es `absurd<A>(x: never): A`.
3. **`Either` en Python** es ahora un alias (`type Either[A, B] = Left[A] | Right[B]`); el capítulo 3 escribía la unión en cada firma. `Not[A]`/`Not<A>` son alias nuevos.
4. **Firmas de los ocho ejemplos** (para que 5 y 14 usen las mismas): `modus_ponens(f, a)`, `swap(p)` (con proyecciones `p[1], p[0]`), `or_swap(s)`, `absurd(x)`, `curry(f)`/`uncurry(f)` (con `f` sobre un par, resultado currificado), `compose(f, g)` (dos parámetros, devuelve función; como en el capítulo 1, cuerpo con `lambda`), `contrapositive(f, not_b) = compose(f, not_b)`, `excluded_middle()` sin argumentos y tipo `Either[A, Not[A]]`. Ejemplo adicional: `disjunctive_syllogism(s, not_a)`; `trivial` para ⊤.
5. **Conceptos adelantados o añadidos**: cuantificadores y BHK de ∀/∃ (4.2); «término de prueba»; «tipos dependientes» como expresión; `Prop`/`Type`, núcleo y táctica en versión mínima (4.7). La consistencia (plan: 4.7) y la totalidad están en 4.6.
6. **No se ha usado** `TypeIs` ni nada de Python 3.13; no hay «Para profundizar» con «requiere 3.13».
7. **Otros archivos.** No se ha tocado PLAN.md, README.md, `lakefile.toml` ni otros capítulos. En REGISTRO.md se han sustituido las diez filas planificadas del capítulo 4 por veintidós `escrito`. Observaciones sobre otros archivos: (a) PLAN.md, sección 6, propone que la prueba falsa con `Any` «pase por `cast`»; no hace falta: basta una variable anotada. (b) El capítulo 1 (1.5) promete que el 4 examinará «uno por uno» `Any`, conversiones, nulos y comentarios: hecho en 4.6. (c) El capítulo 3 llama `length` y `successor` a funciones de ejemplo; `cap04.ts` define su propio `length` para `fakeInverse` (módulos separados, sin choque).

### Para el capítulo 5

- El intento fallido de `excluded_middle` está en 4.5 solo como intento (los dos caminos, `Left` y `Right`, con los mensajes reales de mypy y tsc) y remite a 5.1 para el análisis. Firma: `def excluded_middle[A]() -> Either[A, Not[A]]` / `function excludedMiddle<A>(): Either<A, Not<A>>`.
- Ya está dicho y no hace falta repetir: que $p + (p \to \mathbf{0})$ no tiene habitantes en el cálculo (corolario de 4.1 y ejercicio 4.9); que un programa cerrado de tipo suma decide (4.3, intuición final); la propiedad de la disyunción emparejada con ello en el diccionario de 4.3.
- Ya programados en Python/TS, reutilizables: `Not`, `absurd`, `contrapositive`, `disjunctive_syllogism`; en ejercicios, `non_contradiction`, `double_negation_intro` ($A \to \lnot\lnot A$), `triple_negation`, `de_morgan` y `de_morgan_converse`. **No** está $\lnot\lnot(A \lor \lnot A)$ (el plan lo asigna a 5.3 «con programa») ni $\lnot\lnot A \to A$ ni Peirce. La solución 4.4 menciona, sin demostrarlo, que $\lnot(A \land B) \to \lnot A \lor \lnot B$ no es demostrable.
- **Cuidado con mypy y las `lambda`**: el programa natural de $\lnot\lnot(A \lor \lnot A)$ es `lambda k: k(Right(lambda a: k(Left(a))))`, con `lambda` como argumento de llamadas genéricas, justo el caso en que mypy 2.3.1 no comprueba el cuerpo. Escríbelo con funciones interiores `def` anotadas (y sin `return` en las que devuelven `Never`), y confía en pyright como segundo juez. Comprueba cada «intento fallido» con los dos verificadores antes de citar un mensaje: mypy puede no dar ninguno.
- En Python, una función genérica cuyo parámetro de tipo aparece solo en el retorno da `[type-var]` cuando el retorno es *exactamente* la variable (`-> B`); `-> Either[A, Not[A]]` sin argumentos sí pasa mypy y pyright. Para Peirce, $((A \to B) \to A) \to A$, no hay problema (todo aparece en argumentos); para $\lnot\lnot A \to A$ tampoco.
- 4.7 ya anuncia en una línea que en `Prop` «se pueden admitir principios, como el tercero excluido, que no corresponden a ningún programa», y remite al capítulo 5.
- «Lenguaje total» y «consistencia» tienen ya definición (4.6); el capítulo 5 puede decir «en un lenguaje total» con propiedad.
- call/cc: no se ha mencionado en ningún sitio.

### Para el capítulo 14

- La vista previa usa `theorem swap (A B : Prop) : A ∧ B → B ∧ A := fun p => ⟨p.2, p.1⟩`, con parámetros **explícitos** (sin llaves) y en el espacio de nombres raíz. Compila así en `Cap04.lean`. El capítulo 14, que usará `namespace CH` (C15) y probablemente argumentos implícitos, debería decir en una frase que es el mismo teorema.
- El registro marca los símbolos de la vista previa como «solo leídos»: no cuentan como explicados.
- Términos de prueba ya fijados, que el capítulo 14 puede poner al lado de cada `fun`: `modus_ponens` $\lambda f.\, \lambda x.\, f\ x$; `swap` $\lambda p.\, \langle \pi_2\, p, \pi_1\, p \rangle$; `or_swap` $\lambda s.\, \mathsf{case}\ s\ \mathsf{of}\ \mathsf{in}_1\, x \Rightarrow \mathsf{in}_2\, x;\ \mathsf{in}_2\, y \Rightarrow \mathsf{in}_1\, y$; `absurd` $\lambda x.\, \mathsf{absurd}\ x$; `curry` y `uncurry` (3.5); `compose` $\lambda f.\, \lambda g.\, \lambda x.\, g\ (f\ x)$; `contrapositive` = `compose` con $C := \bot$; `disjunctive_syllogism` (tabla de 4.5).
- Orden de argumentos de los ejemplos: ver el punto 4 de las desviaciones. En Lean todos quedarán currificados de forma natural; 4.4 ya explica que las dos lecturas son equivalentes por `curry`/`uncurry`.
- Diferencias que el capítulo 14 tendrá que señalar respecto de lo dicho aquí: en Lean `absurd` sí puede tener la firma general (`False → A`, es decir `False.elim`); `Not` es una definición y no un alias; el análisis por casos es exhaustivo sin rama final; `Or` tiene las etiquetas incorporadas (`Or.inl`, `Or.inr`), así que no hay equivalente de `A | B` sin etiqueta; `↔` es una estructura (aviso 8 de `autoverificacion-02.md`).
- 4.7 promete, en prosa: que un teorema es una definición cuyo tipo es una proposición; que las pruebas se descartan al compilar; que hay un núcleo pequeño; que el mismo término de `swap`, con tipos de datos y producto, es un programa ejecutable. El capítulo 14 (o el 10, con `Prod`) puede cumplir esto último mostrando `def swap (α β : Type) : α × β → β × α := fun p => ⟨p.2, p.1⟩`, que compila en v4.36.0 (comprobado en el directorio temporal).
- La caja de 4.8 dice «Lean no lo daría por bueno» pensando en `sorry` (aceptado con aviso); el capítulo 14 o el 19 pueden precisar.
