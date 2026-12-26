# Capítulo 12. Efectos: `Except`, mónadas, notación `do` e `IO`

## Objetivos de aprendizaje

Al terminar este capítulo sabrás:

- encadenar operaciones que pueden fallar, con `Option` y con `Except`, sin escribir un `match` por cada paso, y definir un tipo propio para los errores;
- explicar qué piden las clases `Functor` y `Monad`, y por qué su parámetro es un constructor de tipos y no un tipo;
- escribir y leer bloques `do` con `←`, `return`, `throw`, `let mut` y `for`, y traducir a mano un bloque sencillo a `>>=`;
- explicar qué es un valor de tipo `IO α`, por qué los efectos aparecen en el tipo y qué significa eso para el diseño de un programa;
- escribir un programa con `main` que lee argumentos y la entrada estándar, construirlo con `lake build` y ejecutarlo con `lake exe`.

## Prerrequisitos

Del registro de conceptos, este capítulo usa:

- del [capítulo 11](11-clases-de-tipos.md): `class`, `instance`, los argumentos de instancia `[C α]`, la resolución de instancias, `#synth`, `ToString`, `Repr` y `OfNat`;
- del [capítulo 10](10-polimorfismo.md): `Option`, `×`, `⊕`, `List`, `Array`, `map`, `foldl`, los argumentos implícitos y el tipo `Type → Type` de un tipo genérico sin aplicar;
- del [capítulo 9](09-recursion-y-totalidad.md): la recursión estructural, los acumuladores, la totalidad y `partial`;
- del [capítulo 8](08-datos.md): `structure`, `inductive`, `match` y `{ s with … }`;
- del [capítulo 7](07-expresiones-y-funciones.md): `fun`, `let`, `if`, la ocultación de nombres, la pureza y el razonamiento ecuacional, `Unit`, `s!"…"`;
- del [capítulo 6](06-instalacion-y-entorno.md): `lake new`, `lake build`, `lake exe`, la plantilla con `Main.lean` y los pasos `:c.o` de la construcción.

Los ejemplos están en `codigo/Cap12.lean`; las comparaciones con Python y TypeScript, en `codigo/cap12.py` y `codigo/cap12.ts`; y el programa de la sección 12.8, en la carpeta `codigo/cap12-pedidos`, que es un proyecto de Lake completo.

## Motivación: tres pasos que pueden fallar

Seguimos en la cafetería del capítulo 11. Hay una carta con precios, en céntimos, y un almacén con las unidades que quedan de cada producto:

```lean
def menu : List (String × Nat) := [("café", 150), ("tostada", 220), ("zumo", 280)]
def stock : List (String × Nat) := [("café", 40), ("tostada", 3), ("zumo", 0)]

#eval menu.lookup "café"      -- some 150
#eval menu.lookup "paella"    -- none
#eval "2".toNat?              -- some 2
#eval "dos".toNat?            -- none
```

`List.lookup` busca una clave en una lista de pares y devuelve el valor que la acompaña, si la encuentra. Es la función `lookup` del ejercicio 10.3, ya hecha.

Un cliente pide por escrito: un producto y una cantidad, como `café 2`. Queremos el importe de esa línea, y para calcularlo hay que dar tres pasos: buscar el precio del producto, leer la cantidad, que llega como texto, y comprobar que quedan unidades suficientes. Los tres pueden fallar. El producto puede no estar en la carta, el texto puede no ser un número, y puede que no quede bastante.

Cada paso, por separado, es fácil: devuelve un `Option`. El problema es juntarlos. El segundo paso solo tiene sentido si el primero ha ido bien, y el tercero, si han ido bien los dos anteriores. En Python escribiríamos tres líneas, y si una falla, una excepción se encargaría de saltarse las demás. En Lean no hay excepciones que vuelen por encima del código: una función total devuelve siempre un valor, y el fallo tiene que estar en ese valor.

Este capítulo parte de ese problema. La solución a «encadenar pasos que pueden fallar» resulta ser la misma que la de «encadenar pasos que escriben en la pantalla», y con ella abriremos la caja negra que el capítulo 6 dejó cerrada: `def main : IO Unit`.

## 12.1 Encadenar fallos con `Option`: la escalera de `match`

Con lo que sabemos, la función se escribe así:

```lean
def costMatch (product quantityText : String) : Option Nat :=
  match menu.lookup product with
  | none => none
  | some price =>
    match quantityText.toNat? with
    | none => none
    | some quantity =>
      match stock.lookup product with
      | none => none
      | some available =>
        if quantity ≤ available then some (price * quantity) else none

#eval costMatch "café" "2"       -- some 300
#eval costMatch "paella" "2"     -- none
#eval costMatch "café" "dos"     -- none
#eval costMatch "tostada" "5"    -- none
```

Funciona, y la exhaustividad de `match` nos ha obligado a decir qué pasa en cada fallo. Pero mira su forma. Cada paso añade un `match` y un nivel de sangrado, y la función baja hacia la derecha como una escalera.

Lo peor no es el sangrado, sino la repetición. Tres veces hemos escrito `| none => none`, que significa «si esto ha fallado, todo ha fallado». Lo único que cambia de un peldaño a otro es el paso que se da y lo que se hace con su resultado.

Python no tiene este problema, y conviene ver por qué:

```python
def cost_or_none(product: str, quantity_text: str) -> int | None:
    price = MENU.get(product)
    if price is None:
        return None
    if not quantity_text.isdecimal():
        return None
    quantity = int(quantity_text)
    available = STOCK.get(product)
    if available is None or quantity > available:
        return None
    return price * quantity
```

La función es plana porque `return` es una sentencia que abandona la función desde cualquier punto. En Lean no hay sentencias: el cuerpo de una función es una sola expresión, y el `else` es obligatorio. Lo que en Python resuelve el flujo de control, aquí habrá que resolverlo con funciones.

## 12.2 Extraer el patrón: `bind` y `>>=`

### Una función para el peldaño

El capítulo 10 enseñó qué hacer con una repetición así: la parte que varía se convierte en argumento. Un peldaño de la escalera recibe dos cosas. Una es el resultado de un paso, que es un `Option α`. La otra es lo que hay que hacer a continuación *si* ese paso ha dado un valor: una función que recibe el valor y devuelve otro `Option`.

```lean
def andThen {α β : Type} (step : Option α) (next : α → Option β) : Option β :=
  match step with
  | none => none
  | some x => next x
```

`andThen` contiene el `| none => none`, una vez y para siempre. Con ella, la escalera se convierte en esto:

```lean
def costAndThen (product quantityText : String) : Option Nat :=
  andThen (menu.lookup product) (fun price =>
  andThen quantityText.toNat? (fun quantity =>
  andThen (stock.lookup product) (fun available =>
  if quantity ≤ available then some (price * quantity) else none)))

#eval costAndThen "café" "2"       -- some 300
#eval costAndThen "tostada" "5"    -- none
```

Léela de arriba abajo: «busca el precio y *después*, llamándolo `price`, lee la cantidad y *después*, llamándola `quantity`, …». Cada `fun` abarca todo lo que queda de función, y por eso `price` sigue disponible en la última línea. Si un paso da `none`, `andThen` no llama a la función que lo sigue, y el `none` baja hasta el final sin que nadie lo toque.

### `Option.bind` y el operador `>>=`

La biblioteca tiene esta función. Se llama `Option.bind`, y tiene un operador, `>>=`, que se lee «bind» (enlazar) y se escribe con esos tres caracteres:

```lean
#check @Option.bind
-- @Option.bind : {α : Type u_1} → {β : Type u_2} → Option α → (α → Option β) → Option β

#eval some 3 >>= fun x => some (x + 1)                  -- some 4
#eval (none : Option Nat) >>= fun x => some (x + 1)     -- none
```

`step >>= next` es `andThen step next`. Como el operador va entre sus dos argumentos, los paréntesis sobran:

```lean
def costBind (product quantityText : String) : Option Nat :=
  menu.lookup product >>= fun price =>
  quantityText.toNat? >>= fun quantity =>
  stock.lookup product >>= fun available =>
  if quantity ≤ available then some (price * quantity) else none

#eval costBind "café" "2"       -- some 300
#eval costBind "tostada" "5"    -- none
```

Cada línea dice «haz esto, y llama al resultado así». Es casi el programa de Python, con el nombre a la derecha de cada paso. La sección 12.5 le dará la vuelta.

TypeScript tiene este mismo operador metido en el lenguaje, para un único caso. El *encadenamiento opcional* `?.` aplica lo que le sigue solo si lo anterior no es `null` ni `undefined`:

```typescript
console.log(menu.get("café")?.toFixed(2)); // 150.00
console.log(menu.get("paella")?.toFixed(2)); // undefined
```

Es `andThen` para los valores que pueden faltar, con sintaxis propia. Aquí haremos lo contrario: una función definida en el propio lenguaje, que servirá para muchas clases de «paso».

## 12.3 `Except ε α`: errores con información

### El tipo

`costBind "tostada" "5"` responde `none`. ¿Qué ha fallado? No se sabe. `Option` dice que no hay resultado, y calla el motivo: tres fallos distintos dan el mismo `none`. Al cliente habría que decirle algo mejor que «no».

Hace falta un tipo cuyos valores sean un resultado o *un error que lleve información*. La biblioteca lo trae, y su declaración es, en esencia, esta:

```lean
inductive Except (ε α : Type) where
  | error (e : ε)
  | ok (value : α)
```

> **Nuevo concepto (`Except`).** Un valor de tipo `Except ε α` es `.ok x`, con `x` de tipo `α`, que significa «ha ido bien y este es el resultado», o `.error e`, con `e` de tipo `ε`, que significa «ha fallado, y este es el motivo». El primer parámetro es el tipo de los errores, y el segundo, el de los resultados.

La letra `ε` (épsilon, `\e` en el editor) es la costumbre para el tipo de los errores. `Except` es la suma `ε ⊕ α` del capítulo 10 con nombres que dicen para qué sirve cada lado, y `Option α` es el caso en que el error no lleva nada.

### Un tipo propio para los errores

El tipo del error podría ser `String`, con un mensaje. Es mejor un tipo inductivo con un constructor por cada manera de fallar, porque quien recibe el error puede distinguir los casos con un `match` y decidir qué hace con cada uno:

```lean
inductive OrderError where
  | unknownProduct (name : String)
  | badQuantity (text : String)
  | outOfStock (name : String) (available : Nat)
deriving Repr
```

Cada constructor guarda los datos que harán falta para explicar el fallo. Ahora los tres pasos, cada uno como una función que devuelve un `Except`:

```lean
def priceOf (product : String) : Except OrderError Nat :=
  match menu.lookup product with
  | some price => .ok price
  | none => .error (.unknownProduct product)

def parseQuantity (text : String) : Except OrderError Nat :=
  match text.toNat? with
  | some quantity => .ok quantity
  | none => .error (.badQuantity text)

def checkStock (product : String) (quantity : Nat) : Except OrderError Unit :=
  let available := (stock.lookup product).getD 0
  if quantity ≤ available then .ok () else .error (.outOfStock product available)

#eval priceOf "café"            -- Except.ok 150
#eval priceOf "paella"          -- Except.error (OrderError.unknownProduct "paella")
#eval checkStock "tostada" 2    -- Except.ok ()
#eval checkStock "tostada" 5    -- Except.error (OrderError.outOfStock "tostada" 3)
```

Fíjate en el tipo de `checkStock`: `Except OrderError Unit`. Es un paso que, si va bien, no tiene nada que contar: su resultado es `()`, el único valor de `Unit`. Solo importa *si* va bien. Volveremos a ver tipos así en cuanto aparezca `IO`.

### El mismo operador

Para encadenar los tres pasos habría que escribir otra escalera, con `| .error e => .error e` donde antes ponía `| none => none`, y después otra `andThen`, casi idéntica a la primera. No hace falta: la biblioteca la tiene, se llama `Except.bind`, y su operador es el mismo `>>=`.

```lean
def lineCostBind (product quantityText : String) : Except OrderError Nat :=
  priceOf product >>= fun price =>
  parseQuantity quantityText >>= fun quantity =>
  checkStock product quantity >>= fun _ =>
  .ok (price * quantity)

#eval lineCostBind "café" "2"       -- Except.ok 300
#eval lineCostBind "paella" "2"     -- Except.error (OrderError.unknownProduct "paella")
#eval lineCostBind "café" "dos"     -- Except.error (OrderError.badQuantity "dos")
#eval lineCostBind "tostada" "5"    -- Except.error (OrderError.outOfStock "tostada" 3)
```

El primer error que aparece detiene la cadena y es el resultado. El tercer paso no da nada útil, y la función que lo sigue ignora su argumento con `fun _`.

Para mostrar los errores al cliente les damos una instancia de `ToString`, y para usar un `Except` desde fuera se hace un `match`, que obliga a atender los dos casos:

```lean
def OrderError.message : OrderError → String
  | .unknownProduct name => s!"no tenemos «{name}»"
  | .badQuantity text => s!"«{text}» no es una cantidad"
  | .outOfStock name available => s!"de «{name}» solo quedan {available}"

instance : ToString OrderError where
  toString := OrderError.message

def describeCost (product quantityText : String) : String :=
  match lineCostBind product quantityText with
  | .ok cost => s!"son {cost} céntimos"
  | .error e => s!"no puede ser: {e}"

#eval describeCost "café" "2"       -- "son 300 céntimos"
#eval describeCost "tostada" "5"    -- "no puede ser: de «tostada» solo quedan 3"
```

### Comparación con las excepciones

En Python, lo natural es lanzar una excepción:

```python
class OrderError(Exception):
    pass


def line_cost(product: str, quantity_text: str) -> int:
    if product not in MENU:
        raise OrderError(f"no tenemos «{product}»")
    quantity = int(quantity_text)
    available = STOCK.get(product, 0)
    if quantity > available:
        raise OrderError(f"de «{product}» solo quedan {available}")
    return MENU[product] * quantity
```

El código es limpio, y el precio está en la firma: `-> int`. Nada en ella dice que la función puede fallar, ni de cuántas maneras. Hay dos, de hecho, y la segunda no se ve: `int("dos")` lanza un `ValueError`. Quien llama puede olvidarse de capturar cualquiera de las dos, y mypy no dirá nada. Era una de las «pruebas de lo falso» de la sección 4.6: una función que lanza una excepción cumple cualquier tipo de retorno.

`Except` es un valor corriente. No vuela ni interrumpe nada, y el tipo `Except OrderError Nat` obliga a quien lo recibe a pasar por un `match` para llegar al número. En TypeScript se imita con una unión discriminada, como las del capítulo 4:

```typescript
type Result<E, A> = { ok: true; value: A } | { ok: false; error: E };

function priceOf(product: string): Result<string, number> {
  const price = menu.get(product);
  return price === undefined
    ? { ok: false, error: `no tenemos «${product}»` }
    : { ok: true, value: price };
}

function andThen<E, A, B>(step: Result<E, A>, next: (a: A) => Result<E, B>): Result<E, B> {
  return step.ok ? next(step.value) : step;
}
```

`Result<E, A>` es `Except ε α`, y `andThen`, su `bind`. Funciona, pero TypeScript no ofrece nada para escribir las cadenas con comodidad. Lean sí, y para entender cómo, hay que mirar antes qué tienen en común los dos `>>=` que hemos usado.

## 12.4 `Functor` y `Monad` como clases

### Clases sobre constructores de tipos

Un mismo operador, `>>=`, que hace cosas distintas con un `Option` y con un `Except`. Después del capítulo 11, eso solo puede ser una cosa: el método de una clase, con una instancia para cada uno. Pero esta clase tiene algo que no tenía ninguna de las de entonces.

Empecemos por un caso más sencillo, que ya conoces. En el capítulo 10 aparecieron `List.map`, `Option.map` y `Array.map`, y el ejercicio 10.5 pedía un `Tree.map`. Todas hacen lo mismo, aplicar una función a lo que hay dentro sin cambiar la forma de lo de fuera, y sus tipos solo se distinguen en el contenedor:

```text
List.map   : (α → β) → List α   → List β
Option.map : (α → β) → Option α → Option β
Array.map  : (α → β) → Array α  → Array β
```

Una clase que diga «este tipo tiene `map`» no puede tener como parámetro un tipo `α`, como `BEq α` o `Monoid α`. Lo que varía de una línea a otra no es `List Nat` ni `Option String`, sino `List`, `Option` y `Array` a secas: lo que la sección 10.2 llamó una función de `Type` en `Type`.

> **Nuevo concepto (Constructor de tipos; clases sobre `Type → Type`).** Un *constructor de tipos* (type constructor) es algo que, aplicado a un tipo, da un tipo: `List`, `Option`, `Array`, `Tree`. Su tipo es `Type → Type`. El parámetro de una clase puede ser un constructor de tipos, y entonces sus métodos pueden hablar de `f α` para cualquier `α`.

La clase de los constructores con `map` se llama `Functor`, y en esencia es esta:

```lean
class Functor (f : Type → Type) where
  map : {α β : Type} → (α → β) → f α → f β
```

El parámetro `f` es un constructor de tipos, y `map` promete, para cualesquiera `α` y `β`, una función de `f α` en `f β`. La instancia se declara para `Option`, no para `Option Nat`. (El nombre, *funtor*, viene de las matemáticas, como *monoide*.) El operador de `Functor.map` es `<$>`, que se escribe con esos tres caracteres:

```lean
#eval (· + 1) <$> some 3                              -- some 4
#eval (· + 1) <$> [1, 2, 3]                           -- [2, 3, 4]
#eval (· + 1) <$> #[1, 2, 3]                          -- #[2, 3, 4]
#eval (· + 1) <$> (.ok 3 : Except OrderError Nat)     -- Except.ok 4
#eval Functor.map (· + 1) (some 3)                    -- some 4

#synth Functor Option    -- instFunctorOption
#synth Functor List      -- List.instFunctor
```

`g <$> x` es `Functor.map g x`: aplica `g` dentro de `x`. La cuarta línea aplica la función al resultado de un `Except`, si lo hay. Pero `Except` tiene dos parámetros, y un funtor solo uno. El constructor que tiene la instancia es `Except OrderError`, con el tipo del error ya fijado: una aplicación parcial, como `add 3` en el capítulo 7, pero entre tipos.

> **Advertencia (un tipo donde iba un constructor).** Si escribes `Functor (Option Nat)`, Lean responde con un error de tipos, porque `Option Nat` es un tipo y la clase espera una función entre tipos. Es la respuesta a `#synth Functor (Option Nat)`:
>
> ```text
> Pruebas.lean:1:15: error: Application type mismatch: The argument
>   Option Nat
> has type
>   Type
> but is expected to have type
>   Type → Type
> in the application
>   Functor (Option Nat)
> ```

### La clase `Monad`

`>>=` sigue el mismo esquema. Compara los tipos de las dos funciones de la biblioteca, quitándoles los `Type u_1` y `Type u_2`, que, como en la sección 10.2, se leen `Type`:

```text
Option.bind : Option α   → (α → Option β)   → Option β
Except.bind : Except ε α → (α → Except ε β) → Except ε β
```

Con `m` en el lugar de `Option` y de `Except ε`, las dos líneas son `m α → (α → m β) → m β`. Falta una pieza. La última línea de `lineCostBind` era `.ok (price * quantity)`, y la de una versión con `Option` sería `some (…)`: hace falta una manera de convertir un valor corriente en un paso que no falla y lo devuelve. Se llama `pure`. La clase que reúne las dos operaciones es esta, en esencia:

```lean
class Monad (m : Type → Type) where
  pure : {α : Type} → α → m α
  bind : {α β : Type} → m α → (α → m β) → m β

instance : Monad Option where
  pure := some
  bind := Option.bind

instance {ε : Type} : Monad (Except ε) where
  pure := .ok
  bind := Except.bind
```

> **Definición (Mónada).** Una *mónada* (monad) es un constructor de tipos `m : Type → Type` con una instancia de la clase `Monad`: una función `pure : α → m α`, que convierte un valor en un paso que solo lo devuelve, y una función `bind : m α → (α → m β) → m β`, que encadena un paso con lo que hay que hacer con su resultado. La expresión `x >>= f` es `bind x f`.

La palabra tiene fama de difícil, y no la merece: es el nombre de la clase que captura el patrón de la sección 12.2. Un valor de tipo `m α` es un *paso* que, de alguna manera, produce un `α`; la mónada decide qué significa «de alguna manera». En `Option`, que puede no producirlo. En `Except ε`, que en su lugar puede dar un error. `bind` es la regla para poner un paso detrás de otro, y cada mónada tiene la suya.

La declaración de la biblioteca es más larga que la nuestra. Está repartida en piezas (`pure` es el método de una clase `Pure`, y `bind`, el de otra llamada `Bind`), incluye a `Functor`, porque con `pure` y `bind` se puede escribir `map`, y vale para más tipos que los de `Type` (el capítulo 15 explicará cuáles). `#print Monad` lo muestra todo. Para usarla basta la versión de arriba:

```lean
#check (Except OrderError)          -- Except OrderError : Type u_1 → Type u_1
#synth Monad Option                 -- instMonadOption
#synth Monad (Except OrderError)    -- Except.instMonad

#eval (pure 5 : Option Nat)                  -- some 5
#eval (pure 5 : Except OrderError Nat)       -- Except.ok 5
```

(`Type u_1 → Type u_1` se lee `Type → Type`, como en el capítulo 10.) `pure` es un método sin argumento del tipo en cuestión, como `Monoid.empty`: la instancia se elige por el tipo esperado.

### Para qué sirve la clase

Una clase permite escribir funciones genéricas. Esta aplica a cada elemento de una lista una función que puede fallar, y reúne los resultados:

```lean
def mapAll {m : Type → Type} [Monad m] {α β : Type} (f : α → m β) : List α → m (List β)
  | [] => pure []
  | x :: xs =>
    f x >>= fun y =>
    mapAll f xs >>= fun ys =>
    pure (y :: ys)

#eval mapAll String.toNat? ["1", "2", "3"]    -- some [1, 2, 3]
#eval mapAll String.toNat? ["1", "dos", "3"]  -- none
#eval mapAll priceOf ["café", "zumo"]         -- Except.ok [150, 280]
#eval mapAll parseQuantity ["1", "dos", "tres"]
-- Except.error (OrderError.badQuantity "dos")
#eval ["café", "zumo"].mapM priceOf           -- Except.ok [150, 280]
```

`mapAll` no sabe qué mónada le ha tocado. Solo usa `pure` y `>>=`, que su argumento `[Monad m]` le garantiza. Con `String.toNat?`, `m` es `Option`, y el resultado es `none` en cuanto un texto no es un número. Con `parseQuantity`, `m` es `Except OrderError`, y el resultado es el primer error. Una sola definición sirve para todas las mónadas. La biblioteca la tiene con el nombre `List.mapM`, y tiene más con esa M final.

No todas las mónadas tratan de fallos. El ejercicio 12.4 define una cuyos pasos van dejando anotaciones, y la sección 12.7 presenta la más importante, cuyos pasos actúan sobre el mundo exterior.

> **Para profundizar (las leyes).** Se espera que `pure` y `bind` cumplan tres igualdades: `pure x >>= f` es `f x`; `m >>= pure` es `m`; y encadenar es asociativo, `(m >>= f) >>= g` es `m >>= fun x => f x >>= g`. Son las que hacen que un bloque de pasos signifique lo mismo se agrupe como se agrupe. La clase `Monad` no las exige, igual que nuestra `Monoid` no exigía la asociatividad. La biblioteca tiene una clase aparte, `LawfulMonad`, que las enuncia; es de las cosas que podremos leer a partir de la Parte III.

## 12.5 Notación `do`

### Los mismos pasos, con otra letra

`lineCostBind` se lee bien, pero el nombre de cada resultado queda lejos, al final de la línea, y los `>>= fun` son ruido. Lean tiene una notación para escribir exactamente lo mismo:

```lean
def lineCost (product quantityText : String) : Except OrderError Nat := do
  let price ← priceOf product
  let quantity ← parseQuantity quantityText
  checkStock product quantity
  return price * quantity

#eval lineCost "café" "2"       -- Except.ok 300
#eval lineCost "tostada" "5"    -- Except.error (OrderError.outOfStock "tostada" 3)
```

La palabra `do` abre un bloque de pasos, uno por línea y con el mismo sangrado. Hay cuatro clases de línea:

- `let x ← paso` da el paso y llama `x` a su resultado. La flecha se escribe `\l`, o con los caracteres `<-`. Si `paso` tiene tipo `m α`, entonces `x` tiene tipo `α`.
- Un paso a secas, como `checkStock product quantity`, se da sin recoger su resultado. Solo se admite si no hay nada que recoger, es decir, si su tipo es `m Unit`.
- `let x := valor` es el `let` de siempre, para cálculos que no son pasos.
- La última línea es el resultado del bloque. `return valor` es `pure valor`. También puede ser un paso, de cualquier tipo `m α`: la regla del `m Unit` solo afecta a los pasos que no son el último.

Parece un programa imperativo, y no lo es. La notación `do` es azúcar sintáctico: una abreviatura que Lean traduce a `>>=` al leer el bloque, guiándose por el tipo que se espera de él.

> **Definición (Traducción de `do`).** Un bloque `do` se traduce a `>>=` línea a línea:
>
> | En el bloque | Significa |
> |---|---|
> | `let x ← paso` seguido de `resto` | `paso >>= fun x => resto` |
> | `paso` seguido de `resto` | `paso >>= fun _ => resto` |
> | `let x := valor` seguido de `resto` | `let x := valor; resto` |
> | `return valor`, al final | `pure valor` |
> | `paso`, al final | `paso` |

Aplica la tabla a `lineCost`, de arriba abajo, y obtendrás `lineCostBind`, letra por letra (con `pure` donde pusimos `.ok`, que para `Except` es lo mismo). «El resto del bloque» es el cuerpo de un `fun`, y por eso un nombre introducido con `←` se puede usar en todas las líneas siguientes. Y si un paso falla, las líneas siguientes no se ejecutan, sin que ningún `if` lo compruebe, porque así es el `bind` de `Except`.

¿Qué `bind` usa un bloque? El de la mónada que diga el tipo esperado. El mismo texto, con otro tipo, es otro programa:

```lean
def costDo (product quantityText : String) : Option Nat := do
  let price ← menu.lookup product
  let quantity ← quantityText.toNat?
  let available ← stock.lookup product
  if quantity ≤ available then some (price * quantity) else none

#eval costDo "café" "2"       -- some 300
#eval costDo "tostada" "5"    -- none
```

Aquí el tipo es `Option Nat`, los pasos son `Option` y el `bind` es el de la escalera. `costDo` es `costMatch`, la función de la sección 12.1, sin un solo `match`. La instancia la elige el compilador a partir del tipo, como todas las del capítulo 11.

Cuando el resultado de un paso se usa una sola vez, se puede incrustar con `(← paso)` en mitad de una expresión, sin darle nombre:

```lean
def lineCostShort (product quantityText : String) : Except OrderError Nat := do
  let quantity ← parseQuantity quantityText
  checkStock product quantity
  return (← priceOf product) * quantity

#eval lineCostShort "café" "2"    -- Except.ok 300
#eval lineCostShort "paella" "2"  -- Except.error (OrderError.outOfStock "paella" 0)
```

Lean saca el paso incrustado a una línea propia, justo antes de la que lo contiene. Fíjate en lo que eso significa aquí: `priceOf` se da después de `checkStock`, y con un producto que no existe el error que sale primero ya no es el bueno. En una mónada, mover un paso de sitio cambia el programa: `(← …)` abrevia, pero no reordena por ti.

> **Advertencia (`:=` donde hacía falta `←`).** Es el error más frecuente al empezar. `let x := paso` no da el paso: llama `x` al paso mismo, que es un valor de tipo `m α`, no un `α`. El error llega después, cuando `x` se usa como si fuera el resultado. Con `let quantity := quantityText.toNat?` en `costDo`, el producto `price * quantity` se rechaza:
>
> ```text
> Pruebas.lean:5:9: error(lean.synthInstanceFailed): failed to synthesize instance of type class
>   HMul Nat (Option Nat) ?m.9
>
> Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
> ```
>
> No se puede multiplicar un `Nat` por un `Option Nat`. Cuando un mensaje hable de un `Option`, un `Except` o un `IO` donde esperabas el valor de dentro, busca un `:=` que debió ser `←`. El error contrario también existe: un paso suelto cuyo resultado no es `Unit`, como `priceOf product` en una línea, da un `Type mismatch` que dice que se esperaba `Except OrderError Unit`.

### `throw` y `try … catch`

En `Except`, un error se produce con `throw e`, que es otra manera de escribir `.error e` y es una función corriente, que vale también fuera de un bloque `do`. Dentro de un bloque, el error se atiende con `try … catch`:

```lean
#eval (throw (.badQuantity "dos") : Except OrderError Nat)
-- Except.error (OrderError.badQuantity "dos")

def lineCostLenient (product quantityText : String) : Except OrderError Nat := do
  try
    lineCost product quantityText
  catch
    | .outOfStock name available => lineCost name (toString available)
    | other => throw other

#eval lineCostLenient "tostada" "5"    -- Except.ok 660
#eval lineCostLenient "paella" "5"     -- Except.error (OrderError.unknownProduct "paella")
```

`lineCostLenient` es una versión complaciente: si no queda bastante, sirve lo que haya. El bloque tras `try` se intenta; si da un error, se elige una alternativa de `catch` con patrones sobre el error, como en un `match`. El error de existencias se arregla, y cualquier otro se vuelve a lanzar.

Las palabras son las de Python y TypeScript, y el mecanismo es otro: `try … catch` es un `match` sobre un valor de tipo `Except`, con otra sintaxis, y el tipo de la función sigue diciendo qué errores pueden salir de ella. Sin la notación, la misma función se escribe así:

```lean
def lineCostLenientMatch (product quantityText : String) : Except OrderError Nat :=
  match lineCost product quantityText with
  | .error (.outOfStock name available) => lineCost name (toString available)
  | other => other

#eval lineCostLenientMatch "tostada" "5"    -- Except.ok 660
```

Cuando no hace falta distinguir errores, tras `catch` puede ir un solo nombre en lugar de alternativas: `catch e => …`.

## 12.6 `let mut`, `for`, `if` sin `else`: imperativo solo en apariencia

### Un bucle con una variable

Un pedido son varias líneas, y su importe, la suma de los importes de cada una. Dentro de un bloque `do` se puede escribir como en cualquier lenguaje imperativo:

```lean
def orderTotal (lines : List (String × String)) : Except OrderError Nat := do
  let mut total := 0
  for (product, quantityText) in lines do
    let cost ← lineCost product quantityText
    total := total + cost
  return total

#eval orderTotal [("café", "2"), ("tostada", "1")]    -- Except.ok 520
#eval orderTotal [("café", "2"), ("paella", "1"), ("tostada", "9")]
-- Except.error (OrderError.unknownProduct "paella")
#eval orderTotal []                                   -- Except.ok 0
```

Hay tres novedades. `let mut total := 0` declara una variable que se puede reasignar (*mut* es de *mutable*). `for x in colección do` ejecuta el bloque sangrado una vez por cada elemento de una lista o de un array, y en lugar de `x` puede ir un patrón, como aquí el del par. Y `total := total + cost`, sin `let`, reasigna la variable.

El capítulo 7 dijo que en Lean no hay variables que cambien, y sigue siendo verdad. Esto es, en esencia, lo que Lean escribe a partir de ese bucle:

```lean
def orderTotalLoop (total : Nat) : List (String × String) → Except OrderError Nat
  | [] => pure total
  | (product, quantityText) :: rest =>
    lineCost product quantityText >>= fun cost =>
    orderTotalLoop (total + cost) rest

#eval orderTotalLoop 0 [("café", "2"), ("tostada", "1")]    -- Except.ok 520
```

Es la recursión con acumulador de la sección 9.2. La variable `total` es el acumulador, que cada vuelta entrega a la siguiente, y la «reasignación» es llamar a la vuelta siguiente con otro valor: la ocultación de nombres de la sección 7.4, automatizada. Cada vuelta se encadena con la siguiente por `>>=`, y por eso el bucle se detiene solo en el primer error, como muestra el segundo `#eval`: la línea de la tostada, que también está mal, no llega a mirarse.

> **Intuición (imperativo solo en apariencia).** `let mut` y `for` son azúcar sintáctico, como el resto de `do`. No hay ninguna celda de memoria que cambie: `orderTotal` es una función pura, que para los mismos argumentos da el mismo resultado, y se puede razonar sobre ella sustituyendo iguales por iguales. Una variable `mut` vive solo dentro de su bloque `do` y no existe fuera de él. Lo que ganas es la notación de siempre para los algoritmos que se piensan mejor como bucles; lo que no pierdes es nada.

Si olvidas el `mut`, el mensaje no deja dudas:

```text
Pruebas.lean:5:4: error: Variable `total` cannot be mutated. Only variables declared using `let mut` can be mutated.
      If you did not intend to mutate but define `total`, consider using `let total` instead
```

### Bucles en código puro: `Id.run`

¿Y si la función no puede fallar? La sección 10.5 prometió una notación con `for` para construir un array, en lugar del `foldl`. Un bloque `do` necesita una mónada que le diga cómo encadenar los pasos, y `Array Nat` no lo es. Si lo intentas con un tipo de resultado que no es una aplicación de tipos, como `Nat`, Lean te da la solución en el mensaje:

```text
Pruebas.lean:1:30: error: invalid `do` notation, expected type is not a monad application
  Nat
You can use the `do` notation in pure code by writing `Id.run do` instead of `do`, where `Id` is the identity monad.
```

Con `Array Nat` el mensaje es peor (`failed to synthesize instance of type class ForIn Array (List Nat) ?α`), porque Lean toma `Array` por la mónada y no le encuentra instancia. El remedio es el mismo.

`Id` es la mónada más simple que existe, la *identidad*: `Id α` es `α`, un paso es directamente su resultado, y `bind` se limita a pasárselo a la función siguiente. No añade ningún efecto, y sirve para usar la notación. `Id.run` devuelve el valor de un bloque escrito en ella:

```lean
def squares (n : Nat) : Array Nat := Id.run do
  let mut result := #[]
  for i in List.range n do
    result := result.push (i * i)
  return result

#eval squares 6    -- #[0, 1, 4, 9, 16, 25]
```

Es el `squares` de la sección 10.5, y sigue siendo aquel `foldl`: su tipo es `Nat → Array Nat`, sin rastro de efectos.

### `if` sin `else` y `return` anticipado

Dentro de un bloque `do`, un `if` puede no tener `else`: si la condición no se cumple, no se hace nada. Lean escribe por ti `else pure ()`, el paso que no hace nada. El `else` sigue siendo obligatorio, como en la sección 7.4; lo que se omite es escribirlo. Las ramas de un `if` o de un `match` son a su vez bloques, con sus propios pasos. Este ejemplo recorre los caracteres de una cadena, que `String.toList` entrega como una lista:

```lean
#eval "a1b2".toList                   -- ['a', '1', 'b', '2']
#eval String.ofList ['s', 'o', 'l']   -- "sol"

def onlyDigits (s : String) : String := Id.run do
  let mut kept := ""
  for c in s.toList do
    if c.isDigit then
      kept := kept.push c
  return kept

#eval onlyDigits "tel. 91 555 01 23"    -- "915550123"
```

`String.toList` convierte una cadena en su `List Char`, y `String.ofList` hace el camino contrario. Recorrer un texto carácter a carácter es el primer paso de cualquier programa que lea un lenguaje, y lo haremos a fondo en el capítulo 13.

Hasta ahora `return` estaba al final. En medio de un bloque hace lo que su nombre promete: abandona el bloque `do` entero con ese resultado, también desde dentro de un bucle.

```lean
def firstNegative? (l : List Int) : Option Int := Id.run do
  for x in l do
    if x < 0 then
      return some x
  return none

#eval firstNegative? [3, -1, 4, -5]    -- some (-1)
#eval firstNegative? [3, 1]            -- none
```

Fíjate en que la mónada de este bloque es `Id`, no `Option`. Aquí `Option Int` es un valor corriente, el resultado de la función, y por eso se escribe `return some x` y `return none`, con el constructor a la vista. Con `: Option Int := do`, sin `Id.run`, la mónada sería `Option`, y se escribiría `return x`, con `none` al final.

Es el `return` anticipado que la sección 12.1 echaba de menos, y tampoco es una sentencia: Lean traduce el bucle a una función que, en cada vuelta, dice si hay que seguir o si ya hay resultado. Dentro de un `for` existen también `break` y `continue`. Y hay un `while condición do`, que no usaremos: para los bucles que no recorren una colección, este libro escribe una función recursiva, que deja a la vista la cuestión de la terminación.

## 12.7 `IO`: efectos en el tipo

### Acciones

Todas las funciones que hemos escrito desde el capítulo 7 son puras: calculan un resultado a partir de sus argumentos y no hacen nada más. Un programa útil tiene que hacer algo más: escribir en la pantalla, leer lo que teclea el usuario, abrir un archivo. A eso se le llama tener *efectos* (side effects). La sección 7.6 prometió que en Lean los efectos irían en el tipo, y este es el tipo:

```lean
#check IO.println "hola"    -- IO.println "hola" : IO Unit
#eval IO.println "hola"     -- hola
```

> **Nuevo concepto (`IO`, acción).** Un valor de tipo `IO α` es una *acción* (action): la descripción de algo que se puede ejecutar, que al ejecutarse puede tener efectos sobre el mundo exterior y que, si termina bien, produce un `α`. `IO Unit` es el tipo de las acciones que no producen nada útil. Las siglas son de *input/output*, entrada y salida.

`IO.println "hola"` no escribe nada: *es* la acción de escribir `hola`. Quien la ejecuta es `#eval`, que cuando el valor que le dan es una acción, en lugar de mostrarla, la lleva a cabo. La diferencia entre tener una acción y ejecutarla se ve en cuanto se trata a las acciones como lo que son, valores:

```lean
def greet : IO Unit := IO.println "¡Hola!"

def twiceIO (action : IO Unit) : IO Unit := do
  action
  action

#eval twiceIO greet
-- ¡Hola!
-- ¡Hola!

#eval [greet, greet, greet].length    -- 3

def doubleQuietly (n : Nat) : Nat :=
  let _ := IO.println "calculando"
  2 * n

#eval doubleQuietly 4    -- 8
```

`greet` es una acción con nombre. `twiceIO` recibe una acción y construye otra, que la ejecuta dos veces: la misma acción, ejecutada dos veces, saluda dos veces. Una lista de tres acciones tiene longitud 3, y calcularla no escribe nada. Y `doubleQuietly` *menciona* una acción, pero es una función pura de `Nat` en `Nat`: no puede ejecutarla, y su `#eval` no muestra ningún `calculando`.

> **Intuición (una acción es una receta).** Una acción se parece a una receta de cocina: tenerla, copiarla o meterla en una lista no enciende el horno. Las recetas se combinan en recetas más largas, y solo cocina quien ejecuta la receta final. Es una imagen para pensar, no la definición de `IO`, y basta para todo lo que sigue.

Las acciones se combinan con lo que ya sabes, porque `IO` es una mónada:

```lean
#check (IO)         -- IO : Type → Type
#synth Monad IO     -- instMonadEIO
```

En un bloque `do` de tipo `IO α`, cada línea es una acción, `let x ← acción` la ejecuta y llama `x` a lo que produce, y `bind` significa «ejecuta esta y después aquella». Todo lo de las secciones 12.5 y 12.6 vale tal cual. Lo que cambia es el significado de «paso»: en `Except` podía fallar, y en `IO` puede hacer cualquier cosa.

```lean
def reportCost (product quantityText : String) : IO Unit := do
  match lineCost product quantityText with
  | .ok cost => IO.println s!"{quantityText} × {product}: {cost} céntimos"
  | .error e => IO.eprintln s!"error: {e}"

#eval reportCost "café" "2"      -- 2 × café: 300 céntimos
#eval reportCost "paella" "2"    -- error: no tenemos «paella»

def reportAll (lines : List (String × String)) : IO Nat := do
  let mut count := 0
  for (product, quantityText) in lines do
    reportCost product quantityText
    count := count + 1
  return count

#eval reportAll [("café", "2"), ("zumo", "1")]
-- 2 × café: 300 céntimos
-- error: de «zumo» solo quedan 0
-- 2
```

`IO.println` escribe una línea en la *salida estándar* del programa (cualquier valor con `ToString`, no solo cadenas); `IO.print` hace lo mismo sin el salto de línea; `IO.eprintln` escribe en la *salida de errores*, que la terminal muestra igual pero se puede redirigir aparte. `reportCost` llama a la función pura `lineCost` como a cualquier función, sin flecha, porque calcular no es una acción, y decide qué escribir con un `match`. `reportAll` es una acción que produce un número: el último `#eval` ejecuta sus efectos y después muestra el `2`.

### Por qué en el tipo

En Python, cualquier función puede escribir en un archivo, y su firma no lo dice: `def f(n: int) -> int` puede hacer lo que quiera por el camino. En Lean, el tipo `Nat → Nat` es una garantía: esa función no lee, no escribe y no depende de nada más que de su argumento. Si una función hace algo de eso, su tipo acaba en `IO`. (Hay dos clases de grietas. Unas son ayudas para depurar, que escriben un mensaje sin que el tipo lo diga: el pánico de la sección 10.5 y la orden `dbg_trace`. Las otras son las funciones marcadas `unsafe`, que Lean aísla del resto y que este libro no usa. Para la lógica, ninguna existe.)

Lo que sostiene la garantía es que de `IO` no se sale. Fuera del código marcado `unsafe`, no hay ninguna función de tipo `IO α → α` que «saque» el resultado de una acción. La única manera de usarlo es encadenar la acción con `>>=`, que es lo que hace la flecha `←` de un bloque `do`, y lo que resulta vuelve a ser una acción. Los efectos son contagiosos hacia arriba: quien ejecuta una acción es una acción.

Eso ordena los programas. La acción `main` y lo que ella ejecuta forman una capa exterior, que habla con el mundo. Todo lo demás es código puro, que esa capa llama y que no puede llamarla a ella: es lo que se prueba con `#eval`, lo que se reutiliza y, más adelante, lo que se demuestra. Es la separación entre `Main.lean` y la biblioteca que proponía la plantilla del capítulo 6, ahora vigilada por los tipos.

### Errores y lectura

`IO` trae incorporado lo que `Except` hacía con los errores. Una acción puede fallar, por ejemplo al abrir un archivo que no existe, y su error es un valor del tipo `IO.Error`, que se lanza con `throw` y se atiende con `try … catch`:

```lean
def failing : IO Nat := do
  IO.println "antes"
  throw (IO.userError "algo ha ido mal")

def recovered : IO Nat := do
  try
    failing
  catch e =>
    IO.println s!"capturado: {e}"
    return 0

#eval recovered
-- antes
-- capturado: algo ha ido mal
-- 0
```

`IO.userError` fabrica un error a partir de un mensaje. Si nadie lo captura, el programa termina en ese punto y escribe `uncaught exception: algo ha ido mal`.

Para leer lo que el usuario teclea hacen falta dos acciones. `IO.getStdin` produce la *entrada estándar* del programa, un valor de tipo `IO.FS.Stream`, y su función `getLine` es la acción de leer de ella una línea. El editor no tiene teclado que ofrecer a un `#eval`, así que este ejemplo es un programa. Guárdalo en un archivo `Saludo.lean`:

```lean
def main : IO Unit := do
  IO.print "¿Cómo te llamas? "
  let stdin ← IO.getStdin
  let name ← stdin.getLine
  IO.println s!"Hola, {name.trimAscii.toString}."
```

La orden `lean --run` ejecuta la acción `main` de un archivo sin construir nada, lo que resulta cómodo para probar:

```bash
lean --run Saludo.lean
```

```text
¿Cómo te llamas? Ana
Hola, Ana.
```

El programa espera en la primera línea hasta que escribes `Ana` y pulsas Intro. La línea que entrega `getLine` incluye el salto de línea final; `trimAscii` quita los espacios y saltos de los extremos, y `toString` convierte su resultado, que es una vista de un trozo de la cadena, en una cadena corriente. Cuando la entrada se acaba, `getLine` produce la cadena vacía: así sabremos, en la sección siguiente, cuándo dejar de leer.

> **Advertencia (`:=` donde hacía falta `←`, otra vez).** Con `let line := stdin.getLine`, `line` es la acción de leer, no la línea leída. Lean lo descubre al intentar escribirla:
>
> ```text
> Pruebas.lean:4:2: error(lean.synthInstanceFailed): failed to synthesize instance of type class
>   ToString (IO String)
>
> Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
> ```
>
> Una acción no se puede convertir en texto. La línea que querías es `let line ← stdin.getLine`.

> **Para profundizar (qué hay dentro de `IO`).** `#print IO` responde que `IO` es `EIO IO.Error`, y `#print EIO`, que es `EST ε IO.RealWorld α`: se construye con un tipo llamado `IO.RealWorld`. Por dentro, una acción es una función que recibe «el estado del mundo» y devuelve el resultado, o un error, junto con el mundo siguiente. Ese mundo no contiene nada: es un testigo que pasa de una acción a la siguiente y fija el orden en que se ejecutan. No hace falta saberlo para usar `IO`, pero explica por qué una acción puede ser un valor puro: es una función, y no hace nada hasta que alguien le entrega el mundo. Solo el arranque del programa puede.

## 12.8 `def main`: programas ejecutables

### El tipo de `main`

Ya podemos leer la plantilla del capítulo 6. `def main : IO Unit` es una acción, y un programa ejecutable es eso: la acción llamada `main`, que el sistema ejecuta al arrancar. Lean admite estas formas:

| Tipo de `main` | El programa… |
|---|---|
| `IO Unit` | no mira sus argumentos y termina con el código de salida 0 (o 1, si queda una excepción sin capturar) |
| `IO UInt32` | termina con el código de salida que la acción produzca |
| `List String → IO UInt32` | recibe además los argumentos de la línea de órdenes |

El *código de salida* (exit code) es el número con que un programa dice a quien lo lanzó cómo le ha ido: 0 es «bien», y cualquier otro valor, «mal». `UInt32` es el tipo de los enteros sin signo de 32 bits; sus literales son los de siempre, gracias a `OfNat`. Los argumentos llegan como una lista de cadenas, sin el nombre del programa. También vale `List String → IO Unit`. Con cualquier otro tipo, Lean rechaza la definición y dice cuáles admite (`PUnit` es una variante de `Unit`):

```text
Pruebas.lean:1:4: error: `main` function must have type `(List String →)? IO (UInt32 | Unit | PUnit)`
```

### El proyecto

Vamos a convertir la cafetería en un programa. Crea un proyecto como en la sección 6.4:

```bash
lake new Pedidos
cd Pedidos
```

La plantilla es la de entonces, con otro nombre: una biblioteca `Pedidos`, cuyo código está en `Pedidos/Basic.lean`, y un ejecutable `pedidos`, en minúsculas, cuyo punto de partida es `Main.lean`. Seguiremos la separación de la sección anterior: la parte pura a la biblioteca, las acciones a `Main.lean`.

Sustituye el contenido de `Pedidos/Basic.lean` por las definiciones de este capítulo que forman el cálculo: `menu`, `stock`, `OrderError` con su `message` y su instancia de `ToString`, `priceOf`, `parseQuantity`, `checkStock` y `lineCost`. (El archivo completo está en `codigo/cap12-pedidos/Pedidos/Basic.lean`.) Añade al final tres definiciones nuevas, también puras:

```lean
-- Un precio en céntimos, escrito en euros.
def euros (cents : Nat) : String :=
  let rest := cents % 100
  if rest < 10 then s!"{cents / 100},0{rest} €" else s!"{cents / 100},{rest} €"

-- Las dos palabras de una línea como «café 2», si son exactamente dos.
def splitLine (line : String) : Option (String × String) :=
  match (line.trimAscii.toString.splitOn " ").filter (· != "") with
  | [product, quantityText] => some (product, quantityText)
  | _ => none

-- Lo que llevamos de pedido: el importe y el número de líneas fallidas.
structure Summary where
  total : Nat
  failures : Nat

def Summary.add (summary : Summary) : Option Nat → Summary
  | some cost => { summary with total := summary.total + cost }
  | none => { summary with failures := summary.failures + 1 }
```

`String.splitOn` trocea una cadena por un separador. Dos espacios seguidos dejan un trozo vacío entre ellos, y el `filter` los descarta. (En una cadena, `\n` es el salto de línea.)

```lean
#eval euros 520                    -- "5,20 €"
#eval "  café 2\n".trimAscii.toString    -- "café 2"
#eval "café  2".splitOn " "        -- ["café", "", "2"]
#eval splitLine "  café 2\n"       -- some ("café", "2")
#eval splitLine "café"             -- none
```

`Summary` es el estado del programa, y `Summary.add`, la función pura que lo actualiza con el resultado de una línea: el importe, o `none` si la línea falló.

Ahora `Main.lean`, entero:

```lean
import Pedidos

-- Atiende una línea: escribe su importe o su error, y devuelve el importe si lo hay.
def processLine (line : String) : IO (Option Nat) := do
  match splitLine line with
  | none =>
    IO.eprintln s!"error: no entiendo «{line.trimAscii.toString}»"
    return none
  | some (product, quantityText) =>
    match lineCost product quantityText with
    | .ok cost =>
      IO.println s!"{quantityText} × {product}: {euros cost}"
      return some cost
    | .error e =>
      IO.eprintln s!"error: {e}"
      return none

-- Lee líneas de la entrada estándar hasta que se acaba.
partial def readOrder (stdin : IO.FS.Stream) (summary : Summary) : IO Summary := do
  let line ← stdin.getLine
  if line.isEmpty then
    return summary
  else
    let result ← processLine line
    readOrder stdin (summary.add result)

def main (args : List String) : IO UInt32 := do
  let mut summary : Summary := { total := 0, failures := 0 }
  if args.isEmpty then
    summary ← readOrder (← IO.getStdin) summary
  else
    for arg in args do
      summary := summary.add (← processLine arg)
  IO.println s!"Total: {euros summary.total}"
  return if summary.failures == 0 then 0 else 1
```

Son tres acciones, y en ellas está todo el capítulo.

`processLine` atiende una línea de texto. Combina un `Option` (¿tiene la línea dos palabras?) y un `Except` (¿se puede servir?) con dos `match`, escribe el importe en la salida estándar o el error en la de errores, y produce un `Option Nat` para quien lleve la cuenta.

`readOrder` lee de la entrada estándar hasta que se acaba. No es un `for`, porque no hay una colección que recorrer: nadie sabe cuántas líneas vendrán. Es una función recursiva, y su recursión no es estructural ni tiene una medida que decrezca, porque la entrada podría no acabarse nunca. Por eso lleva `partial`, la vía de escape de la sección 9.5. Es su uso más legítimo: un programa que conversa con el exterior no tiene por qué terminar, y aquí no perdemos nada, porque sobre las acciones de `IO` no íbamos a demostrar nada. `String.isEmpty` reconoce la cadena vacía con que `getLine` anuncia el final. Una línea en blanco no lo es: contiene su salto de línea.

`main` elige. Sin argumentos, lee el pedido de la entrada estándar; con ellos, cada argumento es una línea. La anotación `: Summary` de la primera línea dice a Lean de qué estructura son las llaves, y la forma `summary ← acción` reasigna una variable `mut` con el resultado de una acción.

### Construir y ejecutar

Desde la carpeta del proyecto:

```bash
lake build
```

```text
info: Pedidos: no previous manifest, creating one from scratch
info: toolchain not updated; already up-to-date
✔ [2/11] Built Pedidos.Basic (308ms)
✔ [4/11] Built Pedidos (196ms)
✔ [6/11] Built Pedidos.Basic:c.o (205ms)
✔ [7/11] Built Pedidos:c.o (58ms)
✔ [8/11] Built Main (255ms)
✔ [10/11] Built Main:c.o (142ms)
✔ [11/11] Built pedidos:exe (207ms)
Build completed successfully (11 jobs).
```

Los argumentos del programa se escriben detrás de su nombre. Las comillas hacen que la terminal entregue `café 2` como un solo argumento:

```bash
lake exe pedidos "café 2" "tostada 1"
```

```text
2 × café: 3,00 €
1 × tostada: 2,20 €
Total: 5,20 €
```

Con líneas que fallan, y preguntando después a la terminal por el código de salida (en PowerShell, `echo $LASTEXITCODE`):

```bash
lake exe pedidos "café 2" "paella 1" "tostada 9"
echo $?
```

```text
2 × café: 3,00 €
error: no tenemos «paella»
error: de «tostada» solo quedan 3
Total: 3,00 €
1
```

Sin argumentos, el programa lee de la entrada estándar. Si lo lanzas tal cual, espera a que escribas: responde a cada línea en cuanto pulsas Intro, y termina cuando señalas el final de la entrada con Ctrl+D (en Windows, Ctrl+Z e Intro). También se le puede dar un archivo. Con un `pedido.txt` de tres líneas, `café 2`, `tostada tres` y `tostada 3`:

```bash
lake exe pedidos < pedido.txt
```

```text
2 × café: 3,00 €
error: «tres» no es una cantidad
3 × tostada: 6,60 €
Total: 9,60 €
```

Los errores van por otro canal, y se nota al redirigirlo. Con `lake exe pedidos < pedido.txt 2> errores.txt`, la pantalla muestra las tres líneas buenas, y `errores.txt` se queda con la otra.

### Qué se compila

El capítulo 6 señaló los pasos `:c.o` de la construcción. Ahora se puede decir qué son. Lean traduce cada módulo al lenguaje C, y el compilador de C que trae la toolchain lo convierte en código nativo:

```bash
ls .lake/build/ir/*.c .lake/build/ir/Pedidos/*.c
```

```text
.lake/build/ir/Main.c
.lake/build/ir/Pedidos.c
.lake/build/ir/Pedidos/Basic.c
```

El resultado, `.lake/build/bin/pedidos`, es un ejecutable como el de cualquier programa en C. No necesita a Lean para funcionar: se puede copiar a otra máquina con el mismo sistema y lanzarlo allí.

Ese C contiene menos de lo que hemos escrito. Los tipos han desaparecido: sirvieron para comprobar el programa, y al ejecutar ya no hacen falta. Las instancias son valores corrientes que se pasan como argumentos, como contó el capítulo 11. Y hay una tercera cosa que no se compila, que en este programa no aparece y que será central en el resto del libro: las *pruebas*. La justificación de que una recursión termina (sección 9.4) y la demostración de que un índice está dentro de un array (sección 10.5) se comprueban al compilar y se borran. No cuestan nada al ejecutar. A partir de la Parte III escribiremos muchas, y todas correrán la misma suerte; el capítulo 15 explicará por qué Lean puede permitírselo.

## 12.9 Analogía parcial con `async`/`await`

Si has escrito código asíncrono en TypeScript o en Python, la notación `do` te habrá resultado familiar. Esta es la línea de pedido en TypeScript, suponiendo que el precio y las existencias se piden a un servidor:

```typescript
async function lineCost(product: string, quantity: number): Promise<number> {
  const price = await fetchPrice(product);
  const available = await fetchStock(product);
  if (quantity > available) {
    throw new Error(`de «${product}» solo quedan ${available}`);
  }
  return price * quantity;
}
```

El parecido es grande. `Promise<number>` hace el papel de `IO Nat`: no es un número, sino algo que lo producirá. `await` hace el de `←`: dentro de una función `async`, saca el valor de la promesa y lo que sigue espera. El `return` envuelve el resultado, como `pure`. Y, como `do`, es azúcar sobre un `bind`, que aquí se llama `then`:

```typescript
function lineCostThen(product: string, quantity: number): Promise<number> {
  return fetchPrice(product).then((price) =>
    fetchStock(product).then((available) => {
      if (quantity > available) {
        throw new Error(`de «${product}» solo quedan ${available}`);
      }
      return price * quantity;
    }),
  );
}
```

Es `lineCostBind`, con `.then((price) =>` donde poníamos `>>= fun price =>`. Hasta el contagio es el mismo: quien llama a una función `async` y quiere su resultado tiene que ser `async`.

Es una analogía, y se rompe en cuatro puntos.

**Una promesa ya está en marcha.** Crear una promesa es empezar a ejecutarla, y su resultado se guarda:

```typescript
function announce(text: string): Promise<void> {
  return new Promise((resolve) => {
    console.log(text);
    resolve();
  });
}

async function twice(): Promise<void> {
  const action = announce("eco");
  console.log("ya se ha escrito");
  await action;
  await action;
}
```

`twice` escribe `eco` una sola vez, y antes que `ya se ha escrito`: el efecto ocurrió al llamar a `announce`, y los dos `await` solo esperan a algo que ya pasó. Compáralo con `twiceIO greet`, que saludaba dos veces. Una promesa es un cálculo en curso; una acción de Lean es una receta, que no hace nada hasta que se ejecuta y hace lo mismo cada vez. Las corrutinas de Python se parecen algo más a una acción, porque no arrancan hasta el `await`, pero son de un solo uso:

```python
async def announce(text: str) -> None:
    print(text)


async def twice() -> None:
    action = announce("eco")
    print("todavía nada")
    await action
    try:
        await action
    except RuntimeError as error:
        print(f"RuntimeError: {error}")
```

Ejecutado con `asyncio.run(twice())`, escribe `todavía nada`, después `eco`, y el segundo `await` falla: `RuntimeError: cannot reuse already awaited coroutine`.

**`await` solo sabe de promesas.** `async`/`await` es sintaxis hecha a medida para una mónada. La notación `do` vale para cualquiera: `Option`, `Except ε`, `IO`, `Id`, y las que definas tú. Una función como `mapAll`, genérica en la mónada, no se puede escribir con `async`.

**`async` marca la espera, no el efecto.** En TypeScript y en Python, una función que no es `async` puede escribir en la pantalla, modificar una variable global o lanzar una excepción. `async` solo dice «esta función puede ceder el turno mientras espera». En Lean, `IO` marca *todos* los efectos, y la ausencia de `IO` es una garantía de pureza.

**Las promesas no se anidan.** `Promise<Promise<number>>` no existe en la práctica: `then` y `await` lo aplastan a `Promise<number>`. `IO (IO Nat)` es un tipo perfectamente normal, el de una acción que produce otra acción, y `Option (Option Nat)` tenía su utilidad en la sección 10.2.

## 12.10 Lectura lógica: lo que un efecto no demuestra

El hilo del libro pide una lectura lógica de cada construcción. En este capítulo es breve, y parte de ella es negativa.

`Except ε α` es `ε ⊕ α`, y el capítulo 10 leyó la suma como una disyunción: «o bien $E$, o bien $A$». El tipo de `bind`, con esa lectura, es $(E \lor A) \to (A \to E \lor B) \to (E \lor B)$, que es una ley lógica válida, y la definición de `bind` es su demostración por casos: si tenemos $E$, lo devolvemos; si tenemos $A$, aplicamos la hipótesis. `Option α` es «$A$ o nada», es decir $A \lor \top$, que es cierta siempre: por eso `none` habita `Option α` para cualquier `α`, y por eso de un `Option α` no se puede sacar un `α`, como vio la sección 10.7. Leída como lógica, una función que devuelve `Option` o `Except` promete poco. Es su lectura como programa la que importa.

> **Intuición (una acción no es una prueba).** Con `IO` la lectura lógica se acaba. Tener un valor de tipo `IO α` no dice que `α` esté habitado: la acción `throw (IO.userError "…")` tiene tipo `IO α` para *cualquier* `α`, también para el `Impossible` del capítulo 8, y lo mismo una acción `partial` que no termina nunca. Una acción puede fallar o no acabar, justo las dos cosas que una prueba no puede hacer. `IO` es la parte de Lean que se comporta como Python: útil para hablar con el mundo, e inservible como lógica. Esto es una observación sobre los tipos, no un teorema del libro.

Y sin embargo, es `IO` lo que mantiene limpio todo lo demás. Como los efectos están encerrados en un tipo del que no se sale, cualquier función cuyo tipo no mencione `IO` sigue siendo pura y, si no lleva `partial`, total, y para ella siguen valiendo el razonamiento ecuacional del capítulo 7 y la correspondencia de la Parte I. Cuando en el capítulo 24 demostremos propiedades de un programa, serán propiedades de su parte pura. En `pedidos` esa parte es `lineCost`; `main` se queda fuera, y está escrita para que quede fuera lo menos posible.

## Ejercicios

Las plantillas están en `codigo/Cap12_Ejercicios.lean` y las soluciones, en [F-soluciones-12.md](F-soluciones-12.md) y en `codigo/Cap12_Soluciones.lean`. Cada `sorry` es un hueco, y las órdenes `#eval` de comprobación van comentadas hasta que lo rellenes. Para ver los resultados, ejecuta `lake lean Cap12_Ejercicios.lean` desde la carpeta `codigo`. El ejercicio 12.8 es un programa, y se hace en el proyecto `Pedidos`.

**Ejercicio 12.1 (★).** Predice la respuesta de Lean a cada una de estas diez órdenes, y compruébalo.

```lean
#eval some 3 >>= fun x => some (x + 1)
#eval (none : Option Nat) >>= fun x => some (x + 1)
#eval some 3 >>= fun _ => (none : Option Nat)
#eval (· * 2) <$> [1, 2, 3]
#eval (· * 2) <$> some 4
#eval String.length <$> (Except.error 7 : Except Nat String)
#eval (pure 5 : Except String Nat)
#eval ["1", "2"].mapM String.toNat?
#eval ["1", "x"].mapM String.toNat?

#eval (do
  let x ← some 1
  let y ← none
  return x + y : Option Nat)
```

**Ejercicio 12.2 (★).** De la escalera a `do`, y vuelta. Reescribe `addTexts` dos veces: con `>>=`, y con `do`. Después traduce `sumOfThree` a `>>=`, `fun` y `pure`, aplicando la tabla de la sección 12.5.

```lean
def addTexts (a b : String) : Option Nat :=
  match a.toNat? with
  | none => none
  | some x =>
    match b.toNat? with
    | none => none
    | some y => some (x + y)

-- Con `>>=` y `fun`, sin `match` ni `do`.
def addTextsBind (a b : String) : Option Nat := sorry

-- Con `do`.
def addTextsDo (a b : String) : Option Nat := sorry

def sumOfThree (l : List Nat) : Option Nat := do
  let a ← l[0]?
  let b ← l[1]?
  let c ← l[2]?
  return a + b + c

-- La traducción de `sumOfThree`, con `>>=`, `fun` y `pure`.
def sumOfThreeBind (l : List Nat) : Option Nat := sorry

-- #eval addTextsBind "20" "22"         -- some 42
-- #eval addTextsBind "20" "veintidós"  -- none
-- #eval addTextsDo "20" "22"           -- some 42
-- #eval addTextsDo "" "22"             -- none
-- #eval sumOfThreeBind [1, 2, 3, 4]    -- some 6
-- #eval sumOfThreeBind [1, 2]          -- none
```

**Ejercicio 12.3 (★★).** Una hora escrita como `07:45`. Hay tres maneras de que el texto esté mal: que no tenga la forma de dos trozos separados por dos puntos, que un trozo no sea un número, o que el número no valga como hora (de 0 a 23) o como minuto (de 0 a 59). Usa `String.splitOn` con el separador `":"`.

```lean
inductive TimeError where
  | badFormat (text : String)
  | badNumber (text : String)
  | outOfRange (field : String) (value : Nat)
deriving Repr

-- Un número menor que `limit`, leído de `text`; `field` es "hora" o "minuto".
def parseField (field text : String) (limit : Nat) : Except TimeError Nat := sorry

-- De "07:45", el par (7, 45).
def parseTime (text : String) : Except TimeError (Nat × Nat) := sorry

-- Los minutos que van de una hora a otra del mismo día.
def minutesBetween (start finish : String) : Except TimeError Nat := sorry

-- #eval parseTime "07:45"                 -- Except.ok (7, 45)
-- #eval parseTime "7h45"                  -- Except.error (TimeError.badFormat "7h45")
-- #eval parseTime "07:xx"                 -- Except.error (TimeError.badNumber "xx")
-- #eval parseTime "25:00"                 -- Except.error (TimeError.outOfRange "hora" 25)
-- #eval parseTime "12:60"                 -- Except.error (TimeError.outOfRange "minuto" 60)
-- #eval minutesBetween "07:45" "09:15"    -- Except.ok 90
-- #eval minutesBetween "07:45" "9.15"     -- Except.error (TimeError.badFormat "9.15")
```

Después declara una instancia de `ToString TimeError` con mensajes para una persona. ¿Qué responde `minutesBetween "09:15" "07:45"`, y por qué? ¿Cómo lo convertirías en un cuarto error?

**Ejercicio 12.4 (★★).** Dos instancias propias. La primera da a `Tree` el operador `<$>`. La segunda es una mónada que no trata de fallos: un `Logged α` es un valor acompañado de una lista de anotaciones, y encadenar dos pasos junta sus anotaciones, las del primero delante.

```lean
inductive Tree (α : Type) where
  | leaf
  | node (left : Tree α) (value : α) (right : Tree α)
deriving Repr

def wordTree : Tree String := .node (.node .leaf "a" .leaf) "b" .leaf

def Tree.map {α β : Type} (f : α → β) : Tree α → Tree β := sorry

instance : Functor Tree := sorry

-- #eval String.length <$> wordTree
-- -- Tree.node (Tree.node (Tree.leaf) 1 (Tree.leaf)) 1 (Tree.leaf)

structure Logged (α : Type) where
  log : List String
  value : α
deriving Repr

instance : Monad Logged := sorry

def note (message : String) : Logged Unit := { log := [message], value := () }

def halve (n : Nat) : Logged Nat := do
  note s!"mitad de {n}"
  return n / 2

def quarterPlusHalf (n : Nat) : Logged Nat := do
  let a ← halve n
  let b ← halve a
  return a + b

-- #eval quarterPlusHalf 20
-- -- { log := ["mitad de 20", "mitad de 10"], value := 15 }
-- #eval (· + 1) <$> halve 10
-- -- { log := ["mitad de 10"], value := 6 }
```

En la instancia de `Monad` basta con dar `pure` y `bind`. No has declarado `Functor Logged`: ¿de dónde sale el `<$>` de la última orden?

**Ejercicio 12.5 (★★).** Bucles. Escribe las dos funciones con `Id.run do`, `let mut` y `for`. En `digitsToNat` no uses `String.toNat?`: recorre `s.toList` y abandona con `return none` en cuanto un carácter no sea una cifra. El valor de la cifra `c` es `c.toNat - '0'.toNat`.

```lean
-- El número escrito en `s`, si `s` no está vacía y todos sus caracteres son cifras.
def digitsToNat (s : String) : Option Nat := sorry

-- Las sumas parciales: de #[1, 2, 3, 4] se obtiene #[1, 3, 6, 10].
def runningTotals (a : Array Nat) : Array Nat := sorry

-- #eval digitsToNat "2026"            -- some 2026
-- #eval digitsToNat "20x6"            -- none
-- #eval digitsToNat ""                -- none
-- #eval digitsToNat "1_000"           -- none
-- #eval runningTotals #[1, 2, 3, 4]   -- #[1, 3, 6, 10]
-- #eval runningTotals #[]             -- #[]
```

Compara `runningTotals` con tu solución del ejercicio 10.6, que usaba un `foldl` con un par como acumulador. ¿Qué relación hay entre aquel par y las dos variables `mut`?

**Ejercicio 12.6 (★★).** Una función genérica en la mónada. Escríbela con `do`, `let mut` y `for`: los bucles funcionan en cualquier mónada.

```lean
-- La suma de los números que `f` produce para cada elemento, en cualquier mónada.
def sumAll {m : Type → Type} [Monad m] {α : Type} (f : α → m Nat) (l : List α) : m Nat := sorry

def announceLength (s : String) : IO Nat := do
  IO.println s
  return s.length

-- #eval sumAll String.toNat? ["1", "2", "3"]    -- some 6
-- #eval sumAll String.toNat? ["1", "dos"]       -- none
-- #eval sumAll announceLength ["sol", "luna"]
-- -- sol
-- -- luna
-- -- 7
-- #eval Id.run (sumAll (fun (n : Nat) => pure (n * n)) [1, 2, 3])    -- 14
```

Explica con tus palabras qué hace el mismo bucle en cada una de las cuatro llamadas: qué significa «pasar a la vuelta siguiente» en `Option`, en `IO` y en `Id`.

**Ejercicio 12.7 (★★).** Acciones. Primero predice, sin ejecutarlo, qué escribe este bloque y en qué orden. Después compruébalo.

```lean
def step (n : Nat) : IO Nat := do
  IO.println s!"paso {n}"
  return n + 1

#eval do
  let a := step 1
  let b ← step 10
  let c ← a
  let d ← a
  IO.println s!"{b} {c} {d}"
```

Después escribe dos acciones. `countdown` es recursiva estructural; `printTable` usa un `for`.

```lean
-- Escribe n, n-1, …, 1, cada uno en una línea, y después «¡Despegue!».
def countdown : Nat → IO Unit := sorry

-- Escribe la tabla de multiplicar de `n`, del 1 al 10.
def printTable (n : Nat) : IO Unit := sorry

-- #eval countdown 3
-- -- 3
-- -- 2
-- -- 1
-- -- ¡Despegue!
-- #eval printTable 7
-- -- 7 × 1 = 7
-- -- 7 × 2 = 14
-- -- … (diez líneas)
-- -- 7 × 10 = 70
```

**Ejercicio 12.8 (★★★).** Un segundo programa en el proyecto `Pedidos`. Se llama `sumar`, lee la entrada estándar hasta que se acaba y suma los enteros que encuentra, uno por línea; pueden ser negativos (usa `String.toInt?`). Las líneas en blanco se ignoran. Por cada línea que no sea un entero escribe en la salida de errores un mensaje con su número de línea. Al final escribe la suma, y termina con el código de salida 0 si todas las líneas eran buenas y 1 si no. Con un archivo `numeros.txt` de cinco líneas, `10`, `diez`, una en blanco, `2.5` y `-7`:

```bash
lake exe sumar < numeros.txt
echo $?
```

```text
línea 2: «diez» no es un número
línea 4: «2.5» no es un número
Suma: 3
1
```

Para añadir un ejecutable a un proyecto, crea su archivo en la raíz, `Sumar.lean`, con su propio `main`, y declara el ejecutable al final de `lakefile.toml`:

```toml
[[lean_exe]]
name = "sumar"
root = "Sumar"
```

Organízalo como `pedidos`: una función pura que lea un número de un texto y devuelva un `Except String Int`, una acción recursiva `partial` que lleve la cuenta, y un `main` de tipo `IO UInt32`. ¿Qué parte de tu programa podrías probar con `#eval`? ¿Y cuál no?

## Resumen

- Encadenar con `match` pasos que pueden fallar produce una escalera que repite `| none => none`. La repetición se extrae en una función, `bind`, con el operador `>>=`: «da este paso y, si hay resultado, sigue con esta función».
- `Except ε α` es un resultado, `.ok x`, o un error con información, `.error e`. Conviene un tipo propio para los errores. A diferencia de una excepción, el fallo está en el tipo y es un valor corriente.
- `Functor` y `Monad` son clases cuyo parámetro es un constructor de tipos, `Type → Type`, como `Option` o `Except ε`. `Functor` pide `map` (`<$>`); `Monad` pide `pure` y `bind`. Una función con `[Monad m]` sirve para todas las mónadas.
- La notación `do` es azúcar para `>>=`: `let x ← paso` seguido del resto es `paso >>= fun x => resto`. El `bind` lo decide el tipo. `let x := …` no da ningún paso.
- `let mut`, `:=` y `for` también son azúcar: el bucle es una recursión con acumulador, y la función sigue siendo pura. `Id.run do` permite usarlos en código sin efectos.
- Un valor de tipo `IO α` es una acción: describe algo que, al ejecutarse, puede tener efectos y produce un `α`. Las acciones son valores, y solo se ejecutan desde otra acción; en último término, desde `main`. No hay función `IO α → α` (fuera del código `unsafe`), y por eso un tipo sin `IO` garantiza una función pura, salvo las ayudas para depurar.
- Un programa es una acción `main`, de tipo `IO Unit`, `IO UInt32` o `List String → IO UInt32`. La entrada se lee con `IO.getStdin` y `getLine`, en una función recursiva con `partial`. Conviene una capa fina de `IO` sobre una biblioteca pura.
- `lake build` traduce cada módulo a C y lo compila a código nativo. Los tipos y las pruebas no llegan al ejecutable.
- `async`/`await` se parece a `do`, con `then` como `bind`, pero una promesa ya está ejecutándose, `await` solo sirve para promesas y `async` no marca los efectos.
- `Except ε α` se lee como una disyunción. Una acción `IO` no demuestra nada: puede fallar o no terminar. La pureza de lo que no es `IO` es lo que permitirá demostrar.

## Conceptos introducidos

- `List.lookup` (motivación)
- La escalera de `match`; `andThen`; `Option.bind`; el operador `>>=` (secciones 12.1 y 12.2)
- `Except ε α`, `.ok`, `.error`; `Except.bind`; tipo propio de errores (`OrderError`) con `ToString`; comparación con las excepciones y con `Result` en TypeScript (sección 12.3)
- Constructor de tipos (type constructor); clase con parámetro `Type → Type`; `Functor`, `Functor.map`, `<$>` (sección 12.4)
- Mónada (monad), `Monad`, `pure`, `bind`; `Except ε` como aplicación parcial; función genérica en la mónada (`mapAll`), `List.mapM`; las leyes y `LawfulMonad`, solo nombradas (sección 12.4)
- Notación `do`; `let x ← e`, `(← e)`, `return`; traducción a `>>=`; azúcar sintáctico (sección 12.5)
- `throw` y `try … catch` en `Except` (sección 12.5)
- `let mut`, reasignación `x := e` y `x ← e`, `for … in … do`; `if` sin `else`; `return` anticipado; `break`, `continue` y `while`, solo nombrados (sección 12.6)
- `Id`, `Id.run` (sección 12.6)
- `String.toList`, `String.ofList` (sección 12.6); `String.trimAscii` con `toString`, `String.splitOn`, `String.isEmpty` (secciones 12.7 y 12.8)
- Efecto (side effect); `IO α`, acción (action); `IO.println`, `IO.print`, `IO.eprintln`; salida estándar y salida de errores (sección 12.7)
- `IO.Error`, `IO.userError`, `throw` y `try … catch` en `IO` (sección 12.7)
- `IO.getStdin`, `IO.FS.Stream`, `getLine`; entrada estándar; `lean --run` (sección 12.7)
- `main` completo: `IO Unit`, `IO UInt32`, `List String → IO UInt32`; `UInt32`; código de salida; argumentos de la línea de órdenes (sección 12.8)
- Programa `pedidos`: `lineCost`, `euros`, `splitLine`, `Summary`, `processLine`, `readOrder`; `partial` para bucles de entrada (sección 12.8)
- Compilación a C y a código nativo; borrado de tipos y de pruebas, versión mínima (sección 12.8)
- Analogía parcial entre `do` y `async`/`await` (sección 12.9)
- Lectura lógica: `Except` como disyunción; una acción `IO` no es una prueba, como intuición (sección 12.10)
