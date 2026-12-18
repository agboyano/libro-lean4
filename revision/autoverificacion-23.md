# Autoverificación — Capítulo 23 (Proposiciones definidas inductivamente)

Archivo de trabajo; no forma parte del libro.

Archivos del capítulo: `23-predicados-inductivos.md`, `F-soluciones-23.md`, `codigo/Cap23.lean`, `codigo/Cap23_Ejercicios.lean`, `codigo/Cap23_Soluciones.lean`, `revision/cap23-estados.lean`, `revision/cap23-estados-soluciones.lean`.

## 1. Orden de exposición

| Elemento | Sección |
| --- | --- |
| predicado inductivo; constructores como reglas | 23.1 |
| derivación; función frente a predicado | 23.2 |
| inducción sobre la derivación; inversión | 23.3 |
| parámetro e índice (definición completa); recursor con índices | 23.4 |
| `Nat.le`, `Le`; cierre reflexivo-transitivo `Star` | 23.5 |
| conectivas como inductivos; eliminación = recursor | 23.6 |
| semántica de paso grande, `BigStep` | 23.7 |
| `cases h : e with`; `by_cases`; teorema de equivalencia | 23.8 |

Tomado del registro: reglas de inferencia y el ejemplo de los pares (2.2), búsqueda de abajo arriba (2.6), reglas ∨I/∨E (2.4); `Except`, `>>=`, `do` (12); `Expr`, `Env`, `eval`, `sample`, `sampleEnv` (13); conectivas como tipos, `And` estructura (14.3); familias inductivas (16.1); `∃`, restricción de eliminación, eliminación de singleton (17); `Eq` como familia, `MyEq`, `(motive := …)` como argumento con nombre (18.2, 18.4); `apply`, `constructor`, `cases … with`, `obtain`, `intro ⟨a, b⟩` (19); `rw … at`, `have`, `subst` (20); `decide`, `Decidable`, `simp [..] at`, `omega` (21); recursores, `induction … with`, `generalizing`, `fun_induction` (22).

Dudas honestas:

- **`by_cases` se adelanta al capítulo 25** (el plan lo sitúa en 25.5). Se presenta en un recuadro «Nuevo concepto», restringido a proposiciones decidibles y remitiendo al 25 para el caso general. Alternativas descartadas: `split at h` (táctica nueva también, y deja nombres inaccesibles) y `cases` sobre `decide (y = 0)` (oscuro). Comprobado que con `y = 0` sobre `Int` no añade axiomas. El capítulo 25 debe retomarlo, no presentarlo como nuevo.
- **`cases hv : e with`** es sintaxis nueva; se explica en el caso `var` de 23.8, después del bloque en que aparece (el bloque de la prueba completa es largo: la explicación llega unas cuarenta líneas más abajo). Es el punto más débil respecto a «justo debajo del bloque».
- En 23.8, `simp [bind, Except.bind, hy]` nombra `bind` y `Except.bind` como lemas a desplegar. `Except.bind` está en el registro (12.3); que `>>=` sea `bind` también (12.4).
- «`m ≤ n` sobre `Nat` es notación para `Nat.le m n`»: pasa por la instancia `LE Nat`; el texto lo simplifica.
- «`Nat.le_trans`, `Nat.le_refl`… son teoremas demostrados así»: afirmación general, no comprobada lema a lema.
- El bloque que cita `inductive Expr` (23.7) es una copia literal de `Cap13.lean` (sin la línea `deriving`), marcada como cita en el texto.
- La notación $\rho \vdash e \Downarrow v$ y $a \to^{*} c$ se introduce en el momento de usarla, con su lectura.
- `a✝.add b✝` en los estados: glosado la primera vez.
- 23.6 afirma que `→`, `∀`, `¬`, `↔` son las únicas piezas fuera de la tabla. `↔` es una estructura (`Iff`), así que en rigor también es «inductive»; el texto dice que «se define con las demás», lo cual es cierto de su contenido pero no de su declaración. Aceptable; si un revisor lo marca, añadir `Iff` a la tabla.
- El párrafo final sobre `propext` en `cases` con literales numéricos: hecho observado (`#print axioms`), causa no investigada; el texto dice «detalle de la implementación».

## 2. Lean

Ejecutado con Lean 4.36.0:

- `lake build`: `Build completed successfully (118 jobs)`.
- `lake -q lean Cap23.lean` y `Cap23_Soluciones.lean`: sin errores ni avisos. `Cap23_Ejercicios.lean`: solo avisos de `sorry`.
- Estados: `revision/cap23-estados.lean` y `revision/cap23-estados-soluciones.lean` (importan `Cap23` / `Cap23_Soluciones`; ejecutar con `lake env lean` tras `lake build`).
- Mensajes de error: 2 en el capítulo (`failed to synthesize Decidable (IsEven 4)`; `Index in target's type is not a variable`) y 1 en las soluciones (`unsolved goals` en `¬ Le (n + 1) n`), de ejecuciones aisladas en `Pruebas.lean` con las definiciones necesarias copiadas delante.
- `revision/comprobar-bloques.py`: capítulo, 96 bloques, 1 no encontrado (el enunciado `BigStep env e v ↔ eval env e = .ok v`, escrito a mano); soluciones, 30 de 30.
- `sorry`: plantilla de ejercicios; dos dentro del bloque `ERROR ESPERADO` de la advertencia de 23.3.
- Axiomas (en el texto): `isEven_four`, `IsEven.add`, `Le.trans`, ninguno; `not_isEven_one`, `bigStep_iff_eval`, `[propext]`. En las soluciones: `bigStep_det` ninguno, `bigStep_deterministic` `[propext]`. Comprobado además: `not_le_one_zero`, `le_of_star` ninguno; `IsEven.exists_double` `[propext, Quot.sound]` (por `omega`; no se cita).

## 3. Python y TypeScript

No hay.

## 4. Elementos obligatorios

- Motivación: definir qué significa «`e` vale `v`» sin referirse a un programa.
- Ejemplos trabajados: `IsEven` (derivación, inducción, inversión, equivalencia con `isEven`); `Le.trans`; `Star.trans`; `bigStep_iff_eval` completo, caso a caso con estados.
- Advertencias: `induction` con índice no variable. Nuevo concepto: `by_cases`.
- Ejercicios: ocho, ★ a ★★★.

## 5. Analogías y resultados formales

Formal: definiciones de predicado inductivo, inducción sobre derivaciones, inversión, parámetro/índice, cierre reflexivo-transitivo, semántica de paso grande; todos los teoremas, comprobados. Intuición: «un manual del lenguaje»; «una cadena de pasos es una lista»; «la vara de medir más sencilla que lo medido». El texto delimita lo que `bigStep_iff_eval` no afirma (errores).

## 6. Pasaje más difícil

23.8, la dirección `eval → BigStep`: inducción sobre `e` con `generalizing`, análisis de `eval env a` guardando la ecuación, e inversión de igualdades entre `Except`. Se trata con cuatro casos explicados por separado y ocho estados. Segundo: 23.4 (`cases` sobre `MyEq` hace desaparecer `b`).

## 7. Markdown

Un `#`; secciones `## 23.N`; sin HTML; bloques etiquetados; tres tablas; cinco fórmulas en `$$…$$` con `\frac`. Dos bloques de código dentro de citas (`>`), que el comprobador localiza. Longitud: unas 6.800 palabras sin bloques.

## 8. `#eval` y `main`

Un `#eval` (`isEven 4`). Sin `main`.

## Desviaciones del plan y avisos para capítulos posteriores

- `by_cases` adelantado (ver punto 1).
- La transitividad de `≤` y el cierre se tratan con copias propias (`Le`, `Star`), y `le_iff` las une con `Nat.le`.
- `Star` añade el paso por delante (`step : r a b → Star r b c → Star r a c`). El capítulo 24 puede usarlo para la máquina de pila tal cual.
- La semántica no tiene reglas de error; el texto lo dice y lo deja abierto.
- Otros archivos tocados: `REGISTRO.md` (4 filas planificadas → 9 `escrito`), `codigo/lakefile.toml`, `README.md`, `revision/PROCEDIMIENTO.md`.

### Para el capítulo 24

- Disponible con `import Cap23`: todo `Cap13` (`simplify`, `mkAdd`…, `compile`, `step`, `run`, `evalCompiled`) más `BigStep`, `bigStep_iff_eval`, `Star`.
- Técnica establecida para razonar sobre `eval`: `rw [eval] at h`, `cases ha : eval env a with`, `rw [ha] at h`, `cases h`. Para metas: `rw [eval, iha, ihb]; rfl`. Con `if`: `simp [bind, Except.bind, hy]`. Evitar `simp [eval]` a secas (convierte `>>=` con `pure` en `<$>`).
- Promesas pendientes del 13: propiedades 1–3 de 13.8 «sin cambiar una línea»; explicar por qué hay que demostrar la versión con pila cualquiera; por qué `e * 0 → 0` rompería la prueba.
- 23.7 dice: «El capítulo 24 usará esa idea [paso pequeño + `Star`] con la máquina de pila». Si el 24 no define una relación de paso para la máquina, suavizar esa frase del 23 no es posible (capítulo cerrado): conviene que el 24 la honre, aunque sea en una subsección breve o un ejercicio.
- 22.6 prometió inducción sobre `Expr` «en el capítulo 24» (ya se ha usado aquí, en `bigStep_of_eval`).

### Para el capítulo 25

- `by_cases` ya está presentado para proposiciones decidibles; falta el caso general (`Classical.em`, `Classical.propDecidable`) y `#print axioms` de un `by_cases` sobre una proposición no decidible.
- `propext` aparece en pruebas sin `simp` (inversiones con literales). El argumento de 21.7 («`propext` y `Quot.sound` no son clásicos») sigue pendiente.
- 23.6 deja dicho que la eliminación de cada conectiva es su recursor, y que `Or.rec`/`Exists.rec` solo van a `Prop`: base para explicar por qué `Classical.choice` no es derivable y para Diaconescu.

### Para el capítulo 26

- `IsEven` propio frente a `Even` de Mathlib: 23.1 avisa de que Mathlib lo define «de otra manera» (`∃ r, n = r + r`); el 26 puede mostrarlo y relacionarlo con `IsEven.exists_double`.
