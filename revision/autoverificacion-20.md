# Autoverificación — Capítulo 20 (Reescritura y cálculo)

Archivo de trabajo; no forma parte del libro.

Archivos del capítulo: `20-reescritura-y-calculo.md`, `F-soluciones-20.md`, `codigo/Cap20.lean`, `codigo/Cap20_Ejercicios.lean`, `codigo/Cap20_Soluciones.lean`, `revision/cap20-estados.lean`.

## 1. Orden de exposición

| Elemento | Sección |
| --- | --- |
| `rw [h]` (primer uso) | Motivación, con una frase («busca `a` en la meta y lo cambia por `b`»); definición en caja en 20.1 |
| `rw [h₁, h₂]`, `←`, `at`, `at … ⊢`; lemas con `∀` como reglas; `rewrite`; `Eq.mpr` | 20.1 (`rewrite`, en 20.2, al leer el primer mensaje) |
| Mensajes de `rw`; `motive is not type correct` | 20.2 |
| `calc` con `by` en los pasos; `≤`/`<` en `calc`; `Trans` (nombrada) | 20.3 |
| `have`, `this`, `show` | 20.4 |
| `unfold`, `rw [f]`, `subst`, `congr` | 20.5 |
| Convenciones de nombres; `exact?` | 20.6 |
| `square_add` | 20.7 |

Tomado del registro: `congrArg`, `.symm`, `(a + ·)`, `calc` en modo término, `motive`, `▸`, igualdad definicional y paso δ, `match h with | rfl` (cap. 18); `Nat.add` recursivo en el segundo argumento y `rfl` con variables (16.5); `≤`, `<`, `Nat.le_trans`, `Nat.le_succ` como lemas leídos (16.6, 17.2); `Vec`, `Vec.toList` (16.3); `have` en modo término (14.10); `let` (7.4); `List` y sus funciones (cap. 10); estado de prueba, `apply`, `exact`, `constructor`, `·`, unificación (cap. 19); `#print axioms` (19.9); `propext` nombrado (18.8); «tres axiomas» (15.8).

Dudas honestas:

- La motivación usa `Nat.add_assoc` y `Nat.add_comm` en un `calc` de términos antes de su `#check` en 20.1. El capítulo 18 mostró `Nat.add_comm` con `#check`; `Nat.add_assoc` no consta en el registro como mostrado. La motivación da su enunciado en un paréntesis y remite a 20.1. Es el punto más débil del orden.
- `n.succ` aparece en la salida de `#check Nat.le_succ`, con la aclaración «(`n.succ` es `n + 1`)».
- `Nat.two_mul` se usa en 20.4 (con `show`) antes de su `#check` en 20.6; el texto da su enunciado en el sitio.
- En 20.3 se afirma que «`<` con `≤` da `<`» y que no se encadenan `≤` y `≥`: lo primero está ejecutado; lo segundo no.
- «Pasa el ratón por encima de la expresión en el Infoview: resalta las subexpresiones» y «el autocompletado lista los nombres con su tipo» describen el editor y no se han ejecutado en esta sesión.
- «El `rfl` de `rw` es una versión barata»: descripción informal de `rfl` con transparencia reducida. Observado: no cierra `b + 0 = b`, sí cierra `2 * 2 * n = 4 * n`. El texto dice «casi sin calcular», que es vago a propósito.
- La explicación de `motive is not type correct` afirma que `rw` encuentra `0 + n` en el argumento implícito de `v.toList`; lo confirma el `motive` del mensaje (`fun _a => v.toList.length = …` con `Vec α _a` esperado), no una inspección del término.
- `5 - a` como ejemplo de operación que invierte el orden usa la resta de `Nat` sin más explicación.

## 2. Lean

Ejecutado con Lean 4.36.0:

- `lake build`: `Build completed successfully (100 jobs)`, con `Cap20`, `Cap20_Ejercicios`, `Cap20_Soluciones` en `roots`.
- `lake lean Cap20.lean` y `Cap20_Soluciones.lean`: sin errores ni avisos. `Cap20_Ejercicios.lean`: solo avisos de `sorry`.
- Estados: `cd codigo && lake env lean ../revision/cap20-estados.lean`.
- Mensajes de error: 8 en el capítulo y 3 en la solución 20.4, cada uno ejecutado solo en un `Pruebas.lean`. El de `motive is not type correct` se reproduce truncado, y el texto lo dice; el segundo de 20.2 se muestra sin el estado final.
- `revision/comprobar-bloques.py`: capítulo, 82 bloques, 2 no encontrados (el tipo `(a + a = c + c) = (b + b = c + c)`, que está comprobado con un `example` en `Cap20.lean`, y el enunciado de `square_add` escrito como texto); soluciones, 44 de 44.
- `-- VERIFICAR:`: ninguno. Todos los nombres de biblioteca del texto tienen `#check` o uso compilado.
- `sorry`: solo en la plantilla.
- Axiomas: `add_right_comm` ninguno; `square_add` y `gauss`, `[propext]`, vía `Nat.add_mul`. El texto no llama constructiva a ninguna prueba y muestra estas tres salidas.

## 3. Python y TypeScript

No hay.

## 4. Elementos obligatorios

- Motivación: el cálculo de tres pasos en modo término, con sus tres decisiones por línea.
- Ejemplos trabajados: `add_right_comm` (20.1, y como `calc` en 20.3); `my_zero_add` (20.4); `square_add` en dos versiones (20.7).
- Advertencias: los cinco errores de 20.2, la caja sobre paréntesis, `show` que no dice la verdad, `subst` sin variable.
- Ejercicios: ocho, ★ a ★★★, con solución.

## 5. Analogías y resultados formales

Formal: la definición de `rw`, `have`, `show`; el término de `two_steps` (salida real). Analogías: «`rw` es `▸` con mejores modales»; «`have` es una variable local». Simplificación consciente: «sustituye todas las apariciones de `l`» es exacto solo una vez fijada la instancia, y el texto lo precisa en «Lemas generales».

## 6. Pasaje más difícil

«Qué hace `rw` por debajo» (20.1): igualdad entre proposiciones y `Eq.mpr`. Se apoya en `congrArg` y en el `motive` del 18, y se desglosa en tres pasos numerados. Segundo: el último `rw` de la primera versión de `square_add`, que el propio texto señala como poco transparente.

## 7. Markdown

Un `#`; secciones `## 20.N`; sin HTML; bloques etiquetados; dos fórmulas en `$$ … $$` con `aligned`; un bloque `lean` dentro de una caja (`> ```lean`), con el mismo formato que ya usan los capítulos 10 y 19. Enlaces a capítulos 21, 22, 23, 25, 26 solo como menciones, sin enlace.

Longitud: unas 5.750 palabras sin bloques de código.

## 8. `#eval` y `main`

No aplica.

## Desviaciones del plan y avisos para capítulos posteriores

- **`exact?` adelantado** del capítulo 26, en una caja «Para profundizar» con un ejemplo. La fila del 26 sigue planificada.
- **`congr`** va en 20.5 (el plan la nombraba en el resumen, sin sección).
- **Pruebas recursivas con `show` + `rw`** añadidas en 20.4: preparan `induction` (cap. 22) y dan uso real a `show`.
- **Desigualdades**: `≤` y `<` siguen siendo relaciones opacas. Se añaden como leídos `Nat.add_le_add_left/right` y `Nat.le_of_lt`.
- **Axiomas**: 20.7 muestra `propext` heredado de `Nat.add_mul`. Refuerza la decisión de 19.9 y deja al 21 la parte de «la automatización introduce axiomas».
- Otros archivos tocados: `REGISTRO.md` (3 filas planificadas → 8 `escrito`), `codigo/lakefile.toml`, `README.md`, `revision/PROCEDIMIENTO.md`.

### Hallazgos de v4.36.0

- Ver la viñeta «(cap. 20)» de `PROCEDIMIENTO.md`.
- `rw [Nat.add_assoc, Nat.add_comm, Nat.add_assoc]` sobre `a + b + c = a + c + b` falla (el `add_comm` sin argumentos toma la suma exterior); con `Nat.add_comm b c` funciona.
- `subst h` con `h : b = a + 1` elimina `b` (sustituye la variable esté en el lado que esté).
- `congr` sin número cierra `f (a + 1) = f (b + 1)` usando `h : a = b`.
- `calc` con un primer paso `<` y meta `≤`: `'calc' expression has type a < c + 1 but is expected to have type a ≤ c + 1`.
- `unknown tactic` para `nth_rw` y `ring`: no están en el núcleo.

### Para el capítulo 21

- `rfl` como táctica sigue sin presentarse; el lector escribe `exact rfl`, y sabe que `rw` «intenta `rfl`».
- `simp` está nombrada dos veces como salida a `motive is not type correct` y nada más. Buen punto de entrada: `square_add` con `simp`/`omega` frente a las cinco líneas de `calc`; y `Nat.add_assoc` tres veces «a ver si coinciden» como lo que `simp` hace de forma sistemática.
- `omega` resuelve todas las desigualdades de 20.3 y del ejercicio 20.5.
- 20.7 promete: «El capítulo 21 volverá sobre esto» (axiomas heredados).
- El ejercicio 20.7 dice que `2 * 2` y `4` «son el mismo número y `rfl` lo ve»: enlaza con `decide`.

### Para el capítulo 22

- El esquema recursivo con tácticas está en 20.4 (`my_zero_add`, `my_append_nil`) y en el ejercicio 20.8 (`gauss`), con la frase «El capítulo 22 convertirá este esquema en una táctica, `induction`».
- `rw [f]` con funciones por casos está presentado (`rw [sumTo]`).

### Para el capítulo 23

- 20.3 promete la definición de `≤` «en el capítulo 23».

### Para el capítulo 26

- `exact?` ya ha salido. Las convenciones de nombres de 20.6 son las de Mathlib; el 26 puede ampliarlas sin repetirlas.
