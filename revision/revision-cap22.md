Archivo de trabajo; no forma parte del libro.

# Revisión independiente del capítulo 22 (`22-induccion.md`, `F-soluciones-22.md`)

Revisado contra `REGISTRO.md` y contra Lean v4.36.0. Qué se ejecutó:

- `lake lean Cap22.lean`, `Cap22_Soluciones.lean` y `Cap22_Ejercicios.lean`: compilan (el de ejercicios, solo con los avisos de `sorry`). Todas las salidas de `#check`, `#print`, `#eval` y `#print axioms` impresas en el capítulo y en las soluciones coinciden con las reales.
- `revision/cap22-estados.lean` y `cap22-estados-soluciones.lean`: se regeneraron los estados y se comparó mecánicamente cada bloque ```` ```text ```` del capítulo y de las soluciones. Todos los estados de prueba coinciden literalmente. Los únicos bloques no cubiertos por esos archivos son los tres mensajes de error, que se comprobaron aparte (texto correcto; véase C3 sobre los números de línea).
- Los bloques `lean` de `F-soluciones-22.md` coinciden con `Cap22_Soluciones.lean`.
- Comprobaciones sueltas en un archivo temporal `codigo/RevTmp22.lean` (ya borrado).

Resumen: 0 hallazgos graves, 3 medios, 12 leves.

## Regla de exposición

No hay violaciones graves. Se comprobó expresamente, y **no** son hallazgos: `congrArg` y `(· + 1)` (18.5, 7.5); `(motive := …)` (18.4); `Sort u_1` (15.3); `Nat.zero`, `n.succ` (8.5, 7.1); `Eq.mpr`, `id` en la salida de `#print` (20.1, explicado en `20-reescritura-y-calculo.md` línea 229); `⋯` (explicado en 17 línea 265 y en 21 línea 199); `Exists.casesOn` (17.5); `False.elim`, `nomatch` (14.5); pasos ι (18.3); `Nat.add_mul`, `Nat.mul_add`, `List.reverse_append` (20.6); `mirror` y `size` sin prefijo dentro de `theorem Tree.…` (advertencia de 8.4, `08-datos.md` línea 679); `termination_by` y recursión bien fundada (9.4); `decide` en la solución 22.2 (21.2). La inducción fuerte y `Nat.strongRecOn` (línea 860) están en un «Para profundizar» y el registro los marca como solo nombrados: mención anticipada aceptable.

**E1. Línea 825 — hipótesis `h` del caso `case2` sin explicar.** Severidad: **media**. Comprobado con Lean.

> `| case2 xs h => simp`

El texto solo dice «Cuatro casos: las dos primeras ecuaciones, y la tercera partida en dos por el `if`» y muestra los estados de `case3` y `case4`. En `case2` aparece un nombre `h` que no se explica en ningún sitio, y la definición de `fun_induction` (línea 778) solo habla de hipótesis de inducción y de condiciones de `if`. El estado real es:

```text
case case2
xs : List Nat
h : xs = [] → False
⊢ xs.length = xs.length + [].length
```

`h` dice que la primera ecuación no se aplicó (los patrones `[], ys` y `xs, []` se solapan). El lector no puede saber por qué `case2` lleva dos nombres y `case1` uno. Corrección propuesta: mostrar el estado de `case2` y añadir una frase: «Como las ecuaciones se prueban de arriba abajo, la segunda solo se usa si la primera no encajó; la táctica lo deja anotado como `h : xs = [] → False`. Aquí no hace falta.» Alternativa: escribir `| case2 xs _ => simp` y explicar el guion bajo con la misma frase.

**E2. Líneas 157–170 — vocabulario de la salida de `#print Nat.rec` sin explicar.** Severidad: **leve**. Registro consultado: no hay fila para «premisa menor/mayor».

> `-- number of motives: 1 (position 1)` / `-- number of minor premises: 2 (positions 2–3)` / `-- major premise position: 4`

El texto solo comenta las reglas. «minor premises» y «major premise» no se han explicado nunca; «parameters» e «indices» sí (16.1). Corrección propuesta: una frase tras el bloque: «Las líneas intermedias cuentan los argumentos: el `motive`, los dos casos (que Lean llama *minor premises*) y el valor que se analiza (*major premise*); no las necesitaremos.» Además, en la línea 172 «Las dos últimas reglas» sugiere que hay más de dos: mejor «Las dos reglas del final».

**E3. Línea 172 — los pasos ι se definieron sobre `match`, no sobre recursores.** Severidad: **leve**. Comprobado contra `18-igualdad.md` líneas 201 y 255.

> «Son los pasos ι de la sección 18.3, y por eso estas igualdades salen por `rfl`»

En 18.3 el paso ι se definió como «un `match`, o una función definida por ecuaciones, [que] recibe un valor que empieza por un constructor». Aquí se identifica con las reglas del recursor, y la relación entre ambas cosas (las ecuaciones se traducen a recursores) no se cuenta hasta la línea 216. Corrección propuesta: «Son los pasos ι de la sección 18.3 en su forma primitiva: allí los vimos sobre `match`, y enseguida veremos que un `match` acaba siendo un recursor.»

## Afirmaciones técnicas dudosas

**T1. Líneas 809–818 y 216 — `merge` no es estructural y el texto no lo dice.** Severidad: **media**. Comprobado con Lean.

> «Cada llamada recursiva acorta una de las dos listas, y cuál sea depende de una comparación.»

Lean acepta `merge` por recursión bien fundada con una medida adivinada, no por recursión estructural: `#print merge` da `@[irreducible] def merge … := fun a a_1 => merge._unary ⟨a, a_1⟩`; `#print axioms merge` da `[propext, Quot.sound]`; `example : merge [1] [] = [1] := rfl` falla. Esto choca con lo que el lector acaba de leer en la línea 216 («Cuando escribes una definición por ecuaciones, Lean la traduce a un término construido con el recursor del tipo […] una recursión es estructural cuando se puede expresar con el recursor») y es justo el caso que explica por qué ninguna inducción sobre `xs` o `ys` tiene esa forma. El «Para profundizar» de la línea 860 lo roza («por eso `fun_induction` funciona también con ellas») sin decir que `merge` es una de «ellas». Corrección propuesta: añadir tras la línea 818: «Por eso mismo `merge` no es estructural: ningún argumento decrece en las dos llamadas. Lean la acepta por recursión bien fundada (sección 9.4), adivinando la medida. Como se vio en 18.3 y 21.1, las igualdades sobre `merge` no salen por `rfl`; `fun_induction` no lo necesita.» Y en la línea 216 matizar: «…la traduce a un término construido con el recursor del tipo (o, si la recursión es bien fundada, con el de otro tipo de la biblioteca)».

**T2. Línea 1000 — la frase contradice la lista que introduce.** Severidad: **media**. Comprobado con Lean (salidas correctas; lo incorrecto es la frase).

> «Estas pruebas se han hecho con `rw` y `rfl`, sin automatización:»

De las cuatro pruebas consultadas a continuación, dos usan automatización: `sumOdds_eq` (`omega`) y `Lst.length_append` (`simp` y `omega`), y el párrafo siguiente lo reconoce. Solo `zero_add` y `Lst.reverse_reverse` (con sus lemas) son de `rw` y `rfl`. Corrección propuesta: «Una última comprobación. Las pruebas de esta sección, y la de `zero_add`, se han hecho con `rw` y `rfl`; otras del capítulo delegan en `omega`. La diferencia se ve en los axiomas:».

**T3. Línea 41 — «con un número fijo de pasos».** Severidad: **leve**. El hecho (ninguna de las tres prueba el enunciado) está comprobado con Lean: `simp` y `simp [sumOdds]` dan `simp made no progress`, `omega` da contraejemplo con `sumOdds n` como átomo, `grind` y `grind [sumOdds]` fallan.

> «las tres trabajan sobre la meta que tienen delante con un número fijo de pasos, y aquí hace falta un argumento cuya longitud depende de `n`»

La explicación es imprecisa: `simp` reescribe «repetidamente» (así lo define 21.4) y `grind` hace una búsqueda; ninguna da «un número fijo de pasos». Lo que les falta es descomponer `n` y suponer el resultado para el anterior. Corrección propuesta: «las tres razonan sobre la meta tal como está, con `n` como una incógnita; ninguna parte `n` en casos ni supone el resultado para el número anterior».

**T4. Líneas 150 y 1123 — la definición de recursor dice `motive : T → Sort u` sin excepción.** Severidad: **leve**. Comprobado con Lean (`Exists.rec`, línea 208 del propio capítulo).

> «Recibe un `motive : T → Sort u` y, por cada constructor, …»

Sesenta líneas después el capítulo muestra que para `Exists` el `motive` va a `Prop`, y lo presenta como algo esencial. La definición recuadrada y el punto del resumen deberían anunciarlo. Corrección propuesta: «Recibe un `motive : T → Sort u` (para algunas proposiciones, solo `T → Prop`; se verá con `Exists`)».

**T5. Línea 122 — «letra por letra».** Severidad: **leve**. Comprobado con Lean.

> «el tipo de `Nat.rec` es letra por letra el enunciado de `nat_ind`»

No lo es: `Nat.rec` escribe `Nat.zero` y `n.succ`, y su `motive` es implícito. El capítulo mismo usa después esa diferencia para justificar `Nat.recAux` (línea 304). Corrección propuesta: «es, pieza por pieza, el enunciado de `nat_ind`».

**T6. Línea 384 — «Son las del capítulo 9».** Severidad: **leve**. Comprobado contra `09-recursion-y-totalidad.md` y el registro (fila 9.2).

> «Son las del capítulo 9, ahora polimórficas.»

`MyList.length` y `MyList.append` son del capítulo 9; no hay ningún `map` allí. La versión propia de `map` es `mapList`, de la sección 10.4. Corrección propuesta: «`append` y `length` son las del capítulo 9, ahora polimórficas; `map`, el `mapList` de la sección 10.4.»

**T7. Línea 624 — «se reconoce siempre por lo mismo».** Severidad: **leve**. No comprobado (es una afirmación heurística).

> «Es la causa más frecuente de inducciones atascadas, y se reconoce siempre por lo mismo, una función recursiva que cambia más de un argumento a la vez.»

«Siempre» es demasiado fuerte: también hay que generalizar cuando otra hipótesis del contexto menciona la variable, o cuando la meta contiene un valor que el paso inductivo necesita distinto sin que haya acumulador (el propio libro lo hace en 23.8 con `generalizing v`). Corrección propuesta: «y casi siempre se reconoce por lo mismo».

Comprobado y **sin** problema: `Exists.casesOn` es `Exists.rec` con el valor antes del caso (línea 212); `Nat.strongRecOn` existe en v4.36.0 con el tipo que se describe (línea 860); `induction` sin `with` da `n✝` y `a✝` (líneas 267–275); `omega` no prueba la meta de `sumOdds_eq` sin distribuir antes, porque `(k + 1) * (k + 1)` es para ella un átomo (línea 342); `addRec` se evalúa y sus dos ecuaciones salen por `rfl`; `revAcc_nil` por inducción directa se atasca en `ih : revAcc xs [] = reverse xs ⊢ revAcc xs [x] = append (reverse xs) [x]` (línea 633); el estado de `halve` con `induction n` (línea 739). Las referencias cruzadas a 15.3, 17.5, 18.3, 18.4, 18.6, 19.4, 20.4, 9.4 y 21.7 contienen lo que se dice.

## Código sospechoso

No hay código que no compile ni estados incorrectos. Hallazgos menores:

**C1. Solución 22.4, último párrafo (`F-soluciones-22.md` línea 172) — descripción inexacta de por qué funciona `xs`.** Severidad: **leve**. Comprobado por lectura del enunciado.

> «Solo `xs` aparece siempre en primera posición del `append` más externo de cada lado»

En el lado izquierdo, `append (append xs ys) zs`, el primer argumento del `append` más externo es `append xs ys`, no `xs`. Lo cierto es que en cada lado hay un `append` desplegable cuando `xs` es un constructor, y que al desplegarlo queda otro desplegable (por eso la prueba del capítulo usa tres `rw [append]`). Corrección propuesta: «Solo con `xs` se puede desplegar en los dos lados: a la derecha, el `append` externo; a la izquierda, primero el interno y, con su resultado, el externo.»

**C2. Ejercicio 22.4 (línea 1063) frente a su solución.** Severidad: **leve**. No comprobado con Lean (es coherencia de enunciado).

> «explica […] por qué no se puede avanzar en ninguno»

La solución reconoce que el caso `nil` sí se cierra con `append_nil` dos veces. El enunciado afirma más de lo que la solución sostiene. Corrección propuesta: «por qué no se puede avanzar en ninguno desplegando `append`».

**C3. Líneas 466 y solución 22.4 (línea 145) — números de línea de los errores.** Severidad: **leve**. Comprobado con Lean: el texto de los mensajes es el real.

> `Pruebas.lean:12:11: error: Tactic `rfl` failed` / `Pruebas.lean:8:11`

El bloque impreso tiene cinco líneas y el `rfl` está en la cuarta; `12` y `8` solo cuadran con definiciones previas que el lector no ve (en mi prueba, con `append` y `length` delante, salió `14:11`). El primer error del capítulo (`2:2`, línea 288) sí cuadra con su bloque. Otros capítulos hacen lo mismo (20, línea 326), así que no es un defecto aislado; bastaría una convención uniforme o no hacer nada.

## Otros

- **Línea 304** (leve): «Un recursor aplicado a dos argumentos y a `n`» y, en el resumen (línea 1126), «El término que genera es el recursor aplicado». Lo que aparece es `Nat.recAux`, que es una definición y no el recursor; el texto lo aclara dos frases después. Bastaría «Un término con forma de recursor aplicado…» o adelantar la aclaración.
- **Solución 22.2** (`F-soluciones-22.md` línea 87, leve): «En el capítulo 20, con una función recursiva y siete líneas de `calc`». El `calc` de la solución 20 (`gauss_calc`) tiene cinco pasos en seis líneas; la primera versión de esa solución ni siquiera usa `calc`. Propuesta: «con una función recursiva y una cadena de `rw` o un `calc` de cinco pasos».
- **Línea 277** (leve): «La hipótesis de inducción está, pero no se puede nombrar.» Es cierto para lo que el lector conoce; sobra precisión si se deja como está.
- **Línea 780** (leve, no comprobado): «Cuando defines una función recursiva, Lean genera para ella un principio de inducción a medida». En realidad lo genera cuando se pide por primera vez; para el lector no hay diferencia observable.
- El ejercicio 22.5 no dice en el enunciado que `sum` y `sumAcc` van dentro de `Lst` (la plantilla sí los pone ahí, y la salida de la solución 22.8 imprime `Lst.sum_reverse`). No causa errores; una mención de pasada evitaría la sorpresa.
