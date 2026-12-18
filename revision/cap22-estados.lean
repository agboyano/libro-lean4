-- Estados de prueba del capítulo 22, obtenidos con `trace_state`.
-- Ejecutar con:  cd codigo && lake env lean ../revision/cap22-estados.lean
-- No forma parte del libro ni de `lake build`.
import Cap22

-- 22.3
example (n : Nat) : 0 + n = n := by
  induction n with
  | zero =>
    trace_state
    rfl
  | succ k ih =>
    trace_state
    rw [← Nat.add_assoc]
    trace_state
    rw [ih]

example (n : Nat) : 0 + n = n := by
  induction n
  trace_state
  all_goals omega

example (n : Nat) : sumOdds n = n * n := by
  induction n with
  | zero => rfl
  | succ k ih =>
    trace_state
    rw [sumOdds, ih]
    trace_state
    rw [Nat.add_mul, Nat.mul_add]
    trace_state
    omega

namespace Lst

-- 22.4
example {α : Type} (xs : List α) : append xs [] = xs := by
  induction xs with
  | nil =>
    trace_state
    rfl
  | cons x xs ih =>
    trace_state
    rw [append]
    trace_state
    rw [ih]

example {α : Type} (xs ys : List α) :
    length (append xs ys) = length xs + length ys := by
  induction xs with
  | nil => simp [append, length]
  | cons x xs ih =>
    trace_state
    simp [append, length, ih]
    trace_state
    omega

example {α : Type} (xs ys : List α) :
    length (append xs ys) = length xs + length ys := by
  induction ys with
  | nil =>
    trace_state
    exact congrArg length (append_nil xs)
  | cons y ys ih =>
    trace_state
    exact length_append xs (y :: ys)

-- 22.5
example {α : Type} (xs acc : List α) :
    revAcc xs acc = append (reverse xs) acc := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    trace_state
    rw [revAcc]
    trace_state
    exact revAcc_eq xs (x :: acc) ▸ (by rw [reverse, append_assoc]; rfl)

example {α : Type} (xs acc : List α) :
    revAcc xs acc = append (reverse xs) acc := by
  induction xs generalizing acc with
  | nil => rfl
  | cons x xs ih =>
    trace_state
    rw [revAcc, ih]
    trace_state
    rw [reverse, append_assoc]
    trace_state
    rfl

end Lst

-- 22.6
example (t : Tree) : t.mirror.mirror = t := by
  induction t with
  | leaf => rfl
  | node left value right ihl ihr =>
    trace_state
    rw [Tree.mirror, Tree.mirror]
    trace_state
    rw [ihl, ihr]

example (t : Tree) : t.mirror.size = t.size := by
  induction t with
  | leaf => rfl
  | node left value right ihl ihr =>
    simp [Tree.mirror, Tree.size, ihl, ihr]
    trace_state
    omega

-- 22.7
example (n : Nat) : 2 * halve n ≤ n := by
  induction n with
  | zero => simp [halve]
  | succ k ih =>
    trace_state
    exact halve_le (k + 1)

example (n : Nat) : 2 * halve n ≤ n := by
  fun_induction halve n with
  | case1 =>
    trace_state
    omega
  | case2 =>
    trace_state
    omega
  | case3 n ih =>
    trace_state
    omega

example (xs ys : List Nat) : (merge xs ys).length = xs.length + ys.length := by
  fun_induction merge xs ys with
  | case1 ys => simp
  | case2 xs h => simp
  | case3 x xs y ys h ih =>
    trace_state
    simp [ih]
    omega
  | case4 x xs y ys h ih =>
    trace_state
    simp [ih]
    omega

-- 22.8
namespace Lst

example {α : Type} (xs : List α) : reverse (reverse xs) = xs := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    trace_state
    rw [reverse]
    trace_state
    rw [reverse_append]
    trace_state
    rw [ih]
    trace_state
    rfl

example {α : Type} (xs ys : List α) :
    reverse (append xs ys) = append (reverse ys) (reverse xs) := by
  induction xs with
  | nil =>
    trace_state
    rw [append, reverse]
    trace_state
    rw [append_nil]
  | cons x xs ih =>
    trace_state
    rw [append, reverse, ih]
    trace_state
    rw [reverse, append_assoc]

end Lst
