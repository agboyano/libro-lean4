# Capítulo 11. Clases de tipos

## Objetivos de aprendizaje

Al terminar este capítulo sabrás:

- declarar una clase de tipos con `class` y dar instancias suyas con `instance`, y explicar por qué una clase es una estructura y una instancia, un valor;
- escribir funciones genéricas con argumentos de instancia, `[BEq α]` u `[Ord α]`, y describir cómo encuentra Lean la instancia que pasa en cada llamada;
- dar a un tipo propio las operaciones de siempre: `==`, `+`, `toString`, `compare`, los literales numéricos y un valor por omisión;
- leer un mensaje `failed to synthesize instance` y decidir qué instancia falta;
- explicar qué genera `deriving`, por qué `2` puede ser un `Nat`, un `Int` o un `Float`, y por qué `a[i]!` no servía en una función genérica;
- comparar las clases de tipos con los protocolos de Python y las interfaces de TypeScript, y señalar tres diferencias.

## Prerrequisitos

Del registro de conceptos, este capítulo usa:

- del [capítulo 10](10-polimorfismo.md): las funciones y los tipos genéricos, los argumentos implícitos `{α : Type}`, `@f`, `Option`, `×`, `List`, `Array`, `a[i]!`, las funciones `containsBy` e `insertionSortBy`, y la lectura de `Type u_1` como `Type`;
- del [capítulo 8](08-datos.md): `structure`, las proyecciones, `{ x := … }`, los tipos inductivos, `match`, el tipo `Impossible` y la versión mínima de `deriving`;
- del [capítulo 7](07-expresiones-y-funciones.md): los literales numéricos polimórficos, la adscripción `(e : T)`, la conversión de `Nat` a `Int`, `toString`, `s!"…"` y la nota sobre la decidibilidad de `n < m`;
- del [capítulo 9](09-recursion-y-totalidad.md): la recursión estructural y `partial`;
- del [capítulo 1](01-tipos-habitados.md): la noción de tipo habitado.

Los ejemplos están en `codigo/Cap11.lean`, y las comparaciones con Python y TypeScript, en `codigo/cap11.py` y `codigo/cap11.ts`.

## Motivación: la igualdad de siempre

El capítulo 10 dejó una función a medio gusto. Para buscar un elemento en una lista de cualquier tipo, `containsBy` recibía la comparación como argumento:

```lean
def primes : List Nat := [2, 3, 5, 7]
def words : List String := ["sol", "luna", "mar"]

def containsBy {α : Type} (eq : α → α → Bool) (x : α) : List α → Bool
  | [] => false
  | y :: ys => eq x y || containsBy eq x ys

#eval containsBy (· == ·) 5 primes       -- true
#eval containsBy (· == ·) "mar" words    -- true
#eval primes.contains 5                  -- true
#eval words.contains "mar"               -- true
```

En las dos primeras llamadas hemos escrito `(· == ·)`, la igualdad de siempre, y habrá que escribirla en todas las demás. La función `List.contains` de la biblioteca no lo pide, y sin embargo compara. Con `insertionSortBy` pasaba lo mismo: había que entregarle el orden aunque fuera el de toda la vida.

Mira ahora el propio `==`:

```lean
#eval 2 == 3                      -- false
#eval "sol" == "sol"              -- true
#eval [1, 2] == [1, 2]            -- true
#eval (1, "a") == (1, "b")        -- false
```

Un solo símbolo, y cuatro programas distintos. Comparar dos naturales no se parece en nada a comparar dos cadenas carácter a carácter, ni a recorrer dos listas a la vez. Que un mismo nombre designe operaciones distintas según el tipo de sus argumentos se llama *sobrecarga* (overloading). Lean elige el programa mirando los tipos, y lo hace antes de ejecutar nada.

Y con un tipo nuestro, el símbolo deja de funcionar:

```lean
structure Money where
  cents : Nat

def coffee : Money := { cents := 150 }
def toast : Money := { cents := 220 }
```

`Money` es una cantidad de dinero, guardada en céntimos para no usar decimales. `#eval coffee == toast` responde:

```text
Pruebas.lean:7:6: error(lean.synthInstanceFailed): failed to synthesize instance of type class
  BEq Money

Hint: Adding the command `deriving instance BEq for Money` may allow Lean to derive the missing instance.
```

Lo mismo ocurre con `coffee + toast`, que se queja de un `HAdd Money Money ?m.4`, y con `toString coffee`, de un `ToString Money`. Los tres mensajes empiezan igual: «no he podido sintetizar una instancia de la clase de tipos…». Llevamos viéndolo desde el capítulo 6.

Este capítulo explica esa frase. Quedan por responder tres preguntas: qué es `BEq`, cómo encuentra Lean el programa adecuado a partir del tipo, y cómo se le enseña a tratar un tipo nuevo. Con las respuestas saldaremos varias deudas de los capítulos anteriores: qué hace `deriving`, por qué el literal `2` vale para varios tipos, cómo decide `#eval` qué texto mostrar y qué le faltaba a `a[i]!` en una función genérica.

## 11.1 Sobrecarga sin clases: el problema

### Lo que hacen Python y TypeScript

En un lenguaje orientado a objetos, la sobrecarga se resuelve preguntando al valor. En Python, `a + b` es `a.__add__(b)` y `a == b` es `a.__eq__(b)`: cada objeto lleva consigo sus métodos, y al ejecutar se usa el del objeto que haya en ese momento. Los operadores viajan con los datos.

En Lean un valor es solo datos. Una estructura no tiene métodos (sección 8.1), y las funciones son definiciones aparte. Tampoco se puede preguntar a un valor por su tipo al ejecutar (sección 10.7). La solución tiene que ser otra, y conviene llegar a ella en dos pasos.

### Primer paso: pasar las operaciones juntas

Pensemos en una función genérica algo más exigente que `containsBy`: la que combina todos los elementos de una lista en uno solo. Para una lista de números, los suma; para una de cadenas, las concatena. Necesita dos cosas de su tipo `α`: una operación que combine dos elementos, y un valor con el que responder cuando la lista está vacía. Como van juntas, las empaquetamos en una estructura genérica:

```lean
structure MonoidOps (α : Type) where
  empty : α
  combine : α → α → α

def natSum : MonoidOps Nat := { empty := 0, combine := (· + ·) }
def stringConcat : MonoidOps String := { empty := "", combine := (· ++ ·) }

def combineAllWith {α : Type} (ops : MonoidOps α) : List α → α
  | [] => ops.empty
  | x :: xs => ops.combine x (combineAllWith ops xs)

#eval combineAllWith natSum [1, 2, 3]       -- 6
#eval combineAllWith stringConcat words     -- "sollunamar"
```

Un valor de tipo `MonoidOps α` es una pequeña tabla de operaciones para el tipo `α`: `natSum` dice cómo se combinan los naturales, y `stringConcat`, cómo se combinan las cadenas. (El nombre viene de las matemáticas, donde un tipo con una operación así y un elemento neutro se llama *monoide*. No hace falta saber más.) `combineAllWith` es `containsBy` con la tabla en el lugar de la función suelta, y funciona.

### Lo que falta

Sigue siendo incómodo. En cada llamada hay que nombrar la tabla, aunque para una lista de naturales lo normal sea `natSum` y para una de cadenas, `stringConcat`. Si `combineAllWith` se usa dentro de otra función genérica, esa función tiene que recibir la tabla y pasarla; y la que la llame a ella, también. Con dos o tres capacidades (combinar, comparar, mostrar), cada función arrastra dos o tres argumentos que casi nunca dicen nada nuevo.

Lo que querríamos es declarar una vez «la manera normal de combinar naturales es esta», y que Lean pase la tabla por nosotros cada vez que vea una lista de naturales. La información para elegirla ya la tiene: es el tipo. Eso, y nada más, es una clase de tipos.

## 11.2 `class` e `instance`

### Declarar una clase y sus instancias

Se cambian dos palabras. La estructura se declara con `class`, y cada tabla, con `instance`:

```lean
class Monoid (α : Type) where
  empty : α
  combine : α → α → α

instance : Monoid Nat where
  empty := 0
  combine := (· + ·)

instance : Monoid String where
  empty := ""
  combine := (· ++ ·)
```

> **Definición (Clase de tipos).** Una *clase de tipos* (type class) es una estructura, declarada con `class` en lugar de `structure`, cuyos campos son las operaciones que un tipo debe ofrecer. Los campos de una clase se llaman *métodos* (methods).

> **Definición (Instancia).** Una *instancia* (instance) de una clase para un tipo es un valor de esa estructura, declarado con `instance` en lugar de `def`. Lean lo anota en una tabla de instancias para poder encontrarlo más tarde a partir del tipo.

La orden `instance : Monoid Nat where`, seguida de los campos, es otra manera de escribir `instance : Monoid Nat := { empty := 0, combine := (· + ·) }`. No hace falta darle nombre a la instancia, porque nadie va a llamarla por él.

Con esas tres declaraciones, los métodos se usan sin decir de qué instancia salen:

```lean
#eval Monoid.combine 2 3              -- 5
#eval Monoid.combine "sol" "luna"     -- "solluna"
#eval (Monoid.empty : Nat)            -- 0
#eval (Monoid.empty : String)         -- ""
```

En `Monoid.combine 2 3` los argumentos son naturales, y Lean usa la instancia de `Nat`. En la segunda línea son cadenas, y usa la otra. `Monoid.combine` está sobrecargado, como `==`.

Las dos últimas líneas enseñan algo que un método de Python no puede hacer. `Monoid.empty` no tiene argumentos: no hay ningún valor al que preguntar. La instancia se elige por el tipo que se *espera*, y por eso hace falta la adscripción. Es lo mismo que pasa con el literal `2`, y no por casualidad, como veremos en la sección 11.4.

### Una clase es una estructura; una instancia es un valor

Las dos definiciones anteriores hay que tomarlas al pie de la letra. Pidamos a Lean que describa la clase:

```lean
#print Monoid
-- class Monoid (α : Type) : Type
-- number of parameters: 1
-- fields:
--   Monoid.empty : α
--   Monoid.combine : α → α → α
-- constructor:
--   Monoid.mk {α : Type} (empty : α) (combine : α → α → α) : Monoid α
```

Campos, un constructor llamado `mk`: es lo que `#print` muestra de cualquier estructura. `Monoid Nat` es un tipo, y sus valores son las maneras de combinar naturales. La diferencia con `MonoidOps` está en las proyecciones:

```lean
#check @MonoidOps.combine
-- @MonoidOps.combine : {α : Type} → MonoidOps α → α → α → α
#check @Monoid.combine
-- @Monoid.combine : {α : Type} → [self : Monoid α] → α → α → α
```

Los dos tipos coinciden salvo en un detalle. Donde la proyección de la estructura tiene un argumento corriente, `MonoidOps α`, el método de la clase tiene un argumento entre corchetes, `[self : Monoid α]`. Los corchetes son la novedad del capítulo, y significan: «este argumento no lo escribe quien llama; lo busca Lean en la tabla de instancias». La sección 11.3 los estudia.

La instancia, por su parte, es una definición como cualquier otra. Lean le ha puesto un nombre, y la orden `#synth` lo dice: pregunta qué instancia encuentra Lean para una clase y un tipo.

```lean
#synth Monoid Nat                -- instMonoidNat
#check instMonoidNat             -- instMonoidNat : Monoid Nat
#eval instMonoidNat.empty        -- 0
#eval instMonoidNat.combine 2 3  -- 5

#print instMonoidNat
-- @[instance_reducible] def instMonoidNat : Monoid Nat :=
-- { empty := 0, combine := fun x1 x2 => x1 + x2 }
```

`instMonoidNat` es un valor de tipo `Monoid Nat`, con sus dos campos, que se pueden leer con la notación de punto. `#print` lo muestra como un `def`. (La marca `@[instance_reducible]` es una anotación interna de Lean, y `fun x1 x2 => x1 + x2` es lo que abreviaba `(· + ·)`.)

Si la instancia es un argumento, se puede pasar a mano, con la `@` de la sección 10.1:

```lean
#eval @Monoid.combine Nat instMonoidNat 2 3                           -- 5
#eval @Monoid.combine Nat { empty := 1, combine := (· * ·) } 2 3      -- 6
```

La primera línea es lo que Lean escribe por nosotros cuando ponemos `Monoid.combine 2 3`. En la segunda le hemos dado otra tabla, hecha en el momento, que combina multiplicando: no está registrada como instancia, pero es un valor del tipo correcto, y con `@` se acepta.

> **Intuición.** Una clase de tipos no añade nada al lenguaje que no estuviera ya: estructuras, valores y argumentos de función. Lo que añade es un servicio: una tabla en la que se apuntan ciertos valores, y un buscador que rellena ciertos argumentos consultándola. Es la versión automática del `combineAllWith natSum` de la sección anterior.

## 11.3 Argumentos de instancia

### Una función que pide una instancia

Ya podemos escribir la función que combina una lista sin recibir la tabla a la vista:

```lean
def combineAll {α : Type} [Monoid α] : List α → α
  | [] => Monoid.empty
  | x :: xs => Monoid.combine x (combineAll xs)

#eval combineAll [1, 2, 3]    -- 6
#eval combineAll words        -- "sollunamar"

#check @combineAll
-- @combineAll : {α : Type} → [Monoid α] → List α → α
```

> **Nuevo concepto (Argumento de instancia).** Un parámetro declarado entre corchetes, como `[Monoid α]`, es un *argumento de instancia* (instance argument, o *instance-implicit*). Quien llama a la función no lo escribe: Lean busca en la tabla de instancias un valor de ese tipo y lo pasa. Si no lo encuentra, la llamada es un error. Se le puede dar nombre, `[inst : Monoid α]`, aunque casi nunca hace falta.

Ya hay tres clases de paréntesis en una cabecera, y las tres declaran argumentos: los redondos, para los que escribe quien llama; las llaves, para los que Lean deduce de los demás; los corchetes, para los que Lean busca en la tabla de instancias.

La cabecera de `combineAll` se lee: «para cualquier tipo `α` *que tenga una instancia de `Monoid`*, una función de `List α` en `α`». En el capítulo 10 una función genérica no sabía nada de su tipo. Ahora sabe exactamente lo que digan sus corchetes: dentro de `combineAll` se puede usar `Monoid.empty` y `Monoid.combine` con elementos de `α`, y nada más.

### Resolución de instancias

El procedimiento con que Lean rellena un argumento de instancia se llama *resolución de instancias* (instance resolution). Sigamos `combineAll [1, 2, 3]`:

1. La lista es una `List Nat`, así que el argumento implícito `α` es `Nat`.
2. El argumento de instancia tiene entonces el tipo `Monoid Nat`.
3. Lean busca en la tabla una instancia de ese tipo, encuentra `instMonoidNat` y la pasa.

Todo ocurre al comprobar los tipos. Cuando el programa se ejecuta, la instancia ya está elegida, y es un argumento más.

Dentro del cuerpo de `combineAll` hay otras tres búsquedas: `Monoid.empty`, `Monoid.combine` y la llamada recursiva `combineAll xs` necesitan un `Monoid α`, con un `α` del que no se sabe nada. La tabla no tiene esa instancia, pero la función sí: es su propio argumento entre corchetes. Los argumentos de instancia de una función están disponibles para las búsquedas de su cuerpo, y por eso `combineAll` puede pasar a `Monoid.combine` la misma tabla que ha recibido. En `combineAllWith ops xs` la tabla se pasaba a la vista en la llamada recursiva; aquí Lean vuelve a pasar la misma sin que se escriba.

Si no hay instancia, la respuesta es el mensaje de la motivación. Para `#eval combineAll [true, false]`:

```text
Pruebas.lean:13:6: error(lean.synthInstanceFailed): failed to synthesize instance of type class
  Monoid Bool

Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
```

Ahora se lee sin dificultad. «Sintetizar» es encontrar o construir; la línea sangrada dice qué se buscaba: una instancia de `Monoid` para `Bool`, que nadie ha declarado.

Dos casos particulares. Con la lista vacía, el tipo de los elementos tiene que venir de fuera, igual que con `Monoid.empty`. Y con `@` se puede sustituir la instancia por otra, también aquí:

```lean
#eval (combineAll [] : String)                                        -- ""
#eval @combineAll Nat { empty := 1, combine := (· * ·) } [2, 3, 4]    -- 24
```

### El primer problema, resuelto

La clase que nos faltaba en el capítulo 10 es `BEq`, y está en la biblioteca. La función de búsqueda, con un argumento de instancia en lugar de la comparación:

```lean
def elem {α : Type} [BEq α] (x : α) : List α → Bool
  | [] => false
  | y :: ys => x == y || elem x ys

#eval elem 5 primes                              -- true
#eval elem "mar" words                           -- true
#eval elem (2, "dos") [(1, "uno"), (2, "dos")]   -- true
```

Es `containsBy` sin el argumento `eq`. El `==` del cuerpo es notación para `BEq.beq x y`, la llamada al único método de `BEq` (igual que antes escribíamos `Monoid.combine x y`), y la instancia que usa es la que `elem` recibe entre corchetes. Quien llama no escribe nada: para `primes`, Lean pasa la instancia de `BEq Nat`; para `words`, la de `BEq String`. Este es también el tipo de `List.contains` que dejamos sin explicar: `{α : Type u_1} → [BEq α] → List α → α → Bool`.

> **Advertencia (el corchete olvidado).** Si en una función genérica usas `==` sin pedir la instancia, Lean no sabe de dónde sacar la comparación. Al quitar `[BEq α]` de la cabecera de `elem`, el error aparece en el cuerpo, en el `==`:
>
> ```text
> Pruebas.lean:3:15: error(lean.synthInstanceFailed): failed to synthesize instance of type class
>   BEq α
>
> Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
> ```
>
> Cuando el tipo del mensaje es una variable, como `α`, el remedio es añadir el argumento de instancia a la cabecera. Cuando es un tipo concreto, como `Monoid Bool` o `BEq Money`, falta declarar la instancia, y debe estar declarada *antes* del punto en que se usa. Si lo que falta es saber el tipo, el mensaje lo dice con un hueco: `#eval Monoid.empty` responde `failed to synthesize instance of type class Monoid ?m.2`, y dentro de una definición Lean lo dice de otro modo, `typeclass instance problem is stuck`. Un `?m` en la línea sangrada no es una variable de tipo como `α`, sino el hueco de la sección 10.2: Lean no ha podido buscar porque no sabe de qué tipo se trata. Se arregla diciéndoselo con una adscripción, como en `(Monoid.empty : Nat)`.

## 11.4 Clases de la biblioteca

Casi todos los operadores y funciones «universales» de Lean son métodos de alguna clase. Esta sección recorre las que más se usan, y da a `Money` una instancia de cada una.

### `BEq`: comparar con `==`

```lean
#print BEq
-- class BEq.{u} (α : Type u) : Type u
-- number of parameters: 1
-- fields:
--   BEq.beq : α → α → Bool
-- constructor:
--   BEq.mk.{u} {α : Type u} (beq : α → α → Bool) : BEq α
```

Una clase con un solo método, `beq`. (Las marcas `.{u}` y `Type u` son las de `Type u_1` en el capítulo 10: la clase vale para más tipos que los de `Type`. Léelo como `Type`; el capítulo 15 lo explica.) La expresión `x == y` es notación para `BEq.beq x y`, y `x != y`, para su negación.

La instancia para `Money` compara los céntimos:

```lean
instance : BEq Money where
  beq a b := a.cents == b.cents

#eval coffee == toast                  -- false
#eval coffee != toast                  -- true
#eval elem coffee [toast, coffee]      -- true
#eval [toast, coffee].contains toast   -- true
```

Un campo que es una función se puede definir con sus parámetros a la izquierda del `:=`, como en un `def`: `beq a b := …` abrevia `beq := fun a b => …`. Con una sola declaración, `Money` funciona con `==`, con `!=`, con nuestra `elem` y con todas las funciones de la biblioteca que piden `[BEq α]`.

### `Add` y los operadores aritméticos

```lean
instance : Add Money where
  add a b := { cents := a.cents + b.cents }

#eval (coffee + toast).cents    -- 370
```

`Add α` tiene un método, `add : α → α → α`. Pero el mensaje de la motivación hablaba de otra clase, `HAdd Money Money ?m.4`. La explicación es que `x + y` es notación para `HAdd.hAdd x y`, y `HAdd` es una versión más general de la suma (la H es de *heterogénea*), con tres parámetros: el tipo de cada operando y el del resultado, que pueden ser distintos. El `?m.4` del mensaje era el tipo del resultado, todavía por determinar. Casi nunca hace falta esa generalidad, y la biblioteca tiende un puente:

```lean
#check @instHAdd    -- @instHAdd : {α : Type u_1} → [Add α] → HAdd α α α
```

Es una instancia con un argumento de instancia: «si `α` tiene `Add`, entonces tiene `HAdd α α α`». La sección 11.5 trata de las instancias de esta forma. En la práctica: para usar `+` con un tipo tuyo, declara `Add`.

Los demás operadores siguen el mismo esquema. Las filas de `LT` y `LE` en adelante se explican en el resto de la sección:

| Notación | Clase | Método |
|---|---|---|
| `x + y`, `x - y`, `x * y` | `Add`, `Sub`, `Mul` | `add`, `sub`, `mul` |
| `x / y`, `x % y` | `Div`, `Mod` | `div`, `mod` |
| `-x` | `Neg` | `neg` |
| `x ++ y` | `Append` | `append` |
| `x == y`, `x != y` | `BEq` | `beq` |
| `x < y`, `x ≤ y` | `LT`, `LE` | `lt`, `le` |
| `compare x y` | `Ord` | `compare` |
| `toString x`, `s!"{x}"` | `ToString` | `toString` |
| un literal como `2` | `OfNat` | `ofNat` |
| `default` | `Inhabited` | `default` |

### `ToString` y `Repr`: dos maneras de mostrar

`toString` es el método de la clase `ToString`, y la interpolación `s!"…{x}…"` lo aplica a cada hueco. Para `Money` queremos euros y céntimos:

```lean
def Money.toText (m : Money) : String :=
  let euros := m.cents / 100
  let rest := m.cents % 100
  if rest < 10 then s!"{euros},0{rest} €" else s!"{euros},{rest} €"

instance : ToString Money where
  toString := Money.toText

#eval toString coffee                  -- "1,50 €"
#eval s!"Total: {coffee + toast}"      -- "Total: 3,70 €"
#eval toString [coffee, toast]         -- "[1,50 €, 2,20 €]"
```

El método se puede escribir en la propia instancia o, como aquí, definirse antes como función y entregarse por su nombre. La tercera línea usa una instancia que no hemos escrito, la de `ToString` para las listas, y no queda muy bien: con las comas decimales no se sabe dónde acaba un precio.

Ese defecto es la razón de que haya una segunda clase, `Repr`. Las dos convierten un valor en texto, con propósitos distintos. `ToString` produce el texto para quien usa el programa. `Repr` produce el texto para quien lo escribe: sin ambigüedad y, si puede ser, con la forma del código Lean que construiría el valor. Se ve en cuanto hay cadenas dentro de otra cosa:

```lean
#eval toString [some "sol", none]    -- "[(some sol), none]"
#eval repr [some "sol", none]        -- [some "sol", none]
```

`repr x` es el texto que da la instancia de `Repr`. Python hace la misma distinción con `__str__` y `__repr__`: `print(["sol"])` muestra `['sol']`, con comillas, porque dentro de una lista usa `repr`.

El método de `Repr` es más enrevesado que `toString`, porque se ocupa de paréntesis y de saltos de línea, y casi nunca se escribe a mano. Se pide con `deriving`:

```lean
#eval coffee    -- 1,50 €

deriving instance Repr for Money

#eval coffee             -- { cents := 150 }
#eval [coffee, toast]    -- [{ cents := 150 }, { cents := 220 }]
```

Las dos respuestas distintas a `#eval coffee` descubren cómo trabaja `#eval`, que era otra deuda. Busca una instancia de `Repr` para el tipo del resultado. Si no la hay, busca una de `ToString`. Si tampoco, la versión 4.36.0 intenta derivar un `Repr` sobre la marcha, como contó la sección 8.6; y si no puede, protesta con el mensaje de los capítulos 7 y 8, el que empieza por `could not synthesize`. Antes de la orden `deriving instance`, `Money` solo tenía `ToString`. Después tiene las dos, y gana `Repr`.

### `Ord`: comparar para ordenar

La clase del orden tiene un método, `compare`, que no devuelve un booleano sino uno de tres valores:

```lean
#eval compare 2 3            -- Ordering.lt
#eval compare "sol" "sol"    -- Ordering.eq
#eval compare 'b' 'a'        -- Ordering.gt
#eval (compare 2 3).isLE     -- true
```

`Ordering` es una enumeración con tres constructores: `.lt` (menor), `.eq` (igual) y `.gt` (mayor). Su función `Ordering.isLE` dice si el resultado es «menor o igual». Para `Money`, el orden es el de los céntimos:

```lean
instance : Ord Money where
  compare a b := compare a.cents b.cents

#eval compare coffee toast    -- Ordering.lt
```

Con `Ord` se salda la segunda mitad de la deuda del capítulo 10. Esta es la ordenación por inserción genérica, sin la comparación como argumento:

```lean
def insertOrd {α : Type} [Ord α] (x : α) : List α → List α
  | [] => [x]
  | y :: ys => if (compare x y).isLE then x :: y :: ys else y :: insertOrd x ys

def sortOrd {α : Type} [Ord α] : List α → List α
  | [] => []
  | x :: xs => insertOrd x (sortOrd xs)

#eval sortOrd [3, 1, 4, 1, 5, 9, 2, 6]              -- [1, 1, 2, 3, 4, 5, 6, 9]
#eval sortOrd ["luna", "sol", "estrella", "mar"]    -- ["estrella", "luna", "mar", "sol"]
#eval sortOrd [toast, coffee, toast]
-- [{ cents := 150 }, { cents := 220 }, { cents := 220 }]
```

Son las dos funciones de la sección 10.6 con otros nombres (las de allí, `Sorting.insert` y `Sorting.insertionSort`, se quedan como estaban, a la espera del capítulo 24). Cambian la cabecera, que pide `[Ord α]`, y la condición.

¿Por qué `(compare x y).isLE` y no `x ≤ y`, como en la versión para `Nat`? La comparación `≤` también es el método de una clase, `LE`. Pero si pedimos `[LE α]` y dejamos la condición `if x ≤ y`, Lean responde:

```text
Pruebas.lean:3:15: error(lean.synthInstanceFailed): failed to synthesize instance of type class
  Decidable (x ≤ y)

Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
```

Es la nota de la sección 7.4, que vuelve. `x ≤ y` es una proposición, y un `if` necesita un procedimiento que la decida. Para `Nat` y `String`, decíamos, «Lean lo encuentra solo». Ahora se ve cómo: el procedimiento es una instancia de una clase llamada `Decidable`, y lo que hace el `if` es buscarla. Para un `α` cualquiera no la hay. El [capítulo 21](21-automatizacion.md) estudia esa clase; hasta entonces, nuestras funciones genéricas comparan con `compare`, que devuelve un dato.

Para tener `<` y `≤` en un tipo propio que ya tiene `Ord`, la biblioteca da las instancias hechas, y con ellas llega también la manera de decidir:

```lean
instance : LT Money := ltOfOrd
instance : LE Money := leOfOrd

#eval coffee < toast                                 -- true
#eval if toast ≤ coffee then "tostada" else "café"   -- "café"
```

`ltOfOrd` y `leOfOrd` no son valores sueltos. `@ltOfOrd : {α : Type u_1} → [Ord α] → LT α` tiene un argumento de instancia, y Lean le pasa el `Ord Money` que acabamos de declarar: `a < b` queda definido como `compare a b = .lt`. Hay además una novedad de escritura: tras el `:=` de una `instance` vale cualquier expresión del tipo pedido, no solo las llaves.

### `OfNat`: los literales numéricos

El capítulo 7 dijo que el literal `2` «toma el tipo numérico que el contexto espere», y prometió el mecanismo para este capítulo. Es una clase:

```lean
#check (OfNat.ofNat 2 : Int)      -- OfNat.ofNat 2 : Int
#eval (OfNat.ofNat 2 : Float)     -- 2.000000
```

Cuando escribes `2`, Lean lee `OfNat.ofNat 2`: «el valor que la instancia de `OfNat` para este tipo asigne al número 2». (El número que queda dentro ya no vuelve a pasar por `OfNat`, o no acabaríamos nunca: es un natural «en crudo», que Lean escribe `nat_lit 2` cuando hace falta distinguirlo.) Como `Monoid.empty`, es un método sin argumento del tipo en cuestión, y la instancia se elige por el tipo esperado. Hay instancias para `Nat`, `Int`, `Float` y los demás tipos numéricos, y por eso el mismo literal sirve para todos.

La clase tiene una rareza: dos parámetros, y el segundo no es un tipo sino un número. `OfNat Money 0` es el tipo de «las maneras de leer el literal `0` como un `Money`». Eso permite aceptar unos literales y rechazar otros:

```lean
instance : OfNat Money 0 where
  ofNat := { cents := 0 }

#eval (0 : Money)      -- { cents := 0 }
#eval coffee + 0       -- { cents := 150 }
```

Hemos dado sentido al `0` y solo al `0`, porque un `5` a secas sería ambiguo: ¿euros o céntimos? `#eval (5 : Money)` falla, y el mensaje lo cuenta todo:

```text
Pruebas.lean:10:7: error(lean.synthInstanceFailed): failed to synthesize instance of type class
  OfNat Money 5
numerals are polymorphic in Lean, but the numeral `5` cannot be used in a context where the expected type is
  Money
due to the absence of the instance above

Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
```

Para aceptar todos los literales, la instancia toma el número como parámetro. Así es la de `Nat`, que da, para cada natural `n`, una instancia de `OfNat Nat n`:

```lean
#check @instOfNatNat    -- instOfNatNat : (n : Nat) → OfNat Nat n
```

Con `+` y `0`, por cierto, `Money` tiene ya todo lo que pide nuestra clase:

```lean
instance : Monoid Money where
  empty := 0
  combine := (· + ·)

#eval combineAll [coffee, toast, coffee]    -- { cents := 520 }
```

Quedan dos cabos del capítulo 7.

```lean
#check 2     -- 2 : Nat
#check -3    -- -3 : Int
```

En `#check 2` no hay ningún tipo esperado, y la resolución no tendría por dónde empezar. Para ese caso la biblioteca marca algunas instancias como *instancias por omisión* (default instances): las que se usan cuando nada determina el tipo. La de `OfNat Nat` es una de ellas, y por eso un literal sin contexto es un `Nat`.

El `-3` es `Neg.neg 3`: el operador `-` de la tabla, aplicado al literal `3`. No puede ser un `Nat`, porque `Nat` no tiene opuestos, y eso significa exactamente que no hay instancia `Neg Nat`: `#check (-3 : Nat)` falla con `failed to synthesize instance of type class Neg Nat`. La «cortesía» de la que hablaba la sección 7.7 es otra instancia por omisión, la de `Neg Int`, que tiene preferencia sobre la de los literales. Con los literales con punto decimal pasa lo mismo: su clase es `OfScientific`, la del mensaje de aquella sección, y su instancia por omisión es la de `Float`.

El último cabo es la conversión de `Nat` a `Int`:

```lean
def count : Nat := 7

#check (count : Int)    -- ↑count : Int
```

`count` no es un literal, así que `OfNat` no interviene. Cuando una expresión tiene un tipo y se espera otro, Lean busca, antes de dar el error `Type mismatch`, una función de conversión registrada entre los dos, y si la encuentra la inserta. A esas conversiones automáticas se las llama *coerciones* (coercions), y la flecha `↑` marca el punto en que Lean ha insertado una. Se registran como instancias de unas clases dedicadas a ello, de modo que el mecanismo es el de todo el capítulo. La biblioteca registra pocas, porque una conversión que no se ve puede sorprender. Ya conocías otras dos sin saberlo: la que convertía `2 < 5` en `decide (2 < 5)` cuando se esperaba un `Bool` (sección 7.7), y la que convierte una condición booleana `b` de un `if` en la proposición `b = true`. Esas dos no se marcan con `↑`: Lean escribe directamente el resultado de la conversión.

### `Inhabited`: un valor por omisión

La última clase de la lista tiene un método sin argumentos, como `OfNat`:

```lean
#eval (default : Nat)       -- 0
#eval (default : String)    -- ""
#eval (default : Bool)      -- false
#eval (default : List Nat)  -- []
```

`Inhabited α` tiene un solo campo, `default : α`: un valor cualquiera del tipo, elegido de una vez por todas. El nombre de la clase es el del capítulo 1: una instancia de `Inhabited α` es un habitante de `α`, guardado donde Lean pueda encontrarlo.

Sirve para lo que el capítulo 10 dejó pendiente. El acceso `a[i]!` necesita un valor de relleno para cuando el índice no existe, y lo saca de aquí. Por eso funcionaba con `Nat` o `String` y fallaba en una función genérica, con el mensaje `failed to synthesize instance of type class Inhabited α`: era el corchete olvidado.

```lean
instance : Inhabited Money where
  default := 0

def firstOf {α : Type} [Inhabited α] (a : Array α) : α := a[0]!

#eval firstOf #[toast, coffee]    -- { cents := 220 }
```

`default` se puede usar también directamente, sin pánicos de por medio:

```lean
def firstOr {α : Type} [Inhabited α] (l : List α) : α :=
  l.head?.getD default

#eval firstOr [3, 4]                 -- 3
#eval firstOr ([] : List Nat)        -- 0
#eval firstOr ([] : List Money)      -- { cents := 0 }
```

La sección 10.7 mostró que la función `Option α → α` no existe para un `α` cualquiera. Con `[Inhabited α]` sí existe: la hipótesis «`α` tiene un habitante» es justo lo que faltaba. También era esta la exigencia de `partial` en la sección 9.5, que pedía un habitante del tipo de la función: Lean lo busca, entre otras vías, con una instancia de `Inhabited` (también le vale un parámetro del mismo tipo que el resultado).

## 11.5 Instancias que dependen de otras

### Una instancia con requisitos

¿Cómo se combinan dos pares? Componente a componente, si cada componente sabe combinarse. Una instancia puede tener sus propios argumentos de instancia:

```lean
instance {α β : Type} [Monoid α] [Monoid β] : Monoid (α × β) where
  empty := (Monoid.empty, Monoid.empty)
  combine a b := (Monoid.combine a.1 b.1, Monoid.combine a.2 b.2)

#eval combineAll [(1, "a"), (2, "b"), (3, "c")]    -- (6, "abc")
```

La declaración se lee: «para cualesquiera tipos `α` y `β`, si `α` tiene `Monoid` y `β` tiene `Monoid`, entonces `α × β` tiene `Monoid`». No es una instancia suelta, como las de `Nat` y `String`, sino una receta para fabricar instancias: una función que recibe dos y devuelve otra. Lean la apunta en la misma tabla, y por eso la seguiremos llamando instancia.

En `(Monoid.empty, Monoid.empty)` los dos nombres son valores distintos. Del primero se espera un `α`, y usa el `[Monoid α]` de la cabecera; del segundo, un `β`, y usa el `[Monoid β]`. Lo mismo ocurre con las dos llamadas a `Monoid.combine`.

```lean
#check @instMonoidProd
-- @instMonoidProd : {α β : Type} → [Monoid α] → [Monoid β] → Monoid (α × β)
```

La resolución se vuelve recursiva. Para `combineAll [(1, "a"), …]` hace falta un `Monoid (Nat × String)`. Ninguna instancia tiene ese tipo exacto, pero la receta encaja con `α` igual a `Nat` y `β` igual a `String`, y deja dos búsquedas nuevas: `Monoid Nat` y `Monoid String`. Las dos están en la tabla. Lo que Lean escribe por nosotros es esto:

```lean
#eval @combineAll (Nat × String)
  (@instMonoidProd Nat String instMonoidNat instMonoidString)
  [(1, "a"), (2, "b"), (3, "c")]
-- (6, "abc")
```

Con cuatro declaraciones hay instancias para infinitos tipos, porque los pares se pueden anidar:

```lean
#synth Monoid (Nat × (String × Money))    -- instMonoidProd
```

(`#synth` muestra solo la receta más externa.)

### Así está hecha la biblioteca

Casi todas las instancias de los tipos genéricos de la biblioteca son recetas de esta clase:

```lean
#check @instReprList    -- @instReprList : {α : Type u_1} → [Repr α] → Repr (List α)
#check @instBEqProd
-- @instBEqProd : {α : Type u_1} → {β : Type u_2} → [BEq α] → [BEq β] → BEq (α × β)
#check @instInhabitedProd
-- @instInhabitedProd : {α : Type u_1} → {β : Type u_2} → [Inhabited α] → [Inhabited β] → Inhabited (α × β)

#eval (default : Nat × String × Bool)    -- (0, "", false)
```

Una lista se puede mostrar si se pueden mostrar sus elementos; dos pares se pueden comparar si se pueden comparar sus componentes. Cuando en el capítulo 10 `#eval` mostraba `[(2, "sol"), (3, "luna"), (5, "mar")]`, la resolución había montado un `Repr (List (Nat × String))` con la receta de las listas, la de los pares, y las instancias de `Nat` y `String`. Y `elem (2, "dos") […]`, en la sección 11.3, funcionó porque existe `instBEqProd`.

Para un tipo recursivo propio, la instancia se apoya en una función recursiva que se define antes. La igualdad de dos árboles, que necesita la de sus valores:

```lean
inductive Tree (α : Type) where
  | leaf
  | node (left : Tree α) (value : α) (right : Tree α)
deriving Repr

def Tree.beq {α : Type} [BEq α] : Tree α → Tree α → Bool
  | .leaf, .leaf => true
  | .node l1 v1 r1, .node l2 v2 r2 => l1.beq l2 && v1 == v2 && r1.beq r2
  | _, _ => false

instance {α : Type} [BEq α] : BEq (Tree α) where
  beq := Tree.beq

def wordTree : Tree String := .node (.node .leaf "a" .leaf) "b" .leaf

#eval wordTree == wordTree    -- true
#eval wordTree == .leaf       -- false
```

`Tree.beq` compara dos árboles constructor a constructor: es la igualdad estructural de la sección 8.6, escrita a mano. En su cuerpo, `v1 == v2` usa la instancia `[BEq α]` de la cabecera, y `l1.beq l2` es la llamada recursiva.

### Lectura lógica

Hay dos maneras de leer `[Monoid α] → [Monoid β] → Monoid (α × β)`: como el tipo de una función que fabrica instancias, y como una regla, «de `Monoid α` y `Monoid β` se sigue `Monoid (α × β)`». Es la doble lectura de todo el libro.

> **Intuición (instancias como reglas, resolución como búsqueda de una prueba).** Una instancia sin requisitos es un hecho: «`Nat` tiene `Monoid`». Una instancia con requisitos es una regla con premisas. Resolver `Monoid (Nat × String)` es encadenar reglas hasta llegar a hechos, y el resultado, `instMonoidProd Nat String instMonoidNat instMonoidString`, es a la vez el valor que se pasa a la función y el árbol de la derivación. Es una manera de leer, no un teorema: lo que la resolución «demuestra» es que cierto tipo tiene un habitante, y lo hace construyéndolo.

Con `Inhabited` la lectura es literal. `Inhabited α` dice «`α` está habitado», y una instancia es un testigo. La receta `instInhabitedProd` es la introducción de la conjunción: de un habitante de `α` y otro de `β`, uno de `α × β`. No hay instancia de `Inhabited Impossible`, ni la puede haber. Y la resolución de instancias es un demostrador automático modesto, que solo sabe encadenar las reglas que se le han dado. El ejercicio 11.8 explora hasta dónde llega.

### Ejemplo trabajado: la cuenta de una cafetería

> **Ejemplo.** Una cuenta es una lista de líneas, y cada línea, un par con el nombre del producto y su precio: `List (String × Money)`. Queremos ordenarla, calcular el total y el número de productos, y escribir un resumen. No vamos a definir ningún tipo nuevo; todo saldrá de combinar instancias.

Para ordenar pares hace falta un orden entre pares. El natural es el del diccionario: se comparan las primeras componentes y, si empatan, las segundas. Pero `sortOrd`, con una lista de tipo `List (String × Nat)`, falla:

```text
Pruebas.lean:9:6: error(lean.synthInstanceFailed): failed to synthesize instance of type class
  Ord (String × Nat)

Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
```

La biblioteca de la versión 4.36.0 no registra esa instancia. Ni `Prod` ni `Ord` son nuestros, y aun así podemos añadirla, porque una instancia es una declaración aparte del tipo y de la clase:

```lean
instance {α β : Type} [Ord α] [Ord β] : Ord (α × β) where
  compare a b :=
    match compare a.1 b.1 with
    | .eq => compare a.2 b.2
    | other => other

#eval sortOrd [("luis", 25), ("ana", 31), ("ana", 28)]
-- [("ana", 28), ("ana", 31), ("luis", 25)]
```

Si las primeras componentes son iguales, deciden las segundas; si no, vale el resultado de compararlas. (En la última alternativa, `other` es una variable: coincide con cualquier valor y le da nombre.) Ya se puede ordenar la cuenta:

```lean
def order : List (String × Money) :=
  [("tostada", toast), ("café", coffee), ("café", { cents := 130 })]

#eval sortOrd order
-- [("café", { cents := 130 }), ("café", { cents := 150 }), ("tostada", { cents := 220 })]
```

Para esa llamada, Lean ha montado un `Ord (String × Money)` con la receta que acabamos de escribir, el `Ord String` de la biblioteca y el `Ord Money` de la sección 11.4. Y `#eval` ha mostrado el resultado con un `Repr` hecho de cuatro piezas: listas, pares, `String` y `Money`.

El total y el número de productos se obtienen en una sola pasada, combinando pares:

```lean
#eval combineAll (order.map (fun line => (1, line.2)))
-- (3, { cents := 500 })

#eval order.contains ("café", coffee)    -- true
```

Cada línea se convierte en el par `(1, precio)`, y `combineAll` suma los unos por un lado y los precios por otro: usa el `Monoid (Nat × Money)` que sale de la receta de los pares. La segunda orden compara líneas con un `BEq (String × Money)`.

El resumen reúne las tres cosas en una función:

```lean
def receipt (lines : List (String × Money)) : String :=
  let (n, total) := combineAll (lines.map (fun line => (1, line.2)))
  s!"{n} productos: {sortOrd lines}. Total: {total}"

#eval receipt order
-- "3 productos: [(café, 1,30 €), (café, 1,50 €), (tostada, 2,20 €)]. Total: 5,00 €"
```

La interpolación usa `ToString`, no `Repr`: los precios salen en euros, y la lista de pares, con el `ToString` de las listas y de los pares. En `receipt` no hay ni un argumento de más, y sin embargo ha usado más de diez instancias, todas elegidas a partir del tipo `List (String × Money)`.

Una advertencia que ya conoces. Lean ha comprobado que cada pieza existe y que los tipos encajan. No ha comprobado que nuestro `compare` de pares sea de verdad un orden, ni que `Monoid.combine` sea asociativa. Una clase, tal como las hemos escrito, promete operaciones y no propiedades. En Lean las propiedades también se pueden pedir, como campos de la clase cuyo tipo es un enunciado; veremos algo así cuando sepamos demostrar.

## 11.6 `deriving`, de nuevo

### Lo que genera

La sección 8.6 presentó `deriving` como «Lean, escribe tú las funciones de mostrar y de comparar». Ya se puede decir qué escribe: instancias.

```lean
inductive Priority where
  | low
  | medium
  | high
deriving Repr, BEq, Ord, Inhabited

#synth BEq Priority                       -- instBEqPriority
#eval Priority.low == Priority.low        -- true
#eval compare Priority.low Priority.high  -- Ordering.lt
#eval (default : Priority)                -- Priority.low
#eval sortOrd [Priority.high, .low, .medium]
-- [Priority.low, Priority.medium, Priority.high]
```

Cada nombre de la cláusula es una clase, y por cada una Lean genera la función correspondiente y declara la instancia: aquí, `instBEqPriority` y otras tres. El código generado sigue la forma del tipo. Para `BEq` es la igualdad estructural, como la `Tree.beq` que escribimos a mano. Para `Ord`, los constructores se ordenan según se declararon, y dentro de un mismo constructor se comparan los argumentos de izquierda a derecha. Para `Inhabited`, se toma el primer constructor que se pueda rellenar.

```lean
structure Version where
  major : Nat
  minor : Nat
deriving Repr, BEq, Ord, Inhabited

#eval compare (Version.mk 1 9) (Version.mk 2 0)    -- Ordering.lt
#eval compare (Version.mk 2 1) (Version.mk 2 0)    -- Ordering.gt
#eval (default : Version)                          -- { major := 0, minor := 0 }
```

En una estructura, el orden derivado compara los campos en el orden de la declaración: primero `major` y, si empata, `minor`. Para derivar una instancia hacen falta las de los campos; aquí son las de `Nat`.

Si el tipo es genérico, lo que se deriva es una receta de las de la sección anterior:

```lean
inductive MyList (α : Type) where
  | nil
  | cons (head : α) (tail : MyList α)
deriving Repr, BEq

#check @instReprMyList    -- @instReprMyList : {α : Type} → [Repr α] → Repr (MyList α)
#check @instBEqMyList     -- @instBEqMyList : {α : Type} → [BEq α] → BEq (MyList α)
```

En el capítulo 10 escribimos `deriving Repr` bajo `MyList α` sin pensarlo. Esto es lo que generó: una `MyList α` se puede mostrar si se puede mostrar `α`.

### Lo que no genera

`deriving` no es parte del mecanismo de las clases. Es un generador de código que la biblioteca trae para unas cuantas: `Repr`, `BEq`, `Ord`, `Inhabited`, `Hashable` (que calcula un código para las tablas *hash*) y pocas más. Para las demás no hay nada:

```text
Pruebas.lean:3:9: error: No deriving handlers have been implemented for class `ToString`
```

Es la respuesta a `deriving ToString`, y la misma que recibiría nuestra `Monoid`. Tiene sentido: la forma de un tipo determina cuándo dos valores suyos son idénticos, pero no cómo quiere verlos escritos un usuario, ni cuál de las maneras de combinarlos es la buena.

Tampoco conviene derivar cuando la operación que el tipo necesita no es la estructural. Una fracción con numerador y denominador es el ejemplo clásico: `1/2` y `2/4` tienen campos distintos y son el mismo número. Su `BEq` hay que escribirlo a mano (ejercicio 11.4).

La regla práctica del capítulo 8 sigue en pie, con una frase más: toda declaración de un tipo de datos lleva `deriving Repr`, se añaden `BEq`, `Ord` o `Inhabited` cuando hagan falta y la versión estructural sea la correcta, y las demás instancias se escriben con `instance`.

## 11.7 Comparación con interfaces y protocolos

Una clase de tipos se parece a una `interface` de TypeScript y a un `Protocol` de Python: las tres cosas son listas de operaciones que un tipo puede ofrecer, y las tres permiten escribir funciones genéricas «para cualquier tipo que las ofrezca». El parecido es real, pero es una analogía, y se rompe en tres sitios.

### Las operaciones viajan con el valor

En Python, los operadores son métodos de la clase:

```python
@dataclass(frozen=True)
class Money:
    cents: int

    def __add__(self, other: "Money") -> "Money":
        return Money(self.cents + other.cents)

    def __lt__(self, other: "Money") -> bool:
        return self.cents < other.cents

    def __str__(self) -> str:
        return f"{self.cents // 100},{self.cents % 100:02d} €"

    def combine(self, other: "Money") -> "Money":
        return self + other


coffee = Money(150)
toast = Money(220)

print(coffee + toast)  # 3,70 €
print(coffee == Money(150))  # True
print(sorted([toast, coffee]))  # [Money(cents=150), Money(cents=220)]
```

`__add__`, `__lt__` y `__str__` hacen el papel de `Add`, `Ord` y `ToString` (`sorted` ordena llamando a `__lt__`), y `@dataclass` genera `__eq__` y `__repr__` como `deriving BEq, Repr`. Un protocolo nombra un requisito, y una función genérica puede exigirlo:

```python
class Combinable(Protocol):
    def combine(self, other: Self) -> Self: ...


def combine_all[T: Combinable](xs: list[T], empty: T) -> T:
    result = empty
    for x in xs:
        result = result.combine(x)
    return result


print(combine_all([coffee, toast], Money(0)))  # 3,70 €
```

Un `Protocol` describe los métodos que debe tener un objeto, y `Self` es el tipo del propio objeto. `[T: Combinable]` es el `[Monoid α]` de Python: `T` puede ser cualquier tipo que tenga un método `combine` con esa firma. TypeScript lo escribe con una interfaz y `extends`:

```typescript
interface Combinable<T> {
  combine(other: T): T;
}

class Money implements Combinable<Money> {
  readonly cents: number;

  constructor(cents: number) {
    this.cents = cents;
  }

  combine(other: Money): Money {
    return new Money(this.cents + other.cents);
  }
}

function combineAllOf<T extends Combinable<T>>(xs: T[], empty: T): T {
  return xs.reduce((acc, x) => acc.combine(x), empty);
}

console.log(combineAllOf([new Money(150), new Money(220)], new Money(0)).cents); // 370
```

### Primera diferencia: la instancia va aparte del tipo

Para que `Money` fuera `Combinable` hemos escrito `combine` dentro de la clase `Money`. ¿Y para combinar enteros? `combine_all([1, 2, 3], 0)` no pasa la verificación:

```text
error: Value of type variable "T" of "combine_all" cannot be "int"  [type-var]
```

`int` no tiene método `combine`, y no es nuestro: no podemos abrir su declaración y añadírselo. Con `combineAllOf([1, 2, 3], 0)`, tsc dice lo mismo: `Type 'number' is not assignable to type 'Combinable<number>'`. En estos lenguajes, quien decide qué interfaces cumple un tipo es, normalmente, quien lo declara. Para los tipos ajenos queda envolverlos en una clase propia (TypeScript permite además ampliar a posteriori la interfaz `Number` y su prototipo, pero el cambio es global y se desaconseja).

En Lean, `instance : Monoid Nat` es una declaración suelta. No toca `Nat` ni toca `Monoid`, y puede escribirla quien declara el tipo, quien declara la clase o un tercero. En el ejemplo de la cafetería añadimos un `Ord` para los pares sin ser dueños de `Ord` ni de `Prod`.

### Segunda diferencia: elige el compilador, por el tipo

`combine_all` y `combineAllOf` reciben un argumento que `combineAll` no necesitaba: `empty`. Un protocolo describe métodos, y un método se pide a un objeto. Con la lista vacía no hay objeto al que preguntar cuál es su elemento neutro. La función `sum` de Python tiene ese mismo problema, y lo resuelve igual:

```python
bill: list[Money] = [coffee, toast]

print(sum(bill, Money(0)))  # 3,70 €
```

Sin el segundo argumento, `sum` empieza a sumar desde el entero `0`. mypy rechaza `sum(bill)`, y si se ejecuta de todos modos se obtiene `TypeError: unsupported operand type(s) for +: 'int' and 'Money'`.

En Lean la instancia no la elige el valor al ejecutar: la elige el compilador a partir del tipo, y el tipo se conoce aunque no haya ningún valor. Por eso una clase puede tener métodos sin argumentos, como `Monoid.empty`, `default` y `OfNat.ofNat`, que se resuelven por el tipo del *resultado*. `(combineAll [] : String)` es `""` sin que nadie haya dicho cuál es la cadena vacía.

La otra cara es que en Lean no hay despacho dinámico. Una lista de Python puede mezclar objetos de clases distintas, y cada uno responderá a `combine` a su manera. En una `List α` de Lean todos los elementos tienen el mismo tipo y usan la misma instancia. Para mezclar variantes está el tipo suma del capítulo 8.

TypeScript permite ver el mecanismo de Lean sin el buscador. Como una interfaz puede describir cualquier objeto, se puede declarar la tabla de operaciones y pasarla a mano:

```typescript
interface Monoid<T> {
  empty: T;
  combine(a: T, b: T): T;
}

const natSum: Monoid<number> = { empty: 0, combine: (a, b) => a + b };
const stringConcat: Monoid<string> = { empty: "", combine: (a, b) => a + b };

function combineAll<T>(monoid: Monoid<T>, xs: T[]): T {
  return xs.reduce(monoid.combine, monoid.empty);
}

console.log(combineAll(natSum, [1, 2, 3])); // 6
console.log(combineAll(stringConcat, ["sol", "luna", "mar"])); // sollunamar
```

Es, línea por línea, el `MonoidOps` de la sección 11.1: resuelve las dos primeras diferencias (la tabla va aparte del tipo, y `empty` no necesita un objeto) y deja el primer argumento en manos de quien llama. TypeScript no puede ir más lejos, porque sus tipos se borran al compilar y no participan en la elección de ningún valor. Lo que añade una clase de Lean es exactamente ese paso.

### Tercera diferencia: coherencia

Si la instancia se elige por el tipo, más vale que para cada tipo haya una sola. A eso se le llama *coherencia* (coherence): que `==` sobre `Nat`, o el orden de las cadenas, signifiquen lo mismo en todo el programa. Una función que ordena y otra que busca en la lista ordenada tienen que estar hablando del mismo orden.

El precio es que hay que elegir. Los naturales se pueden combinar sumando o multiplicando, y `Monoid Nat` solo puede ser una de las dos cosas. Cuando hace falta la otra, hay dos salidas. Una es pasar la operación a mano en esa llamada, con `@` o con una función como `insertionSortBy`, que no ha dejado de ser útil para ordenar de mayor a menor. La otra es declarar un tipo nuevo que envuelva al original y lleve la otra instancia:

```lean
structure Product where
  value : Nat
deriving Repr

instance : Monoid Product where
  empty := { value := 1 }
  combine a b := { value := a.value * b.value }

#eval combineAll [2, 3, 4]                            -- 9
#eval (combineAll ([2, 3, 4].map Product.mk)).value   -- 24
```

`Product` es un `Nat` con otra etiqueta, y la etiqueta es lo que elige la instancia.

Lean no impone la coherencia: confía en que la respetes. Si declaras una segunda instancia para el mismo tipo, la acepta sin avisar, y desde ese punto usa la más reciente:

```lean
instance : Monoid Nat where
  empty := 1
  combine := (· * ·)

#eval combineAll [2, 3, 4]    -- 24
```

La misma expresión que unas líneas antes valía `9` vale ahora `24`. No lo hagas.

### Resumen de la comparación

| | Python (`Protocol`) | TypeScript (`interface`) | Lean (`class`) |
|---|---|---|---|
| Dónde se escribe la implementación | en la clase del tipo | en la clase del tipo, o en un objeto aparte que se pasa a mano | en una `instance` aparte |
| Añadir la capacidad a un tipo ajeno | no (hay que envolverlo) | no, salvo con el objeto aparte (o modificando el prototipo, para todo el programa) | sí |
| Quién elige la implementación | el objeto, al ejecutar | el objeto, al ejecutar | el compilador, por el tipo |
| Operaciones sin valor del tipo (`empty`, `default`, literales) | no | solo en el objeto aparte | sí |
| Elementos de tipos distintos en una lista | sí | sí | no (hace falta un tipo suma) |
| Una implementación por tipo | sí, por construcción | sí, por construcción | por convención (coherencia) |

Un último apunte. Todas las clases de este capítulo hablan de tipos: `Monoid Nat`, `BEq Money`. Una clase puede hablar también de constructores de tipos como `List` u `Option`, los de tipo `Type → Type` de la sección 10.2, y decir por ejemplo «este contenedor tiene una operación `map`». A clases así llegará el [capítulo 12](12-efectos.md), partiendo de un problema concreto.

## Ejercicios

Las plantillas están en `codigo/Cap11_Ejercicios.lean` y las soluciones, en [F-soluciones-11.md](F-soluciones-11.md) y en `codigo/Cap11_Soluciones.lean`. Cada `sorry` es un hueco, y las órdenes `#eval` de comprobación van comentadas hasta que lo rellenes. El archivo de plantillas repite la clase `Monoid` con sus instancias para `Nat`, `String` y los pares, y las funciones `combineAll` y `sortOrd`. Para ver los resultados, ejecuta `lake lean Cap11_Ejercicios.lean` desde la carpeta `codigo`.

**Ejercicio 11.1 (★).** Predice la respuesta de Lean a cada una de estas ocho órdenes, y compruébalo.

```lean
#eval (default : Nat × String × Bool)
#eval toString [some 1, none]
#eval compare (3 : Int) (-3)
#eval [(1, "a")] == [(1, "a")]
#eval (Monoid.empty : Nat × String)
#eval combineAll [(1, "a"), (2, "b")]
#synth BEq (List (Nat × String))
#synth Monoid (Nat × String)
```

Después, para cada una de las tres órdenes siguientes, que fallan, escribe la línea sangrada que tendrá el mensaje `failed to synthesize instance of type class` (la clase y el tipo), y di si el remedio razonable es declarar una instancia o cambiar la expresión.

```lean
#eval (fun (n : Nat) => n + 1) == (fun (n : Nat) => n + 1)
#eval combineAll [1.5, 2.5]
#eval (7 : String)
```

**Ejercicio 11.2 (★).** Un vector del plano con coordenadas enteras. Declara a mano, sin `deriving`, las cinco instancias. La suma es componente a componente; el texto de `{ x := 3, y := -4 }` es `(3, -4)`; el único literal admitido es `0`, que es el vector nulo, y ese mismo es el valor por omisión.

```lean
structure Vec2 where
  x : Int
  y : Int

instance : Add Vec2 := sorry
instance : BEq Vec2 := sorry
instance : ToString Vec2 := sorry
instance : OfNat Vec2 0 := sorry
instance : Inhabited Vec2 := sorry

def v1 : Vec2 := { x := 3, y := -4 }
def v2 : Vec2 := { x := 1, y := 1 }

-- #eval toString (v1 + v2)                -- "(4, -3)"
-- #eval v1 + 0 == v1                      -- true
-- #eval v1 == v2                          -- false
-- #eval s!"origen: {(default : Vec2)}"    -- "origen: (0, 0)"
```

Puedes sustituir `:= sorry` por `where` y los campos. Cuando funcionen, declara también `Monoid Vec2` y comprueba que `combineAll [v1, v2, v2]` es el vector `(5, -2)`. ¿Qué muestra `#eval v1 + v2`, y por qué instancia?

**Ejercicio 11.3 (★★).** Más monoides. `Monoid Nat` ya está ocupada por la suma, así que el máximo necesita un tipo envoltorio, como `Product` en la sección 11.7; con los booleanos hacemos lo mismo para la conjunción. En `Monoid (Option α)`, `none` es el elemento neutro: combinar con él no cambia nada, y dos `some` se combinan por dentro.

```lean
structure MaxNat where
  value : Nat
deriving Repr

structure All where
  value : Bool
deriving Repr

instance : Monoid MaxNat := sorry
instance : Monoid All := sorry
instance {α : Type} [Monoid α] : Monoid (Option α) := sorry

-- Con `combineAll` y `List.map`, sin recursión.
def maximum (l : List Nat) : Nat := sorry
def allTrue (l : List Bool) : Bool := sorry

-- #eval maximum [3, 9, 4]                      -- 9
-- #eval maximum []                             -- 0
-- #eval allTrue [true, false]                  -- false
-- #eval allTrue []                             -- true
-- #eval combineAll [some 1, none, some 5]      -- some 6
-- #eval combineAll [some "a", some "b"]        -- some "ab"
-- #eval combineAll ([] : List (Option Nat))    -- none
```

¿Por qué `allTrue []` tiene que ser `true`?

**Ejercicio 11.4 (★★).** Fracciones. Suponemos, sin que el tipo lo garantice, que el denominador nunca es cero. Dos fracciones `a/b` y `c/d` son iguales si `a * d` es igual a `c * b`, y se comparan igual, por productos cruzados. Al multiplicar un `Int` por un `Nat`, Lean convierte el `Nat` con la coerción de la sección 11.4. El literal `n` es la fracción `n/1`, y el texto de la fracción de numerador 1 y denominador 2 es `1/2`. No hace falta simplificar el resultado de la suma.

```lean
structure Fraction where
  num : Int
  den : Nat

instance : BEq Fraction := sorry
instance : Ord Fraction := sorry
instance : ToString Fraction := sorry
instance : Add Fraction := sorry
instance (n : Nat) : OfNat Fraction n := sorry

def half : Fraction := { num := 1, den := 2 }
def twoQuarters : Fraction := { num := 2, den := 4 }
def third : Fraction := { num := 1, den := 3 }

-- #eval half == twoQuarters                              -- true
-- #eval half == third                                    -- false
-- #eval compare third half                               -- Ordering.lt
-- #eval toString (half + third)                          -- "5/6"
-- #eval half + 1 == { num := 3, den := 2 }               -- true
-- #eval toString (sortOrd [half, 1, third, 0])           -- "[0/1, 1/3, 1/2, 1/1]"
```

¿Qué respondería `half == twoQuarters` si `Fraction` llevara `deriving BEq`? ¿Y qué ordenaría un `deriving Ord`?

**Ejercicio 11.5 (★★).** Funciones genéricas con argumentos de instancia. Decide tú qué corchetes necesita cada cabecera: están marcados con `sorry` los cuerpos, no los requisitos, y Lean te dirá cuál falta.

```lean
-- Cuántas veces aparece `x`.
def countOf {α : Type} (x : α) : List α → Nat := sorry

-- La lista sin repeticiones; de cada valor se conserva la primera aparición.
def dedup {α : Type} : List α → List α := sorry

-- El mayor elemento, si hay alguno.
def maximum? {α : Type} : List α → Option α := sorry

-- ¿Está ordenada de menor a mayor?
def isSortedOrd {α : Type} : List α → Bool := sorry

-- #eval countOf "a" ["a", "b", "a"]                  -- 2
-- #eval dedup [3, 1, 3, 2, 1]                        -- [3, 1, 2]
-- #eval maximum? ["sol", "luna", "mar"]              -- some "sol"
-- #eval maximum? ([] : List Nat)                     -- none
-- #eval isSortedOrd [1, 2, 2, 5]                     -- true
-- #eval isSortedOrd ["b", "a"]                       -- false
```

Después generaliza `sortsCorrectly`, del ejercicio 10.7, a listas de cualquier tipo: ¿qué dos instancias necesita?

**Ejercicio 11.6 (★★).** Instancias que dependen de otras, sobre los tipos `Tree α` y `MyList α` del capítulo 10 (el archivo de plantillas los declara con `deriving Repr` y nada más). El texto de un árbol es `·` para la hoja y `(izquierdo valor derecho)` para un nodo. El orden de las listas es el del diccionario: la lista vacía va antes que cualquier otra, y dos listas no vacías se comparan por sus cabezas y, si empatan, por sus colas.

```lean
def Tree.toText {α : Type} [ToString α] : Tree α → String := sorry

instance {α : Type} [ToString α] : ToString (Tree α) := sorry

instance {α : Type} : Inhabited (Tree α) := sorry

def MyList.compareLex {α : Type} [Ord α] : MyList α → MyList α → Ordering := sorry

instance {α : Type} [Ord α] : Ord (MyList α) := sorry

-- #eval toString wordTree                               -- "((· a ·) b ·)"
-- #eval s!"{(Tree.node .leaf 1 .leaf : Tree Nat)}"      -- "(· 1 ·)"
-- #eval (default : Tree Nat)                            -- Tree.leaf
-- #eval compare (MyList.cons 1 (.cons 2 .nil)) (MyList.cons 1 (.cons 3 .nil))    -- Ordering.lt
-- #eval compare (MyList.cons 2 .nil) (MyList.cons 1 (.cons 3 .nil))              -- Ordering.gt
-- #eval compare (MyList.nil : MyList Nat) .nil                                   -- Ordering.eq
```

¿Por qué la instancia `Inhabited (Tree α)` no necesita `[Inhabited α]`? ¿La necesitaría un tipo de árboles sin el constructor `leaf`, cuyas hojas llevaran un valor?

**Ejercicio 11.7 (★★).** Una clase propia cuyo único método no tiene argumentos: la lista de todos los valores de un tipo.

```lean
class Enumerable (α : Type) where
  values : List α

instance : Enumerable Bool := sorry
instance : Enumerable Unit := sorry
instance : Enumerable Impossible := sorry
instance {α : Type} [Enumerable α] : Enumerable (Option α) := sorry
instance {α β : Type} [Enumerable α] [Enumerable β] : Enumerable (α ⊕ β) := sorry
instance {α β : Type} [Enumerable α] [Enumerable β] : Enumerable (α × β) := sorry

-- El número de valores de un tipo. El tipo es un argumento explícito.
def cardinality (α : Type) [Enumerable α] : Nat := sorry

-- #eval (Enumerable.values : List (Option Bool))    -- [none, some false, some true]
-- #eval cardinality Bool                            -- 2
-- #eval cardinality (Option Bool)                   -- 3
-- #eval cardinality (Bool × Option Bool)            -- 6
-- #eval cardinality (Bool ⊕ Unit)                   -- 3
-- #eval cardinality (Bool × Impossible)             -- 0
-- #eval cardinality (Option Impossible)             -- 1
```

Dentro de una instancia, para pedir los valores de un tipo concreto puedes escribir `(Enumerable.values : List α)` o `Enumerable.values (α := α)`. Para los pares te hará falta una función auxiliar. Cuando funcione: ¿qué operación aritmética corresponde a `×`, a `⊕` y a `Option`? ¿Se puede escribir una instancia `Enumerable Nat`? ¿Podría `cardinality` ser un método de un protocolo de Python?

**Ejercicio 11.8 (★★★).** La lectura lógica de `Inhabited`. Para no chocar con las instancias de la biblioteca, usamos una clase idéntica con otro nombre:

```lean
class Witness (α : Type) where
  witness : α

instance : Witness Nat where
  witness := 0
```

Para cada uno de estos siete tipos, decide si se puede declarar una instancia de `Witness` sin requisitos, con requisitos (di cuáles) o de ninguna manera. Escribe las que se puedan, y para cada una, el enunciado lógico que le corresponde. `α` y `β` son tipos cualesquiera.

- (a) `α × β`
- (b) `Option α`
- (c) `α → α`
- (d) `α → β`
- (e) `α ⊕ β`
- (f) `Impossible`
- (g) `Impossible → α`

Después responde:

1. En (e) hay dos recetas razonables. La biblioteca de Lean tiene las dos como funciones corrientes para `Inhabited`, y ninguna registrada como instancia. ¿Por qué crees que es así? Relaciónalo con las dos reglas de introducción de la disyunción.
2. Si has declarado las instancias (c) y (d), ¿cuál usa Lean para `Witness (Nat → Nat)`? Compruébalo con `#synth` y con `#eval (Witness.witness : Nat → Nat) 7`. ¿Qué dice eso sobre la coherencia?
3. La resolución de instancias, ¿puede «demostrar» cualquier enunciado verdadero sobre tipos habitados? Da un ejemplo de tipo habitado para el que no encontrará instancia con las recetas que has declarado.

## Resumen

- Una clase de tipos es una estructura declarada con `class`: sus campos, los métodos, son las operaciones que un tipo debe ofrecer. Una instancia es un valor de esa estructura, declarado con `instance` y apuntado en una tabla.
- Un argumento entre corchetes, `[Monoid α]`, es un argumento de instancia: Lean lo busca en la tabla a partir del tipo y lo pasa. La búsqueda se llama resolución de instancias y ocurre al comprobar los tipos. Con `@` la instancia se puede pasar a mano.
- Una función genérica con corchetes sabe de su tipo lo que digan sus corchetes: `[BEq α]` permite `==`, `[Ord α]` permite `compare`. Así se escriben `elem` y `sortOrd` sin recibir la comparación.
- Los operadores y funciones universales son métodos de clases de la biblioteca: `==` de `BEq`, `+` de `Add`, `toString` de `ToString`, `compare` de `Ord`, `default` de `Inhabited`. Para que un tipo propio los tenga, se declara la instancia.
- `#eval` muestra los valores con `Repr` (texto para quien programa) y, si no hay, con `ToString` (texto para quien usa el programa); `s!"…"` usa `ToString`.
- El literal `2` es `OfNat.ofNat 2`, y la instancia se elige por el tipo esperado. Sin contexto es `Nat` porque esa instancia está marcada como instancia por omisión; `-3` es `Int` por la instancia por omisión de `Neg`. La flecha `↑` señala una coerción.
- Una instancia puede pedir otras: `[Monoid α] → [Monoid β] → Monoid (α × β)`. La resolución las encadena. Leídas como lógica, las instancias son reglas, y la resolución, una búsqueda de derivaciones; `Inhabited α` dice literalmente que `α` está habitado.
- `deriving` genera instancias a partir de la forma del tipo, para las clases que tienen generador (`Repr`, `BEq`, `Ord`, `Inhabited`, `Hashable`). Las demás, y las que no deban ser estructurales, se escriben a mano.
- Frente a un protocolo de Python o una interfaz de TypeScript: la instancia se declara aparte del tipo, también para tipos ajenos; la elige el compilador por el tipo y no el objeto al ejecutar, lo que permite métodos sin argumentos; y se espera una sola instancia por tipo (coherencia), cosa que Lean no impone.

## Conceptos introducidos

- Sobrecarga (overloading) (motivación)
- Tabla de operaciones pasada a mano: `MonoidOps`, `combineAllWith` (sección 11.1)
- Clase de tipos (type class), `class`; método; instancia (instance), `instance … where`; `Monoid`, `Monoid.empty`, `Monoid.combine` (sección 11.2)
- Una clase es una estructura y una instancia es un valor; `#synth`; nombres `instMonoidNat` (sección 11.2)
- Argumento de instancia (instance argument), `[Monoid α]`, `[inst : Monoid α]`; resolución de instancias (instance resolution); lectura de `failed to synthesize instance of type class` (sección 11.3)
- `combineAll`, `elem` (sección 11.3)
- `BEq`, `beq`, `==`, `!=`; campos con parámetros en una instancia (sección 11.4)
- `Add` y `HAdd`; tabla de operadores y clases: `Sub`, `Mul`, `Div`, `Mod`, `Neg`, `Append`, `LT`, `LE` (sección 11.4)
- `ToString` y `Repr`; `repr`; cómo elige `#eval` el texto que muestra (sección 11.4)
- `Ord`, `compare`, `Ordering` (`.lt`, `.eq`, `.gt`), `Ordering.isLE`; `insertOrd`, `sortOrd`; `ltOfOrd`, `leOfOrd`; `Decidable` nombrada como clase (sección 11.4)
- `OfNat`, `OfNat.ofNat`; instancia por omisión (default instance); por qué `2` es `Nat` y `-3` es `Int`; `OfScientific` (sección 11.4)
- Coerción (coercion), `↑`, versión mínima (sección 11.4)
- `Inhabited`, `default`; `a[i]!` y `partial` en funciones genéricas (sección 11.4)
- Instancia con argumentos de instancia; resolución recursiva; `instMonoidProd`, `instReprList`, `instBEqProd`, `instInhabitedProd`; `Tree.beq` (sección 11.5)
- Lectura lógica: instancias como reglas, resolución como búsqueda de una prueba, como intuición (sección 11.5)
- `Ord (α × β)` propia; ejemplo de la cuenta: `order`, `receipt` (sección 11.5)
- `deriving` completo: genera instancias; `Ord` e `Inhabited` derivadas; `Hashable` nombrada; clases sin generador (sección 11.6)
- Comparación con `Protocol` e `interface`; coherencia (coherence); tipo envoltorio (`Product`) (sección 11.7)
