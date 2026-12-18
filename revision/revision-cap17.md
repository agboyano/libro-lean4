Archivo de trabajo; no forma parte del libro.

# Revisión del capítulo 17 (`17-pares-dependientes.md`, `F-soluciones-17.md`)

Revisión independiente. Comprobado con la toolchain `leanprover/lean4:v4.36.0` (`codigo/lean-toolchain`), con `lake lean` desde `codigo/` y un archivo temporal `RevTmp17.lean`, ya borrado. No se ha tocado ningún archivo del libro.

Resumen del trabajo de comprobación:

- `Cap17.lean`, `Cap17_Ejercicios.lean` y `Cap17_Soluciones.lean` compilan. Las plantillas dan solo los avisos de `sorry` esperados. `revision/comprobar-bloques.py` encuentra los 76 bloques del capítulo y los 20 de las soluciones en los archivos de código.
- Todos los mensajes de error que se citan se han reproducido uno a uno, incluidos línea y columna: `Vec` con 3/2 elementos, `Refined` con `4`, `⟨6, rfl⟩`, `h.1`, `MyExists`, `¬{ … }`, `witness` con `match`, `let`, `fun ⟨⟩` y `Exists.elim`, el subtipo `3`/`5`, `Boxed`, `pick`, `sub_of_exists`, `e3`, `fromTwo`, `fromTagged` y `pickY`. Todos coinciden con lo que imprime Lean 4.36.0, y la «docena de líneas» de detalles internos también es exacta.
- Salidas de `#print`: `Sigma`, `Subtype`, `Fin`, `Exists` y `Nonempty` coinciden. También el tipo de `Exists.casesOn` (`motive : Exists p → Prop`) y el de `Classical.ofNonempty` (`{α : Sort u_1} → [Nonempty α] → α`).
- Resultados de `#print axioms`. No dependen de ningún axioma: todas las soluciones (`Vec.ofList`, `twice_ex`, `first`, `Vec.head`, `Vec.last`, `ex_imp`, `ex_or`, `ex_curry`, `ex_const`, `nonempty_iff`, `e2`, `e4`, `not_all_not`, `all_to_ex`, `not_not_ex`, `not_all_ex_not`, `choice_sub` y `ex_fun`), `ex_and` y los teoremas de la biblioteca `not_exists`, `not_forall_of_exists_not` y `Exists.imp`. `Classical.not_forall` depende de `[propext, Classical.choice, Quot.sound]` y `Classical.ofNonempty`, de `[Classical.choice]`. Las afirmaciones «sin axiomas» (líneas 919 y 1153, y la línea 3 de las soluciones) y «descansa sobre los axiomas del capítulo 25» (línea 917) son, por tanto, correctas.
- Tabla de eliminación de singleton (17.6), comprobada en Lean. `True`, `Iff` y `Eq` (este con `match h with | rfl`) se eliminan hacia `Type`. `Or`, `Exists`, `Nonempty`, `Boxed`, `Two` y `Tagged` no.
- Referencias cruzadas abiertas y verificadas: 2.4, 4.2 (fila 12, BHK, «la conjunción es el caso particular»), 5, 7.7, 9.5, 10.2, 10.5, 11.4 (la cita de `Inhabited`, `firstOr`, `↑`, `OfNat`), 14.3, 14.6 (el `absurd` del núcleo), 14.7, 14.8, 14.10, 15.3, 15.4 (la cita de la promesa sobre `Checked`), 15.5 (incluida la frase nueva sobre los inductivos de `Prop` que guardan datos de cualquier universo), 15.6 (la cita «no hay dos caminos…»), 15.7, 15.8, 16.1 (`Vec.head`), 16.2 (`Vec.replicate`), 16.3 (`rfl` entre `(n : Nat) → Bool` y `Nat → Bool`), 16.4 (`Twice`, `all_and`, vacuidad), 16.5 y 16.6. También las anticipaciones: 18.3 (η de estructuras), 18.4 (eliminación de singleton de `Eq`), 22 (`Exists.rec`), 24.6 (verificación intrínseca) y 25.4. Todas son correctas salvo las que se señalan abajo.

## Afirmaciones técnicas dudosas

### 1. `#eval half` muestra `3` por la instancia `Repr`, no por el borrado (media; comprobado por ejecución)

Línea 294: «El segundo `#eval` enseña el valor entero, y Lean muestra solo el `3`: en el programa compilado no hay nada más que enseñar.»

Lo que imprime `#eval` lo decide la instancia `Repr`, no el borrado. La biblioteca define `instReprSubtype := { reprPrec := fun s prec => reprPrec s.val prec }` (`#print instReprSubtype`), y por eso sale `3`. La estructura `Refined` del propio capítulo, que tiene la misma forma, se muestra así: `#eval (⟨3, rfl⟩ : Refined (fun n => n + n = 6))` da `{ value := 3, ok := _ }`. Es lo mismo que la sección 15.6 enseña con `certified` (`{ value := 5, ok := _ }`). Si el motivo fuera el borrado, `Refined` y `Checked` también mostrarían solo el número. El texto contradice así lo que el lector vio en 15.6.

Corrección propuesta: «El segundo `#eval` muestra solo el `3`: la biblioteca enseña un subtipo mostrando su dato, porque la prueba no tiene nada que enseñar (compáralo con el `{ value := 5, ok := _ }` de `certified`, en la sección 15.6). Al compilar, además, la prueba desaparece.»

### 2. `a[i]!` no detiene el programa (media; comprobado contra 10.5 y por ejecución)

Línea 398: «No devuelve un `Option`, como `a[i]?`, ni puede detener el programa, como `a[i]!` (sección 10.5).»

La sección 10.5 dice lo contrario: `a[i]!` «escribe un mensaje de error y sigue adelante con un valor de relleno […] ni, salvo que se configure de otro modo, interrumpe el cálculo». Comprobado: `#eval (#[1, 2] : Array Nat)[5]! + 10` imprime `Error: index out of bounds`, la traza y, al final, `10`.

Corrección propuesta: «No devuelve un `Option`, como `a[i]?`, ni entra en pánico y sigue con un valor de relleno, como `a[i]!` (sección 10.5).»

### 3. Las soluciones prometen una demostración que el capítulo 25 no contiene (media; comprobado con `grep` y por ejecución)

`F-soluciones-17.md`, línea 325: «en Lean ese principio es el axioma `Classical.choice` de la sección 17.6. El capítulo 25 demuestra con él este enunciado.»

Ni `25-logica-clasica.md`, ni `F-soluciones-25.md`, ni `codigo/Cap25*.lean` demuestran `(∀ x, ∃ y, r x y) → ∃ f : α → β, ∀ x, r x (f x)`. Ninguna aparición de `∃ f`, `∀ x, ∃` o `17.8`. El capítulo 25 presenta `Classical.choose` y `Classical.choose_spec` (25.4) y los aplica a `exists_root` y a `big`, pero no a este enunciado. La prueba sí sale en una línea: comprobado que `⟨fun x => Classical.choose (h x), fun x => Classical.choose_spec (h x)⟩` lo demuestra y depende de `[Classical.choice]`.

Corrección propuesta, a elegir:

- «El capítulo 25 presenta `Classical.choose`, con el que este enunciado se demuestra en una línea.»
- Añadir esa línea al capítulo 25, o como ejercicio suyo, si se quiere mantener la promesa.

### 4. El subtipo no siempre vive en el universo de `α` (leve; comprobado por ejecución)

Línea 282: «El universo `Sort (max 1 u)` de la cabecera dice que el subtipo vive en el universo de `α`, y nunca en `Prop`.»

Si `α` es una proposición (`u = 0`), el subtipo vive en `Sort 1 = Type`, no en el universo de `α`: `#check (Subtype (fun (_ : True) => True))` da `{ x // True } : Type`. Las dos mitades de la frase chocan en ese caso. El registro (fila 17.2) repite «Vive en el universo de `α`».

Corrección propuesta: «dice que el subtipo vive en el universo de `α` cuando `α` es un tipo de datos, y en `Type` cuando `α` es una proposición: nunca en `Prop`».

### 5. «Un tipo de `Type` no podría alojarlas» es demasiado fuerte (leve; comprobado por ejecución y contra 25.4)

Línea 642: «Cuando el capítulo 25 añada a Lean la lógica clásica, habrá pruebas de `∃` así. Un tipo de `Type` no podría alojarlas, porque de sus habitantes se espera poder calcular con ellos.»

Con `Classical.choose`, de una prueba clásica de `∃` se obtiene un habitante de `{ x // p x }` (comprobado). La sección 25.4 hace exactamente eso con `noncomputable def root : Nat`. Lo que se pierde no es poder alojarlas, sino poder ejecutar.

Corrección propuesta: «Un tipo de `Type` solo podría alojarlas a costa de tener habitantes con los que no se puede calcular (el capítulo 25 lo hará, y les pondrá una etiqueta).»

### 6. Por qué `Classical.choice` no choca con la irrelevancia (leve; razonamiento)

Línea 869: «No tiene código ni regla de cálculo: lo que se define con él no se puede ejecutar, y por eso no choca con la irrelevancia.»

La consistencia lógica no depende de que algo se pueda ejecutar. El argumento contra `witness` (17.5) usaba la regla de cálculo del `match` (`witness ⟨3, rfl⟩` *es* `3`). Como `Classical.choice` no tiene regla de cálculo, no se puede concluir `Classical.choice ⟨0⟩ = 0`. Solo se sabe que devuelve el mismo valor para todas las pruebas, que es lo que la irrelevancia exige. Que no se pueda ejecutar es otra consecuencia de lo mismo, no la razón. La sección 25.4 lo explica bien («No dice cuál. No puede decirlo»).

Corrección propuesta: «No tiene regla de cálculo: nada permite deducir que `Classical.choice ⟨0⟩` sea `0`, y por eso no choca con la irrelevancia. Tampoco tiene código: lo que se define con él no se puede ejecutar.»

### 7. «Un habitante a lo sumo» no distingue a estas proposiciones (leve; contra 15.5)

Línea 805: «Estas proposiciones ya tenían, por construcción, un habitante a lo sumo; de ahí el nombre».

La intuición de 15.5 (línea 443 de `15-universos.md`) dice que, por la irrelevancia, *toda* proposición tiene un habitante a lo sumo, `Or` incluida. La frase solo distingue algo si se entiende «aun sin la irrelevancia», y no lo dice.

Corrección propuesta: «Estas proposiciones tendrían un habitante a lo sumo aunque no existiera la regla de irrelevancia, solo por la forma de su declaración; de ahí el nombre.»

## Regla de exposición

### 8. El ejercicio 17.2.2 pregunta por la η de estructuras, que no se ha explicado (leve; comprobado contra el registro y los capítulos 1–16)

Línea 965: «Las dos pruebas son `fun _ => rfl`: ¿qué cálculo está haciendo Lean?»

La respuesta (línea 62 de las soluciones) es la η de estructuras: «una estructura es igual por definición al resultado de reconstruirla a partir de sus proyecciones». Se presenta en 18.3, y ninguna fila del registro ni ningún pasaje de los capítulos 1–16 la explica (`grep` de «reconstru» y «η»). Con lo que el lector sabe de 16.5 («con variables solo se calcula lo que las ecuaciones permiten»), predeciría que `rfl` falla, porque `(p.1, p.2) = p` no se obtiene calculando. La solución lo reconoce y remite al capítulo 18, así que es una anticipación señalada, pero el enunciado pide al lector una respuesta que no puede dar. En el segundo caso, además, `toProd s` con `s` variable no se reduce sin aplicar antes la η a `s`. «Ocurre lo mismo» simplifica.

Corrección propuesta: cambiar la pregunta por «Las dos pruebas son `fun _ => rfl`. ¿Por qué te sorprende la primera? (La regla que la explica llega en el capítulo 18.)». Otra opción es añadir una frase en 17.1, junto a `toProd`/`ofProd`, que presente la η de estructuras en su versión mínima y la anuncie para 18.3. En ese caso habría que añadir la fila «(mínimo)» al registro.

Fuera de esto, no hay violaciones. Comprobado en el capítulo, las soluciones y los tres `.lean`:

- No hay tácticas, ni `by`, `obtain`, `rcases`, `exists`, `decide`, `simp`, `omega` o `noncomputable`.
- `=` y `rfl` se usan dentro de lo que permiten 15.4 y 16.5.
- Lo demás que se usa figura en el registro antes del 17: `section`/`variable` (7.8), `universe` (15.3), `#print` (7.2), `@` (10.1), `(· > 2)` (7.5), `List.filter`/`reverse` (10.3–10.4), resta truncada (7.7), `Iff.intro` (14.7), `trivial` (14.5), `nomatch` (8.7), `default`/`Inhabited`/`OfNat`/`↑` (11.4), `partial` (9.5) y `absurd` del núcleo (14.6).
- Las anticipaciones (la igualdad en la tabla de 17.6, los capítulos 21, 22, 24 y 25, `Classical.choice`, `Classical.ofNonempty` y `Classical.not_forall`) están señaladas como tales en el texto. Son aceptables.
- Las filas del registro atribuidas al 17 (327–340) se explican en la sección indicada. Las de `Classical.*` son «solo nombrados», y así ocurre.

## Código sospechoso

### 9. El ejercicio 17.6.1 da la respuesta (media; comprobado en el `.md` y en la plantilla)

Líneas 1062 y 1066–1084: «De estas cinco definiciones, Lean acepta cuatro. Di cuál se rechaza…».

El libro imprime `e1`, `e2`, `e4` y `e5` en un bloque y `e3`, sola, en otro bloque aparte. Así se delata la respuesta y se rompe el orden de los nombres. En `Cap17_Ejercicios.lean` (líneas 141–144), `e3` aparece comentada bajo la marca `-- ERROR ESPERADO (una de las cinco definiciones; el mensaje lo lees tú)`, aunque la cabecera de la plantilla pide escribir la predicción antes de ejecutar.

Corrección propuesta, a elegir:

- (a) Reformular: «Lean acepta `e1`, `e2`, `e4` y `e5`, y rechaza `e3`. Explica por qué se rechaza y por qué las otras no chocan con la restricción», manteniendo los bloques como están.
- (b) Mostrar las cinco en un solo bloque y en orden, y en la plantilla dejarlas todas comentadas, con la instrucción de descomentarlas una a una.

La (a) no exige tocar `comprobar-bloques.py`.

Fuera de esto, no hay código sospechoso:

- Los tres archivos compilan y todos los bloques del `.md` están en el código.
- Las salidas de `#check`, `#eval` y `#print` y los mensajes de error coinciden con Lean 4.36.0, incluidas las posiciones línea:columna según la convención declarada (las seis primeras líneas del bloque de `Vec`, etc.).
- Ninguna solución depende de axiomas.
- Cada ejercicio es demostrable con lo enseñado y sin axiomas clásicos; el 17.7.3 lo es tomando `dne` como hipótesis.

## Otros

- **`PSigma` no aparece (leve; comprobado por ejecución).** El capítulo no dice que `Sigma` exige una familia con valores en `Type`. Un lector que pruebe `(n : Nat) × (n = n)` recibe `Type mismatch … n = n has type Prop … but is expected to have type Type ?u`. Bastaría una frase en 17.2, al pasar de `Sigma` a `Subtype`: «`Sigma` pide que la familia dé tipos de `Type`. Para una familia de proposiciones está `Subtype`, y para cualquier `Sort`, `PSigma`, que se escribe `(x : α) ×' β x` y no usaremos».
- **`Classical.not_forall` es una equivalencia (leve; comprobado por ejecución).** Línea 917: «En la biblioteca se llama `Classical.not_forall`». Su tipo es `(¬∀ x, p x) ↔ ∃ x, ¬p x`, una equivalencia, y el texto enuncia solo una implicación. Propuesta: «En la biblioteca está, como equivalencia, con el nombre `Classical.not_forall`».
- **`∃ _ : A, B` tampoco se elimina hacia `Type` (leve; comprobado por ejecución).** Con `A : Prop`, `def f (A B : Prop) (h : ∃ _ : A, B) : Nat := match h with | ⟨_, _⟩ => 1` se rechaza con `Exists.casesOn can only eliminate into Prop`, aunque en ese caso «todos los argumentos del constructor son pruebas». La regla de 17.6 se aplica a la declaración (`Exists` admite `α : Sort u` cualquiera), no a cada uso. La definición de la línea 788 lo dice bien si se lee con cuidado. Como el ejercicio 17.5 (`ex_const`) invita a pensar en el «testigo que es una prueba», convendría añadir al paréntesis de la línea 790: «La regla se comprueba una vez, al declarar el tipo: `∃ _ : A, B` no se elimina hacia `Type` aunque `A` sea una proposición».
- **Línea 947, lista de definiciones de la plantilla (leve).** Dice que las plantillas repiten `Vec`, `Vec.toList`, `Vec.get`, `Pos` y `Twice`. La plantilla repite también `toProd` y `ofProd`, que el ejercicio 17.2 necesita, y `Pos` no lo usa ningún ejercicio. Conviene ajustar la lista.
