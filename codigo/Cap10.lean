-- Capítulo 10 — Polimorfismo y funciones de orden superior
-- Comprobar con:  lake build   (desde la carpeta codigo/)
--            o:   lake lean Cap10.lean   (para ver la salida de #eval y #check)
-- Requiere la toolchain leanprover/lean4:v4.36.0 (archivo lean-toolchain).
--
-- Los bloques que fallan a propósito van comentados, tras la marca
-- ERROR ESPERADO y el mensaje real del compilador.
--
-- El capítulo 24 importa este archivo (`import Cap10`) para verificar
-- `Sorting.insert` y `Sorting.insertionSort` (sección 10.6).

-- --- Motivación: la misma función, escrita dos veces ---

inductive StringList where
  | nil
  | cons (head : String) (tail : StringList)
deriving Repr

def StringList.length : StringList → Nat
  | .nil => 0
  | .cons _ tail => 1 + tail.length

def StringList.shout : StringList → StringList
  | .nil => .nil
  | .cons head tail => .cons head.toUpper tail.shout

def StringList.exclaim : StringList → StringList
  | .nil => .nil
  | .cons head tail => .cons (head ++ "!") tail.exclaim

-- --- 10.1 Funciones genéricas ---

def identityOf (α : Type) (x : α) : α := x

#eval identityOf Nat 5            -- 5
#eval identityOf String "hola"    -- "hola"

#check (identityOf)        -- identityOf : (α : Type) → α → α
#check (identityOf Nat)    -- identityOf Nat : Nat → Nat

def identity {α : Type} (x : α) : α := x

#eval identity 5         -- 5
#eval identity "hola"    -- "hola"
#check identity 5        -- identity 5 : Nat

#check @identity                    -- @identity : {α : Type} → α → α
#eval @identity Nat 5               -- 5
#eval identity (α := String) "hola" -- "hola"
#check (@identity Nat)              -- identity : Nat → Nat

def twice {α : Type} (f : α → α) (x : α) : α := f (f x)

def compose {α β γ : Type} (f : α → β) (g : β → γ) : α → γ :=
  fun x => g (f x)

#eval twice (· + 3) 10                           -- 16
#eval twice (· ++ "!") "hola"                    -- "hola!!"
#eval compose String.length (· * 2) "hola"       -- 8
#check @compose
-- @compose : {α β γ : Type} → (α → β) → (β → γ) → α → γ

-- Advertencia: una variable de tipo sin declarar se acepta (Lean la añade como
-- argumento implícito). Esta definición compila, aunque `Nta` no existe:
def typo (n : Nta) : Nta := n

-- --- 10.2 Tipos genéricos ---

inductive MyList (α : Type) where
  | nil
  | cons (head : α) (tail : MyList α)
deriving Repr

def oneTwoThree : MyList Nat := .cons 1 (.cons 2 (.cons 3 .nil))
def greetings : MyList String := .cons "hola" (.cons "adiós" .nil)

#eval greetings
-- MyList.cons "hola" (MyList.cons "adiós" (MyList.nil))

#check (MyList)        -- MyList : Type → Type
#check MyList Nat      -- MyList Nat : Type
#check @MyList.cons    -- @MyList.cons : {α : Type} → α → MyList α → MyList α

-- ERROR ESPERADO (Lean 4.36.0):
--   Pruebas.lean:6:12: error: type expected, got
--     (MyList : Type → Type)
--
-- def empty : MyList := .nil

-- ERROR ESPERADO (Lean 4.36.0):
--   error: Application type mismatch: The argument
--     "dos"
--   has type
--     String
--   but is expected to have type
--     Nat
--   in the application
--     MyList.cons "dos"
--
-- def mixed : MyList Nat := .cons 1 (.cons "dos" .nil)

-- ERROR ESPERADO (Lean 4.36.0):
--   Pruebas.lean:6:6: error: don't know how to synthesize implicit argument `α`
--     @MyList.nil ?m.2
--   context:
--   ⊢ Type
--
-- #eval MyList.nil

-- Los dos remedios:
#eval (MyList.nil : MyList Nat)    -- MyList.nil
#eval @MyList.nil Nat              -- MyList.nil

def MyList.length {α : Type} : MyList α → Nat
  | .nil => 0
  | .cons _ tail => 1 + tail.length

#eval oneTwoThree.length    -- 3
#eval greetings.length      -- 2

inductive Tree (α : Type) where
  | leaf
  | node (left : Tree α) (value : α) (right : Tree α)
deriving Repr

def Tree.size {α : Type} : Tree α → Nat
  | .leaf => 0
  | .node left _ right => left.size + 1 + right.size

def wordTree : Tree String := .node (.node .leaf "a" .leaf) "b" .leaf

#eval wordTree.size    -- 2

namespace Sketch  -- declaración simplificada de la que trae la biblioteca
inductive Option (α : Type) where
  | none
  | some (value : α)
end Sketch

def MyList.head? {α : Type} : MyList α → Option α
  | .nil => none
  | .cons head _ => some head

#eval oneTwoThree.head?                  -- some 1
#eval greetings.head?                    -- some "hola"
#eval (MyList.nil : MyList Nat).head?    -- none

-- ERROR ESPERADO (Lean 4.36.0):
--   error: Type mismatch
--     oneTwoThree.head?
--   has type
--     Option Nat
--   but is expected to have type
--     Nat
--
-- def first : Nat := oneTwoThree.head?

def describeHead (l : MyList Nat) : String :=
  match l.head? with
  | none => "la lista está vacía"
  | some n => s!"la lista empieza por {n}"

#eval describeHead oneTwoThree    -- "la lista empieza por 1"
#eval describeHead .nil           -- "la lista está vacía"

def safeDiv (n d : Nat) : Option Nat :=
  if d = 0 then none else some (n / d)

#eval safeDiv 7 2    -- some 3
#eval safeDiv 7 0    -- none

#eval (safeDiv 7 0).getD 0             -- 0
#eval (safeDiv 7 2).map (· + 1)        -- some 4
#eval (safeDiv 7 0).map (· + 1)        -- none
#eval (safeDiv 7 2).isSome             -- true
#eval "42".toNat?                      -- some 42
#eval "cuarenta".toNat?                -- none

#check @Option.getD    -- @Option.getD : {α : Type u_1} → Option α → α → α

def readings : MyList (Option Nat) := .cons none (.cons (some 21) .nil)

#eval readings.head?                              -- some none
#eval (MyList.nil : MyList (Option Nat)).head?    -- none
#check readings.head?    -- readings.head? : Option (Option Nat)

def divMod (n d : Nat) : Nat × Nat := (n / d, n % d)

#eval divMod 17 5        -- (3, 2)
#eval (divMod 17 5).1    -- 3
#eval (divMod 17 5).2    -- 2
#check (3, "tres")       -- (3, "tres") : Nat × String

namespace Sketch  -- declaración simplificada de la que trae la biblioteca
structure Prod (α β : Type) where
  fst : α
  snd : β
end Sketch

#eval Prod.mk 3 "tres"                 -- (3, "tres")
#eval (⟨3, "tres"⟩ : Nat × String)     -- (3, "tres")
#eval (divMod 17 5).fst                -- 3
#eval (divMod 17 5).snd                -- 2

def describeDivision (n d : Nat) : String :=
  let (q, r) := divMod n d
  s!"{n} = {d} × {q} + {r}"

#eval describeDivision 17 5    -- "17 = 5 × 3 + 2"

#check (1, "a", true)    -- (1, "a", true) : Nat × String × Bool

namespace Sketch  -- declaración simplificada de la que trae la biblioteca
inductive Sum (α β : Type) where
  | inl (value : α)
  | inr (value : β)
end Sketch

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

-- --- 10.3 List ---

namespace Sketch  -- declaración simplificada de la que trae la biblioteca
inductive List (α : Type) where
  | nil
  | cons (head : α) (tail : List α)
end Sketch

def primes : List Nat := [2, 3, 5, 7]
def words : List String := ["sol", "luna", "mar"]

#eval 1 :: primes             -- [1, 2, 3, 5, 7]
#eval 1 :: 2 :: []            -- [1, 2]
#check [(1, "uno"), (2, "dos")]
-- [(1, "uno"), (2, "dos")] : List (Nat × String)

def sumList : List Nat → Nat
  | [] => 0
  | x :: xs => x + sumList xs

def firstTwo {α : Type} : List α → Option (α × α)
  | x :: y :: _ => some (x, y)
  | _ => none

#eval sumList primes    -- 17
#eval firstTwo words    -- some ("sol", "luna")
#eval firstTwo [1]      -- none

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

#check @List.length     -- @List.length : {α : Type u_1} → List α → Nat
#check @List.reverse    -- @List.reverse : {α : Type u_1} → List α → List α
#check @List.zip
-- @List.zip : {α : Type u_1} → {β : Type u_2} → List α → List β → List (α × β)

-- --- 10.4 Funciones de orden superior ---

def doubleAll : List Nat → List Nat
  | [] => []
  | x :: xs => (2 * x) :: doubleAll xs

def lengths : List String → List Nat
  | [] => []
  | s :: ss => s.length :: lengths ss

def mapList {α β : Type} (f : α → β) : List α → List β
  | [] => []
  | x :: xs => f x :: mapList f xs

#eval mapList (· * 2) primes          -- [4, 6, 10, 14]
#eval mapList String.length words     -- [3, 4, 3]

#eval primes.map (· * 2)                   -- [4, 6, 10, 14]
#eval words.map String.length              -- [3, 4, 3]
#eval words.map (fun w => w ++ "!")        -- ["sol!", "luna!", "mar!"]
#eval primes.map (fun n => (n, n * n))     -- [(2, 4), (3, 9), (5, 25), (7, 49)]

#check @List.map
-- @List.map : {α : Type u_1} → {β : Type u_2} → (α → β) → List α → List β

def filterList {α : Type} (p : α → Bool) : List α → List α
  | [] => []
  | x :: xs => if p x then x :: filterList p xs else filterList p xs

#eval filterList (· > 3) primes    -- [5, 7]

#eval primes.filter (· > 3)                       -- [5, 7]
#eval words.filter (fun w => w.length == 3)       -- ["sol", "mar"]
#eval (List.range 10).filter (· % 3 == 0)         -- [0, 3, 6, 9]
#eval primes.all (· > 1)                          -- true
#eval primes.any (· > 6)                          -- true
#eval primes.find? (· > 4)                        -- some 5

def productList : List Nat → Nat
  | [] => 1
  | x :: xs => x * productList xs

def foldList {α β : Type} (f : β → α → β) (init : β) : List α → β
  | [] => init
  | x :: xs => foldList f (f init x) xs

#eval foldList (· + ·) 0 primes    -- 17
#eval foldList (· * ·) 1 primes    -- 210

-- Cálculo a mano:
--     foldList (· + ·) 0 [2, 3, 5]
--   = foldList (· + ·) (0 + 2) [3, 5]
--   = foldList (· + ·) (2 + 3) [5]
--   = foldList (· + ·) (5 + 5) []
--   = 10

#eval primes.foldl (· + ·) 0                            -- 17
#eval primes.foldl max 0                                -- 7
#eval words.foldl (fun acc w => acc + w.length) 0       -- 10
#eval primes.foldl (fun acc x => x :: acc) []           -- [7, 5, 3, 2]

#check @List.foldl
-- @List.foldl : {α : Type u_1} → {β : Type u_2} → (α → β → α) → α → List β → α

#eval words.foldl (fun acc w => s!"({acc} {w})") "·"    -- "(((· sol) luna) mar)"
#eval words.foldr (fun w acc => s!"({w} {acc})") "·"    -- "(sol (luna (mar ·)))"

#eval (((List.range 10).filter (· % 2 == 1)).map (· ^ 2)).foldl (· + ·) 0    -- 165

#eval List.range 10
  |>.filter (· % 2 == 1)
  |>.map (· ^ 2)
  |>.foldl (· + ·) 0
-- 165

def containsBy {α : Type} (eq : α → α → Bool) (x : α) : List α → Bool
  | [] => false
  | y :: ys => eq x y || containsBy eq x ys

#eval containsBy (· == ·) 5 primes                                 -- true
#eval containsBy (fun a b => a.toUpper == b.toUpper) "MAR" words   -- true

#check @List.contains
-- @List.contains : {α : Type u_1} → [BEq α] → List α → α → Bool

-- --- 10.5 Array ---

def scores : Array Nat := #[7, 9, 4, 10]

#eval scores.size       -- 4
#eval scores.push 6     -- #[7, 9, 4, 10, 6]
#eval scores            -- #[7, 9, 4, 10]
#eval scores.toList     -- [7, 9, 4, 10]
#eval [1, 2, 3].toArray -- #[1, 2, 3]

#eval scores.map (· * 10)       -- #[70, 90, 40, 100]
#eval scores.filter (· ≥ 7)     -- #[7, 9, 10]
#eval scores.foldl (· + ·) 0    -- 30

def squares (n : Nat) : Array Nat :=
  (List.range n).foldl (fun acc i => acc.push (i * i)) #[]

#eval squares 6    -- #[0, 1, 4, 9, 16, 25]

#eval scores[0]?            -- some 7
#eval scores[7]?            -- none
#eval scores[7]?.getD 0     -- 0

#eval scores[2]!    -- 4

-- PÁNICO ESPERADO (Lean 4.36.0): la orden siguiente escribe en la salida de errores
--   Error: index out of bounds
-- seguido de una traza de un centenar de líneas, y da como resultado 0.
--
-- #eval scores[7]!

-- ERROR ESPERADO (Lean 4.36.0):
--   error: failed to synthesize instance of type class
--     Inhabited α
--
-- def firstOf {α : Type} (a : Array α) : α := a[0]!

-- ERROR ESPERADO (Lean 4.36.0):
--   Pruebas.lean:2:2: error: failed to prove index is valid, possible solutions:
--     - Use `have`-expressions to prove the index is valid
--     - Use `a[i]!` notation instead, runtime check is performed, and 'Panic' error message is produced if index is not valid
--     - Use `a[i]?` notation instead, result is an `Option` type
--     - Use `a[i]'h` notation instead, where `h` is a proof that index is valid
--   a : Array Nat
--   i : Nat
--   ⊢ i < a.size
--
-- def nth (a : Array Nat) (i : Nat) : Nat :=
--   a[i]

-- `a[i]` con un índice que Lean comprueba solo:
#eval scores[1]    -- 9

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

-- --- 10.6 Ejemplo mayor: ordenación por inserción ---

namespace Sorting

def insert (x : Nat) : List Nat → List Nat
  | [] => [x]
  | y :: ys => if x ≤ y then x :: y :: ys else y :: insert x ys

end Sorting

#eval Sorting.insert 4 [1, 3, 5, 7]    -- [1, 3, 4, 5, 7]
#eval Sorting.insert 9 [1, 3, 5, 7]    -- [1, 3, 5, 7, 9]
#eval Sorting.insert 4 []              -- [4]

namespace Sorting

def insertionSort : List Nat → List Nat
  | [] => []
  | x :: xs => insert x (insertionSort xs)

end Sorting

#eval Sorting.insertionSort [3, 1, 4, 1, 5, 9, 2, 6]    -- [1, 1, 2, 3, 4, 5, 6, 9]
#eval Sorting.insertionSort []                          -- []

-- Cálculo a mano:
--     insertionSort [3, 1, 2]
--   = insert 3 (insertionSort [1, 2])
--   = insert 3 (insert 1 (insertionSort [2]))
--   = insert 3 (insert 1 (insert 2 (insertionSort [])))
--   = insert 3 (insert 1 (insert 2 []))
--   = insert 3 (insert 1 [2])
--   = insert 3 [1, 2]                    porque 1 ≤ 2
--   = 1 :: insert 3 [2]                  porque 3 ≤ 1 no se cumple
--   = 1 :: 2 :: insert 3 []              porque 3 ≤ 2 no se cumple
--   = [1, 2, 3]

#eval [3, 1, 2].foldr Sorting.insert []    -- [1, 2, 3]

#eval Sorting.insert 4 [7, 1, 3]    -- [4, 7, 1, 3]

#eval [3, 1, 4, 1, 5].mergeSort    -- [1, 1, 3, 4, 5]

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

-- --- 10.7 Lectura lógica: una prueba para toda proposición ---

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

-- ERROR ESPERADO (Lean 4.36.0):
--   Pruebas.lean:2:13: error: Application type mismatch: The argument
--     b
--   has type
--     β
--   but is expected to have type
--     α
--   in the application
--     f b
--
-- def converse {α β : Type} (f : α → β) : β → α :=
--   fun b => f b

-- ERROR ESPERADO (Lean 4.36.0):
--   Pruebas.lean:2:2: error: Missing cases:
--   none
--
-- def unwrap {α : Type} : Option α → α
--   | some x => x
