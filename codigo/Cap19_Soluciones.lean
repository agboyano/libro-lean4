-- Capítulo 19 — Soluciones de los ejercicios
-- Ejecutar con:  lake lean Cap19_Soluciones.lean   (desde la carpeta codigo/).
-- Requiere la toolchain leanprover/lean4:v4.36.0. No importa ningún otro capítulo.
-- No hay ningún `sorry`. Los bloques que Lean rechaza van comentados, tras la
-- marca ERROR ESPERADO.

-- --- Ejercicio 19.1 ---

example (A B C : Prop) : (A → B) ∧ (A → C) → A → B ∧ C := by
  intro h
  intro a
  constructor
  · apply h.1
    exact a
  · apply h.2
    exact a

-- --- Ejercicio 19.2 ---

example (A B C : Prop) : (A → B → C) → (A → B) → A → C := by
  intro f g a
  apply f
  · exact a
  · apply g
    exact a

example (A B C : Prop) : A ∧ (B ∧ C) → (A ∧ B) ∧ C := by
  intro ⟨a, b, c⟩
  constructor
  · constructor
    · exact a
    · exact b
  · exact c

example (A B : Prop) : A ∧ B ↔ B ∧ A := by
  constructor
  · intro ⟨a, b⟩
    constructor
    · exact b
    · exact a
  · intro ⟨b, a⟩
    constructor
    · exact a
    · exact b

-- --- Ejercicio 19.3 ---

example (A B C : Prop) : (A ∨ B) ∨ C → A ∨ (B ∨ C) := by
  intro h
  rcases h with (a | b) | c
  · left
    exact a
  · right
    left
    exact b
  · right
    right
    exact c

example (A B C : Prop) : (A → C) → (B → C) → A ∨ B → C := by
  intro f g s
  cases s with
  | inl a =>
    apply f
    exact a
  | inr b =>
    apply g
    exact b

example (A B C : Prop) : (A ∧ B) ∨ (A ∧ C) → A ∧ (B ∨ C) := by
  intro h
  cases h with
  | inl p =>
    obtain ⟨a, b⟩ := p
    constructor
    · exact a
    · left
      exact b
  | inr p =>
    obtain ⟨a, c⟩ := p
    constructor
    · exact a
    · right
      exact c

-- --- Ejercicio 19.4 ---

example (A : Prop) : A → ¬¬A := by
  intro a notA
  apply notA
  exact a

example (A : Prop) : ¬(A ∧ ¬A) := by
  intro ⟨a, notA⟩
  contradiction

example (A B : Prop) : ¬(A ∨ B) ↔ ¬A ∧ ¬B := by
  constructor
  · intro h
    constructor
    · intro a
      apply h
      left
      exact a
    · intro b
      apply h
      right
      exact b
  · intro ⟨notA, notB⟩ s
    cases s with
    | inl a => contradiction
    | inr b => contradiction

example (A : Prop) (em : A ∨ ¬A) (nnA : ¬¬A) : A := by
  cases em with
  | inl a => exact a
  | inr notA => contradiction

-- --- Ejercicio 19.5 ---

example : ∃ n : Nat, n + n = 10 := by
  exists 5

example {α : Type} {p q : α → Prop} :
    (∀ x, p x ∧ q x) → (∀ x, p x) ∧ (∀ x, q x) := by
  intro h
  constructor
  · intro x
    exact (h x).1
  · intro x
    exact (h x).2

example {α : Type} {p q : α → Prop} :
    (∃ x, p x ∨ q x) → (∃ x, p x) ∨ (∃ x, q x) := by
  intro ⟨w, hw⟩
  cases hw with
  | inl hp =>
    left
    exists w
  | inr hq =>
    right
    exists w

example {α : Type} {r : α → α → Prop} :
    (∃ x, ∀ y, r x y) → ∀ y, ∃ x, r x y := by
  intro ⟨w, h⟩ y
  exists w
  apply h

-- --- Ejercicio 19.6 ---

-- ERROR ESPERADO
-- example (A B : Prop) (a : A) (b : B) : A ∧ B := by
--   constructor
--   · exact b
--   · exact a
--
-- Pruebas.lean:3:4: error: Type mismatch
--   b
-- has type
--   B
-- but is expected to have type
--   A
-- Pruebas.lean:4:4: error: Type mismatch
--   a
-- has type
--   A
-- but is expected to have type
--   B

example (A B : Prop) (a : A) (b : B) : A ∧ B := by
  constructor
  · exact a
  · exact b

-- ERROR ESPERADO
-- example (A B C : Prop) (f : A → B) (g : B → C) (a : A) : C := by
--   apply f
--   apply g
--   exact a
--
-- Pruebas.lean:2:2: error: Tactic `apply` failed: could not unify the conclusion of `f`
--   B
-- with the goal
--   C
--
-- Note: The full type of `f` is
--   A → B
--
-- A B C : Prop
-- f : A → B
-- g : B → C
-- a : A
-- ⊢ C

example (A B C : Prop) (f : A → B) (g : B → C) (a : A) : C := by
  apply g
  apply f
  exact a

-- ERROR ESPERADO
-- example (A B : Prop) : A ∧ (A → B) → B ∨ A := by
--   intro ⟨a, f⟩
--   left
--   exact a
--
-- Pruebas.lean:4:2: error: Type mismatch
--   a
-- has type
--   A
-- but is expected to have type
--   B

example (A B : Prop) : A ∧ (A → B) → B ∨ A := by
  intro ⟨a, f⟩
  right
  exact a

-- --- Ejercicio 19.7 ---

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

#print t1
-- theorem t1 : ∀ (A B : Prop), A → B → A ∧ B :=
-- fun A B a b => ⟨a, b⟩

#print t2
-- theorem t2 : ∀ (A B C : Prop), (A → B) → (A → C) → A → B ∧ C :=
-- fun A B C f g a => ⟨f a, g a⟩

#print t3
-- theorem t3 : ∀ (A B : Prop), A ∧ B → A :=
-- fun A B p => And.casesOn p fun a right => a

-- --- Ejercicio 19.8 ---

theorem not_not_dne (A : Prop) : ¬¬(¬¬A → A) := by
  intro h
  apply h
  intro nnA
  exfalso
  apply nnA
  intro a
  apply h
  intro _
  exact a

theorem em_from_peirce (peirce : ∀ P Q : Prop, ((P → Q) → P) → P) (A : Prop) :
    A ∨ ¬A := by
  apply peirce (A ∨ ¬A) False
  intro k
  right
  intro a
  apply k
  left
  exact a

#print axioms not_not_dne
-- 'not_not_dne' does not depend on any axioms
#print axioms em_from_peirce
-- 'em_from_peirce' does not depend on any axioms
