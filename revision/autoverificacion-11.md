# Autoverificación — Capítulo 11 (Clases de tipos)

Archivo de trabajo; no forma parte del libro.

Entorno de la verificación: Linux x86_64, elan 4.5.0, toolchain `leanprover/lean4:v4.36.0` (`Lean (version 4.36.0, …, Release)`), Python 3.13.18, mypy 2.3.1, pyright 1.1.414, TypeScript 6.0.2, Node 22. Sin interfaz gráfica.

## 1. Orden de exposición

Términos, símbolos y construcciones nuevos, y dónde se explican:

| Elemento | Sección |
|---|---|
| sobrecarga (overloading) | Motivación, tras el bloque de los cuatro `==` |
| tabla de operaciones a mano: `MonoidOps`, `combineAllWith`; «monoide» | 11.1 (solo usa `structure` genérica, del 10) |
| `class`, método; `instance … where`, `instance : C T := …` | 11.2, dos cajas «Definición» y el párrafo siguiente |
| `#print` sobre una clase; `[self : Monoid α]` en el tipo de un método | 11.2, «Una clase es una estructura…» |
| `#synth`; nombre `instMonoidNat`; `@[instance_reducible]` en la salida de `#print` | 11.2, en la frase que precede al bloque y en el paréntesis que lo sigue |
| argumento de instancia `[C α]`, `[inst : C α]` | 11.3, caja «Nuevo concepto» tras el primer bloque que lo usa |
| resolución de instancias; lectura de `failed to synthesize instance of type class`; `typeclass instance problem is stuck` | 11.3, texto y advertencia |
| `BEq`, `beq`; `.{u}`/`Type u` en `#print BEq`; campo con parámetros `beq a b := …` | 11.4 «`BEq`» |
| `Add`, `HAdd`, `?m.4`, `instHAdd`; tabla de operadores (`Sub`, `Mul`, `Div`, `Mod`, `Neg`, `Append`, `LT`, `LE`) | 11.4 «`Add`…» |
| `ToString`, `Repr`, `repr`; regla de `#eval` | 11.4 «`ToString` y `Repr`» |
| `Ord`, `compare`, `Ordering`, `.lt`/`.eq`/`.gt`, `Ordering.isLE`; `insertOrd`, `sortOrd`; `ltOfOrd`, `leOfOrd`; `Decidable` (nombrada) | 11.4 «`Ord`» |
| `OfNat`, `OfNat.ofNat`, `instOfNatNat`; instancia por omisión; `Neg.neg 3`; `OfScientific` (ya visto en un mensaje de 7.7) | 11.4 «`OfNat`» |
| coerción, `↑` | 11.4 «`OfNat`», último párrafo |
| `Inhabited`, `default`; `firstOf`, `firstOr` | 11.4 «`Inhabited`» |
| instancia con argumentos de instancia; `instMonoidProd`, `instReprList`, `instBEqProd`, `instInhabitedProd`; `Tree.beq` | 11.5 |
| patrón variable `other` en un `match` | 11.5, paréntesis bajo la instancia `Ord (α × β)` |
| lectura lógica (instancia ↔ regla, resolución ↔ búsqueda) | 11.5, caja «Intuición» |
| `deriving` completo; `Hashable` (nombrada); `No deriving handlers…` | 11.6 |
| `Protocol`, `Self`, `[T: Combinable]` (Python); `interface`, `implements`, `T extends …` (TypeScript) | 11.7, explicados en la frase que sigue a cada bloque |
| coherencia; tipo envoltorio `Product` | 11.7 «Tercera diferencia» |

Tomado del registro: `structure`, `{ x := … }`, proyecciones y `#print` (8.1, 7.2); `deriving`, `deriving instance … for` (8.6); `{α : Type}`, `@f`, `(α := T)`, `Type u_1` (10.1–10.2); `Option`, `×`, `List`, `Array`, `a[i]!`, `List.map`, `List.contains`, `head?`, `getD` (10.2–10.5); definición por ecuaciones con varios patrones (9.1); `let (a, b) := …` (10.2); adscripción, literales polimórficos, `toString`, `s!` (7.7); nota de decidibilidad (7.4); `partial` (9.5); `Impossible`, `nomatch` (8.7); `?m.N` como hueco (10.2).

Puntos donde el orden está más justo:

- La tabla de operadores de 11.4 nombra `Ord`, `ToString`, `OfNat` e `Inhabited` antes de sus subsecciones; la frase que la introduce avisa de que esas filas se explican después.
- `(n : Nat) → OfNat Nat n` (tipo de `instOfNatNat`) es una flecha con nombre: se lee en la misma frase («para cada natural `n`…»), apoyándose en la lectura de 10.1.
- `Decidable` aparece en un mensaje de error real y se explica en el párrafo siguiente con lo que el lector sabe de 7.4; no se usa en ningún bloque de código.
- `Neg.neg 3` y `HAdd.hAdd x y` aparecen solo en prosa, como el desazucarado de `-3` y `x + y`.
- En los ejercicios: `Enumerable.values (α := α)` usa `(α := T)` de 10.1 aplicado a un método (el enunciado lo dice).

## 2. Lean

- Compilados con `lean` y con `lake build` (v4.36.0): `Cap11.lean`, `Cap11_Ejercicios.lean`, `Cap11_Soluciones.lean`. `lake build` de todo el proyecto: `Build completed successfully (46 jobs)` (incluye los módulos `Cap14*` que otra persona añadió a `roots` mientras tanto). Avisos: solo `declaration uses sorry` en `Cap11_Ejercicios.lean` (31, uno por hueco). `Cap11.lean` y `Cap11_Soluciones.lean` compilan sin avisos.
- Salidas: un script compara, con `lean --json`, la salida real de cada `#eval`/`#check`/`#print`/`#synth` con el comentario que la acompaña: 102 órdenes en `Cap11.lean` y 55 en `Cap11_Soluciones.lean`, 0 discrepancias.
- Mensajes de error: los siete bloques `text` con mensajes de Lean vienen de ejecuciones reales en un `Pruebas.lean` mínimo (las definiciones necesarias y la línea que falla); línea y columna son las de ese archivo. En `Cap11.lean` van comentados tras `ERROR ESPERADO`. Los mensajes citados solo en prosa también se ejecutaron: `HAdd Money Money ?m.4`, `ToString Money`, `Inhabited α`, `Neg Nat`, `typeclass instance problem is stuck`.
- Coincidencia texto–código: un script comprueba que cada bloque `lean`/`python`/`typescript` del `.md` aparece literalmente (o comentado línea a línea) en su archivo: 62 bloques del capítulo y 11 de las soluciones, 0 ausentes.
- `-- VERIFICAR:`: ninguno. `sorry`: solo en `Cap11_Ejercicios.lean`.
- Nombres de biblioteca usados, todos comprobados con `#check`/`#print`/`#synth`: `BEq`, `BEq.beq`, `Add`, `HAdd`, `instHAdd`, `Sub`, `Mul`, `Div`, `Mod`, `Neg`, `Append`, `LT`, `LE`, `Ord`, `compare`, `Ordering`, `Ordering.isLE`, `ltOfOrd`, `leOfOrd`, `ToString`, `toString`, `Repr`, `repr`, `OfNat`, `OfNat.ofNat`, `instOfNatNat`, `OfScientific`, `Inhabited`, `default`, `Hashable`, `Decidable`, `instReprList`, `instBEqProd`, `instInhabitedProd`, `List.instBEq`. Las instancias por omisión se comprobaron en el código fuente de la toolchain (`Init/Prelude.lean`: `@[default_instance 100] instOfNatNat`; `Init/Data/Int/Basic.lean`: `@[default_instance mid] instNegInt`; `Init/Data/OfScientific.lean`: `@[default_instance mid+1]` para `Float`).
- No comprobado ejecutando: nada del código. Afirmaciones en prosa sin ejecución directa: que la resolución «busca en una tabla» (descripción simplificada del algoritmo real, que usa un índice y vuelta atrás) y que una segunda instancia gana «por ser la más reciente» (comprobado con dos casos: `Monoid Nat` duplicada y las instancias (c)/(d) del ejercicio 11.8; no he leído la regla de prioridades completa).

## 3. Python y TypeScript

- `cap11.py`: `mypy --strict` → `Success: no issues found in 1 source file`; `pyright` → `0 errors, 0 warnings, 0 informations`; ejecutado con Python 3.13.18, salidas iguales a los comentarios.
- `cap11.ts`: `tsc --strict --noEmit --target es2022` sin errores; ejecutado con `node --experimental-strip-types`, salidas iguales a los comentarios. (La clase `Money` declara el campo aparte porque Node, en ese modo, no admite propiedades de parámetro.)
- Los tres bloques que fallan a propósito van comentados con `ERROR ESPERADO` y el mensaje real: `combine_all([1, 2, 3], 0)` (mypy `[type-var]`; pyright resumido), `sum(bill)` (mypy `[arg-type]` y el `TypeError` de la ejecución), `combineAllOf([1, 2, 3], 0)` (tsc `TS2322`).
- No hay ejercicios de Python ni de TypeScript, así que no hay `cap11_ejercicios.*`.

## 4. Elementos obligatorios

- Motivación: «Motivación: la igualdad de siempre» (el `(· == ·)` de `containsBy`, la sobrecarga de `==`, los tres errores con `Money`).
- Ejemplo trabajado completo: 11.5, «Ejemplo trabajado: la cuenta de una cafetería». El tipo `Money` recorre además toda la sección 11.4.
- Advertencia de errores comunes: 11.3, «el corchete olvidado» (tres mensajes y su remedio). Otros mensajes reales interpretados en el texto: `Monoid Bool` (11.3), `Decidable (x ≤ y)` y `OfNat Money 5` (11.4), `Ord (String × Nat)` (11.5), `No deriving handlers` (11.6).
- Ejercicios: 8 (dos ★, cinco ★★, uno ★★★), con solución en `F-soluciones-11.md` y `Cap11_Soluciones.lean`.
- Longitud: unas 7.700 palabras sin código (contando enunciados de ejercicios).

## 5. Analogías y resultados formales

- Definiciones (exactas): clase = estructura declarada con `class`; instancia = valor apuntado en la tabla; argumento de instancia. Se muestran con `#print Monoid`, `#print instMonoidNat` y el paso explícito con `@`.
- Hechos de la versión, marcados como tales: la regla de `#eval` (`Repr`, luego `ToString`, luego derivación sobre la marcha) y la ausencia de `Ord (α × β)` se dicen «de la versión 4.36.0».
- Analogías, marcadas: la caja «Intuición» de 11.2 (una clase es un servicio de búsqueda sobre estructuras); la caja «Intuición» de 11.5 (instancias como reglas, resolución como búsqueda de una prueba: «es una manera de leer, no un teorema»); la comparación de 11.7, que empieza diciendo «es una analogía, y se rompe en tres sitios».
- Simplificación consciente: «tabla de instancias» y «busca una instancia de ese tipo» describen la resolución sin vuelta atrás, prioridades ni `outParam`.
- No se afirma que ninguna prueba sea constructiva (no hay pruebas).

## 6. Pasaje más difícil

`OfNat` (11.4): una clase con un parámetro que es un número, un método sin argumentos, las instancias por omisión y el desazucarado de `-3`, todo en una página. Se apoya en `Monoid.empty` (el método sin argumentos ya visto en 11.2) y en mensajes reales. Creo que es comprensible sin fuentes externas, pero es el punto donde un revisor debería fijarse. El segundo candidato es la resolución recursiva de 11.5, que se hace explícita escribiendo a mano `@instMonoidProd Nat String instMonoidNat instMonoidString`.

## 7. Markdown

Comprobado con un script: sin HTML; un solo `#`; secciones `## 11.1`–`## 11.7` y subsecciones `###` sin saltos; 70 bloques de código, todos cerrados y con etiqueta (`lean`, `python`, `typescript`, `text`); cajas como citas con etiqueta en negrita; enlaces relativos a archivos que existen o están planificados con ese nombre en PLAN.md (`12-efectos.md`, `21-automatizacion.md`).

## 8. Parte II

Cada `#eval`, `#check`, `#print` y `#synth` del texto lleva su salida como comentario, comprobada automáticamente (punto 2). El capítulo no tiene programas con `main`.

## Desviaciones del plan y avisos para capítulos posteriores

- **Secciones.** 11.1 no se limita a plantear el problema: construye la «tabla de operaciones» a mano (`MonoidOps`), de modo que 11.2 solo cambia `structure` por `class`. El plan ponía `a[i]!` e `Inhabited` en 11.6; están en 11.4, junto a la clase, y 11.6 se queda en «`deriving`, de nuevo». Las coerciones se tratan en versión mínima dentro de 11.4 (`↑`, sin nombrar `Coe`). `#synth` se introduce (no estaba en el plan); `inferInstance` no.
- **La clase propia es `Monoid`** (`empty`, `combine`), con instancias para `Nat` (suma), `String`, `Money`, `α × β` y `Product`. Se eligió porque tiene un método sin argumentos, que es lo que un protocolo de Python no puede expresar.
- **La ordenación con clases** se llama `insertOrd`/`sortOrd` (`[Ord α]`, condición `(compare x y).isLE`). `Sorting.insert` y `Sorting.insertionSort` no se han tocado; `Cap11.lean` no importa `Cap10`.
- **El último bloque de `Cap11.lean` declara una segunda instancia `Monoid Nat`** (producto) para mostrar la falta de coherencia. Quien importe `Cap11` obtendrá `combineAll [2, 3, 4] = 24`. No conviene importar `Cap11` desde otro capítulo; si hiciera falta, hay que quitar o aislar ese bloque (y el texto de 11.7).
- **`import Cap11` trae a la raíz**: `primes`, `words`, `containsBy`, `Money`, `coffee`, `toast`, `MonoidOps`, `natSum`, `stringConcat`, `combineAllWith`, `Monoid`, `combineAll`, `elem`, `insertOrd`, `sortOrd`, `count`, `firstOf`, `firstOr`, `Tree`, `Tree.beq`, `wordTree`, `order`, `receipt`, `Priority`, `Version`, `MyList`, `Product`, y una instancia global `Ord (α × β)`. Varios chocan con `Cap10` (`primes`, `words`, `containsBy`, `Tree`, `MyList`, `wordTree`).
- **No presentado** (queda para quien lo necesite): `inferInstance`; `Coe` y coerciones propias; `outParam`; métodos con implementación por omisión; `class … extends`; clases con leyes (solo anunciado: «campos cuyo tipo es un enunciado»); `instance (priority := …)`, `local instance`, instancias con nombre; `open Monoid`; `Functor`, `Monad` y cualquier clase sobre `Type → Type` (solo la frase final de 11.7); `Hashable` más allá del nombre; `DecidableEq`; `Max`/`Min` como clases; `Ordering.then`; `compareOfLessAndEq`; `deriving Nonempty`.
- **Hallazgos de v4.36.0.**
  - Un `def` de nivel superior cuyo tipo es una clase (`def natProduct : Monoid Nat := …`) compila con un aviso: «Definition … of class type is semireducible … consider marking this definition with `@[instance_reducible]`». En `codigo/` se evita: las instancias alternativas se pasan en línea (`@combineAll Nat { empty := 1, combine := (· * ·) } …`) o se declaran con `instance`.
  - `#eval` elige `Repr` antes que `ToString`, y `ToString` antes que la derivación automática de `Repr`. Con `Money` sin instancias muestra `{ cents := 150 }`; con solo `ToString`, `1,50 €`; con las dos, `{ cents := 150 }`.
  - El núcleo no registra `Ord (α × β)` (`lexOrd` es un `def`, no una instancia), ni `Ord Float`, ni ninguna instancia `Inhabited (α ⊕ β)` (`Sum.inhabitedLeft` es un `def`). Sí: `Ord` para `Nat`, `Int`, `String`, `Char`, `Bool`, `Option α`, `List α`; `ToString` y `Repr` para listas, pares, `Option`.
  - `toString (some 1)` es `"(some 1)"`, con paréntesis; `toString (1, "a")` es `"(1, a)"`.
  - Una instancia declarada dentro de `namespace X … end X` sigue activa fuera: las instancias son globales. Con dos instancias para el mismo tipo, Lean usa la más reciente sin avisar.
  - `deriving ToString` y `deriving` de una clase propia: `No deriving handlers have been implemented for class …`.
  - `#check -3` con `pp.all`: `@Neg.neg Int Int.instNegInt (@OfNat.ofNat Int 3 …)`. La coerción `Nat → Int` pasa por `NatCast Int` (`instNatCastInt`); `#synth Coe Nat Int` falla.
  - Sin saber el tipo, la resolución no arranca: `typeclass instance problem is stuck`. `#eval Monoid.empty` sin adscripción da un mensaje confuso (`Monoid (IO ?a)`), que no está en el texto.

### Para el capítulo 12

- El lector sabe: `class`, `instance … where`, `[C α]`, resolución (también recursiva), leer `failed to synthesize instance of type class C T`, `#synth`, y que una clase es una estructura. Puede presentarse `Monad` como «la clase que captura el patrón», sin más preámbulo.
- Lo único nuevo que necesitará es que el parámetro de la clase sea un constructor de tipos: todas las clases del 11 tienen `(α : Type)`. La última frase de 11.7 lo anuncia («una clase puede hablar también de constructores de tipos como `List` u `Option`, los de tipo `Type → Type` … "este contenedor tiene una operación `map`"»). No se ha escrito ninguna clase así, ni `Functor`, `Monad`, `bind`, `pure`, `<$>`.
- Comprobado: `#synth Monad Option` → `instMonadOption`; `#synth Functor List` → `List.instFunctor`; `#synth Monad (Except String)` → `Except.instMonad`.
- `Option.bind` y la «escalera de `match`» siguen sin tocar. El ejercicio 11.3 escribe `Monoid (Option α)` con un `match` de dos `Option` (no es `bind`).
- `ToString` está explicada: para `IO.println` y la interpolación en `main` basta declarar `instance : ToString T`. `Repr` es lo que usa `#eval`. Los errores de `Except` pueden llevar `deriving Repr` o un `ToString` a mano.
- `Inhabited` está explicada: sirve para `partial def` con tipo de resultado genérico y para `a[i]!`.
- 11.1 y 11.7 dicen que en Lean «no hay despacho dinámico» y que la instancia se elige al comprobar tipos: encaja con explicar que `do` se traduce a `bind` de la instancia elegida por el tipo.
- Evita un `def` de nivel superior con tipo de clase (aviso de reducibilidad, ver hallazgos).

### Para el capítulo 17 (`Nonempty` frente a `Inhabited`)

- Lo que el lector tiene: `Inhabited α` es una clase con un campo `default : α`; «una instancia de `Inhabited α` es un habitante de `α`, guardado donde Lean pueda encontrarlo» (11.4). Es un *dato*: `default` se evalúa (`#eval (default : Nat × String × Bool)` da `(0, "", false)`), y `firstOr`, `a[i]!` y `partial` lo usan. La caja «Intuición» de 11.5 dice que `Inhabited α` «dice literalmente que `α` está habitado» y que una instancia «es un testigo»; el ejercicio 11.8 (clase `Witness`, copia de `Inhabited`) recorre `×`, `Option`, `→`, `⊕`, `Impossible` y ex falso.
- Lo que el 17 puede contrastar: `#print Nonempty` → `inductive Nonempty.{u} : Sort u → Prop`, constructor `Nonempty.intro : ∀ {α : Sort u} (val : α), Nonempty α`. `Inhabited` vive en `Sort (max 1 u)` (dato: se puede extraer `default`); `Nonempty` vive en `Prop` (no se puede extraer el testigo para computar: es la restricción de eliminación). Comprobado: `instNonemptyOfInhabited : ∀ {α} [Inhabited α], Nonempty α`; `Nonempty.elim : Nonempty α → (α → p) → p` con `p : Prop`; el camino inverso es `Classical.ofNonempty : [Nonempty α] → α`, que es clásico (no he mirado `#print axioms`).
- Gancho concreto: el mensaje de `partial` sin instancia dice que Lean intenta sintetizar «'Inhabited' and 'Nonempty' instances» y sugiere `deriving Nonempty`. El capítulo 11 solo dice que `partial` «lo comprueba buscando una instancia».
- El ejercicio 11.8 deja dicho que para `α ⊕ β` hay dos recetas y que la biblioteca no registra ninguna como instancia (elegir lado = elegir regla de introducción de ∨), y que la resolución no es un demostrador completo.
- No se ha escrito `Nonempty` en el capítulo 11.

### Para el capítulo 21 (`Decidable` como clase)

- Lo que el 11 dice, y nada más: en 11.4, al intentar `insertLE` con `[LE α]` e `if x ≤ y`, se muestra el mensaje real `failed to synthesize instance of type class Decidable (x ≤ y)` y se explica: «`x ≤ y` es una proposición, y un `if` necesita un procedimiento que la decida. Para `Nat` y `String`, decíamos, "Lean lo encuentra solo". Ahora se ve cómo: el procedimiento es una instancia de una clase llamada `Decidable`, y lo que hace el `if` es buscarla. Para un `α` cualquiera no la hay. El capítulo 21 estudia esa clase». `Decidable` figura también en el resumen de conceptos como «nombrada». No se ha mostrado su declaración, ni `decide`, ni `DecidableEq`, ni `[DecidableRel …]`.
- Deuda que el 21 puede saldar con una línea: `insertLE` genérica con `[LE α] [DecidableRel (α := α) (· ≤ ·)]` (o la forma que compile; no la he probado), frente a `insertOrd` con `[Ord α]`, que evita el problema devolviendo un dato (`Ordering`).
- `instance : LT Money := ltOfOrd` trae consigo la decidibilidad (`#synth Decidable (a < b)` da `instDecidableRelLt …` para `Money`): por eso `if toast ≤ coffee` funciona en 11.4. El texto solo dice «con ellas llega también la manera de decidir».
- **Hallazgo importante de v4.36.0**: `#print Decidable` muestra una *clase con dos campos*, no el inductivo de dos constructores de versiones anteriores:

```text
class Decidable (p : Prop) : Type
number of parameters: 1
fields:
  Decidable.decide : Bool
  Decidable.reflects_decide : (decide p).Reflects p
constructor:
  Decidable.intro {p : Prop} (decide : Bool) (reflects_decide : decide.Reflects p) : Decidable p
```

  `isTrue : p → Decidable p` e `isFalse : ¬p → Decidable p` siguen existiendo (como funciones en la raíz: `#check @Decidable.isTrue` responde `@isTrue : {p : Prop} → p → Decidable p`), y `decide : (p : Prop) → [self : Decidable p] → Bool`. `ite` es `{α : Sort u_1} → (c : Prop) → [h : Decidable c] → α → α → α`. `#synth Decidable (2 < 3)` → `Nat.decLt 2 3`; para cadenas, `"a".decidableLT "b"`; `#synth DecidableEq Nat` → `instDecidableEqNat`. El 21 debe partir de la salida real de `#print`, no de la definición con `isTrue`/`isFalse` de los textos antiguos, y comprobar si se puede seguir haciendo `match` con `isTrue h`/`isFalse h`.
- `BEq` frente a `=`: 11.4 presenta `==` como método de `BEq` (función a `Bool`); `instBEqOfDecidableEq : [DecidableEq α] → BEq α` es la instancia que usa `Nat` (visto con `pp.explicit`, no está en el texto). Sirve para la sección «`Bool` frente a `Prop`».
- Siguen pendientes las deudas anteriores (`a[i]` con prueba, `gcdMod` con `decreasing_by`, por qué `==` no sirve en las condiciones de una recursión bien fundada).

### Para otros capítulos

- **13**: `Money`, `Priority`, `Version` son ejemplos locales; no se usa `Expr`. Para mostrar valores del evaluador basta `deriving Repr`; para mensajes al usuario, una instancia `ToString` a mano (no se puede derivar).
- **14**: el lector ha visto la doble lectura de `[Monoid α] → [Monoid β] → Monoid (α × β)` (función que fabrica instancias / regla con premisas), marcada como intuición.
- **24**: `sortOrd` no se verifica en ningún sitio; la solución 11.5 generaliza `sortsCorrectly` con `[BEq α] [Ord α]` y avisa de que nada obliga a que `compare` y `==` concuerden. 11.5 dice que una clase «promete operaciones y no propiedades» y que las propiedades pueden pedirse como campos «cuyo tipo es un enunciado»: si el 24 quiere una clase con leyes, tiene el gancho.

No se ha tocado ningún otro capítulo ni PLAN.md. En `codigo/lakefile.toml` solo se han insertado tres entradas en `roots`, tras `"Cap10_Soluciones"` (las de `Cap14*` ya estaban). En REGISTRO.md solo se han sustituido las 4 filas planificadas del capítulo 11 por 20 filas `escrito`.
