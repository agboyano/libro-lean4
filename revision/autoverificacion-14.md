# Autoverificación — Capítulo 14 (La Parte I, en Lean: conectivas y términos de prueba)

Archivo de trabajo; no forma parte del libro.

Entorno de la verificación: Linux x86_64, elan 4.5.0, toolchain `leanprover/lean4:v4.36.0`. Sin interfaz gráfica. Los capítulos 11–13 se estaban escribiendo a la vez y no se han dado por sabidos.

## 1. Orden de exposición

Términos, símbolos y construcciones nuevos, y dónde se explican:

| Elemento | Sección |
|---|---|
| `Prop` (mínimo, C7), `#check Prop`, los tres pisos término / proposición / `Prop` | 14.1, caja «Nuevo concepto» tras el bloque que lo usa |
| `∧` (como símbolo, `\and`) | 14.1, una frase («la sección 14.3 lo define»); definición en 14.3 |
| `theorem` | 14.1, caja «Definición»; mensajes `type of theorem … is not a proposition` y `use theorem instead of def` |
| `∀ {A B : Prop},` en respuestas de Lean | 14.1, tras el `#print CH.swap` donde aparece por primera vez: «para cualesquiera proposiciones»; remite a 10.7 y al 16 |
| `example`; hipótesis como parámetros; cabecera = juicio | 14.1 |
| `namespace CH`, `Preview.swap` (4.8) | 14.1 |
| `→` entre proposiciones; hipótesis antes o después de `:` | 14.2 |
| `Function.comp`, `.{u, v, w}`, `Sort u` | 14.2, leídos con una frase («`Prop` o cualquiera de los `Type`»; cap. 15) |
| `And`, `And.intro`, `.left`/`.right`, `.1`/`.2`, `⟨a, b⟩`, `⟨a, b, c⟩`, `p.2.1`; `structure … : Prop` | 14.3 |
| `∨` (`\or`), `Or`, `Or.inl`/`Or.inr`, `match` como (∨E), `Or.elim`, `s.elim` | 14.4 |
| `True`, `True.intro`, `trivial`; `False`, `False.elim`; `nomatch` sobre `False` | 14.5 |
| `¬` (`\not`), `Not`, `@[implicit_reducible]` (una frase: «regula cuándo Lean despliega la definición») | 14.6 |
| `absurd` del núcleo, subíndices `h₁`/`h₂` (solo en la respuesta de `#check`) | 14.6 |
| `↔` (`\iff`), `Iff`, `Iff.intro`, `.mp`/`.mpr`; precedencias | 14.7 |
| `sorry` dentro de una prueba; `Classical.em` | 14.8 |
| `#reduce`, `(proofs := true)`, forma normal | 14.9, caja «Nuevo concepto» |
| `have`, `show … from`, `fun ⟨a, b⟩ => …` | 14.10 |

Del registro se toman: reglas y derivaciones con nombre (2.5–2.7), términos de prueba y tabla (4.1–4.5), catálogo de trampas (4.6), `Prop` como «familia» (4.7), vista previa (4.8), resultados y oráculos del cap. 5; `def`, `fun`, `#check`, `#print`, `∘`, `namespace`, `section`/`variable`, `sorry`, adscripción `(e : T)` (cap. 7); `structure`, `⟨…⟩` (también como patrón), `inductive`, `match`, exhaustividad, `nomatch`, `Impossible`, lectura lógica (cap. 8); definiciones por ecuaciones, totalidad, `partial def` (cap. 9); `{…}`, `@`, `Prod`, `Sum`, `MyList : Type → Type`, `CurryHoward.swap`/`curry`, `compose`, `identity` (cap. 10).

Dudas honestas:

- **`∀` aparece en cuatro respuestas de Lean** (`#print CH.swap`, los dos constructores de `#print Or`, `#check @CH.curry_iff`). No se puede evitar si se copia la salida real. Se da la lectura mínima en 14.1 y se dice que el lector no lo escribirá. Para los nombres del núcleo se usa `#check nombre` sin arroba, cuya salida en v4.36.0 no lleva `∀` (`And.symm {a b : Prop} : a ∧ b → b ∧ a`).
- **`⟨a, b⟩` y `∧` se usan en 14.1** (bloque de `CH.swap` y `example`) antes de 14.3. `⟨…⟩`, `.1`, `.2` están en el registro (8.1, 10.2); de `∧` se dice solo que forma una proposición.
- **`.{u}` / `Sort u`** aparecen en tres respuestas (`Function.comp`, `False.elim`, `absurd`). Explicación de una frase en 14.2, recordada en 14.5.
- **`match` con dos argumentos del `fun` y patrón** (`fun s ⟨a, b⟩ => …`) aparece solo en las soluciones (14.4), no en el texto.
- **`h₁`, `h₂`** como nombres propios aparecen en la solución 14.5, con la nota de cómo se teclean (`\1`, `\2`; comprobado en `abbreviations.json` de la extensión).
- La caja de `Prop` y la de `have` van justo después del bloque que las usa (mismo patrón que capítulos anteriores).
- El capítulo no escribe ningún `∀`, `∃`, `=`, `by` ni táctica (comprobado con `grep` sobre el `.md` y los tres `.lean`). Las palabras `rfl`, `decide`, `simp` no aparecen.

## 2. Lean

- `lake build` desde `codigo/`: «Build completed successfully», con `Cap14`, `Cap14_Ejercicios` y `Cap14_Soluciones` añadidos a `roots` (edición puntual; el capítulo 11 añadió los suyos a la vez y conviven). `lean Cap14.lean` y `lean Cap14_Soluciones.lean`: 0 errores, 0 avisos. `Cap14_Ejercicios.lean`: 31 avisos `declaration uses sorry`, uno por enunciado, y ningún otro mensaje.
- Cada salida que imprime `lean Cap14.lean` (57 líneas de `#check`, `#print`, `#reduce`) se ha comparado por script con los comentarios del archivo: todas coinciden.
- Los 84 bloques del capítulo (72 `lean`, 12 `text`) y los 11 de las soluciones aparecen literalmente en `Cap14.lean`, `Cap14_Ejercicios.lean` o `Cap14_Soluciones.lean` (script propio, copia de `check.py`; el `check.py` compartido del directorio temporal fue sobrescrito por otra persona durante la sesión).
- Mensajes de error y aviso: los 13 del capítulo se obtuvieron ejecutando cada fragmento en un `Pruebas.lean` aparte. Están comentados en `Cap14.lean` tras `ERROR ESPERADO` o `AVISO ESPERADO`. Cuatro están recortados, y el texto lo dice en tres: el aviso de `def` (falta la nota del *linter*), el de `(b, a)` (son dos mensajes; se cita el primero), el de `Or.casesOn` (una línea de un mensaje largo que menciona tácticas `cases`/`induction`; por eso no se copia entero). El cuarto: el mensaje de `⟨a⟩ : A ∨ B` se parafrasea citando solo «has more than one constructor».
- `-- VERIFICAR:` ninguno. `sorry` sin comentar: solo en `Cap14_Ejercicios.lean`. En `Cap14.lean` el `excluded_middle` con `sorry` está comentado (para que el archivo no tenga huecos); en `Cap14_Soluciones.lean`, `q2` y `q4` (indemostrables) están comentados.
- Nombres de biblioteca, todos comprobados con `#check` en v4.36.0: `And.intro`, `And.left`, `And.right`, `And.symm`, `And.comm`, `Or.inl`, `Or.inr`, `Or.elim`, `Or.symm`, `Or.resolve_left`, `True.intro`, `trivial`, `False.elim`, `absurd`, `Not`, `mt`, `not_not_intro`, `not_not_not`, `not_not_em`, `Iff.intro`, `Iff.mp`, `Iff.mpr`, `Iff.refl`, `Iff.symm`, `Iff.trans`, `and_imp`, `and_or_left`, `not_or`, `Function.comp`, `Classical.em`. (`not_imp_not` e `imp_iff_not_or` **no** existen sin prefijo; no se usan.)
- **F9 (`#print axioms`, en privado).** Se añadió `#print axioms` a una copia de `Cap14.lean` y de `Cap14_Soluciones.lean` para cada `theorem`/`def`: los 23 del capítulo y los 35 de las soluciones responden «does not depend on any axioms». `Classical.em` depende de `[propext, Classical.choice, Quot.sound]`; un teorema con `sorry`, y otro que lo usa, de `[sorryAx]`. El texto dice que las pruebas de 14.8 son constructivas y explica por qué aquí basta leerlas (términos escritos a mano con constructores, `match`, `fun`); `#print axioms` no se nombra (queda para el 21).

## 3. Python y TypeScript

No hay código Python ni TypeScript en el capítulo. Se citan en prosa fragmentos del capítulo 4 (`case _: assert_never(s)`, `default: return absurd(s)`, el mensaje de mypy de 4.5), copiados de `04-la-correspondencia.md`.

## 4. Elementos obligatorios

- Motivación: «el mismo término, sin pacto» (de `CurryHoward.swap` a `CH.swap`, tres preguntas).
- Los ocho ejemplos, con sus nombres: `modus_ponens`, `compose` (14.2), `swap` (14.1, 14.3), `or_swap` (14.4), `absurd` (14.5), `contrapositive` (14.6), `curry`/`uncurry` más `curry_iff` (14.7), `excluded_middle` fallido (14.8). Del capítulo 5: `double_negation_intro`, `triple_negation` (14.6), `not_not_excluded_middle`, `dne_from_em`, `em_from_dne`, `peirce_from_em`, `dne_from_peirce` (14.8).
- `#print` de las seis conectivas, con la salida real: `And` (14.3), `Or` (14.4), `True`, `False` (14.5), `Not` (14.6), `Iff` (14.7).
- Nombre del núcleo al final de cada sección 14.2–14.8.
- Ejemplo trabajado completo: `disjunctive_syllogism` (14.6), línea a línea contra la tabla de 4.5; `distribute` (14.10).
- Advertencias de errores comunes: orden y paréntesis con `∧` (14.3); `Missing cases` y falta de etiqueta (14.4); `a notA` (14.6); los dos `absurd` (14.6); prueba circular (14.5).
- Diferencias con Python/TS: exhaustividad sin rama final (14.4), `Or` con etiqueta (14.4), `absurd` con firma general (14.5), sin trampas, con `theorem bad : False := bad` y el catálogo de 4.6 (14.5), `Not` definición y no alias (14.6), `↔` estructura (14.7).
- 9 ejercicios (★ a ★★★) con plantilla `sorry` y solución como término.

## 5. Analogías y resultados formales

- Resultado formal, por construcción del lenguaje: las conectivas son las definiciones que muestra `#print`; un teorema aceptado tiene un término del tipo anunciado.
- Marcado como «Intuición»: la cabecera como juicio (14.1).
- **Afirmación sin demostración, marcada en el texto** (14.8): «Lean tiene más construcciones que estas […]; ninguna cambia la situación, aunque eso no lo demostraremos». Que `A ∨ ¬A` no es demostrable *con las construcciones del capítulo* sí se apoya en 2.7; que no lo sea en Lean sin axiomas es un metateorema que el libro no prueba.
- 14.9 separa lo observado (qué imprime `#reduce` en v4.36.0) de la explicación (irrelevancia, cap. 15). La frase «`#reduce` no simplifica las proyecciones de una prueba» es una observación de esta versión, y así se dice.

## 6. Pasaje más difícil

La sección 14.9. El resultado de `#reduce` sobre pruebas no es el que el lector espera tras 4.3: sin opción no hace nada; con `(proofs := true)` no despliega `CH.swap` (hay que escribir el `fun`), da el paso β y se detiene en `⟨⟨x, y⟩.right, ⟨x, y⟩.left⟩`. Solo el rodeo de `Or` y la versión en `Type` llegan a la forma normal. El texto lo cuenta tal cual y saca la conclusión con cuidado; es comprensible sin fuentes externas, pero deja al lector con una promesa (cap. 15) más que con una explicación. El segundo pasaje delicado es `not_not_dne` (ejercicio 14.7), explicado paso a paso en la solución.

## 7. Markdown

Un solo `#`; secciones `## 14.1`–`## 14.10` con `###` debajo, sin saltos; sin HTML (ningún `<` fuera de código o de fórmulas); 84 bloques, todos cerrados y con etiqueta `lean` o `text`. **Longitud: unas 8.440 palabras sin contar bloques de código** (con el mismo recuento, el capítulo 9 tiene 8.000 y el 7, 8.265): algo por encima de la orientación de 8.000. Se recortó desde 8.900; lo que queda de más son las diez secciones del plan y los resultados del capítulo 5 que pedía el encargo.

## 8. `#eval` y `main`

No aplica (Parte III). El capítulo no usa `#eval`.

## Desviaciones del plan y avisos para capítulos posteriores

1. **Firmas respecto de `autoverificacion-05.md`.** Los teoremas del capítulo 5 llevan la proposición implícita (`{A : Prop}`) y usan el `absurd` de la Parte I: `absurd (nnA notA)` en lugar de `absurd na nnA`. Motivo: dentro de `namespace CH`, `absurd` es `CH.absurd`, y así el término coincide con el de la Parte I ($\mathsf{absurd}\ (n\ m)$). `dne_from_peirce` escribe el oráculo como `(¬A → A) → A`.
2. **`curry`/`uncurry`** son dos teoremas (implicaciones) y un tercero, `curry_iff`, los reúne con `Iff.intro`. Se añaden `and_swap_iff` y `triple_negation_iff`.
3. **`fun ⟨a, b⟩ => …`** está en 14.10, como dice el plan; 14.3 usa `match p with | ⟨a, b⟩ => …`.
4. **Añadidos**: `MyAnd` (14.3), para ver que `And` no tiene nada especial; tabla de precedencias (14.7); `disjunctive_syllogism` (14.6); «Para profundizar» sobre la eliminación de `Or` solo hacia `Prop` (14.4); tabla final conectiva/definición/introducción/eliminación (14.10).
5. **`#reduce`**: el plan decía «sobre una prueba con rodeo». Se hace sobre la versión en `Type` (forma normal completa) y sobre la prueba (resultado parcial), contando lo que pasa.
6. **No presentado**: `nofun`, `fun | pat => …`, `Or.intro_left`, `And.elim`, `Iff.symm`/`Iff.trans` (solo nombrados en una solución), `let` para pruebas, `have` sin nombre (`this`), `have ⟨a, b⟩ := p`, `▸`, `id`, `flip`, `Not.elim`, `suffices`, `calc`.
7. **Otros archivos.** No se ha tocado PLAN.md ni ningún capítulo. En REGISTRO.md se sustituyeron las 10 filas planificadas del capítulo 14 por 16 `escrito`. En `codigo/lakefile.toml` se añadieron tres entradas a `roots`. Observaciones no corregidas: (a) README.md dice «escritos el prefacio y los capítulos 1–9»; (b) el enlace a `25-logica-clasica.md` apunta a un archivo que aún no existe (como los de 5.6).

### Hallazgos de v4.36.0

- `#check nombre` (sin arroba) muestra la firma con los argumentos antes de los dos puntos y sin `∀`; `#check @nombre` y `#print` muestran `∀ {a b : Prop}, …`.
- `#reduce` no toca las pruebas por omisión; con `(proofs := true)` reduce β y `match`, no despliega constantes `theorem` y deja sin reducir `⟨x, y⟩.left`.
- `def` con tipo proposición: aviso del *linter* `linter.defProp`. `theorem` con tipo de datos: error.
- `structure S (A B : Prop) where …` sin `: Prop` se coloca sola en `Prop` (no está en el texto, que escribe `: Prop`).
- `theorem bad : False := bad` da `fail to show termination … does not take any (non-fixed) arguments`; `partial def bad : False := bad` da `invalid use of partial, bad is not a function` (no está en el texto).
- Un `match` sobre `Or` hacia `Bool` da un error largo que nombra las tácticas `cases` e `induction` aunque no se haya escrito ninguna.
- Las hipótesis sin usar en un `example` producen el aviso `unusedVariables`; no ocurre si el cuerpo es `sorry`. Los archivos entregados no tienen ninguno.

### Para el capítulo 15

- Lo que el lector sabe de `Prop`: «el tipo cuyos habitantes son las proposiciones», `Prop : Type`, la tabla de tres pisos, y que `And`/`Or`/`True`/`False`/`Iff` se declaran con `: Prop`. **No** sabe qué es un universo: `Sort u` y `.{u}` se han leído como «`Prop` o cualquiera de los `Type`».
- Promesas hechas al 15, literalmente: «Lo que distingue de verdad a `Prop` de `Type`, y por qué Lean los separa» (14.1); «`Sort u` […] pertenece al capítulo 15» (14.2); la eliminación de `Or` solo hacia `Prop`, con la línea ``recursor `Or.casesOn` can only eliminate into `Prop` `` (14.4, «Para profundizar»: «es una consecuencia de que en `Prop` no importe qué prueba se tiene, y el capítulo 15 la explica»); «para Lean, dos pruebas de la misma proposición son iguales sin necesidad de mirarlas» (14.9).
- Ejemplos listos para la irrelevancia de pruebas: `and_to_or` tiene dos pruebas (`Or.inl p.1` y `Or.inr p.2`; solución 14.1, comparada con `pick_left`/`pick_right`); `CH.swap ⟨x, y⟩` y `⟨y, x⟩` como dos pruebas de `B ∧ A` (14.9). El 15 puede enseñar que `rfl` las identifica.
- Pares `Type`/`Prop` ya enfrentados: `CurryHoward.swap` / `CH.swap`, `Prod` / `And` (con el error de sorts de `(b, a)`), `Sum` / `Or`, `Unit` / `True`, `Impossible` / `False`. `Empty` y `PUnit` no se han nombrado.
- `Not : Prop → Prop` se presentó como «una función que devuelve un tipo»; sirve de puente a `Sort`.
- El lector ha visto `#print` de un teorema (`theorem CH.swap : ∀ {A B : Prop}, … := fun {A B} p => ⟨p.right, p.left⟩`) y sabe que «Lean no despliega los teoremas al calcular» (evidencia: `#reduce (proofs := true) CH.swap ⟨x, y⟩` no cambia). El «kernel» sigue sin presentarse más allá de 4.7.
- Impredicatividad: 14.1 lee `∀ {A B : Prop}, A ∧ B → B ∧ A` como «para cualesquiera proposiciones» sin decir que eso es a su vez una proposición. `#check` sobre ese enunciado sería un buen arranque para 15.5.

### Para el capítulo 19

Términos que el 19 tendrá que emparejar con tácticas. Todos están en `codigo/Cap14.lean`, dentro de `namespace CH`, y compilan sin axiomas:

| Término (cap. 14) | Táctica previsible |
|---|---|
| `fun a => …` para `A → B` y para `¬A` | `intro a` |
| hipótesis a la izquierda de `:` frente a `fun` | `intro` |
| `f a`, `compose f g`, usar un teorema como función | `apply f`, `exact f a` |
| el término completo | `exact` |
| `⟨a, b⟩`, `And.intro a b`, `Iff.intro f g` | `constructor`, `exact ⟨a, b⟩` |
| `p.1`, `p.2`, `fun ⟨a, b⟩ => …`, `match p with \| ⟨a, b⟩ => …` | `cases p with \| intro a b`, `obtain ⟨a, b⟩ := p` (si está en el núcleo), `rcases` |
| `Or.inl a`, `Or.inr b` | `left`, `right` (comprobar que existen sin Mathlib), `apply Or.inl` |
| `match s with \| Or.inl a => … \| Or.inr b => …`, `Or.elim` | `cases s with \| inl a => … \| inr b => …` |
| `True.intro`, `trivial` | `trivial` |
| `False.elim h`, `nomatch h`, `absurd (notA a)` | `exact absurd a notA`, `contradiction`, `exfalso` (comprobar), `nomatch` |
| `h.mp a`, `h.mpr b` | `apply h.mp`, `rw [h]` (más adelante) |
| `have b : B := f a` y `show P from e` en modo término | `have` y `show` como tácticas |
| `sorry` | `sorry` como táctica |

- Pruebas del 14 buenas para reescribir con tácticas y comparar con `#print`/`show_term`: `swap`, `or_swap`, `contrapositive`, `disjunctive_syllogism`, `curry_iff`, `not_not_excluded_middle` (la hipótesis `k` se usa dos veces: con tácticas, `apply k` dos veces), `dne_from_em`, `distribute` (ya escrita con `have` y `show`, es la que más se parece a un guion de tácticas).
- `#print CH.distribute` muestra cómo Lean guarda `fun ⟨a, s⟩ => …` (un `fun x => match x with | ⟨a, s⟩ => …`); útil al enseñar que una táctica construye un término.
- Advertencia para el 19 y el 21 (F9): todas las pruebas del 14 están libres de axiomas porque son términos escritos a mano. En cuanto una táctica automática cierre una meta proposicional, hay que volver a mirar `#print axioms`. El 14 dice dos veces que «el capítulo 21 enseña a hacer esa consulta», sin nombrar la orden.
- Fuera de `namespace CH`, `absurd` es el del núcleo (`a → ¬a → b`). El 14 lo avisa en una caja; el 19 debería usar ya solo el del núcleo, o seguir en `CH` y decirlo.
- El lector no ha visto `Decidable` en este capítulo, ni `∀`/`∃`/`=` escritos por él.

### Para los capítulos 16, 17, 21 y 25

- 16: el lector ha *leído* `∀ {A B : Prop},` como «para cualesquiera proposiciones» y sabe (10.7) que es un argumento de la función. La advertencia de 5.4 sobre esquemas (el oráculo de `em_from_dne` es para `A ∨ ¬A`, no para `A`) se repite en 14.8: con `∀` se podrá enunciar el oráculo «para toda proposición».
- 17: el «Para profundizar» de 14.4 es el antecedente de «no se puede extraer el testigo de un `∃` para computar».
- 21: promesas pendientes: cómo consultar que un teorema descansa en `sorry` o en axiomas (14.8, dos veces).
- 25: `Classical.em (p : Prop) : p ∨ ¬p` se ha mostrado con `#check` y no se ha usado. Los ejercicios 14.8 y 14.9 dejan demostradas, con oráculo como hipótesis, `em_from_peirce`, `peirce_from_dne`, `de_morgan_classical`, `implies_to_or` y `contrapositive_converse`: el 25 puede instanciarlas con `Classical.em`.
