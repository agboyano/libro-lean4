-- Capítulo 19 — Ejercicios
-- Sustituye cada `sorry` por un guion de tácticas (`by …`). Mientras queden, Lean avisa con
--   warning: declaration uses `sorry`
-- al ejecutar  lake lean Cap19_Ejercicios.lean  (desde la carpeta codigo/).
-- Trabaja con el Infoview abierto. En los ejercicios 19.1 y 19.7, escribe tu predicción
-- en un comentario ANTES de mirar.
-- Los tres guiones del ejercicio 19.6 fallan a propósito y están comentados:
-- descoméntalos uno a uno, lee el mensaje y corrígelos.

-- --- Ejercicio 19.1 (★) ---

example (A B C : Prop) : (A → B) ∧ (A → C) → A → B ∧ C := by
  intro h
  intro a
  constructor
  · apply h.1
    exact a
  · apply h.2
    exact a

-- --- Ejercicio 19.2 (★) ---

example (A B C : Prop) : (A → B → C) → (A → B) → A → C := sorry

example (A B C : Prop) : A ∧ (B ∧ C) → (A ∧ B) ∧ C := sorry

example (A B : Prop) : A ∧ B ↔ B ∧ A := sorry

-- --- Ejercicio 19.3 (★) ---

example (A B C : Prop) : (A ∨ B) ∨ C → A ∨ (B ∨ C) := sorry

example (A B C : Prop) : (A → C) → (B → C) → A ∨ B → C := sorry

example (A B C : Prop) : (A ∧ B) ∨ (A ∧ C) → A ∧ (B ∨ C) := sorry

-- --- Ejercicio 19.4 (★★) ---

example (A : Prop) : A → ¬¬A := sorry

example (A : Prop) : ¬(A ∧ ¬A) := sorry

example (A B : Prop) : ¬(A ∨ B) ↔ ¬A ∧ ¬B := sorry

example (A : Prop) (em : A ∨ ¬A) (nnA : ¬¬A) : A := sorry

-- --- Ejercicio 19.5 (★★) ---

example : ∃ n : Nat, n + n = 10 := sorry

example {α : Type} {p q : α → Prop} :
    (∀ x, p x ∧ q x) → (∀ x, p x) ∧ (∀ x, q x) := sorry

example {α : Type} {p q : α → Prop} :
    (∃ x, p x ∨ q x) → (∃ x, p x) ∨ (∃ x, q x) := sorry

example {α : Type} {r : α → α → Prop} :
    (∃ x, ∀ y, r x y) → ∀ y, ∃ x, r x y := sorry

-- --- Ejercicio 19.6 (★★) ---

-- example (A B : Prop) (a : A) (b : B) : A ∧ B := by
--   constructor
--   · exact b
--   · exact a

-- example (A B C : Prop) (f : A → B) (g : B → C) (a : A) : C := by
--   apply f
--   apply g
--   exact a

-- example (A B : Prop) : A ∧ (A → B) → B ∨ A := by
--   intro ⟨a, f⟩
--   left
--   exact a

-- --- Ejercicio 19.7 (★★) ---

theorem t1 (A B : Prop) : A → B → A ∧ B := by
  intro a b
  constructor
  · exact a
  · exact b

theorem t2 (A B C : Prop) (f : A → B) (g : A → C) : A → B ∧ C := by
  intro a
  constructor
  · apply f
    exact a
  · apply g
    exact a

theorem t3 (A B : Prop) : A ∧ B → A := by
  intro p
  obtain ⟨a, _⟩ := p
  exact a

-- --- Ejercicio 19.8 (★★★) ---

theorem not_not_dne (A : Prop) : ¬¬(¬¬A → A) := sorry

theorem em_from_peirce (peirce : ∀ P Q : Prop, ((P → Q) → P) → P) (A : Prop) :
    A ∨ ¬A := sorry
