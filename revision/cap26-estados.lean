-- Capítulo 26: estados y sugerencias capturados. Ejecutar desde codigo-mathlib/:
--   cat ../revision/cap26-estados.lean > Pruebas.lean && lake lean Pruebas.lean; rm Pruebas.lean
-- Los mensajes de error del capítulo se capturaron con bloques aislados (import Mathlib, línea en blanco, bloque).
import Mathlib
example (a b c : ℝ) : a * (b + c) = a * b + a * c := by exact?
example (a b : ℝ) (h : a ≤ b) : -b ≤ -a := by exact?
example (a b : ℝ) (ha : 0 ≤ a) (hb : 0 ≤ b) : 0 ≤ a * b := by exact?
example (a b : ℕ) (h : a ∣ b) (c : ℕ) : a ∣ b * c := by exact?
#check fun (x : ℝ) => x + 1
example (f g : ℕ → ℕ) (h : ∀ n, f n = g n) : f = g := by
  ext n
  trace_state
  exact h n
theorem ip (n : ℕ) : ∃ p, n < p ∧ Nat.Prime p := by
  have hne : n.factorial + 1 ≠ 1 := by
    have hpos := Nat.factorial_pos n
    omega
  have hp : Nat.Prime (n.factorial + 1).minFac := Nat.minFac_prime hne
  use (n.factorial + 1).minFac
  trace_state
  constructor
  · by_contra hle
    trace_state
    push Not at hle
    trace_state
    have h₁ : (n.factorial + 1).minFac ∣ n.factorial := Nat.dvd_factorial hp.pos hle
    have h₂ : (n.factorial + 1).minFac ∣ n.factorial + 1 := Nat.minFac_dvd _
    have h₃ : (n.factorial + 1).minFac ∣ 1 := (Nat.dvd_add_right h₁).mp h₂
    have h₄ : (n.factorial + 1).minFac = 1 := Nat.dvd_one.mp h₃
    have h₅ := hp.one_lt
    trace_state
    omega
  · exact hp

example : ∃ x : ℝ, 2 * x + 1 = 7 := by
  use 3
  trace_state
  norm_num
example {α : Type} (p : α → Prop) (h : ¬ ∀ x, p x) : ∃ x, ¬ p x := by
  by_contra hne
  trace_state
  push Not at hne
  trace_state
  exact h hne
example {α : Type} (p : α → Prop) (h : ¬ ∀ x, p x) : ∃ x, ¬ p x := by
  by_contra hne
  push_neg at hne
  exact h hne
example (n : ℕ) (h : 0 < n) : n ∣ n.factorial := by exact?

-- ---------------------------------------------------------------------------
-- SALIDA REAL de este archivo (Lean 4.36.0, Mathlib v4.36.0), copiada como comentario.
-- Los números de línea son los de este archivo ejecutado como Pruebas.lean; los del
-- libro son los de cada bloque aislado.
-- ⚠ [18250/18250] Ran prepare lean Pruebas.lean
-- warning: Pruebas.lean: imports `Mathlib` from package `mathlib`, which is designed for use with the module system; consider adding `module` to the start of this file
-- Try this:
--   [apply] exact LeftDistribClass.left_distrib a b c
-- Try this:
--   [apply] exact neg_le_neg_iff.mpr h
-- Try this:
--   [apply] exact Left.mul_nonneg ha hb
-- Try this:
--   [apply] exact Nat.dvd_mul_right_of_dvd h c
-- fun x ↦ x + 1 : ℝ → ℝ
-- f g : ℕ → ℕ
-- h : ∀ (n : ℕ), f n = g n
-- n : ℕ
-- ⊢ f n = g n
-- case h
-- n : ℕ
-- hne : n.factorial + 1 ≠ 1
-- hp : Nat.Prime (n.factorial + 1).minFac
-- ⊢ n < (n.factorial + 1).minFac ∧ Nat.Prime (n.factorial + 1).minFac
-- case h.left
-- n : ℕ
-- hne : n.factorial + 1 ≠ 1
-- hp : Nat.Prime (n.factorial + 1).minFac
-- hle : ¬n < (n.factorial + 1).minFac
-- ⊢ False
-- case h.left
-- n : ℕ
-- hne : n.factorial + 1 ≠ 1
-- hp : Nat.Prime (n.factorial + 1).minFac
-- hle : (n.factorial + 1).minFac ≤ n
-- ⊢ False
-- case h.left
-- n : ℕ
-- hne : n.factorial + 1 ≠ 1
-- hp : Nat.Prime (n.factorial + 1).minFac
-- hle : (n.factorial + 1).minFac ≤ n
-- h₁ : (n.factorial + 1).minFac ∣ n.factorial
-- h₂ : (n.factorial + 1).minFac ∣ n.factorial + 1
-- h₃ : (n.factorial + 1).minFac ∣ 1
-- h₄ : (n.factorial + 1).minFac = 1
-- h₅ : 1 < (n.factorial + 1).minFac
-- ⊢ False
-- case h
-- ⊢ 2 * 3 + 1 = 7
-- α : Type
-- p : α → Prop
-- h : ¬∀ (x : α), p x
-- hne : ¬∃ x, ¬p x
-- ⊢ False
-- α : Type
-- p : α → Prop
-- h : ¬∀ (x : α), p x
-- hne : ∀ (x : α), p x
-- ⊢ False
-- Pruebas.lean:47:2: warning: `push_neg` has been deprecated. Prefer using `push Not` instead.
-- If you'd rather continue using `push_neg` in your project, you can implement it as follows:
-- ```
-- open Lean.Parser.Tactic in
-- macro "push_neg" cfg:optConfig loc:(location)? : tactic =>
--   `(tactic| push $cfg:optConfig Not $[$loc]?)
-- ```
-- Pruebas.lean:49:52: error: `exact?` could not close the goal. Try `apply?` to see partial suggestions.
--
--
-- Bloques aislados (import Mathlib / línea en blanco / bloque):
-- Pruebas.lean:5:2: warning: `push_neg` has been deprecated. Prefer using `push Not` instead.
-- Pruebas.lean:3:52: error: `exact?` could not close the goal. Try `apply?` to see partial suggestions.
--
-- Salida de `lake init LibroMathlib math` (extracto):
-- Attempting to download 9117 file(s) from leanprover-community/mathlib4 cache at https://cache.mathlib.org/mathlib4-master
-- Decompressed 9117 file(s)
--
-- Aviso de `lake build` / `lake lean`:
-- warning: LibroMathlib/Cap26.lean: imports `Mathlib` from package `mathlib`, which is designed for use with the module system; consider adding `module` to the start of this file
