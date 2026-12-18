-- Capítulo 22 — Ejercicios
-- Sustituye cada `sorry` por una prueba o una definición. Mientras queden, Lean avisa con
--   warning: declaration uses `sorry`
-- al ejecutar  lake lean Cap22_Ejercicios.lean  (desde la carpeta codigo/).
-- El archivo no importa nada: repite las definiciones y los teoremas del capítulo
-- que los ejercicios pueden usar.

namespace Lst

def append {α : Type} : List α → List α → List α
  | [], ys => ys
  | x :: xs, ys => x :: append xs ys

def length {α : Type} : List α → Nat
  | [] => 0
  | _ :: xs => length xs + 1

def map {α β : Type} (f : α → β) : List α → List β
  | [] => []
  | x :: xs => f x :: map f xs

def reverse {α : Type} : List α → List α
  | [] => []
  | x :: xs => append (reverse xs) [x]

theorem append_nil {α : Type} (xs : List α) : append xs [] = xs := by
  induction xs with
  | nil => rfl
  | cons x xs ih => rw [append, ih]

theorem append_assoc {α : Type} (xs ys zs : List α) :
    append (append xs ys) zs = append xs (append ys zs) := by
  induction xs with
  | nil => rfl
  | cons x xs ih => rw [append, append, append, ih]

theorem length_append {α : Type} (xs ys : List α) :
    length (append xs ys) = length xs + length ys := by
  induction xs with
  | nil => simp [append, length]
  | cons x xs ih =>
    simp [append, length, ih]
    omega

end Lst

-- --- Ejercicio 22.1 (★) ---

theorem list_ind {α : Type} (P : List α → Prop) (base : P [])
    (step : ∀ x xs, P xs → P (x :: xs)) : ∀ xs, P xs := sorry

-- theorem append_nil_by_ind {α : Type} : ∀ xs : List α, Lst.append xs [] = xs :=
--   list_ind …

-- --- Ejercicio 22.2 (★) ---

def double : Nat → Nat
  | 0 => 0
  | n + 1 => double n + 2

theorem double_eq (n : Nat) : double n = n + n := sorry

def pow2 : Nat → Nat
  | 0 => 1
  | n + 1 => 2 * pow2 n

theorem pow2_pos (n : Nat) : 0 < pow2 n := sorry

def sumTo : Nat → Nat
  | 0 => 0
  | n + 1 => sumTo n + (n + 1)

theorem gauss (n : Nat) : 2 * sumTo n = n * (n + 1) := sorry

-- --- Ejercicio 22.3 (★★) ---

namespace Lst

theorem length_reverse {α : Type} (xs : List α) : length (reverse xs) = length xs := sorry

theorem map_append {α β : Type} (f : α → β) (xs ys : List α) :
    map f (append xs ys) = append (map f xs) (map f ys) := sorry

theorem map_id {α : Type} (xs : List α) : map (fun x => x) xs = xs := sorry

-- --- Ejercicio 22.4 (★★) ---

-- theorem append_assoc_wrong {α : Type} (xs ys zs : List α) :
--     append (append xs ys) zs = append xs (append ys zs) := by
--   induction zs with
--   | nil => sorry
--   | cons z zs ih => sorry

-- --- Ejercicio 22.5 (★★) ---

def sum : List Nat → Nat
  | [] => 0
  | x :: xs => x + sum xs

def sumAcc : List Nat → Nat → Nat
  | [], acc => acc
  | x :: xs, acc => sumAcc xs (acc + x)

theorem sumAcc_eq (xs : List Nat) (acc : Nat) : sumAcc xs acc = sum xs + acc := sorry

theorem sumAcc_zero (xs : List Nat) : sumAcc xs 0 = sum xs := sorry

end Lst

-- --- Ejercicio 22.6 (★★) ---

inductive Tree where
  | leaf
  | node (left : Tree) (value : Nat) (right : Tree)
deriving Repr

def Tree.size : Tree → Nat
  | .leaf => 0
  | .node left _ right => left.size + 1 + right.size

def Tree.mirror : Tree → Tree
  | .leaf => .leaf
  | .node left value right => .node right.mirror value left.mirror

def Tree.sum : Tree → Nat := sorry

def Tree.toList : Tree → List Nat := sorry

theorem Tree.sum_mirror (t : Tree) : t.mirror.sum = t.sum := sorry

theorem Tree.length_toList (t : Tree) : t.toList.length = t.size := sorry

-- --- Ejercicio 22.7 (★★) ---

def pairUp {α : Type} : List α → List (α × α)
  | [] => []
  | [_] => []
  | x :: y :: rest => (x, y) :: pairUp rest

theorem pairUp_length {α : Type} (xs : List α) : 2 * (pairUp xs).length ≤ xs.length := sorry

-- --- Ejercicio 22.8 (★★★) ---

namespace Lst

theorem sum_reverse (xs : List Nat) : sum (reverse xs) = sum xs := sorry

end Lst
