Archivo de trabajo; no forma parte del libro.

# Revisión del capítulo 14 (`14-conectivas-en-lean.md`, `F-soluciones-14.md`)

Revisión independiente. Toolchain `leanprover/lean4:v4.36.0`. Comprobaciones hechas en `codigo/RevTmp14.lean` (borrado al terminar) con `lake lean`. Los números de línea son los de `14-conectivas-en-lean.md` salvo que se diga otra cosa.

Resumen: 3 hallazgos de exposición (1 media, 2 leves), 4 de afirmaciones técnicas (todas leves), ninguno de código. El código está muy cuidado: todo lo que se muestra compila o falla exactamente como se dice.

## Regla de exposición

### E1. «Núcleo» usado como «biblioteca», cuando el libro lo definió como el kernel — media

- **Dónde:** encabezados «### En el núcleo» en las líneas 205, 316, 420, 624, 721 y 833; «### El `absurd` del núcleo», línea 577; también la fila del registro «`absurd` del núcleo» (14.6).
- **Cita:** «### En el núcleo» (seguido de `#check And.symm`, `Or.symm`, `mt`, `and_imp`…).
- **Problema:** la sección 4.7 definió *núcleo* como «un programa pequeño […] que hace una sola cosa: verificar que un término tiene el tipo que se dice» (registro, fila «núcleo (kernel) (mínimo)», 4.7; glosario A: «kernel, núcleo: el programa pequeño que comprueba…»). En el capítulo 14 la palabra pasa a significar, sin aviso, «la biblioteca que trae Lean»: `And.symm` o `mt` no están en el kernel. El propio texto alterna los dos nombres para lo mismo (línea 577 «El `absurd` del núcleo», línea 589 «El `absurd` de la biblioteca»). Quien venga de 4.7 leerá que `And.symm` forma parte del comprobador. La aclaración existe, pero llega un capítulo tarde: la sección 15.8 (línea 587 de `15-universos.md`) dice «En este libro "núcleo" nombra también la biblioteca que viene con Lean, así que a este componente lo llamaremos […] kernel».
- **Corrección propuesta:** añadir bajo el primer «### En el núcleo» (línea 205) una frase como esta: «En este libro, "el núcleo" es también la biblioteca que viene con la toolchain, sin Mathlib. No hay que confundirlo con el programa comprobador de la sección 4.7, al que el capítulo 15 llamará por su nombre inglés, *kernel*». Otra opción: titular las secciones «En la biblioteca» y llamar a la de la línea 577 «El `absurd` de la biblioteca», como ya hace la línea 589.
- **Comprobado:** contra el registro (4.7), el glosario y `15-universos.md`; no requiere ejecución.

### E2. Mensaje de error con universos sin comentar — leve

- **Dónde:** líneas 305–312 (advertencia «dos errores frecuentes con `∧`»).
- **Cita:** «of sort `Type (max ?u.7 ?u.6)` but is expected to have type / B ∧ A / of sort `Prop`».
- **Problema:** el mensaje es exacto (comprobado), pero trae tres cosas del capítulo 15 que el texto no menciona: la palabra *sort*, `max` y las metavariables de universo `?u.7`. El registro solo da `?m.2` (10.2) y «`Type u_1`: léelo como `Type`» (10.2). El lector tiene que adivinar que «of sort» es la clave del mensaje.
- **Corrección propuesta:** después de «Da dos mensajes, y el primero es este:», añadir: «Las líneas "of sort" dicen en qué familia vive cada tipo: el par, en un `Type` (los detalles de `max ?u…` son del capítulo 15); lo esperado, en `Prop`».
- **Comprobado por ejecución:** sí (`example (A B : Prop) (a : A) (b : B) : B ∧ A := (b, a)`; el texto reproduce bien el primer mensaje, incluida la posición 1:48, y efectivamente hay un segundo mensaje, en 1:52).

### E3. Se cita como sabido un «Para profundizar» que el registro excluye — leve

- **Dónde:** línea 524, última fila de la tabla «Sin trampas».
- **Cita:** «autoaplicación con un tipo recursivo (`SelfFn`) | rechazada al declarar el tipo (sección 8.5, «Para profundizar»)».
- **Problema:** el registro marca esa fila de 8.5 («tipos recursivos rechazados (solo «Para profundizar»)») con «No puede darse por sabido». La tabla apoya en ella la única defensa de Lean contra la trampa de `SelfFn`.
- **Corrección propuesta:** que la celda sea autosuficiente: «rechazada al declarar el tipo: Lean no admite un tipo que aparezca a la izquierda de una flecha en los argumentos de su propio constructor (mensaje `non positive occurrence`; sección 8.5, «Para profundizar»)».
- **Comprobado:** contra el registro (fila de 8.5).

### Lo que se comprobó sin encontrar problemas

- Construcciones de capítulos posteriores: no aparecen `by`, tácticas, `rfl`, `=`, `≠`, `∃`, `Exists`, `Sigma`, `Decidable`, `Classical` (salvo `Classical.em`, anunciado y no usado), `▸` ni `fun.`. Lo comprobé con grep sobre todo el capítulo.
- Las menciones anticipadas están declaradas y son aceptables:
  - `∀ {A B : Prop},` en las respuestas de Lean (línea 113: «nosotros no lo escribiremos»; capítulo 16);
  - `.{u, v, w}` y `Sort u` (línea 216, con lectura de una frase; capítulo 15);
  - `Or.casesOn` y la restricción de eliminación (líneas 412–418, «Para profundizar»; capítulo 15);
  - la irrelevancia de las pruebas (línea 922; capítulo 15);
  - `Classical.em` (líneas 782–786; capítulo 25).
- `have` y `show` no aparecen antes de 14.10, salvo en los Objetivos. `⟨…⟩`, `.1` y `.2` sobre pruebas se usan en 14.1 antes de 14.3, apoyados en 8.1 y 10.2 y con aviso explícito («como veremos», «La sección 14.3 lo define»). `nomatch` viene de 8.7, y `match` con patrones `⟨a, b⟩`, de 8.4.
- Todas las filas que el registro asigna a 14.1–14.10 y a los ejercicios están explicadas en la sección indicada. Una excepción menor, que no es un defecto del capítulo sino del registro: la fila 14.8 dice «consulta: cap. 21»; véase T1.

## Afirmaciones técnicas dudosas

### T1. `#print axioms` no se enseña en el capítulo 21, sino en la sección 19.9 — leve

- **Dónde:** líneas 773 y 831; también la fila del registro de 14.8, «(consulta: cap. 21)».
- **Citas:** «El capítulo 21 enseña a hacer esa consulta.» (773). «Cuando las pruebas las construyan herramientas automáticas, habrá que preguntárselo a Lean, y el capítulo 21 enseña cómo.» (831).
- **Problema:** `#print axioms` se presenta en 19.9: registro, fila «`sorry` (táctica); `sorryAx`; `#print axioms` (mínimo) | 19.9»; `19-tacticas-basicas.md`, líneas 1083–1092. La sección 21.7 empieza con «La sección 19.9 presentó `#print axioms` para seguir el rastro de `sorry`». La línea 773 habla justamente del rastro de `sorry`, que es lo que enseña 19.9.
- **Corrección propuesta:**
  - línea 773: «La sección 19.9 enseña a hacer esa consulta.»;
  - línea 831: «…habrá que preguntárselo a Lean, con la orden que presenta la sección 19.9 y que el capítulo 21 aplica a las tácticas automáticas.»;
  - en el registro, cambiar «(consulta: cap. 21)» por «(consulta: 19.9)».
- **Comprobado:** contra el registro y los capítulos 19 y 21. Por ejecución comprobé además que la afirmación de fondo de la línea 831 es cierta. `#print axioms` da «does not depend on any axioms» para los 22 teoremas de `Cap14.lean` y para los 34 de `Cap14_Soluciones.lean`. `Classical.em` depende de `[propext, Classical.choice, Quot.sound]`.

### T2. El diccionario de reglas omite (→I) y (Hip) — leve

- **Dónde:** línea 48 y línea 1160 (Resumen).
- **Cita:** «cada regla del capítulo 2 es un constructor, una proyección, un `match` o una aplicación que ya sabes escribir» (48). «Cada regla del capítulo 2 es un constructor, una proyección, un `match` o una aplicación.» (1160).
- **Problema:** de las once reglas de la sección 2.5, (→I) es `fun` (lo dicen las líneas 178–185 y la tabla de 14.10), no ninguna de las cuatro cosas citadas. Y (Hip) es escribir el nombre de una variable, que el capítulo nunca dice explícitamente. La línea 831 lo hace bien: «constructores, proyecciones, `match`, `fun` y aplicaciones, que son las once reglas». Lo comprobé regla a regla:
  - (→I) `fun`; (→E) aplicación;
  - (∧I) `And.intro`/`⟨⟩`; (∧E₁) y (∧E₂) `.left`/`.right`;
  - (∨I₁) y (∨I₂) `Or.inl`/`Or.inr`; (∨E) `match`/`Or.elim`;
  - (⊤I) `True.intro`; (⊥E) `False.elim`/`nomatch`;
  - (Hip): no se menciona.
- **Corrección propuesta:** en las dos líneas, «cada regla del capítulo 2 es un nombre de hipótesis, un `fun`, un constructor, una proyección, un `match` o una aplicación». En 14.1, junto a la caja «una cabecera es un juicio» (línea 145), añadir una frase: «Usar una hipótesis, la regla (Hip), es escribir su nombre».
- **Comprobado:** contra la sección 2.5 (las once reglas, reunidas) y la tabla de 14.10.

### T3. «Los axiomas son las versiones oficiales de los oráculos» — leve

- **Dónde:** línea 786.
- **Cita:** «descansa sobre axiomas, que son las versiones oficiales de los oráculos del capítulo 5».
- **Problema:** `#print axioms Classical.em` da `[propext, Classical.choice, Quot.sound]`. Solo `Classical.choice` hace el papel de un oráculo del capítulo 5. `propext` y `Quot.sound` no son principios clásicos: el registro de 25.3 dice que `funext` se obtiene de `Quot.sound`, y `simp` usa `propext` en pruebas constructivas, según 21.7. Lo que da el tercero excluido es el teorema de Diaconescu (25.4), que combina los tres. Tal como está escrita, la frase hace creer al lector que cualquier axioma que vea en `#print axioms` es un oráculo clásico. Eso choca con el capítulo 21, donde `simp` u `omega` introducen `propext` y `Quot.sound`.
- **Corrección propuesta:** «Su demostración no es un término hecho con las construcciones de este capítulo: descansa sobre axiomas, uno de los cuales, `Classical.choice`, es la versión oficial de un oráculo como los del capítulo 5. El capítulo 25 los presenta».
- **Comprobado por ejecución:** sí (`#print axioms Classical.em`).

### T4. La tabla «Trampa de la sección 4.6 → En Lean» no recorre el catálogo de 4.6, y dos celdas chocan con lo ya enseñado — leve

- **Dónde:** líneas 513–524.
- **Citas:** «El resto del catálogo, fila por fila»; «análisis por casos incompleto | rechazado: `Missing cases`»; «excepciones (`raise`, `throw`) | no existen: una función devuelve siempre un valor de su tipo»; «conversión forzada (`cast`, `as`) | no existe».
- **Problema:**
  1. El catálogo de 4.6 (`04-la-correspondencia.md`, líneas 720–727 y 789–797) no tiene una fila «análisis por casos incompleto». Eso viene de 4.5, donde mypy y tsc sí lo detectaban, así que no era una trampa. En cambio, falta la última fuente de falsedades de 4.6, los errores del propio verificador (mypy 2.3.1 con una `lambda`), que es justo la que Lean contesta con el kernel pequeño de 4.7.
  2. «excepciones: no existen» choca con lo que el lector ya sabe: `throw` en `Except` e `IO` (12.5) y el pánico de `a[i]!` (10.5).
  3. «`cast`: no existe» es literalmente falso. `#check cast` da `cast.{u} {α β : Sort u} (h : α = β) (a : α) : β`, aunque pide una prueba.

  Ninguna de estas tres cosas permite demostrar `False`. Lo comprobé: `def p : False := panic! "x"` falla con `failed to synthesize instance of type class Inhabited False`.
- **Corrección propuesta:**
  - excepciones: «no hay excepciones que escapen al tipo: `throw` (sección 12.5) solo construye un valor de `Except` o una acción `IO`, y el pánico de `a[i]!` (sección 10.5) devuelve un valor de relleno, que exige `Inhabited`. `False` no lo tiene»;
  - conversión forzada: «no hay conversión sin justificación»;
  - la fila «análisis por casos incompleto» se puede quitar o anotar como «(sección 4.5)»;
  - añadir la fila «errores del verificador (mypy con una `lambda`) | lo que se cree es solo el núcleo pequeño de la sección 4.7». Ojo con la palabra «núcleo»: véase E1.
- **Comprobado:** contra `04-la-correspondencia.md` y el registro (10.5, 12.5), y por ejecución (`#check cast`, `panic!` sobre `False`).

### Lo que se comprobó sin encontrar problemas

- **Declaraciones** (todas con `#print` en v4.36.0): `And` e `Iff` son `structure … : Prop`; `Or : Prop → Prop → Prop`, `True` y `False` son `inductive` en `Prop`; `Not` es `@[implicit_reducible] def Not : Prop → Prop := fun a => a → False`. Las salidas del texto son literales.
- **Eliminación grande:**
  - Recursores: `Or.rec` tiene `motive : a ∨ b → Prop`, y `And.rec`, `Iff.rec`, `True.rec` y `False.rec` tienen `motive : … → Sort u_1`.
  - El texto solo restringe `Or` (líneas 412–418) y da `False.elim` a `Sort u` (línea 465), así que no afirma nada falso sobre `False` ni `And`.
  - Comprobé que un `match` sobre `A ∧ B` y un `nomatch` sobre `False` sí producen un `Nat`.
- **Irrelevancia de las pruebas:** no se afirma en el capítulo, solo se remite al 15. `example : CH.swap ⟨x, y⟩ = (⟨y, x⟩ : B ∧ A) := rfl` compila, lo que es coherente con la remisión de la línea 922.
- **`theorem` frente a `def`:** «Lean no sustituye un teorema por su prueba» se confirma incluso con `#reduce (proofs := true) (transparency := .all) CH.swap ⟨x, y⟩`, que devuelve `CH.swap ⟨x, y⟩`. «`#reduce` no simplifica las proyecciones de una prueba» también es cierto en el nivel superior: `#reduce (proofs := true) (⟨x, y⟩ : A ∧ B).2` da `⟨x, y⟩.right`.
- **`partial def`:** `partial def bad3 (n : Nat) : False := bad3 n` se rechaza con «could not prove that the type … is nonempty». Una nota: `unsafe def bad4 : False := bad4` se acepta, pero un `theorem` que lo use da `(kernel) invalid declaration, it uses unsafe declaration`. La frase «no sobrevive ninguna [trampa] que no deje rastro» se sostiene.
- **Precedencias de la tabla de 14.7:** comprobadas con `rfl` sobre `¬A ∧ B`, `A ∧ B ∨ C`, `A ∨ B → C` y `A → B ↔ C`.
- **Correspondencia con los capítulos 2 a 5**, comprobada abriendo cada referencia:
  - `swap` en cinco líneas (2.6); el rodeo de nueve líneas que pasa a seis (2.7); la no derivabilidad de $p \lor \lnot p$ en 2.7; no contradicción (2.5); `or_idem` (2.4); `curry_iff` con un (∧I) final (2.6);
  - los términos de `curry` y `uncurry` (3.5), `case_of` (3.5);
  - la fila 9 de la tabla de 4.2; la tabla de siete líneas del silogismo disyuntivo y el mensaje de mypy (4.5);
  - «dos grandes familias» y «comprobar una demostración es comprobar un tipo» (4.7); la vista previa (4.8);
  - la tabla de siete líneas de `dne_from_em` (5.4); los ejercicios 5.3–5.6; la solución 5.4 sobre (⊥E);
  - «exactamente así» (8.7);
  - `CurryHoward.swap` y `curry`, `#check @CurryHoward.swap` y «que los tipos sean proposiciones de verdad» (10.7); `swapArgs` y `constant` (ejercicio 10.1).

## Código sospechoso

No hay hallazgos. Lo comprobado:

- `lake lean` de `Cap14.lean`, `Cap14_Ejercicios.lean` y `Cap14_Soluciones.lean`. Ningún error. Todas las salidas de `#check`, `#print` y `#reduce` coinciden con las del texto. Las plantillas dan los 31 avisos `declaration uses sorry` esperados.
- `revision/comprobar-bloques.py` sobre el capítulo frente a `Cap14.lean` y `Cap14_Ejercicios.lean`: 84 bloques `lean` y `text`, 12 sin encontrar, y los 12 son bloques `text` de mensajes, que en `Cap14.lean` están comentados con sangría distinta. Sobre las soluciones: 11 de 11.
- Los 13 mensajes de error y aviso del texto, reproducidos uno por uno en un archivo nuevo, con posición incluida:
  - `type of theorem `five``, el aviso `Definition `swap` is a proposition` (le sigue una nota sobre `linter.defProp`; el texto dice con razón «empieza así»);
  - `Application type mismatch` 2:12, `Type mismatch` 1:48 con el par;
  - `Missing cases` 3:4, `Type mismatch` 1:40, `has more than one constructor`, `Or.casesOn can only eliminate into Prop`;
  - `` `absurd` has already been declared `` 1:8, `fail to show termination` 1:8, `Function expected` 1:50, el error de `excluded_middle` en 6:26 con el archivo que describe la línea 756, y `declaration uses sorry` 1:8.
- Enunciados de los ejercicios: idénticos en el capítulo, en la plantilla y en las soluciones (comparados por script).
- Demostrabilidad sin axiomas clásicos: los 30 enunciados demostrables, incluidos los de 14.8 con el oráculo como hipótesis, tienen `#print axioms` vacío. Para `q2` y `q4`, comprobé por ejecución las reducciones que da la solución: de una prueba general de `q2` sale `A ∨ ¬A` (`CH.or_swap (q2 id)`), y de una de `q4`, `¬¬A → A`. Las afirmaciones de las soluciones sobre `and_or_left`, `not_or`, `Iff.refl`/`symm`/`trans` y sobre que `fun p => p` no sirve en `iff_as_and` también se comprobaron.

## Otros

- **Citas inexactas** (leve, sin ejecución):
  - línea 203: «aplicar un lema a un caso concreto es llamar a una función». La sección 4.3 dice «Aplicar un resultado general a un caso concreto es llamar a una función»;
  - línea 844: «El tercer lema de la correspondencia». La sección 4.1 habla de «tres consignas»;
  - línea 595: «La sección 4.5 cerró con $A \lor B \to \lnot A \to B$». En realidad 4.5 cierra con el intento fallido de `excluded_middle`; mejor «La sección 4.5 reunió todas las piezas en…».
- **Línea 1052** (ejercicio 14.4): «Las leyes de De Morgan que sí son demostrables (ejercicio 4.4)». El ejercicio 4.4 solo trata la primera; la segunda, `de_morgan_weak`, no viene de ahí.
- **Línea 1110** (ejercicio 14.8): «Completa el cuadro de equivalencias de la sección 5.4 con las conversiones de los ejercicios 5.4, 5.5 y 5.6». `de_morgan_classical` e `implies_to_or` (5.5) no son conversiones entre principios clásicos. Además, `dne_from_contrapositive_converse` (5.6.2) no está, aunque es lo que cierra el cuadro.
- **Línea 1013** (ejercicio 14.1): «da las dos». La plantilla solo tiene un hueco para `and_to_or`; convendría decir «la segunda, como `example`».
