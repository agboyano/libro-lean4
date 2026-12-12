# Soluciones del capítulo 11

Soluciones de los ejercicios de [Clases de tipos](11-clases-de-tipos.md). El código está en `codigo/Cap11_Soluciones.lean`, comprobado con la toolchain `leanprover/lean4:v4.36.0`. Casi todos los ejercicios admiten varias soluciones correctas; si la tuya da los mismos resultados y Lean la acepta sin avisos, es buena.

## Ejercicio 11.1

```lean
#eval (default : Nat × String × Bool)        -- (0, "", false)
#eval toString [some 1, none]                -- "[(some 1), none]"
#eval compare (3 : Int) (-3)                 -- Ordering.gt
#eval [(1, "a")] == [(1, "a")]               -- true
#eval (Monoid.empty : Nat × String)          -- (0, "")
#eval combineAll [(1, "a"), (2, "b")]        -- (3, "ab")
#synth BEq (List (Nat × String))             -- List.instBEq
#synth Monoid (Nat × String)                 -- instMonoidProd
```

En la primera, `Nat × String × Bool` es `Nat × (String × Bool)`, y la receta de los pares se aplica dos veces. En la segunda se usa `ToString`, que no pone comillas y envuelve `some 1` entre paréntesis. Las dos órdenes `#synth` muestran solo la receta más externa: la de las listas, que por dentro usa la de los pares, y la de los pares de nuestra clase.

Las tres que fallan:

- `BEq (Nat → Nat)`. No hay instancia ni debe haberla: para comparar dos funciones habría que probarlas con todos los argumentos. El remedio es cambiar la expresión, y comparar resultados en vez de funciones.
- `Monoid Float`. Aquí sí es razonable declarar la instancia, con `0` y `+`, igual que la de `Nat`.
- `OfNat String 7`, seguido de la explicación `numerals are polymorphic in Lean…`. Un número no es una cadena. El remedio es cambiar la expresión: `toString 7` o `"7"`.

## Ejercicio 11.2

```lean
structure Vec2 where
  x : Int
  y : Int

instance : Add Vec2 where
  add a b := { x := a.x + b.x, y := a.y + b.y }

instance : BEq Vec2 where
  beq a b := a.x == b.x && a.y == b.y

instance : ToString Vec2 where
  toString v := s!"({v.x}, {v.y})"

instance : OfNat Vec2 0 where
  ofNat := { x := 0, y := 0 }

instance : Inhabited Vec2 where
  default := 0

def v1 : Vec2 := { x := 3, y := -4 }
def v2 : Vec2 := { x := 1, y := 1 }

#eval toString (v1 + v2)                -- "(4, -3)"
#eval v1 + 0 == v1                      -- true
#eval v1 == v2                          -- false
#eval s!"origen: {(default : Vec2)}"    -- "origen: (0, 0)"
#eval v1 + v2                           -- (4, -3)
```

El orden importa: `Inhabited Vec2` usa el literal `0`, así que la instancia de `OfNat` tiene que estar declarada antes. En `v1 + 0`, el `0` es un `Vec2` porque `+` (con `Add`) opera entre dos valores del mismo tipo.

`#eval v1 + v2` muestra `(4, -3)`, sin comillas. `Vec2` no tiene `Repr`, así que `#eval` recurre a `ToString`, como hacía con `Money` antes de la orden `deriving instance`.

```lean
instance : Monoid Vec2 where
  empty := 0
  combine := (· + ·)

#eval combineAll [v1, v2, v2]    -- (5, -2)
```

## Ejercicio 11.3

```lean
structure MaxNat where
  value : Nat
deriving Repr

structure All where
  value : Bool
deriving Repr

instance : Monoid MaxNat where
  empty := { value := 0 }
  combine a b := { value := max a.value b.value }

instance : Monoid All where
  empty := { value := true }
  combine a b := { value := a.value && b.value }

instance {α : Type} [Monoid α] : Monoid (Option α) where
  empty := none
  combine
    | some a, some b => some (Monoid.combine a b)
    | some a, none => some a
    | none, b => b

def maximum (l : List Nat) : Nat :=
  (combineAll (l.map MaxNat.mk)).value

def allTrue (l : List Bool) : Bool :=
  (combineAll (l.map All.mk)).value

#eval maximum [3, 9, 4]                      -- 9
#eval maximum []                             -- 0
#eval allTrue [true, false]                  -- false
#eval allTrue []                             -- true
#eval combineAll [some 1, none, some 5]      -- some 6
#eval combineAll [some "a", some "b"]        -- some "ab"
#eval combineAll ([] : List (Option Nat))    -- none
```

En la instancia de `Option`, el método `combine` está escrito por ecuaciones, como una definición: es una función de dos argumentos, y admite alternativas con patrones.

Las funciones `maximum` y `allTrue` envuelven cada elemento con el constructor (`MaxNat.mk`, `All.mk`), combinan y desenvuelven. El envoltorio no cuesta nada al razonar y casi nada al ejecutar; su único papel es elegir la instancia.

`allTrue []` es `true` porque el valor para la lista vacía tiene que ser el elemento neutro de la operación: el que, combinado con cualquier otro, lo deja igual. Para `&&` es `true`; para `max` sobre los naturales, `0`. Si `empty` fuera `false`, `allTrue` devolvería `false` para todas las listas, porque ese `false` se combina al final de cada una. Que `empty` sea neutro y `combine` asociativa son las leyes de un monoide, y la clase, tal como está, no las exige.

## Ejercicio 11.4

```lean
structure Fraction where
  num : Int
  den : Nat

instance : BEq Fraction where
  beq a b := a.num * b.den == b.num * a.den

instance : Ord Fraction where
  compare a b := compare (a.num * b.den) (b.num * a.den)

instance : ToString Fraction where
  toString f := s!"{f.num}/{f.den}"

instance : Add Fraction where
  add a b := { num := a.num * b.den + b.num * a.den, den := a.den * b.den }

instance (n : Nat) : OfNat Fraction n where
  ofNat := { num := n, den := 1 }

def half : Fraction := { num := 1, den := 2 }
def twoQuarters : Fraction := { num := 2, den := 4 }
def third : Fraction := { num := 1, den := 3 }

#eval half == twoQuarters                              -- true
#eval half == third                                    -- false
#eval compare third half                               -- Ordering.lt
#eval toString (half + third)                          -- "5/6"
#eval half + 1 == { num := 3, den := 2 }               -- true
#eval toString (sortOrd [half, 1, third, 0])           -- "[0/1, 1/3, 1/2, 1/1]"
```

En `a.num * b.den`, el primer factor es un `Int` y el segundo un `Nat`: Lean inserta la coerción en el segundo. Lo mismo ocurre en `num := n`, dentro de la instancia de `OfNat`, donde `n` es el `Nat` del literal y el campo espera un `Int`. La comparación por productos cruzados da el orden correcto porque los denominadores son positivos.

Con `deriving BEq`, `half == twoQuarters` sería `false`: la igualdad estructural compara `1` con `2` y `2` con `4`. Con `deriving Ord`, el orden sería el del diccionario sobre los campos: primero el numerador y después el denominador, de modo que `1/2` iría antes que `1/3` (porque 2 es menor que 3) y antes que `2/100` (porque 1 es menor que 2). Ninguna de las dos instancias derivadas tiene que ver con el valor de la fracción. Es el caso típico en que la instancia se escribe a mano.

Lo que el tipo no impide es un denominador cero. Más adelante en el libro habrá maneras de ponerlo en el tipo: un campo adicional que sea una *prueba* de que `den` no es cero.

## Ejercicio 11.5

```lean
def countOf {α : Type} [BEq α] (x : α) : List α → Nat
  | [] => 0
  | y :: ys => (if x == y then 1 else 0) + countOf x ys

def dedup {α : Type} [BEq α] : List α → List α
  | [] => []
  | x :: xs => x :: (dedup xs).filter (· != x)

def maximum? {α : Type} [Ord α] : List α → Option α
  | [] => none
  | x :: xs =>
    match maximum? xs with
    | none => some x
    | some m => if (compare x m).isLE then some m else some x

def isSortedOrd {α : Type} [Ord α] : List α → Bool
  | x :: y :: rest => (compare x y).isLE && isSortedOrd (y :: rest)
  | _ => true
```

`countOf` y `dedup` comparan con `==` y `!=`, y piden `[BEq α]`. `maximum?` e `isSortedOrd` usan `compare`, y piden `[Ord α]`. Si olvidas un corchete, Lean lo dice con `failed to synthesize instance of type class BEq α` (o `Ord α`) en el punto del cuerpo donde se usa la operación: el nombre de la clase que falta está en el mensaje.

En `dedup`, la llamada recursiva es `dedup xs`, sobre la cola, y el filtrado se hace después; así la recursión sigue siendo estructural.

```lean
def sortsCorrectly {α : Type} [BEq α] [Ord α] (sort : List α → List α) (l : List α) : Bool :=
  let sorted := sort l
  isSortedOrd sorted && l.all (fun x => countOf x sorted == countOf x l)
    && sorted.length == l.length

#eval countOf "a" ["a", "b", "a"]                  -- 2
#eval dedup [3, 1, 3, 2, 1]                        -- [3, 1, 2]
#eval maximum? ["sol", "luna", "mar"]              -- some "sol"
#eval maximum? ([] : List Nat)                     -- none
#eval isSortedOrd [1, 2, 2, 5]                     -- true
#eval isSortedOrd ["b", "a"]                       -- false
#eval sortsCorrectly sortOrd ["luna", "sol", "estrella", "mar"]    -- true
#eval sortsCorrectly (fun l => l) [3, 1, 2]                        -- false
```

`sortsCorrectly` necesita las dos: `Ord` para comprobar el orden y `BEq` para contar apariciones. Nada obliga a que las dos instancias estén de acuerdo, es decir, a que `compare x y` sea `.eq` exactamente cuando `x == y`. Para `Fraction`, en el ejercicio anterior, lo están porque las escribimos con la misma fórmula. Es otra de las propiedades que una clase sin leyes no puede prometer.

## Ejercicio 11.6

```lean
def Tree.toText {α : Type} [ToString α] : Tree α → String
  | .leaf => "·"
  | .node left value right => s!"({left.toText} {value} {right.toText})"

instance {α : Type} [ToString α] : ToString (Tree α) where
  toString := Tree.toText

instance {α : Type} : Inhabited (Tree α) where
  default := .leaf

def MyList.compareLex {α : Type} [Ord α] : MyList α → MyList α → Ordering
  | .nil, .nil => .eq
  | .nil, .cons _ _ => .lt
  | .cons _ _, .nil => .gt
  | .cons x xs, .cons y ys =>
    match compare x y with
    | .eq => xs.compareLex ys
    | other => other

instance {α : Type} [Ord α] : Ord (MyList α) where
  compare := MyList.compareLex

#eval toString wordTree                               -- "((· a ·) b ·)"
#eval s!"{(Tree.node .leaf 1 .leaf : Tree Nat)}"      -- "(· 1 ·)"
#eval (default : Tree Nat)                            -- Tree.leaf
#eval compare (MyList.cons 1 (.cons 2 .nil)) (MyList.cons 1 (.cons 3 .nil))    -- Ordering.lt
#eval compare (MyList.cons 2 .nil) (MyList.cons 1 (.cons 3 .nil))              -- Ordering.gt
#eval compare (MyList.nil : MyList Nat) .nil                                   -- Ordering.eq
```

En `Tree.toText`, el hueco `{value}` de la interpolación usa el `[ToString α]` de la cabecera, y los otros dos son llamadas recursivas. La función auxiliar se llama `compareLex` y no `compare` para que, dentro de su cuerpo, `compare x y` siga siendo el método de `Ord`.

`Inhabited (Tree α)` no necesita `[Inhabited α]` porque el árbol vacío, `.leaf`, existe para cualquier `α`, también para uno sin habitantes: `Tree Impossible` tiene exactamente un valor. Un árbol cuyas hojas llevaran un valor sí lo necesitaría: todo valor suyo contendría al menos un `α`, y sin un habitante de `α` no habría ninguno. Es la diferencia entre `List α`, siempre habitada por `[]`, y `α × α`.

## Ejercicio 11.7

```lean
class Enumerable (α : Type) where
  values : List α

instance : Enumerable Bool where
  values := [false, true]

instance : Enumerable Unit where
  values := [()]

instance : Enumerable Impossible where
  values := []

instance {α : Type} [Enumerable α] : Enumerable (Option α) where
  values := none :: (Enumerable.values (α := α)).map some

instance {α β : Type} [Enumerable α] [Enumerable β] : Enumerable (α ⊕ β) where
  values :=
    (Enumerable.values (α := α)).map Sum.inl ++ (Enumerable.values (α := β)).map Sum.inr

def pairsWith {α β : Type} (ys : List β) : List α → List (α × β)
  | [] => []
  | x :: xs => ys.map (fun y => (x, y)) ++ pairsWith ys xs

instance {α β : Type} [Enumerable α] [Enumerable β] : Enumerable (α × β) where
  values := pairsWith Enumerable.values Enumerable.values

def cardinality (α : Type) [Enumerable α] : Nat :=
  (Enumerable.values (α := α)).length

#eval (Enumerable.values : List (Option Bool))    -- [none, some false, some true]
#eval (Enumerable.values : List (Bool × Bool))
-- [(false, false), (false, true), (true, false), (true, true)]
#eval cardinality Bool                            -- 2
#eval cardinality (Option Bool)                   -- 3
#eval cardinality (Bool × Option Bool)            -- 6
#eval cardinality (Bool ⊕ Unit)                   -- 3
#eval cardinality (Bool × Impossible)             -- 0
#eval cardinality (Option Impossible)             -- 1
```

En la instancia de los pares, los dos `Enumerable.values` no dicen de qué tipo son: Lean lo deduce de los argumentos de `pairsWith` y del resultado esperado. En las de `Option` y `⊕` tampoco sería imprescindible, pero el `(α := α)` deja a la vista de qué tipo se piden los valores. En `cardinality` sí hace falta, porque el resultado es un `Nat` y nada más determina el tipo de la lista: sin él, Lean responde `typeclass instance problem is stuck`, que significa que no puede empezar a buscar una instancia mientras no sepa de qué tipo.

El número de valores de `α × β` es el producto de los de `α` y `β`; el de `α ⊕ β`, la suma; el de `Option α`, uno más. De ahí vienen los nombres «tipo producto» y «tipo suma». `Bool × Impossible` no tiene ningún valor, porque haría falta un `Impossible` para construirlo: cero por dos. `Option Impossible` tiene uno, `none`.

`Enumerable Nat` no se puede escribir con honradez: `values` es una `List Nat`, y una lista es finita. Lean aceptaría `values := []` o cualquier otra lista, porque el tipo del método no dice que la lista deba estar completa ni carecer de repeticiones. Otra vez una ley que la clase no enuncia.

`cardinality` no puede ser un método de un protocolo de Python, por la razón de la sección 11.7: no recibe ningún valor del tipo. `cardinality Bool` se resuelve mirando el tipo `Bool`, y en Python no hay ningún objeto al que pedirle el método. Habría que pasar la clase como argumento, que es pasar la tabla a mano.

## Ejercicio 11.8

```lean
class Witness (α : Type) where
  witness : α

instance : Witness Nat where
  witness := 0

-- (a)
instance {α β : Type} [Witness α] [Witness β] : Witness (α × β) where
  witness := (Witness.witness, Witness.witness)

-- (b)
instance {α : Type} : Witness (Option α) where
  witness := none

-- (c)
instance {α : Type} : Witness (α → α) where
  witness := fun x => x

-- (d)
instance {α β : Type} [Witness β] : Witness (α → β) where
  witness := fun _ => Witness.witness

-- (e) Dos candidatas; ninguna se declara como instancia (ver la solución).
def leftWitness {α β : Type} [Witness α] : α ⊕ β := .inl Witness.witness

def rightWitness {α β : Type} [Witness β] : α ⊕ β := .inr Witness.witness

-- (g)
instance {α : Type} : Witness (Impossible → α) where
  witness := fun i => nomatch i
```

| Tipo | Requisitos | Enunciado |
|---|---|---|
| (a) `α × β` | `Witness α` y `Witness β` | de $A$ y $B$ se sigue $A \land B$ |
| (b) `Option α` | ninguno | «$A$ o nada» vale siempre |
| (c) `α → α` | ninguno | $A \to A$ |
| (d) `α → β` | `Witness β` | de $B$ se sigue $A \to B$ |
| (e) `α ⊕ β` | `Witness α`, o bien `Witness β` | de $A$ se sigue $A \lor B$; de $B$ también |
| (f) `Impossible` | no se puede | $\bot$ no tiene prueba |
| (g) `Impossible → α` | ninguno | $\bot \to A$, ex falso |

En (f) no hay nada que escribir en el campo `witness`: `Impossible` no tiene constructores. La lectura es, como en todo el capítulo, una intuición: `α` y `β` son tipos de datos, y lo que las instancias construyen son valores.

```lean
#eval (Witness.witness : Nat × Option String)    -- (0, none)
#eval (Witness.witness : String → Nat) "hola"    -- 0
#eval (Witness.witness : Nat → Nat) 7            -- 0
#synth Witness (Nat → Nat)                       -- instWitnessForall_1
#eval (leftWitness : Nat ⊕ String)               -- Sum.inl 0
#eval (rightWitness : String ⊕ Nat)              -- Sum.inr 0
```

1. La disyunción tiene dos reglas de introducción, y para demostrar $A \lor B$ hay que *elegir* una. Si las dos recetas fueran instancias, ante `Witness (Nat ⊕ String)` la resolución tendría dos caminos, y el valor por omisión de un tipo dependería de cuál probara primero: `.inl 0` o `.inr ""`. Como un valor por omisión debe ser predecible, la biblioteca no registra ninguna y deja la elección a quien escribe el programa. Para la conjunción no hay nada que elegir, y por eso su receta sí es una instancia.

2. `#synth` responde `instWitnessForall_1`, la segunda de las dos instancias sobre funciones que hemos declarado, que es (d): la función constante, que devuelve `0`. Las dos recetas encajan con `Nat → Nat`, y Lean se queda con la más reciente sin avisar. Con la (c) el resultado habría sido `7`. Es la situación de la sección 11.7: dos instancias para un mismo tipo, y un resultado que depende del orden de las declaraciones. Para respetar la coherencia habría que quedarse con una sola de las dos recetas.

3. No. La resolución solo encadena las recetas declaradas, hacia atrás y sin inventiva. Con las de arriba no encuentra instancia para `Nat ⊕ Impossible`, que está habitado por `.inl 0`, ni para `List Nat`, ni para `String`: nadie ha declarado esos hechos. Que la búsqueda fracase no significa que el tipo esté vacío, solo que hace falta otra regla o construir el valor a mano. Tampoco sabe razonar por casos ni usar una hipótesis de forma indirecta. Demostrar de verdad, con todas las reglas de la Parte I, es lo que haremos a partir del capítulo 14, y automatizar parte de ese trabajo, lo que harán las tácticas.
