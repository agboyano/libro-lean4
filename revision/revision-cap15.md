Archivo de trabajo; no forma parte del libro.

# Revisión del capítulo 15 — Universos: `Prop`, `Type` y `Sort`

Archivos revisados: `15-universos.md`, `F-soluciones-15.md`, `codigo/Cap15.lean`, `codigo/Cap15_Ejercicios.lean`, `codigo/Cap15_Soluciones.lean`. Toolchain: `leanprover/lean4:v4.36.0` (`lake lean` desde `codigo/`; las pruebas sueltas se hicieron en `codigo/RevTmp15.lean`, ya borrado). Los números de línea son de `15-universos.md` salvo que se diga otra cosa.

Resumen: 5 hallazgos técnicos (1 media, 4 leves), 2 de regla de exposición (1 media, 1 leve), ninguno de código, y unas notas en «Otros». El capítulo es sólido: las reglas de universos (`Sort`/`Type`, `max`, `imax` en los cuatro casos, ausencia de cumulatividad) están bien enunciadas, y todas las salidas y los mensajes de error impresos coinciden con lo que da Lean 4.36.0.

## Afirmaciones técnicas dudosas

### T1. «El tercero excluido no tiene prueba» en `Prop` (media)

- **Línea 534**, tabla `Bool`/`Prop`: «| Tercero excluido | se comprueba caso a caso | no tiene prueba (sección 14.8) |».
- **Problema.** Dicho así es falso en Lean, y lo desmiente el propio capítulo: 80 líneas antes (línea 452) se usa `Classical.em True` como prueba de `True ∨ ¬True`. La sección 14.8 no dice que no tenga prueba: dice que el intento con las reglas de introducción y eliminación fracasa y que `Classical.em : ∀ (p : Prop), p ∨ ¬p` existe y descansa sobre axiomas (14-conectivas-en-lean.md, líneas 782–786).
- **Corrección propuesta.** «no tiene prueba sin axiomas (sección 14.8)», o «no se demuestra con las reglas del capítulo 14; la biblioteca lo obtiene de axiomas (sección 14.8)».
- **Comprobación.** Por ejecución (`#check @Classical.em` → `Classical.em : ∀ (p : Prop), p ∨ ¬p`) y abriendo la sección 14.8.

### T2. Las líneas `of sort` no salen «en todos los errores de universos» (leve)

- **Línea 108**: «Las líneas `of sort` añaden el piso siguiente […]. Las verás en todos los errores de universos.»
- **Problema.** El siguiente error de universos del propio capítulo (línea 157, `Invalid universe level for field`) no las tiene, ni el de `TypeTree` de la solución 15.3 (`Invalid universe level in constructor`). Salen en los `Type mismatch` y `Application type mismatch` cuando lo esperado y lo recibido viven en universos distintos.
- **Corrección propuesta.** «Las verás en los errores `Type mismatch` cuando los dos tipos viven en universos distintos.»
- **Comprobación.** Por ejecución de los cuatro mensajes (`example : Type := Type`, `structure Catalog : Type`, `inductive TypeTree : Type`, `idType ((α : Type) → α → α) idType`).

### T3. La regla de universos de los tipos inductivos se enuncia sin su excepción para `Prop` (leve)

- **Línea 232**: «un tipo compuesto vive en el menor universo que da cabida a sus componentes»; **línea 253**: «La regla del máximo, sin embargo, tiene una excepción, y la excepción es `Prop`»; **línea 779** (resumen), la misma regla.
- **Problema.** La sección 15.5 solo desarrolla la excepción para los tipos función (`imax`). Para los tipos inductivos la excepción también existe y no se menciona: un `inductive … : Prop` puede tener constructores con argumentos de cualquier universo. Lean acepta `inductive HasNat : Prop where | mk (n : Nat) (t : Type 5)` y responde `HasNat : Prop`. Es justo lo que necesita `Exists`, y la sección 17.4 se limita a afirmar que «el existencial vive en `Prop`, sea cual sea el universo de `α`» sin explicar por qué no lo impide la regla de 15.3; el lector que aplique esa regla concluirá que `∃` no puede estar en `Prop`. (Con `structure … : Prop` y un campo dato Lean protesta, pero por otra razón: «failed to generate projection `SP.n` for the 'Prop'-valued type `SP`, field must be a proof»; así que la frase de la línea 165 sobre estructuras es correcta.) Un matiz menor en la misma regla: lo que cuenta son los argumentos de los constructores, no los parámetros; `structure Phantom (α : Type u) where n : Nat` da `Phantom.{u} (α : Type u) : Type`.
- **Corrección propuesta.** Añadir al final de «La regla exacta» (tras la línea 421): «La excepción alcanza también a los tipos inductivos: uno declarado en `Prop` puede guardar en sus constructores datos de cualquier universo sin subir de piso. El capítulo 17 lo aprovechará para el cuantificador existencial; el precio es la restricción de eliminación de la sección 15.6.» Opcionalmente, en la línea 232, «sus componentes» → «lo que guardan sus constructores».
- **Comprobación.** Por ejecución (`HasNat`, `SP`, `Phantom`) y leyendo 17.4 (líneas 560–585 de 17-pares-dependientes.md).

### T4. El `_` de `#eval certified` no es una observación del valor compilado (leve)

- **Línea 458**: «`#eval` compila la expresión y la ejecuta (sección 14.9), y al mostrar el resultado no tiene nada que poner en el campo `ok`: en el valor compilado, ese campo no existe.»
- **Problema.** La conclusión (el campo se borra) es cierta, pero el experimento no la muestra. El `_` lo escribe la instancia `Repr` que `#eval` deriva para `Checked` (el lector lo sabe desde 11.4, registro: «si tampoco, intenta derivar `Repr`»), y esa instancia pone `_` en todo campo cuyo tipo es una proposición, mirando el tipo, no el valor en ejecución. Con `deriving Repr`, `#eval repr c2` (una cadena, sin ningún campo `ok` de por medio) también da `{ value := 5, ok := _ }`; con una instancia `Repr (Checked P)` escrita a mano, el mismo `#eval certified` imprime `custom 5`. El experimento que sí prueba el borrado es el del párrafo siguiente (la prueba es `Classical.em True`, sin código, y el programa corre).
- **Corrección propuesta.** «Al mostrar el resultado, Lean pone `_` en el campo `ok`: de una prueba no hay nada que enseñar. Que en el valor compilado ese campo ni siquiera existe lo muestra lo siguiente.»
- **Comprobación.** Por ejecución (instancia manual → `custom 5`; `deriving Repr` y `#eval repr c2` → `{ value := 5, ok := _ }`).

### T5. Solución 15.2: «Lean escribe los argumentos de `max` en el orden en que los encuentra» (leve)

- **`F-soluciones-15.md`, línea 35**: «Lean escribe los argumentos de `max` en el orden en que los encuentra: `max v u` es lo mismo que `max u v`.»
- **Problema.** La segunda mitad es cierta; la explicación no. En `Option (α × β)` Lean encuentra primero `α` (nivel `u`) y escribe `max v u`, mientras que `α × β` a secas da `max u v`; `Option (β × α)` da `max u v`. Y `α → Type` da `max 1 u`. El orden sale de la normalización interna de niveles, no del orden de lectura.
- **Corrección propuesta.** «El orden en que Lean escribe los argumentos de `max` no significa nada: `max v u` es lo mismo que `max u v`.»
- **Comprobación.** Por ejecución (`#check α × β`, `β × α`, `Option (α × β)`, `Option (β × α)`, `α → Type`).

### Comprobado sin hallazgo

- `Sort u : Sort (u + 1)`, `Prop = Sort 0`, `Type u = Sort (u + 1)`; tabla de la línea 139.
- No cumulatividad: el texto dice expresamente que `Nat` no está en `Type 1` (línea 86, ejercicio 15.3.3 y su solución) y nada lo contradice; el mensaje impreso es el real.
- `imax` (línea 421): «0 cuando `v` es 0, y `max u v` en los demás casos» es la regla exacta, y «vale igual para las flechas con nombre» también. Probados los cuatro casos: dominio dato y codominio proposición (`α → P : Prop`, `Nat → False`), dominio proposición y codominio dato (`P → α : Type u`, `False → Nat : Type`), los dos proposiciones (`True → False : Prop`), los dos datos (`Type (max u v)`). La regla de impresión de la línea 423 (`∀` cuando el resultado es proposición y el argumento no; también `Nat → True` → `∀ (a : Nat), True`) coincide con Lean.
- Polimorfismo de universos: `idSort.{0/1/2}`, `#print idSort`, `Function.comp.{u, v, w}`, `False.elim.{u} {C : Sort u}`; `Type u_1` como nombre puesto por `#check` (cierto: `#check @id` da `Sort u_1` aunque `id` se declara con `u`); variable de universo sin declarar aceptada sin aviso (línea 214).
- Universo de `α → β`, `α × β`, `α ⊕ β`, `List α`, `Option α`, `Pair`, `Catalog`, `Tagged`, `TypeTree2`, `PairEnc`.
- Paradoja: el enunciado del teorema de Girard (línea 116), las fechas y nombres (Martin-Löf 1971, Girard 1972, Hurkens 1995), Russell marcado como analogía con su límite dicho, y «la respuesta completa es un teorema […] que este libro no demuestra» (línea 439): honesto. La intuición de la línea 441 es la del modelo de pruebas irrelevante (cada proposición, vacía o un punto), que es la imagen estándar de por qué un `Prop` impredicativo es consistente; está marcada como intuición.
- Irrelevancia definicional, los `rfl` de 15.4 y del ejercicio 15.4; restricción de eliminación y el argumento `true = false`; `fromFalse`/`fromAnd` como eliminación de singleton solo nombrada (17.6 la enuncia con las condiciones que aquí se adelantan).
- Kernel y elaborador; `pp.explicit`; el mensaje `(kernel) arg #1 of 'Bad.mk' has a non positive occurrence…` es el de 8.5 (línea 949 de 08-datos.md) y 8.5 da la misma razón (no terminación); la traducción de la recursión a recursores está en el capítulo 22 (línea 216 de 22-induccion.md).
- Referencias cruzadas abiertas: 4.6, 4.7 (las tres citas, incluida «se comprueban, y después se descartan»), 5.6, 5.7 (Coquand y Huet cierran la nota histórica), 7.4, 8.5, 10.1 (`identityOf` con tipo `(α : Type) → α → α`, e `identity` con `{α : Type}`), 10.2, 14.1, 14.2 (`Sort u` solo leído), 14.4, 14.5, 14.8, 14.9 (`#reduce` frente a `#eval`, que «compila y ejecuta»), 16.5, 17.6, 22, 25. Las imprecisas van en «Otros».

## Regla de exposición

### E1. Flechas con nombre sobre *valores* antes del capítulo 16, sin aviso (media)

- **Líneas 368–369**: «`#check (α : Type) → (x : α) → x = x`», «`#check (α : Type 7) → (x : α) → x = x`»; **ejercicio 15.5, líneas 697 y 699**: «`#check (n : Nat) → Type`», «`#check (f : Nat → Nat) → f = f`».
- **Problema.** Hasta aquí el lector solo conoce flechas con nombre cuyo argumento es un tipo o una proposición (registro, fila 10.1: «`(α : Type) → α → α` solo leído»; fila 15.5: «se teclea `(A : Prop) → …`»). En `(x : α) → x = x` el nombre es de un *valor* y el tipo del resultado depende de él: es la función dependiente de 16.2 (fila «tipo función dependiente (Π), `(x : α) → β x`»). El propio capítulo lo reconoce más abajo (línea 579: «Las has usado desde el capítulo 10 con tipos como argumento; el capítulo 16 las generaliza a argumentos que son valores»), de modo que las líneas 368–369 y el ejercicio se adelantan a lo que la 579 da por pendiente. La línea 356 avisa de que el `∀` se escribirá como flecha con nombre, pero no de este salto.
- **Corrección propuesta.** Una frase tras el bloque de la línea 370: «La segunda flecha da nombre a un valor, `x`, y no a un tipo, porque el resultado `x = x` lo menciona. Es la misma notación; el capítulo 16 la estudia, y aquí solo nos interesa en qué universo cae.» Con ese aviso quedan cubiertas las dos líneas del ejercicio 15.5. Alternativa sin adelanto: `(α : Type 7) → (A : Prop) → A → A`.
- **Comprobación.** Contra `REGISTRO.md` (filas 10.1, 15.5, 16.2) y 10-polimorfismo.md, línea 82.

### E2. `Classical.em` se usa, y la sección 14.8 había dicho «No lo usaremos» (leve)

- **Línea 452**: «`def certified : Checked (True ∨ ¬True) := ⟨5, Classical.em True⟩`».
- **Problema.** La sección 14.8 presenta `Classical.em` con su tipo y añade «No lo usaremos. […] Hasta entonces [capítulo 25], todo lo que demostremos será con las reglas de introducción y de eliminación»; el registro (fila 14.8) dice «no se usa». El uso es comprensible (el texto recuerda que descansa en axiomas, con referencia a 5.6 y 14.8, y es justo lo que el experimento necesita) y la fila 15.6 del registro lo recoge, pero el texto contradice la promesa sin decirlo.
- **Corrección propuesta.** Añadir en la línea 460: «Es la única vez que lo usaremos antes del capítulo 25, y lo hacemos precisamente porque no se puede ejecutar.»
- **Comprobación.** Contra el registro (filas 14.8 y 15.6) y el texto de 14.8.

### Menciones hacia adelante aceptables (avisadas en el texto)

- `=` y `rfl`, en versión mínima (línea 261): adelantados expresamente, con remisión a 16.5 y al capítulo 18; el uso posterior se limita a lo dicho en esa caja.
- `∀` en las respuestas de Lean (líneas 193, 353, 362…): cubierto por la fila 14.1 («solo leído») y recordado en la línea 356; el lector nunca lo teclea.
- `Decidable` (línea 566, ya nombrado en 11.4), eliminación de singleton (línea 508), «existe» y testigo (línea 510), tipos cociente (línea 581), tácticas (líneas 482 y 610; mínimo de 4.7): todos marcados como pendientes, con su capítulo.
- «recursor» aparece solo dentro del mensaje de Lean (línea 479); el texto lo parafrasea como «análisis por casos». Aceptable.
- `nomatch`, `trivial`, `Or.elim`, `Not`, `Function.comp`, `Option.getD`, `↔`, `fun ⟨a, b⟩`: todos con fila `escrito` anterior (8, 10.2, 14.2–14.10).

### Filas del registro atribuidas al capítulo

Las trece filas 15.1–15.8 están explicadas donde el registro dice, con el contenido que dice. Única discrepancia, del registro y no del capítulo: la fila de `universe u` (línea 307 de `REGISTRO.md`) dice «Sin declarar `u`, Lean la añade solo (aviso)», pero Lean 4.36.0 no da ningún aviso (comprobado con `def autoU {α : Type w} (x : α) : α := x`), y el capítulo (línea 214) no lo afirma. Conviene quitar «(aviso)» del registro.

## Código sospechoso

Sin hallazgos. Lo comprobado:

- `lake lean Cap15.lean`, `Cap15_Soluciones.lean` y `Cap15_Ejercicios.lean` compilan (el de ejercicios, solo con los avisos de `sorry` esperados), y cada comentario de salida coincide carácter a carácter con lo que imprime Lean 4.36.0.
- `revision/comprobar-bloques.py`: los 51 bloques `lean`/`text` del capítulo y los 21 de las soluciones aparecen en los archivos `.lean`.
- Los mensajes de error impresos (capítulo y soluciones) se reprodujeron en un archivo aparte: texto, línea y columna coinciden, incluidos `?m.11`, `?m.3`, las líneas `of sort`, el código `nested.lean.propRecLargeElim`, la línea final con `sorry` que se dice omitir, la sugerencia de diagnóstico omitida y la docena de líneas que siguen al error de `side`.
- Ejercicios: los recuentos de los enunciados son correctos (15.4: cinco de siete; 15.7: tres de cuatro), las soluciones responden a lo que se pide y no usan nada posterior al capítulo (modo término, `fun ⟨a, b⟩`, `Or.elim`, `False.elim`, `match` con `rfl`). `non_contradiction` y su prueba coinciden con F-soluciones-14.md, línea 23.

## Otros

- **Línea 259**, cita inexacta entre comillas: «aceptaba ambas «sin distinguirlas»». La solución 14.1 dice «acepta ambos sin distinguirlos» (`F-soluciones-14.md`, línea 34). Citar literal o quitar las comillas.
- **Línea 146**: «La tabla de tres pisos de la sección 14.1 era el arranque de esta: `5 : Nat : Type : Type 1`». La tabla de 14.1 usaba `(3, "tres") : Nat × String : Type` y no llegaba a `Type 1`. Mejor: «La tabla de tres pisos de la sección 14.1 era el arranque de esta; ahora tiene un piso más: `(3, "tres") : Nat × String : Type : Type 1`, y …».
- **Línea 482**: «La frase que importa es la última.» Viene justo después de decir que el mensaje sigue una docena de líneas, así que «la última» se puede leer como la última del mensaje completo (que habla del *dependent pattern matcher*). Mejor: «la segunda de las dos líneas citadas».
- **Línea 498**: «Lean admite también esta función:» y siguen dos (`fromFalse` y `fromAnd`). «estas dos funciones».
- **Línea 616**: «los axiomas que el teorema use, que se pueden listar (capítulo 21)». Según el registro, `#print axioms` se presenta en 19.9 (mínimo) y se completa en 25.8. La sección 14.8 ya remitía al capítulo 21 (líneas 773 y 831 de 14-conectivas-en-lean.md), así que el desajuste viene de allí; convendría «(capítulos 19 y 25)» en los dos sitios.
- **Línea 583**: «la variante de Lean se distingue, entre otras cosas, por la irrelevancia definicional y por los cocientes». Correcto, pero la diferencia más pertinente para este capítulo es que los universos de Coq/Rocq son cumulativos (allí un tipo de `Set` lo es también de `Type`) y los de Lean no; un lector que venga de textos de Coq lo agradecerá. Sugerencia: «…por la irrelevancia definicional, por los cocientes y porque sus universos no son cumulativos (sección 15.1)».
- **Línea 51**: «y así sin fin. No hay un último piso». Cierto en la teoría; en la práctica Lean 4.36.0 rechaza `#check Type 33` («Universe level offset `33` exceeds maximum offset `32`»), un límite del elaborador que se puede subir con `set_option maxUniverseOffset`. No es un defecto; cabría una nota de una línea para el lector curioso.
- **Línea 574**: «jerarquía numerable» no se glosa en el «frase por frase» que sigue. Bastaría «una jerarquía infinita de universos, uno por cada número natural».
