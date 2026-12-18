Archivo de trabajo; no forma parte del libro.

# Revisión independiente — Capítulo 25 (Lógica clásica en Lean)

Archivos revisados: `25-logica-clasica.md`, `F-soluciones-25.md`, `codigo/Cap25.lean`, `codigo/Cap25_Ejercicios.lean`, `codigo/Cap25_Soluciones.lean`. Contraste con `REGISTRO.md` y con los capítulos 5, 14, 17, 21, 23 y 24. Lean 4.36.0; las comprobaciones se hicieron en un archivo temporal `codigo/RevTmp25.lean`, ya borrado.

Resultado general: el capítulo está en buen estado. Todas las salidas de `#print axioms`, `#check` y `#print` y los ocho mensajes de error (seis del capítulo, dos de las soluciones) se reprodujeron literalmente, con la misma línea y columna. No hay hallazgos graves. Hay 2 de severidad media y 16 leves.

## Regla de exposición

Menciones hacia delante que el texto avisa y que son aceptables: `noncomputable` en 25.4 (línea 297: «se explica en la sección 25.7; por ahora, léela como lo que dice»); `Classical.choice` y `Quot.sound` en 25.1–25.2 (la tabla de la línea 116 remite a 25.3 y 25.4); Mathlib (línea 122, «del capítulo 26»); `sorryAx` (línea 126, remite a 25.8 y ya está en el registro, 19.9).

**E1. `Classical.not_forall` se usa sin haber mostrado nunca su tipo — media — comprobado con Lean**

- Línea 399: «En la biblioteca es `Classical.not_forall`.» Línea 722 (ejercicio 25.5): «Necesitarás `by_cases` sobre `∀ y, p y`, y `Classical.not_forall` (o el `not_forall_exists` del capítulo)». Solución, línea 130: `have ⟨x, hx⟩ := Classical.not_forall.mp h`.
- Problema: el registro lo tiene como «solo nombrado» (17.6–17.7) y el capítulo 25 tampoco enseña su enunciado. La frase «en la biblioteca es…» sugiere que tiene la forma de `not_forall_exists` (una implicación con `p` explícito), pero `#check @Classical.not_forall` da `∀ {α : Sort u_1} {p : α → Prop}, (¬∀ (x : α), p x) ↔ ∃ x, ¬p x`: es un `↔` con argumentos implícitos. Quien siga la pista del ejercicio escribirá `Classical.not_forall p h` y fallará; la solución necesita `.mp`.
- Corrección: añadir en 25.5, tras la línea 399, el `#check @Classical.not_forall` con su salida y la frase «es una equivalencia; el sentido que hemos demostrado es `.mp`». Alternativa: que la pista del ejercicio 25.5 diga solo `not_forall_exists`.

**E2. `have ⟨x, hx⟩ := …` como táctica — leve — comprobado con Lean**

- `F-soluciones-25.md`, línea 130: `· have ⟨x, hx⟩ := Classical.not_forall.mp h`.
- Problema: el registro tiene `have h : P := e` como táctica (20.4), el patrón en `fun ⟨a, b⟩` (14.10) y en `let ⟨a, b⟩ :=` (17.1), y para abrir un `∃` en modo táctica `obtain ⟨w, hw⟩ := h` (19.6). `have` con patrón no aparece en ningún capítulo anterior (búsqueda de `have ⟨` en los capítulos 1–24: cero resultados).
- Corrección: `obtain ⟨x, hx⟩ := Classical.not_forall.mp h` (comprobado: compila igual). Cambiarlo también en `Cap25_Soluciones.lean`.

**E3. `Nat.lt_succ_of_le` — leve — comprobado contra el registro**

- `F-soluciones-25.md`, línea 189: `theorem t_hand … := Nat.lt_succ_of_le h`.
- Problema: el lema no está en el registro ni se ha usado antes, y el enunciado del ejercicio 25.7 no da pista. El lector tiene que encontrarlo con las convenciones de 20.6.
- Corrección: añadir una pista en el ejercicio («busca el lema con las convenciones de la sección 20.6, o recuerda el paréntesis de 25.8 sobre cómo está definido `<`»), o mostrar el tipo del lema en la solución. Alternativas que también compilan sin axiomas: `Nat.succ_le_succ h`, `Nat.lt_add_one_of_le h`.

**E4. «modelos» en sentido lógico, sin explicar — leve — comprobado contra el registro**

- Línea 228: «se demuestra construyendo modelos». Línea 659: «se conocen modelos en los que valen».
- Problema: el término no está en el registro, y en los capítulos 1–24 «modelo» solo aparece en sentido coloquial.
- Corrección: una aposición la primera vez («modelos: interpretaciones de la teoría en las que valen todas sus reglas y, en este caso, falla el tercero excluido»), o reformular sin la palabra («es un resultado sobre la teoría, que se demuestra desde fuera de ella»).

**E5. «clases» de un cociente, sin definir — leve**

- Línea 222 (Para profundizar): «`Quot.sound` dice que sus clases son iguales… se define sobre las clases… a partir de una clase, una función.»
- Problema: los dos párrafos anteriores hablan de «el elemento de `Quot r` que representa a `a`»; la palabra «clase» no se ha introducido (ni aquí ni en 15.8).
- Corrección: en la línea 218, «`Quot.mk r a` es el elemento de `Quot r` que representa a `a` (su *clase*)».

**E6. «instancia de último recurso» y activación al abrir el espacio de nombres — leve — comprobado contra el registro**

- Línea 473: «hace visibles en ella los nombres del espacio `Classical`, y con ellos activa `Classical.propDecidable` como instancia de último recurso».
- Problema: ni la prioridad de instancias ni las instancias que solo se activan al abrir un espacio de nombres (`scoped instance`) están en el registro. Con lo que el lector sabe de `open` (7.8: permite el nombre corto), no se entiende por qué abrir un espacio cambia la resolución de instancias. El comportamiento descrito es correcto (comprobado: con `open Classical in`, `#synth Decidable (1 = 1)` sigue dando `instDecidableEqNat 1 1`).
- Corrección: una frase. «Algunas instancias de la biblioteca solo participan en la búsqueda cuando su espacio de nombres está abierto; `Classical.propDecidable` es una de ellas, y además tiene prioridad baja: Lean la usa solo si no encuentra otra.»

**E7. `intros` en `Cap25.lean` — leve — comprobado contra el registro**

- `codigo/Cap25.lean`, prueba `em_diaconescu`: `rw [hpred]; intros; rfl`.
- Problema: `intros` no está en el registro. El texto avisa de que la prueba no se recorre (línea 305), pero el archivo dice que está «para quien quiera seguirla».
- Corrección: `intro _ _` o `fun _ _ => rfl`, o un comentario en el archivo que diga que la prueba usa una táctica no vista.

## Afirmaciones técnicas dudosas

**T1. «`inductive`, `fun`, `match` y `rfl`» no garantizan cero axiomas — media — comprobado con Lean**

- Línea 124: «Por eso una prueba hecha solo con `inductive`, `fun`, `match` y `rfl` responde `does not depend on any axioms`.» Tabla de 25.8, línea 621: «términos, `rfl`, `exact`, … | ninguno», y línea 623, que atribuye el `propext` solo a `cases`.
- Problema: es falso tal como está escrito, y el contraejemplo es el del capítulo 23. Con el `IsEven` de 23.1, `theorem ne3 : ¬ IsEven 3 := fun h => match h with | .step _ h' => nomatch h'` responde `[propext]`; lo mismo `fun h => nomatch h` para `¬ IsEven 1`. El `propext` lo introduce la compilación del `match` sobre índices con literales numéricos, igual en modo término que con la táctica `cases`.
- Corrección: en la línea 124, «una prueba hecha solo con constructores, `fun`, aplicaciones y `rfl`», o añadir «(con la salvedad del capítulo 23: un `match` sobre índices numéricos puede traer `propext`)». En la tabla, fila de `cases`: «`cases`, `match`».

**T2. `by_cases` no recurre a `Classical.em` sino a `Classical.propDecidable` — leve — comprobado con Lean**

- Línea 377: «Si no la hay, recurre a `Classical.em p`». Línea 439: «`by_cases` recurre a los axiomas». Línea 759: «usa la instancia de `Decidable p` si la hay, y `Classical.em` si no».
- Problema: `set_option pp.explicit true in #print dne_cl` da `fun p h => @dite p p (Classical.propDecidable p) (fun hp => hp) fun hp => @absurd (Not p) p hp h`. `by_cases` construye siempre un `if h : p then … else …`, y cuando no hay instancia usa `Classical.propDecidable p`, que a su vez depende de `Classical.em` y de `Classical.choice`. La dependencia de axiomas es la que dice el texto; el mecanismo, no. Importa porque 25.6 presenta `propDecidable` justo después como cosa aparte, y es exactamente lo que `by_cases` ha estado usando.
- Corrección: en 377, «Si no la hay, usa la instancia clásica `Classical.propDecidable p` (sección 25.6), construida con `Classical.em`»; o dejar la frase y añadir en 25.6, tras presentar `propDecidable`: «Es lo que `by_cases` usa por dentro cuando no encuentra otra instancia; `#print dne_cl` lo muestra».

**T3. «son dos tipos distintos» — leve — comprobado con Lean**

- Línea 134: «Sin axiomas, lo segundo es mucho más fuerte que lo primero: `p ∧ q` y `q ∧ p` son equivalentes y son dos tipos distintos.»
- Problema: «distintos» se lee como `≠`, y eso no es demostrable sin axiomas y es refutable con `propext` (se comprobó `(p ∧ q) ≠ (q ∧ p) → False`). Lo cierto es que no son iguales *por definición* y que sin `propext` no se puede demostrar que sean iguales.
- Corrección: «son equivalentes, pero no son iguales por definición, y sin axiomas no hay manera de demostrar que sean iguales».

**T4. «aparecen siempre juntos» — leve — comprobado con Lean**

- Línea 326: «Los tres axiomas aparecen siempre juntos tras un argumento clásico porque el tercero excluido los necesita a los tres».
- Problema: treinta líneas antes (294), `root_spec` responde `[Classical.choice]` solo, y `#print axioms Classical.choose` también. La línea 572 lo dice bien («Casi siempre viene con los otros dos»). El contraste es instructivo y el texto no lo comenta: elegir no trae los otros dos; el tercero excluido, sí.
- Corrección: «aparecen juntos tras cualquier uso del tercero excluido», y una frase en 25.4 que señale que `root_spec` solo lista `Classical.choice`, porque elige y no usa `Classical.em`.

**T5. Las primitivas de los cocientes son cuatro, no tres — leve — comprobado con Lean**

- Línea 218: «Estas tres piezas son primitivas del kernel, con su regla de cálculo, y no son axiomas. El axioma es la cuarta, `Quot.sound`».
- Problema: falta `Quot.ind` (`#print Quot.ind` da `Quotient primitive Quot.ind…`), el principio de inducción del cociente. Son cuatro primitivas y un axioma.
- Corrección: «Estas tres piezas, y una cuarta que no usaremos (`Quot.ind`, el principio de inducción), son primitivas del kernel… El axioma es `Quot.sound`».

**T6. `native_decide` y la base de confianza de 24.7 — leve — comprobado en 24.7**

- Línea 598: «Aceptarlo es añadir el compilador a la base de confianza de la sección 24.7.»
- Problema: la lista de 24.7 ya incluye el compilador (punto 3, «El compilador y el entorno de ejecución»), como aquello en lo que se confía para *ejecutar*. Lo nuevo de `native_decide` es que el compilador pasa a respaldar la *verdad del teorema*, que hasta ahora dependía solo del kernel y de los axiomas.
- Corrección: «Aceptarlo es hacer que la verdad del teorema dependa también del compilador, que en la sección 24.7 solo contaba para el programa ejecutado.» (La descripción del axioma es correcta: `#print pow_native._native.native_decide.ax_1_1` da `decide (2 ^ 10 = 1024) = true`.)

**T7. Texto del aviso de `sorry` — leve — comprobado con Lean**

- Línea 585: «El aviso `declaration uses 'sorry'` solo aparece al compilar `hole`».
- Problema: en v4.36.0 el aviso es ``declaration uses `sorry` `` (acento grave), como citan los capítulos 7 y 14 y la cabecera de `Cap25_Ejercicios.lean`. Las comillas simples son del formato de versiones antiguas.
- Corrección: citarlo como en 19.9, `declaration uses sorry`, o con el formato real.

**T8. «cada `#print axioms` ha devuelto una lista…» — leve — comprobado en los capítulos 22–24**

- Línea 35: «en los tres últimos capítulos, cada `#print axioms` ha devuelto una lista con nombres que no hemos explicado».
- Problema: varios devolvieron «does not depend on any axioms» (`zero_add` y `Lst.reverse_reverse` en 22, `isEven_four`, `IsEven.add` y `Le.trans` en 23, `Sorting.insert_perm` en 24).
- Corrección: «casi cada `#print axioms`» o «muchos `#print axioms` han devuelto…».

**T9. «toda constante ha tenido un término detrás» y «tres axiomas» — leve — comprobado con Lean**

- Línea 70: «Hasta ahora, toda constante de Lean ha tenido un término detrás: una definición, o una prueba.» Línea 86: «lista las constantes sin término que encuentra». Líneas 105 y 126: «declara tres axiomas» y «Hay una cuarta constante sin término, `sorryAx`».
- Problema: (a) los tipos inductivos, sus constructores y recursores y las primitivas `Quot` tampoco tienen término, y `#print axioms` no los lista; el propio capítulo lo aclara en la línea 124, pero cincuenta líneas después. (b) Literalmente, la biblioteca declara más axiomas: `#print lcProof` da `unsafe axiom lcProof : ∀ {α : Prop}, α`, y hay otros (`lcUnreachable`, `lcAny`…), internos del compilador. No afectan a nada: el kernel rechaza todo teorema que los use (comprobado: `(kernel) invalid declaration, it uses unsafe declaration 'lcProof'`). La afirmación del capítulo es correcta para los axiomas utilizables en pruebas.
- Corrección: en la línea 70, «toda constante que hemos *declarado* con `def` o `theorem`»; en la 86, «lista los axiomas que encuentra». Para (b) basta, si se quiere, una nota: «(hay además algunos axiomas internos del compilador, marcados `unsafe`, que el kernel no deja usar en una prueba)».

Comprobado y sin objeción: todas las listas de axiomas del capítulo y de las soluciones; `Classical.byContradiction`, `Classical.not_forall` y `Classical.propDecidable` dependen de los tres; `Decidable.em`, `Nat.zero_add`, `Nat.two_mul`, `Nat.lt_succ_of_le`, ninguno; `Classical.choose` y `choose_spec`, solo `Classical.choice`; `funext`, solo `Quot.sound`, con la prueba que describe el recuadro «Para profundizar» (relación punto a punto, `Quot.sound`, `liftOn`); `Classical.em` de la biblioteca es la prueba de Diaconescu que adapta `em_diaconescu`; `Classical.propDecidable` es `Classical.choice` aplicado a una prueba de `Nonempty` por casos sobre `em`; `Nat.lt n m` es `Nat.le (n + 1) m`; `sorryAx` se declara con `axiom`; `omega` cierra la meta de `half` sin el paso clásico («innecesariamente», como dice el texto). Referencias cruzadas verificadas abriendo el capítulo: 5.3, 5.4, 5.6, 12.8, 14.6, 14.8, 15.8, 17.2, 17.5, 17.6, 17.7, 18.6, 21.2, 21.7 (la cita literal está), 23.8, 24.7. No comprobables aquí: independencia del tercero excluido respecto de `propext` y `Quot.sound`, la necesidad de los tres ingredientes en Diaconescu (línea 317: se argumenta sobre esta prueba, no es un metateorema demostrado), y que Mathlib no añade axiomas.

## Código sospechoso

No hay código que no compile ni salidas que no coincidan: `lake lean Cap25.lean` y `lake lean Cap25_Soluciones.lean` dan exactamente lo que el texto imprime, y los ocho mensajes de error se reprodujeron en aislado con la misma posición. Dos observaciones sobre los ejercicios:

**C1. Dos ejercicios cuya solución ya está en el texto — leve**

- Ejercicio 25.1, `or_of_imp` (línea 683): mismo enunciado que `imp_or` (línea 368), demostrado en 25.5; solo cambia que se pide como término. Ejercicio 25.2, `contra_conv` (línea 693): mismo enunciado que `contrapositive_conv` (línea 344), y la solución (`F-soluciones-25.md`, líneas 43–47) es la prueba del capítulo letra por letra.
- Problema: en 25.2 el lector debe descubrir cuál de los cuatro enunciados no tiene prueba sin axiomas, y el capítulo ya lo ha dicho de ese mismo enunciado («este no se puede», línea 351).
- Corrección: sustituir `contra_conv` por otro enunciado clásico no visto, por ejemplo `(¬p → p) → p` o `¬(p → q) → p`; en 25.1, cambiar `or_of_imp` por `(¬p → q) → p ∨ q`, o decir que es `imp_or` rehecho como término.

**C2. `t_hand` no aparece en el enunciado del ejercicio 25.7 — leve**

- Línea 732: «escribe una prueba de `t_grind` que no dependa de ningún axioma». La plantilla `Cap25_Ejercicios.lean` trae `theorem t_hand … := sorry` y la solución usa ese nombre.
- Corrección: «escribe una prueba del enunciado de `t_grind`, con el nombre `t_hand`, que no dependa de ningún axioma».

## Otros

- Línea 416: «Es un programa, y al evaluarlo dice de qué lado está la disyunción.» `zero_or_not_dec` es un teorema: no se puede pasar a `#eval`, y `#reduce zero_or_not_dec 3` devuelve `zero_or_not_dec 3` sin desplegar (comprobado). La idea es correcta; convendría «contiene un procedimiento (`Nat.decEq`) que, para un `n` concreto, calcula de qué lado está» para que nadie intente evaluarlo. Leve.
- Línea 220: «la relación `Perm` del capítulo 24». La de Mathlib es `List.Perm` (registro, 26.3); la del capítulo 24 es la definición propia del libro. Bastaría «una relación como la `Perm` del capítulo 24». Leve.
- Línea 309: «`U True` y `V False` valen por `rfl`». Con más precisión, por su primer disyunto (`Or.inl rfl`), como hace el código. Leve.
- Línea 286: «una lista de sugerencias». Lo que sigue al `motive` en el mensaje real es la lista «the dependent pattern matcher can solve the following kinds of equations», que no son sugerencias (y 17.5 no usa esa palabra). Mejor «y una lista de los casos que el `match` sabe resolver». Leve.
- `Cap25.lean` contiene un sexto «ERROR ESPERADO» (`def root` sin `noncomputable`, con el mensaje `depends on 'Classical.choose'`) que el texto no muestra. No es un defecto; sería un buen apoyo para la línea 297, que dice que la palabra «es obligatoria» sin enseñar qué pasa si falta.
- El resumen (línea 759) repite la imprecisión de T2.
