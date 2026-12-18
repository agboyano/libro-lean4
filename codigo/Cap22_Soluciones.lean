-- Capítulo 22 — Soluciones de los ejercicios
-- Ejecutar con:  lake lean Cap22_Soluciones.lean   (desde la carpeta codigo/)
-- Requiere la toolchain leanprover/lean4:v4.36.0. No importa nada: repite las
-- definiciones del capítulo que necesita.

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

-- --- Ejercicio 22.1 ---

theorem list_ind {α : Type} (P : List α → Prop) (base : P [])
    (step : ∀ x xs, P xs → P (x :: xs)) : ∀ xs, P xs
  | [] => base
  | x :: xs => step x xs (list_ind P base step xs)

theorem append_nil_by_ind {α : Type} : ∀ xs : List α, Lst.append xs [] = xs :=
  list_ind (fun xs => Lst.append xs [] = xs) rfl
    (fun x _ ih => congrArg (x :: ·) ih)

#check @List.rec
-- @List.rec : {α : Type u_2} →
--   {motive : List α → Sort u_1} →
--     motive [] → ((head : α) → (tail : List α) → motive tail → motive (head :: tail)) → (t : List α) → motive t

-- --- Ejercicio 22.2 ---

def double : Nat → Nat
  | 0 => 0
  | n + 1 => double n + 2

theorem double_eq (n : Nat) : double n = n + n := by
  induction n with
  | zero => rfl
  | succ k ih =>
    rw [double, ih]
    omega

def pow2 : Nat → Nat
  | 0 => 1
  | n + 1 => 2 * pow2 n

theorem pow2_pos (n : Nat) : 0 < pow2 n := by
  induction n with
  | zero => decide
  | succ k ih =>
    rw [pow2]
    omega

def sumTo : Nat → Nat
  | 0 => 0
  | n + 1 => sumTo n + (n + 1)

theorem gauss (n : Nat) : 2 * sumTo n = n * (n + 1) := by
  induction n with
  | zero => rfl
  | succ k ih =>
    rw [sumTo, Nat.mul_add, ih]
    grind

-- --- Ejercicio 22.3 ---

namespace Lst

theorem length_reverse {α : Type} (xs : List α) : length (reverse xs) = length xs := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    rw [reverse, length_append, ih]
    rfl

theorem map_append {α β : Type} (f : α → β) (xs ys : List α) :
    map f (append xs ys) = append (map f xs) (map f ys) := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    rw [append, map, ih, map, append]

theorem map_id {α : Type} (xs : List α) : map (fun x => x) xs = xs := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    rw [map, ih]

-- --- Ejercicio 22.4 ---

-- La inducción sobre `zs` no avanza: `append` hace recursión en su primer argumento.
-- ERROR ESPERADO
-- theorem append_assoc_wrong {α : Type} (xs ys zs : List α) :
--     append (append xs ys) zs = append xs (append ys zs) := by
--   induction zs with
--   | nil => rfl
--   | cons z zs ih => sorry
--
-- Pruebas.lean:8:11: error: Tactic `rfl` failed: The left-hand side
--   append (append xs ys) []
-- is not definitionally equal to the right-hand side
--   append xs (append ys [])

-- --- Ejercicio 22.5 ---

def sum : List Nat → Nat
  | [] => 0
  | x :: xs => x + sum xs

def sumAcc : List Nat → Nat → Nat
  | [], acc => acc
  | x :: xs, acc => sumAcc xs (acc + x)

theorem sumAcc_eq (xs : List Nat) (acc : Nat) : sumAcc xs acc = sum xs + acc := by
  induction xs generalizing acc with
  | nil =>
    rw [sumAcc, sum]
    omega
  | cons x xs ih =>
    rw [sumAcc, ih, sum]
    omega

theorem sumAcc_zero (xs : List Nat) : sumAcc xs 0 = sum xs := by
  rw [sumAcc_eq]
  rfl

end Lst

-- --- Ejercicio 22.6 ---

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

def Tree.sum : Tree → Nat
  | .leaf => 0
  | .node left value right => left.sum + value + right.sum

def Tree.toList : Tree → List Nat
  | .leaf => []
  | .node left value right => left.toList ++ value :: right.toList

theorem Tree.sum_mirror (t : Tree) : t.mirror.sum = t.sum := by
  induction t with
  | leaf => rfl
  | node left value right ihl ihr =>
    simp [mirror, sum, ihl, ihr]
    omega

theorem Tree.length_toList (t : Tree) : t.toList.length = t.size := by
  induction t with
  | leaf => rfl
  | node left value right ihl ihr =>
    simp [toList, size, ihl, ihr]
    omega

-- --- Ejercicio 22.7 ---

def pairUp {α : Type} : List α → List (α × α)
  | [] => []
  | [_] => []
  | x :: y :: rest => (x, y) :: pairUp rest

#eval pairUp [1, 2, 3, 4, 5]    -- [(1, 2), (3, 4)]

theorem pairUp_length {α : Type} (xs : List α) : 2 * (pairUp xs).length ≤ xs.length := by
  fun_induction pairUp xs with
  | case1 => simp
  | case2 x => simp
  | case3 x y rest ih =>
    simp
    omega

-- --- Ejercicio 22.8 ---

namespace Lst

theorem sum_append (xs ys : List Nat) : sum (append xs ys) = sum xs + sum ys := by
  induction xs with
  | nil =>
    rw [append, sum]
    omega
  | cons x xs ih =>
    rw [append, sum, ih, sum]
    omega

theorem sum_reverse (xs : List Nat) : sum (reverse xs) = sum xs := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    rw [reverse, sum_append, ih, sum, sum, sum]
    omega

#print axioms sum_reverse
-- 'Lst.sum_reverse' depends on axioms: [propext, Quot.sound]

theorem sum_append' (xs ys : List Nat) : sum (append xs ys) = sum xs + sum ys := by
  induction xs with
  | nil =>
    rw [append, sum, Nat.zero_add]
  | cons x xs ih =>
    rw [append, sum, ih, sum, Nat.add_assoc]

theorem sum_reverse' (xs : List Nat) : sum (reverse xs) = sum xs := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    rw [reverse, sum_append', ih, sum, sum, sum, Nat.add_zero, Nat.add_comm]

#print axioms sum_reverse'
-- 'Lst.sum_reverse'' does not depend on any axioms

end Lst
