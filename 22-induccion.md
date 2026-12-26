# Capítulo 22. Inducción como recursión dependiente

> **Dónde estamos.** Empieza la Parte V, *Inducción* (capítulos 22 y 23). Es la herramienta que faltaba para demostrar algo sobre infinitos valores a la vez: todos los naturales, todas las listas, todas las ejecuciones de un programa. No es una idea nueva: la inducción es la recursión estructural del capítulo 9, con un tipo que depende del valor. Al terminarla sabrás demostrar propiedades de funciones recursivas y definir relaciones mediante reglas, como las de la Parte I.

## Objetivos de aprendizaje

Al terminar este capítulo sabrás:

- explicar por qué el principio de inducción y la recursión estructural son la misma construcción, y escribir el principio de inducción de los naturales como una función recursiva;
- leer el tipo de un recursor (`Nat.rec`, `List.rec`, el de un tipo propio) de las dos maneras, como esquema de recursión y como principio de inducción;
- demostrar por inducción con la táctica `induction … with`, sobre naturales, listas y árboles;
- elegir la variable sobre la que inducir, y reconocer cuándo la hipótesis de inducción es demasiado débil y hay que generalizarla con `generalizing`;
- descubrir, a partir de una meta atascada, el lema auxiliar que falta;
- usar `fun_induction` cuando la inducción debe seguir la forma de una función y no la del tipo.

## Prerrequisitos

Del registro de conceptos, este capítulo usa:

- del [capítulo 9](09-recursion-y-totalidad.md): la recursión estructural, los tipos `MyList` y `Tree`, y la receta «una alternativa por constructor, una llamada por dato recursivo»;
- del [capítulo 10](10-polimorfismo.md): `List` y sus constructores `[]` y `::`;
- del [capítulo 16](16-funciones-dependientes.md): las funciones dependientes y los predicados;
- del [capítulo 17](17-pares-dependientes.md): la restricción de eliminación (17.5);
- del [capítulo 18](18-igualdad.md): la prueba recursiva de `zero_add` (18.6), `motive` (18.4) y los pasos de cálculo (18.3);
- del [capítulo 19](19-tacticas-basicas.md): las tácticas básicas, en particular `cases … with` y los nombres inaccesibles;
- del [capítulo 20](20-reescritura-y-calculo.md): `rw`, `rw [f]`, `have`, y las pruebas recursivas con tácticas (20.4);
- del [capítulo 21](21-automatizacion.md): `rfl`, `simp`, `omega`, `grind` y `#print axioms`.

El código está en `codigo/Cap22.lean`, comprobado con la toolchain `leanprover/lean4:v4.36.0`; el archivo no importa nada.

## Motivación: lo que la automatización no hace

El capítulo 21 terminó con una lista de tácticas potentes y una confesión: ninguna hace inducción. `omega` prueba `0 + n = n` porque conoce la aritmética, no porque sepa recorrer los naturales. En cuanto la función es tuya, se acabó:

```lean
def sumOdds : Nat → Nat
  | 0 => 0
  | n + 1 => sumOdds n + (2 * n + 1)

#eval [sumOdds 1, sumOdds 2, sumOdds 3, sumOdds 4]    -- [1, 4, 9, 16]
```

La suma de los primeros `n` impares parece ser `n * n`. Ni `simp`, ni `omega`, ni `grind` prueban `sumOdds n = n * n` para todo `n`: las tres razonan sobre la meta tal como está, con `n` como una incógnita; ninguna parte `n` en casos ni supone el resultado para el número anterior.

Sabes hacer ese argumento desde el capítulo 18: una función recursiva que, para probar el caso `n + 1`, se llama a sí misma con `n`. En el capítulo 20 lo escribiste con tácticas. Lo que no hemos hecho es mirar qué tienen en común todas esas pruebas. La respuesta es el título del capítulo, y cierra un círculo abierto en el capítulo 9: la inducción sobre un tipo *es* su recursión estructural, cuando lo que se calcula es una prueba.

## 22.1 De la prueba recursiva al principio de inducción

Esta es la prueba de la sección 18.6:

```lean
theorem zero_add_rec : ∀ n : Nat, 0 + n = n
  | 0 => rfl
  | n + 1 => congrArg (· + 1) (zero_add_rec n)
```

Y esta, una función del capítulo 9:

```lean
def factorial : Nat → Nat
  | 0 => 1
  | n + 1 => (n + 1) * factorial n
```

Tienen la misma forma: una alternativa para `0`, una para `n + 1`, y en la segunda una llamada con `n`. En programación, cuando dos funciones comparten forma, se extrae el esquema en una función de orden superior. Para las funciones como `factorial`:

```lean
def nat_iter {α : Type} (base : α) (step : Nat → α → α) : Nat → α
  | 0 => base
  | n + 1 => step n (nat_iter base step n)
```

`nat_iter` recibe el valor para `0` y una manera de pasar del resultado para `n` al resultado para `n + 1`. Con ella, `factorial` no necesita recursión propia:

```lean
def factorial' : Nat → Nat :=
  nat_iter 1 (fun n r => (n + 1) * r)

#eval factorial' 5    -- 120
```

Hagamos lo mismo con las pruebas. El «resultado» ya no es un valor de un tipo fijo `α`, sino una prueba de `P n`, donde `P` es el predicado que queremos demostrar para todo `n`:

```lean
theorem nat_ind (P : Nat → Prop) (base : P 0) (step : ∀ n, P n → P (n + 1)) :
    ∀ n, P n
  | 0 => base
  | n + 1 => step n (nat_ind P base step n)
```

Lee el enunciado despacio. Dado un predicado `P` sobre los naturales, una prueba de `P 0`, y una prueba de que `P n` implica `P (n + 1)` para todo `n`, se obtiene `P n` para todo `n`. Es el principio de inducción, tal como se enuncia en cualquier libro de matemáticas. Y no lo hemos postulado: lo hemos *programado*, en tres líneas, con la recursión del capítulo 9.

> **Proposición (principio de inducción sobre los naturales).** Para todo predicado `P : Nat → Prop`, si `P 0` y `∀ n, P n → P (n + 1)`, entonces `∀ n, P n`. En Lean es un teorema, `nat_ind`, y su prueba es una función recursiva estructural.

Compara las dos definiciones línea a línea. Los cuerpos son idénticos. Lo único que cambia es el tipo: en `nat_iter`, el resultado es siempre un `α`; en `nat_ind`, el tipo del resultado, `P n`, depende del argumento. `nat_ind` es `nat_iter` con un tipo de retorno dependiente (capítulo 16).

La prueba de `zero_add` es ahora una aplicación de `nat_ind`:

```lean
theorem zero_add_ind : ∀ n : Nat, 0 + n = n :=
  nat_ind (fun n => 0 + n = n) rfl (fun _ ih => congrArg (· + 1) ih)
```

El predicado es `fun n => 0 + n = n`. El caso base, `rfl`. El paso recibe el número (que no usa) y la hipótesis de inducción `ih : 0 + n = n`, y devuelve una prueba de `0 + (n + 1) = n + 1`. En la versión recursiva, la hipótesis de inducción era la llamada `zero_add_rec n`; aquí es un argumento que `nat_ind` nos entrega. La llamada recursiva sigue existiendo, pero ha quedado dentro de `nat_ind`, hecha una vez para siempre.

## 22.2 El recursor: `Nat.rec`, su tipo, sus dos lecturas

No hacía falta escribir `nat_iter` ni `nat_ind`. Cuando se declara un tipo con `inductive`, Lean genera una constante que es las dos cosas a la vez. Se llama *recursor*, y el de los naturales es `Nat.rec`:

```lean
#check @Nat.rec
-- @Nat.rec : {motive : Nat → Sort u_1} → motive Nat.zero → ((n : Nat) → motive n → motive n.succ) → (t : Nat) → motive t
```

Pieza a pieza:

- `motive : Nat → Sort u_1` es una familia de tipos indexada por los naturales: qué se quiere obtener para cada `n`. Es el mismo nombre que tenía el predicado de la sustitución en el capítulo 18, y el mismo papel.
- `motive Nat.zero`: lo que se da para el cero. (`Nat.zero` es `0`, escrito con el nombre del constructor.)
- `(n : Nat) → motive n → motive n.succ`: cómo pasar de `n` a su sucesor. (`n.succ` es `n + 1`.)
- `(t : Nat) → motive t`: el resultado, para cualquier natural.

La clave está en `Sort u_1`. `Sort` abarca a la vez `Prop` y los `Type` (sección 15.3), y por eso el recursor admite dos lecturas.

**Primera lectura: `motive` es un predicado.** Si `motive : Nat → Prop`, el tipo de `Nat.rec` es, pieza por pieza, el enunciado de `nat_ind`: caso base, paso inductivo, conclusión para todo `n`.

```lean
theorem zero_add_by_rec (n : Nat) : 0 + n = n :=
  Nat.rec (motive := fun n => 0 + n = n) rfl (fun _ ih => congrArg (· + 1) ih) n
```

**Segunda lectura: `motive` es un tipo de datos.** Si `motive` es constante, `fun _ => α`, el tipo de `Nat.rec` es el de `nat_iter`: valor inicial, función de paso, y una función `Nat → α`. Así se define la suma sin escribir una sola ecuación recursiva:

```lean
def addRec (m n : Nat) : Nat :=
  Nat.rec (motive := fun _ => Nat) m (fun _ r => r + 1) n

#eval addRec 2 3    -- 5
```

«Para sumar `n` a `m`: si `n` es cero, el resultado es `m`; si es un sucesor, el resultado es uno más que el anterior.»

| `Nat.rec` | como recursión | como inducción |
|---|---|---|
| `motive` | el tipo del resultado (constante) | el predicado `P` |
| argumento para `zero` | valor inicial | caso base |
| argumento para `succ` | cómo calcular el resultado siguiente | paso inductivo |
| segundo parámetro del paso | resultado de la llamada recursiva | hipótesis de inducción |
| lo que se obtiene | una función `Nat → α` | una prueba de `∀ n, P n` |

No son dos mecanismos parecidos. Es uno solo, y la tabla es la correspondencia de Curry-Howard del capítulo 4 aplicada a los tipos recursivos. Entre las dos columnas queda el caso general, un `motive` que es una familia de tipos de datos que depende de `n`; de ahí el título del capítulo.

> **Definición (recursor).** El recursor de un tipo inductivo `T` es la constante `T.rec` que Lean genera con su declaración. Recibe un `motive : T → Sort u` (para algunas proposiciones, solo `T → Prop`; se verá con `Exists`) y, por cada constructor, un argumento que dice cómo obtener `motive` del valor construido a partir de los `motive` de sus componentes recursivas. Devuelve `motive t` para todo `t : T`. Es a la vez el esquema de recursión estructural sobre `T` y su principio de inducción.

### Cómo calcula

Un recursor no es un axioma: sabe calcular. `#print` muestra sus reglas:

```lean
#print Nat.rec
-- recursor Nat.rec.{u} {motive : Nat → Sort u} (zero : motive Nat.zero) (succ : (n : Nat) → motive n → motive n.succ)
--   (t : Nat) : motive t
-- number of parameters: 0
-- number of motives: 1 (position 1)
-- number of minor premises: 2 (positions 2–3)
-- number of indices: 0
-- major premise position: 4
-- rules:
--   Nat.rec zero succ Nat.zero
--     ==> zero
--   Nat.rec zero succ n.succ
--     ==> succ n (Nat.rec zero succ n)
```

(Las líneas intermedias cuentan los argumentos: el `motive`, los dos casos, que Lean llama *minor premises*, y el valor que se analiza, *major premise*; no las necesitaremos.) Las dos reglas del final son las dos líneas de `nat_iter`: aplicado a cero, el recursor devuelve el caso base; aplicado a un sucesor, aplica el paso al número y al resultado de sí mismo sobre el anterior. Son los pasos ι de la sección 18.3 en su forma primitiva (allí los vimos sobre `match`, y enseguida veremos que un `match` acaba siendo un recursor), y por eso estas igualdades salen por `rfl`:

```lean
example (m : Nat) : addRec m 0 = m := rfl
example (m n : Nat) : addRec m (n + 1) = addRec m n + 1 := rfl
```

### Un recursor por tipo

Cada tipo inductivo tiene el suyo, y su forma se lee en los constructores.

```lean
#check @List.rec
-- @List.rec : {α : Type u_2} →
--   {motive : List α → Sort u_1} →
--     motive [] → ((head : α) → (tail : List α) → motive tail → motive (head :: tail)) → (t : List α) → motive t
```

Dos constructores, dos casos. `[]` no tiene argumentos. `::` tiene dos, la cabeza y la cola; solo la cola es una lista, y solo para ella hay hipótesis de inducción, `motive tail`. Es la receta del capítulo 9, «una llamada por dato recursivo», convertida en tipo.

```lean
#check @Bool.rec
-- @Bool.rec : {motive : Bool → Sort u_1} → motive false → motive true → (t : Bool) → motive t
```

`Bool` no es recursivo, y su recursor no tiene hipótesis de inducción: es el análisis por casos, lo que hace `match` o `cases`.

```lean
#check @False.rec
-- False.rec : (motive : False → Sort u_1) → (t : False) → motive t
```

`False` no tiene constructores, y su recursor no pide ningún caso: de un habitante de `False` se obtiene lo que se quiera. Es *ex falso quodlibet*; `False.elim` y `nomatch` son maneras de escribirlo.

```lean
#check @Exists.rec
-- @Exists.rec : ∀ {α : Sort u_1} {p : α → Prop} {motive : Exists p → Prop},
--   (∀ (w : α) (h : p w), motive ⋯) → ∀ (t : Exists p), motive t
```

Aquí hay una diferencia que conviene no pasar por alto. En todos los anteriores, `motive` llegaba a `Sort u_1`. En este, a `Prop`. El recursor de `Exists` solo sirve para demostrar proposiciones: no hay manera de usarlo para obtener un dato. Es la restricción de eliminación de la sección 17.5, y ahora se ve de dónde sale. No es una comprobación añadida por el compilador: es el tipo de la única herramienta que existe para usar una prueba de `∃`. Los mensajes de entonces nombraban `Exists.casesOn`, que es este recursor con otro orden de argumentos.

### Qué pasa con tus funciones recursivas

El kernel de Lean no sabe de funciones que se llaman a sí mismas. Sabe de recursores. Cuando escribes una definición por ecuaciones, Lean la traduce a un término construido con el recursor del tipo (o, si la recursión es bien fundada, con el de otro tipo de la biblioteca), y es ese término el que el kernel comprueba. La «comprobación de terminación» del capítulo 9 es, en el fondo, el intento de hacer esa traducción: una recursión es estructural cuando se puede expresar con el recursor. De ahí viene la garantía de totalidad. No hay un vigilante que observe si tu función acaba; ocurre que con recursores solo se pueden escribir funciones que acaban.

## 22.3 La táctica `induction`

Usar `Nat.rec` a mano obliga a escribir el `motive`. La táctica `induction` lo calcula a partir de la meta, igual que `rw` calculaba el suyo.

```lean
theorem zero_add (n : Nat) : 0 + n = n := by
  induction n with
  | zero => rfl
  | succ k ih =>
    rw [← Nat.add_assoc, ih]
```

La sintaxis es la de `cases … with` (sección 19.4): una alternativa por constructor, con el nombre del constructor sin prefijo y nombres para sus argumentos. La novedad es que en los constructores recursivos hay un nombre más, el de la hipótesis de inducción. En `succ k ih`, `k` es el número anterior e `ih` es la hipótesis sobre `k`.

En el caso `zero`, el estado es:

```text
case zero
⊢ 0 + 0 = 0
```

La `n` ha sido sustituida por `0`. En el caso `succ`:

```text
case succ
k : Nat
ih : 0 + k = k
⊢ 0 + (k + 1) = k + 1
```

La meta habla de `k + 1`, y en el contexto está `ih`, que es la meta original con `k` en el lugar de `n`. El resto es el capítulo 20. Reasociar deja a la vista `0 + k`:

```text
case succ
k : Nat
ih : 0 + k = k
⊢ 0 + k + 1 = k + 1
```

y `rw [ih]` termina.

> **Definición (`induction`).** `induction x with | c₁ args => … | c₂ args ih => …` aplica el recursor del tipo de `x`. Produce una meta por constructor. En cada una, `x` se sustituye por el constructor aplicado a sus argumentos, y por cada argumento recursivo se añade al contexto una *hipótesis de inducción*: la meta original enunciada para ese argumento.

Tres observaciones sobre la táctica.

**Es `cases` con memoria.** `cases n` también divide en `zero` y `succ k`, pero no da `ih`. Si en el caso del sucesor no necesitas saber nada del anterior, basta `cases`.

**Sin `with`, los nombres son inaccesibles.** Como en `cases`:

```text
case zero
⊢ 0 + 0 = 0

case succ
n✝ : Nat
a✝ : 0 + n✝ = n✝
⊢ 0 + (n✝ + 1) = n✝ + 1
```

La hipótesis de inducción está, pero no se puede nombrar. Usa siempre `with`.

**Hay que cubrir todos los constructores.**

```lean
theorem zero_add_missing (n : Nat) : 0 + n = n := by
  induction n with
  | zero => rfl
```

```text
Pruebas.lean:2:2: error: Alternative `succ` has not been provided
```

¿Qué término produce?

```lean
#print zero_add
-- theorem zero_add : ∀ (n : Nat), 0 + n = n :=
-- fun n =>
--   Nat.recAux (Eq.refl (0 + 0))
--     (fun k ih =>
--       Eq.mpr (id (congrArg (fun _a => _a = k + 1) (Eq.symm (Nat.add_assoc 0 k 1))))
--         (Eq.mpr (id (congrArg (fun _a => _a + 1 = k + 1) ih)) (Eq.refl (k + 1))))
--     n
```

Un término con forma de recursor aplicado a dos argumentos y a `n`: el caso base, `Eq.refl (0 + 0)`, y el paso, una función `fun k ih => …` cuyo cuerpo son los dos `rw`. El recursor que aparece es `Nat.recAux`, una variante de `Nat.rec` que escribe `0` y `n + 1` en lugar de `Nat.zero` y `n.succ`, para que las metas se lean mejor:

```lean
#check @Nat.recAux
-- @Nat.recAux : {motive : Nat → Sort u_1} → motive 0 → ((n : Nat) → motive n → motive (n + 1)) → (t : Nat) → motive t
```

### Inducción más automatización

Volvamos a la suma de los impares. La idea de la prueba es la inducción; el resto es aritmética, y para la aritmética ya hay quien trabaje.

```lean
theorem sumOdds_eq (n : Nat) : sumOdds n = n * n := by
  induction n with
  | zero => rfl
  | succ k ih =>
    rw [sumOdds, ih, Nat.add_mul, Nat.mul_add]
    omega
```

En el caso `succ`, el estado inicial es:

```text
case succ
k : Nat
ih : sumOdds k = k * k
⊢ sumOdds (k + 1) = (k + 1) * (k + 1)
```

`rw [sumOdds]` despliega un paso de la definición, y `rw [ih]` sustituye `sumOdds k`:

```text
case succ
k : Nat
ih : sumOdds k = k * k
⊢ k * k + (2 * k + 1) = (k + 1) * (k + 1)
```

Aquí ya no queda nada de `sumOdds`: es una identidad entre números. No es lineal, por el producto de la derecha, pero se vuelve lineal al distribuir:

```text
case succ
k : Nat
ih : sumOdds k = k * k
⊢ k * k + (2 * k + 1) = k * k + k * 1 + 1 * (k + 1)
```

Para `omega`, `k * k` es una caja cerrada que aparece igual en los dos lados, y lo demás son productos por constantes. También se puede dejar todo el álgebra a `grind`:

```lean
theorem sumOdds_eq' (n : Nat) : sumOdds n = n * n := by
  induction n with
  | zero => rfl
  | succ k ih =>
    rw [sumOdds, ih]
    grind
```

Este es el reparto de papeles que conviene aprender: **desplegar la definición, usar la hipótesis de inducción, y delegar el resto**. Casi todas las pruebas del capítulo tienen esos tres tiempos.

## 22.4 Inducción sobre listas

Para que `simp` no resuelva los ejemplos con lemas que ya trae la biblioteca, trabajaremos con funciones propias sobre el tipo `List` de siempre, dentro de un espacio de nombres:

```lean
namespace Lst

def append {α : Type} : List α → List α → List α
  | [], ys => ys
  | x :: xs, ys => x :: append xs ys

def length {α : Type} : List α → Nat
  | [] => 0
  | _ :: xs => length xs + 1

def map {α β : Type} (f : α → β) : List α → List β
  | [] => []
  | x :: xs => f x :: map f xs
```

`append` y `length` son las del capítulo 9, ahora polimórficas; `map`, el `mapList` de la sección 10.4. Fíjate en `append`: hace recursión en el *primer* argumento. `append [] ys` se calcula a `ys`. En cambio, `append xs []` no se calcula a nada mientras `xs` sea una variable. Es la situación de `0 + n` y `n + 0`, y se resuelve igual:

```lean
theorem append_nil {α : Type} (xs : List α) : append xs [] = xs := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    rw [append, ih]
```

Los constructores de `List` se llaman `nil` y `cons`. En `cons x xs ih`, `x` es la cabeza, `xs` la cola (hemos reutilizado el nombre, que es lo habitual) e `ih` la hipótesis para la cola:

```text
case cons
α : Type
x : α
xs : List α
ih : append xs [] = xs
⊢ append (x :: xs) [] = x :: xs
```

`rw [append]` aplica la segunda ecuación de `append`:

```text
case cons
α : Type
x : α
xs : List α
ih : append xs [] = xs
⊢ x :: append xs [] = x :: xs
```

Ahí está `append xs []`, y `rw [ih]` lo cambia por `xs`. La asociatividad sigue el mismo guion:

```lean
theorem append_assoc {α : Type} (xs ys zs : List α) :
    append (append xs ys) zs = append xs (append ys zs) := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    rw [append, append, append, ih]
```

Son tres despliegues y la hipótesis, y el orden importa. El primer `rw [append]` despliega el de dentro y deja `append (x :: append xs ys) zs`. Solo entonces el de fuera tiene un `::` delante, y lo despliega el segundo. El tercero es el del lado derecho. Queda `x :: append (append xs ys) zs = x :: append xs (append ys zs)`, y `rw [ih]` termina.

Con la longitud aparece la aritmética, y el tercer tiempo se deja a `simp` y `omega`:

```lean
theorem length_append {α : Type} (xs ys : List α) :
    length (append xs ys) = length xs + length ys := by
  induction xs with
  | nil => simp [append, length]
  | cons x xs ih =>
    simp [append, length, ih]
    omega
```

En el caso `nil` no basta `rfl`: tras desplegar queda `length ys = 0 + length ys`, el `0 + n` de siempre, y es `simp` quien lo cierra. En el caso `cons`, `simp [append, length, ih]` despliega las definiciones y aplica la hipótesis de inducción, que se le pasa como un lema más. Lo que queda es reordenar una suma:

```text
case cons
α : Type
ys : List α
x : α
xs : List α
ih : length (append xs ys) = length xs + length ys
⊢ length xs + length ys + 1 = length xs + 1 + length ys
```

### Sobre qué variable inducir

En `length_append` hay dos listas. ¿Por qué inducción sobre `xs` y no sobre `ys`? Probemos:

```lean
theorem length_append_wrong {α : Type} (xs ys : List α) :
    length (append xs ys) = length xs + length ys := by
  induction ys with
  | nil => rfl
  | cons y ys ih => sorry
```

```text
Pruebas.lean:12:11: error: Tactic `rfl` failed: The left-hand side
  length (append xs [])
is not definitionally equal to the right-hand side
  length xs + length []
```

Ni el caso base sale: `append xs []` no se reduce. No es el tropiezo de antes, que `simp` arreglaba: aquí `simp [append, length]` tampoco puede, y deja la meta en `length (append xs []) = length xs`, con el `append` intacto. Y el caso `cons` es peor:

```text
case cons
α : Type
xs : List α
y : α
ys : List α
ih : length (append xs ys) = length xs + length ys
⊢ length (append xs (y :: ys)) = length xs + length (y :: ys)
```

La meta contiene `append xs (y :: ys)`. La definición de `append` no dice nada de esa expresión, porque no mira su segundo argumento. No hay manera de desplegar, y sin desplegar no aparece la expresión de la que habla `ih`.

> **Advertencia.** La inducción se hace sobre la variable en la que la función hace recursión. Así, en cada caso la definición se puede desplegar un paso, y lo que queda es la función aplicada a la parte pequeña, que es de lo que habla la hipótesis de inducción. Si tras `induction` no puedes desplegar nada, has elegido la variable equivocada.

Un último ejemplo, sin incidentes:

```lean
theorem length_map {α β : Type} (f : α → β) (xs : List α) :
    length (map f xs) = length xs := by
  induction xs with
  | nil => rfl
  | cons x xs ih => simp [map, length, ih]
```

## 22.5 Generalizar la hipótesis: `generalizing`; lemas auxiliares

### Una hipótesis demasiado débil

Dos maneras de invertir una lista. La directa, que pone la cabeza al final:

```lean
def reverse {α : Type} : List α → List α
  | [] => []
  | x :: xs => append (reverse xs) [x]
```

Y la eficiente, con un acumulador, que va pasando elementos de una lista a otra (era `MyList.reverse` en el capítulo 9):

```lean
def revAcc {α : Type} : List α → List α → List α
  | [], acc => acc
  | x :: xs, acc => revAcc xs (x :: acc)

#eval reverse [1, 2, 3]      -- [3, 2, 1]
#eval revAcc [1, 2, 3] []    -- [3, 2, 1]
```

Queremos demostrar que hacen lo mismo. El enunciado tiene que decir qué hace `revAcc` con un acumulador cualquiera: `revAcc xs acc = append (reverse xs) acc`. Inducción sobre `xs`, que es donde las dos hacen recursión. El caso `cons` empieza así:

```text
case cons
α : Type
acc : List α
x : α
xs : List α
ih : revAcc xs acc = append (reverse xs) acc
⊢ revAcc (x :: xs) acc = append (reverse (x :: xs)) acc
```

Desplegamos `revAcc`:

```text
case cons
α : Type
acc : List α
x : α
xs : List α
ih : revAcc xs acc = append (reverse xs) acc
⊢ revAcc xs (x :: acc) = append (reverse (x :: xs)) acc
```

Y aquí se acaba. La meta habla de `revAcc xs (x :: acc)`. La hipótesis, de `revAcc xs acc`. El acumulador no coincide, y `rw [ih]` no encuentra su patrón.

El problema está en lo que `ih` afirma: algo sobre `xs` *y el `acc` concreto del contexto*. Pero `revAcc` cambia el acumulador en cada llamada. Hace falta una hipótesis que valga para cualquier acumulador:

```text
ih : ∀ (acc : List α), revAcc xs acc = append (reverse xs) acc
```

Para conseguirla hay que demostrar por inducción un enunciado más fuerte: no «para este `acc`», sino «para todo `acc`». Parece paradójico que lo más fuerte sea más fácil de probar. No lo es: en una inducción, lo que se demuestra es también lo que se supone, y un enunciado más fuerte da una hipótesis más fuerte.

### `generalizing`

```lean
theorem revAcc_eq {α : Type} (xs acc : List α) :
    revAcc xs acc = append (reverse xs) acc := by
  induction xs generalizing acc with
  | nil => rfl
  | cons x xs ih =>
    rw [revAcc, ih, reverse, append_assoc]
    rfl
```

`generalizing acc` le dice a `induction` que, antes de empezar, cuantifique la meta sobre `acc`. El estado del caso `cons` es ahora:

```text
case cons
α : Type
x : α
xs : List α
ih : ∀ (acc : List α), revAcc xs acc = append (reverse xs) acc
acc : List α
⊢ revAcc (x :: xs) acc = append (reverse (x :: xs)) acc
```

`ih` lleva un `∀`. Tras `rw [revAcc, ih]`, que la instancia con `x :: acc`:

```text
case cons
α : Type
x : α
xs : List α
ih : ∀ (acc : List α), revAcc xs acc = append (reverse xs) acc
acc : List α
⊢ append (reverse xs) (x :: acc) = append (reverse (x :: xs)) acc
```

El lado derecho se despliega con `reverse`, y queda `append (append (reverse xs) [x]) acc`, que `append_assoc` reasocia:

```text
case cons
α : Type
x : α
xs : List α
ih : ∀ (acc : List α), revAcc xs acc = append (reverse xs) acc
acc : List α
⊢ append (reverse xs) (x :: acc) = append (reverse xs) (append [x] acc)
```

`append [x] acc` se calcula a `x :: acc`, y `rfl` cierra.

> **Definición (`generalizing`).** `induction x generalizing y with …` hace la inducción sobre `x` con la meta cuantificada universalmente sobre `y`. Las hipótesis de inducción llevan entonces un `∀ y`, y se pueden usar con cualquier valor.

Lo mismo se consigue sin la palabra clave, poniendo el `∀` en el enunciado y haciendo `intro` dentro de cada caso:

```lean
theorem revAcc_eq' {α : Type} (xs : List α) :
    ∀ acc, revAcc xs acc = append (reverse xs) acc := by
  induction xs with
  | nil =>
    intro acc
    rfl
  | cons x xs ih =>
    intro acc
    rw [revAcc, ih, reverse, append_assoc]
    rfl
```

Lo que importa es que, cuando `induction` actúa, `acc` no esté fijado en el contexto.

> **Advertencia.** Si en el paso inductivo la hipótesis habla de un valor y la meta de otro distinto (un acumulador, un contador, un índice), no busques un truco para casarlos: generaliza. Es la causa más frecuente de inducciones atascadas, y casi siempre se reconoce por lo mismo, una función recursiva que cambia más de un argumento a la vez.

El teorema que interesaba es un corolario:

```lean
theorem revAcc_nil {α : Type} (xs : List α) : revAcc xs [] = reverse xs := by
  rw [revAcc_eq, append_nil]
```

Y aquí aparece la otra lección de la sección. `revAcc_nil` *no se puede probar directamente por inducción*: su enunciado fija el acumulador en `[]`, y la hipótesis sería inútil. Hubo que inventar un enunciado más general, `revAcc_eq`, demostrarlo, y deducir de él lo que se quería. Encontrar ese lema es la parte creativa de la prueba, y ninguna táctica la hace.

## 22.6 Inducción sobre árboles

El árbol binario del capítulo 9, con dos funciones:

```lean
inductive Tree where
  | leaf
  | node (left : Tree) (value : Nat) (right : Tree)
deriving Repr

def Tree.size : Tree → Nat
  | .leaf => 0
  | .node left _ right => left.size + 1 + right.size

def Tree.mirror : Tree → Tree
  | .leaf => .leaf
  | .node left value right => .node right.mirror value left.mirror
```

`mirror` refleja el árbol: intercambia los subárboles en todos los niveles. El recursor que Lean ha generado:

```lean
#check @Tree.rec
-- @Tree.rec : {motive : Tree → Sort u_1} →
--   motive Tree.leaf →
--     ((left : Tree) → (value : Nat) → (right : Tree) → motive left → motive right → motive (left.node value right)) →
--       (t : Tree) → motive t
```

El constructor `node` tiene dos argumentos recursivos, y el caso correspondiente tiene dos hipótesis de inducción, `motive left` y `motive right`. La táctica las entrega en ese orden, después de los argumentos. (En los estados que siguen, `left.node value right` es `Tree.node left value right`: Lean imprime con notación de punto también los constructores. La meta `left.mirror.mirror.node value right.mirror.mirror` de más abajo es `Tree.node left.mirror.mirror value right.mirror.mirror`.)

```lean
theorem Tree.mirror_mirror (t : Tree) : t.mirror.mirror = t := by
  induction t with
  | leaf => rfl
  | node left value right ihl ihr =>
    rw [mirror, mirror, ihl, ihr]
```

```text
case node
left : Tree
value : Nat
right : Tree
ihl : left.mirror.mirror = left
ihr : right.mirror.mirror = right
⊢ (left.node value right).mirror.mirror = left.node value right
```

Dos despliegues de `mirror` (el de dentro intercambia los subárboles, el de fuera los devuelve a su sitio):

```text
case node
left : Tree
value : Nat
right : Tree
ihl : left.mirror.mirror = left
ihr : right.mirror.mirror = right
⊢ left.mirror.mirror.node value right.mirror.mirror = left.node value right
```

Y una hipótesis para cada lado. Con el tamaño, el patrón de la sección anterior:

```lean
theorem Tree.size_mirror (t : Tree) : t.mirror.size = t.size := by
  induction t with
  | leaf => rfl
  | node left value right ihl ihr =>
    simp [mirror, size, ihl, ihr]
    omega
```

```text
case node
left : Tree
value : Nat
right : Tree
ihl : left.mirror.size = left.size
ihr : right.mirror.size = right.size
⊢ right.size + 1 + left.size = left.size + 1 + right.size
```

`simp` ha desplegado y ha aplicado las dos hipótesis; queda una suma en otro orden.

Esto se llama *inducción estructural*: en lugar de «de `n` a `n + 1`», el paso es «de las partes al todo». No hace falta medir el árbol ni numerar sus nodos. El principio de inducción de cada tipo sale de sus constructores, y Lean lo fabrica solo. Sirve igual para el tipo `Expr` del capítulo 13, con un caso por cada forma de expresión; lo usaremos en el capítulo 24.

## 22.7 Inducción siguiendo la forma de una función

### Cuando el tipo y la función no coinciden

La inducción estructural sigue los constructores del tipo. Pero una función puede recorrer el tipo de otra manera:

```lean
def halve : Nat → Nat
  | 0 => 0
  | 1 => 0
  | n + 2 => halve n + 1

#eval [halve 6, halve 7]    -- [3, 3]
```

`halve` baja de dos en dos, y tiene dos casos base. Intentemos probar `2 * halve n ≤ n` con `induction n`. El caso `succ`:

```text
case succ
k : Nat
ih : 2 * halve k ≤ k
⊢ 2 * halve (k + 1) ≤ k + 1
```

La meta habla de `halve (k + 1)`, que no se puede desplegar: no se sabe si `k + 1` es `1` o es de la forma `n + 2`. Y la hipótesis habla de `halve k`, cuando la definición relaciona `halve (k + 1)` con `halve (k - 1)`. El principio de inducción de `Nat` va de uno en uno, y la función, de dos en dos.

Se podría arreglar con un análisis por casos sobre `k` y un enunciado reforzado. Pero lo natural es otra cosa: una inducción con la forma de `halve`. Un caso para `0`, uno para `1`, y uno para `n + 2` con la hipótesis sobre `n`.

Esto no contradice la sección 22.2. Lean sí traduce `halve` a `Nat.rec`, pero con un `motive` reforzado, que arrastra los resultados de todos los anteriores (`#print halve` muestra `Nat.brecOn`). Ese es el «enunciado reforzado» que nos vamos a ahorrar.

```lean
theorem halve_le (n : Nat) : 2 * halve n ≤ n := by
  fun_induction halve n with
  | case1 => omega
  | case2 => omega
  | case3 n ih => omega
```

Los tres estados:

```text
case case1
⊢ 2 * 0 ≤ 0
```

```text
case case2
⊢ 2 * 0 ≤ 1
```

```text
case case3
n : Nat
ih : 2 * halve n ≤ n
⊢ 2 * (halve n + 1) ≤ n.succ.succ
```

Un caso por ecuación de `halve`, numerados en el orden de la definición. Y en cada uno la táctica ya ha desplegado la función: donde ponía `halve 0` pone `0`, y donde ponía `halve (n + 2)`, `halve n + 1`. La hipótesis habla exactamente de la llamada recursiva. (`n.succ.succ` es `n + 2`.) En `case3` la prueba no escribe `ih` en ningún sitio: `omega` toma las hipótesis del contexto (sección 21.5) y trata `halve n` como una incógnita. Sin `ih` no cerraría la meta.

> **Definición (`fun_induction`).** `fun_induction f x₁ … xₙ` hace inducción siguiendo la definición de `f`: una meta por cada rama de la definición, con una hipótesis de inducción por cada llamada recursiva de esa rama, y con `f x₁ … xₙ` ya sustituido por lo que vale en ella.

No hay magia. Cuando defines una función recursiva, Lean genera para ella un principio de inducción a medida, y la táctica lo aplica:

```lean
#check @halve.induct
-- halve.induct : ∀ (motive : Nat → Prop),
--   motive 0 → motive 1 → (∀ (n : Nat), motive n → motive n.succ.succ) → ∀ (a : Nat), motive a
```

Tiene la forma de un recursor, pero sus casos son los de la función y no los del tipo.

Ya conocías otra manera de conseguir lo mismo, y sigue valiendo: escribir la prueba como una función recursiva con las mismas ecuaciones que `halve`, como en los capítulos 18 y 20.

```lean
theorem halve_le' : ∀ n : Nat, 2 * halve n ≤ n
  | 0 => by simp [halve]
  | 1 => by simp [halve]
  | n + 2 => by
    have ih := halve_le' n
    simp [halve]
    omega
```

La hipótesis de inducción es la llamada recursiva, y Lean comprueba que la prueba termina igual que lo comprobó para `halve`. Las dos formas son equivalentes; `fun_induction` ahorra copiar los patrones y desplegar.

### Ramas con condiciones

`fun_induction` rinde más cuanto más complicada es la función. La mezcla de dos listas ordenadas:

```lean
def merge : List Nat → List Nat → List Nat
  | [], ys => ys
  | xs, [] => xs
  | x :: xs, y :: ys =>
    if x ≤ y then x :: merge xs (y :: ys) else y :: merge (x :: xs) ys

#eval merge [1, 4, 6] [2, 3, 7]    -- [1, 2, 3, 4, 6, 7]
```

Cada llamada recursiva acorta una de las dos listas, y cuál sea depende de una comparación. Ninguna inducción sobre `xs` ni sobre `ys` tiene esa forma. Por eso mismo `merge` no es estructural: ningún argumento decrece en las dos llamadas. Lean la acepta por recursión bien fundada (sección 9.4), adivinando la medida, y, como se vio en las secciones 18.3 y 21.1, las igualdades sobre `merge` no salen por `rfl`. `fun_induction` no lo necesita:

```lean
theorem merge_length (xs ys : List Nat) :
    (merge xs ys).length = xs.length + ys.length := by
  fun_induction merge xs ys with
  | case1 ys => simp
  | case2 xs h => simp
  | case3 x xs y ys h ih =>
    simp [ih]
    omega
  | case4 x xs y ys h ih =>
    simp [ih]
    omega
```

Cuatro casos: las dos primeras ecuaciones, y la tercera partida en dos por el `if`. La `h` de `case2` es `xs = [] → False`: como las ecuaciones se prueban de arriba abajo, la segunda solo se usa si la primera no encajó, y la táctica lo deja anotado. Aquí no hace falta. En cada rama del `if`, la condición está en el contexto como hipótesis:

```text
case case3
x : Nat
xs : List Nat
y : Nat
ys : List Nat
h : x ≤ y
ih : (merge xs (y :: ys)).length = xs.length + (y :: ys).length
⊢ (x :: merge xs (y :: ys)).length = (x :: xs).length + (y :: ys).length
```

```text
case case4
x : Nat
xs : List Nat
y : Nat
ys : List Nat
h : ¬x ≤ y
ih : (merge (x :: xs) ys).length = (x :: xs).length + ys.length
⊢ (y :: merge (x :: xs) ys).length = (x :: xs).length + (y :: ys).length
```

Todo el trabajo de organizar la prueba (qué casos hay, qué se sabe en cada uno, qué llamada recursiva corresponde) lo ha hecho la táctica leyendo la definición. Aquí las listas son las de la biblioteca, y `simp` conoce su `length`.

> **Para profundizar.** Hay otros principios de inducción además de los que salen de un tipo o de una función. El más conocido es la *inducción fuerte* o completa, en la que para probar `P n` se puede suponer `P m` para todo `m < n`, y no solo para el anterior. En el núcleo es `Nat.strongRecOn`. Es lo que hay debajo de la recursión bien fundada de la sección 9.4: una función con `termination_by` es, para el kernel, una aplicación de un principio de ese estilo, y por eso `fun_induction` funciona también con ellas.

## 22.8 Ejemplo mayor: `reverse (reverse xs) = xs`

Para terminar, una prueba que no sale a la primera. Invertir dos veces una lista la deja como estaba:

```text
reverse (reverse xs) = xs
```

con el `reverse` de la sección 22.5. La seguiremos como se hace de verdad: empezando, atascándonos y leyendo en la meta atascada qué falta.

### Primer intento

Inducción sobre `xs`. El caso `nil` es un cálculo. El caso `cons`:

```text
case cons
α : Type
x : α
xs : List α
ih : reverse (reverse xs) = xs
⊢ reverse (reverse (x :: xs)) = x :: xs
```

Desplegamos el `reverse` de dentro:

```text
case cons
α : Type
x : α
xs : List α
ih : reverse (reverse xs) = xs
⊢ reverse (append (reverse xs) [x]) = x :: xs
```

La hipótesis habla de `reverse (reverse xs)`, y en la meta no hay tal cosa: hay `reverse (append …)`, el `reverse` de una concatenación. La definición de `reverse` no dice cómo se comporta con `append`, porque `append (reverse xs) [x]` no tiene la forma `y :: ys`.

Este es el momento que distingue una prueba por inducción de un ejercicio de cálculo. La meta atascada está pidiendo un hecho que todavía no tenemos: cómo se invierte una concatenación. Pensemos qué debería decir. Al invertir `[1, 2] ++ [3, 4]` sale `[4, 3, 2, 1]`: las dos partes invertidas y en el orden contrario.

```text
reverse (append xs ys) = append (reverse ys) (reverse xs)
```

Es el `List.reverse_append` de la biblioteca, que usamos en el capítulo 20. Ahora hay que demostrarlo.

### El lema auxiliar

Inducción sobre `xs`, que es donde `append` y `reverse` hacen recursión.

```lean
theorem reverse_append {α : Type} (xs ys : List α) :
    reverse (append xs ys) = append (reverse ys) (reverse xs) := by
  induction xs with
  | nil =>
    rw [append, reverse, append_nil]
  | cons x xs ih =>
    rw [append, reverse, ih, reverse, append_assoc]
```

Ni siquiera el caso base es un `rfl`:

```text
case nil
α : Type
ys : List α
⊢ reverse (append [] ys) = append (reverse ys) (reverse [])
```

Tras desplegar `append [] ys` y `reverse []`:

```text
case nil
α : Type
ys : List α
⊢ reverse ys = append (reverse ys) []
```

Un `append` con `[]` a la derecha: hace falta `append_nil`, el primer teorema de la sección 22.4. En el caso `cons`, tras desplegar y aplicar la hipótesis:

```text
case cons
α : Type
ys : List α
x : α
xs : List α
ih : reverse (append xs ys) = append (reverse ys) (reverse xs)
⊢ append (append (reverse ys) (reverse xs)) [x] = append (reverse ys) (reverse (x :: xs))
```

A la derecha, `reverse (x :: xs)` se despliega en `append (reverse xs) [x]`. Los dos lados son entonces la misma concatenación de tres listas con los paréntesis en distinto sitio, y hace falta `append_assoc`. Los dos lemas que parecían ejercicios de calentamiento eran piezas de esta prueba.

### La prueba

```lean
theorem reverse_reverse {α : Type} (xs : List α) : reverse (reverse xs) = xs := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    rw [reverse, reverse_append, ih]
    rfl
```

Retomamos donde nos habíamos quedado. `rw [reverse_append]` convierte la meta atascada en:

```text
case cons
α : Type
x : α
xs : List α
ih : reverse (reverse xs) = xs
⊢ append (reverse [x]) (reverse (reverse xs)) = x :: xs
```

Ahora sí aparece `reverse (reverse xs)`, y la hipótesis se aplica:

```text
case cons
α : Type
x : α
xs : List α
ih : reverse (reverse xs) = xs
⊢ append (reverse [x]) xs = x :: xs
```

`reverse [x]` se calcula a `[x]`, y `append [x] xs` a `x :: xs`: `rfl`.

### Lo que enseña el ejemplo

El teorema dependía de un lema, que dependía de otros dos:

```text
reverse_reverse
└── reverse_append
    ├── append_nil
    └── append_assoc
```

Ninguno de los tres se nos habría ocurrido de entrada. Los pidió la prueba, uno tras otro, en forma de metas que no avanzaban. Así se trabaja: se intenta la inducción directa; si se atasca, se mira qué expresión de la meta no se sabe transformar, se enuncia como lema lo que haría falta saber de ella, y se vuelve a empezar con el lema. A veces el lema necesita a su vez otro. A veces, como en la sección 22.5, lo que hay que cambiar es el propio enunciado.

Una última comprobación. Las pruebas de esta sección, y la de `zero_add`, se han hecho con `rw` y `rfl`; otras del capítulo delegan en `omega`. La diferencia se ve en los axiomas:

```lean
#print axioms zero_add
-- 'zero_add' does not depend on any axioms
#print axioms sumOdds_eq
-- 'sumOdds_eq' depends on axioms: [propext, Quot.sound]
#print axioms Lst.reverse_reverse
-- 'Lst.reverse_reverse' does not depend on any axioms
#print axioms Lst.length_append
-- 'Lst.length_append' depends on axioms: [propext, Quot.sound]
```

La inducción no introduce axiomas: es un recursor, y los recursores forman parte de la teoría. Los que aparecen en `sumOdds_eq` y `length_append` los trae `omega`, como se vio en el capítulo 21.

## Ejercicios

Las plantillas están en `codigo/Cap22_Ejercicios.lean`, y las soluciones, en [F-soluciones-22.md](F-soluciones-22.md). Las funciones `append`, `length`, `map` y `reverse` son las del espacio de nombres `Lst` del capítulo; la plantilla las repite, junto con los teoremas `append_nil`, `append_assoc` y `length_append`, que puedes usar.

**Ejercicio 22.1 (★).** Escribe el principio de inducción de las listas como una función recursiva, a imagen de `nat_ind`:

```lean
theorem list_ind {α : Type} (P : List α → Prop) (base : P [])
    (step : ∀ x xs, P xs → P (x :: xs)) : ∀ xs, P xs := sorry
```

Úsalo para demostrar `append_nil` con un término, sin tácticas. Después compara su tipo con el de `List.rec`: ¿a qué argumento de `List.rec` corresponde cada uno de los de `list_ind`?

**Ejercicio 22.2 (★).** Tres inducciones sobre los naturales. En cada una: despliega, usa la hipótesis, y deja la aritmética a `omega` o a `grind`.

```lean
def double : Nat → Nat
  | 0 => 0
  | n + 1 => double n + 2

theorem double_eq (n : Nat) : double n = n + n := sorry

def pow2 : Nat → Nat
  | 0 => 1
  | n + 1 => 2 * pow2 n

theorem pow2_pos (n : Nat) : 0 < pow2 n := sorry

def sumTo : Nat → Nat
  | 0 => 0
  | n + 1 => sumTo n + (n + 1)

theorem gauss (n : Nat) : 2 * sumTo n = n * (n + 1) := sorry
```

**Ejercicio 22.3 (★★).** Sobre las funciones de `Lst`:

```lean
theorem length_reverse {α : Type} (xs : List α) : length (reverse xs) = length xs := sorry

theorem map_append {α β : Type} (f : α → β) (xs ys : List α) :
    map f (append xs ys) = append (map f xs) (map f ys) := sorry

theorem map_id {α : Type} (xs : List α) : map (fun x => x) xs = xs := sorry
```

Para el primero necesitarás uno de los teoremas del capítulo.

**Ejercicio 22.4 (★★).** Intenta demostrar `append_assoc` por inducción sobre `zs` en lugar de sobre `xs`. Escribe el estado de los dos casos y explica, con la definición de `append` delante, por qué no se puede avanzar en ninguno desplegando `append`. ¿Y por inducción sobre `ys`?

**Ejercicio 22.5 (★★).** La suma de una lista, directa y con acumulador:

```lean
def sum : List Nat → Nat
  | [] => 0
  | x :: xs => x + sum xs

def sumAcc : List Nat → Nat → Nat
  | [], acc => acc
  | x :: xs, acc => sumAcc xs (acc + x)
```

Demuestra que coinciden. Primero intenta `sumAcc_eq` sin `generalizing` y mira en qué estado te quedas; después, con él.

```lean
theorem sumAcc_eq (xs : List Nat) (acc : Nat) : sumAcc xs acc = sum xs + acc := sorry

theorem sumAcc_zero (xs : List Nat) : sumAcc xs 0 = sum xs := sorry
```

**Ejercicio 22.6 (★★).** Con el `Tree` del capítulo, define la suma de los valores de un árbol y su recorrido en orden (subárbol izquierdo, valor, subárbol derecho) como lista de la biblioteca, y demuestra:

```lean
def Tree.sum : Tree → Nat := sorry

def Tree.toList : Tree → List Nat := sorry

theorem Tree.sum_mirror (t : Tree) : t.mirror.sum = t.sum := sorry

theorem Tree.length_toList (t : Tree) : t.toList.length = t.size := sorry
```

**Ejercicio 22.7 (★★).** Esta función empareja los elementos de una lista de dos en dos y descarta el último si sobra:

```lean
def pairUp {α : Type} : List α → List (α × α)
  | [] => []
  | [_] => []
  | x :: y :: rest => (x, y) :: pairUp rest
```

Demuestra con `fun_induction` que no produce más parejas de las posibles. Antes, di cuántos casos habrá y cuál será la hipótesis de inducción.

```lean
theorem pairUp_length {α : Type} (xs : List α) : 2 * (pairUp xs).length ≤ xs.length := sorry
```

**Ejercicio 22.8 (★★★).** Demuestra que invertir una lista no cambia su suma, con el `sum` del ejercicio 22.5 y el `reverse` de `Lst`:

```lean
theorem sum_reverse (xs : List Nat) : sum (reverse xs) = sum xs := sorry
```

La inducción directa se atasca. Lee la meta, enuncia el lema que falta, demuéstralo y termina. Después pregunta de qué axiomas depende tu prueba; si depende de alguno, escribe una segunda versión que no dependa de ninguno, sustituyendo la automatización por lemas de `Nat`.

## Resumen

- El principio de inducción sobre los naturales es un teorema de Lean, y su prueba es una función recursiva estructural: `nat_ind`. Es el esquema de recursión `nat_iter` con un tipo de retorno que depende del argumento.
- Lean genera para cada tipo inductivo un recursor, `T.rec`, que recibe un `motive : T → Sort u` y un caso por constructor. Con `motive` en `Prop` es el principio de inducción; con `motive` constante, la recursión estructural. La hipótesis de inducción y el resultado de la llamada recursiva son el mismo argumento.
- El recursor calcula: sus reglas son los pasos ι. El kernel solo conoce recursores, y las definiciones recursivas se traducen a ellos; por eso son totales.
- El recursor de `Exists` solo admite `motive` en `Prop`: la restricción de eliminación es su tipo.
- `induction x with` produce una meta por constructor, con una hipótesis de inducción por cada argumento recursivo. El término que genera es el recursor aplicado.
- Una prueba por inducción tiene tres tiempos: desplegar la definición, usar la hipótesis, y delegar el resto (`rfl`, `simp`, `omega`, `grind`).
- Se induce sobre la variable en la que la función hace recursión. Si no se puede desplegar, la variable es otra.
- Si la hipótesis de inducción habla de un valor y la meta de otro, hay que generalizar: `induction x generalizing y`. Un enunciado más fuerte da una hipótesis más fuerte.
- Los tipos con varios argumentos recursivos, como los árboles, dan varias hipótesis de inducción.
- `fun_induction f x` hace inducción con la forma de la definición de `f`: un caso por rama, con las condiciones de los `if` como hipótesis. Lean genera el principio `f.induct` al definir la función.
- Cuando una inducción se atasca, la meta dice qué lema falta. Encontrarlo, o encontrar el enunciado generalizado, es la parte de la prueba que no se automatiza.
- La inducción no introduce axiomas.

## Conceptos introducidos

- `nat_iter` (esquema de recursión) y `nat_ind` (principio de inducción) como funciones recursivas; principio de inducción sobre `Nat` como teorema; `zero_add_ind` (sección 22.1)
- Recursor; `Nat.rec`, sus argumentos (`motive`, casos, valor); las dos lecturas, recursión e inducción; `addRec`; reglas de cómputo del recursor; `List.rec`, `Bool.rec`, `False.rec`, `Exists.rec`; la restricción de eliminación como tipo del recursor; las definiciones recursivas se traducen a recursores (sección 22.2)
- `induction … with | zero => … | succ k ih => …`; hipótesis de inducción (en la táctica); `induction` frente a `cases`; error `Alternative … has not been provided`; `Nat.recAux`; los tres tiempos de una prueba por inducción; `zero_add`, `sumOdds_eq` (sección 22.3)
- Inducción sobre listas (`nil`, `cons x xs ih`); funciones propias `Lst.append`, `Lst.length`, `Lst.map`; `append_nil`, `append_assoc`, `length_append`, `length_map`; elección de la variable de inducción (sección 22.4)
- Hipótesis de inducción demasiado débil; `generalizing`; alternativa con `∀` e `intro`; `Lst.reverse`, `Lst.revAcc`; `revAcc_eq`, `revAcc_nil`; lema auxiliar más general que el teorema (sección 22.5)
- Inducción estructural; `Tree.rec`; dos hipótesis de inducción; `Tree.mirror`, `Tree.mirror_mirror`, `Tree.size_mirror` (sección 22.6)
- `fun_induction`; principio de inducción funcional `f.induct`; `halve`, `halve_le`; `merge`, `merge_length`; ramas con condiciones como hipótesis; prueba recursiva por ecuaciones como alternativa; inducción fuerte y `Nat.strongRecOn` (solo en «Para profundizar») (sección 22.7)
- `Lst.reverse_append`, `Lst.reverse_reverse`; método: leer el lema que falta en la meta atascada; la inducción no introduce axiomas (sección 22.8)
