# Capítulo 10. Polimorfismo y funciones de orden superior

## Objetivos de aprendizaje

Al terminar este capítulo sabrás:

- escribir funciones y tipos genéricos, con los tipos como argumentos explícitos o implícitos, y pasar a mano un argumento implícito cuando Lean no lo deduce;
- usar los tipos genéricos de la biblioteca: `Option` para un resultado que puede faltar, `Prod` para un par, `Sum` para una alternativa, `List` y `Array` para las colecciones;
- sustituir una recursión escrita a mano por `map`, `filter` o `foldl`, y pasar funciones como argumentos de otras;
- acceder a un array con `a[i]?` y con `a[i]!`, y explicar por qué `a[i]` a secas pide una demostración;
- programar la ordenación por inserción, que el capítulo 24 verificará;
- leer una función genérica como una demostración que vale para cualquier proposición.

## Prerrequisitos

Del registro de conceptos, este capítulo usa:

- del [capítulo 9](09-recursion-y-totalidad.md): la recursión estructural, las definiciones por ecuaciones, los acumuladores y `termination_by`;
- del [capítulo 8](08-datos.md): `structure`, `inductive`, `match`, los tipos `MyList` y `Tree`, las estructuras `NatAndString` y `NatOrString` de la sección 8.7, y `deriving Repr`;
- del [capítulo 7](07-expresiones-y-funciones.md): `fun`, la currificación y la aplicación parcial, la abreviatura `(· + 1)`, el operador `|>`, la función `twice` y la frase «`Type` es el tipo de los tipos de datos»;
- de los capítulos [1](01-tipos-habitados.md) y [4](04-la-correspondencia.md): las funciones genéricas de Python y TypeScript (`def f[A, B]`, `function f<A, B>`), la lectura de una firma como enunciado, la diferencia entre una unión con etiqueta y una sin ella (sección 4.5) y el catálogo de «pruebas de lo falso» (sección 4.6).

Los ejemplos están en `codigo/Cap10.lean`, y las comparaciones con Python y TypeScript, en `codigo/cap10.py` y `codigo/cap10.ts`.

## Motivación: la misma función, escrita dos veces

La lista `MyList` del capítulo 8 contenía naturales y nada más. Para una lista de cadenas hay que declarar otro tipo, y para contar sus elementos, otra función:

```lean
inductive StringList where
  | nil
  | cons (head : String) (tail : StringList)
deriving Repr

def StringList.length : StringList → Nat
  | .nil => 0
  | .cons _ tail => 1 + tail.length
```

Compara `StringList.length` con la `MyList.length` del capítulo 9. Son el mismo texto. La función no mira los elementos, solo los cuenta, y aun así hay que escribirla una vez por cada tipo de elemento. Lo mismo pasaría con `append`, con `reverse` y con todas las demás.

En Python y en TypeScript nadie trabaja así. Desde la primera página de este libro hemos escrito funciones genéricas, como `def swap[A, B](p: tuple[A, B]) -> tuple[B, A]`, y hemos usado `list[A]` sin pensar en ello. En Lean todavía no: todo lo que hemos definido en los capítulos 7, 8 y 9 trabajaba con tipos concretos.

Hay una segunda repetición, menos visible. Estas dos funciones recorren una lista de cadenas y transforman cada elemento, una pasándolo a mayúsculas y otra añadiéndole un signo:

```lean
def StringList.shout : StringList → StringList
  | .nil => .nil
  | .cons head tail => .cons head.toUpper tail.shout

def StringList.exclaim : StringList → StringList
  | .nil => .nil
  | .cons head tail => .cons (head ++ "!") tail.exclaim
```

Aquí lo que se repite es el recorrido, y lo que cambia es la operación que se hace con cada elemento. Para escribir el recorrido una sola vez, la operación tiene que ser un argumento: una función que recibe otra función.

Este capítulo trata de las dos maneras de no repetirse: definiciones que valen para cualquier tipo, y funciones que reciben como argumento la parte que varía. Con ellas llega la mayor parte de la biblioteca de Lean que se usa a diario.

## 10.1 Funciones genéricas

### El tipo como argumento

La función identidad devuelve lo que recibe. Para que valga con cualquier tipo, en Lean se hace lo más directo: el tipo es un argumento más.

```lean
def identityOf (α : Type) (x : α) : α := x

#eval identityOf Nat 5            -- 5
#eval identityOf String "hola"    -- "hola"
```

`identityOf` tiene dos parámetros. El primero, `α`, es un tipo: su anotación es `Type` que, como dijo la sección 7.2, es el tipo de los tipos de datos. El segundo, `x`, es un valor de ese tipo. La letra griega se escribe `\a` en el editor (y `β` y `γ`, que usaremos enseguida, `\b` y `\g`). No es obligatoria, pero es la costumbre en Lean para las variables de tipo, como lo son `A` y `B` en Python.

No hay ninguna sintaxis especial, ni corchetes ni signos de menor y mayor. En Lean un tipo como `Nat` es una expresión, y se puede pasar a una función igual que un número. `identityOf Nat` es una aplicación parcial:

```lean
#check (identityOf)        -- identityOf : (α : Type) → α → α
#check (identityOf Nat)    -- identityOf Nat : Nat → Nat
```

El tipo de `identityOf` tiene algo que no habíamos visto: una flecha cuyo primer argumento lleva nombre, `(α : Type) → α → α`. El nombre hace falta porque el resto del tipo lo menciona: el tipo del segundo argumento y el del resultado dependen de *qué* se pase como primer argumento. Es el tipo función dependiente que la sección 4.2 anunció, y el capítulo 16 lo estudia. Aquí basta con leerlo así: «dame un tipo `α`; te devuelvo una función de `α` en `α`».

> **Definición (Polimorfismo).** Una definición es *polimórfica* (polymorphic), o *genérica*, si tiene parámetros que son tipos. La misma definición sirve para todos los tipos que se le pasen.

### Argumentos implícitos

Escribir `identityOf Nat 5` es redundante. El `5` ya dice que el tipo es `Nat`, y Lean podría deducirlo. Para eso los parámetros se declaran entre llaves:

```lean
def identity {α : Type} (x : α) : α := x

#eval identity 5         -- 5
#eval identity "hola"    -- "hola"
#check identity 5        -- identity 5 : Nat
```

> **Nuevo concepto (Argumento implícito).** Un parámetro declarado entre llaves, como `{α : Type}`, es un *argumento implícito* (implicit argument): quien llama a la función no lo escribe, y Lean lo deduce de los demás argumentos o del tipo que se espera como resultado. Sigue siendo un argumento de la función; lo único que cambia es quién lo rellena.

En `identity 5`, Lean ve que `x` es `5`, un `Nat`, y concluye que `α` es `Nat`. Es lo que hacen mypy y tsc cuando llamas a `identity(5)` sin decir cuánto vale `A`.

A veces hace falta dar el argumento a mano, o conviene verlo. Hay dos maneras:

```lean
#check @identity                    -- @identity : {α : Type} → α → α
#eval @identity Nat 5               -- 5
#eval identity (α := String) "hola" -- "hola"
#check (@identity Nat)              -- identity : Nat → Nat
```

> **Nuevo concepto (`@`).** Una arroba delante del nombre de una función, `@f`, convierte en explícitos todos sus argumentos implícitos: hay que escribirlos, en su orden. La forma `f (α := T)` da un solo argumento implícito, por su nombre, y deja los demás como estaban.

`#check @identity` es la manera de ver el tipo completo de una función genérica, con las llaves que marcan qué argumentos son implícitos. La usaremos a menudo con las funciones de la biblioteca.

Varias variables de tipo se declaran juntas. Estas son las versiones genéricas de `twice`, que en el capítulo 7 solo valía para `Nat`, y de la composición:

```lean
def twice {α : Type} (f : α → α) (x : α) : α := f (f x)

def compose {α β γ : Type} (f : α → β) (g : β → γ) : α → γ :=
  fun x => g (f x)

#eval twice (· + 3) 10                           -- 16
#eval twice (· ++ "!") "hola"                    -- "hola!!"
#eval compose String.length (· * 2) "hola"       -- 8
#check @compose
-- @compose : {α β γ : Type} → (α → β) → (β → γ) → α → γ
```

En `twice (· ++ "!") "hola"`, Lean deduce que `α` es `String`. En la llamada a `compose` deduce tres tipos: `α` es `String`, `β` es `Nat` y `γ` es `Nat`. Esa llamada junta además dos cosas de la sección 7.3. `compose` tiene dos parámetros y devuelve una función, y en `compose String.length (· * 2) "hola"` esa función se aplica enseguida a `"hola"`: es `(compose String.length (· * 2)) "hola"`.

> **Advertencia (una variable de tipo sin declarar).** Si en la cabecera de una definición usas un nombre de tipo que no existe, Lean 4.36.0 no protesta: lo toma por una variable de tipo y la añade él mismo como argumento implícito. Así, `def typo (n : Nta) : Nta := n` se acepta, y es una función genérica sobre un tipo cualquiera llamado `Nta`; el error por haber escrito mal `Nat` aparecerá más tarde y en otro sitio. Este libro declara siempre las variables de tipo, y te recomendamos lo mismo.

### Comparación con Python y TypeScript

Las mismas funciones, en los lenguajes de la Parte I:

```python
def identity[A](x: A) -> A:
    return x


def twice[A](f: Callable[[A], A], x: A) -> A:
    return f(f(x))


def compose[A, B, C](f: Callable[[A], B], g: Callable[[B], C]) -> Callable[[A], C]:
    def composed(x: A) -> C:
        return g(f(x))

    return composed
```

```typescript
function identity<A>(x: A): A {
  return x;
}

function twice<A>(f: (x: A) => A, x: A): A {
  return f(f(x));
}

function compose<A, B, C>(f: (x: A) => B, g: (y: B) => C): (x: A) => C {
  return (x) => g(f(x));
}

console.log(identity<number>(5)); // 5
```

`[A]` y `<A>` hacen el papel de `{α : Type}`: declaran una variable de tipo que el verificador deduce en cada llamada. TypeScript permite además darla a mano, con `identity<number>(5)`, que es su `@identity Nat 5`.

La diferencia es de naturaleza. En Python y en TypeScript los parámetros de tipo pertenecen a un nivel aparte del lenguaje, con su propia sintaxis, que solo existe para el verificador. En Lean `α` es un argumento corriente, de tipo `Type`, y `identityOf` es una función corriente de dos argumentos. Lean no tiene un lenguaje para los valores y otro para los tipos, y eso es lo que más adelante permitirá que un tipo dependa de un número, o que un enunciado hable de un programa.

## 10.2 Tipos genéricos

### Una lista de cualquier cosa

Los tipos también pueden tener parámetros. Esta es la lista del capítulo 8, con el tipo de los elementos convertido en parámetro:

```lean
inductive MyList (α : Type) where
  | nil
  | cons (head : α) (tail : MyList α)
deriving Repr
```

La declaración sustituye a la de entonces. Se lee: para cada tipo `α`, `MyList α` es el tipo de las listas de elementos de `α`. La lista vacía lo es, y también un elemento de `α` seguido de una `MyList α`.

```lean
def oneTwoThree : MyList Nat := .cons 1 (.cons 2 (.cons 3 .nil))
def greetings : MyList String := .cons "hola" (.cons "adiós" .nil)

#eval greetings
-- MyList.cons "hola" (MyList.cons "adiós" (MyList.nil))

#check (MyList)        -- MyList : Type → Type
#check MyList Nat      -- MyList Nat : Type
#check @MyList.cons    -- @MyList.cons : {α : Type} → α → MyList α → MyList α
```

`MyList Nat` y `MyList String` son tipos. `MyList`, a secas, no lo es: su tipo es `Type → Type`, una función que recibe un tipo y devuelve otro. Si lo usas donde hace falta un tipo, como en `def empty : MyList := .nil`, Lean responde que esperaba un tipo y ha recibido otra cosa:

```text
Pruebas.lean:6:12: error: type expected, got
  (MyList : Type → Type)
```

Los constructores son funciones genéricas, con el parámetro del tipo como argumento implícito. Todos los elementos de una lista comparten el tipo `α`, y no se pueden mezclar: en una `MyList Nat`, Lean rechaza `.cons 1 (.cons "dos" .nil)` con un `Application type mismatch`, porque `"dos"` no es un `Nat`.

> **Advertencia (cuando Lean no puede deducirlo).** Un argumento implícito solo se puede deducir si aparece en el tipo de algo que sí se escribe. Si los datos no lo determinan, Lean lo dice. Con la lista vacía no hay ningún dato del que deducirlo, y esto es lo que responde `#eval MyList.nil`:
>
> ```text
> Pruebas.lean:6:6: error: don't know how to synthesize implicit argument `α`
>   @MyList.nil ?m.2
> context:
> ⊢ Type
> ```
>
> «No sé cómo sintetizar el argumento implícito `α`». Una lista vacía ¿de qué? El mensaje muestra la llamada con todos los argumentos a la vista, `@MyList.nil ?m.2`, donde `?m.2` es el hueco que no ha sabido rellenar, y tras el `⊢`, lo que debería ir en él: un `Type`. El remedio es dar la información que falta, con una adscripción, `(MyList.nil : MyList Nat)`, o con `@MyList.nil Nat`.

Las funciones sobre `MyList α` son genéricas, y esta vez basta con escribirlas una vez:

```lean
def MyList.length {α : Type} : MyList α → Nat
  | .nil => 0
  | .cons _ tail => 1 + tail.length

#eval oneTwoThree.length    -- 3
#eval greetings.length      -- 2
```

El cuerpo es el de las dos versiones de la motivación. Lo nuevo es la cabecera, que dice para qué listas vale: para las de cualquier tipo `α`.

Con el árbol se hace lo mismo:

```lean
inductive Tree (α : Type) where
  | leaf
  | node (left : Tree α) (value : α) (right : Tree α)
deriving Repr

def Tree.size {α : Type} : Tree α → Nat
  | .leaf => 0
  | .node left _ right => left.size + 1 + right.size

def wordTree : Tree String := .node (.node .leaf "a" .leaf) "b" .leaf

#eval wordTree.size    -- 2
```

### `Option`: un resultado que puede faltar

El capítulo 8 dejó un problema pendiente. El primer elemento de una lista no existe si la lista está vacía, y una función total tiene que devolver algo. `MyList.headOr` lo resolvía pidiendo un valor de reserva, y la división lo resuelve con un valor convenido, `7 / 0 = 0`. Las dos soluciones tienen el mismo defecto: quien recibe el resultado no puede distinguir un `0` de verdad de un `0` de compromiso.

La solución honrada es cambiar el tipo del resultado por otro que tenga un valor más, con el significado «no hay». La biblioteca lo trae, y su declaración es, en esencia, esta:

```lean
inductive Option (α : Type) where
  | none
  | some (value : α)
```

> **Nuevo concepto (`Option`).** Un valor de tipo `Option α` es `none`, que significa «no hay resultado», o `some x`, con `x` de tipo `α`. Es el tipo de los resultados que pueden faltar. Sus constructores se escriben sin prefijo y sin punto, `none` y `some`, también en los patrones.

Con él, el primer elemento se puede pedir sin valor de reserva:

```lean
def MyList.head? {α : Type} : MyList α → Option α
  | .nil => none
  | .cons head _ => some head

#eval oneTwoThree.head?                  -- some 1
#eval greetings.head?                    -- some "hola"
#eval (MyList.nil : MyList Nat).head?    -- none
```

El signo de interrogación forma parte del nombre. Es una convención de la biblioteca de Lean: una función cuyo nombre acaba en `?` devuelve un `Option`.

Un `Option Nat` no es un `Nat`. No se puede sumar, ni pasar a una función que espere un número: `def first : Nat := oneTwoThree.head?` es un `Type mismatch`. Para llegar al número hay que hacer un `match`, y el `match` obliga a decir qué se hace cuando no hay nada:

```lean
def describeHead (l : MyList Nat) : String :=
  match l.head? with
  | none => "la lista está vacía"
  | some n => s!"la lista empieza por {n}"

#eval describeHead oneTwoThree    -- "la lista empieza por 1"
#eval describeHead .nil           -- "la lista está vacía"
```

Esa es la ventaja sobre el valor convenido: el caso sin resultado está en el tipo, y la exhaustividad de `match` impide olvidarlo. La división, con el divisor cero tratado como lo que es:

```lean
def safeDiv (n d : Nat) : Option Nat :=
  if d = 0 then none else some (n / d)

#eval safeDiv 7 2    -- some 3
#eval safeDiv 7 0    -- none
```

La biblioteca tiene funciones para los usos más frecuentes de un `Option`, y muchas funciones que lo devuelven:

```lean
#eval (safeDiv 7 0).getD 0             -- 0
#eval (safeDiv 7 2).map (· + 1)        -- some 4
#eval (safeDiv 7 0).map (· + 1)        -- none
#eval (safeDiv 7 2).isSome             -- true
#eval "42".toNat?                      -- some 42
#eval "cuarenta".toNat?                -- none

#check @Option.getD    -- @Option.getD : {α : Type u_1} → Option α → α → α
```

`Option.getD` extrae el valor, o devuelve el valor por omisión que se le da (la D es de *default*): es `headOr`, pero ahora la decisión la toma quien usa el resultado. `Option.map` aplica una función al contenido, si lo hay. `String.toNat?` intenta leer un número en una cadena.

En el tipo de `Option.getD` no pone `Type`, sino `Type u_1`. Lo verás en casi todas las funciones de la biblioteca. Están escritas para valer con más tipos que los de `Type`, y `u_1` es un parámetro que dice con cuáles. Hasta el capítulo 15, que explica esa jerarquía, lee `Type u_1` como `Type`.

### Comparación: `T | None` y `T | undefined`

Python y TypeScript expresan lo mismo con una unión:

```python
def head[A](xs: list[A]) -> A | None:
    if len(xs) == 0:
        return None
    return xs[0]
```

```typescript
function head<A>(xs: A[]): A | undefined {
  return xs[0];
}
```

`A | None` (que antes de Python 3.10 se escribía `Optional[A]`) también obliga a comprobar: mypy y tsc rechazan `head(xs) + 1`. La diferencia es la que estudió la sección 4.5. Estas uniones no llevan etiqueta, y `Option` sí: `some` es un constructor que envuelve el valor. Se nota cuando el propio valor puede ser «nada». Una lista de lecturas de un sensor, en la que `None` significa «el sensor no respondió»:

```python
readings: list[int | None] = [None, 21, 19]
no_readings: list[int | None] = []

print(head(readings))  # None
print(head(no_readings))  # None
```

Las dos llamadas devuelven `None`, y no hay manera de saber si la lista estaba vacía o si su primera lectura falló. El tipo del resultado, `int | None | None`, es el mismo que `int | None`. En Lean los dos casos son valores distintos:

```lean
def readings : MyList (Option Nat) := .cons none (.cons (some 21) .nil)

#eval readings.head?                              -- some none
#eval (MyList.nil : MyList (Option Nat)).head?    -- none
#check readings.head?    -- readings.head? : Option (Option Nat)
```

`some none` dice «hay un primer elemento, y es una lectura fallida»; `none`, «no hay primer elemento».

### `Prod`: pares

Para devolver dos resultados hace falta un par. El tipo de los pares es `Prod α β`, y no hay nada nuevo en él. Es una estructura con dos parámetros de tipo y dos campos:

```lean
structure Prod (α β : Type) where
  fst : α
  snd : β
```

Con lo que sabes del capítulo 8, un par sería `Prod.mk 3 "tres"`, de tipo `Prod Nat String`, y sus componentes se leerían con `.fst` y `.snd`. Casi nunca se escribe así, porque cada pieza tiene su abreviatura. `α × β`, con el símbolo `×` (`\times`), es `Prod α β`. `(a, b)` es `Prod.mk a b`, o `⟨a, b⟩`. Y `.1` y `.2` son los campos `.fst` y `.snd`:

```lean
def divMod (n d : Nat) : Nat × Nat := (n / d, n % d)

#eval divMod 17 5        -- (3, 2)
#eval (divMod 17 5).1    -- 3
#eval (divMod 17 5).2    -- 2
#check (3, "tres")       -- (3, "tres") : Nat × String
```

La estructura `NatAndString` de la sección 8.7 era el caso particular `Nat × String`, con otros nombres.

Un par se puede desmontar con un patrón, en un `match` o directamente en un `let`:

```lean
def describeDivision (n d : Nat) : String :=
  let (q, r) := divMod n d
  s!"{n} = {d} × {q} + {r}"

#eval describeDivision 17 5    -- "17 = 5 × 3 + 2"
```

No hay un tipo aparte para las ternas. `(1, "a", true)` es un par cuyo segundo componente es otro par, y su tipo, `Nat × String × Bool`, se lee `Nat × (String × Bool)`.

En Python el tipo es `tuple[int, str]` y en TypeScript `[number, string]`, como en el capítulo 1. Para más de dos o tres datos, en los tres lenguajes es preferible una estructura con campos con nombre: `p.2.1` dice menos que `p.price`.

### `Sum`: una alternativa

El tercer tipo genérico básico es la suma: `Sum α β`, que se escribe `α ⊕ β` (`\oplus`). Un valor suyo es un `α` o un `β`, con una etiqueta que dice cuál:

```lean
inductive Sum (α β : Type) where
  | inl (value : α)
  | inr (value : β)
```

Los constructores se llaman `inl` e `inr`, de «inyección izquierda» e «inyección derecha»: son las $\mathsf{in}_1$ e $\mathsf{in}_2$ del capítulo 3. `NatOrString`, de la sección 8.7, era `Nat ⊕ String`.

```lean
def parseOrKeep (s : String) : Nat ⊕ String :=
  match s.toNat? with
  | some n => .inl n
  | none => .inr s

def describe : Nat ⊕ String → String
  | .inl n => s!"el número {n}"
  | .inr s => s!"el texto «{s}»"

#eval parseOrKeep "42"                -- Sum.inl 42
#eval describe (parseOrKeep "42")     -- "el número 42"
#eval describe (parseOrKeep "hola")   -- "el texto «hola»"
```

`Sum` es el `Either` que construimos a mano en Python y TypeScript en los capítulos 3 y 4. Se usa menos que `Prod` y que `Option`: cuando las dos variantes significan algo concreto, es más claro declarar un tipo inductivo propio con nombres que lo digan, como `Shape`. Su papel en este libro es otro. `Prod` y `Sum` son el producto y la suma del cálculo lambda, en versión genérica, y volverán en la sección 10.7 como la conjunción y la disyunción.

## 10.3 `List`

### La lista de la biblioteca

La lista que se usa en Lean es `List α`. Su declaración es la de `MyList`:

```lean
inductive List (α : Type) where
  | nil
  | cons (head : α) (tail : List α)
```

Lo que la biblioteca añade es notación y varios cientos de funciones. La lista vacía se escribe `[]`; `x :: xs` es `List.cons x xs`, la lista con cabeza `x` y cola `xs`; y los elementos entre corchetes, separados por comas, forman la lista entera:

```lean
def primes : List Nat := [2, 3, 5, 7]
def words : List String := ["sol", "luna", "mar"]

#eval 1 :: primes             -- [1, 2, 3, 5, 7]
#eval 1 :: 2 :: []            -- [1, 2]
#check [(1, "uno"), (2, "dos")]
-- [(1, "uno"), (2, "dos")] : List (Nat × String)
```

`::` asocia a la derecha: `1 :: 2 :: []` es `1 :: (2 :: [])`. `[2, 3, 5, 7]` es otra manera de escribir `2 :: 3 :: 5 :: 7 :: []`, o sea, cuatro `cons` y un `nil`. En cuanto a la precedencia, `::` liga más débil que la aplicación y que `*`, pero más fuerte que `+`: `x + 1 :: xs` se lee `x + (1 :: xs)`, que es un error. Ante la duda, pon paréntesis: `(x + 1) :: xs`. La lista es una lista enlazada inmutable, como `MyList`: añadir un elemento por delante es inmediato y no modifica la lista original; llegar al elemento *n*-ésimo cuesta *n* pasos.

Las tres notaciones sirven también como patrones:

```lean
def sumList : List Nat → Nat
  | [] => 0
  | x :: xs => x + sumList xs

def firstTwo {α : Type} : List α → Option (α × α)
  | x :: y :: _ => some (x, y)
  | _ => none

#eval sumList primes    -- 17
#eval firstTwo words    -- some ("sol", "luna")
#eval firstTwo [1]      -- none
```

`sumList` es `MyList.sum` con la notación nueva: una alternativa para `[]` y otra para `x :: xs`, con la llamada recursiva sobre la cola. La recursión estructural funciona igual. `firstTwo` muestra un patrón anidado, `x :: y :: _`, que coincide con las listas de dos o más elementos, y un resultado que combina `Option` con `×`.

### Funciones de la biblioteca

Casi todo lo que escribimos a mano para `MyList` en el capítulo 9 está ya hecho para `List`:

```lean
#eval primes.length         -- 4
#eval primes ++ [11, 13]    -- [2, 3, 5, 7, 11, 13]
#eval primes.reverse        -- [7, 5, 3, 2]
#eval primes.head?          -- some 2
#eval primes.getLast?       -- some 7
#eval primes.take 2         -- [2, 3]
#eval primes.drop 2         -- [5, 7]
#eval primes.isEmpty        -- false
#eval primes.contains 5     -- true
#eval primes.zip words      -- [(2, "sol"), (3, "luna"), (5, "mar")]
#eval List.range 5          -- [0, 1, 2, 3, 4]
#eval List.replicate 3 "eco"    -- ["eco", "eco", "eco"]
#eval primes[2]?            -- some 5
#eval primes[9]?            -- none
```

El operador `++`, que conocías para las cadenas, concatena listas. `List.zip` empareja los elementos de dos listas hasta que se acaba la más corta. `List.range n` es la lista de los naturales menores que `n`. Y `l[i]?` es el elemento que ocupa la posición `i`, contando desde cero, envuelto en un `Option` porque la posición puede no existir.

Las que reciben la lista como primer argumento se llaman con la notación de punto, porque sus nombres completos empiezan por `List.`: `primes.length` es `List.length primes`. La regla de la sección 7.1 necesita aquí una precisión: lo que va delante del punto ocupa el primer argumento explícito *cuyo tipo es `List`*, que no siempre es el primero de todos. Por eso `primes.map f`, que verás enseguida, es `List.map f primes`, y por eso funcionaba `(safeDiv 7 2).map (· + 1)` con `Option.map`. Son funciones genéricas con el tipo de los elementos como argumento implícito:

```lean
#check @List.length     -- @List.length : {α : Type u_1} → List α → Nat
#check @List.reverse    -- @List.reverse : {α : Type u_1} → List α → List α
#check @List.zip
-- @List.zip : {α : Type u_1} → {β : Type u_2} → List α → List β → List (α × β)
```

No hace falta aprenderse la lista. En el editor, escribe `primes.` y espera: la extensión de Lean propone las funciones disponibles, con su tipo. Y ante un nombre que hayas visto en otra parte, `#check` dice en un segundo si existe y qué tipo tiene. La biblioteca cambia de una versión a otra, y algunos nombres que encontrarás en textos antiguos ya no existen.

## 10.4 Funciones de orden superior

### `map`: transformar cada elemento

Estas dos funciones hacen con una `List` lo que las dos últimas de la motivación hacían con una `StringList`: recorrerla y transformar cada elemento.

```lean
def doubleAll : List Nat → List Nat
  | [] => []
  | x :: xs => (2 * x) :: doubleAll xs

def lengths : List String → List Nat
  | [] => []
  | s :: ss => s.length :: lengths ss
```

Solo se diferencian en la operación que aplican. Si esa operación se convierte en un argumento, queda una sola función:

```lean
def mapList {α β : Type} (f : α → β) : List α → List β
  | [] => []
  | x :: xs => f x :: mapList f xs

#eval mapList (· * 2) primes          -- [4, 6, 10, 14]
#eval mapList String.length words     -- [3, 4, 3]
```

`mapList` recibe una función `f`, de `α` en `β`, y una lista de `α`, y devuelve la lista de los resultados de aplicar `f` a cada elemento. Es genérica en los dos tipos, que pueden ser distintos: en la segunda llamada, `α` es `String` y `β` es `Nat`.

> **Definición (Función de orden superior).** Una *función de orden superior* (higher-order function) es una función que recibe otras funciones como argumentos o que devuelve una función como resultado.

El concepto no es nuevo: `twice` y `compose` lo son, y con la currificación toda función de dos argumentos devuelve una función. Lo nuevo es el uso. En la programación funcional, las funciones de orden superior ocupan el lugar de los bucles: en vez de escribir el recorrido cada vez, se le pasa a una función que ya sabe recorrer la parte que cambia.

La biblioteca tiene esta función con el nombre `List.map`:

```lean
#eval primes.map (· * 2)                   -- [4, 6, 10, 14]
#eval words.map String.length              -- [3, 4, 3]
#eval words.map (fun w => w ++ "!")        -- ["sol!", "luna!", "mar!"]
#eval primes.map (fun n => (n, n * n))     -- [(2, 4), (3, 9), (5, 25), (7, 49)]

#check @List.map
-- @List.map : {α : Type u_1} → {β : Type u_2} → (α → β) → List α → List β
```

La función que se pasa puede tener nombre, como `String.length`; ser una función anónima escrita con `fun`; o una abreviatura con `·`, de la sección 7.5. `map` no cambia el número de elementos ni su orden: la lista que devuelve tiene siempre la longitud de la que recibe.

### `filter`: quedarse con algunos

La segunda función clásica recibe una condición y conserva los elementos que la cumplen. Una condición sobre los elementos de `α` es una función de tipo `α → Bool`, a la que se suele llamar *predicado* (predicate):

```lean
def filterList {α : Type} (p : α → Bool) : List α → List α
  | [] => []
  | x :: xs => if p x then x :: filterList p xs else filterList p xs

#eval filterList (· > 3) primes    -- [5, 7]
```

En la biblioteca es `List.filter`, y la acompañan otras funciones que reciben un predicado:

```lean
#eval primes.filter (· > 3)                       -- [5, 7]
#eval words.filter (fun w => w.length == 3)       -- ["sol", "mar"]
#eval (List.range 10).filter (· % 3 == 0)         -- [0, 3, 6, 9]
#eval primes.all (· > 1)                          -- true
#eval primes.any (· > 6)                          -- true
#eval primes.find? (· > 4)                        -- some 5
```

`List.all` dice si todos los elementos cumplen el predicado; `List.any`, si lo cumple alguno; `List.find?` devuelve el primero que lo cumple, si lo hay. En `(· > 3)` la comparación es una proposición y no un `Bool`, pero donde se espera un `Bool` Lean la convierte sola, como vimos en la sección 7.7.

### `foldl`: reducir a un valor

`map` y `filter` devuelven listas. La tercera función clásica reduce la lista a un único valor. Mira la suma de la sección 10.3 y un producto escrito igual:

```lean
def productList : List Nat → Nat
  | [] => 1
  | x :: xs => x * productList xs
```

Entre `sumList` y `productList` cambian dos cosas: el resultado para la lista vacía, `0` o `1`, y la operación con que se combina cada elemento, `+` o `*`. Convertidas en argumentos, y con el acumulador de la sección 9.2:

```lean
def foldList {α β : Type} (f : β → α → β) (init : β) : List α → β
  | [] => init
  | x :: xs => foldList f (f init x) xs

#eval foldList (· + ·) 0 primes    -- 17
#eval foldList (· * ·) 1 primes    -- 210
```

`foldList` lleva un acumulador, que empieza valiendo `init`. Hay una tercera novedad, además de los dos argumentos: el acumulador tiene su propia variable de tipo, `β`, porque no tiene por qué ser del tipo de los elementos. Por eso `f` es asimétrica: recibe el acumulador y un elemento, y devuelve el acumulador nuevo. Por cada elemento `x`, de izquierda a derecha, lo sustituye por `f acumulador x`. Al acabarse la lista, el acumulador es el resultado.

```text
  foldList (· + ·) 0 [2, 3, 5]
= foldList (· + ·) (0 + 2) [3, 5]
= foldList (· + ·) (2 + 3) [5]
= foldList (· + ·) (5 + 5) []
= 10
```

Es la función `go` de `sumToAcc`, del capítulo 9, con la operación y el valor inicial como parámetros. Compárala también con este bucle de Python: `acc = init`, y después `for x in xs: acc = f(acc, x)`. Un `foldl` es ese bucle. La función `f` es el cuerpo, y el acumulador, la variable que el cuerpo va cambiando.

En la biblioteca se llama `List.foldl`, de *fold left*, «plegar desde la izquierda»:

```lean
#eval primes.foldl (· + ·) 0                            -- 17
#eval primes.foldl max 0                                -- 7
#eval words.foldl (fun acc w => acc + w.length) 0       -- 10
#eval primes.foldl (fun acc x => x :: acc) []           -- [7, 5, 3, 2]

#check @List.foldl
-- @List.foldl : {α : Type u_1} → {β : Type u_2} → (α → β → α) → α → List β → α
```

El acumulador no tiene por qué ser del tipo de los elementos: en el tercer ejemplo los elementos son cadenas y el acumulador, un número. En el cuarto es una lista, y el resultado es la lista invertida: es `MyList.reverse`, del capítulo 9, en una línea. (En el tipo que muestra `#check`, la biblioteca llama `α` al tipo del acumulador y `β` al de los elementos, al revés que nosotros. Los nombres de las variables de tipo no significan nada.)

Existe también `List.foldr`, que pliega desde la derecha. Con una operación que deja ver los paréntesis se aprecia la diferencia:

```lean
#eval words.foldl (fun acc w => s!"({acc} {w})") "·"    -- "(((· sol) luna) mar)"
#eval words.foldr (fun w acc => s!"({w} {acc})") "·"    -- "(sol (luna (mar ·)))"
```

`foldr` sigue la forma de la propia lista, con `f` en el lugar de cada `::` y el valor inicial en el lugar de `[]`. Tal como está definida no es recursiva de cola (al ejecutar, la biblioteca la sustituye por una versión que sí lo es; una `foldr` escrita a mano no tiene esa ayuda). Cuando el orden no importa, como en una suma, se usa `foldl`.

### Encadenar

Las tres funciones se combinan. La suma de los cuadrados de los impares menores que 10:

```lean
#eval (((List.range 10).filter (· % 2 == 1)).map (· ^ 2)).foldl (· + ·) 0    -- 165

#eval List.range 10
  |>.filter (· % 2 == 1)
  |>.map (· ^ 2)
  |>.foldl (· + ·) 0
-- 165
```

La segunda forma usa `|>.`, una variante del operador `|>` de la sección 7.5: `e |>.f x` significa `(e).f x`. Permite escribir una cadena de transformaciones de arriba abajo, en el orden en que ocurren, sin acumular paréntesis.

En Python lo habitual es una lista por comprensión, aunque existen `map`, `filter` y `functools.reduce`; en TypeScript, los métodos de los arrays:

```python
def add(acc: int, n: int) -> int:
    return acc + n


odd_squares = [n**2 for n in range(10) if n % 2 == 1]

print(odd_squares)  # [1, 9, 25, 49, 81]
print(reduce(add, odd_squares, 0))  # 165
```

```typescript
const oddSquares = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9]
  .filter((n) => n % 2 === 1)
  .map((n) => n ** 2);

console.log(oddSquares.reduce((acc, n) => acc + n, 0)); // 165
```

`reduce` es `foldl`. La versión de TypeScript y la de Lean se leen casi igual.

### La comparación como argumento

Una función genérica no sabe nada de su tipo `α`, y eso incluye no saber comparar sus elementos. Para buscar un elemento en una lista de cualquier tipo, la comparación tiene que llegar de fuera:

```lean
def containsBy {α : Type} (eq : α → α → Bool) (x : α) : List α → Bool
  | [] => false
  | y :: ys => eq x y || containsBy eq x ys

#eval containsBy (· == ·) 5 primes                                 -- true
#eval containsBy (fun a b => a.toUpper == b.toUpper) "MAR" words   -- true
```

Pasar la comparación a mano da libertad: en la segunda llamada se comparan las cadenas sin distinguir mayúsculas. Pero es incómodo tener que escribir `(· == ·)` cada vez que se quiere la igualdad de siempre. La función `List.contains` de la sección anterior no lo pedía, y su tipo explica cómo se las arregla:

```lean
#check @List.contains
-- @List.contains : {α : Type u_1} → [BEq α] → List α → α → Bool
```

Entre el tipo y la lista hay un argumento entre corchetes, `[BEq α]`. `BEq` es el nombre que apareció en el capítulo 8 junto a `deriving`: la capacidad de comparar con `==`. Ese argumento es la comparación, y Lean lo busca y lo pasa él solo, a partir del tipo `α`. Cómo lo hace es el tema del capítulo 11. Hasta entonces, cuando una función genérica nuestra necesite comparar, recibirá la comparación como un argumento corriente.

## 10.5 `Array`

### Arrays

Una lista enlazada es cómoda para la recursión y lenta para llegar al elemento de una posición dada. Para eso está `Array α`, que guarda sus elementos en posiciones contiguas de memoria. Sus literales se escriben como los de las listas, con una almohadilla delante:

```lean
def scores : Array Nat := #[7, 9, 4, 10]

#eval scores.size       -- 4
#eval scores.push 6     -- #[7, 9, 4, 10, 6]
#eval scores            -- #[7, 9, 4, 10]
#eval scores.toList     -- [7, 9, 4, 10]
#eval [1, 2, 3].toArray -- #[1, 2, 3]
```

`Array.size` es el número de elementos, y `Array.push` añade uno al final. Como todo en Lean, un array es un valor inmutable: `scores.push 6` es otro array, y `scores` sigue teniendo cuatro elementos. Parece un derroche copiar el array entero para añadir un elemento, y por eso el compilador de Lean hace una optimización: si nadie más va a usar el array original, `push` lo modifica en su sitio. El significado del programa no cambia; solo el coste.

Las funciones de orden superior existen también para los arrays, y son la manera normal de recorrerlos:

```lean
#eval scores.map (· * 10)       -- #[70, 90, 40, 100]
#eval scores.filter (· ≥ 7)     -- #[7, 9, 10]
#eval scores.foldl (· + ·) 0    -- 30

def squares (n : Nat) : Array Nat :=
  (List.range n).foldl (fun acc i => acc.push (i * i)) #[]

#eval squares 6    -- #[0, 1, 4, 9, 16, 25]
```

`squares` construye un array con un `foldl` cuyo acumulador es el array: el equivalente a empezar con un array vacío y hacer `push` dentro de un bucle. El capítulo 12 presentará una notación con `for` para escribir lo mismo.

La `list` de Python y el array de JavaScript son arrays, no listas enlazadas: su análogo en Lean es `Array`, no `List`. En este libro usaremos sobre todo `List`, porque sus dos constructores hacen sencillas la recursión estructural y, más adelante, las demostraciones.

### Tres maneras de acceder a una posición

¿Qué elemento ocupa la posición `i` de un array? Depende de si la posición existe, y cada lenguaje decide qué hacer cuando no:

```python
scores = [7, 9, 4, 10]

try:
    print(scores[7])
except IndexError as error:
    print(f"IndexError: {error}")
    # IndexError: list index out of range
```

```typescript
const scores: number[] = [7, 9, 4, 10];
const ghost: number = scores[7];

console.log(ghost); // undefined
```

Python lanza una excepción. TypeScript hace algo peor: `tsc --strict` acepta que `scores[7]` sea un `number`, y al ejecutar es `undefined`. Era una de las «pruebas de lo falso» del catálogo de la sección 4.6. Lean no lanza aquí una excepción ni puede mentir sobre el tipo, y ofrece tres formas de acceso que se distinguen por lo que hacen con el índice malo.

**`a[i]?` cambia el tipo.** El resultado es un `Option`, igual que con las listas:

```lean
#eval scores[0]?            -- some 7
#eval scores[7]?            -- none
#eval scores[7]?.getD 0     -- 0
```

Es la forma segura, y la que conviene por omisión.

**`a[i]!` comprueba al ejecutar.** Devuelve el elemento directamente, sin `Option`:

```lean
#eval scores[2]!    -- 4
```

Si el índice no existe, el programa escribe un mensaje de error y sigue adelante con un valor de relleno. `#eval scores[7]!` muestra `Error: index out of bounds`, una traza de un centenar de líneas y, al final, el resultado: `0`. A esto se le llama un *pánico* (panic). No es una excepción, porque no se puede capturar ni, salvo que se configure de otro modo, interrumpe el cálculo, y para la lógica de Lean `scores[7]!` es sencillamente `0`. El signo de admiración es la otra convención de nombres de la biblioteca: una función que acaba en `!` puede entrar en pánico.

> **Advertencia (`a[i]!` necesita un valor de relleno).** Para devolver algo cuando el índice no existe, `a[i]!` necesita conocer algún valor del tipo de los elementos. Con `Nat`, `String` y otros tipos de la biblioteca, Lean lo encuentra solo (no con los tipos que hemos declarado nosotros, como `MyList Nat`). En una función genérica no puede, y `def firstOf {α : Type} (a : Array α) : α := a[0]!` se rechaza con el mensaje `failed to synthesize instance of type class Inhabited α`. `Inhabited` es la capacidad de un tipo de aportar un valor por omisión; funciona con el mismo mecanismo que `BEq`, y la explica el capítulo 11. Hasta entonces, usa `a[i]!` solo con tipos concretos.

**`a[i]` pide una demostración.** La forma sin signo devuelve el elemento, sin `Option` y sin comprobación al ejecutar. A cambio, Lean exige estar seguro, antes de ejecutar nada, de que el índice es válido:

```lean
def nth (a : Array Nat) (i : Nat) : Nat :=
  a[i]
```

```text
Pruebas.lean:2:2: error: failed to prove index is valid, possible solutions:
  - Use `have`-expressions to prove the index is valid
  - Use `a[i]!` notation instead, runtime check is performed, and 'Panic' error message is produced if index is not valid
  - Use `a[i]?` notation instead, result is an `Option` type
  - Use `a[i]'h` notation instead, where `h` is a proof that index is valid
a : Array Nat
i : Nat
⊢ i < a.size
```

El mensaje tiene la forma de los de `termination_by` del capítulo 9, y se lee igual: dados un array `a` y un natural `i`, Lean tenía que demostrar `i < a.size`, y no ha podido. Con razón, porque no es cierto para cualquier `i`. Cuando escribes `a[i]`, Lean intenta demostrar por su cuenta que el índice está dentro del array. A veces lo consigue: `#eval scores[1]` responde `9`, porque `1 < 4` se comprueba calculando. Cuando no, hay que darle la demostración, y eso es lo que proponen la primera y la cuarta sugerencia del mensaje. Las otras dos son las formas que acabamos de ver.

Esta es la primera vez que una función de la biblioteca nos pide una *prueba* como argumento, y todavía no sabemos escribirlas. `a[i]` queda como deuda para el [capítulo 21](21-automatizacion.md). Hasta entonces usaremos `a[i]?`, `a[i]!` y las funciones que recorren el array entero.

### Recorrer con un índice

Cuando hace falta el índice, el recorrido se escribe con una función auxiliar recursiva sobre él. No es estructural, porque el índice crece, y necesita la medida de la sección 9.4: lo que falta para llegar al final.

```lean
def indexOf (a : Array Nat) (x : Nat) : Option Nat :=
  go 0
where
  go (i : Nat) : Option Nat :=
    if i < a.size then
      if a[i]! = x then some i else go (i + 1)
    else none
  termination_by a.size - i

#eval indexOf scores 4    -- some 2
#eval indexOf scores 5    -- none
```

`indexOf` devuelve la primera posición en que aparece `x`, o `none` si no está. Aquí `a[i]!` nunca entra en pánico, porque la condición `i < a.size` lo protege. Pero eso lo sabemos nosotros, no Lean, que hace la comprobación al ejecutar de todos modos. Con `a[i]` y una prueba, la comprobación desaparecería. Es un adelanto de lo que significará programar con demostraciones.

## 10.6 Ejemplo mayor: ordenación por inserción

> **Ejemplo.** Queremos ordenar una lista de naturales de menor a mayor con el método de quien ordena las cartas que tiene en la mano: se toman de una en una, y cada carta se coloca en su sitio entre las que ya están ordenadas.

El método tiene dos partes, y cada una es una función recursiva estructural sobre una lista.

La primera inserta un número en una lista que ya está ordenada, de modo que siga estándolo. Recorre la lista hasta dar con un elemento que no sea menor que el nuevo, y lo coloca delante:

```lean
namespace Sorting

def insert (x : Nat) : List Nat → List Nat
  | [] => [x]
  | y :: ys => if x ≤ y then x :: y :: ys else y :: insert x ys

end Sorting
```

Si la lista está vacía, el resultado es la lista con solo `x`. Si empieza por `y`, hay dos casos. Cuando `x ≤ y`, el sitio de `x` es el primero, y la lista original va detrás, intacta. Cuando no, `y` sigue siendo el primero, y `x` se inserta en la cola. La condición `x ≤ y` es una proposición que Lean sabe decidir, como `n < m` en la sección 7.4. La recursión es estructural: la llamada recibe `ys`, la cola de la lista examinada.

Las dos funciones del ejemplo van en un espacio de nombres, `Sorting`, porque la biblioteca tiene ya una función llamada `insert`. Fuera de él, su nombre es `Sorting.insert`:

```lean
#eval Sorting.insert 4 [1, 3, 5, 7]    -- [1, 3, 4, 5, 7]
#eval Sorting.insert 9 [1, 3, 5, 7]    -- [1, 3, 5, 7, 9]
#eval Sorting.insert 4 []              -- [4]
```

La segunda parte ordena. La lista vacía ya está ordenada. Para ordenar `x :: xs`, se ordena la cola `xs` y se inserta `x` en el resultado:

```lean
namespace Sorting

def insertionSort : List Nat → List Nat
  | [] => []
  | x :: xs => insert x (insertionSort xs)

end Sorting

#eval Sorting.insertionSort [3, 1, 4, 1, 5, 9, 2, 6]    -- [1, 1, 2, 3, 4, 5, 6, 9]
#eval Sorting.insertionSort []                          -- []
```

Sigamos un cálculo corto con el razonamiento ecuacional:

```text
  insertionSort [3, 1, 2]
= insert 3 (insertionSort [1, 2])
= insert 3 (insert 1 (insertionSort [2]))
= insert 3 (insert 1 (insert 2 (insertionSort [])))
= insert 3 (insert 1 (insert 2 []))
= insert 3 (insert 1 [2])
= insert 3 [1, 2]                    porque 1 ≤ 2
= 1 :: insert 3 [2]                  porque 3 ≤ 1 no se cumple
= 1 :: 2 :: insert 3 []              porque 3 ≤ 2 no se cumple
= [1, 2, 3]
```

La recursión desmonta primero la lista entera, y las inserciones se hacen a la vuelta, empezando por el último elemento.

La forma de `insertionSort` debería sonarte: un valor para la lista vacía, y una operación que combina cada elemento con el resultado de la cola. Es un `foldr`:

```lean
#eval [3, 1, 2].foldr Sorting.insert []    -- [1, 2, 3]
```

Mantendremos la definición recursiva, porque es la que el capítulo 24 usará para razonar.

### Lo que Lean garantiza y lo que no

Lean ha aceptado las dos definiciones, y con ello ha comprobado que terminan y que dan una lista para cada lista. Nada más. No ha comprobado que el resultado esté ordenado, ni que tenga los mismos elementos que la entrada. El tipo `List Nat → List Nat` no lo dice, y una función que devolviera siempre `[]` tendría el mismo tipo.

Tampoco está escrito en ningún sitio que `insert` espere una lista ordenada. Si no lo está, el resultado tampoco:

```lean
#eval Sorting.insert 4 [7, 1, 3]    -- [4, 7, 1, 3]
```

Tenemos, pues, un programa del que *creemos* tres cosas: que `insert` conserva el orden de una lista ordenada, que `insertionSort` devuelve una lista ordenada, y que esa lista tiene los mismos elementos que la original, cada uno las mismas veces. Las pruebas con ejemplos las apoyan (el ejercicio 10.7 las automatiza), pero no las demuestran. En el [capítulo 24](24-verificacion.md) las enunciaremos en Lean y las demostraremos para todas las listas, sobre estas mismas dos definiciones.

Una nota sobre el coste. Insertar en una lista de *n* elementos puede recorrerla entera, y se hace una inserción por elemento: el número de pasos crece como el cuadrado de la longitud. Para listas largas la biblioteca ofrece una ordenación más rápida:

```lean
#eval [3, 1, 4, 1, 5].mergeSort    -- [1, 1, 3, 4, 5]
```

### La versión genérica

¿Y para ordenar cadenas, o pares? `insert` usa `≤`, que una función genérica no tiene. Como en `containsBy`, la comparación pasa a ser un argumento:

```lean
def insertBy {α : Type} (le : α → α → Bool) (x : α) : List α → List α
  | [] => [x]
  | y :: ys => if le x y then x :: y :: ys else y :: insertBy le x ys

def insertionSortBy {α : Type} (le : α → α → Bool) : List α → List α
  | [] => []
  | x :: xs => insertBy le x (insertionSortBy le xs)

#eval insertionSortBy (· ≥ ·) [3, 1, 2]
-- [3, 2, 1]
#eval insertionSortBy (fun a b => a.length ≤ b.length) ["luna", "sol", "estrella", "mar"]
-- ["sol", "mar", "luna", "estrella"]
#eval insertionSortBy (fun a b => a.2 ≤ b.2) [("ana", 31), ("luis", 25), ("eva", 28)]
-- [("luis", 25), ("eva", 28), ("ana", 31)]
```

Una sola definición ordena de mayor a menor, por longitud, o por la segunda componente de un par, según la función que reciba. Python y TypeScript hacen lo mismo con el argumento `key` de `sorted` y con la función de comparación de `sort`:

```python
print(sorted(["luna", "sol", "estrella", "mar"], key=len))
# ['sol', 'mar', 'luna', 'estrella']
```

```typescript
console.log(["luna", "sol", "estrella", "mar"].sort((a, b) => a.length - b.length));
// [ 'sol', 'mar', 'luna', 'estrella' ]
```

Lo que falta es lo mismo que faltaba con `containsBy`: que, cuando el tipo tiene un orden «de siempre», no haya que pasarlo a mano. Será el primer problema del capítulo 11.

## 10.7 Lectura lógica: una prueba para toda proposición

### Los ejemplos de la Parte I, en Lean

En el capítulo 1 leímos la firma `def swap[A, B](p: tuple[A, B]) -> tuple[B, A]` como el enunciado $A \land B \to B \land A$, y su implementación, como una demostración. La sección 4.8 mostró ese mismo `swap` como un teorema de Lean, y prometió que el término serviría también de programa, con tipos de datos en lugar de proposiciones y el producto en lugar de la conjunción. Ya se puede escribir:

```lean
namespace CurryHoward

def swap {α β : Type} : α × β → β × α :=
  fun p => ⟨p.2, p.1⟩

def orSwap {α β : Type} : α ⊕ β → β ⊕ α
  | .inl a => .inr a
  | .inr b => .inl b

def modusPonens {α β : Type} (f : α → β) (a : α) : β := f a

def curry {α β γ : Type} (f : α × β → γ) : α → β → γ :=
  fun a b => f (a, b)

end CurryHoward

#eval CurryHoward.swap (3, "tres")                    -- ("tres", 3)
#eval CurryHoward.orSwap (.inl 3 : Nat ⊕ String)      -- Sum.inr 3
#check @CurryHoward.swap
-- @CurryHoward.swap : {α β : Type} → α × β → β × α
```

(El espacio de nombres mantiene juntas estas definiciones y las distingue de las versiones que la biblioteca tiene con otros prefijos.) El cuerpo de `swap` es, letra por letra, la segunda línea del teorema de la sección 4.8: `fun p => ⟨p.2, p.1⟩`, el término $\lambda p.\, \langle \pi_2\, p, \pi_1\, p \rangle$ del capítulo 3. Allí era una demostración y aquí es un programa que Lean ejecuta. `orSwap` es la conmutatividad de la disyunción; `modusPonens`, la regla de ese nombre, que es la aplicación de una función; y `curry`, una mitad de la equivalencia entre $A \land B \to C$ y $A \to B \to C$. Con `compose`, de la sección 10.1, que es la transitividad de la implicación, son cinco de los ocho ejemplos con nombre de la Parte I.

### Qué añaden las llaves

La lectura de los tipos es la de siempre: `×` es la conjunción, `⊕` la disyunción y `→` la implicación. Lo nuevo de este capítulo son las variables de tipo, y también ellas tienen lectura.

En la Parte I decíamos que `swap` demuestra $A \land B \to B \land A$ «para cualesquiera $A$ y $B$», y esa frase iba por fuera de la fórmula: el capítulo 2 hablaba de *esquemas*. En Lean va dentro. El tipo completo de `swap` es `{α β : Type} → α × β → β × α`, y los dos primeros argumentos son los tipos. Una función genérica es una función que, para cada elección de `α` y `β`, entrega una función de `α × β` en `β × α`. Leído como enunciado: «para todo `α` y para todo `β`, `α` y `β` implica `β` y `α`».

> **Intuición (función polimórfica ↔ prueba para toda proposición).** Una función genérica demuestra su enunciado para todas las proposiciones a la vez, porque es una única definición que no sabe nada de los tipos que recibe. El «para todo» es un argumento de la función. Sigue siendo una manera de leer: `α` y `β` son aquí tipos de datos, no proposiciones. El capítulo 14 escribirá estos mismos términos con proposiciones de verdad en lugar de `Type`, y el capítulo 16 mostrará que el «para todo» de la lógica es exactamente esto, una función cuyo argumento aparece en el tipo del resultado.

Que la función no sepa nada de sus tipos es lo que da fuerza a la lectura. En Lean una función genérica no puede preguntar qué tipo le ha tocado: no hay nada parecido a `isinstance` ni a `typeof`. Solo puede hacer con sus argumentos lo que sus tipos permiten. Con un `α × β`, proyectar. Con un `α ⊕ β`, distinguir casos. Con una función, aplicarla.

### Las firmas que no se pueden implementar

Por eso hay tipos genéricos sin ningún habitante, y son los enunciados que no valen para toda proposición. La falacia de la conversa, del capítulo 1:

```lean
def converse {α β : Type} (f : α → β) : β → α :=
  fun b => f b
```

```text
Pruebas.lean:2:13: error: Application type mismatch: The argument
  b
has type
  β
but is expected to have type
  α
in the application
  f b
```

Ese intento falla, y cualquier otro fallará: con una función de `α` en `β` y un `β` no hay manera de fabricar un `α`. En Python había que respetar un pacto para llegar a esa conclusión, porque `raise` o una recursión sin fin «implementaban» la firma. En Lean no hay pacto que respetar: es un lenguaje total, y la sección 9.3 mostró qué pasa con los atajos.

Un caso más cercano a la programación diaria. ¿Por qué `MyList.headOr` pedía un valor de reserva, y por qué `Option.getD` pide uno? Porque esta función no existe:

```lean
def unwrap {α : Type} : Option α → α
  | some x => x
```

```text
Pruebas.lean:2:2: error: Missing cases:
none
```

Falta el caso `none`, y no hay con qué rellenarlo: habría que sacar de la nada un valor de un tipo `α` del que no se sabe nada, y que podría ser `Impossible`. Leído como enunciado, `Option α → α` dice «de "`α` o nada" se sigue `α`», y eso no es una ley lógica. Con un tipo concreto sí se puede, porque `Nat` tiene habitantes de sobra; lo que no existe es la función *genérica*. La restricción de `a[i]!` a los tipos que tienen un valor de relleno es este mismo hecho.

La tabla del capítulo 8, con los nombres de este:

| Tipo genérico | Se construye con | Se usa con | Conectiva |
|---|---|---|---|
| `α × β` | `(a, b)` | `.1`, `.2`, o un patrón | $A \land B$ |
| `α ⊕ β` | `.inl a`, `.inr b` | `match` | $A \lor B$ |
| `α → β` | `fun x => …` | la aplicación | $A \to B$ |
| `{α : Type} → …` | una definición genérica | la aplicación a un tipo | «para toda $A$» |

Las tres primeras filas son la correspondencia de la Parte I, ahora con tipos de Lean. La cuarta es un anuncio del capítulo 16. Falta la negación y falta, sobre todo, que los tipos sean proposiciones de verdad: es lo primero que hará la Parte III.

## Ejercicios

Las plantillas están en `codigo/Cap10_Ejercicios.lean` y las soluciones, en [F-soluciones-10.md](F-soluciones-10.md) y en `codigo/Cap10_Soluciones.lean`. Cada `sorry` es un hueco, y las órdenes `#eval` de comprobación van comentadas hasta que lo rellenes. Puedes cambiar la cabecera de una definición para darle nombre a sus argumentos. Para ver los resultados, ejecuta `lake lean Cap10_Ejercicios.lean` desde la carpeta `codigo`.

**Ejercicio 10.1 (★).** Completa estas tres funciones genéricas. La primera es la versión genérica de `swapArgs`, del ejercicio 7.4.

```lean
def swapArgs {α β γ : Type} (f : α → β → γ) : β → α → γ := sorry

-- Devuelve su primer argumento e ignora el segundo.
def constant {α β : Type} : α → β → α := sorry

-- El par formado por `x` y por `f x`.
def pairWith {α β : Type} (f : α → β) (x : α) : α × β := sorry

-- #eval swapArgs Nat.sub 3 10               -- 7
-- #eval swapArgs String.append "b" "a"      -- "ab"
-- #eval constant 5 "ignorado"               -- 5
-- #eval pairWith String.length "hola"       -- ("hola", 4)
```

Después:

1. Escribe a mano lo que crees que responderá `#check @swapArgs`, y compruébalo.
2. Llama a `constant` con los mismos argumentos, pero dando tú los dos tipos con `@`.
3. ¿Cuántas funciones totales distintas tienen el tipo de `constant`? ¿Y el tipo `{α : Type} → α → α → α`? Relaciónalo con la sección 1.4.

**Ejercicio 10.2 (★★).** Cuatro funciones que devuelven un `Option`. La última es la versión cuidada de `collatzFuel` que prometió la sección 9.5: debe distinguir «terminé en tantos pasos» de «me quedé sin combustible». El primer argumento es el combustible.

```lean
-- El anterior de `n`, si lo tiene.
def pred? : Nat → Option Nat := sorry

-- El último elemento.
def MyList.last? {α : Type} : MyList α → Option α := sorry

-- El par de los dos valores, si están los dos.
def both {α β : Type} : Option α → Option β → Option (α × β) := sorry

def collatzSteps? : Nat → Nat → Option Nat := sorry

-- #eval pred? 5                              -- some 4
-- #eval pred? 0                              -- none
-- #eval oneTwoThree.last?                    -- some 3
-- #eval (MyList.nil : MyList Nat).last?      -- none
-- #eval both (some 1) (some "uno")           -- some (1, "uno")
-- #eval both (some 1) (none : Option String) -- none
-- #eval collatzSteps? 1000 27                -- some 111
-- #eval collatzSteps? 50 27                  -- none
```

**Ejercicio 10.3 (★★).** Define por recursión estructural, sin usar las funciones de la biblioteca que hacen lo mismo (`List.take`, `List.zip` y `List.lookup`).

```lean
-- Los `n` primeros elementos (o todos, si hay menos).
def takeFirst {α : Type} : Nat → List α → List α := sorry

-- Empareja los elementos hasta que se acabe la lista más corta.
def pairUp {α β : Type} : List α → List β → List (α × β) := sorry

-- El número asociado a `key` en una lista de pares, si lo hay.
def lookup (key : String) : List (String × Nat) → Option Nat := sorry

def ages : List (String × Nat) := [("ana", 31), ("luis", 25)]

-- #eval takeFirst 2 ["a", "b", "c"]          -- ["a", "b"]
-- #eval takeFirst 5 [1, 2]                   -- [1, 2]
-- #eval pairUp [1, 2, 3] ["uno", "dos"]      -- [(1, "uno"), (2, "dos")]
-- #eval lookup "luis" ages                   -- some 25
-- #eval lookup "eva" ages                    -- none
```

**Ejercicio 10.4 (★★).** Sin recursión: solo con `map`, `filter`, `foldl` y `foldr`. En `longest`, el acumulador es un `Option String`; si hay empate, gana la primera palabra.

```lean
-- La suma de los cuadrados.
def sumOfSquares (l : List Nat) : Nat := sorry

-- Cuántos elementos cumplen `p`.
def countWhere {α : Type} (p : α → Bool) (l : List α) : Nat := sorry

-- La palabra más larga, si hay alguna.
def longest (l : List String) : Option String := sorry

-- `List.map`, escrita con `foldr`.
def mapWithFold {α β : Type} (f : α → β) (l : List α) : List β := sorry

-- #eval sumOfSquares [1, 2, 3]                       -- 14
-- #eval countWhere (· > 2) [1, 2, 3, 4]              -- 2
-- #eval longest ["sol", "estrella", "luna"]          -- some "estrella"
-- #eval longest []                                   -- none
-- #eval mapWithFold (· + 1) [1, 2, 3]                -- [2, 3, 4]
```

¿Qué ocurre si en `mapWithFold` usas `foldl` en lugar de `foldr`?

**Ejercicio 10.5 (★★).** El árbol genérico. `Tree.insertBy` es `Tree.insert`, de la sección 9.2, con la comparación «menor que» como argumento, y `treeSortBy` es la ordenación con un árbol de búsqueda de aquella sección: inserta todos los elementos en un árbol vacío, con un `foldl`, y recorre el resultado.

```lean
def Tree.map {α β : Type} (f : α → β) : Tree α → Tree β := sorry

-- Los valores, de izquierda a derecha, en una `List`.
def Tree.toList {α : Type} : Tree α → List α := sorry

def Tree.insertBy {α : Type} (lt : α → α → Bool) (x : α) : Tree α → Tree α := sorry

def treeSortBy {α : Type} (lt : α → α → Bool) (l : List α) : List α := sorry

-- #eval (wordTree.map String.toUpper).toList                -- ["A", "B"]
-- #eval wordTree.map String.length
-- -- Tree.node (Tree.node (Tree.leaf) 1 (Tree.leaf)) 1 (Tree.leaf)
-- #eval treeSortBy (· < ·) [3, 1, 4, 1, 5]                  -- [1, 1, 3, 4, 5]
-- #eval treeSortBy (fun a b => a.length < b.length) ["luna", "sol", "estrella"]
-- -- ["sol", "luna", "estrella"]
```

**Ejercicio 10.6 (★★).** Arrays. Primero predice la respuesta de Lean a cada una de estas seis órdenes, y compruébalo. Una de ellas usa `a[i]` a secas: ¿por qué la acepta Lean?

```lean
def letters : Array String := #["a", "b", "c"]

#eval letters[1]?
#eval letters[3]?
#eval letters[3]?.getD "?"
#eval (letters.push "d")[3]!
#eval letters.size
#eval letters[0]
```

Después completa dos funciones. En `runningTotals`, el acumulador del `foldl` puede ser un par: la suma que se lleva y el array que se va construyendo.

```lean
-- La suma de los elementos de `a` que ocupan las posiciones de `indices`.
-- Las posiciones que no existen no suman nada.
def sumAt (a : Array Nat) (indices : List Nat) : Nat := sorry

-- Las sumas parciales: de #[1, 2, 3, 4] se obtiene #[1, 3, 6, 10].
def runningTotals (a : Array Nat) : Array Nat := sorry

-- #eval sumAt #[10, 20, 30] [0, 2]       -- 40
-- #eval sumAt #[10, 20, 30] [1, 7, 1]    -- 40
-- #eval runningTotals #[1, 2, 3, 4]      -- #[1, 3, 6, 10]
-- #eval runningTotals #[]                -- #[]
```

**Ejercicio 10.7 (★★).** Poner a prueba la ordenación. La sección 10.6 decía que creemos dos cosas de `insertionSort`: que su resultado está ordenado y que tiene los mismos elementos que la entrada, cada uno las mismas veces. Escribe funciones que lo comprueben para una lista dada.

```lean
-- ¿Está la lista ordenada de menor a mayor?
def isSorted : List Nat → Bool := sorry

-- Cuántas veces aparece `x` en `l`.
def count (x : Nat) (l : List Nat) : Nat := sorry

-- ¿Devuelve `sort`, para la lista `l`, una lista ordenada con los mismos elementos?
def sortsCorrectly (sort : List Nat → List Nat) (l : List Nat) : Bool := sorry

-- #eval isSorted [1, 2, 2, 5]                                   -- true
-- #eval isSorted [1, 3, 2]                                      -- false
-- #eval count 1 [3, 1, 4, 1, 5]                                 -- 2
-- #eval sortsCorrectly Sorting.insertionSort [3, 1, 4, 1, 5]    -- true
-- #eval sortsCorrectly (fun _ => []) [3, 1, 4, 1, 5]            -- false
-- #eval sortsCorrectly (fun l => l) [3, 1, 4, 1, 5]             -- false
```

1. Encuentra una lista `l` para la que `sortsCorrectly (fun l => l) l` responda `true`, aunque la función identidad no ordena.
2. Comprueba `Sorting.insertionSort` con media docena de listas a la vez, usando `List.all`.
3. ¿Qué has demostrado con eso sobre `insertionSort`? ¿Qué faltaría?

**Ejercicio 10.8 (★★★).** La lectura lógica. Primero completa estas cuatro funciones y escribe el enunciado que demuestra cada una. `Impossible` es el tipo sin constructores del capítulo 8.

```lean
namespace CurryHoward

def uncurry {α β γ : Type} (f : α → β → γ) : α × β → γ := sorry

def distribute {α β γ : Type} : α × (β ⊕ γ) → (α × β) ⊕ (α × γ) := sorry

def orElim {α β γ : Type} (f : α → γ) (g : β → γ) : α ⊕ β → γ := sorry

def fromImpossible {α : Type} : Impossible → α := sorry

end CurryHoward

-- #eval CurryHoward.uncurry Nat.add (3, 4)                               -- 7
-- #eval CurryHoward.distribute (1, (.inr "x" : Bool ⊕ String))           -- Sum.inr (1, "x")
-- #eval CurryHoward.orElim String.length (· + 1) (.inl "hola" : String ⊕ Nat)    -- 4
```

Después decide, para cada uno de estos cinco tipos, si existe una función genérica que lo tenga. Si existe, escríbela, y di si hay más de una. Si no, explica qué caso no se puede cubrir y qué enunciado falso demostraría.

- (a) `{α β : Type} → α ⊕ β → α`
- (b) `{α β : Type} → α × β → α ⊕ β`
- (c) `{α β : Type} → (α → β) → Option α → Option β`
- (d) `{α : Type} → List α → α`
- (e) `{α β : Type} → α × β → α`

## Resumen

- Una definición es polimórfica, o genérica, si tiene parámetros que son tipos. En Lean un tipo es un argumento como cualquier otro, de tipo `Type`.
- Un argumento declarado entre llaves, `{α : Type}`, es implícito: Lean lo deduce. `@f` hace explícitos todos los argumentos implícitos de `f`, y `f (α := T)` da uno por su nombre. `#check @f` muestra el tipo completo.
- Los tipos también tienen parámetros: `inductive MyList (α : Type)`. `MyList` a secas no es un tipo, sino una función de `Type` en `Type`.
- `Option α` es el tipo de los resultados que pueden faltar: `none` o `some x`. A diferencia de `T | None`, lleva etiqueta, y `some none` no es `none`. `α × β` es el tipo de los pares, `(a, b)`, y `α ⊕ β`, la suma con etiqueta, `.inl a` o `.inr b`.
- `List α` es la lista enlazada de la biblioteca: `[]`, `x :: xs`, `[a, b, c]`, también como patrones.
- Una función de orden superior recibe o devuelve funciones. `map` transforma cada elemento, `filter` conserva los que cumplen un predicado, y `foldl` recorre la lista llevando un acumulador: es el bucle de la programación funcional.
- Una función genérica no sabe comparar los elementos de su tipo: la comparación se pasa como argumento (`containsBy`, `insertionSortBy`). El capítulo 11 enseña a que Lean la encuentre sola.
- `Array α` da acceso rápido por posición. `a[i]?` devuelve un `Option`; `a[i]!` comprueba al ejecutar y entra en pánico si el índice no existe; `a[i]` exige una demostración de que el índice es válido, y queda para el capítulo 21.
- La ordenación por inserción son dos funciones recursivas estructurales, `Sorting.insert` y `Sorting.insertionSort`. Lean garantiza que terminan, no que ordenen: eso lo demostrará el capítulo 24.
- Lectura lógica: una función genérica demuestra su enunciado para toda proposición, y las llaves son el «para todo». Los tipos genéricos sin habitantes, como `Option α → α`, son los enunciados que no son leyes lógicas.

## Conceptos introducidos

- Polimorfismo; función polimórfica o genérica (polymorphic); el tipo como argumento, `(α : Type)` (sección 10.1)
- Argumento implícito (implicit argument), `{α : Type}`; `@f` y `f (α := T)` (sección 10.1)
- Tipo función con argumento con nombre, `(α : Type) → α → α`, solo leído (sección 10.1)
- Tipo genérico, `inductive T (α : Type)`; `MyList α` y `Tree α`; `Type → Type` (sección 10.2)
- `Option`, `none`, `some`; `Option.getD`, `Option.map`, `Option.isSome`; `String.toNat?`; la convención del `?` en los nombres (sección 10.2)
- `Type u_1` en los tipos de la biblioteca, leído como `Type` (sección 10.2)
- `Prod`, `α × β`, `(a, b)`, `.1`, `.2`, `.fst`, `.snd`; patrones de pares; `let (a, b) := …` (sección 10.2)
- `Sum`, `α ⊕ β`, `.inl`, `.inr` (sección 10.2)
- `List`, `[]`, `::`, `[a, b, c]`; `List.length`, `++`, `List.reverse`, `List.head?`, `List.getLast?`, `List.take`, `List.drop`, `List.isEmpty`, `List.contains`, `List.zip`, `List.range`, `List.replicate`, `l[i]?` (sección 10.3)
- Función de orden superior (higher-order function); predicado; `List.map`, `List.filter`, `List.foldl`, `List.foldr`, `List.all`, `List.any`, `List.find?`; `|>.` (sección 10.4)
- La comparación como argumento; `[BEq α]`, solo visto en un tipo (sección 10.4)
- `Array`, `#[…]`, `Array.size`, `Array.push`, `Array.toList`, `List.toArray`, `Array.map`, `Array.filter`, `Array.foldl` (sección 10.5)
- `a[i]?`, `a[i]!`, `a[i]`; pánico (panic); la convención del `!`; `Inhabited`, solo nombrado (sección 10.5)
- Ordenación por inserción: `Sorting.insert`, `Sorting.insertionSort`; `insertBy`, `insertionSortBy`; `List.mergeSort` (sección 10.6)
- Lectura lógica: función polimórfica ↔ prueba para toda proposición, como intuición; `CurryHoward.swap`, `orSwap`, `modusPonens`, `curry` (sección 10.7)
