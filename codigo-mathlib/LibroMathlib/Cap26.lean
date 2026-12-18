-- Capítulo 26 — Mathlib
-- Único archivo del libro con una dependencia externa: Mathlib, revisión v4.36.0.
-- Comprobar con:  lake build                         (desde la carpeta codigo-mathlib/)
--            o:   lake env lean LibroMathlib/Cap26.lean   (para ver la salida)
-- Antes de la primera vez:  lake exe cache get       (descarga Mathlib ya compilado)
--
-- Todo está en `namespace Ch26`. Los bloques que fallan a propósito van comentados,
-- tras la marca ERROR ESPERADO y el mensaje real.

import Mathlib

namespace Ch26

-- --- 26.2 El proyecto y `import Mathlib` ---

#check (2 : ℕ)
-- 2 : ℕ
#check (2 : ℝ)
-- 2 : ℝ
#check fun (x : ℝ) => x + 1
-- fun x ↦ x + 1 : ℝ → ℝ

#eval (7 : ℚ) / 21    -- 1 / 3

-- --- 26.3 Lo que ya conoces, con otro nombre ---

#print Even
-- def Even.{u_2} : {α : Type u_2} → [Add α] → α → Prop :=
-- fun {α} [Add α] a => ∃ r, a = r + r

example : Even 4 := ⟨2, rfl⟩

#check @List.Perm
-- @List.Perm : {α : Type u_1} → List α → List α → Prop

#check @mul_comm
-- @mul_comm : ∀ {G : Type u_1} [inst : CommMagma G] (a b : G), a * b = b * a

example (a b : ℕ) : a * b = b * a := mul_comm a b
example (a b : ℝ) : a * b = b * a := mul_comm a b

-- --- 26.4 Tácticas de cálculo: ring, norm_num, linarith ---

example (a b : ℝ) : (a + b) ^ 2 = a ^ 2 + 2 * a * b + b ^ 2 := by ring

example (a b : ℕ) : (a + b) ^ 2 = a ^ 2 + 2 * a * b + b ^ 2 := by ring

example (a b : ℤ) : a - b + b = a := by ring

-- ERROR ESPERADO (la resta de naturales trunca: el enunciado es falso)
-- example (a b : ℕ) : a - b + b = a := by ring
--
-- Pruebas.lean:3:37: error: unsolved goals
-- a b : ℕ
-- ⊢ a - b + b = a

example : (3 : ℝ) / 4 + 1 / 4 = 1 := by norm_num

example : (2 : ℝ) ^ 10 = 1024 := by norm_num

example : Nat.Prime 97 := by norm_num

example : ¬ Nat.Prime 91 := by norm_num

example (x y : ℝ) (h₁ : x < y) (h₂ : 0 < x) : 0 < x + y := by linarith

example (x y : ℝ) (h : 2 * x + 1 < 2 * y) : x < y := by linarith

example (x y : ℝ) (h₁ : x ≤ y) (h₂ : y ≤ x) : x = y := by linarith

-- ERROR ESPERADO (no es lineal)
-- example (a b : ℝ) (h : a < b) : a ^ 2 < b ^ 2 := by linarith
--
-- Pruebas.lean:3:52: error: linarith failed to find a contradiction
-- a b : ℝ
-- h : a < b
-- a✝ : b ^ 2 ≤ a ^ 2
-- ⊢ False
-- failed

theorem mul_le_half_sq (a b : ℝ) : a * b ≤ (a ^ 2 + b ^ 2) / 2 := by
  have h : 0 ≤ (a - b) ^ 2 := sq_nonneg (a - b)
  linarith

-- --- 26.5 Tácticas lógicas: use, by_contra, push, ext ---

example : ∃ x : ℝ, 2 * x + 1 = 7 := by
  use 3
  norm_num

example : ∃ a b : ℕ, a + b = 10 ∧ a * b = 21 := by
  use 3, 7

theorem not_forall_exists {α : Type} (p : α → Prop) (h : ¬ ∀ x, p x) : ∃ x, ¬ p x := by
  by_contra hne
  push Not at hne
  exact h hne

example (f : ℕ → ℕ) (h : ¬ ∀ n, ∃ m, f m > n) : ∃ n, ∀ m, f m ≤ n := by
  push Not at h
  exact h

example (f g : ℕ → ℕ) (h : ∀ n, f n = g n) : f = g := by
  ext n
  exact h n

example (s t : Set ℕ) : s ∩ t = t ∩ s := by
  ext x
  simp [and_comm]

-- --- 26.6 Buscar lemas ---

example (a b c : ℕ) : a * b * c = a * (b * c) := by exact?
-- Try this:
--   [apply] exact Nat.mul_assoc a b c

example (x : ℝ) : 0 ≤ |x| := by exact?
-- Try this:
--   [apply] exact abs_nonneg x

example (n : ℕ) : 0 < n.factorial := by exact?
-- Try this:
--   [apply] exact Nat.factorial_pos n

example (xs : List ℕ) : (xs ++ []).length = xs.length := by rw?
-- Try this:
--   [apply] rw [List.append_nil]
--   -- no goals

#check @mul_pos
-- @mul_pos : ∀ {α : Type u_1} [inst : MulZeroClass α] {a b : α} [inst_1 : Preorder α] [PosMulStrictMono α],
--   0 < a → 0 < b → 0 < a * b
#check @le_antisymm
-- @le_antisymm : ∀ {α : Type u_1} [inst : PartialOrder α] {a b : α}, a ≤ b → b ≤ a → a = b
#check @sub_nonneg
-- @sub_nonneg : ∀ {α : Type u_1} [inst : AddGroup α] [inst_1 : LE α] [AddRightMono α] {a b : α}, 0 ≤ a - b ↔ b ≤ a
#check @Nat.Prime.two_le
-- @Nat.Prime.two_le : ∀ {p : ℕ}, Nat.Prime p → 2 ≤ p

-- --- 26.7 Un ejemplo de principio a fin: hay infinitos primos ---

#check Nat.Prime
-- Nat.Prime (p : ℕ) : Prop
#eval Nat.factorial 5    -- 120
#eval Nat.minFac 91      -- 7

#check @Nat.factorial_pos
-- Nat.factorial_pos : ∀ (n : ℕ), 0 < n.factorial
#check @Nat.minFac_prime
-- @Nat.minFac_prime : ∀ {n : ℕ}, n ≠ 1 → Nat.Prime n.minFac
#check @Nat.minFac_dvd
-- Nat.minFac_dvd : ∀ (n : ℕ), n.minFac ∣ n
#check @Nat.dvd_factorial
-- @Nat.dvd_factorial : ∀ {m n : ℕ}, 0 < m → m ≤ n → m ∣ n.factorial
#check @Nat.dvd_add_right
-- @Nat.dvd_add_right : ∀ {a b c : ℕ}, a ∣ b → (a ∣ b + c ↔ a ∣ c)
#check @Nat.dvd_one
-- @Nat.dvd_one : ∀ {n : ℕ}, n ∣ 1 ↔ n = 1
#check @Nat.Prime.one_lt
-- @Nat.Prime.one_lt : ∀ {p : ℕ}, Nat.Prime p → 1 < p
#check @Nat.Prime.pos
-- @Nat.Prime.pos : ∀ {p : ℕ}, Nat.Prime p → 0 < p

theorem infinite_primes (n : ℕ) : ∃ p, n < p ∧ Nat.Prime p := by
  have hne : n.factorial + 1 ≠ 1 := by
    have hpos := Nat.factorial_pos n
    omega
  have hp : Nat.Prime (n.factorial + 1).minFac := Nat.minFac_prime hne
  use (n.factorial + 1).minFac
  constructor
  · by_contra hle
    push Not at hle
    have h₁ : (n.factorial + 1).minFac ∣ n.factorial := Nat.dvd_factorial hp.pos hle
    have h₂ : (n.factorial + 1).minFac ∣ n.factorial + 1 := Nat.minFac_dvd _
    have h₃ : (n.factorial + 1).minFac ∣ 1 := (Nat.dvd_add_right h₁).mp h₂
    have h₄ : (n.factorial + 1).minFac = 1 := Nat.dvd_one.mp h₃
    have h₅ := hp.one_lt
    omega
  · exact hp

#print axioms infinite_primes
-- 'Ch26.infinite_primes' depends on axioms: [propext, Classical.choice, Quot.sound]

#check Nat.exists_infinite_primes
-- Nat.exists_infinite_primes (n : ℕ) : ∃ p, n ≤ p ∧ Nat.Prime p

-- --- 26.8 Leer Mathlib con lo que sabes ---

theorem sq_add_real (a b : ℝ) : (a + b) ^ 2 = a ^ 2 + 2 * a * b + b ^ 2 := by ring
theorem sq_add_nat (a b : ℕ) : (a + b) ^ 2 = a ^ 2 + 2 * a * b + b ^ 2 := by ring

#print axioms sq_add_real
-- 'Ch26.sq_add_real' depends on axioms: [propext, Classical.choice, Quot.sound]
#print axioms sq_add_nat
-- 'Ch26.sq_add_nat' depends on axioms: [propext]

-- ERROR ESPERADO (los reales no se ejecutan)
-- def root2 : ℝ := Real.sqrt 2
--
-- Pruebas.lean:3:4: error(lean.dependsOnNoncomputable): failed to compile definition, consider marking it as 'noncomputable' because it depends on 'Real.sqrt', which is 'noncomputable'

noncomputable def root2 : ℝ := Real.sqrt 2

example (a b : ℝ) : a = b ∨ a ≠ b := eq_or_ne a b

#check irrational_sqrt_two
-- irrational_sqrt_two : Irrational √2

end Ch26
