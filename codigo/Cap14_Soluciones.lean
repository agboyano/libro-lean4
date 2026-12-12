-- Capítulo 14 — Soluciones de los ejercicios
-- Comprobar con:  lake lean Cap14_Soluciones.lean   (desde la carpeta codigo/)
-- Requiere la toolchain leanprover/lean4:v4.36.0.
-- El archivo repite los teoremas del capítulo que los ejercicios necesitan.
-- No contiene tácticas ni `sorry` sin comentar.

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

theorem distribute {A B C : Prop} : A ∧ (B ∨ C) → (A ∧ B) ∨ (A ∧ C) :=
  fun ⟨a, s⟩ =>
    match s with
    | Or.inl b => Or.inl ⟨a, b⟩
    | Or.inr c => Or.inr ⟨a, c⟩

-- Ejercicio 14.1

theorem and_to_or {A B : Prop} : A ∧ B → A ∨ B :=
  fun p => Or.inl p.1

-- La otra prueba:
example (A B : Prop) : A ∧ B → A ∨ B :=
  fun p => Or.inr p.2

theorem or_idem {A : Prop} : A ∨ A → A :=
  fun s =>
    match s with
    | Or.inl a => a
    | Or.inr a => a

theorem non_contradiction {A : Prop} : ¬(A ∧ ¬A) :=
  fun ⟨a, notA⟩ => notA a

theorem and_assoc_right {A B C : Prop} : (A ∧ B) ∧ C → A ∧ (B ∧ C) :=
  fun ⟨⟨a, b⟩, c⟩ => ⟨a, b, c⟩

-- Con proyecciones:
example (A B C : Prop) : (A ∧ B) ∧ C → A ∧ (B ∧ C) :=
  fun p => ⟨p.1.1, p.1.2, p.2⟩

-- Ejercicio 14.2

theorem const {A B : Prop} : A → B → A :=
  fun a _ => a

theorem flip_args {A B C : Prop} : (A → B → C) → (B → A → C) :=
  fun f b a => f a b

theorem share {A B C : Prop} : (A → B → C) → (A → B) → A → C :=
  fun f g a => f a (g a)

-- Ejercicio 14.3

theorem distribute_converse {A B C : Prop} : (A ∧ B) ∨ (A ∧ C) → A ∧ (B ∨ C) :=
  fun s =>
    match s with
    | Or.inl ⟨a, b⟩ => ⟨a, Or.inl b⟩
    | Or.inr ⟨a, c⟩ => ⟨a, Or.inr c⟩

theorem distribute_iff {A B C : Prop} : A ∧ (B ∨ C) ↔ (A ∧ B) ∨ (A ∧ C) :=
  ⟨distribute, distribute_converse⟩

#check and_or_left
-- and_or_left {a b c : Prop} : a ∧ (b ∨ c) ↔ a ∧ b ∨ a ∧ c

-- Ejercicio 14.4

theorem de_morgan {A B : Prop} : ¬(A ∨ B) ↔ ¬A ∧ ¬B :=
  Iff.intro
    (fun notOr => ⟨fun a => notOr (Or.inl a), fun b => notOr (Or.inr b)⟩)
    (fun ⟨notA, notB⟩ s =>
      match s with
      | Or.inl a => notA a
      | Or.inr b => notB b)

theorem de_morgan_weak {A B : Prop} : ¬A ∨ ¬B → ¬(A ∧ B) :=
  fun s ⟨a, b⟩ =>
    match s with
    | Or.inl notA => notA a
    | Or.inr notB => notB b

#check not_or
-- not_or {p q : Prop} : ¬(p ∨ q) ↔ ¬p ∧ ¬q

-- Ejercicio 14.5

theorem iff_refl {A : Prop} : A ↔ A :=
  ⟨fun a => a, fun a => a⟩

theorem iff_symm {A B : Prop} : (A ↔ B) → (B ↔ A) :=
  fun h => ⟨h.mpr, h.mp⟩

theorem iff_trans {A B C : Prop} : (A ↔ B) → (B ↔ C) → (A ↔ C) :=
  fun h₁ h₂ => ⟨compose h₁.mp h₂.mp, compose h₂.mpr h₁.mpr⟩

theorem iff_as_and {A B : Prop} : (A ↔ B) ↔ (A → B) ∧ (B → A) :=
  ⟨fun h => ⟨h.mp, h.mpr⟩, fun p => ⟨p.1, p.2⟩⟩

-- Ejercicio 14.6

def ExclusiveOr (A B : Prop) : Prop :=
  (A ∧ ¬B) ∨ (B ∧ ¬A)

theorem xor_swap {A B : Prop} : ExclusiveOr A B → ExclusiveOr B A :=
  fun x => or_swap x

theorem xor_to_or {A B : Prop} : ExclusiveOr A B → A ∨ B :=
  fun x =>
    match x with
    | Or.inl p => Or.inl p.1
    | Or.inr p => Or.inr p.1

theorem xor_not_iff {A B : Prop} : ExclusiveOr A B → ¬(A ↔ B) :=
  fun x h =>
    match x with
    | Or.inl ⟨a, notB⟩ => notB (h.mp a)
    | Or.inr ⟨b, notA⟩ => notA (h.mpr b)

-- Ejercicio 14.7

theorem not_not_map {A B : Prop} (f : A → B) (nnA : ¬¬A) : ¬¬B :=
  contrapositive (contrapositive f) nnA

-- Desplegada:
example (A B : Prop) (f : A → B) (nnA : ¬¬A) : ¬¬B :=
  fun notB => nnA (fun a => notB (f a))

theorem not_not_dne {A : Prop} : ¬¬(¬¬A → A) :=
  fun k => k (fun nnA => absurd (nnA (fun a => k (fun _ => a))))

-- Ejercicio 14.8

theorem em_from_peirce {A : Prop}
    (peirce : ((A ∨ ¬A → False) → A ∨ ¬A) → A ∨ ¬A) : A ∨ ¬A :=
  peirce (fun k => Or.inr (fun a => k (Or.inl a)))

theorem peirce_from_dne {A B : Prop} (dne : ¬¬A → A) (f : (A → B) → A) : A :=
  dne (fun notA => notA (f (fun a => absurd (notA a))))

theorem de_morgan_classical {A B : Prop} (em : A ∨ ¬A) (notAnd : ¬(A ∧ B)) : ¬A ∨ ¬B :=
  match em with
  | Or.inl a => Or.inr (fun b => notAnd ⟨a, b⟩)
  | Or.inr notA => Or.inl notA

theorem implies_to_or {A B : Prop} (em : A ∨ ¬A) (f : A → B) : ¬A ∨ B :=
  match em with
  | Or.inl a => Or.inr (f a)
  | Or.inr notA => Or.inl notA

theorem contrapositive_converse {A B : Prop} (dne : ¬¬B → B) (f : ¬B → ¬A) (a : A) : B :=
  dne (fun notB => f notB a)

-- Ejercicio 14.9

theorem q1 {A B : Prop} : (¬A ∨ B) → (A → B) :=
  fun s a =>
    match s with
    | Or.inl notA => absurd (notA a)
    | Or.inr b => b

theorem q3 {A B : Prop} : ¬¬(A ∧ B) → ¬¬A ∧ ¬¬B :=
  fun nn => ⟨fun notA => nn (fun p => notA p.1), fun notB => nn (fun p => notB p.2)⟩

theorem q5 {A B : Prop} : (¬B → ¬A) → (A → ¬¬B) :=
  fun f a notB => f notB a

theorem q6 {A B : Prop} : ¬(A → B) → ¬B :=
  fun h b => h (fun _ => b)

-- q2 no se puede demostrar: es `implies_to_or` sin el oráculo.
-- theorem q2 {A B : Prop} : (A → B) → (¬A ∨ B) :=
--   sorry

-- q4 no se puede demostrar: es `contrapositive_converse` sin el oráculo.
-- theorem q4 {A B : Prop} : (¬B → ¬A) → (A → B) :=
--   sorry

end CH
