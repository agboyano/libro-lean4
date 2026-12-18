-- Capítulo 26 — Ejercicios
-- Sustituye cada `sorry` por una prueba. Mientras queden, Lean avisa con
--   warning: declaration uses `sorry`
-- Ejecutar con:  lake env lean LibroMathlib/Cap26_Ejercicios.lean   (desde codigo-mathlib/)
-- Requiere Mathlib v4.36.0 (lake exe cache get).

import Mathlib

namespace Ch26

-- --- Ejercicio 26.1 (★) ---

example (a b : ℝ) : (a - b) ^ 2 = a ^ 2 - 2 * a * b + b ^ 2 := sorry

example (a b : ℝ) : (a + b) * (a - b) = a ^ 2 - b ^ 2 := sorry

example : (7 : ℝ) / 2 - 1 / 2 = 3 := sorry

example : Nat.Prime 101 := sorry

example (x y : ℝ) (h₁ : x + y ≤ 4) (h₂ : 2 ≤ x) : y ≤ 2 := sorry

-- --- Ejercicio 26.2 (★) ---

example : ∃ x : ℝ, x ^ 2 = 2 * x := sorry

example : ∃ a b : ℕ, 1 < a ∧ 1 < b ∧ a * b = 91 := sorry

example : ∀ x : ℝ, ∃ y : ℝ, x < y := sorry

-- --- Ejercicio 26.3 (★★) ---

theorem unbounded_of_not_bounded (f : ℕ → ℕ) (h : ¬ ∃ n, ∀ m, f m ≤ n) :
    ∀ n, ∃ m, n < f m := sorry

theorem exists_not_of_not_forall (p : ℕ → Prop) (h : ¬ ∀ n, p n) : ∃ n, ¬ p n := sorry

-- --- Ejercicio 26.4 (★★) ---

example (a b c : ℝ) : a * (b + c) = a * b + a * c := sorry

example (a b : ℝ) (h : a ≤ b) : -b ≤ -a := sorry

example (a b : ℝ) (ha : 0 ≤ a) (hb : 0 ≤ b) : 0 ≤ a * b := sorry

example (a b : ℕ) (h : a ∣ b) (c : ℕ) : a ∣ b * c := sorry

-- --- Ejercicio 26.5 (★★) ---

theorem sum_sq_ge (a b : ℝ) : 2 * a * b ≤ a ^ 2 + b ^ 2 := sorry

theorem sq_add_ge (a : ℝ) : 2 * a ≤ a ^ 2 + 1 := sorry

-- --- Ejercicio 26.6 (★★) ---

example (s t : Set ℕ) : s ∪ t = t ∪ s := sorry

example : (fun x : ℝ => (x + 1) ^ 2) = (fun x => x ^ 2 + 2 * x + 1) := sorry

-- --- Ejercicio 26.7 (★★★) ---

theorem prime_dvd_factorial_succ (n p : ℕ) (hp : Nat.Prime p) (h : p ∣ n.factorial + 1) :
    n < p := sorry

theorem infinite_primes' (n : ℕ) : ∃ p, n < p ∧ Nat.Prime p := sorry

end Ch26
