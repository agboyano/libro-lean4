# Autoverificación — Capítulo 7 (Expresiones, funciones y tipos básicos)

Archivo de trabajo; no forma parte del libro.

Entorno de la verificación: Linux x86_64, elan 4.5.0, toolchain `leanprover/lean4:v4.36.0` (Lean 4.36.0, commit 611c117; Lake 5.0.0-src+611c117), Python 3.13.18, mypy 2.3.1, pyright 1.1.414, TypeScript 6.0.2, Node 22. Sin interfaz gráfica.

## 1. Orden de exposición

Términos, símbolos y construcciones nuevos, y dónde se explican:

| Elemento | Sección |
|---|---|
| orden (command), expresión, valor; ausencia de sentencias y de `return` | 7.1 (caja Definición y párrafo siguiente) |
| aplicación por yuxtaposición; precedencia de la aplicación | 7.1, bajo el primer bloque |
| `Nat.succ`, `Nat.gcd`, `max`, `String.length` | 7.1, frase bajo el bloque |
| notación de punto `e.f` = `T.f e`; `(5).succ` | 7.1; origen de los prefijos en 7.8 |
| `def`, `:=`, anotación de tipo, inferencia | 7.2, bajo el primer bloque |
| parámetros `(n : Nat)`, `(a b : Nat)` | 7.2 |
| `→` (`\to`, `->`), `#check (f)` frente a `#check f` | 7.2 |
| `#print`; convención de salidas de varias líneas | 7.2 |
| `Type mismatch` | 7.2, Advertencia |
| `Type` | 7.2, caja Nuevo concepto (C3) |
| `fun x => e`, `=>`, `fun (n : Nat) => …`, `fun a b => …`; apóstrofo en nombres | 7.3 |
| currificación, asociatividad de `→` y de la aplicación, aplicación parcial | 7.3 |
| mensaje `could not synthesize a Repr or ToString instance` | 7.1 (primera aparición, lectura mínima) y 7.3 (Advertencia) |
| `let`, `;`, ocultación | 7.4 |
| `where` | 7.4 |
| `if … then … else`, `else if` | 7.4 |
| `==`, `!=`, `<`, `>`, `<=`, `>=`, `≤`, `≥` | 7.4, bajo `classify` |
| `Bool`, `Prop`, decidible | 7.4, «Qué es exactamente la condición» (C1/F6) |
| `\|>`, `<\|`, `∘` (`\circ`), `(· + 1)` (`\.`) | 7.5 |
| función pura, inmutabilidad, razonamiento ecuacional, evaluación estricta | 7.6 |
| `Nat` (resta truncada, `/ 0`), `Int`, adscripción `(e : T)`, literal polimórfico | 7.7 |
| `Nat.toFloat`, `Int.toNat`, `Int.natAbs`; `OfScientific` (solo leído en un mensaje) | 7.7 |
| `Float`, `Float.sqrt`, `inf`, `NaN`, `min`/`max` | 7.7 |
| `&&`, `\|\|`, `!`; `decide` (solo nombrado, como lo muestra `#check`) | 7.7 (`&&` y `\|\|` se nombran antes, en 7.6, con su significado entre paréntesis y remisión a 7.7) |
| `Char`, `'a'`, `Char.toNat`, `Char.ofNat`, `.isDigit`, `.toUpper` | 7.7 |
| `String`: `.toUpper`, `.push`, `<`, `toString`, escapes | 7.7 |
| `s!"…{e}…"` | 7.7 |
| `Unit`, `()` | 7.7 |
| `namespace … end`, `open`, `def T.f` | 7.8 |
| `section`, `variable` | 7.8 |
| `import` (reglas), `lake lean` | 7.8 |
| `sorry` | 7.9 (C2), antes de los ejercicios |
| `Nat.sub` | Ejercicio 7.4, frase bajo la plantilla |

Del registro se toman: `#eval`, `#check`, comentarios, operadores aritméticos y `++`, `.length`, módulo e `import` mínimo, `Pruebas.lean`, anatomía de un mensaje (cap. 6); tipo función, habitante, trampas (cap. 1); reglas de la implicación, `curry`/`uncurry` como derivaciones, $\top$ (cap. 2); abstracción, β-reducción, currificación, confluencia, estrategia de reducción, tipo unit (cap. 3, que ya figura como `escrito`).

Dudas honestas:

- En la Advertencia de 7.1, el mensaje real contiene `Nat → Nat` antes de que 7.2 explique la flecha. Se añade un paréntesis que dice qué es y dónde se explica.
- En 7.4, la lista de consecuencias cita `Bool` un párrafo antes de presentarlo («el de los booleanos», aclarado en la misma frase).
- `Repr`, `ToString`, `OfScientific` y `decide` aparecen porque están en mensajes o salidas reales; se da una lectura operativa y se remite al 11 o al 21. No se registran como sabidos.
- `&&` y `||` se mencionan en 7.6 (cortocircuito) una sección antes de su ejemplo en 7.7. La mención incluye su significado.
- No se han presentado `=` ni `≠` como operadores (dan `Prop`); el capítulo usa solo `==` y `!=`. `∧`/`∨` tampoco.

## 2. Lean

Ejecutado con Lean 4.36.0:

- `lean Cap07.lean`, `lean Cap07_Ejercicios.lean`, `lean Cap07_Soluciones.lean`: código de salida 0 los tres.
- `lake build` en `codigo/` (roots: `Cap04`, `Cap06`, `Cap06_Ejercicios`, `Cap06_Soluciones`, `Cap07`, `Cap07_Ejercicios`, `Cap07_Soluciones`): `Build completed successfully (16 jobs).` Avisos: uno en `Cap07.lean` (el `sorry` de 7.9) y diez en `Cap07_Ejercicios.lean` (uno por hueco). Ningún error.
- Script propio (directorio temporal) que ejecuta `lean --json` y compara cada comentario de salida con el mensaje real en esa línea: `Cap07.lean`, 124 salidas, 0 discrepancias; `Cap07_Soluciones.lean`, 52 salidas, 0 discrepancias.
- Script propio de coincidencia literal: los 60 bloques `lean` del capítulo están en `Cap07.lean` o `Cap07_Ejercicios.lean`, y los 19 de las soluciones en `Cap07_Soluciones.lean` (tal cual o comentados). `Cap07.lean` y `Cap07_Soluciones.lean` se generan a partir de los `.md` con un script, así que no pueden divergir salvo edición manual posterior.
- Mensajes de error y de aviso (7 bloques `text` en el capítulo, 3 más citados en la prosa, y 1 en las soluciones): cada uno copiado de `lean Pruebas.lean` sobre un archivo mínimo con el contenido que el texto indica; la posición `línea:columna` corresponde a ese archivo. En los archivos de código van comentados bajo `ERROR ESPERADO`.
- `import` (7.8): ejecutado en un proyecto `lake +leanprover/lean4:v4.36.0 new MiProyecto` en el directorio temporal. Comprobado: `lean Pruebas.lean` falla con `unknown module prefix 'MiProyecto'`; `lake lean Pruebas.lean` compila `MiProyecto.Geometry` y responde `12` (la salida del bloque `text` es la real, tras un `lake build` previo, como tendría el lector que viene del capítulo 6); `import` fuera del principio da el mensaje citado; `lake lean` funciona con archivos sin `import`.
- Cambios de v4.36.0: ejecutados `min (0.0 : Float) (-0.0)`, `max (-0.0 : Float) 0.0`, `max 1 (NaN)` y `(-0.0 : Float) < 0.0`; las salidas están en el texto. Para `String`, ejecutados `"abeja" < "zebra"`, `"Zebra" < "abeja"` (en el texto) y, fuera del texto, `"z" < "ñ"` (true), `"ñ" < "o"` (false), `"é" < "z"` (false). Que el orden por bytes UTF-8 coincide con el orden por códigos es lo que dice el encargo y una propiedad conocida de UTF-8; solo se ha comprobado en esos casos.

**No ejecutado:**

- Nada de VS Code. «El aviso aparece subrayado en naranja» (7.9) y «en VS Code no hay que hacer nada especial, porque la extensión trabaja a través de lake» (7.8) se apoyan en el capítulo 6 y en el funcionamiento documentado de la extensión, no en una ejecución.
- La afirmación de que la evaluación es estricta y de que `&&`/`||` cortocircuitan no se demuestra con una ejecución en el texto. Hice una prueba con `dbgTrace` y la retiré: el compilador elimina y reordena cálculos puros (`ignore (loud 7)` no escribe nada; en `loud 1 + loud 2` el segundo mensaje sale antes), de modo que la traza confunde más que aclara. La afirmación se queda como descripción del lenguaje.

`-- VERIFICAR:`: ninguno. Nombres de biblioteca usados, todos compilados: `Nat.succ`, `Nat.gcd`, `Nat.sub`, `Nat.toFloat`, `max`, `min`, `Int.toNat`, `Int.natAbs`, `Float.sqrt`, `Char.toNat`, `Char.ofNat`, `Char.isDigit`, `Char.toUpper`, `String.length`, `String.toUpper`, `String.push`, `toString`. Descartados al probar: `String.get` (obsoleto en 4.36.0), `String.reverse` y `String.trim` (no existen), `String.drop`/`take` (devuelven otra cosa que no se muestra con comillas), `Float.toNat` (no existe).

`sorry`: **hay uno fuera de los ejercicios**, a propósito: `def triple (n : Nat) : Nat := sorry` en 7.9, que es el ejemplo con el que se explica `sorry` (y de donde sale el aviso real). Está sin comentar en `Cap07.lean`, por lo que `lake build` muestra un aviso para ese archivo. Los demás están en `Cap07_Ejercicios.lean`.

## 3. Python y TypeScript

- `mypy --strict cap07.py`: `Success: no issues found in 1 source file`. `pyright cap07.py`: `0 errors, 0 warnings, 0 informations`. Ejecutado con Python 3.13; las salidas de los comentarios coinciden.
- `tsc --strict --noEmit --target es2022 cap07.ts`: sin errores. Compilado y ejecutado con Node; las salidas coinciden.
- Los 3 bloques `python` y los 3 `typescript` del capítulo están literalmente en esos archivos. Los archivos añaden, además de comentarios, la línea `from collections.abc import Callable` (el texto lo avisa), `print(describe(3, 5))` y una sección final con los datos de aritmética citados en la prosa de 7.7 (`-7 // 2`, `7 % -2`, `Math.trunc(-7 / 2)`…), para que queden comprobados.
- No hay `cap07_ejercicios` ni `cap07_soluciones` en Python/TypeScript: los ejercicios son de Lean.

## 4. Elementos obligatorios

- Motivación: «¿puedo sustituir?», con `next_id` en Python y TypeScript, antes de 7.1.
- Ejemplo trabajado completo: «formatear una duración» (`clock`), al final de 7.7, con la comprobación a mano por sustitución.
- Advertencias: `f(x)` (7.1), `Type mismatch` (7.2), función que no se puede mostrar (7.3), aritmética de `Nat` (7.7), literales frente a variables (7.7), `variable` (7.8). Más los errores de `else` y de ramas de distinto tipo en la prosa de 7.4.
- Ejercicios: 9 (7.1–7.9), tres ★, cuatro ★★, dos ★★★, con solución en `F-soluciones-07.md`.
- Obligatorios del encargo: nota de decidibilidad en el primer `if n < m` (7.4, caja de dos frases más remisión al 21); `sorry` (7.9); `Type` mínimo (7.2); salida de cada `#eval`/`#check`/`#print` como comentario.

## 5. Analogías y resultados formales

Analogías o lecturas informales, marcadas: la caja «Intuición (lectura lógica)» de 7.3 (`fun` ↔ introducción de →, aplicación ↔ modus ponens); currificación ↔ `curry`/`uncurry` (7.3); `∘` ↔ transitividad (7.5); `Unit` ↔ $\top$ (7.7, «en la lectura lógica»); `sorry` ↔ las trampas del capítulo 1 (7.9); `let` ↔ `const`; `<|` como paréntesis; la tabla de tipos («correspondencias aproximadas»).

No hay teoremas. El razonamiento ecuacional se presenta expresamente como «descripción de cómo se comporta el lenguaje», no como resultado demostrado; la independencia del orden se relaciona con la confluencia enunciada en el capítulo 3 para el cálculo lambda, sin afirmar que se haya demostrado para Lean. Que una definición con parámetros «es por dentro» un `fun` sí es un hecho comprobado (`#print double`).

## 6. Pasaje más difícil

La currificación (7.3): que `Nat → Nat → Nat` sea `Nat → (Nat → Nat)` y que `add 3` tenga sentido. Se apoya en el capítulo 3 (3.1), se muestra con `add'` escrita con dos `fun`, con la comparación Python/TypeScript y con `#check add 3`. El segundo candidato es «la condición es una `Prop`, no un `Bool`» (7.4): el lector no sabe aún qué es `Prop`, y solo recibe «tipo de los enunciados» y la garantía de que en la Parte II no tendrá que pensar en ello. Ambos son comprensibles sin fuentes externas; el segundo deja una pregunta abierta de forma deliberada (F6).

## 7. Markdown

Comprobado con script: un solo `#`; sin saltos de nivel; todos los bloques cerrados y etiquetados (`lean`, `python`, `typescript`, `bash`, `text`); sin HTML; comillas invertidas equilibradas. Las Advertencias con mensaje de error llevan el bloque `text` dentro de la cita (`> ```text`), que es GFM válido. Enlace a archivo que aún no existe: `21-automatizacion.md` (nombre de PLAN.md).

Extensión: 8.265 palabras quitando solo los bloques de código (cuenta el código en línea, los encabezados, las tablas y los enunciados de los ejercicios); unas 7.800 si además se cuenta cada fragmento de código en línea como una palabra. Está en el límite superior de lo pedido, ligeramente por encima con la primera medida. El capítulo cubre cuatro apartados del encargo; se recortó una vez (de 9.150) y no he encontrado más que quitar sin perder contenido obligatorio.

## 8. `#eval` y `main`

Todos los `#eval`, `#check` y `#print` del texto y de las soluciones llevan su salida como comentario, copiada de la ejecución (comprobación automática del punto 2). Excepciones deliberadas: los doce del ejercicio 7.1, que hay que predecir (salidas en las soluciones), y los `#eval` comentados de las plantillas, que llevan el resultado esperado. No hay programas con `main`: no se modifica hasta el capítulo 12.

## Desviaciones del plan y avisos para capítulos posteriores

- **`#print` pasa de 7.1 a 7.2** (necesita una definición que mostrar) y **la evaluación estricta, de 7.1 a 7.6** (junto a la pureza, que es lo que la hace inobservable). Reflejado en REGISTRO.md.
- **`sorry` aparece una vez en el cuerpo del capítulo (7.9)**, no solo en los ejercicios; ver punto 2.
- **Adelantos, con explicación mínima**: `Prop` como «tipo de las proposiciones» (7.4; el 14 debe explicarlo de verdad); `decide` nombrado al leer una salida de `#check` (7.7); una función que recibe otra (`twice`, 7.3), sin el término «orden superior» ni `map`/`filter`; `Repr`/`ToString`/`OfScientific` como palabras de mensajes de error.
- **No se ha presentado** (queda para quien lo necesite): `=`, `≠`, `∧`, `∨`, `¬` en código; `match`; recursión; listas; `{α}`; `structure`; `Option` (se evitó `String.toNat?`); conversiones de `Float` a enteros; `#eval!`.
- **Capítulo 8**: `#eval` no sabe mostrar funciones ni, previsiblemente, tipos propios sin `deriving Repr`: el lector ya conoce el mensaje `could not synthesize a Repr or ToString instance` (7.1 y 7.3), que es el gancho natural de C4. La notación de punto está explicada como `T.f e` (7.1, 7.8), lista para las proyecciones `p.x`.
- **Capítulo 9**: 7.7 promete que el capítulo 9 explica por qué toda función debe dar resultado para todos sus argumentos (a propósito de `7 / 0 = 0`), y 7.6 que explica la exigencia de terminación. `where` solo se ha usado con funciones auxiliares no recursivas.
- **Capítulo 10**: `twice` y `swapArgs` (ejercicio 7.4) están escritas solo para `Nat`; son buenos candidatos para generalizar con `{α : Type}`. `(· + 1)` y `|>` ya se conocen.
- **Capítulo 11**: quedan pendientes de explicar el mecanismo de los literales (`OfNat`, y por qué `-3` es `Int` sin contexto), la conversión automática `Nat` → `Int` (el texto solo dice que basta la adscripción; la flecha `↑` con que Lean la muestra no aparece en ninguna salida), `toString` y los mensajes `failed to synthesize`.
- **Capítulo 12**: 7.6 promete que los efectos «se declaran en el tipo» (`IO`). No se ha usado `dbgTrace` en el texto.
- **Capítulo 21**: la nota de decidibilidad (7.4) dice que el `if` necesita «un procedimiento que decida, calculando» y que para comparaciones de números, caracteres y cadenas «Lean lo encuentra solo»; 7.7 añade que una proposición decidible se convierte sola en `Bool` y que `#check` lo muestra como `decide (…)`. El 21 debe recoger las dos cosas.
- **Módulos**: el lector tiene ahora `MiProyecto/Geometry.lean` y sabe usar `lake lean Pruebas.lean`. **Hallazgo**: `lean Pruebas.lean` a secas (lo que enseñó el capítulo 6) deja de funcionar en cuanto el archivo importa un módulo del proyecto; a partir de aquí conviene escribir siempre `lake lean`.
- **Hallazgos de la versión**: `Nat.succ(5)` (sin espacio) no es una aplicación; `#check -3` da `Int`; `(k - 5 : Int)` con `k : Nat` da `-3` (la conversión se aplica a `k` antes de restar) mientras que `((k - 5 : Nat) : Int)` da `0`: no está en el texto, pero es una trampa a tener presente si algún capítulo mezcla `Nat` e `Int`. `'ñ'.toUpper` devuelve `'ñ'`: `Char.toUpper` solo trata ASCII (tampoco está en el texto). El error de ramas de distinto tipo en un `if` se titula `Application type mismatch`, no `Type mismatch`.
- **Archivos de código**: `Cap07_Ejercicios.lean` y `Cap07_Soluciones.lean` repiten las definiciones `double`, `square` y `twice` del capítulo (hacen falta para los ejercicios 7.5 y 7.6); es lo único que añaden aparte de comentarios. `cap07.py`/`.ts`: ver punto 3.
- No se ha tocado ningún otro capítulo ni PLAN.md. En `codigo/lakefile.toml` solo se han añadido tres entradas a `roots`. En REGISTRO.md solo se han sustituido las 19 filas planificadas del capítulo 7 por 31 filas `escrito`. PLAN.md (sección 2, capítulo 7) sigue listando `#print` en 7.1; no es un error, solo queda desfasado respecto al texto.
