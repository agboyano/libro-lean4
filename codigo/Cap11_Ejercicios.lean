-- Capítulo 11 — Ejercicios
-- Cada `sorry` es un hueco que debes sustituir por una expresión. Mientras
-- queden huecos, `lake build` y `lake lean Cap11_Ejercicios.lean` muestran el aviso
--   warning: declaration uses `sorry`
-- por cada declaración incompleta. Las órdenes `#eval` de comprobación están
-- comentadas porque Lean se niega a evaluar una definición con `sorry`:
-- quita los guiones cuando hayas rellenado el hueco.
-- En una instancia puedes sustituir `:= sorry` por `where` y los campos.
-- El archivo repite los tipos, las clases y las funciones del capítulo que los ejercicios necesitan.

class Monoid (α : Type) where
  empty : α
  combine : α → α → α

instance : Monoid Nat where
  empty := 0
  combine := (· + ·)

instance : Monoid String where
  empty := ""
  combine := (· ++ ·)

instance {α β : Type} [Monoid α] [Monoid β] : Monoid (α × β) where
  empty := (Monoid.empty, Monoid.empty)
  combine a b := (Monoid.combine a.1 b.1, Monoid.combine a.2 b.2)

def combineAll {α : Type} [Monoid α] : List α → α
  | [] => Monoid.empty
  | x :: xs => Monoid.combine x (combineAll xs)

def insertOrd {α : Type} [Ord α] (x : α) : List α → List α
  | [] => [x]
  | y :: ys => if (compare x y).isLE then x :: y :: ys else y :: insertOrd x ys

def sortOrd {α : Type} [Ord α] : List α → List α
  | [] => []
  | x :: xs => insertOrd x (sortOrd xs)

inductive MyList (α : Type) where
  | nil
  | cons (head : α) (tail : MyList α)
deriving Repr

inductive Tree (α : Type) where
  | leaf
  | node (left : Tree α) (value : α) (right : Tree α)
deriving Repr

inductive Impossible where

def wordTree : Tree String := .node (.node .leaf "a" .leaf) "b" .leaf

-- Ejercicio 11.1
-- Predice la respuesta antes de quitar los guiones.

-- #eval (default : Nat × String × Bool)
-- #eval toString [some 1, none]
-- #eval compare (3 : Int) (-3)
-- #eval [(1, "a")] == [(1, "a")]
-- #eval (Monoid.empty : Nat × String)
-- #eval combineAll [(1, "a"), (2, "b")]
-- #synth BEq (List (Nat × String))
-- #synth Monoid (Nat × String)

-- Estas tres fallan: ¿qué clase y qué tipo nombrará el mensaje?

-- #eval (fun (n : Nat) => n + 1) == (fun (n : Nat) => n + 1)
-- #eval combineAll [1.5, 2.5]
-- #eval (7 : String)

-- Ejercicio 11.2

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

-- Ejercicio 11.3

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

-- Ejercicio 11.4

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

-- Ejercicio 11.5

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

-- Ejercicio 11.6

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

-- Ejercicio 11.7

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

-- Ejercicio 11.8

class Witness (α : Type) where
  witness : α

instance : Witness Nat where
  witness := 0

-- Declara aquí las instancias de (a)–(g) que se puedan escribir.
