# Autoverificación — Capítulo 25 (Lógica clásica en Lean)

Archivo de trabajo; no forma parte del libro.

Archivos del capítulo: `25-logica-clasica.md`, `F-soluciones-25.md`, `codigo/Cap25.lean`, `codigo/Cap25_Ejercicios.lean`, `codigo/Cap25_Soluciones.lean`, `revision/cap25-estados.lean`, `revision/cap25-estados-soluciones.lean`.

## 1. Orden de exposición

| Elemento | Sección |
| --- | --- |
| `Classical.em` usado; `dne`; la lista de tres axiomas | 25.1 |
| `axiom`; axioma propio e inconsistente; los tres de la biblioteca | 25.2 |
| `propext`; `funext`; cocientes (nombrados); por qué no son clásicos | 25.3 |
| `Classical.choice`, `choose`, `choose_spec`; Diaconescu | 25.4 |
| `Classical.byContradiction`; `by_cases` general; `not_forall_exists` | 25.5 |
| `Decidable.em` / `Classical.em`; `Classical.propDecidable` | 25.6 |
| `noncomputable`; `open … in` | 25.7 |
| auditoría; `sorryAx`; `native_decide`; tabla de tácticas | 25.8 |
| cuándo importa | 25.9 |

Tomado del registro: capítulo 5 (BHK, tres principios, 5.6), 14.6 (`contrapositive`), 14.8, 15 (`Prop`, irrelevancia, kernel), 17.2, 17.5, 17.6, 17.7, 18 (igualdad, `rfl`, 18.6), 21.2 y 21.7, 23 (`by_cases` decidible), 24.7, 12.8 (borrado de pruebas).

Dudas honestas:

- `noncomputable` se usa en 25.4 (`root`) tres secciones antes de definirse en 25.7. El texto lo avisa («se explica en la sección 25.7; por ahora, léela como lo que dice»). Es la única referencia hacia delante.
- `open Classical in` y `Classical.propDecidable` «como instancia de último recurso»: en core es `scoped instance (priority := low)`; no se comprobó con `#print` el atributo, solo el comportamiento (el `if` pasa la elaboración con `open Classical in` y no sin él).
- «De `propext` y `Quot.sound` solos no se deduce `p ∨ ¬p`»: resultado metateórico conocido, no comprobable en Lean; el texto lo dice así. Tampoco es comprobable «se conocen modelos en los que valen».
- «Mathlib no añade ningún axioma»: conocimiento general, no comprobado aquí (no hay Mathlib instalado todavía).
- Diaconescu, 1975: fecha de memoria (Goodman y Myhill dieron en 1978 la versión para teoría de conjuntos; no se cita).
- El bosquejo «Para profundizar» de `funext` desde cocientes está escrito de memoria de la prueba de la biblioteca; no se reproduce el término.
- La prueba `em_diaconescu` es una adaptación de `Classical.em` de la biblioteca; compila. El texto no la recorre: solo los cuatro pasos.
- «Hay teorías de tipos más recientes en las que estos dos principios son teoremas con contenido computacional» (teoría cúbica): sin nombre ni cita.
- 25.9, último párrafo: se afirma que la prueba de $\sqrt2^{\sqrt2}$ «se puede escribir tal cual» en Lean. Cierto con Mathlib; no se ha escrito. El capítulo 26 podría hacerlo o enlazarlo.
- La tabla táctica → axiomas es una observación (lo dice el texto). La fila de `rw` («los del lema») no se ha contrastado con un caso en que `rw` añada algo por sí mismo.
- `lt_succ_hand … := h` funciona por la definición de `Nat.lt`; el texto lo explica en un paréntesis, sin haberse presentado antes esa definición.

## 2. Lean

Ejecutado con Lean 4.36.0:

- `lake build`: `Build completed successfully (130 jobs)`.
- `lake lean Cap25.lean`: sin errores; un aviso de `sorry` (el de `hole`, a propósito). `Cap25_Soluciones.lean`: sin errores ni avisos. `Cap25_Ejercicios.lean`: solo avisos de `sorry`.
- Mensajes de error: 6 en el capítulo y 2 en las soluciones, todos de ejecuciones aisladas en `Pruebas.lean` (sin imports). El de `Exists.casesOn` y el de `Or.casesOn` están recortados a las dos primeras líneas; el texto lo dice.
- `revision/comprobar-bloques.py`: capítulo (con `Cap25.lean` y `Cap25_Ejercicios.lean`), 57 bloques, 0 sin encontrar; soluciones, 21 bloques, 0 sin encontrar.
- Todas las salidas de `#print axioms`, `#check` y `#print` son de la ejecución real. Nota: los axiomas propios salen sin prefijo (`[myEm]`, `[bad]`).

## 3. Python y TypeScript

No hay.

## 4. Elementos obligatorios

- Motivación: las cuatro veces que el libro tropezó con la frontera (5, 14.8, 17.7, 21.7).
- Ejemplos trabajados: `dne`; `and_comm_eq`; `zero_add_fun` (con el intento fallido por `rfl`); `root`; los cuatro pasos de Diaconescu; `not_forall_exists`; `dne_dec`/`dne_cl`; `indicator` (tres fallos seguidos); `half`.
- Recuadros: Definición (`axiom`, `propext`, `funext`, `Classical.choice`, `by_cases` general, `noncomputable`), Teorema (Diaconescu), Intuición (decidir/saber), Advertencia (no juzgar por el aspecto), Para profundizar (`funext` desde cocientes).
- Ejercicios: ocho, ★ a ★★★.

## 5. Analogías y resultados formales

Formal: todo lo que lleva `theorem`, comprobado. Metateórico y marcado como tal: independencia del tercero excluido respecto de `propext`/`Quot.sound`. Intuición: «poder averiguar / solo saber»; «la elección es una función y no puede responder distinto sobre argumentos iguales».

## 6. Pasaje más difícil

25.4, el paso 3 de Diaconescu. Se da en prosa, con un párrafo aparte que dice dónde está el truco y para qué sirve cada axioma. El término completo queda en el archivo.

## 7. Markdown

Un `#`; secciones `## 25.N`; sin HTML; bloques etiquetados (`lean`, `text`); cuatro tablas; dos listas numeradas sin bloques dentro. Longitud: unas 6.300 palabras sin bloques.

## 8. `#eval` y `main`

Dos `#eval` que funcionan (`indicatorDec`, `half`) y uno que falla a propósito (`indicator`). Sin `main`.

## Desviaciones del plan y avisos para capítulos posteriores

- `by_cases` no se presenta como nuevo (lo hizo 23.8): aquí se da el caso general, en un recuadro «Definición (`by_cases`, caso general)».
- `Classical.em` se usa en 25.1, antes de la fila del plan (25.4), porque es lo que el lector espera ver primero; 25.4 explica de dónde sale.
- Añadidos no previstos en el plan: cocientes (dos párrafos, solo para explicar `Quot.sound`), `Classical.choose`/`choose_spec`, `Classical.propDecidable`, `open … in`, `native_decide` (solo nombrada, con la recomendación de no usarla).
- `by_contra` no existe en core v4.36.0 (`unknown tactic`): queda para el capítulo 26, como dice el plan.
- Otros archivos tocados: `REGISTRO.md` (6 filas planificadas → 11 `escrito`), `codigo/lakefile.toml`, `README.md`, `revision/PROCEDIMIENTO.md`.

## Para el capítulo 26

- El lector ya sabe leer `[propext, Classical.choice, Quot.sound]`; Mathlib lo mostrará casi siempre. Basta remitir a 25.8.
- Presentar `by_contra` y `push_neg` como comodidades sobre `Classical.byContradiction` y `Classical.not_forall`; rehacer `not_forall_exists` con ellas es un buen primer ejemplo.
- 25.3 nombró los multiconjuntos como cociente de listas por `Perm`; 24 anunció `List.Perm`; 23 anunció `Even` frente a `IsEven`. 25.9 dejó abierta la prueba de $\sqrt2^{\sqrt2}$ en Lean.
- `noncomputable` aparecerá en Mathlib (`Real`): remitir a 25.7.
- Mathlib no está instalado: hay que crear `codigo-mathlib/` (o aplicar el plan alternativo D10 si la descarga no es posible).
