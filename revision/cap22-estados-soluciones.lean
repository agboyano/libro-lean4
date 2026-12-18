-- Estados citados en F-soluciones-22.md. Ejecutar con:  cd codigo && lake env lean ../revision/cap22-estados-soluciones.lean
import Cap22_Soluciones
namespace Lst
example {α : Type} (xs ys zs : List α) :
    append (append xs ys) zs = append xs (append ys zs) := by
  induction zs with
  | nil => trace_state; rw [append_nil, append_nil]
  | cons z zs ih => trace_state; exact append_assoc xs ys (z :: zs)
example (xs : List Nat) (acc : Nat) : sumAcc xs acc = sum xs + acc := by
  induction xs with
  | nil => rw [sumAcc, sum]; omega
  | cons x xs ih =>
    rw [sumAcc]
    trace_state
    exact sumAcc_eq xs (acc + x) ▸ (by rw [sum]; omega)
example (xs : List Nat) (acc : Nat) : sumAcc xs acc = sum xs + acc := by
  induction xs generalizing acc with
  | nil => rw [sumAcc, sum]; omega
  | cons x xs ih =>
    trace_state
    rw [sumAcc, ih, sum]
    trace_state
    omega
example (xs : List Nat) : sum (reverse xs) = sum xs := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    rw [reverse]
    trace_state
    rw [sum_append, ih, sum, sum, sum]
    trace_state
    omega
example {α : Type} (xs : List α) : length (reverse xs) = length xs := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    rw [reverse, length_append, ih]
    trace_state
    rfl
end Lst
example {α : Type} (xs : List α) : 2 * (pairUp xs).length ≤ xs.length := by
  fun_induction pairUp xs with
  | case1 => trace_state; simp
  | case2 x => trace_state; simp
  | case3 x y rest ih =>
    trace_state
    simp
    trace_state
    omega
example (t : Tree) : t.toList.length = t.size := by
  induction t with
  | leaf => rfl
  | node left value right ihl ihr =>
    simp [Tree.toList, Tree.size, ihl, ihr]
    trace_state
    omega
example (n : Nat) : 2 * sumTo n = n * (n + 1) := by
  induction n with
  | zero => rfl
  | succ k ih =>
    rw [sumTo, Nat.mul_add, ih]
    trace_state
    grind
