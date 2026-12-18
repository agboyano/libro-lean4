Archivo de trabajo; no forma parte del libro.

# Revisión técnica independiente — Capítulo 26 (Mathlib)

Archivos revisados: `26-mathlib.md`, `F-soluciones-26.md`, `codigo-mathlib/LibroMathlib/Cap26.lean`, `Cap26_Ejercicios.lean`, `Cap26_Soluciones.lean`. Contrastado con `REGISTRO.md`, con `06-instalacion-y-entorno.md` (sección 6.6), con los capítulos 5, 7, 20, 21, 23, 24 y 25 en las secciones citadas, y ejecutando Lean (`lake lean`, toolchain v4.36.0, Mathlib `v4.36.0`) sobre un archivo temporal ya borrado.

Los números de línea son de `26-mathlib.md` salvo que se diga otro archivo.

Resumen: 7 hallazgos de regla de exposición (0 graves, 2 medios, 5 leves); 9 de afirmaciones técnicas (1 grave, 4 medios, 4 leves); 3 de código (0 graves, 2 medios, 1 leve); 4 en «Otros».

---

## Regla de exposición

### E1. `Nat.Prime` usado dos secciones antes de explicarse — media

- Línea 222 y 224 (sección 26.4): `example : Nat.Prime 97 := by norm_num`, `example : ¬ Nat.Prime 91 := by norm_num`; línea 227: «(…, divisibilidad, primalidad)»; línea 454 (26.6): `Nat.Prime.two_le | Nat.Prime p → 2 ≤ p`; línea 458: «si `hp : Nat.Prime p`».
- Problema: el registro sitúa `Nat.Prime` en 26.7, y es en la línea 496 donde se dice «`Nat.Prime p` es la proposición "`p` es primo"». En 26.4 y 26.6 aparece sin una palabra.
- Corrección: añadir tras el bloque de la línea 218–225 una frase: «`Nat.Prime n` es la proposición "`n` es primo"; la veremos despacio en la sección 26.7», o mover a 26.4 la frase de la línea 496.
- Comprobado contra el registro (fila «`Nat.Prime`, `Nat.factorial`, `Nat.minFac`, `∣`», 26.7).

### E2. Notación de conjuntos de Lean (`∩`, `∈`, `∪`) sin presentar — media

- Línea 376: `example (s t : Set ℕ) : s ∩ t = t ∩ s`; línea 381: «la meta es `x ∈ s ∩ t ↔ x ∈ t ∩ s`»; línea 713 (ejercicio 26.6): `s ∪ t = t ∪ s`.
- Problema: el registro no tiene ninguna fila para `∈`, `∩` ni `∪` como notación de Lean (búsqueda sin resultados; `∈` solo aparece de pasada en un recuadro de 16.6 sobre `List.Subset`). Los conjuntos como matemática están en «conocimientos que se asumen», pero la notación en Lean, que `x ∈ s` es una proposición, y cómo se teclean los símbolos, no. El texto explica `Set ℕ` pero no los símbolos.
- Corrección: una frase tras la línea 381: «`x ∈ s` (`\in`) es la proposición "`x` pertenece a `s`"; `s ∩ t` (`\cap`) y `s ∪ t` (`\cup`) son la intersección y la unión, y `x ∈ s ∩ t` equivale a `x ∈ s ∧ x ∈ t`».
- Comprobado contra el registro. Los estados y que `simp [and_comm]` cierra la meta, comprobados con Lean.

### E3. `n.factorial` y `|x|` usados en 26.6 antes de explicarse — leve

- Línea 403: `example (x : ℝ) : 0 ≤ |x| := by exact?`; línea 412: `example (n : ℕ) : 0 < n.factorial := by exact?`; línea 453: `Nat.factorial_pos | 0 < n.factorial`.
- Problema: `Nat.factorial` es del registro en 26.7 (línea 496: «`Nat.factorial n` es $n!$»). `|x|` (valor absoluto) no se explica en ningún sitio; `abs` aparece en la lista de la línea 456, después de su uso y sin relacionarlo con las barras.
- Corrección: antes de la línea 402, «(`|x|` es el valor absoluto de `x`, y `n.factorial` es $n!$)».
- Comprobado contra el registro.

### E4. `Real.sqrt`, `√` e `Irrational` sin explicar — leve

- Línea 616: `def root2 : ℝ := Real.sqrt 2`; línea 648: `-- irrational_sqrt_two : Irrational √2`; línea 651: «`Irrational (√2 ^ √2)`».
- Problema: ninguno de los tres está en el registro ni se glosa. Se entienden por el nombre, pero la regla pide decirlo; además el lector ve `Real.sqrt 2` en una línea y `√2` en otra sin saber que son lo mismo.
- Corrección: «`Real.sqrt` es la raíz cuadrada real; Mathlib la muestra con la notación `√` (`\sqrt`). `Irrational x` es la proposición "`x` no es racional"».
- Comprobado contra el registro.

### E5. Vocabulario matemático no asumido — leve

- Línea 193: «las leyes de un anillo conmutativo»; línea 195: «cualquier anillo conmutativo»; línea 241: «cuerpos ordenados (`ℚ`, `ℝ`)»; línea 627: «una clase de equivalencia de sucesiones de Cauchy de racionales».
- Problema: «Conocimientos que se asumen» incluye conjuntos, funciones y relaciones, no estructuras algebraicas ni análisis. «Anillo conmutativo» va con una glosa entre paréntesis (aceptable); «cuerpo ordenado» solo con ejemplos; «sucesión de Cauchy» sin nada.
- Corrección: en 241, «sobre tipos numéricos con división y orden, como `ℚ` y `ℝ` (cuerpos ordenados)»; en 627, «de sucesiones de racionales que se aproximan cada vez más entre sí (sucesiones de Cauchy)».
- Comprobado contra el registro (sin filas para «anillo», «cuerpo», «Cauchy»).

### E6. `Nat.lt_or_ge` nombrado sin enunciado — leve

- Línea 584: «un `by_cases` o `Nat.lt_or_ge` darían el mismo argumento».
- Problema: el nombre no está en el registro ni se da su enunciado (`n < m ∨ n ≥ m`). Ver además T1: la frase entera debe reescribirse.
- Corrección: quitarlo, o dar el enunciado entre paréntesis.
- Comprobado contra el registro y con Lean (`#check @Nat.lt_or_ge`).

### E7. `Dvd.dvd` en la solución 26.4 — leve

- `F-soluciones-26.md`, línea 79 y 82: `Dvd.dvd.mul_right h c`; «El cuarto está en el espacio de nombres de la divisibilidad, y se puede escribir `h.mul_right c`».
- Problema: el capítulo solo presenta el símbolo `∣` y la abreviatura `dvd` de los nombres de lemas (línea 456). Que `a ∣ b` sea notación de `Dvd.dvd a b`, y que por eso funcione `h.mul_right`, no se dice en ningún sitio. Ver C3.
- Corrección: añadir «`a ∣ b` es notación de `Dvd.dvd a b`, y por eso la notación de punto sobre `h` busca en `Dvd.dvd.`», o cambiar la solución principal (C3).
- Comprobado contra el registro.

Usos comprobados y **correctos** (no son defectos): `↔`, `.mp`, `.mpr` (14.7); `by_cases` (23.8, 25.5); `≠` (18.7); `a✝` (19.4); `case h` (19.3); `@` (10.1, 16.6); `.{u_2}` (15.3); `simp [lema]` (21.4); `fun ⟨a, b⟩ => …` (14.10); `sorryAx` (19.9, 25.8); `Float` (7.7); `Pruebas.lean` (13.1); cocientes (25.3); `Decidable` (21.2). `∣` se glosa en la línea 456 («divide, `∣`») antes de su explicación completa en la 496: aceptable. Las remisiones adelantadas a 26.8 (líneas 124 y 229) y a 26.3 (línea 45) están señaladas como tales.

---

## Afirmaciones técnicas dudosas

### T1. «La prueba es clásica, por el `by_contra`» es falso — grave

- Línea 577: «La prueba es clásica, por el `by_contra`:»; línea 584: «No hacía falta: `n < p` es decidible, y un `by_cases` o `Nat.lt_or_ge` darían el mismo argumento sin axiomas propios»; línea 336: «`by_contra h` […] es `apply Classical.byContradiction; intro h`».
- Problema: en Mathlib `v4.36.0`, `by_contra` usa la instancia `Decidable` cuando la meta es decidible, y no añade `Classical.choice`. **Comprobado con Lean**: el mismo argumento con `p` como variable e hipótesis `0 < p`, `1 < p`, `p ∣ n.factorial + 1`, demostrado con `by_contra hle; push Not at hle; …; omega`, da `depends on axioms: [propext, Quot.sound]` (los de `omega`); sustituyendo `by_contra hle` por `apply Classical.byContradiction; intro hle` da los tres. También: `theorem t (a b : ℕ) (h : ¬¬ a < b) : a < b := by by_contra h'; exact h h'` → `does not depend on any axioms`. Los tres axiomas de `infinite_primes` vienen de los lemas: `#print axioms Nat.minFac_prime` y `Nat.minFac_dvd` dan los tres (los demás lemas de la tabla, solo `propext`). Es justo el error contra el que previene la advertencia de 25.8 («Nunca afirmes que una prueba es constructiva [o clásica] por su aspecto»).
- Además, con una meta `¬p`, `by_contra hp` introduce `hp : p`, no `¬¬p` (comprobado): «introduce la negación de la meta» es impreciso en ese caso.
- Corrección: (a) línea 336: «si la meta no es decidible, equivale a `apply Classical.byContradiction; intro h`; si lo es, usa la instancia `Decidable` y no añade axiomas». (b) Líneas 577–584: «La lista contiene los tres axiomas, pero no por el `by_contra`: `n < p` es decidible, y sobre una meta decidible `by_contra` no usa `Classical.choice`. Los trae `Nat.minFac_prime` (`#print axioms Nat.minFac_prime`). La lista habla de toda la cadena de dependencias, no del texto de tu prueba». La observación sobre el testigo explícito puede quedar. (c) Revisar la fila de `by_contra` en `REGISTRO.md` y el resumen (línea 736) si repiten la equivalencia sin matiz.
- Nota: la definición sí es exacta para `not_forall_exists` (línea 308), cuya meta `∃ x, ¬p x` no es decidible.

### T2. La remisión a 6.6 contradice lo que 6.6 dice hoy — media

- Línea 57: «La sección 6.6 explicó la orden y dejó dicho que no se había podido ejecutar en el entorno donde se escribió aquel capítulo. Para este sí se ha ejecutado».
- Problema: `06-instalacion-y-entorno.md`, sección 6.6 (línea ~540), dice ahora lo contrario: «Lo que describe esta sección se ejecutó al preparar el capítulo 26, cuyo código vive en un proyecto creado exactamente así (`codigo-mathlib/`)». Además 6.6 da `lake +leanprover/lean4:v4.36.0 new MiProyecto math` y 26.2 da `lake … init LibroMathlib math`: «creado exactamente así» (en 6.6) y «la orden» (en 26.2) no son literalmente ciertos, aunque 26.2 explica la diferencia entre `new` e `init`.
- Corrección: línea 57: «La sección 6.6 explicó la orden y remitió aquí para ver su salida real. La variante que usamos, desde una carpeta vacía…». En 6.6, cambiar «creado exactamente así» por «creado con la misma plantilla (con `lake init`, sección 26.2)». El resto de 6.6 (el `lakefile.toml`, la línea del linter que 26.2 dice haber quitado, la caché automática) sí concuerda con 26.2 y con `codigo-mathlib/lakefile.toml`.
- Comprobado leyendo los dos archivos.

### T3. `norm_num` no usa las hipótesis del contexto — media

- Línea 273 (tabla): «`norm_num` | cuentas con literales | las que simplifica `simp` | enunciados con variables».
- Problema: la celda «Usa hipótesis» sugiere que usa algunas. No usa ninguna salvo que se le pasen (`norm_num [h]`). **Comprobado con Lean**: `example (x : ℝ) (h : 0 < x) : 0 < x := by norm_num` falla con `unsolved goals`; también `(h : x = 2) : x + 1 = 3`.
- Corrección: «no (solo las que se le pasen: `norm_num [h]`)».

### T4. `ℚ` y `List.Perm` no los define Mathlib — media

- Línea 116: «`ℚ` y `ℝ` son tipos que define Mathlib»; líneas 128–159: «Buena parte de lo que este libro ha definido a mano está en Mathlib», con `List.Perm` como segundo ejemplo; línea 732: «Mathlib define de nuevo, con más generalidad, cosas de este libro: `Even` […], `List.Perm`».
- Problema: **comprobado con Lean** (módulo de definición de cada constante): `Rat` está en `Init.Data.Rat.Basic` y `List.Perm` en `Init.Data.List.Basic`, es decir, en el núcleo de Lean, disponibles sin Mathlib. El capítulo 24 (línea 698) ya decía correctamente que `List.Perm` es de «la biblioteca». Lo que sí es de Mathlib: la notación `ℚ`, `Even`, `List.insertionSort` y sus dos teoremas, `ℝ`.
- Corrección: línea 116: «`ℕ`, `ℤ` y `ℚ` son notación para `Nat`, `Int` y `Rat`, que son de Lean; `ℝ` es un tipo que define Mathlib». Línea 152: «La relación `Perm` del capítulo 24 era una copia de esta, que ya estaba en el núcleo de Lean; Mathlib le añade cientos de lemas». Línea 732: quitar `List.Perm` o decir «y aprovecha `List.Perm`, del núcleo».

### T5. `exact ⟨3, _⟩` no hace lo que hace `use 3` — media

- Línea 296: «Hace lo que `exact ⟨3, _⟩`, sin tener que escribir la prueba en el mismo término.»
- Problema: `exact ⟨3, _⟩` no deja una meta: falla. **Comprobado con Lean**: `don't know how to synthesize placeholder for argument 'h'`. Lo equivalente es `refine ⟨3, ?_⟩` (no está en el registro) o `apply Exists.intro 3` (sí: 17.3 y 19.2; comprobado que deja la meta `2 * 3 + 1 = 7`).
- Corrección: «Hace lo que `apply Exists.intro 3`: da el testigo y deja la prueba como meta».

### T6. `use` no intenta solo `rfl` — leve

- Línea 294: «Después intenta cerrarla con `rfl`.»
- Problema: el ejemplo inmediato (línea 299, `use 3, 7`) cierra una conjunción `3 + 7 = 10 ∧ 3 * 7 = 21`, cosa que `rfl` sola no hace: el descargador de `use` prueba también a partir conjunciones, `trivial` y `assumption`. Comprobado con Lean que `use 3, 7` cierra esa meta y que `use 7, 13` deja entera `1 < 7 ∧ 1 < 13 ∧ 7 * 13 = 91` (o todo o nada).
- Corrección: «Después intenta cerrarla con comprobaciones baratas (`rfl`, hipótesis del contexto, partir una conjunción); si no puede, la deja entera».

### T7. «`ℝ` no tiene igualdad decidible» — leve

- Línea 229: «`ℝ` no tiene igualdad decidible, y `(3 : ℝ) / 4 + 1 / 4` no se reduce a nada».
- Problema: sí hay instancia (`#synth DecidableEq ℝ` → `Real.decidableEq`), pero es clásica. **Comprobado con Lean**: `decide` falla con «After unfolding the instances `Classical.propDecidable`, `LinearOrder.toDecidableEq`, and `Real.decidableEq`, reduction got stuck at `Classical.choice`». La línea 627 lo dice bien («no una instancia de `Decidable` con contenido»); la 229 y la 25.9 usan la versión informal. Es el caso exacto que describe 25.9 («una instancia obtenida de `Classical.propDecidable` […] no sirve para que `decide` calcule»).
- Corrección: «la igualdad de `ℝ` no es decidible por ningún algoritmo: su instancia de `Decidable` es clásica, y `decide` se atasca en ella (sección 25.9)».

### T8. `ring` y los naturales: «anillo conmutativo» — leve

- Línea 193 y 195: «las leyes de un anillo conmutativo»; «igualdades polinómicas sobre cualquier anillo conmutativo».
- Problema: `ℕ` no es un anillo (no hay opuestos) y el segundo ejemplo de la sección es sobre `ℕ`. `ring` trabaja en semianillos conmutativos; el propio mensaje de error lo matiza. Precisamente por eso falla la resta en `ℕ`, que es el «límite más instructivo» de la sección.
- Corrección: «de un anillo conmutativo, o de un semianillo como `ℕ`, donde hay suma y producto pero no resta de verdad».
- No requiere ejecución; coherente con el ejemplo compilado de la línea 190.

### T9. `Nat.minFac` para 1 — leve

- Línea 496: «`Nat.minFac n` es el menor factor de `n` mayor que 1».
- Problema: `Nat.minFac 1 = 1` (y `Nat.minFac 0 = 2`). **Comprobado con `#eval`**. Es la razón de la hipótesis `n ≠ 1` de `Nat.minFac_prime`, y decirlo ayuda a entender la tabla.
- Corrección: añadir «(para `n = 1`, que no tiene ninguno, devuelve 1; de ahí la hipótesis `n ≠ 1` de `Nat.minFac_prime`)».

Comprobado con Lean y **correcto** (no son defectos): el error de `ring` sobre `ℕ` y su posición `3:37`; la sugerencia previa de `ring_nf`; el error de `linarith` (texto y posición `3:52`); el error de `root2` (texto y `3:4`); el mensaje de `exact?` cuando falla; `Set α` es en esta revisión una estructura con un campo `α → Prop` (`#print Set`: campo `Set.Mem`, constructor `Set.ofPred`); la meta tras `ext x`; los estados de las líneas 290, 317–332, 367–371, 539–557; todos los casos de `push Not` de la línea 336; `List.perm_insertionSort` y `List.sortedLE_insertionSort` existen; los enunciados de las dos tablas de lemas (`Nat.succ_le_of_lt` se muestra con `n.succ`); `Nat.exists_infinite_primes` con `≤`; «cualquier teorema que mencione `ℝ` hereda los tres axiomas» (incluso `theorem (x : ℝ) : x = x := rfl`); `sq_add_nat` solo `propext`; `Nat.Prime 97` también sale con `decide`; `norm_num` demuestra `3 ∣ 12`. Las remisiones a 7.7, 7.8, 20 (20.7), 21.5, 25.3, 25.5 (los dos `Classical.byContradiction` anidados), 25.7, 25.8, 25.9 y al capítulo 5 contienen lo que se dice. Mathlib tiene 8712 archivos `.lean` en esta revisión, compatible con los 9117 de la caché (incluye dependencias); `.lake` ocupa hoy 7,4 GB (el texto dice 7,3).

No comprobado: las dos líneas de salida de la descarga de la caché (líneas 66 y 72), porque no se debía ejecutar `lake exe cache get`; y «cientos de miles de teoremas» (línea 387), plausible.

---

## Código sospechoso

### C1. La salida de `#print Even` impresa no es la real — media

- Línea 137 y `Cap26.lean` línea 29: `-- fun {α} [Add α] a => ∃ r, a = r + r`.
- Problema: **comprobado con Lean** (`lake lean LibroMathlib/Cap26.lean`): la salida real es `fun {α} [Add α] a ↦ ∃ r, a = r + r`, con `↦`. El propio capítulo acaba de decir (línea 116) que en este proyecto Lean muestra las funciones con `↦`. El resto de salidas del archivo coinciden con lo impreso.
- Corrección: cambiar `=>` por `↦` en el capítulo y en el comentario de `Cap26.lean`.

### C2. El aviso de `push_neg` está recortado sin decirlo — leve

- Líneas 350–352: `Pruebas.lean:5:2: warning: `push_neg` has been deprecated. Prefer using `push Not` instead.`
- Problema: **comprobado con Lean**: el aviso real sigue con «If you'd rather continue using `push_neg` in your project, you can implement it as follows:» y una macro de tres líneas. El texto lo presenta como «este aviso», completo.
- Corrección: añadir `…` al final del bloque o decir «empieza así».

### C3. Ejercicio 26.4, cuarto enunciado: la solución no es el nombre que dan las convenciones enseñadas — media

- `F-soluciones-26.md`, líneas 70–82: «Los nombres que dan las convenciones: […] `Dvd.dvd.mul_right h c`».
- Problema: con las convenciones de 26.6 (fila «las hipótesis van detrás de `_of_`», y la pista de la línea 456: «tendrá `dvd` y `mul` en el nombre») el lector llega a `dvd_mul_of_dvd_left`, que existe con el mismo enunciado y **compila** (`dvd_mul_of_dvd_left h c`, comprobado). `Dvd.dvd.mul_right` es un alias para la notación de punto, en un espacio de nombres que el capítulo no ha presentado (E7), y no es adivinable con la tabla. El enunciado del ejercicio pide «adivina primero el nombre»: la solución debería dar el nombre adivinable.
- Corrección: poner `dvd_mul_of_dvd_left h c` como solución (en el `.md` y en `Cap26_Soluciones.lean`, línea 63) y dejar `h.mul_right c` como variante comentada. Las cuatro respuestas de `exact?` citadas (líneas 87–90) son exactamente las reales (comprobado).

Sin otros hallazgos: los tres archivos `.lean` coinciden con el texto del capítulo y de las soluciones (enunciados, nombres, orden); las plantillas de ejercicios coinciden con los enunciados; cada solución responde a su enunciado; las afirmaciones de las soluciones comprobadas con Lean son ciertas (`use 2` deja `2 ^ 2 = 2 * 2`; `use 7, 13` deja la conjunción entera y `decide` la cierra; `push Not at h; exact h` demuestra `exists_not_of_not_forall`).

---

## Otros

- **Línea 348**, «En casi todos los tutoriales, y en el plan de este libro, esta táctica se llama `push_neg`»: el lector no conoce ningún «plan de este libro» (es `PLAN.md`, archivo de trabajo). Quitar «y en el plan de este libro». Leve.
- **Línea 575**, «`have`, `use`, `constructor`, `omega`, `exact`: tácticas de los capítulos 19 a 21, más las dos de la sección 26.5»: `use` es de 26.5, no de 19–21, y de 26.5 la prueba usa tres (`use`, `by_contra`, `push Not`). Corrección: «`have`, `constructor`, `omega`, `exact`: tácticas de los capítulos 19 a 21, más tres de la sección 26.5». Leve.
- **Líneas 227 y 229**: la definición dice «`norm_num` evalúa expresiones numéricas» y dos líneas después «`norm_num` no evalúa la expresión; construye una *prueba*». Cambiar la primera por «simplifica» o «calcula, demostrando cada paso». Leve.
- **Línea 25** (prerrequisitos): se cita `Classical.not_forall`, que el capítulo no usa (usa `not_forall_exists`, redemostrado en 26.5). Y la cabecera de `Cap26.lean` (línea 4) y de los otros dos archivos recomienda `lake env lean …`, orden que el libro no presenta; el libro usa `lake lean archivo` (sección 13.1), que funciona igual aquí (comprobado). Leve.
