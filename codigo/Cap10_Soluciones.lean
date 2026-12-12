-- Capítulo 10 — Soluciones de los ejercicios
-- Comprobar con:  lake lean Cap10_Soluciones.lean   (desde la carpeta codigo/)
-- Requiere la toolchain leanprover/lean4:v4.36.0.
-- El archivo repite los tipos y las funciones del capítulo que los ejercicios necesitan.

inductive MyList (α : Type) where
  | nil
  | cons (head : α) (tail : MyList α)
deriving Repr

inductive Tree (α : Type) where
  | leaf
  | node (left : Tree α) (value : α) (right : Tree α)
deriving Repr

inductive Impossible where

def oneTwoThree : MyList Nat := .cons 1 (.cons 2 (.cons 3 .nil))

namespace Sorting

def insert (x : Nat) : List Nat → List Nat
  | [] => [x]
  | y :: ys => if x ≤ y then x :: y :: ys else y :: insert x ys

def insertionSort : List Nat → List Nat
  | [] => []
  | x :: xs => insert x (insertionSort xs)

end Sorting

-- Ejercicio 10.1

def swapArgs {α β γ : Type} (f : α → β → γ) : β → α → γ :=
  fun b a => f a b

def constant {α β : Type} : α → β → α :=
  fun a _ => a

def pairWith {α β : Type} (f : α → β) (x : α) : α × β :=
  (x, f x)

#eval swapArgs Nat.sub 3 10               -- 7
#eval swapArgs String.append "b" "a"      -- "ab"
#eval constant 5 "ignorado"               -- 5
#eval pairWith String.length "hola"       -- ("hola", 4)

#check @swapArgs
-- @swapArgs : {α β γ : Type} → (α → β → γ) → β → α → γ
#eval @constant Nat String 5 "ignorado"   -- 5

-- Ejercicio 10.2

def pred? : Nat → Option Nat
  | 0 => none
  | n + 1 => some n

def MyList.last? {α : Type} : MyList α → Option α
  | .nil => none
  | .cons head .nil => some head
  | .cons _ tail => tail.last?

def both {α β : Type} : Option α → Option β → Option (α × β)
  | some a, some b => some (a, b)
  | _, _ => none

def collatzSteps? : Nat → Nat → Option Nat
  | 0, _ => none
  | fuel + 1, n =>
    if n ≤ 1 then some 0
    else if n % 2 = 0 then (collatzSteps? fuel (n / 2)).map (· + 1)
    else (collatzSteps? fuel (3 * n + 1)).map (· + 1)

#eval pred? 5                              -- some 4
#eval pred? 0                              -- none
#eval oneTwoThree.last?                    -- some 3
#eval (MyList.nil : MyList Nat).last?      -- none
#eval both (some 1) (some "uno")           -- some (1, "uno")
#eval both (some 1) (none : Option String) -- none
#eval collatzSteps? 1000 27                -- some 111
#eval collatzSteps? 50 27                  -- none

-- Ejercicio 10.3

def takeFirst {α : Type} : Nat → List α → List α
  | 0, _ => []
  | _, [] => []
  | n + 1, x :: xs => x :: takeFirst n xs

def pairUp {α β : Type} : List α → List β → List (α × β)
  | x :: xs, y :: ys => (x, y) :: pairUp xs ys
  | _, _ => []

def lookup (key : String) : List (String × Nat) → Option Nat
  | [] => none
  | (k, v) :: rest => if k == key then some v else lookup key rest

def ages : List (String × Nat) := [("ana", 31), ("luis", 25)]

#eval takeFirst 2 ["a", "b", "c"]          -- ["a", "b"]
#eval takeFirst 5 [1, 2]                   -- [1, 2]
#eval pairUp [1, 2, 3] ["uno", "dos"]      -- [(1, "uno"), (2, "dos")]
#eval lookup "luis" ages                   -- some 25
#eval lookup "eva" ages                    -- none

-- Ejercicio 10.4

def sumOfSquares (l : List Nat) : Nat :=
  (l.map (· ^ 2)).foldl (· + ·) 0

def countWhere {α : Type} (p : α → Bool) (l : List α) : Nat :=
  l.foldl (fun acc x => if p x then acc + 1 else acc) 0

def longest (l : List String) : Option String :=
  l.foldl
    (fun best w =>
      match best with
      | none => some w
      | some b => if w.length > b.length then some w else some b)
    none

def mapWithFold {α β : Type} (f : α → β) (l : List α) : List β :=
  l.foldr (fun x acc => f x :: acc) []

#eval sumOfSquares [1, 2, 3]                       -- 14
#eval countWhere (· > 2) [1, 2, 3, 4]              -- 2
#eval longest ["sol", "estrella", "luna"]          -- some "estrella"
#eval longest []                                   -- none
#eval mapWithFold (· + 1) [1, 2, 3]                -- [2, 3, 4]

-- Con `foldl`, `mapWithFold` saldría al revés:
#eval [1, 2, 3].foldl (fun acc x => (x + 1) :: acc) []    -- [4, 3, 2]

-- Ejercicio 10.5

def Tree.map {α β : Type} (f : α → β) : Tree α → Tree β
  | .leaf => .leaf
  | .node left value right => .node (left.map f) (f value) (right.map f)

def Tree.toList {α : Type} : Tree α → List α
  | .leaf => []
  | .node left value right => left.toList ++ value :: right.toList

def Tree.insertBy {α : Type} (lt : α → α → Bool) (x : α) : Tree α → Tree α
  | .leaf => .node .leaf x .leaf
  | .node left value right =>
    if lt x value then .node (left.insertBy lt x) value right
    else .node left value (right.insertBy lt x)

def treeSortBy {α : Type} (lt : α → α → Bool) (l : List α) : List α :=
  (l.foldl (fun t x => Tree.insertBy lt x t) Tree.leaf).toList

def wordTree : Tree String := .node (.node .leaf "a" .leaf) "b" .leaf

#eval (wordTree.map String.toUpper).toList                -- ["A", "B"]
#eval wordTree.map String.length
-- Tree.node (Tree.node (Tree.leaf) 1 (Tree.leaf)) 1 (Tree.leaf)
#eval treeSortBy (· < ·) [3, 1, 4, 1, 5]                  -- [1, 1, 3, 4, 5]
#eval treeSortBy (fun a b => a.length < b.length) ["luna", "sol", "estrella"]
-- ["sol", "luna", "estrella"]

-- Ejercicio 10.6

def letters : Array String := #["a", "b", "c"]

#eval letters[1]?               -- some "b"
#eval letters[3]?               -- none
#eval letters[3]?.getD "?"      -- "?"
#eval (letters.push "d")[3]!    -- "d"
#eval letters.size              -- 3
#eval letters[0]                -- "a"

def sumAt (a : Array Nat) (indices : List Nat) : Nat :=
  indices.foldl (fun acc i => acc + a[i]?.getD 0) 0

def runningTotals (a : Array Nat) : Array Nat :=
  (a.foldl (fun (total, result) x => (total + x, result.push (total + x))) (0, #[])).2

#eval sumAt #[10, 20, 30] [0, 2]       -- 40
#eval sumAt #[10, 20, 30] [1, 7, 1]    -- 40
#eval runningTotals #[1, 2, 3, 4]      -- #[1, 3, 6, 10]
#eval runningTotals #[]                -- #[]

-- Ejercicio 10.7

def isSorted : List Nat → Bool
  | [] => true
  | [_] => true
  | x :: y :: rest => x ≤ y && isSorted (y :: rest)

def count (x : Nat) (l : List Nat) : Nat :=
  (l.filter (· == x)).length

def sortsCorrectly (sort : List Nat → List Nat) (l : List Nat) : Bool :=
  let sorted := sort l
  isSorted sorted && sorted.length == l.length && l.all (fun x => count x l == count x sorted)

#eval isSorted [1, 2, 2, 5]                                   -- true
#eval isSorted [1, 3, 2]                                      -- false
#eval count 1 [3, 1, 4, 1, 5]                                 -- 2
#eval sortsCorrectly Sorting.insertionSort [3, 1, 4, 1, 5]    -- true
#eval sortsCorrectly (fun _ => []) [3, 1, 4, 1, 5]            -- false
#eval sortsCorrectly (fun l => l) [3, 1, 4, 1, 5]             -- false
#eval sortsCorrectly (fun l => l) [1, 2, 3]                   -- true

def samples : List (List Nat) :=
  [[], [1], [2, 1], [3, 1, 2], [5, 5, 5], [9, 8, 7, 6, 5, 4, 3, 2, 1, 0]]

#eval samples.all (sortsCorrectly Sorting.insertionSort)      -- true

-- Ejercicio 10.8

namespace CurryHoward

def uncurry {α β γ : Type} (f : α → β → γ) : α × β → γ :=
  fun p => f p.1 p.2

def distribute {α β γ : Type} : α × (β ⊕ γ) → (α × β) ⊕ (α × γ)
  | (a, .inl b) => .inl (a, b)
  | (a, .inr c) => .inr (a, c)

def orElim {α β γ : Type} (f : α → γ) (g : β → γ) : α ⊕ β → γ
  | .inl a => f a
  | .inr b => g b

def fromImpossible {α : Type} : Impossible → α :=
  fun i => nomatch i

end CurryHoward

#eval CurryHoward.uncurry Nat.add (3, 4)                               -- 7
#eval CurryHoward.distribute (1, (.inr "x" : Bool ⊕ String))           -- Sum.inr (1, "x")
#eval CurryHoward.orElim String.length (· + 1) (.inl "hola" : String ⊕ Nat)    -- 4

-- (b) tiene dos implementaciones:
def toLeft {α β : Type} : α × β → α ⊕ β := fun p => .inl p.1
def toRight {α β : Type} : α × β → α ⊕ β := fun p => .inr p.2

-- (c) es `Option.map`:
def mapOption {α β : Type} (f : α → β) : Option α → Option β
  | none => none
  | some a => some (f a)

-- (e) es la primera proyección:
def first {α β : Type} : α × β → α := fun p => p.1

#eval (toLeft (1, "uno") : Nat ⊕ String)     -- Sum.inl 1
#eval (toRight (1, "uno") : Nat ⊕ String)    -- Sum.inr "uno"
#eval mapOption (· + 1) (some 3)             -- some 4
#eval first (1, "uno")                       -- 1

-- (a) no existe. ERROR ESPERADO (Lean 4.36.0):
--   Pruebas.lean:2:2: error: Missing cases:
--   (Sum.inr _)
--
-- def fromLeft {α β : Type} : α ⊕ β → α
--   | .inl a => a

-- (d) no existe. ERROR ESPERADO (Lean 4.36.0):
--   Pruebas.lean:2:2: error: Missing cases:
--   []
--
-- def anyElement {α : Type} : List α → α
--   | x :: _ => x
