-- Capítulo 11 — Clases de tipos
-- Comprobar con:  lake build   (desde la carpeta codigo/)
--            o:   lake lean Cap11.lean   (para ver la salida de #eval y #check)
-- Requiere la toolchain leanprover/lean4:v4.36.0 (archivo lean-toolchain).
--
-- Los bloques que fallan a propósito van comentados, tras la marca
-- ERROR ESPERADO y el mensaje real del compilador.
--
-- El archivo no importa `Cap10`: repite `containsBy`, `primes`, `words`,
-- `MyList` y `Tree`. La ordenación de este capítulo se llama `insertOrd` y
-- `sortOrd`; `Sorting.insert` y `Sorting.insertionSort` siguen en `Cap10.lean`.

-- --- Motivación: la igualdad de siempre ---

def primes : List Nat := [2, 3, 5, 7]
def words : List String := ["sol", "luna", "mar"]

def containsBy {α : Type} (eq : α → α → Bool) (x : α) : List α → Bool
  | [] => false
  | y :: ys => eq x y || containsBy eq x ys

#eval containsBy (· == ·) 5 primes       -- true
#eval containsBy (· == ·) "mar" words    -- true
#eval primes.contains 5                  -- true
#eval words.contains "mar"               -- true

#eval 2 == 3                      -- false
#eval "sol" == "sol"              -- true
#eval [1, 2] == [1, 2]            -- true
#eval (1, "a") == (1, "b")        -- false

structure Money where
  cents : Nat

def coffee : Money := { cents := 150 }
def toast : Money := { cents := 220 }

-- ERROR ESPERADO (Lean 4.36.0):
--   Pruebas.lean:7:6: error(lean.synthInstanceFailed): failed to synthesize instance of type class
--     BEq Money
--
--   Hint: Adding the command `deriving instance BEq for Money` may allow Lean to derive the missing instance.
--
-- #eval coffee == toast

-- ERROR ESPERADO (Lean 4.36.0):
--   Pruebas.lean:7:6: error(lean.synthInstanceFailed): failed to synthesize instance of type class
--     HAdd Money Money ?m.4
--
-- #eval coffee + toast

-- ERROR ESPERADO (Lean 4.36.0):
--   Pruebas.lean:7:6: error(lean.synthInstanceFailed): failed to synthesize instance of type class
--     ToString Money
--
-- #eval toString coffee

-- --- 11.1 Sobrecarga sin clases: el problema ---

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

-- --- 11.2 `class` e `instance` ---

class Monoid (α : Type) where
  empty : α
  combine : α → α → α

instance : Monoid Nat where
  empty := 0
  combine := (· + ·)

instance : Monoid String where
  empty := ""
  combine := (· ++ ·)

#eval Monoid.combine 2 3              -- 5
#eval Monoid.combine "sol" "luna"     -- "solluna"
#eval (Monoid.empty : Nat)            -- 0
#eval (Monoid.empty : String)         -- ""

#print Monoid
-- class Monoid (α : Type) : Type
-- number of parameters: 1
-- fields:
--   Monoid.empty : α
--   Monoid.combine : α → α → α
-- constructor:
--   Monoid.mk {α : Type} (empty : α) (combine : α → α → α) : Monoid α

#check @MonoidOps.combine
-- @MonoidOps.combine : {α : Type} → MonoidOps α → α → α → α
#check @Monoid.combine
-- @Monoid.combine : {α : Type} → [self : Monoid α] → α → α → α

#synth Monoid Nat                -- instMonoidNat
#check instMonoidNat             -- instMonoidNat : Monoid Nat
#eval instMonoidNat.empty        -- 0
#eval instMonoidNat.combine 2 3  -- 5

#print instMonoidNat
-- @[instance_reducible] def instMonoidNat : Monoid Nat :=
-- { empty := 0, combine := fun x1 x2 => x1 + x2 }

#eval @Monoid.combine Nat instMonoidNat 2 3                           -- 5
#eval @Monoid.combine Nat { empty := 1, combine := (· * ·) } 2 3      -- 6

-- --- 11.3 Argumentos de instancia; resolución ---

def combineAll {α : Type} [Monoid α] : List α → α
  | [] => Monoid.empty
  | x :: xs => Monoid.combine x (combineAll xs)

#eval combineAll [1, 2, 3]    -- 6
#eval combineAll words        -- "sollunamar"

#check @combineAll
-- @combineAll : {α : Type} → [Monoid α] → List α → α

-- ERROR ESPERADO (Lean 4.36.0):
--   Pruebas.lean:13:6: error(lean.synthInstanceFailed): failed to synthesize instance of type class
--     Monoid Bool
--
--   Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
--
-- #eval combineAll [true, false]

#eval (combineAll [] : String)                                        -- ""
#eval @combineAll Nat { empty := 1, combine := (· * ·) } [2, 3, 4]    -- 24

def elem {α : Type} [BEq α] (x : α) : List α → Bool
  | [] => false
  | y :: ys => x == y || elem x ys

#eval elem 5 primes                              -- true
#eval elem "mar" words                           -- true
#eval elem (2, "dos") [(1, "uno"), (2, "dos")]   -- true

-- ERROR ESPERADO (Lean 4.36.0):
--   Pruebas.lean:3:15: error(lean.synthInstanceFailed): failed to synthesize instance of type class
--     BEq α
--
--   Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
--
-- def elemNoInstance {α : Type} (x : α) : List α → Bool
--   | [] => false
--   | y :: ys => x == y || elemNoInstance x ys
-- (es `elem` sin `[BEq α]`; el capítulo lo describe en una advertencia)

-- --- 11.4 Clases de la biblioteca ---

-- `BEq`

#print BEq
-- class BEq.{u} (α : Type u) : Type u
-- number of parameters: 1
-- fields:
--   BEq.beq : α → α → Bool
-- constructor:
--   BEq.mk.{u} {α : Type u} (beq : α → α → Bool) : BEq α

instance : BEq Money where
  beq a b := a.cents == b.cents

#eval coffee == toast                  -- false
#eval coffee != toast                  -- true
#eval elem coffee [toast, coffee]      -- true
#eval [toast, coffee].contains toast   -- true

-- `Add` y los operadores

instance : Add Money where
  add a b := { cents := a.cents + b.cents }

#eval (coffee + toast).cents    -- 370

#check @instHAdd    -- @instHAdd : {α : Type u_1} → [Add α] → HAdd α α α

-- `ToString` y `Repr`

def Money.toText (m : Money) : String :=
  let euros := m.cents / 100
  let rest := m.cents % 100
  if rest < 10 then s!"{euros},0{rest} €" else s!"{euros},{rest} €"

instance : ToString Money where
  toString := Money.toText

#eval toString coffee                  -- "1,50 €"
#eval s!"Total: {coffee + toast}"      -- "Total: 3,70 €"
#eval toString [coffee, toast]         -- "[1,50 €, 2,20 €]"

#eval toString [some "sol", none]    -- "[(some sol), none]"
#eval repr [some "sol", none]        -- [some "sol", none]

#eval coffee    -- 1,50 €

deriving instance Repr for Money

#eval coffee             -- { cents := 150 }
#eval [coffee, toast]    -- [{ cents := 150 }, { cents := 220 }]

-- `Ord`

#eval compare 2 3            -- Ordering.lt
#eval compare "sol" "sol"    -- Ordering.eq
#eval compare 'b' 'a'        -- Ordering.gt
#eval (compare 2 3).isLE     -- true

instance : Ord Money where
  compare a b := compare a.cents b.cents

#eval compare coffee toast    -- Ordering.lt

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

-- ERROR ESPERADO (Lean 4.36.0):
--   Pruebas.lean:3:15: error(lean.synthInstanceFailed): failed to synthesize instance of type class
--     Decidable (x ≤ y)
--
--   Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
--
-- def insertLE {α : Type} [LE α] (x : α) : List α → List α
--   | [] => [x]
--   | y :: ys => if x ≤ y then x :: y :: ys else y :: insertLE x ys

instance : LT Money := ltOfOrd
instance : LE Money := leOfOrd

#eval coffee < toast                                 -- true
#eval if toast ≤ coffee then "tostada" else "café"   -- "café"

-- `OfNat` y los literales

#check (OfNat.ofNat 2 : Int)      -- OfNat.ofNat 2 : Int
#eval (OfNat.ofNat 2 : Float)     -- 2.000000

instance : OfNat Money 0 where
  ofNat := { cents := 0 }

#eval (0 : Money)      -- { cents := 0 }
#eval coffee + 0       -- { cents := 150 }

-- ERROR ESPERADO (Lean 4.36.0):
--   Pruebas.lean:10:7: error(lean.synthInstanceFailed): failed to synthesize instance of type class
--     OfNat Money 5
--   numerals are polymorphic in Lean, but the numeral `5` cannot be used in a context where the expected type is
--     Money
--   due to the absence of the instance above
--
--   Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
--
-- #eval (5 : Money)

#check @instOfNatNat    -- instOfNatNat : (n : Nat) → OfNat Nat n

instance : Monoid Money where
  empty := 0
  combine := (· + ·)

#eval combineAll [coffee, toast, coffee]    -- { cents := 520 }

#check 2     -- 2 : Nat
#check -3    -- -3 : Int

-- ERROR ESPERADO (Lean 4.36.0):
--   Pruebas.lean:1:8: error(lean.synthInstanceFailed): failed to synthesize instance of type class
--     Neg Nat
--
--   Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
--
-- #check (-3 : Nat)

def count : Nat := 7

#check (count : Int)    -- ↑count : Int

-- `Inhabited`

#eval (default : Nat)       -- 0
#eval (default : String)    -- ""
#eval (default : Bool)      -- false
#eval (default : List Nat)  -- []

instance : Inhabited Money where
  default := 0

def firstOf {α : Type} [Inhabited α] (a : Array α) : α := a[0]!

#eval firstOf #[toast, coffee]    -- { cents := 220 }

def firstOr {α : Type} [Inhabited α] (l : List α) : α :=
  l.head?.getD default

#eval firstOr [3, 4]                 -- 3
#eval firstOr ([] : List Nat)        -- 0
#eval firstOr ([] : List Money)      -- { cents := 0 }

-- --- 11.5 Instancias que dependen de otras ---

instance {α β : Type} [Monoid α] [Monoid β] : Monoid (α × β) where
  empty := (Monoid.empty, Monoid.empty)
  combine a b := (Monoid.combine a.1 b.1, Monoid.combine a.2 b.2)

#eval combineAll [(1, "a"), (2, "b"), (3, "c")]    -- (6, "abc")

#check @instMonoidProd
-- @instMonoidProd : {α β : Type} → [Monoid α] → [Monoid β] → Monoid (α × β)

#eval @combineAll (Nat × String)
  (@instMonoidProd Nat String instMonoidNat instMonoidString)
  [(1, "a"), (2, "b"), (3, "c")]
-- (6, "abc")

#synth Monoid (Nat × (String × Money))    -- instMonoidProd

#check @instReprList    -- @instReprList : {α : Type u_1} → [Repr α] → Repr (List α)
#check @instBEqProd
-- @instBEqProd : {α : Type u_1} → {β : Type u_2} → [BEq α] → [BEq β] → BEq (α × β)
#check @instInhabitedProd
-- @instInhabitedProd : {α : Type u_1} → {β : Type u_2} → [Inhabited α] → [Inhabited β] → Inhabited (α × β)

#eval (default : Nat × String × Bool)    -- (0, "", false)

-- Un tipo recursivo: la instancia se apoya en una función recursiva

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

-- Ejemplo trabajado: la cuenta de una cafetería

-- ERROR ESPERADO (Lean 4.36.0):
--   Pruebas.lean:9:6: error(lean.synthInstanceFailed): failed to synthesize instance of type class
--     Ord (String × Nat)
--
--   Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
--
-- #eval sortOrd ([("luis", 25), ("ana", 31)] : List (String × Nat))

instance {α β : Type} [Ord α] [Ord β] : Ord (α × β) where
  compare a b :=
    match compare a.1 b.1 with
    | .eq => compare a.2 b.2
    | other => other

#eval sortOrd [("luis", 25), ("ana", 31), ("ana", 28)]
-- [("ana", 28), ("ana", 31), ("luis", 25)]

def order : List (String × Money) :=
  [("tostada", toast), ("café", coffee), ("café", { cents := 130 })]

#eval sortOrd order
-- [("café", { cents := 130 }), ("café", { cents := 150 }), ("tostada", { cents := 220 })]

#eval combineAll (order.map (fun line => (1, line.2)))
-- (3, { cents := 500 })

#eval order.contains ("café", coffee)    -- true

def receipt (lines : List (String × Money)) : String :=
  let (n, total) := combineAll (lines.map (fun line => (1, line.2)))
  s!"{n} productos: {sortOrd lines}. Total: {total}"

#eval receipt order
-- "3 productos: [(café, 1,30 €), (café, 1,50 €), (tostada, 2,20 €)]. Total: 5,00 €"

-- --- 11.6 `deriving`, de nuevo ---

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

structure Version where
  major : Nat
  minor : Nat
deriving Repr, BEq, Ord, Inhabited

#eval compare (Version.mk 1 9) (Version.mk 2 0)    -- Ordering.lt
#eval compare (Version.mk 2 1) (Version.mk 2 0)    -- Ordering.gt
#eval (default : Version)                          -- { major := 0, minor := 0 }

inductive MyList (α : Type) where
  | nil
  | cons (head : α) (tail : MyList α)
deriving Repr, BEq

#check @instReprMyList    -- @instReprMyList : {α : Type} → [Repr α] → Repr (MyList α)
#check @instBEqMyList     -- @instBEqMyList : {α : Type} → [BEq α] → BEq (MyList α)

-- ERROR ESPERADO (Lean 4.36.0):
--   Pruebas.lean:3:9: error: No deriving handlers have been implemented for class `ToString`
--
-- structure Label where
--   text : String
-- deriving ToString

-- --- 11.7 Comparación con interfaces y protocolos ---

structure Product where
  value : Nat
deriving Repr

instance : Monoid Product where
  empty := { value := 1 }
  combine a b := { value := a.value * b.value }

#eval combineAll [2, 3, 4]                            -- 9
#eval (combineAll ([2, 3, 4].map Product.mk)).value   -- 24

-- Dos instancias para el mismo tipo: Lean usa la más reciente. No lo hagas.
-- (Es lo último del archivo, para que no afecte a nada más.)

instance : Monoid Nat where
  empty := 1
  combine := (· * ·)

#eval combineAll [2, 3, 4]    -- 24
