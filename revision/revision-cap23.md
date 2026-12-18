Archivo de trabajo; no forma parte del libro.

# Revisión del capítulo 23 — Proposiciones definidas inductivamente

Archivos revisados: `23-predicados-inductivos.md`, `F-soluciones-23.md`, `codigo/Cap23.lean`, `codigo/Cap23_Ejercicios.lean`, `codigo/Cap23_Soluciones.lean`. Toolchain: `leanprover/lean4:v4.36.0`.

**Qué se ha comprobado con Lean.** Se han reproducido con `trace_state` todos los estados de prueba impresos en el capítulo y en las soluciones, los tres mensajes de error (`failed to synthesize Decidable (IsEven 4)`, `Index in target's type is not a variable`, `unsolved goals` de la solución 23.4), las salidas de `#print`/`#check` y las cinco líneas de `#print axioms`. **Todos coinciden con lo impreso.** El código del capítulo coincide con `Cap23.lean` (única diferencia: el archivo tiene un `#print Eq` que el texto no muestra). Los hallazgos de abajo son, por tanto, de prosa y de afirmaciones, no de código que no compile.

Los números de línea son los del archivo `.md` correspondiente.

Resumen: 5 hallazgos de exposición (1 medio, 4 leves), 6 de afirmaciones técnicas (2 medios, 4 leves), 3 de código/soluciones (1 medio, 2 leves). Ninguno grave.

---

## Regla de exposición

### E1. `rw` con una equivalencia `↔` — media — comprobado con Lean y contra el registro

- **Líneas 349 y 374** (y **1182**).
- Citas: `rw [← ih]`, con `ih : IsEven n ↔ isEven n = true`; «Reescribiendo con `ih` de derecha a izquierda queda `IsEven (n + 2) ↔ IsEven n`»; y en 23.8, `rw [bigStep_iff_eval]`.
- Problema: la fila del registro de `rw` (20.1) solo cubre `h : l = r`. En el capítulo 20 no aparece ni una vez el símbolo `↔` (comprobado con `grep`), y en los capítulos 21 y 22 no hay ningún `rw` con un lema `…_iff`. Reescribir con una equivalencia es, para el lector, una capacidad nueva de `rw` que se usa dos veces sin presentarla. Además no es inocua: `rw` con `↔` usa `propext` (comprobado: un lema auxiliar cuya única táctica sospechosa es `rw [← ih]` con `ih` una equivalencia da `depends on axioms: [propext]`), y el capítulo cierra con una discusión de axiomas que no lo menciona.
- Corrección propuesta (una de dos):
  1. Añadir en 23.3, antes de `isEven_iff`, una nota de dos frases: «`rw` acepta también una hipótesis `h : p ↔ q`: cambia `p` por `q` igual que con una igualdad. Por dentro convierte la equivalencia en igualdad con `propext`». Y actualizar la fila 20.1 o la 23.3 del registro.
  2. Evitar el uso. Compilan en v4.36.0 (comprobado):
     - caso `case3`: `exact ⟨fun h => ih.mp h.of_add_two, fun h => .add_two n (ih.mpr h)⟩`;
     - ejemplo final: `example : BigStep sampleEnv sample 16 := (bigStep_iff_eval _ _ _).mpr rfl` (o `bigStep_of_eval rfl`).

### E2. «especificación» — leve — comprobado contra el registro

- **Línea 153** (primera aparición; también 376, 1153 y 1186).
- Cita: «`IsEven` es una especificación: dice qué habría que exhibir para estar seguro.»
- Problema: el registro define «especificación» en 24.1. La palabra no aparece en ningún capítulo anterior (00–22, comprobado con `grep`), y aquí se usa como término técnico («una especificación por reglas», «correcto y completo respecto a una especificación», «Una especificación dice lo que dice»). La glosa de la línea 153 es informal y no la marca como término nuevo.
- Corrección: o bien una definición de una línea en 23.2 («llamaremos *especificación* a la descripción de lo que un programa debe cumplir, escrita sin decir cómo se calcula; el capítulo 24 la estudia con detalle»), o bien mover la fila del registro a 23.2 como «(mínimo)».

### E3. `have h₁ := e` sin tipo — leve — comprobado contra el registro

- **Líneas 1160–1161.**
- Cita: `have h₁ := eval_of_bigStep hv`.
- Problema: la definición de 20.4 y su fila del registro solo dan `have h : P := e`. La forma sin tipo solo había aparecido una vez, en 22.7 (línea 797 de `22-induccion.md`), también sin explicar. Aquí el estado impreso (líneas 1167–1175) deja ver el tipo, pero nadie dice que puede omitirse.
- Corrección: escribir el tipo (`have h₁ : eval env e = .ok v := eval_of_bigStep hv`) o añadir media frase: «sin tipo, `have` toma el del término».

### E4. `protected` en la salida de `#print Nat.le` — leve — comprobado contra el registro

- **Línea 462.**
- Cita: `-- protected inductive Nat.le : Nat → Nat → Prop`.
- Problema: `protected` no está en el registro. Su única aparición anterior es otra salida de `#print` en un «Para profundizar» de 16.6, tampoco explicada.
- Corrección: un paréntesis tras el bloque: «(`protected` solo afecta a cómo se abrevia el nombre al abrir el espacio de nombres `Nat`; ignóralo.)».

### E5. Notación `?n` — leve — comprobado contra el registro

- **Línea 119.**
- Cita: «compara la conclusión de la regla, `IsEven (?n + 2)`, con la meta `IsEven 4`, deduce que `?n` es `2`».
- Problema: el lector conoce los huecos como `?m.5` en mensajes de error (10.2, 16.6) y «las incógnitas» de la unificación (19.2), pero la escritura `?n` con el nombre del argumento no se ha usado ni explicado.
- Corrección: «`IsEven (?n + 2)`, donde `?n` es el hueco del argumento `n` (como los `?m.5` de los mensajes de error)».

### Menciones adelantadas correctas (no son defectos)

- Línea 95, Mathlib y su `Even`: «que usaremos en el capítulo 26».
- Línea 759, semántica de paso pequeño: «El capítulo 24 usará esa idea con la máquina de pila» (coincide con la fila 24.3, `MStep`).
- Línea 944, `by_cases` para proposiciones cualesquiera: «otra historia, que contará el capítulo 25» (coincide con la fila 25.5).
- Línea 1203, `Classical.choice`: nombrado ya en 17.6 y 21.7.

Las referencias cruzadas a secciones (2.2, 2.6, 12.3, 14.3, 16.1, 17.6 en el ejercicio 23.5, 18.2, 18.4, 19.3, 21.2, 22.2, 22.4, 22.6, 22.7, y la «promesa» de la motivación del capítulo 13) se han abierto y contienen lo que se dice. La cita literal de 2.2, «ninguna combinación de las dos reglas termina ahí» (línea 279), es exacta.

---

## Afirmaciones técnicas dudosas

### T1. `↔` no «se define con las demás»: es un tipo inductivo propio — media — comprobado con Lean

- **Línea 683** (y, por omisión, la tabla de 672–681 y la línea 1288 del resumen).
- Cita: «Las únicas piezas de la lógica de Lean que no están en la tabla son `→` y `∀`, que son los tipos de funciones, y `¬` y `↔`, que se definen con las demás. Todo lo demás es `inductive`.»
- Problema: es cierto para `¬` (`#print Not` da `def Not : Prop → Prop := fun a => a → False`), pero no para `↔`. `#print Iff` da `structure Iff (a b : Prop) : Prop` con constructor `Iff.intro`. El propio libro lo dijo en 14.7 (registro: «Estructura propia con dos implicaciones (no un `And`)»). La frase contradice el capítulo 14.
- Corrección: «…y `¬`, que se define con `→` y `False`.» y añadir una fila a la tabla: `a ↔ b` | `a`, `b` | ninguno | una, con dos premisas (`a → b` y `b → a`). Añadir `↔` a la lista de la línea 1288.

### T2. «Después de los dos puntos» no basta para ser índice — media — comprobado con Lean

- **Líneas 391, 393–396 y 452.**
- Citas: «El natural del que habla `IsEven` no es un parámetro: está después de los dos puntos de la cabecera, y es un *índice*»; «el argumento de tipo `I` es un *índice*: se declara después de los dos puntos»; «Si todos los constructores devuelven el mismo valor en esa posición, es un parámetro, y conviene declararlo así».
- Problema: el criterio sintáctico es más fuerte de lo que hace Lean 4.36. Lean promueve a parámetro un argumento declarado tras los dos puntos cuando todos los constructores lo usan como variable fija. Comprobado:

  ```lean
  inductive T1 : Nat → Prop where
    | mk (n : Nat) : T1 n
  #print T1    -- number of parameters: 1
  ```

  y con `set_option inductive.autoPromoteIndices false in` delante, `number of parameters: 0`. Es decir: lo que decide es el uso en los constructores, no el lado de los dos puntos; la definición «completa» de 23.4 da el criterio que el lector verá fallar si experimenta con `#print`. Agrava la confusión que `#print` muestre siempre el tipo entero tras los dos puntos, parámetros incluidos: en la línea 462, `Nat.le : Nat → Nat → Prop` tiene los dos naturales «después de los dos puntos» y `number of parameters: 1`, justo después de haber usado ese criterio para `IsEven`.
- Corrección: mantener la definición como convención de escritura y añadir una advertencia breve: «`#print` muestra el tipo completo, con los parámetros incluidos; la cuenta fiable es `number of parameters`. Y si declaras tras los dos puntos un argumento que todos los constructores dejan fijo, Lean 4.36 lo convierte en parámetro por su cuenta.» En la línea 391, apoyar el argumento en que `zero` y `add_two` eligen valores distintos, no en la posición.

### T3. «Una función de Lean tiene que ser total y calculable» — leve — comprobado contra el registro

- **Línea 183.**
- Problema: «calculable» es más fuerte de lo cierto. Lean admite definiciones `noncomputable` (registro 25.7) y el propio libro las usará; `partial def` (9.5) tampoco encaja en «total» sin matiz. La frase quedará desmentida dos capítulos después.
- Corrección: «Una función que Lean vaya a ejecutar y sobre la que queramos razonar tiene que terminar siempre y venir con su algoritmo.» o simplemente quitar «y calculable».

### T4. La explicación de por qué `cases` introduce `propext` no distingue los dos ejemplos — leve — comprobado con Lean

- **Línea 1203.**
- Cita: «lo introduce `cases` al comparar índices escritos con literales numéricos, como `1` y `n + 2`. La inversión de `not_le_one_zero`, en cambio, no depende de ninguno.»
- Problema: los hechos son correctos (comprobado: `not_isEven_one`, `IsEven.of_add_two`, `not_isEven_three` → `[propext]`; `not_le_one_zero`, `not_bigStep_unbound`, `not_bigStep_div_zero` → ninguno; el `propext` de `eval_of_bigStep` viene de `simp`: sustituyéndolo por `exact if_neg hy` no queda ningún axioma). Pero la explicación no separa los casos: `not_le_one_zero` también compara literales (`1` con `0`, `0` con `n + 1`). Experimento: con `P` de regla `P (n + 1)` y `Q` de regla `Q (n + 2)`, `¬ P 0` y `¬ Q 0` no usan axiomas; `¬ Q 1` usa `propext`. El axioma aparece cuando hay que quitar un sucesor a los dos lados (`n + 2 = 1` → `n + 1 = 0`), no cuando un lado es `0`. Tampoco lo evita `nomatch` (`fun h => nomatch h` para `¬ IsEven 1` también da `[propext]`).
- Corrección: «lo introduce `cases` cuando, para comparar índices como `1` y `n + 2`, tiene que quitar un sucesor a cada lado: usa un lema de la biblioteca que depende de `propext`. En `not_le_one_zero` un lado es `0` y basta ver que los constructores son distintos.»

### T5. `Star.trans` no es «la prueba de `append_assoc`» — leve — no requiere Lean

- **Línea 604.**
- Cita: «Es la prueba de `append_assoc`, y no por casualidad: una cadena de pasos es una lista.»
- Problema: si una cadena es una lista, `Star.trans` es la *concatenación* (pone el paso `h` delante de la llamada recursiva `ih h₂`): corresponde a la definición de `append`, no al teorema de asociatividad. `append_assoc` (22.4) es una igualdad entre listas y no tiene análogo aquí, porque en `Prop` no hay nada que igualar.
- Corrección: «Es la definición de `append` de la sección 22.4, leída como prueba, y no por casualidad: una cadena de pasos es una lista, y unir dos cadenas es concatenarlas.»

### T6. «la definición de la sección 18.2, con un nombre propio» — leve — comprobado contra el capítulo 18

- **Líneas 411–416.**
- Problema: en 18.2 la definición ya se llamaba `MyEq` (línea 104 de `18-igualdad.md`) y era `{α : Sort u}`; la de aquí es `{α : Type}`. No es «la definición de 18.2 con un nombre propio»: es el mismo `MyEq`, restringido a `Type`.
- Corrección: «Este es el `MyEq` de la sección 18.2 (aquí solo para `Type`, que basta):».

---

## Código sospechoso

No hay código del capítulo ni de las soluciones que no compile como está impreso, ni estados o mensajes que difieran de los reales. Los hallazgos son de las soluciones (texto que acompaña al código) y de un paso que el texto da por explicado.

### C1. Solución 23.4: la hipótesis que deja `cases` no es «de la misma forma» y la inducción directa no cierra — media — comprobado con Lean

- **`F-soluciones-23.md`, línea 148.**
- Cita: «`step` encaja si `n` es un sucesor `n✝ + 1`, y deja una hipótesis de la misma forma que la original, con un número menor. Se podría seguir por inducción sobre `n`.»
- Problema: la hipótesis original es `Le (n + 1) n`; la que queda (línea 144) es `Le (n✝ + 1 + 1) n✝`, o sea `Le (k + 2) k`: la distancia ha crecido, no es la misma forma. Y la inducción sobre `n` que sugiere el texto no cierra. Comprobado:

  ```lean
  example (n : Nat) : ¬ Le (n + 1) n := by
    induction n with
    | zero => intro h; cases h
    | succ k ih =>
      intro h
      cases h with
      | step h' => exact ih h'
  -- error: Application type mismatch: h' has type Le (k + 1 + 1) k
  --        but is expected to have type Le (k + 1) k
  ```

  Haría falta un lema auxiliar (`Le (m + 1) n → Le m n`) o generalizar el enunciado.
- Corrección: «…y deja `Le (n✝ + 2) n✝`: una hipótesis parecida, pero con la distancia aumentada, de modo que una inducción sobre `n` no puede usarla directamente (haría falta antes el lema `Le (m + 1) n → Le m n`). Es más corto traducir a aritmética…».

### C2. Solución 23.5: «se invierte `h₂` y no `h₁`» — leve — comprobado con Lean

- **`F-soluciones-23.md`, línea 190.**
- Cita: «Se invierte `h₂` y no `h₁` por la misma razón que en `Le.trans`: en `MyEq b c` el índice es `c`, que es una variable libre que se puede sustituir.»
- Problema: invertir `h₁` funciona igual de bien. Compila en v4.36.0:

  ```lean
  theorem MyEq.trans {α : Type} {a b c : α} (h₁ : MyEq a b) (h₂ : MyEq b c) : MyEq a c := by
    cases h₁
    exact h₂
  ```

  En `h₁ : MyEq a b` el índice `b` también es una variable. La analogía con `Le.trans` no vale: allí la elección importaba porque era una *inducción* (comprobado: `induction h₁` deja `ih : Le n✝ c → Le a c` con `h₂ : Le (n✝ + 1) c`, inservible); una inversión solo necesita que el índice sea sustituible.
- Corrección: «Vale invertir cualquiera de las dos: en ambas el índice es una variable. (En `Le.trans` la elección importaba porque era una inducción.)».

### C3. 23.7: por qué hacen falta `(x := 1) (y := 15)`, y `constructor` aquí falla — leve — comprobado con Lean

- **Línea 770.**
- Cita: «Con tácticas hay que decir qué valores tienen las partes, porque `16` se puede descomponer como suma de muchas maneras».
- Problema: la afirmación es correcta, pero el lector viene de 23.2, donde `apply IsEven.add_two` resolvió solo `?n + 2 = 4` y se le dijo que `constructor` «busca ella sola un constructor cuya conclusión encaje». Aquí ambas cosas fallan, y el texto no enseña qué pasa. Reales en v4.36.0:

  ```text
  error: Tactic `apply` failed: could not unify the conclusion of `@BigStep.add`
    BigStep ?env (Expr.add ?a ?b) (?x + ?y)
  with the goal
    BigStep sampleEnv sample 16
  ```

  y `constructor` da `Tactic 'constructor' failed: no applicable constructor found`.
- Corrección: mostrar el mensaje de `apply BigStep.add` (es corto y es el de 19.2) y añadir media frase: «Lean no adivina `?x` y `?y`; tampoco `constructor` encuentra regla».

---

## Otros

- **`IsEven` e `isEven` ya existían con otro significado.** El ejercicio 21.3 definió `def IsEven (n : Nat) : Prop := n % 2 = 0` y le dio una instancia `Decidable`, de modo que `example : IsEven 10 := by decide` funcionaba allí; 9.1 definió un `isEven` por recursión mutua. La sección 23.2 (línea 159–172) dice que «`decide` no ayuda» sin recordar que este `IsEven` es otro. No hay choque de compilación (`Cap23` solo importa `Cap13`), pero una frase evitaría la perplejidad: «(En el ejercicio 21.3 llamamos `IsEven` a otra definición, `n % 2 = 0`; esta es distinta.)». Leve.
- **Líneas 458 y 555.** «En el capítulo 20 usamos `≤` sin saber cómo estaba definido» y «que usaste en los capítulos 20 y 21 (`Nat.le_trans`, `Nat.le_refl`…)»: `≤` y esos dos lemas se leyeron por primera vez en 16.6; `Nat.le_refl` no aparece en el cuerpo de los capítulos 20 ni 21 (comprobado con `grep`). Propuesta: «desde el capítulo 16». Leve.
- **Línea 955 frente a 1035.** `cases hv : env name with` aparece en el bloque de código ochenta líneas antes de explicarse, mientras que `by_cases`, que se usa en el mismo bloque, sí se presenta antes en un recuadro. Convendría una línea junto al recuadro de `by_cases`: «y una variante de `cases`, `cases h : e with`, que se explica al llegar al caso `var`». Leve.
- **Líneas 206–212.** En el caso `zero` el contexto conserva `n : Nat` sin relación con el `0` de la meta, y el texto dice «es que `n` era `0`». El paréntesis de la línea 222 explica el `n✝` del otro caso; valdría adelantarlo: la variable original se queda en el contexto, ya sin uso. Lo mismo ocurre con `c` en la línea 521. Leve.
- **Línea 371 frente a 374.** El estado muestra `IsEven n.succ.succ` y la prosa dice `IsEven (n + 2)`. Bastaría «(`n.succ.succ` es `n + 2`)», como se hizo en 22.2. Leve.
- **`Cap23.lean`, línea 123.** Hay un `#print Eq` con su salida que el capítulo no muestra ni menciona. Inofensivo; o se cita en 23.4 (vendría bien junto a `MyEq`) o se quita.
- **Axiomas de `isEven_iff`.** No está en la lista final; depende de `[propext]` (por `simp`, por `rw` con `↔` y por las inversiones). Si se adopta la corrección E1, merece una línea en el párrafo de axiomas.
