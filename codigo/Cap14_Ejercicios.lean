-- Capítulo 14 — Ejercicios
-- Cada `sorry` ocupa el lugar de una prueba: sustitúyelo por un término.
-- Mientras queden huecos, `lake build` y `lake lean Cap14_Ejercicios.lean` muestran
--   warning: declaration uses `sorry`
-- por cada teorema sin terminar. Cuando no salga ningún aviso, habrás acabado
-- (salvo en el ejercicio 14.9, donde dos enunciados no se pueden demostrar).
-- No uses `Classical.em` ni los teoremas de la biblioteca: solo constructores,
-- proyecciones, `match`, `fun` y lo que tú mismo hayas demostrado.
-- El archivo repite los teoremas del capítulo que los ejercicios necesitan.

namespace CH

-- Del capítulo

theorem compose {A B C : Prop} (f : A → B) (g : B → C) : A → C :=
  fun a => g (f a)

theorem or_swap {A B : Prop} : A ∨ B → B ∨ A :=
  fun s =>
    match s with
    | Or.inl a => Or.inr a
    | Or.inr b => Or.inl b

theorem absurd {A : Prop} : False → A :=
  fun h => False.elim h

theorem contrapositive {A B : Prop} (f : A → B) (notB : ¬B) : ¬A :=
  compose f notB

theorem double_negation_intro {A : Prop} (a : A) : ¬¬A :=
  fun notA => notA a

theorem not_not_excluded_middle {A : Prop} : ¬¬(A ∨ ¬A) :=
  fun k => k (Or.inr (fun a => k (Or.inl a)))

theorem distribute {A B C : Prop} : A ∧ (B ∨ C) → (A ∧ B) ∨ (A ∧ C) :=
  fun ⟨a, s⟩ =>
    match s with
    | Or.inl b => Or.inl ⟨a, b⟩
    | Or.inr c => Or.inr ⟨a, c⟩

-- Ejercicio 14.1

theorem and_to_or {A B : Prop} : A ∧ B → A ∨ B :=
  sorry

theorem or_idem {A : Prop} : A ∨ A → A :=
  sorry

theorem non_contradiction {A : Prop} : ¬(A ∧ ¬A) :=
  sorry

theorem and_assoc_right {A B C : Prop} : (A ∧ B) ∧ C → A ∧ (B ∧ C) :=
  sorry

-- Ejercicio 14.2

theorem const {A B : Prop} : A → B → A :=
  sorry

theorem flip_args {A B C : Prop} : (A → B → C) → (B → A → C) :=
  sorry

theorem share {A B C : Prop} : (A → B → C) → (A → B) → A → C :=
  sorry

-- Ejercicio 14.3

theorem distribute_converse {A B C : Prop} : (A ∧ B) ∨ (A ∧ C) → A ∧ (B ∨ C) :=
  sorry

theorem distribute_iff {A B C : Prop} : A ∧ (B ∨ C) ↔ (A ∧ B) ∨ (A ∧ C) :=
  sorry

-- Ejercicio 14.4

theorem de_morgan {A B : Prop} : ¬(A ∨ B) ↔ ¬A ∧ ¬B :=
  sorry

theorem de_morgan_weak {A B : Prop} : ¬A ∨ ¬B → ¬(A ∧ B) :=
  sorry

-- Ejercicio 14.5

theorem iff_refl {A : Prop} : A ↔ A :=
  sorry

theorem iff_symm {A B : Prop} : (A ↔ B) → (B ↔ A) :=
  sorry

theorem iff_trans {A B C : Prop} : (A ↔ B) → (B ↔ C) → (A ↔ C) :=
  sorry

theorem iff_as_and {A B : Prop} : (A ↔ B) ↔ (A → B) ∧ (B → A) :=
  sorry

-- Ejercicio 14.6

def ExclusiveOr (A B : Prop) : Prop :=
  (A ∧ ¬B) ∨ (B ∧ ¬A)

theorem xor_swap {A B : Prop} : ExclusiveOr A B → ExclusiveOr B A :=
  sorry

theorem xor_to_or {A B : Prop} : ExclusiveOr A B → A ∨ B :=
  sorry

theorem xor_not_iff {A B : Prop} : ExclusiveOr A B → ¬(A ↔ B) :=
  sorry

-- Ejercicio 14.7

theorem not_not_map {A B : Prop} (f : A → B) (nnA : ¬¬A) : ¬¬B :=
  sorry

theorem not_not_dne {A : Prop} : ¬¬(¬¬A → A) :=
  sorry

-- Ejercicio 14.8

theorem em_from_peirce {A : Prop}
    (peirce : ((A ∨ ¬A → False) → A ∨ ¬A) → A ∨ ¬A) : A ∨ ¬A :=
  sorry

theorem peirce_from_dne {A B : Prop} (dne : ¬¬A → A) (f : (A → B) → A) : A :=
  sorry

theorem de_morgan_classical {A B : Prop} (em : A ∨ ¬A) (notAnd : ¬(A ∧ B)) : ¬A ∨ ¬B :=
  sorry

theorem implies_to_or {A B : Prop} (em : A ∨ ¬A) (f : A → B) : ¬A ∨ B :=
  sorry

theorem contrapositive_converse {A B : Prop} (dne : ¬¬B → B) (f : ¬B → ¬A) (a : A) : B :=
  sorry

-- Ejercicio 14.9

theorem q1 {A B : Prop} : (¬A ∨ B) → (A → B) :=
  sorry

theorem q2 {A B : Prop} : (A → B) → (¬A ∨ B) :=
  sorry

theorem q3 {A B : Prop} : ¬¬(A ∧ B) → ¬¬A ∧ ¬¬B :=
  sorry

theorem q4 {A B : Prop} : (¬B → ¬A) → (A → B) :=
  sorry

theorem q5 {A B : Prop} : (¬B → ¬A) → (A → ¬¬B) :=
  sorry

theorem q6 {A B : Prop} : ¬(A → B) → ¬B :=
  sorry

end CH
