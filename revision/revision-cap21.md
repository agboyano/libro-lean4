Archivo de trabajo; no forma parte del libro.

# Revisión independiente — Capítulo 21 (Automatización y procedimientos de decisión)

Archivos revisados: `21-automatizacion.md`, `F-soluciones-21.md`, `codigo/Cap21.lean`, `codigo/Cap21_Ejercicios.lean`, `codigo/Cap21_Soluciones.lean`. Contrastados con `REGISTRO.md` y con los capítulos a los que se remite (5, 9, 11, 15, 17, 18, 19, 20, 25).

Método: los tres archivos Lean se han compilado con v4.36.0 (`lake lean`): `Cap21.lean` y `Cap21_Soluciones.lean` sin errores ni avisos, `Cap21_Ejercicios.lean` solo con avisos de `sorry`. Todas las líneas de los bloques `lean` del capítulo y de las soluciones aparecen en esos archivos (los ejemplos que fallan, como comentario). Los ejemplos que fallan y las afirmaciones sobre lo que cada táctica puede o no puede se han ejecutado aparte en un archivo temporal (`codigo/RevTmp21.lean`, ya borrado). No se ha modificado ningún archivo existente.

Recuento: 13 hallazgos numerados (0 graves, 4 medios, 9 leves) y 4 observaciones menores en «Otros».

| Categoría | Grave | Media | Leve |
|---|---|---|---|
| Regla de exposición | 0 | 0 | 2 |
| Afirmaciones técnicas dudosas | 0 | 4 | 5 |
| Código sospechoso | 0 | 0 | 2 |

---

## Regla de exposición

No hay violaciones graves ni medias. La prosa se ha contrastado término a término con el registro; los nombres poco comunes que aparecen en salidas de Lean están cubiertos: `@[reducible]` (18.7), `@[instance_reducible]` (11.2), `id` en términos generados (20.1), `Sort u`, `max` (15.3), `[inst : C α]` con nombre (11.3), `congrArg`, `Eq.trans` (18.5), `HAdd.hAdd` (11.4), `↑` (11.4), `nomatch` (18.7), `<;>` (19.3), `cases` sin `with` y la cruz `h✝` (19.4), `Nat.two_mul`, `List.length_append`, `List.reverse_append`, `List.reverse_reverse` (20.6), `Nat.le_trans`, `Nat.le_succ` (16.6), `List.range` (10.3), `List.filter` (10.4), «forma normal» (3.3), «reducción al absurdo» (5.3–5.4).

Usos anticipados que son deliberados y están avisados, y por tanto aceptables:

- Líneas 37–49 (motivación): `decide`, `omega`, `simp` y `grind` se usan antes de definirse; el texto lo dice («Este capítulo presenta esas tácticas»).
- Línea 915: «`Quot.sound` es una propiedad de los tipos cociente». «Tipo cociente» solo está nombrado (15.8), pero la frase va precedida de «El capítulo 25 explica qué dice cada uno; por ahora basta una frase».
- Línea 412: `Decidable.em` y `Decidable.byContradiction` solo se nombran.

Hallazgos:

### E1. «constante» en la definición de axioma — leve

- **Línea 913:** «Un axioma es una constante que Lean acepta sin término que la defina: un enunciado que se da por bueno.»
- **Problema:** «constante» en el sentido de Lean (un nombre declarado, con tipo) no figura en el registro hasta 25.2 (fila «`axiom` … constante sin término»). Antes solo aparece en «plegado de constantes» (13.6) y, en este mismo capítulo, como «constante numérica» (definición de `omega`, línea 726). El lector la leerá en ese otro sentido. Comprobado contra el registro.
- **Corrección propuesta:** «Un axioma es un nombre con un tipo que Lean acepta sin término que lo defina: un enunciado que se da por bueno.»

### E2. «términos opacos» sin presentar — leve

- **Líneas 832, 1199 y 1349:** «o si no es lineal o contiene términos opacos (y el `where` los delata)»; «¿productos?, ¿términos opacos?»; «si no es lineal o tiene términos opacos».
- **Problema:** la sección 21.5 explica la idea con otra expresión, «cajas cerradas» (líneas 792 y 814), y nunca dice que eso sea un «término opaco». En el registro, «opaco» significa otra cosa: `opaque` (9.5, «opaca para la lógica») y «relación opaca» (16.6, 17.2). Comprobado contra el registro.
- **Corrección propuesta:** en la línea 814, donde se dice «Otra vez cajas cerradas», añadir «(términos *opacos* para `omega`: no mira dentro)»; o usar «cajas cerradas» en las tres líneas citadas.

---

## Afirmaciones técnicas dudosas

### T1. «El kernel no despliega la recursión bien fundada» es falso — media — comprobado con Lean

- **Línea 98:** «y también con funciones definidas por recursión bien fundada, que el kernel no despliega (era el caso de `bits 5 = 3` en la sección 18.3)».
- **Línea 309:** «**El kernel no puede hacer el cálculo.**»
- **Línea 330:** «`bits` está definida por recursión bien fundada, que el kernel no despliega.»
- **Línea 1190 (derivada):** «Es un cálculo hecho con pruebas de igualdad en lugar de con pasos del kernel.»
- **Problema:** quien no despliega `bits` es el elaborador, porque Lean marca como irreducibles las definiciones por recursión bien fundada. El kernel sí hace el cálculo. Con `bits` tal como está en el capítulo:

  ```lean
  example : bits 5 = 3 := by decide +kernel   -- se acepta

  unseal bits in
  example : bits 5 = 3 := by rfl              -- se acepta

  unseal bits in
  example : bits 5 = 3 := by decide           -- se acepta
  ```

  Las tres compilan en v4.36.0 (la primera depende de `[propext, Quot.sound]`). El propio mensaje de la línea 322 es de la táctica («Tactic `decide` failed to reduce»), no del kernel. La sección 18.3 lo decía bien: «Lean las traduce a una forma interna que, por decisión de diseño, no despliega al comparar». El capítulo 21 lo ha endurecido hasta hacerlo incorrecto, y la fila 21.1 del registro repite la idea.
- **Corrección propuesta:** línea 98: «…recursión bien fundada, que Lean, por decisión de diseño, no despliega al comparar (sección 18.3)». Línea 309: «**Lean no despliega la definición.**». Línea 330: «…por recursión bien fundada, que Lean no despliega al reducir. Es el mismo obstáculo que tenía `rfl`…». Línea 1190: «…en lugar de desplegando la definición». No hace falta presentar `unseal` ni `decide +kernel`.

### T2. La «quinta limitación» de `decide` no es el tiempo ni carece de mensaje — media — comprobado con Lean

- **Línea 332:** «Hay una quinta limitación, sin mensaje: el tiempo. `decide` hace el cálculo dentro del kernel, que no es un intérprete rápido. Veinte casos no son nada; un millón, sí.»
- **Problema:** el límite que el lector encontrará primero llega mucho antes y sí tiene mensaje. El mismo patrón de `small_squares` con cota 85 compila; con cota 100 falla:

  ```lean
  theorem t100 : ∀ n, n < 100 → n * n < 10000 := by decide
  -- error: maximum recursion depth has been reached
  -- use `set_option maxRecDepth <num>` to increase limit
  ```

  El texto invita a creer que cualquier cosa por debajo de «un millón» funciona. Además, la evaluación que falla aquí la hace la táctica antes de llegar al kernel (véase T1).
- **Corrección propuesta:** «Hay una quinta limitación: el tamaño. `decide` no ejecuta código compilado, reduce términos, y eso es lento y tiene un tope de profundidad. Veinte casos no son nada; con cien, el ejemplo anterior ya falla con `maximum recursion depth has been reached`.» Conviene suavizar también la línea 1206 («`rfl` y `decide` son instantáneas y predecibles»), que contradice este párrafo.

### T3. `∀ n, 0 + n = n` como ejemplo de lo que la automatización no hace — media — comprobado con Lean

- **Línea 1212:** «Lo que ninguna de estas tácticas hace es inducción. Todas razonan sobre una meta con un número fijo de pasos; `∀ n, 0 + n = n` necesita un argumento que recorra los naturales.»
- **Problema:** tres de las tácticas del capítulo cierran exactamente esa meta, porque la biblioteca ya tiene el lema:

  ```lean
  example : ∀ n, 0 + n = n := by simp     -- se acepta
  example : ∀ n, 0 + n = n := by omega    -- se acepta
  example : ∀ n, 0 + n = n := by grind    -- se acepta
  ```

  La solución del ejercicio 21.1 (b) lo afirma ella misma («`simp` tiene el lema `Nat.zero_add`, y para `omega` es aritmética lineal»). El lector que pruebe el ejemplo del texto verá que la frase es falsa.
- **Corrección propuesta:** usar un enunciado sobre una función propia, sin lemas en la biblioteca: «…`∀ n, 2 * sumTo n = n * (n + 1)` (ejercicio 21.6) necesita un argumento que recorra los naturales, y ninguna lo encuentra sola». Comprobado: con el `sumTo` del ejercicio, `simp [sumTo]` da `simp made no progress`, y `omega`, `grind [sumTo]`, `decide` e `intro n; rfl` fallan.

### T4. Referencia errónea: `of_decide_eq_true` no aparece en la sección 19.8 — media — comprobado (búsqueda en el capítulo 19)

- **Línea 240:** «Es el término que aparecía en la sección 19.8 dentro de lo que generaba `exists`; el de `contradiction` usaba a su pariente `of_decide_eq_false`.»
- **Problema:** la segunda mitad es correcta (19.8, línea 1011 del capítulo 19: `absurd h (of_decide_eq_false (Eq.refl (decide False)))`). La primera no: `of_decide_eq_true` no aparece en ningún lugar del capítulo 19, y la sección 19.8 no muestra ningún término generado por `exists`. Es la primera vez que el lector ve ese nombre.
- **Corrección propuesta:** «Su pariente `of_decide_eq_false` ya había aparecido en la sección 19.8, dentro del término que generaba `contradiction`.»

### T5. Referencia errónea: el cabo de `==` en la condición es de 9.4, no del capítulo 11 — leve — comprobado (búsqueda en los capítulos 9 y 11)

- **Línea 1161:** «Queda un cabo suelto del capítulo 11. Si la condición se escribe con `==`:»
- **Problema:** el capítulo 11 no trata la terminación con `==`. La advertencia está en la sección 9.4 («en estas condiciones, `=` y no `==`», con `bitsBool` y el mismo estado `h✝ : ¬(n == 0) = true`), y la regla se repite en 13.1.
- **Corrección propuesta:** «Queda un cabo suelto de la sección 9.4, que advirtió de que con `==` la función se rechaza y no pudo explicar por qué.»

### T6. Dos referencias de sección imprecisas — leve — comprobado (lectura de los capítulos 11, 15 y 17)

- **Línea 181:** «Para las conectivas hay instancias con premisas, como las de la sección 11.3». Las instancias con premisas son de la sección 11.5 («Instancias que dependen de otras»); 11.3 trata los argumentos de instancia de las funciones. **Corrección:** «sección 11.5».
- **Línea 144:** «de la que no se podría sacar un `Bool` (es la restricción de eliminación de la sección 17.5)». El caso de `∨` hacia `Bool` es justo el ejemplo `side : A ∨ B → Bool` de la sección 15.6; la 17.5 trata `∃` y remite a aquel. **Corrección:** «(es la restricción de eliminación de la sección 15.6, completada en la 17.5)».

### T7. «De él se deduce el tercero excluido» — leve — comprobado con Lean

- **Línea 915:** «`Classical.choice` es el que trae la lógica clásica: de él se deduce el tercero excluido para cualquier proposición.»
- **Problema:** el tercero excluido no sale de `Classical.choice` solo. `#print axioms Classical.em` da `[propext, Classical.choice, Quot.sound]`, y el capítulo 25 (línea 303) enuncia Diaconescu con los tres («De `Classical.choice`, `propext` y `funext` se deduce…»).
- **Corrección propuesta:** «de él, con ayuda de los otros dos, se deduce el tercero excluido para cualquier proposición.»

### T8. El remedio con `==`: «`simp at`» y «antes de que nada pueda usarlo» — leve — comprobado con Lean

- **Línea 1179:** «Es equivalente a `¬b = 0`, pero hay que traducirlo (con `simp at`, como en la sección 21.4) antes de que nada pueda usarlo.»
- **Problema:** son dos imprecisiones.
  1. La hipótesis es inaccesible (`h✝`), así que `simp at h`, lo único que enseñó 21.4, no se puede escribir. Lo que funciona es `simp at *`, que el libro no ha presentado (el registro solo tiene `at h` y `at h ⊢`, de 20.1). Comprobado: con `==`, `decreasing_by apply Nat.mod_lt; simp at *; omega` compila; sin el `simp at *`, `omega` falla con `No usable constraints found`.
  2. «Nada» es demasiado: `grind` usa la hipótesis sin traducir (`example (b : Nat) (h : ¬(b == 0) = true) : 0 < b := by grind` se acepta).
- **Corrección propuesta:** «…pero `omega` no lo entiende: habría que traducirlo antes, como hizo `simp at h` en la sección 21.4, y aquí la hipótesis ni siquiera tiene nombre.»

### T9. «Enunciados que todavía no sabes demostrar»: `2 < 3` — leve — comprobado con Lean

- **Líneas 34–40:** «hay enunciados más sencillos que todavía no sabes demostrar. Este, por ejemplo: […] `2 < 3` […] sin eso no hay término que escribir.»
- **Problema:** el lector tiene desde 17.2 `Nat.lt_add_one` (usado allí como `Nat.lt_add_one 4 : 4 < 5`), y `example : 2 < 3 := Nat.lt_add_one 2` compila. Sí hay término que escribir, con un lema leído como caja negra.
- **Corrección propuesta:** «…que solo sabes demostrar si alguien te da el lema exacto» y cerrar con «No se ha visto cómo está definido `<`: en 17.2 hubo que tomar prestado `Nat.lt_add_one`. Sin embargo…»; o cambiar el ejemplo por `7 < 30`, para el que no hay lema directo.

---

## Código sospechoso

Sin hallazgos graves ni medios. Comprobado por ejecución que coinciden literalmente con v4.36.0:

- todas las salidas de `#check`, `#print`, `#synth`, `#eval` y `#print axioms` del capítulo y de las soluciones;
- los mensajes de error: `rfl` (línea 81), los cuatro de `decide` (278, 290, 303, 322), `em_dec p` (408), `LawfulBEq Coupon` (485), los dos `simp made no progress` (581, 692), `unsolved goals` (660), los tres de `omega` (750, 782, 802), `grind` (889), `decide` con `p ∨ ¬p` (1001), `a[i]` (1039) y `gcdMod` (1108), con las columnas que les corresponden;
- los estados intermedios de las líneas 601 y de las soluciones 21.4 b) y c);
- las 24 celdas de la tabla del ejercicio 21.1, una a una;
- las afirmaciones de las soluciones: `grind` no prueba `a * a ≤ b * b` (21.5); los mensajes de `omega` de 21.5; `swap_term` y `swap_tactic` generan el mismo término salvo el nombre de una variable (21.6); las dos metas de terminación de 21.8.

Las pruebas que el capítulo llama constructivas (`em_dec`, `two_lt_three`, `small_squares`, `by_hand`, `swap_term`, `swap_tactic`) dan `does not depend on any axioms`.

Hallazgos:

### C1. El `Coupon` del capítulo no es «el de la sección 18.7» — leve — comprobado (lectura de 18.7)

- **Líneas 471–478:** «El `Coupon` de la sección 18.7, cuyo `==` contestaba siempre `true`» seguido de `structure Coupon where code : String` e `instance : BEq Coupon := ⟨fun _ _ => true⟩`.
- **Problema:** en 18.7 el campo es `code : Nat` (se usa `Coupon.mk 1 == Coupon.mk 2` y la prueba pasa por `congrArg Coupon.code`), y la instancia está escrita con `where` y `beq _ _ := true`. El comportamiento es el mismo, pero no es la misma declaración que el texto dice repetir.
- **Corrección propuesta:** copiar la de 18.7 (`code : Nat`, `instance : BEq Coupon where beq _ _ := true`) en el capítulo y en `Cap21.lean`.

### C2. Recuento de líneas en la solución 21.6 b) — leve — comprobado (lectura de `F-soluciones-20.md`)

- **`F-soluciones-21.md`, línea 304:** «Cuatro líneas en lugar de las siete del capítulo 20, al precio de tres axiomas en lugar de uno.»
- **Problema:** las dos cifras cuentan cosas distintas. La prueba del capítulo 20 tiene siete líneas en total y cuatro de tácticas (cuatro `rw`); la nueva tiene seis en total y tres de tácticas (`have`, `rw`, `grind`). Lo de los axiomas es correcto (`[propext]` frente a los tres).
- **Corrección propuesta:** «Tres líneas de tácticas en lugar de cuatro, y ninguna de ellas pide buscar un lema; al precio de tres axiomas en lugar de uno.»

---

## Otros

- **Línea 144, cita no literal.** ««y da la prueba»» va entre comillas, pero el capítulo 5 (línea 175) dice «y entrega la prueba correspondiente». Quitar las comillas o citar literalmente. Leve.
- **Línea 1206, orden de la lista.** La frase ordena `rfl`/`decide`, `omega`, `simp`, `grind` y sigue con «Cuanto más abajo en la lista», pero la tabla de 21.9, justo encima, pone `simp` antes que `omega`. Decir «cuanto más a la derecha en esta enumeración» o reordenar la tabla. Leve.
- **Mensajes truncados sin aviso.** El recorte de la línea `Hint:` final solo se avisa en la línea 294. Los mensajes de las líneas 303, 408, 485 y 1001 también terminan con una sugerencia que se ha omitido. Bastaría una frase general la primera vez («de aquí en adelante omitimos la sugerencia final de estos mensajes»). Leve.
- **Dos formatos de «failed to synthesize».** Los mensajes de las líneas 303 y 485 («error: failed to synthesize») y el de la 408 («error(lean.synthInstanceFailed): failed to synthesize instance of type class») tienen cabeceras distintas. Los dos son reales (el primero lo emiten `decide` y `#synth`; el segundo, la elaboración de un término), así que no hay nada que corregir, pero un lector atento puede creer que es una errata; una nota de media línea lo evitaría.
