-- Capítulo 11 — Soluciones de los ejercicios
-- Comprobar con:  lake lean Cap11_Soluciones.lean   (desde la carpeta codigo/)
-- Requiere la toolchain leanprover/lean4:v4.36.0.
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

#eval (default : Nat × String × Bool)        -- (0, "", false)
#eval toString [some 1, none]                -- "[(some 1), none]"
#eval compare (3 : Int) (-3)                 -- Ordering.gt
#eval [(1, "a")] == [(1, "a")]               -- true
#eval (Monoid.empty : Nat × String)          -- (0, "")
#eval combineAll [(1, "a"), (2, "b")]        -- (3, "ab")
#synth BEq (List (Nat × String))             -- List.instBEq
#synth Monoid (Nat × String)                 -- instMonoidProd

-- ERROR ESPERADO (Lean 4.36.0):
--   error(lean.synthInstanceFailed): failed to synthesize instance of type class
--     BEq (Nat → Nat)
--
-- #eval (fun (n : Nat) => n + 1) == (fun (n : Nat) => n + 1)

-- ERROR ESPERADO (Lean 4.36.0):
--   error(lean.synthInstanceFailed): failed to synthesize instance of type class
--     Monoid Float
--
-- #eval combineAll [1.5, 2.5]

-- ERROR ESPERADO (Lean 4.36.0):
--   error(lean.synthInstanceFailed): failed to synthesize instance of type class
--     OfNat String 7
--   numerals are polymorphic in Lean, but the numeral `7` cannot be used in a context where the expected type is
--     String
--   due to the absence of the instance above
--
-- #eval (7 : String)

-- Ejercicio 11.2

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

instance : Monoid Vec2 where
  empty := 0
  combine := (· + ·)

#eval combineAll [v1, v2, v2]    -- (5, -2)

-- Ejercicio 11.3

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

-- Ejercicio 11.4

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

-- Ejercicio 11.5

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

-- Ejercicio 11.6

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

-- Ejercicio 11.7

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

-- Ejercicio 11.8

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

#eval (Witness.witness : Nat × Option String)    -- (0, none)
#eval (Witness.witness : String → Nat) "hola"    -- 0
#eval (Witness.witness : Nat → Nat) 7            -- 0
#synth Witness (Nat → Nat)                       -- instWitnessForall_1
#eval (leftWitness : Nat ⊕ String)               -- Sum.inl 0
#eval (rightWitness : String ⊕ Nat)              -- Sum.inr 0
