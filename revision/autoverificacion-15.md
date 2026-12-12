# Autoverificación — Capítulo 15 (Universos: `Prop`, `Type` y `Sort`)

Archivo de trabajo; no forma parte del libro.

Entorno de la verificación: Linux x86_64, elan 4.5.0, toolchain `leanprover/lean4:v4.36.0`. Los capítulos 12 y 13 se estaban escribiendo a la vez y no se han dado por sabidos; del 11 (ya `escrito` en el registro) tampoco se usa nada.

## 1. Orden de exposición

Términos, símbolos y construcciones nuevos, y dónde se explican:

| Elemento | Sección |
|---|---|
| `Type 1`, `Type 2`, `Type 0`; universo, nivel; tipos como datos (`List Type`, `Catalog`) | 15.1 |
| lectura de `of sort` en `Type mismatch`; paradoja de Girard; analogía de Russell | 15.2 |
| `Sort 0`, `Sort u`; `Prop = Sort 0`, `Type u = Sort (u + 1)`; error `Invalid universe level for field` | 15.3 |
| `universe u v`, variable de universo, polimorfismo de universos, `.{u}`, `@idSort.{0}`, `u + 1`, `max u v` | 15.3 |
| `Type u_1` y `Sort u` de los caps. 10 y 14, releídos | 15.3 |
| `=` y `rfl` (versión mínima), «igual por definición» | 15.4, caja «Nuevo concepto» antes del primer uso |
| irrelevancia de pruebas; `?m.11` en el mensaje de `rfl` (una frase) | 15.4 |
| impredicativo / predicativo; `imax`; `∀ (a : Nat), False` como forma de mostrar `Nat → False` | 15.5 |
| borrado de pruebas; restricción de eliminación; «eliminación grande»; «eliminación de singleton» (solo nombrada) | 15.6 |
| `Bool` frente a `Prop`; `b = true`; `Decidable` (solo nombrado, como en 5.2, 7.4 y 11.4) | 15.7 |
| Cálculo de Construcciones Inductivas; tipos cociente (solo nombrados) | 15.8 |
| kernel, elaborador; `set_option … in`, `pp.explicit` | 15.8 |

Del registro se toman: consistencia y pruebas de lo falso (4.6); `Prop`, núcleo y táctica en versión mínima (4.7); axioma mínimo y postura ante lo clásico (5.6); nota histórica (5.7); `#check`, `#eval`, `#print`, `section`, `variable`, `Bool`, `&&`, `||`, `!`, `==`, `<` (cap. 7); `structure`, `inductive`, `match`, `nomatch`, `⟨…⟩`, el mensaje `(kernel)` de 8.5 (se repite, porque era un «Para profundizar»); `(α : Type) → α → α`, `{…}`, `@`, `Prod`, `Sum`, `Option`, `List`, literales de lista, `Type u_1` (cap. 10); todo el capítulo 14 (`theorem`, `example`, conectivas, `CH.swap`, `trivial`, `False.elim`, `Classical.em` nombrado, `#reduce`, `∀ {A B : Prop},` leído).

Dudas honestas:

- **`∀`**: el capítulo no escribe ningún `∀` en código de entrada (comprobado por script sobre los 45 bloques `lean`: ninguno contiene `∀`, `∃`, `by`, `decide` ni `simp` fuera de comentarios). El lector teclea la flecha con nombre de 10.1, `(A : Prop) → A → A`, y Lean responde `∀ (A : Prop), A → A`. Aparece en una docena de respuestas de Lean; 15.5 da la lectura («para toda proposición `A`») y remite al 16.
- **`(x : α) → x = x`** (15.5, dos `#check`) y **`(f : Nat → Nat) → f = f`** (ejercicio 15.5) son tipos dependientes de un valor, que es materia del 16. Solo se usan como argumento de `#check` y se leen en una frase.
- **`match b with | true => rfl | false => rfl`** (15.7 y ejercicio 15.8) es un `match` dependiente. Se explica con «en cada alternativa `b` es un valor concreto».
- **El mensaje de `side`** contiene las palabras `Tactic`, `cases`, `induction`, `recursor`. «Táctica» está en el registro (4.7, mínimo); el texto dice que son piezas internas y que no hemos escrito ninguna. Se citan las dos primeras líneas de un mensaje de quince, y el texto lo dice.
- **`#eval certified`** se apoya en que `#eval` muestra una estructura sin `deriving Repr` (hallazgo del cap. 8, en PROCEDIMIENTO).
- **«núcleo» / «kernel»**: 4.7 y 8.5 dicen «núcleo (kernel)»; el capítulo 14 usa «núcleo» para la biblioteca («En el núcleo»). 15.8 adopta «kernel» para el verificador y lo dice. Conviene unificar en la revisión del libro.

## 2. Lean

- `lake build` desde `codigo/`: «Build completed successfully (60 jobs)», con `Cap15`, `Cap15_Ejercicios` y `Cap15_Soluciones` añadidos a `roots` (edición puntual; en el mismo intervalo otra persona añadió los módulos del capítulo 12, y conviven).
- `lake lean Cap15.lean` y `lake lean Cap15_Soluciones.lean`: 0 errores, 0 avisos. `Cap15_Ejercicios.lean`: 13 avisos `declaration uses sorry` (7 del 15.4, 5 del 15.6, 1 del 15.8) y ningún otro mensaje.
- Ninguno de los tres archivos importa otro capítulo (convención de PROCEDIMIENTO). `Cap15.lean` repite `CH.swap` en un bloque del texto (15.4), así que no debe importarse junto con `Cap14`.
- `Cap15.lean`, `Cap15_Ejercicios.lean` y `Cap15_Soluciones.lean` se **generan** a partir de los bloques del `.md` con un script (`gen15.py`, `gen15b.py`, en el directorio temporal), de modo que coinciden por construcción; además, `check15.py` comprueba que los 51 bloques del capítulo (45 `lean`, 6 `text`) y los 21 de las soluciones (16 y 5) aparecen literalmente, sin comentar o comentados.
- Salidas: las 62 líneas que imprime `lake lean Cap15.lean` y las 33 de `Cap15_Soluciones.lean` se han comparado por script con los comentarios `-- …` de cada archivo: todas coinciden, y cada comentario que sigue a un `#check`/`#eval` está en la salida.
- Mensajes de error (11): cada fragmento se ejecutó en un `Pruebas.lean` aparte. En `Cap15.lean` y `Cap15_Soluciones.lean` van comentados tras `ERROR ESPERADO`. Recortes, todos avisados en el texto: `side` y `whichSide` (dos primeras líneas); `idType … idType` y `PairEnc (PairEnc …)` (se omite la línea final `idType sorry sorry : sorry` que añade `#check`); el de `Decidable` (se omite la línea `Hint:`); el de `b1 = b2` (de dos errores se cita el primero). El mensaje `(kernel) arg #1 of 'Bad.mk'…` se cita de 8.5, no se volvió a ejecutar.
- `-- VERIFICAR:` ninguno. `sorry` sin comentar: solo en `Cap15_Ejercicios.lean`.
- Nombres de biblioteca usados, todos vistos en una salida real: `Option.getD`, `Function.comp`, `List`, `Prod`, `Sum.inl`, `Sum.inr`, `Or.inl`, `Or.inr`, `Or.elim`, `trivial`, `True.intro`, `False.elim`, `Classical.em`, `rfl`.
- **F9.** El capítulo no llama constructiva a ninguna prueba. Comprobado en privado: `idProp` y los ocho teoremas de la solución 15.6 «does not depend on any axioms»; `certified` depende de `[propext, Classical.choice, Quot.sound]`, a propósito (es el experimento del borrado), y el texto dice que su prueba «descansa sobre axiomas».

## 3. Python y TypeScript

No hay código Python ni TypeScript. Se alude en prosa al error de mypy de 4.6.

## 4. Elementos obligatorios

- Motivación: «¿qué tipo tiene `Type`?» y «¿por qué dos tipos de tipos?».
- Un experimento por idea: la torre (15.1), `example : Type := Type` (15.2), `Sort 0`/`idSort`/reglas con `variable` (15.3), los tres `rfl` y el contraste con `Sum` (15.4), `idProp` aplicado a sí mismo frente a `idType` (15.5), `#eval certified` y `side` (15.6), tercero excluido booleano y `#eval` de una proposición no decidible (15.7), `pp.explicit` (15.8).
- Ejemplo trabajado completo: el argumento de `side` paso a paso (15.6); `idProp`/`idType` (15.5).
- Advertencias y mensajes de error: `of sort` (15.2), `Invalid universe level` (15.3), variables de universo sin declarar (15.3), `rfl` que falla (15.4), `Nat → False` mostrado con `∀` (15.5), `Or.casesOn` (15.6), `failed to synthesize Decidable` (15.7).
- 8 ejercicios (★ a ★★★): cinco de predicción con respuesta comprobable por `#check`, tres con plantillas `sorry`. Soluciones en `F-soluciones-15.md`.

## 5. Analogías y resultados formales

- **Analogía, marcada como tal** (caja «Analogía» y párrafo siguiente): el conjunto de todos los conjuntos. El texto dice por qué el argumento de Russell no se copia tal cual.
- **Resultado formal enunciado y no demostrado**: paradoja de Girard (caja «Teorema»; «no la reproduciremos»). Atribuciones: Girard 1972, Martin-Löf 1971, Hurkens 1995, de memoria; convendría contrastarlas.
- **Reglas de la teoría** (definiciones): `Sort u : Sort (u + 1)`, irrelevancia, `imax`, restricción de eliminación. Comprobadas experimentalmente, no demostradas.
- **Argumento completo**: que `side` daría `true = false` (15.6).
- **Marcado como «Intuición»**: «una proposición tiene a lo sumo un habitante» (15.4); por qué `Prop` puede ser impredicativo (15.5), con la advertencia de que «la respuesta completa es un teorema sobre la teoría de Lean que este libro no demuestra»; por qué importa que el kernel sea pequeño (15.8).
- **Afirmaciones sin comprobar por ejecución**, de conocimiento general: tamaño del kernel («unos miles de líneas»), del elaborador («cientos de miles»), existencia de verificadores independientes, que la terminación no la comprueba el kernel, que Coq se llama hoy Rocq. Están redactadas sin cifras exactas.

## 6. Pasaje más difícil

La sección 15.5. La impredicatividad es la idea más abstracta del libro hasta aquí, y la palabra no ayuda. Se sostiene en un experimento que el lector puede teclear (`idProp` aplicado a su enunciado y a sí mismo; `idType` rechazado con un error de universos) y en una intuición que une las dos propiedades del capítulo. Lo que queda sin justificar del todo, y se dice, es por qué no hay paradoja. El segundo pasaje delicado es `imax`: se presenta con una sola salida de `#check` y una frase.

## 7. Markdown

Un solo `#`; secciones `## 15.1`–`## 15.8` con `###` debajo, sin saltos; sin HTML (comprobado por script); 51 bloques, todos cerrados y con etiqueta `lean` o `text`. En la tabla de 15.7, `\|\|` dentro de código es el escape de GFM para la barra. **Longitud: unas 7.100 palabras sin contar bloques de código** (unas 6.000 hasta «Ejercicios»), en el límite superior de lo pedido (4.500–7.000).

## 8. `#eval` y `main`

No aplica (Parte III). Los cinco `#eval` del capítulo llevan su salida.

## Desviaciones del plan y avisos para capítulos posteriores

1. **Ocho secciones en lugar de siete.** Se añade 15.6, «Dos consecuencias», para el borrado y la restricción de eliminación; `Prop`/`Bool` pasa a 15.7 y la teoría y el kernel a 15.8. Las filas del registro llevan la numeración real.
2. **`=` y `rfl` adelantados** de 16.5 a 15.4, en dos frases (caja «Nuevo concepto»). Fila nueva en el registro; la fila planificada de 16.5 no se ha tocado.
3. **Restricción de eliminación**: el plan la ponía en 17.5. Aquí se da la «primera versión» con `Or` y su razón (irrelevancia ⇒ `true = false`); `∃` y la eliminación de singleton quedan para el 17. Fila nueva; las de 17.5 y 17.6 no se han tocado.
4. **Borrado de pruebas**: el registro tiene una fila planificada en 12.8 (mínimo). El 15 no depende de ella.
5. **Añadidos**: `Catalog`, `Pair`, `idSort`, `idType`, `idProp`, `Checked`, `certified`; `imax`; el elaborador; el ejercicio 15.6 (codificaciones impredicativas `AndEnc`, `FalseEnc`, `OrEnc`, `PairEnc`).
6. **No presentado**: `ULift`, `PUnit`, `Empty`, `Sort _`/`Type _`, `universe` dentro de `section`, la declaración `def f.{u}` (solo se lee en `#print`), cumulatividad (solo el ejercicio 15.3), `decide`, `#print axioms`, `Nonempty`, `Quot` (los cocientes solo se nombran).
7. **Otros archivos.** No se ha tocado PLAN.md ni ningún capítulo. En REGISTRO.md se sustituyeron las 6 filas planificadas del 15 por 13 `escrito`. En `codigo/lakefile.toml` se añadieron tres entradas a `roots`.

### Hallazgos de v4.36.0

- `#check Sort 0` responde `Prop : Type`; `#check Type 0`, `Type : Type 1`. Lean muestra siempre `Prop`/`Type n` cuando el nivel es un número.
- Los mensajes de universos cuentan niveles de `Sort`: «at universe level 2 … resulting universe level 1» para un campo en `Type 1` y una estructura en `Type`.
- `Type mismatch` añade `of sort …` cuando el problema es de universo.
- `rfl` que falla: `Type mismatch: rfl has type ?m.N = ?m.N but is expected to have type …` (no menciona «definitionally equal»).
- Una flecha con codominio `Prop` y dominio que no es proposición se muestra con `∀` y un nombre inventado: `Nat → False` es `∀ (a : Nat), False`; `α → α → P` sale `∀ (a a : α), P`.
- `#check (idProp)` muestra `∀ (A : Prop), A → A`; `#check idProp`, la firma con los argumentos delante.
- `#check true` responde `Bool.true : Bool`.
- `#eval` de una estructura con un campo proposición muestra el campo como `_`.
- `match A with | True => … | False => …` sobre `A : Prop` trata `True` y `False` como variables de patrón y da errores confusos (`_root_.True`); no se usa en el texto.
- `universe u` no es obligatorio: `{α : Type u}` sin declarar se acepta (como los tipos sin declarar del cap. 10).
- El error de `side` lleva código `error(nested.lean.propRecLargeElim)`.

### Para el capítulo 16

- El lector **ha tecleado** flechas con nombre sobre tipos y proposiciones (`(A : Prop) → A → A`) y ha visto que Lean responde con `∀`. Sabe que si el resultado es una proposición, el tipo entero es una proposición (`imax`). **No** ha escrito `∀` ni sabe que es notación para esa flecha: 16.4 puede presentarlo como «la forma que ya has leído».
- Ha visto dos tipos que dependen de un *valor*, solo dentro de `#check`: `(α : Type) → (x : α) → x = x` y, en un ejercicio, `(f : Nat → Nat) → f = f`. Ninguna familia de tipos indexada por valores.
- `=` y `rfl` tienen ya la presentación mínima (15.4): «`rfl` prueba `a = b` cuando Lean comprueba, calculando, que los dos lados son la misma expresión»; «iguales por definición». Ejemplos vistos: `2 + 2 = 4`, igualdades entre pruebas, `(b || !b) = true` por casos. 16.5 puede recordarla en una línea y pasar a ejemplos con funciones propias. No se ha visto `Eq`, `≠`, simetría, reescritura ni ningún fallo de `rfl` con variables (`0 + n = n`).
- `idSort.{u} {α : Sort u}`, `idType`, `idProp` están en `codigo/Cap15.lean`, en la raíz (sin espacio de nombres). Para 16.6 («implícitos, ahora entendidos del todo»): `#check @idSort.{0}` da `∀ {α : Prop}, α → α`.
- Para 16.7 («cuantificar sobre proposiciones»): 15.5 ya mostró `idProp` aplicado a su propio enunciado. El ejercicio 15.6 define `AndEnc`, `OrEnc`, `FalseEnc` con `(C : Prop) → …`; el 16 puede reescribirlas con `∀`.
- Cuidado con cómo muestra Lean `α → P` (`∀ (a : α), P`): el lector ya lo ha visto con `Nat → False`.
- Universos en familias: el lector sabe leer `Type u`, `Sort u`, `max`; un `Vec α n` puede declararse con `Type` o `Type u` sin más explicación.

### Para el capítulo 17

- Hecho aquí: el mensaje de `Or.casesOn` (dos líneas), la definición «primera versión» de la restricción de eliminación, el término «eliminación grande», y el argumento `side (Or.inl trivial)` / `side (Or.inr trivial)` ⇒ `true = false`. Falta, y se ha prometido al 17: el caso de `∃` («ese testigo no se puede sacar de la prueba para calcular con él. Quien quiera el dato tendrá que pedirlo en `Type`») y la regla de la **eliminación de singleton**, nombrada con esa expresión y con los ejemplos `fromFalse` (`nomatch` hacia `Nat`) y `fromAnd` (`match p with | ⟨_, _⟩ => 5`), explicados informalmente («no hay dos caminos entre los que distinguir»).
- El mismo argumento sirve para `∃`: dos pruebas de `∃ n, True` con testigos 0 y 1 son iguales por irrelevancia; una función que extrajera el testigo daría `0 = 1`. El ejercicio 15.7 ya hace esa cuenta con `whichSide`.
- `structure Checked (P : Prop)` (`value : Nat`, `ok : P`) es el antecedente de `Subtype`: 15.4 promete que «el capítulo 17 hará que la proposición hable del propio número». Ya se ha visto que dos `Checked` con el mismo valor son iguales por `rfl`, y que `#eval` muestra `ok := _`.
- Para la tabla «tres variantes, tres universos» (17.4): el lector sabe calcular universos (`max`, `imax`) y sabe que una estructura con campos en `Type` no cabe en `Prop`. No ha visto que una `structure` con un campo de datos declarada `: Prop` se rechace; sería un buen experimento.
- La intuición de 15.5 («una proposición tiene a lo sumo un habitante; por eso puede ser impredicativa») se cierra con el aviso de que exige no poder extraer información de las pruebas: el 17 puede remitir a ella al motivar por qué `∃` vive en `Prop`.
- `Nonempty`/`Inhabited`: no se han tocado.

### Para el capítulo 25

- Borrado: `def certified : Checked (True ∨ ¬True) := ⟨5, Classical.em True⟩` y `#eval certified.value -- 5` están en `Cap15.lean`. Es el primer uso de `Classical.em` en código del libro, solo como prueba opaca; el texto dice que «descansa sobre axiomas» (comprobado: `[propext, Classical.choice, Quot.sound]`) y que el programa corre igual. El 25 puede partir de ahí para `noncomputable`: lo que no se puede es *calcular* un dato a partir de un axioma, y la restricción de eliminación (15.6) es lo que separa los dos casos.
- 15.8 dice que la teoría incluye **tipos cociente** («construir un tipo nuevo declarando iguales algunos de sus elementos», ejemplo de las fracciones) y «tres axiomas, que el capítulo 25 presenta», sin nombrarlos. `Quot`, `Quot.sound`, `propext`, `Classical.choice` siguen sin aparecer.
- 15.8 dice qué garantiza el kernel y qué no: «te fías de tres cosas: del kernel, de los axiomas que el teorema use, que se pueden listar (capítulo 21), y de tu lectura del enunciado»; «un axioma es una declaración sin término»; «`sorry` se apoya en uno». `#print axioms` no se nombra.
- `Bool`/`Prop` (15.7): el tercero excluido booleano se demuestra por `match` y `rfl`; «las tablas de verdad son la lógica de `Bool`». Para el contraste `Decidable` frente a `Classical.em` del 25 (y antes, 21.3), el lector ya ha visto `failed to synthesize Decidable ((fun n => n) = fun n => n + 0)`.
- Irrelevancia y lo clásico: 15.4–15.6 dan la razón por la que los axiomas en `Prop` no estorban a la ejecución (las pruebas se borran y no se pueden analizar hacia `Type`). `propext` encaja con la imagen «una proposición tiene a lo sumo un habitante», marcada como intuición en 15.4.

### Para los capítulos 18, 19, 21 y 22

- 18: «igual por definición» y `rfl` están en versión mínima; la irrelevancia es ya un ejemplo de igualdad por definición que no sale de calcular. Mensaje real de un `rfl` fallido, en 15.4.
- 19: `set_option pp.explicit true in #print CH.swap` (15.8) enseña el término completo; es la misma técnica para ver lo que construye una táctica. El elaborador está presentado.
- 21: se cierra `Bool` frente a `Prop` (21.3); promesas: `Decidable` «es el nombre de ese mecanismo», y que los axiomas de un teorema «se pueden listar».
- 22: 15.8 promete que la forma primitiva a la que se traduce la recursión («que el kernel sí entiende») se verá en el 22, y que cada tipo inductivo «trae consigo» su regla de eliminación. `Or.casesOn` se ha glosado como «el nombre interno del análisis por casos sobre `Or`».
