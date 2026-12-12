-- Capítulo 10 — Ejercicios
-- Cada `sorry` es un hueco que debes sustituir por una expresión. Mientras
-- queden huecos, `lake build` y `lake lean Cap10_Ejercicios.lean` muestran el aviso
--   warning: declaration uses `sorry`
-- por cada definición incompleta. Las órdenes `#eval` de comprobación están
-- comentadas porque Lean se niega a evaluar una definición con `sorry`:
-- quita los guiones cuando hayas rellenado el hueco.
-- Puedes cambiar la cabecera de una definición para escribirla por ecuaciones
-- o para dar nombre a sus argumentos.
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

def wordTree : Tree String := .node (.node .leaf "a" .leaf) "b" .leaf

namespace Sorting

def insert (x : Nat) : List Nat → List Nat
  | [] => [x]
  | y :: ys => if x ≤ y then x :: y :: ys else y :: insert x ys

def insertionSort : List Nat → List Nat
  | [] => []
  | x :: xs => insert x (insertionSort xs)

end Sorting

-- Ejercicio 10.1

def swapArgs {α β γ : Type} (f : α → β → γ) : β → α → γ := sorry

-- Devuelve su primer argumento e ignora el segundo.
def constant {α β : Type} : α → β → α := sorry

-- El par formado por `x` y por `f x`.
def pairWith {α β : Type} (f : α → β) (x : α) : α × β := sorry

-- #eval swapArgs Nat.sub 3 10               -- 7
-- #eval swapArgs String.append "b" "a"      -- "ab"
-- #eval constant 5 "ignorado"               -- 5
-- #eval pairWith String.length "hola"       -- ("hola", 4)

-- Ejercicio 10.2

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

-- Ejercicio 10.3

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

-- Ejercicio 10.4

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

-- Ejercicio 10.5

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

-- Ejercicio 10.6

def letters : Array String := #["a", "b", "c"]

#eval letters[1]?
#eval letters[3]?
#eval letters[3]?.getD "?"
#eval (letters.push "d")[3]!
#eval letters.size
#eval letters[0]

-- La suma de los elementos de `a` que ocupan las posiciones de `indices`.
-- Las posiciones que no existen no suman nada.
def sumAt (a : Array Nat) (indices : List Nat) : Nat := sorry

-- Las sumas parciales: de #[1, 2, 3, 4] se obtiene #[1, 3, 6, 10].
def runningTotals (a : Array Nat) : Array Nat := sorry

-- #eval sumAt #[10, 20, 30] [0, 2]       -- 40
-- #eval sumAt #[10, 20, 30] [1, 7, 1]    -- 40
-- #eval runningTotals #[1, 2, 3, 4]      -- #[1, 3, 6, 10]
-- #eval runningTotals #[]                -- #[]

-- Ejercicio 10.7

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

-- Ejercicio 10.8

namespace CurryHoward

def uncurry {α β γ : Type} (f : α → β → γ) : α × β → γ := sorry

def distribute {α β γ : Type} : α × (β ⊕ γ) → (α × β) ⊕ (α × γ) := sorry

def orElim {α β γ : Type} (f : α → γ) (g : β → γ) : α ⊕ β → γ := sorry

def fromImpossible {α : Type} : Impossible → α := sorry

end CurryHoward

-- #eval CurryHoward.uncurry Nat.add (3, 4)                               -- 7
-- #eval CurryHoward.distribute (1, (.inr "x" : Bool ⊕ String))           -- Sum.inr (1, "x")
-- #eval CurryHoward.orElim String.length (· + 1) (.inl "hola" : String ⊕ Nat)    -- 4
