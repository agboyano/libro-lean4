-- Apéndice C — Chuleta de tácticas (un ejemplo mínimo por táctica)
-- Comprobar con:  lake build   o   lake lean ApendiceC.lean   (desde codigo/)
-- Requiere la toolchain leanprover/lean4:v4.36.0. No importa nada.
-- Las tácticas de Mathlib (C.8) están en codigo-mathlib/LibroMathlib/Cap26.lean.

namespace ApC

variable {A B C : Prop}

-- --- C.2 Estructura de una prueba ---

example (a : A) : A := by exact a
example : A → A := by intro a; exact a
example (f : A → B) (a : A) : B := by apply f; exact a
example (a : A) (_ : B) : A := by assumption
example (a : A) (b : B) : A ∧ B := by
  constructor
  · exact a
  · exact b
example (a : A) (b : B) : A ∧ B := by
  constructor
  case left => exact a
  case right => exact b
example (a : A) : A ∧ A := by constructor <;> exact a
example (a : A) (f : A → B) : B := by
  have b : B := f a
  exact b
example (n : Nat) : n + 0 = n := by
  show n = n
  rfl
example : True := by trivial

-- --- C.3 Conectivas y cuantificadores ---

example (a : A) : A ∨ B := by left; exact a
example (b : B) : A ∨ B := by right; exact b
example (h : A ∨ B) : B ∨ A := by
  cases h with
  | inl a => right; exact a
  | inr b => left; exact b
example (h : A ∧ B) : B ∧ A := by
  obtain ⟨a, b⟩ := h
  exact ⟨b, a⟩
example (h : A ∧ B ∨ C) : B ∨ C := by
  rcases h with ⟨_, b⟩ | c
  · left; exact b
  · right; exact c
example : A ∧ B → B := by
  intro ⟨_, b⟩
  exact b
example (a : A) (na : ¬A) : B := by
  exfalso
  exact na a
example (a : A) (na : ¬A) : B := by contradiction
example : ∃ n : Nat, n * n = 49 := by exists 7
example (p : Nat → Prop) (h : ∀ n, p n) : p 7 := by apply h
example (p : Prop) (h : ¬¬p) : p := by
  by_cases hp : p
  · exact hp
  · exact absurd hp h

-- --- C.4 Igualdad y reescritura ---

example : 2 + 2 = 4 := by rfl
example (a b : Nat) (h : a = b) : a + 1 = b + 1 := by rw [h]
example (a b : Nat) (h : a = b) : b + 1 = a + 1 := by rw [← h]
example (a b : Nat) (h : a = b) (k : a < 3) : b < 3 := by
  rw [h] at k
  exact k
example (a b c : Nat) (h₁ : a = b) (h₂ : b = c) : a = c := by
  calc a = b := h₁
    _ = c := h₂
def double (n : Nat) : Nat := n + n
example (n : Nat) : double n = n + n := by
  unfold double
  rfl
example (a b : Nat) (h : a = b) (k : a < 3) : b < 3 := by
  subst h
  exact k
example (f : Nat → Nat) (a b : Nat) (h : a = b) : f a = f b := by
  congr

-- --- C.5 Automatización ---

example : 17 * 3 = 51 := by decide
example (xs : List Nat) : (xs ++ []).length = xs.length := by simp
example (xs : List Nat) : (xs ++ []).length = xs.length := by
  simp only [List.append_nil]
example (n : Nat) : double n = 2 * n := by
  simp [double]
  omega
example (a b : Nat) (h : a < b) : a + 1 ≤ b := by omega
example (a b : Nat) (f : Nat → Nat) (h : a = b) : f a = f b := by grind

-- --- C.6 Inducción ---

theorem zero_add (n : Nat) : 0 + n = n := by
  induction n with
  | zero => rfl
  | succ k ih => rw [Nat.add_succ, ih]

def sumTo : Nat → Nat
  | 0 => 0
  | n + 1 => (n + 1) + sumTo n

theorem sumTo_ge (n : Nat) : n ≤ sumTo n := by
  fun_induction sumTo n with
  | case1 => exact Nat.le_refl 0
  | case2 n ih => omega

def clamp (n : Nat) : Nat := if n > 10 then 10 else n

theorem clamp_le (n : Nat) : clamp n ≤ 10 := by
  fun_cases clamp n with
  | case1 h => exact Nat.le_refl 10
  | case2 h => omega

inductive IsEven : Nat → Prop where
  | zero : IsEven 0
  | add_two (n : Nat) (h : IsEven n) : IsEven (n + 2)

example : ¬ IsEven 1 := by
  intro h
  cases h

-- --- C.7 Herramientas ---

example (a : A) (b : B) : A ∧ B := by
  show_term constructor <;> assumption

theorem unfinished : A → A := by sorry

end ApC
