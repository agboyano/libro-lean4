# Autoverificación — Capítulo 21 (Automatización y procedimientos de decisión)

Archivo de trabajo; no forma parte del libro.

Archivos del capítulo: `21-automatizacion.md`, `F-soluciones-21.md`, `codigo/Cap21.lean`, `codigo/Cap21_Ejercicios.lean`, `codigo/Cap21_Soluciones.lean`, `revision/cap21-estados.lean`.

## 1. Orden de exposición

| Elemento | Sección |
| --- | --- |
| `decide`, `omega`, `simp`, `grind` (primer uso, sin explicar) | Motivación: cuatro ejemplos de una línea, con el aviso de que el capítulo las presenta |
| `rfl` como táctica | 21.1 |
| `ite`, `Decidable`, `Bool.Reflects`, `isTrue`/`isFalse`, `decide` (función), instancias, `decide` (táctica), reflexión, `DecidableEq`, `DecidableLE`, `dite`, `em_dec` | 21.2, en ese orden |
| Coerciones `Bool`↔`Prop`, `instBEqOfDecidableEq`, `LawfulBEq` | 21.3 |
| `simp` y variantes | 21.4 |
| `omega` | 21.5 |
| `grind` | 21.6 |
| Axioma; los tres nombres | 21.7 |
| `a[i]` con prueba, `a[i]'h`, `decreasing_by` | 21.8 |

Tomado del registro: decidible informal y `decide_even` (5.2); nota de 7.4; `termination_by`, `gcdMod` (9.4); `Array`, `a[i]` y su error (10.5); clases, instancias con premisas, `#synth`, `deriving`, `BEq`, `failed to synthesize` (cap. 11); tipos dependientes (16); restricción de eliminación (17.5); igualdad definicional, `bits`, `nomatch`, `Coupon`, `=`/`==`, `LawfulBEq` nombrado (18); tácticas, `of_decide_eq_true` visto en una salida, nombres inaccesibles, `#print axioms` (19); `rw`, `calc`, `have`, `unfold`, convenciones de nombres, `Nat.two_mul`, `square_add`, `propext` heredado (20); «tres axiomas» (15.8).

Dudas honestas:

- **La motivación usa las cuatro tácticas antes de definirlas.** Es deliberado (muestra el objetivo) y el texto lo dice, pero es un uso anterior a la explicación.
- `instance_reducible`, `@[reducible]`, `Sort (max 1 u)`, `nat_lit` y similares aparecen en salidas reales de `#print` sin explicación. El texto comenta solo lo que importa (`decide := decide p && decide q`, `⋯`).
- `Bool.Reflects` se explica leyendo su `match`; la notación `(decide p).Reflects p` con punto sobre un `Bool` no se comenta.
- 21.2 dice que `Decidable p` «contiene más que una prueba de `p ∨ ¬p`» y remite a 17.5; la restricción de eliminación se presentó para `∃`, y su aplicación a `∨` es una extensión que el lector debe hacer.
- La descripción de `omega` («versión simplificada del test omega de Pugh; en la práctica se comporta como un procedimiento de decisión») procede de la documentación de la táctica (la implementación no incluye las «sombras» oscura y gris), no de un experimento. No afirmo completitud.
- La descripción de `grind` (cinco «motores») es una paráfrasis de su documentación, apoyada en las secciones del diagnóstico real (`eqc`, `cases`, `ematch`, `cutsat`, `ring`). «Supone que la meta es falsa» se ve en el estado de fallo (`h_1 : ¬…`, `⊢ False`).
- «`simp` con los lemas de esta forma tiene cuidado y solo los aplica para ordenar los términos» (reescritura ordenada con lemas de permutación): comportamiento documentado; lo ejecutado es que `simp [Nat.add_comm]` cierra el ejemplo.
- «`propext` porque `simp` trabaja convirtiendo la meta en `True`»: explicación plausible del `of_eq_true`/`eq_self` del término, no verificada lema a lema (en `simp_term` el `propext` podría venir de `List.append_nil`).
- «Los dos primeros [axiomas] no alteran el carácter constructivo»: es la postura habitual y la que el plan asigna al capítulo 25; aquí va como afirmación de una frase, sin argumento.
- «Las pruebas se borran al compilar» (21.8): afirmación sobre el compilador, no ejecutada.
- La táctica que cierra `i < a.size` («las hipótesis y algo de aritmética») no se nombra (`get_elem_tactic`) ni se detalla.
- La explicación de por qué `decide` falla con `bits` («el kernel no despliega la recursión bien fundada») repite la de 18.3.

## 2. Lean

Ejecutado con Lean 4.36.0:

- `lake build`: `Build completed successfully (106 jobs)`.
- `lake lean Cap21.lean` y `Cap21_Soluciones.lean`: sin errores ni avisos. `Cap21_Ejercicios.lean`: solo avisos de `sorry`.
- Estados: `cd codigo && lake env lean ../revision/cap21-estados.lean`.
- Mensajes de error: 19 en el capítulo y 7 en las soluciones, cada uno de una ejecución aislada en `Pruebas.lean`. Truncados y avisados en el texto: los dos de «free variables» (sin la línea `Hint`), los de `failed to synthesize` (sin la sugerencia final), el diagnóstico de `grind`.
- `revision/comprobar-bloques.py`: capítulo, 123 de 123; soluciones, 35 de 35.
- `-- VERIFICAR:`: ninguno. Nombres de biblioteca: todos con `#check`, `#print`, `#synth` o uso compilado.
- `sorry`: solo en la plantilla.
- Axiomas: todas las salidas de `#print axioms` del texto son reales. El capítulo llama «constructivas sin discusión» a `swap_term` y `swap_tactic` (sin axiomas) y dice de `swap_simp` (`propext`) que «se puede seguir llamando constructiva, con esa precisión».

## 3. Python y TypeScript

No hay. Se menciona `decide_even` del capítulo 5 y su `Either`.

## 4. Elementos obligatorios

- Motivación: `2 < 3` (indemostrable con lo visto) y `square_add` (demasiado trabajo).
- Ejemplos trabajados: la instancia `IsZero`; el término de `two_lt_three`; `simp` + `omega` sobre longitudes; `gcdMod` con `decreasing_by`; `nth`/`nthOr`/`sumFrom`.
- Advertencias: los cuatro fallos de `decide`; `simp` en medio de una prueba; los tres fallos de `omega`; la caja sobre axiomas; `dne_simp` y `em_grind`.
- Para cada táctica, las tres preguntas (qué resuelve, cuándo falla, qué hay dentro), con párrafo de cierre en negrita.
- Ejercicios: ocho, ★ a ★★★.

## 5. Analogías y resultados formales

Formal: definiciones de `Decidable`, `if` dependiente, `simp`, `omega` (clase de metas), axioma; términos reales de `decide` y `simp`. Analogías/intuiciones: «cajas cerradas» para los átomos de `omega`; «motores» de `grind`; «una tabla de verdad es un procedimiento de decisión». Resultados enunciados sin prueba: Presburger; que `propext` y `Quot.sound` no son clásicos.

## 6. Pasaje más difícil

21.2, de `#print Decidable` a la prueba por reflexión: clase con un campo cuyo tipo depende de otro, instancias que se componen, y un `rfl` que obliga al kernel a ejecutar un programa. Lo he repartido en cuatro subsecciones con una salida real en cada paso. Segundo: 21.7, donde hay que sostener a la vez «los axiomas no hacen falso el teorema» y «sí importan para lo que este libro persigue».

## 7. Markdown

Un `#`; secciones `## 21.N`; sin HTML; bloques etiquetados; cuatro tablas GFM. Longitud: unas 7.400 palabras sin bloques de código (dentro del margen, en la parte alta; es el capítulo con más secciones de la Parte IV).

## 8. `#eval` y `main`

`#eval` solo para mostrar valores (`decide …`, funciones sobre arrays, `gcdMod`); no hay `main`.

## Desviaciones del plan y avisos para capítulos posteriores

- **21.7 no es la «primera aparición» de `#print axioms`** (lo fue 19.9; 20.7 lo usó). Aquí se da la definición de axioma, los tres nombres con una frase cada uno, y los dos ejemplos del encargo: `grind_ex` (igualdad trivial, `Classical.choice`) y `omega_ex` (desigualdad, `propext` y `Quot.sound`).
- **`if h : c`** se introduce en 21.2 (no estaba en ningún plan de sección): lo necesitan `em_dec` y 21.8.
- **`native_decide`** no se menciona. **`simp_all`**, **`by_cases`**, tampoco (este último, cap. 25).
- **`decide` con `bits`** queda resuelto con `simp [bits]`, no con `decide`.
- `square_add` se redefine en `Cap21.lean` (con `grind`); no hay conflicto porque los archivos no se importan.
- Otros archivos tocados: `REGISTRO.md` (9 filas planificadas → 13 `escrito`), `codigo/lakefile.toml`, `README.md`, `revision/PROCEDIMIENTO.md`.

### Hallazgos de v4.36.0

- Ver la viñeta «(cap. 21)» de `PROCEDIMIENTO.md`.
- `#eval Color.red = Color.blue` (una proposición) imprime `false`: `#eval` inserta `decide`.
- `cases Nat.decEq n 0 with | isTrue h => … | isFalse h => …` compila: las alternativas siguen llamándose así.
- `simp?` sobre `(0 :: xs).length > 0` propone `simp only [List.length_cons, gt_iff_lt, Nat.zero_lt_succ]`.
- `omega` sobre `(0 :: xs).length > 0` responde `No usable constraints found`.
- `nth #[10, 20, 30] 1 (by omega)` falla (no conoce el tamaño del literal); `by decide` y `by simp` funcionan.
- El error de `em_dec p` lleva el código `error(lean.synthInstanceFailed)` y otra redacción (`failed to synthesize instance of type class`).

### Para el capítulo 22

- 21.9 cierra con: «Lo que ninguna de estas tácticas hace es inducción… El capítulo 22 le da su táctica».
- Tras `induction`, los casos se podrán cerrar con `simp [f, ih]` y `omega`; el lector ya ha visto ese reparto en el ejercicio 21.6 (`have ih := gauss n; rw [sumTo]; grind`).
- `my_zero_add`, `my_append_nil` (20.4), `gauss` (20.8, 21.6) son las pruebas recursivas que `induction` debe rehacer.

### Para el capítulo 23

- `≤` y `<` siguen sin definición; el lector las maneja con `omega` y con lemas leídos. `Nat.decLe`/`Nat.decLt` están nombrados como procedimientos «escritos a mano en la biblioteca».

### Para el capítulo 24

- Herramientas disponibles para verificar programas: `simp [f]`, `omega`, `grind`, `decide`, accesos `a[i]` con `if h :`, `decreasing_by`. La ordenación del capítulo 10 usa `if x ≤ y` sobre `Nat` (decidible): las hipótesis de las ramas serán `x ≤ y` y `¬x ≤ y`.
- Aviso F9: si el 24 afirma algo sobre el carácter constructivo de una verificación, debe mirar los axiomas; con `omega`/`grind` no saldrá limpio.

### Para el capítulo 25

- Ya dicho: los tres nombres y una frase por axioma; `Classical.choice` «es el que trae la lógica clásica: de él se deduce el tercero excluido»; `propext` y `Quot.sound` «no alteran el carácter constructivo» (sin argumento: el 25 lo debe).
- `em_dec`, `Decidable.em`, `Decidable.byContradiction` están presentados: el 25 puede contrastar directamente con `Classical.em` y `Classical.byContradiction`, y presentar `Classical.propDecidable` como «instancia para todo».
- `dne_simp` y `em_grind` son los ejemplos de automatización que prueba leyes clásicas; 21.7 promete: «El capítulo 25 estudia cuándo [la pérdida] es práctica».
- `by_cases` no se ha presentado.
