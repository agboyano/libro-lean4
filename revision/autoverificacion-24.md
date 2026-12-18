# Autoverificación — Capítulo 24 (Especificar y verificar funciones)

Archivo de trabajo; no forma parte del libro.

Archivos del capítulo: `24-verificacion.md`, `F-soluciones-24.md`, `codigo/Cap24.lean`, `codigo/Cap24_Ejercicios.lean`, `codigo/Cap24_Soluciones.lean`, `revision/cap24-estados.lean`, `revision/cap24-estados-soluciones.lean`.

## 1. Orden de exposición

| Elemento | Sección |
| --- | --- |
| test / propiedad sobre muestras / teorema; especificación | 24.1 |
| `fun_cases`; lemas por constructor inteligente; `simplify_correct`; contraejemplo | 24.2 |
| `run_append`; atasco con la pila vacía; `compile_correct`; `MStep` | 24.3 |
| `Sorted`, `Perm`; `badSort` | 24.4 |
| `insert_perm`, `insert_sorted`; `@cons …` | 24.5 |
| extrínseca / intrínseca; `SortedList` | 24.6 |
| base de confianza | 24.7 |

Tomado del registro: `Sorting.insert`, `insertionSort` (10.6); `Except`, `do`, `>>=`, borrado de pruebas (12.3, 12.5, 12.8), `IO` no prueba nada (12.10); todo el capítulo 13 (`mkAdd`…, `simplify`, `compile`, `step`, `run`, `evalCompiled`, `evaluate`, `evalOrZero`, `holdsForSamples`, `sameResult`, las cinco propiedades, `partial` en el analizador); subtipos (17.2); kernel como juez (19.8); `simp only`, `simp [...] at h ⊢`, `omega`, `decide`, `a[i]` (21); `generalizing`, `fun_induction`, lema auxiliar (22); `BigStep`, `bigStep_of_eval`, `Star`, inversión, `cases h : e with`, `by_cases` (23).

Dudas honestas:

- **Bloques que citan código de otros capítulos** (`mkAdd`, `simplify`, `compile`, `run`, `insert`, `insertionSort`): son copias literales de `Cap13.lean` y `Cap10.lean`, marcadas como citas. El comprobador las encuentra en esos archivos.
- `fun_cases` se presenta en un recuadro justo después del bloque en que aparece. Los nombres de las hipótesis de cada caso (`hb`, `hx`…) se explican solo para `case2`.
- La hipótesis `hb : ∀ (y : Int), b = Expr.num y → False` es poco legible; el texto dice qué significa y que no se usa.
- `simp [bind, Except.bind, pure, Except.pure]` cierra `Except.ok y = Except.ok (0 + y)`; el texto dice que usa «un lema» (`Int.zero_add`) sin nombrarlo. No comprobado con `simp?` cuál es exactamente.
- «`rw` no reescribe expresiones que mencionan una variable ligada»: comprobado con el error real (`revision/cap24-estados.lean`), no mostrado en el texto.
- En `compile_correct` se muestran las metas sin contexto en dos ocasiones (avisado en el texto), porque el contexto ocupa quince líneas.
- «Solo hay una lista ordenada que sea permutación de una dada»: cierto, no demostrado; el texto lo dice.
- «La biblioteca tiene la misma definición, polimórfica, con el nombre `List.Perm`»: comprobado con `#print List.Perm` (cuatro constructores `nil`, `cons`, `swap`, `trans`).
- 24.7: las afirmaciones sobre el compilador de Lean (genera C, entorno de ejecución en C, no verificado) y sobre CompCert/seL4/CakeML son conocimiento general, no comprobado aquí. CompCert está verificado en Coq (hoy «Rocq»); el texto usa el nombre histórico.
- El texto afirma que para verificar el analizador «habría que reescribirlo con una recursión que Lean acepte, lo que es posible y laborioso»: opinión razonada, no demostrada.
- La cita de 10.6 es literal (comprobada contra `autoverificacion-10.md`); la de 13.6 («la respuesta de verdad es un teorema») también.

## 2. Lean

Ejecutado con Lean 4.36.0:

- `lake build`: `Build completed successfully (124 jobs)`.
- `lake -q lean Cap24.lean` y `Cap24_Soluciones.lean`: sin errores ni avisos. `Cap24_Ejercicios.lean`: solo avisos de `sorry`.
- Estados: `revision/cap24-estados.lean` (contiene a propósito dos errores, los de 24.2 y el de `rw` bajo ligador, y dos `sorry`) y `revision/cap24-estados-soluciones.lean`.
- Mensajes de error: 1 en el capítulo (`rfl` en `eval_mkMulBad`), de una ejecución aislada de `Pruebas.lean` con `import Cap24` (copiado a `codigo/` y ejecutado con `lake env lean`). En las soluciones se cita en prosa el error de `induction h` con índice `(code, stack)`, comprobado igual.
- `revision/comprobar-bloques.py`: capítulo, 73 bloques, 5 no encontrados (enunciados escritos a mano en bloques `text`); soluciones, 31 bloques, 1 no encontrado (un tipo escrito a mano).
- Axiomas (en el texto): `simplify_correct` `[propext]`; `compile_correct`, `evaluate_eq`, `insertionSort_correct`, `sort` `[propext, Quot.sound]`; `insert_perm` ninguno. En soluciones: `run_of_star` `[propext]`. El texto no llama constructiva a ninguna prueba; dice que no usan `Classical.choice`.

## 3. Python y TypeScript

No hay. (Se menciona el *property-based testing* «de otros lenguajes» sin código.)

## 4. Elementos obligatorios

- Motivación: las tres deudas (10.6, 13.6, 13.8).
- Ejemplos trabajados: `eval_mkAdd` caso a caso; `simplify_correct`; intento fallido con `mkMulBad`; intento fallido de `compile_correct` para `[]`; `compile_correct`; `insert_perm`; `insert_sorted` con intento fallido por `fun_induction`.
- Advertencias: integradas en el texto (especificación insuficiente con `badSort`; enunciado demasiado particular). Nuevo concepto: `fun_cases`. Definiciones: especificación, permutación, extrínseca/intrínseca.
- Ejercicios: ocho, ★ a ★★★.

## 5. Analogías y resultados formales

Formal: todos los teoremas, comprobados. Intuición: «la receta de intercambios es la traza de `insert`»; «un núcleo con teoremas y una cáscara de entrada y salida». 24.7 es prosa argumentativa; distingue lo demostrado de lo que se confía.

## 6. Pasaje más difícil

24.3, la meta de `compile_correct` tras `simp only` (dos `do` anidados y tres `match`). Se muestra una vez, se explica en palabras qué calcula cada lado y se cierra con `rfl`. Segundo: `insert_sorted`, tres subcasos; se muestran los cuatro estados clave.

## 7. Markdown

Un `#`; secciones `## 24.N`; sin HTML; bloques etiquetados; tres tablas; una lista numerada sin bloques dentro. Longitud: unas 6.300 palabras sin bloques.

## 8. `#eval` y `main`

Tres `#eval` (`holdsForSamples`, `sort`, `SortedList.ofList`). Sin `main`.

## Desviaciones del plan y avisos para capítulos posteriores

- Añadido a 24.3 un apartado breve con `MStep` y `star_of_run`, para honrar la frase de 23.7 («el capítulo 24 usará esa idea con la máquina de pila»).
- `compile_correct` se enuncia con `match`, no con `Except.map` (que el lector no conoce).
- `Perm` es una copia propia de `List.Perm` restringida a `Nat`; `Sorted` usa pares de vecinos (como `isSorted` del ejercicio 10.7), no `List.Pairwise`.
- Propiedad 4 de 13.8 (`eval` nunca da `stackUnderflow`): no demostrada; el texto señala que `evalCompiled_eq` prueba de paso que la rama no se toma. Propiedad 5: ejercicio 24.3.
- La idempotencia de `simplify` (conjetura de 13.8) no se trata.
- Otros archivos tocados: `REGISTRO.md` (3 filas planificadas → 8 `escrito`), `codigo/lakefile.toml`, `README.md`, `revision/PROCEDIMIENTO.md`.

### Para el capítulo 25

- 24.7 promete: «El capítulo 25 explica qué afirma cada uno de los tres [axiomas] y qué se arriesga al aceptarlos». Sigue pendiente de 21.7 argumentar que `propext` y `Quot.sound` no son clásicos.
- `by_cases` ya se ha usado tres veces con proposiciones decidibles (`y = 0` en `Int`, `x ≤ y` en `Nat`). El 25 debe mostrar el caso no decidible y su `Classical.choice`.
- Material para «teoremas clásicos»: `insert_sorted` usa la totalidad de `≤` vía `omega` (decidible, no clásica): buen contraste con `em`.
- `noncomputable` no ha aparecido todavía.

### Para el capítulo 26

- `List.Perm` y `List.Pairwise`/`List.Sorted` de la biblioteca: el 26 puede enseñar a buscarlos (`exact?`, `#check`) y comparar con las copias propias.
- `ring` cerraría las identidades que aquí se dejaron a `grind`/`omega`.
