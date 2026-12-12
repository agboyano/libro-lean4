# Autoverificación — Capítulo 10 (Polimorfismo y funciones de orden superior)

Archivo de trabajo; no forma parte del libro.

Entorno de la verificación: Linux x86_64, elan 4.5.0, toolchain `leanprover/lean4:v4.36.0`, Python 3.13, mypy 2.3.1, pyright 1.1.414, TypeScript 6.0.2, Node 22. Sin interfaz gráfica.

## 1. Orden de exposición

Términos, símbolos y construcciones nuevos, y dónde se explican:

| Elemento | Sección |
|---|---|
| polimorfismo, definición genérica; el tipo como argumento `(α : Type)`; letras griegas | 10.1, «El tipo como argumento» (caja «Definición») |
| tipo `(α : Type) → α → α` | 10.1, solo leído, con remisión a 4.2 y al capítulo 16 |
| argumento implícito `{α : Type}` | 10.1, caja «Nuevo concepto» tras el primer bloque que lo usa |
| `@f`, `f (α := T)` | 10.1, caja «Nuevo concepto» tras el bloque |
| variable de tipo sin declarar | 10.1, advertencia |
| tipo genérico, `inductive T (α : Type)`, `Type → Type` | 10.2 |
| `don't know how to synthesize implicit argument`, `?m.2` | 10.2, advertencia |
| `Option`, `none`, `some`, `?` en los nombres, `getD`, `map`, `isSome`, `String.toNat?` | 10.2 |
| `Type u_1` | 10.2, un párrafo («léelo como `Type`»; capítulo 15) |
| `Prod`, `×`, `(a, b)`, `.1`, `.2`, `.fst`, `.snd`, `let (q, r) := …` | 10.2 |
| `Sum`, `⊕`, `.inl`, `.inr` | 10.2 |
| `List`, `[]`, `::`, literales, patrones; funciones de biblioteca; `l[i]?` | 10.3 |
| función de orden superior; predicado; `map`, `filter`, `foldl`, `foldr`, `all`, `any`, `find?`; `\|>.` | 10.4 |
| `[BEq α]` | 10.4, solo mostrado en un tipo, como gancho del capítulo 11 |
| `Array`, `#[…]`, `size`, `push`, `toList`, `toArray`, `map`, `filter`, `foldl` | 10.5 |
| `a[i]?`, `a[i]!`, `a[i]`; pánico; `!` en los nombres; `Inhabited` (nombrado) | 10.5 |
| `Sorting.insert`, `Sorting.insertionSort`, `insertBy`, `insertionSortBy`, `List.mergeSort` | 10.6 |
| lectura lógica del polimorfismo | 10.7, caja «Intuición» |

Del registro se toman: `def`, `fun`, `let`, `where`, `if`, currificación, `(· + 1)`, `|>`, `twice`, `Type` (mínimo), decidibilidad (mínimo), notación de punto, `namespace`, `s!"…"` (cap. 7); `structure`, `inductive`, `match`, `⟨…⟩`, `MyList`, `Tree`, `NatAndString`, `NatOrString`, `Impossible`, `nomatch`, `deriving Repr`, `BEq` como nombre, `Missing cases` (cap. 8); definiciones por ecuaciones, recursión estructural, acumulador y `go`, `termination_by`, `=` en condiciones, lectura de mensajes con `⊢`, `collatzFuel` (cap. 9); genéricos de Python/TS, firma como enunciado, `pick_left`/`pick_right`, `converse` (cap. 1); esquema (2.2); productos y sumas (cap. 3); unión con y sin etiqueta (4.5), catálogo de pruebas de lo falso (4.6), tipo función dependiente y ∀ ↔ Π (4.2, mínimo), vista previa de `swap` (4.8).

Dudas honestas:

- **Las cajas de `{α : Type}` y de `@` van justo después del bloque que las usa**, no antes (mismo patrón que `bits` en 9.4 y `deriving Repr` en 8.1).
- **`describeHead` (10.2) y los ejemplos posteriores usan `none`/`some` sin punto en patrones**, contra la convención del capítulo 8 («siempre `.constructor` en patrones»). Es correcto (la biblioteca exporta esos dos nombres) y la caja de `Option` lo dice. Para `Sum` y para los tipos propios se mantiene el punto.
- **«Predicado» se define aquí como función `α → Bool`**. El registro reserva la palabra para `α → Prop` en 16.4. El capítulo 16 tendrá que distinguirlos (en REGISTRO.md queda como «predicado (booleano)»).
- **`List.contains` se usa en 10.3** (sobre `List Nat`) antes de que 10.4 señale que necesita `==`. Funciona sin que el lector tenga que saber por qué, y 10.4 lo recoge expresamente.
- **`a[i]?.getD 0`** (10.5) combina dos notaciones sin comentario sobre la precedencia; se lee `(a[i]?).getD 0`.
- En 10.4 se dice «en la sección 7.7 vimos que una proposición decidible se convierte sola en `Bool`» para justificar `(· > 3)` como predicado booleano; es lo que dice la fila de 7.7 del registro.
- El mensaje de `a[i]` contiene `have`, `'Panic'` y `a[i]'h`: se leen operativamente, y el texto dice que las sugerencias primera y cuarta piden una demostración que aún no sabemos escribir.
- 10.7 no usa `Prop`, `theorem`, `∀` ni `∧` en código. Usa las palabras «proposición» y «para todo» en prosa, y remite a 14 y 16.

## 2. Lean

- `lake build` en `codigo/` con `Cap10`, `Cap10_Ejercicios` y `Cap10_Soluciones` añadidos a `roots`: `Build completed successfully (34 jobs)`.
- Script de salidas (`lean --json`, comparación línea a línea de cada `#eval`/`#check` con su comentario): `Cap10.lean`, 135 órdenes, 0 errores, 0 avisos, 134 coincidencias; la que el script marca es el `#eval` de cuatro líneas con `|>.` de 10.4, cuya salida (`165`, correcta) va comentada tras la última línea y el script la busca tras la primera. `Cap10_Soluciones.lean`: 54 órdenes, 0 discrepancias, 0 errores, 0 avisos.
- `lean Cap10_Ejercicios.lean`: 27 avisos `declaration uses sorry`, las seis salidas del ejercicio 10.6 y nada más.
- `sorry` solo en `Cap10_Ejercicios.lean` y en los enunciados. Ningún `-- VERIFICAR:`. Sin tácticas, sin `theorem`, sin `Prop`, sin `[…]` de instancia en código propio, sin `do`/`for`, sin `Type u` en código propio.
- Nombres de biblioteca, todos comprobados con `#check @…` en v4.36.0 antes de usarlos: `List.map`, `List.filter`, `List.foldl`, `List.foldr`, `List.length`, `List.reverse`, `List.head?`, `List.getLast?`, `List.take`, `List.drop`, `List.isEmpty`, `List.contains`, `List.zip`, `List.range`, `List.replicate`, `List.all`, `List.any`, `List.find?`, `List.toArray`, `List.mergeSort`, `List.lookup` (solo nombrado en el ejercicio 10.3), `Array.push`, `Array.size`, `Array.map`, `Array.filter`, `Array.foldl`, `Array.toList`, `Option.getD`, `Option.map`, `Option.isSome`, `Prod.mk`, `Prod.fst`, `Prod.snd`, `Sum.inl`, `Sum.inr`, `String.toNat?`, `String.toUpper`, `String.append`, `Nat.sub`, `Nat.add`. No existen en esta versión (no se usan): `List.join` (ahora `List.flatten`), `List.enum` (ahora `List.zipIdx`), `Array.mkArray` (ahora `Array.replicate`).
- **Choque de nombres comprobado**: `#check @insert` responde `@insert : {α : outParam (Type u_1)} → {γ : Type u_2} → [self : Insert α γ] → α → γ → γ` (existe en la raíz), y `#check @List.insert` también existe. Por eso `insert` e `insertionSort` van en `namespace Sorting`. `swap`, `compose`, `curry`, `uncurry`, `identity`, `twice` no existen en la raíz; `Prod.swap`, `Sum.swap`, `Function.curry` y `Function.comp` sí, con prefijo.
- Las declaraciones «en esencia» de `Option`, `Prod`, `Sum` y `List` de 10.2 y 10.3 compilan en `Cap10.lean` dentro de `namespace Sketch`. Son simplificaciones (sin universos, y con nombres de argumento propios: la biblioteca llama `val` al dato de `some`).
- Mensajes de error (bloques `text`): `MyList.nil` sin tipo, `def empty : MyList`, `nth` con `a[i]`, `converse`, `unwrap`, y en las soluciones `Missing cases: (Sum.inr _)`; cada uno copiado de `lean Pruebas.lean` sobre un archivo mínimo, enteros. Citados en línea, sin bloque: `Application type mismatch` (lista mixta), `Type mismatch` (`def first : Nat := oneTwoThree.head?`), `failed to synthesize instance of type class Inhabited α` (se omite la línea `Hint`), `Missing cases: []`. Todos reproducidos.
- **`#eval scores[7]!`**: ejecutado. Escribe en la salida de errores `Error: index out of bounds` y una traza (103 líneas en total, con rutas de la máquina) y en la salida normal `0`; el proceso `lean` termina con código 0. En `Cap10.lean` va comentado, con la marca `PÁNICO ESPERADO`, para no ensuciar `lake build`.
- Comprobado fuera del texto: `import Cap10` desde otro archivo funciona, y `example : Sorting.insertionSort [2, 1] = [1, 2] := rfl` se acepta; también `rfl` para las dos ecuaciones de `insert` y la de `insertionSort (x :: xs)`, `simp [Sorting.insert]`, y una prueba por `induction` de `(insert x l).length = l.length + 1`. `#print axioms Sorting.insertionSort`: `does not depend on any axioms`. Nada de esto está en el capítulo.
- Script de coincidencia literal: los 82 bloques de `10-polimorfismo.md` y los 18 de `F-soluciones-10.md` aparecen literalmente (descomentados o comentados) en los archivos de `codigo/`. Los dos cálculos a mano (`foldList`, `insertionSort [3, 1, 2]`) están en `Cap10.lean` como comentario «Cálculo a mano»; no son salidas de Lean.
- No se afirma que nada sea constructivo.

## 3. Python y TypeScript

- `mypy --strict cap10.py`: `Success: no issues found in 1 source file`. `pyright cap10.py`: `0 errors, 0 warnings, 0 informations`. Ejecutado con `python3`: las salidas coinciden con los comentarios.
- `tsc --strict --noEmit --target es2022 cap10.ts`: sin errores. Ejecutado con `node --experimental-strip-types`: las salidas coinciden.
- Errores esperados, comentados en los archivos y reproducidos descomentándolos: `head([1, 2, 3]) + 1` da en mypy `Unsupported operand types for + ("None" and "int")  [operator]`, en pyright `Operator "+" not supported for "None" (reportOptionalOperand)` y en tsc `error TS2532: Object is possibly 'undefined'.` El capítulo solo dice que «mypy y tsc rechazan» esa expresión, sin citar el mensaje.
- `const ghost: number = scores[7];` pasa `tsc --strict` y vale `undefined` al ejecutar: comprobado. No se menciona la opción `noUncheckedIndexedAccess`, que lo corregiría.
- No hay archivos `_ejercicios`/`_soluciones` en Python ni TypeScript: todos los ejercicios son de Lean.

## 4. Elementos obligatorios

- Motivación: `StringList` y su `length`, copia literal de las de `MyList`; `shout` y `exclaim`, el mismo recorrido dos veces.
- Ejemplo trabajado completo: ordenación por inserción (10.6), con cálculo paso a paso, lo que Lean garantiza y lo que no, y la versión genérica.
- Advertencias: variable de tipo sin declarar (10.1); cuando Lean no puede deducir un implícito (10.2); `a[i]!` necesita un valor de relleno (10.5).
- Ejercicios: 8 (uno ★, seis ★★, uno ★★★), con solución en `F-soluciones-10.md` y `Cap10_Soluciones.lean`.
- Promesas cumplidas: lista genérica y lista de la biblioteca (8.5 → 10.2, 10.3); tipo para resultados que pueden faltar (8.5, 9.3, 9.5 → 10.2; `collatzSteps?` en el ejercicio 10.2); `NatAndString`/`NatOrString` como casos de `Prod`/`Sum` (8.7 → 10.2); `twice` y `swapArgs` genéricas (7 → 10.1 y ejercicio 10.1); el término de `swap` como programa ejecutable (4.8 → 10.7); ordenación «con otro algoritmo» para el 24 (9.2 → 10.6).
- Comparaciones con Python y TypeScript: genéricos (10.1), `T | None` (10.2), tuplas (10.2, en prosa), `map`/`filter`/`reduce` (10.4), acceso a arrays (10.5), `sorted(key=…)`/`sort` (10.6).

## 5. Analogías y resultados formales

- Marcada como «Intuición»: función polimórfica ↔ prueba para toda proposición (10.7), con la salvedad expresa de que `α` y `β` son tipos de datos y no proposiciones, y remisión a 14 y 16.
- Argumentos informales, presentados como tales: «una función genérica no puede preguntar qué tipo le ha tocado» y, en la solución 10.1, que el tipo de `constant` tiene una sola función total. Son parametricidad, que el capítulo 1 dejó fuera del libro; no se demuestra. Que `converse` y `unwrap` no tengan implementación se apoya en un intento fallido cada una y en la frase «cualquier otro fallará», que es una afirmación sin prueba formal en el texto.
- Descripciones del lenguaje o de la implementación, no teoremas: `push` modifica en su sitio un array que nadie más usa (no lo he medido; es el comportamiento documentado de Lean); `a[i]!` «para la lógica es sencillamente `0`» (apoyado en el experimento del pánico, no en una prueba); `Array` «guarda sus elementos en posiciones contiguas».
- Coste cuadrático de la ordenación por inserción: argumento informal, sin medición.
- La tabla de 10.7 tiene tres filas que son la correspondencia de la Parte I y una cuarta (`{α : Type} → …` ↔ «para toda $A$») que el texto llama «anuncio».

## 6. Pasaje más difícil

10.1, el paso de `identityOf (α : Type)` a su tipo `(α : Type) → α → α`: es la primera vez que un tipo es un argumento y que una flecha lleva nombre. Se sostiene con dos `#eval`, la lectura «dame un tipo; te devuelvo una función» y la comparación con `[A]`/`<A>`. El segundo candidato es 10.5, `a[i]` con prueba: el lector ve por primera vez que una función pide una demostración como argumento y no puede dársela; el texto lo dice así y lo deja como deuda. Ambos son comprensibles sin fuentes externas. El tercero, `foldl` con un acumulador de tipo distinto al de los elementos, se apoya en el cálculo a mano y en el bucle de Python.

## 7. Markdown

Un solo `#`; secciones `## 10.1`–`## 10.7` con `###` debajo, sin saltos; sin HTML (los únicos `<` fuera de bloques están dentro de código en línea: `<A, B>`, `<A>`, `identity<number>(5)`); 82 bloques, todos cerrados y con etiqueta `lean`, `python`, `typescript` o `text`. 7.385 palabras sin contar los bloques de código (contando ejercicios, resumen, tablas y lista de conceptos): dentro del límite, cerca del máximo.

## 8. `#eval` y `main`

Todos los `#eval` y `#check` muestran su salida en un comentario, en la misma línea o debajo. Los de las plantillas van comentados con su salida esperada, salvo los seis del ejercicio 10.6, que el lector debe predecir (sus salidas están en las soluciones). No hay programas con `main`.

## Desviaciones del plan y avisos para capítulos posteriores

- **`insert` e `insertionSort` están en `namespace Sorting`**: sus nombres completos son `Sorting.insert` y `Sorting.insertionSort`. Motivo: `insert` existe en la raíz de la biblioteca (`Insert.insert`).
- **`Tree α` y `MyList α` genéricos sustituyen en `Cap10.lean` a los monomórficos del capítulo 8.** Los capítulos posteriores que hablen de `MyList` o `Tree` deben decir cuál usan.
- **Se añade a 10.2 la generalización `MyList α`/`Tree α`** (el plan la daba por supuesta en 10.2–10.3) y **a 10.6 la versión genérica `insertionSortBy`**. `Prod`/`Sum` genéricos se presentan en 10.2 como dice el plan.
- **`foldr` se presenta** (10.4), aunque el plan solo citaba `foldl`: hace falta para decir que `insertionSort` es un `foldr`.
- **No presentado** (queda para quien lo necesite): `Option.bind` y encadenar varios `Option` (es el arranque del capítulo 12, y no se ha tocado: la «escalera de `match`» sigue intacta como motivación); `if let`; `fun | pat => …` (sí `fun (a, b) x => …` en una solución); `List.head!`, `List.head` con prueba; `List.sum`, `List.zipWith`, `List.filterMap`, `List.flatten`; `Array.set!`, `Array.pop`, `Array.range`, `Array.qsort`; `Unit ⊕ α`; `Empty` (el tipo vacío de la biblioteca: se sigue usando `Impossible`); `Function.comp` con ese nombre; subíndices `xs[i]` sobre listas sin `?`.
- **Hallazgo.** `autoImplicit` está activo por omisión en v4.36.0 fuera de Mathlib: un nombre de tipo desconocido se convierte en variable de tipo implícita (con universo `Sort u_1`). Cualquier errata en un nombre de tipo dentro de una cabecera produce una definición genérica en vez de un error. El capítulo lo avisa sin nombrar la opción.
- **Hallazgo.** `#print Option`, `#print Prod`, `#print List` muestran universos (`Option.{u} : Type u → Type u`); por eso el capítulo no usa `#print` sobre tipos de la biblioteca y da declaraciones simplificadas. `#check (Option)` responde `Option : Type u_1 → Type u_1`.
- **Hallazgo.** Con notación de punto dentro de un `fun` pasado a `foldl` (`fun t x => t.insertBy lt x`, valor inicial `.leaf`), Lean no conoce todavía el tipo de `t` y falla (`Invalid field notation: Type of t is not known`). Hay que usar el nombre completo (`Tree.insertBy lt x t`, `Tree.leaf`). Contado en la solución 10.5.
- **Hallazgo.** `#eval scores[1]` (índice literal sobre una constante) se acepta: Lean prueba la cota solo. `#eval scores[7]` y `a[i]` con `i` variable dan `failed to prove index is valid`.
- **Hallazgo.** `"1_000".toNat?` es `some 1000` y `" 42".toNat?` es `none` (no está en el texto).

### Para el capítulo 11

- Ganchos dejados expresamente: (1) `containsBy` e `insertionSortBy` reciben la comparación a mano, y 10.6 termina con «será el primer problema del capítulo 11»; (2) 10.4 muestra `@List.contains : {α : Type u_1} → [BEq α] → List α → α → Bool` y dice que el argumento entre corchetes «es la comparación, y Lean lo busca y lo pasa él solo»; (3) 10.5 nombra `Inhabited` como «la capacidad de un tipo de aportar un valor por omisión», con el mensaje `failed to synthesize instance of type class Inhabited α` para `def firstOf {α : Type} (a : Array α) : α := a[0]!`; (4) la solución 10.5 dice que «la idea de `map` no es exclusiva de las listas, y el capítulo 12 le pondrá nombre».
- El lector ya sabe leer `#check @f` y distinguir `{…}` de `(…)`; `[…]` es lo único nuevo.
- `deriving Repr` sobre `MyList (α : Type)` y `Tree (α : Type)` funciona y se ha usado sin comentario: la instancia derivada es `@instReprMyList : {α : Type} → [Repr α] → Repr (MyList α)` (comprobado), buen ejemplo para 11.5.
- `insertionSortBy (· ≤ ·)` y `(· ≥ ·)` funcionan con `Nat` y también con `String` (`insertionSortBy (· ≤ ·) ["b", "a"]` da `["a", "b"]`; comprobado, no está en el texto). `List.mergeSort` toma la comparación como argumento opcional.
- No se ha explicado cómo `#eval` muestra pares, listas, `Option` o arrays (lo hace con `Repr`), ni por qué `primes.contains 5` no pide nada.

### Para el capítulo 14

- 10.7 deja en `namespace CurryHoward` (no `CH`, para no chocar con el del capítulo 14): `swap : α × β → β × α` (con el mismo cuerpo `fun p => ⟨p.2, p.1⟩` que la vista previa de 4.8), `orSwap`, `modusPonens`, `curry`; el ejercicio 10.8 añade `uncurry`, `distribute`, `orElim` y `fromImpossible`. `compose` está en la raíz (10.1), con el orden de argumentos de la Parte I (`compose f g` aplica primero `f`).
- El capítulo no usa `Prop`. Dice que el 14 «escribirá estos mismos términos con proposiciones de verdad en lugar de `Type`»: el 14 puede abrir cambiando `{α β : Type}` por `{p q : Prop}` y `×` por `∧` en `CurryHoward.swap`.
- La negación, `contrapositive` y `excluded_middle` no se han tocado. `absurd` aparece solo como `fromImpossible` en el ejercicio 10.8.
- El lector conoce `{…}`, `@`, `Prod`, `Sum`, `(a, b)`, `.1`/`.2`, `.inl`/`.inr`: sirven tal cual para `And` y `Or`.
- 10.7 dice que el «para todo» es «un argumento de la función» y que el capítulo 16 lo mostrará; el 14 puede apoyarse en ello para leer `theorem swap {p q : Prop} : …`.

### Para el capítulo 24

- Definiciones a verificar, en `codigo/Cap10.lean` (se importan con `import Cap10`; comprobado):

```lean
namespace Sorting

def insert (x : Nat) : List Nat → List Nat
  | [] => [x]
  | y :: ys => if x ≤ y then x :: y :: ys else y :: insert x ys

def insertionSort : List Nat → List Nat
  | [] => []
  | x :: xs => insert x (insertionSort xs)

end Sorting
```

- Las dos son estructurales y se despliegan por cálculo: `rfl` prueba sus ecuaciones, `simp [Sorting.insert]` funciona y una inducción sobre la lista con `split` en el `if` cierra `(Sorting.insert x l).length = l.length + 1` (probado fuera del texto). No dependen de axiomas.
- La condición es `x ≤ y` (proposición decidible sobre `Nat`), no `Nat.ble`.
- Lo que 10.6 promete al capítulo 24, literalmente: «creemos tres cosas: que `insert` conserva el orden de una lista ordenada, que `insertionSort` devuelve una lista ordenada, y que esa lista tiene los mismos elementos que la original, cada uno las mismas veces. […] En el capítulo 24 las enunciaremos en Lean y las demostraremos para todas las listas, sobre estas mismas dos definiciones». El ejercicio 10.7 define comprobadores booleanos `isSorted`, `count` y `sortsCorrectly` (solo en `Cap10_Soluciones.lean`, no en `Cap10.lean`), y su solución dice que probar con ejemplos no demuestra nada.
- `import Cap10` trae además a la raíz: `StringList`, `identityOf`, `identity`, `twice`, `compose`, `typo`, `MyList`, `Tree`, `oneTwoThree`, `greetings`, `wordTree`, `describeHead`, `safeDiv`, `readings`, `divMod`, `describeDivision`, `parseOrKeep`, `describe`, `primes`, `words`, `sumList`, `firstTwo`, `doubleAll`, `lengths`, `mapList`, `filterList`, `productList`, `foldList`, `containsBy`, `scores`, `squares`, `indexOf`, `insertBy`, `insertionSortBy`, y los espacios de nombres `Sketch` (con `Sketch.Option`, `Sketch.Prod`, `Sketch.Sum`, `Sketch.List`) y `CurryHoward`. Si `Cap13.lean` o `Cap23.lean` definen en la raíz alguno de esos nombres (los más probables: `Tree`, `describe`, `words`), importarlos junto con `Cap10` fallará; en ese caso conviene que el 24 repita las dos definiciones de `Sorting` en vez de importar, o que el capítulo 13 use un espacio de nombres.
- `Cap10.lean` imprime 135 salidas al compilarse; no contiene `#eval` que entren en pánico ni recursiones profundas. `Sorting.insertionSort` no es recursiva de cola: no la evalúes sobre listas de cientos de miles de elementos.

No se ha tocado ningún otro capítulo ni PLAN.md. En `codigo/lakefile.toml` solo se han añadido tres entradas al final de `roots`. En REGISTRO.md solo se han sustituido las 7 filas planificadas del capítulo 10 por 19 filas `escrito`.
