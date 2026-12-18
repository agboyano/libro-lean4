# Autoverificación — Capítulo 19 (Del término a la táctica)

Archivo de trabajo; no forma parte del libro.

Archivos del capítulo: `19-tacticas-basicas.md`, `F-soluciones-19.md`, `codigo/Cap19.lean`, `codigo/Cap19_Ejercicios.lean`, `codigo/Cap19_Soluciones.lean`, `revision/cap19-estados.lean`. Además, `revision/comprobar-bloques.py` (script de correspondencia texto–código, reutilizable).

## 1. Orden de exposición

| Elemento | Sección |
| --- | --- |
| `by`, guion, táctica, estado de prueba, meta, hipótesis, `⊢`, `No goals` | 19.1, «`by`» (definición en caja tras el primer estado) |
| `intro`, `constructor`, `·`, `exact` (primera aparición, en `swap`) | 19.1, cada una explicada bajo el estado que produce |
| `unsolved goals`; sangrado | 19.1, «Si quedan metas» y advertencia |
| `intro` con varios nombres y `_`; `apply`; razonamiento hacia atrás; «unificar»; `assumption` | 19.2 |
| `case nombre =>`; `<;>`; `apply And.intro`; etiquetas `mp`/`mpr`; `trivial` | 19.3 |
| `left`, `right`; `cases … with`; nombres inaccesibles `h✝`; `obtain`; `rcases`; patrones con `\|` y anidados; `intro ⟨a, b⟩` | 19.4 |
| `exfalso`, `contradiction`; `cases` sobre `False`; alternativa en una línea (`\| inl a => contradiction`) | 19.5 |
| `exists`; `apply` con `∀`; `obtain ⟨w, hw⟩ := h` | 19.6 |
| `show_term`; metaprograma; `Or.casesOn` en el término; kernel como juez | 19.8 |
| `;` entre tácticas; `by` dentro de un término; `sorry` como táctica; `sorryAx`; `#print axioms` | 19.9 |

Tomado del registro: juicios Γ ⊢ A y reglas (cap. 2); Infoview (6.3); `·` como carácter (7.5); `sorry` (7.9); conectivas y sus términos, los ocho ejemplos, `distribute`, `disjunctive_syllogism`, `not_not_excluded_middle`, `absurd` del núcleo (cap. 14); irrelevancia, kernel, elaborador, «axioma = declaración sin término», `Or.casesOn` como nombre interno (15.4, 15.6, 15.8); `∀`, `add_zero_all`, `all_imp` (16.4); `∃`, `ex_and`, `ex_not`, `not_ex_iff`, `square_49`, restricción de eliminación (cap. 17); `Eq.refl`, `motive`, `rfl` (cap. 18).

Dudas honestas:

- En 19.1, `intro`, `constructor`, `·` y `exact` aparecen juntas en el primer bloque, antes de explicarse; se explican inmediatamente después, una por una, al recorrer el guion. Es la aplicación más apretada del punto 1 de la regla en el capítulo.
- El símbolo `☐` para «hueco» lo introduzco sin caja (en 19.1: «ha escrito `fun p => ☐`, y la meta nueva es el hueco `☐`»). No es sintaxis de Lean y el texto no lo dice expresamente; un revisor puede pedir una frase.
- `decide` se nombra en 19.8 al comentar el término de `contradiction`, con remisión al capítulo 21; `of_decide_eq_false` aparece en una salida real sin explicación de detalle.
- `#print axioms` se usa en 19.9 con una explicación de dos frases. El plan (C11) ponía su primera aparición en 21.7. Ver «Desviaciones».
- Lo que digo del Infoview (encabezado `1 goal`, `No goals`, sugerencia aplicable con un clic) no se ha ejecutado en VS Code en esta sesión: describe el comportamiento conocido de la extensión. Los estados sí son salidas reales, de `trace_state`.
- «`constructor` sobre una disyunción tomaría el primero» (19.4): ejecutado aparte; deja `case h ⊢ A`.
- «`contradiction` prueba varias estrategias y se queda con la primera que funciona»: inferido de los dos términos distintos que genera (con `h : False` y con `a : A`, `notA : ¬A`), no de su código.

## 2. Lean

Ejecutado con Lean 4.36.0 (`leanprover/lean4:v4.36.0`):

- `lake build` en `codigo/`: `Build completed successfully (94 jobs)`, con `Cap19`, `Cap19_Ejercicios` y `Cap19_Soluciones` añadidos a `roots`.
- `lake lean Cap19.lean`: sin errores; un aviso, `declaration uses sorry`, por el teorema `pending` de 19.9, que lo contiene a propósito.
- `lake lean Cap19_Soluciones.lean`: sin errores ni avisos. `lake lean Cap19_Ejercicios.lean`: solo avisos de `sorry`.
- Estados de prueba: `cd codigo && lake env lean ../revision/cap19-estados.lean`. Todos los estados del texto y de las soluciones están copiados de esa salida.
- Mensajes de error: los 8 del capítulo y los 3 de la solución 19.6, obtenidos ejecutando cada bloque solo en un `Pruebas.lean`.
- `revision/comprobar-bloques.py`: 101 bloques del capítulo y 26 de las soluciones, todos encontrados literalmente en los archivos de código o en la salida de estados.
- `-- VERIFICAR:`: ninguno. Nombres de biblioteca que aparecen: `And.intro`, `Or.inl`, `Or.inr`, `Exists.intro`, `False.elim`, `absurd`, `sorryAx`, `Or.casesOn`, `And.casesOn`, `of_decide_eq_false` (estos tres últimos, solo en salidas reales).
- `sorry`: uno en `Cap19.lean` (`pending`, deliberado y comentado en el texto); los de las plantillas. Ninguno en las soluciones.
- Axiomas (`#print axioms`, ejecutado): `CH.swap`, `CH.or_swap`, `CH.absurd`, `CH.distribute`, `CH.not_not_excluded_middle`, `CH.curry_iff`, `CH.disjunctive_syllogism`, `square_49`, `ex_and`, `not_ex_iff`, `not_not_dne`, `em_from_peirce` no dependen de ningún axioma; `pending`, de `sorryAx`. El texto solo afirma lo de `CH.swap`, `pending` y los dos del ejercicio 19.8, con la salida a la vista. Nota: `square_49` y `CH.absurd` usan `decide` por dentro y aun así no dependen de axiomas.

## 3. Python y TypeScript

No hay código en esos lenguajes. Una mención en prosa: «Lean sería tan inconsistente como Python» (19.9), que remite al capítulo 4.

## 4. Elementos obligatorios

- Motivación: «una prueba que no se deja escribir de un tirón» (el término de `not_not_excluded_middle`).
- Ejemplos trabajados: `swap` estado a estado (19.1); `distribute` (19.4); `not_not_excluded_middle` (19.5), que cierra la motivación.
- Advertencias: sangrado (19.1), nombres inaccesibles (19.4), restricción de eliminación con tácticas (19.6), contaminación por `sorry` (19.9); más los mensajes de `apply`, `assumption`, `cases` incompleto y `unsolved goals`.
- Ejercicios: ocho (19.1–19.8), ★ a ★★★, con solución.

## 5. Analogías y resultados formales

Formal: la correspondencia táctica ↔ fragmento de término (comprobada con `#print`/`show_term` en los casos mostrados); la definición de estado y meta; la proposición «de qué depende la corrección de un teorema», que el texto califica expresamente de «afirmación sobre el diseño». Analogías: «`cases` es el `match` de las pruebas» (es literal en cuanto al efecto, no en cuanto al término generado, y 19.8 lo aclara); «la trampa del capítulo 4» para `sorryAx`.

Simplificación consciente: las tablas dicen que `cases` «es» `match` y `obtain` «es» `let ⟨a, b⟩ := …`; el término real usa `casesOn`. 19.8 lo muestra y explica por qué no importa.

## 6. Pasaje más difícil

El apartado «El término no siempre es bonito» (19.8), por el término de `CH.or_swap` con `motive` y `Eq.refl s`. Se apoya en el capítulo 18 (`motive`) y en 15.6 (`casesOn`), y el texto solo pide reconocer las dos alternativas. Segundo candidato: `apply` con `∀` (19.6), donde se introduce la unificación de argumentos con una sola frase de explicación.

## 7. Markdown

Un solo `#`; secciones `## 19.N`; sin HTML; todos los bloques etiquetados (`lean`, `text`) y cerrados (el script falla si no). Tablas GFM; las barras dentro de celdas van escapadas (`\|`). Enlaces a los capítulos 21 y 25, aún no escritos.

Longitud: unas 5.950 palabras sin bloques de código.

## 8. `#eval` y `main`

No aplica.

## Desviaciones del plan y avisos para capítulos posteriores

- **`#print axioms` adelantado** de 21.7 a 19.9, en versión mínima («lista los axiomas de los que depende un teorema»), porque sin ella `sorryAx` no se puede enseñar. El capítulo 14 había prometido la consulta «para el capítulo 21»; 19.9 dice que el 21 «vuelve sobre esta orden». La fila del registro de 21.7 sigue planificada: el 21 debe tratarla como ampliación (axiomas legítimos introducidos por `omega`/`grind`), no como primera aparición.
- **Tácticas añadidas al plan**: `case`, `trivial`, `intro ⟨a, b⟩`. **No presentadas**: `rintro`, `refine`, `specialize`, `next`, `rename_i`, `rfl` como táctica (se usa `exact rfl`), `have`/`show` (cap. 20).
- **19.7** es breve: seis de los ocho ejemplos ya han salido en 19.1–19.5; la sección añade `curry`/`uncurry`, la tabla y el intento fallido de `excluded_middle`.
- **19.9** incluye la advertencia de que el aviso de `sorry` no se propaga.
- Otros archivos tocados: `REGISTRO.md` (8 filas planificadas del 19 sustituidas por 11 `escrito`), `codigo/lakefile.toml`, `README.md` (estado), `revision/PROCEDIMIENTO.md` (viñeta). No se ha tocado PLAN.md ni otros capítulos.

### Hallazgos de v4.36.0

- `trace_state` imprime el estado sin encabezado; las metas múltiples van separadas por una línea en blanco y llevan `case nombre`.
- `apply g` con `g : A → B → C` etiqueta las dos metas nuevas igual, `case mpr.a`.
- `rcases h with ⟨_, b⟩ | c` deja la componente ignorada como `left✝`.
- `exists 7` genera `Exists.intro 7 (of_decide_eq_true (id (Eq.refl true)))`.
- `contradiction` con `h : False`: `absurd h (of_decide_eq_false (Eq.refl (decide False)))`; con `a : A` y `notA : ¬A`: `False.elim (notA a)`.
- `cases s with …`: `Or.casesOn (motive := fun t => s = t → …) s … (Eq.refl s)`. `obtain ⟨a, b⟩ := p`: `And.casesOn p fun a b => …`. `intro ⟨a, b⟩`: `fun h => match h with | ⟨a, b⟩ => …`. `constructor` con `exact p.2`/`p.1`: `⟨p.right, p.left⟩`.
- `show_term` responde `Try this:` y, en la línea siguiente, `[apply] exact …`.
- El error de un `obtain` sobre `∃` con meta en `Type` es `error(nested.lean.propRecLargeElim)` y muestra el estado (`⊢ Nat`).
- Una táctica en la columna 0 produce `unsolved goals` más `unexpected identifier; expected command`.
- `#check @sorryAx` imprime `sorryAx : (α : Sort u_1) → Bool → α`.

### Para el capítulo 20

- El lector sabe leer estados y usar `exact` con términos; todavía no tiene manera de dejar escrita una meta intermedia. 19.9 promete: «El capítulo 20 traerá herramientas (`have`, `show`, `calc`) para dejarlas a la vista».
- Igualdades: en este capítulo solo `exact rfl`. `▸`, `Eq.subst`, `congrArg` y `calc` en modo término están disponibles desde el 18. `rw` puede presentarse contra `▸`.
- `obtain` acepta un término a la derecha de `:=` (dicho en la solución 19.5, no en el texto).

### Para el capítulo 21

- `rfl` como táctica no se ha usado. `trivial` sí (cierra `True` y «otras cosas inmediatas», sin precisar).
- `decide` está nombrado (19.8) como «un procedimiento de decisión» que `contradiction` usa por dentro; `exists` cierra `7 * 7 = 49` por esa vía, y el texto solo dice «con `trivial`».
- `#print axioms` ya está presentado (mínimo). Material: `square_49` y `CH.absurd` usan `decide` sin axiomas; `example : 2 ≠ 3 := fun h => nomatch h` (cap. 18) depende de `propext`.

### Para el capítulo 22

- `cases` está presentado como análisis por casos sin hipótesis de inducción; el mensaje de la restricción de eliminación nombra `induction`. `casesOn` ha aparecido en términos reales con su `motive`.

### Para el capítulo 25

- 19.9 dice de `#print axioms` que «el capítulo 25 la estudia a fondo», y que `sorryAx` es un axioma «sin disimulo, la trampa del capítulo 4».
- Ejercicios 19.4 y 19.8 rehacen con tácticas `dne_from_em`, `not_not_dne` y `em_from_peirce`, con el principio clásico como hipótesis.
