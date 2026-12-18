-- Capítulo 26 — Soluciones de los ejercicios
-- Ejecutar con:  lake env lean LibroMathlib/Cap26_Soluciones.lean   (desde codigo-mathlib/)
-- Requiere Mathlib v4.36.0 (lake exe cache get).

import Mathlib

namespace Ch26

-- --- Ejercicio 26.1 ---

example (a b : ℝ) : (a - b) ^ 2 = a ^ 2 - 2 * a * b + b ^ 2 := by ring

example (a b : ℝ) : (a + b) * (a - b) = a ^ 2 - b ^ 2 := by ring

example : (7 : ℝ) / 2 - 1 / 2 = 3 := by norm_num

example : Nat.Prime 101 := by norm_num

example (x y : ℝ) (h₁ : x + y ≤ 4) (h₂ : 2 ≤ x) : y ≤ 2 := by linarith

-- --- Ejercicio 26.2 ---

example : ∃ x : ℝ, x ^ 2 = 2 * x := by
  use 2
  norm_num

example : ∃ a b : ℕ, 1 < a ∧ 1 < b ∧ a * b = 91 := by
  use 7, 13
  norm_num

example : ∀ x : ℝ, ∃ y : ℝ, x < y := by
  intro x
  use x + 1
  linarith

-- --- Ejercicio 26.3 ---

theorem unbounded_of_not_bounded (f : ℕ → ℕ) (h : ¬ ∃ n, ∀ m, f m ≤ n) :
    ∀ n, ∃ m, n < f m := by
  push Not at h
  exact h

theorem exists_not_of_not_forall (p : ℕ → Prop) (h : ¬ ∀ n, p n) : ∃ n, ¬ p n := by
  by_contra hne
  push Not at hne
  exact h hne

-- --- Ejercicio 26.4 ---

-- Lo que respondió `exact?` (v4.36.0) en cada caso:
--   exact LeftDistribClass.left_distrib a b c
--   exact neg_le_neg_iff.mpr h
--   exact Left.mul_nonneg ha hb
--   exact Nat.dvd_mul_right_of_dvd h c
-- Y los nombres que da la convención:

example (a b c : ℝ) : a * (b + c) = a * b + a * c := mul_add a b c

example (a b : ℝ) (h : a ≤ b) : -b ≤ -a := neg_le_neg h

example (a b : ℝ) (ha : 0 ≤ a) (hb : 0 ≤ b) : 0 ≤ a * b := mul_nonneg ha hb

example (a b : ℕ) (h : a ∣ b) (c : ℕ) : a ∣ b * c := dvd_mul_of_dvd_left h c

-- --- Ejercicio 26.5 ---

theorem sum_sq_ge (a b : ℝ) : 2 * a * b ≤ a ^ 2 + b ^ 2 := by
  have h : 0 ≤ (a - b) ^ 2 := sq_nonneg (a - b)
  linarith

theorem sq_add_ge (a : ℝ) : 2 * a ≤ a ^ 2 + 1 := by
  have h := sum_sq_ge a 1
  linarith

-- --- Ejercicio 26.6 ---

example (s t : Set ℕ) : s ∪ t = t ∪ s := by
  ext x
  simp [or_comm]

example : (fun x : ℝ => (x + 1) ^ 2) = (fun x => x ^ 2 + 2 * x + 1) := by
  ext x
  ring

-- --- Ejercicio 26.7 ---

theorem prime_dvd_factorial_succ (n p : ℕ) (hp : Nat.Prime p) (h : p ∣ n.factorial + 1) :
    n < p := by
  by_contra hle
  push Not at hle
  have h₁ : p ∣ n.factorial := Nat.dvd_factorial hp.pos hle
  have h₂ : p ∣ 1 := (Nat.dvd_add_right h₁).mp h
  have h₃ : p = 1 := Nat.dvd_one.mp h₂
  have h₄ := hp.one_lt
  omega

theorem infinite_primes' (n : ℕ) : ∃ p, n < p ∧ Nat.Prime p := by
  have hne : n.factorial + 1 ≠ 1 := by
    have hpos := Nat.factorial_pos n
    omega
  have hp : Nat.Prime (n.factorial + 1).minFac := Nat.minFac_prime hne
  exact ⟨_, prime_dvd_factorial_succ n _ hp (Nat.minFac_dvd _), hp⟩

end Ch26
