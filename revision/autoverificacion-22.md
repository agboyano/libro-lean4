# Autoverificación — Capítulo 22 (Inducción como recursión dependiente)

Archivo de trabajo; no forma parte del libro.

Archivos del capítulo: `22-induccion.md`, `F-soluciones-22.md`, `codigo/Cap22.lean`, `codigo/Cap22_Ejercicios.lean`, `codigo/Cap22_Soluciones.lean`, `revision/cap22-estados.lean`, `revision/cap22-estados-soluciones.lean`.

## 1. Orden de exposición

| Elemento | Sección |
| --- | --- |
| `nat_iter`, `nat_ind`; principio de inducción como teorema | 22.1 |
| recursor, `Nat.rec`, `motive` (del recursor), dos lecturas, reglas, otros recursores | 22.2 |
| `induction … with`, `ih`, `Nat.recAux` | 22.3 |
| inducción sobre listas; `nil`/`cons` como nombres de constructor; elección de variable | 22.4 |
| `generalizing` | 22.5 |
| `Tree.rec`, dos hipótesis; «inducción estructural» | 22.6 |
| `fun_induction`, `f.induct`; inducción fuerte (nombrada) | 22.7 |
| método del lema auxiliar | 22.8 |

Tomado del registro: recursión estructural, `Tree`, `MyList.reverse` con acumulador, comprobación de terminación (cap. 9); `List`, `::` (10); tipos dependientes, predicados (16); restricción de eliminación, `Exists.casesOn` en mensajes (17.5); `Sort` (15.3); prueba recursiva, `motive`, pasos ι, `congrArg` (18); `cases … with`, nombres inaccesibles, `casesOn` en términos (19); `rw [f]`, pruebas recursivas con tácticas, `Nat.add_assoc`, `Nat.mul_add`, `Nat.add_mul` (20); `rfl`, `simp [f, h]`, `omega`, `grind`, `decide`, axiomas (21).

Dudas honestas:

- **La motivación define `sumOdds` y afirma que `simp`, `omega` y `grind` no prueban `sumOdds n = n * n`.** Comprobado: fallan `simp [sumOdds]`, `omega`, `grind` y `grind [sumOdds]`. La afirmación es sobre esta versión.
- En 22.2, `Nat.zero` y `n.succ` aparecen en la salida de `#check` y se glosan en la lista que sigue. `Sort u_1` se apoya en 15.3 con una frase.
- «El kernel solo conoce recursores; las definiciones por ecuaciones se traducen a ellos» y «una recursión es estructural cuando se puede expresar con el recursor»: es la descripción estándar (la traducción pasa por `brecOn`, y la recursión bien fundada por `WellFounded.fix`/`Acc.rec`); no he inspeccionado el término de ninguna definición del capítulo. El «Para profundizar» de 22.7 dice de la recursión bien fundada que es «una aplicación de un principio de ese estilo», deliberadamente vago.
- «`False.elim` y `nomatch` son maneras de escribirlo [`False.rec`]»: no comprobado con `#print`.
- «`Exists.casesOn` es este recursor con otro orden de argumentos»: cierto para todo `casesOn` de un tipo no recursivo; no mostrado.
- En 22.7, la salida de `fun_induction` usa `n.succ.succ`; el texto lo aclara una vez.
- La frase de 22.6 sobre `Expr` («lo usaremos en el capítulo 24») es una promesa; el plan la respalda (24.2, 24.3).
- `Nat.strongRecOn`: `#check` ejecutado, tipo no mostrado.
- `nat_ind` se declara con `theorem` y cuerpo por ecuaciones; `nat_iter`, con `def`. El texto dice «las dos definiciones» y «los cuerpos son idénticos» sin detenerse en la diferencia `def`/`theorem`.

## 2. Lean

Ejecutado con Lean 4.36.0:

- `lake build`: `Build completed successfully (112 jobs)`.
- `lake lean Cap22.lean` y `Cap22_Soluciones.lean`: sin errores ni avisos. `Cap22_Ejercicios.lean`: solo avisos de `sorry` (0 errores).
- Estados: `revision/cap22-estados.lean` y `revision/cap22-estados-soluciones.lean`, que importan `Cap22` y `Cap22_Soluciones` y se ejecutan con `lake env lean` tras `lake build`.
- Mensajes de error: 2 en el capítulo (`Alternative succ has not been provided`; `rfl` en `length_append_wrong`) y 1 en las soluciones, de ejecuciones aisladas en `Pruebas.lean` (con las definiciones necesarias copiadas delante, de ahí los números de línea 12 y 8).
- `revision/comprobar-bloques.py`: capítulo, 93 bloques, 3 no encontrados (dos enunciados escritos a mano y el árbol de dependencias de 22.8); soluciones, 31 de 31.
- `-- VERIFICAR:`: ninguno.
- `sorry`: en la plantilla; uno dentro de un bloque `ERROR ESPERADO` comentado (`length_append_wrong`), que el texto muestra tal cual.
- Axiomas (salidas en el texto): `zero_add` y `Lst.reverse_reverse`, ninguno; `sumOdds_eq` y `Lst.length_append`, `[propext, Quot.sound]` (de `omega`). Además comprobado: `Lst.append_nil`, `Lst.revAcc_eq`, `Tree.mirror_mirror`, ninguno. El texto afirma «la inducción no introduce axiomas» apoyándose en esas salidas.

## 3. Python y TypeScript

No hay.

## 4. Elementos obligatorios

- Motivación: `sumOdds n = n * n`, fuera del alcance de la automatización.
- Ejemplos trabajados: `zero_add` de cuatro maneras (recursiva, `nat_ind`, `Nat.rec`, `induction`); `sumOdds_eq`; `revAcc_eq` (intento fallido y generalización); `reverse_reverse` (22.8, completo, con el intento fallido y el lema).
- Advertencias: variable de inducción equivocada; hipótesis débil; `induction` sin `with`.
- Ejercicios: ocho, ★ a ★★★.

## 5. Analogías y resultados formales

Formal: `nat_ind` (teorema con prueba); definición de recursor; definiciones de las tres tácticas; tipos reales de los recursores. Intuición: «`cases` con memoria»; «tres tiempos»; «no hay un vigilante que observe si tu función acaba». Afirmación fuerte sin prueba en el texto: que recursión estructural = expresable con el recursor.

## 6. Pasaje más difícil

22.2: el `motive` a `Sort u` y la identificación de las dos lecturas. Lo preparan 22.1 (las dos funciones con el mismo cuerpo) y la tabla. Segundo: 22.5, el paso de «hipótesis demasiado débil» a «enunciado más fuerte, más fácil»; se muestra el estado atascado y la hipótesis que haría falta antes de presentar `generalizing`.

## 7. Markdown

Un `#`; secciones `## 22.N`; sin HTML; bloques etiquetados; una tabla; un bloque `text` con un árbol dibujado con caracteres de caja. Longitud: unas 5.200 palabras sin bloques (el capítulo tiene muchos estados de prueba, que no cuentan).

## 8. `#eval` y `main`

`#eval` para mostrar valores de `sumOdds`, `factorial'`, `addRec`, `reverse`, `revAcc`, `halve`, `merge`. Sin `main`.

## Desviaciones del plan y avisos para capítulos posteriores

- **`fun_induction`** estaba «por verificar»: existe en v4.36.0 y se presenta en 22.7 con dos ejemplos.
- **Listas**: funciones propias en `namespace Lst` sobre el `List` de la biblioteca (no `MyList`), para que `simp` no cierre los ejemplos con lemas existentes. `merge` y `Tree.toList` (ejercicio) usan las funciones de la biblioteca.
- **`map`** del plan: `length_map` en el texto, `map_append` y `map_id` en ejercicios.
- **Inducción fuerte**: solo nombrada en un «Para profundizar».
- **C14 cerrada**: 22.2 reformula la restricción de eliminación con el tipo de `Exists.rec`.
- Otros archivos tocados: `REGISTRO.md` (3 filas planificadas → 9 `escrito`), `codigo/lakefile.toml`, `README.md`, `revision/PROCEDIMIENTO.md`.

### Hallazgos de v4.36.0

- Ver la viñeta «(cap. 22)» de `PROCEDIMIENTO.md`.
- `#print Nat.rec` muestra las reglas de cómputo (`rules:`), con `==>`.
- En `induction xs generalizing acc`, `acc` pasa al final del contexto en cada caso.
- `simp [f, ih]` con `ih` sin usar da un aviso del linter (`This simp argument is unused`); en el capítulo no hay ninguno.
- `Tree.height` con `max`: `omega` entiende `max`.

### Para el capítulo 23

- El lector sabe que cada `inductive` genera un recursor con un caso por constructor y que `Exists.rec` y `Or.rec` solo eliminan hacia `Prop`. Un predicado inductivo es «lo mismo con valores en `Prop`»; su recursor da la inducción sobre derivaciones.
- `induction … with` y `cases … with` están presentados con constructores de datos; falta verlos sobre hipótesis (`induction h with`).
- `≤` sigue sin definición (prometida para el 23 en 20.3).
- D7: el predicado se llamará `IsEven`. Atención: el ejercicio 21.3 define `IsEven (n : Nat) : Prop := n % 2 = 0` en `Cap21_Soluciones.lean` y `Cap21_Ejercicios.lean`. No hay conflicto de módulos si `Cap23` no los importa, pero el texto del 23 debe decir que es *otra* definición del mismo concepto (y puede demostrar que coinciden).
- `Expr` del capítulo 13 (D5): el 23 importará `Cap13`. Comprobar que no choca con nombres de la raíz.

### Para el capítulo 24

- Técnicas listas: inducción estructural sobre un tipo propio, `generalizing` (el plan lo pide para la máquina de pila, 24.3), `fun_induction` (útil para `Sorting.insert`, que tiene un `if`), lema auxiliar, `simp [f, ih]` + `omega`.
- 22.6 promete el uso de la inducción sobre `Expr` «en el capítulo 24».

### Para el capítulo 25

- `Nat.rec` y los recursores son parte de la teoría, no axiomas; 22.8 lo dice. `Exists.rec` con `motive` en `Prop` es la pieza que falta para explicar por qué `Classical.choice` no se puede derivar.
