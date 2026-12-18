-- Capítulo 19 — Del término a la táctica
-- Ejecutar con:  lake lean Cap19.lean   (desde la carpeta codigo/; muestra la salida
--                de #print, #check y show_term). `lake build` lo compila con los demás.
-- Requiere la toolchain leanprover/lean4:v4.36.0 (archivo lean-toolchain).
--
-- No importa ningún otro capítulo. Los ejemplos de la Parte I van, como en el
-- capítulo 14, dentro de `namespace CH`.
-- Los bloques que fallan a propósito van comentados, tras la marca
-- ERROR ESPERADO y el mensaje real del compilador.
-- Los estados de prueba que el texto muestra se obtienen con
-- revision/cap19-estados.lean.

-- --- Motivación ---

example {A : Prop} : ¬¬(A ∨ ¬A) :=
  fun k => k (Or.inr (fun a => k (Or.inl a)))

-- --- 19.1 El estado de prueba: metas e hipótesis ---

namespace CH

theorem swap {A B : Prop} : A ∧ B → B ∧ A := by
  intro p
  constructor
  · exact p.2
  · exact p.1

end CH

#print CH.swap
-- theorem CH.swap : ∀ {A B : Prop}, A ∧ B → B ∧ A :=
-- fun {A B} p => ⟨p.right, p.left⟩

-- ERROR ESPERADO
-- example {A B : Prop} : A ∧ B → B ∧ A := by
--   intro p
--   constructor
--   exact p.2
--
-- Pruebas.lean:1:40: error: unsolved goals
-- case right
-- A B : Prop
-- p : A ∧ B
-- ⊢ A

-- --- 19.2 `intro`, `exact`, `apply`, `assumption` ---

example (A B : Prop) : A → B → A := by
  intro a
  intro b
  exact a

example (A B : Prop) : A → B → A := by
  intro a _
  exact a

namespace CH

theorem modus_ponens {A B : Prop} (f : A → B) (a : A) : B := by
  apply f
  exact a

theorem compose {A B C : Prop} (f : A → B) (g : B → C) : A → C := by
  intro a
  apply g
  apply f
  exact a

end CH

example {A B C : Prop} (f : A → B) (g : B → C) : A → C := by
  intro a
  exact g (f a)

-- ERROR ESPERADO
-- example (A B : Prop) (f : A → B) (b : B) : A := by
--   apply f
--
-- Pruebas.lean:2:2: error: Tactic `apply` failed: could not unify the conclusion of `f`
--   B
-- with the goal
--   A
--
-- Note: The full type of `f` is
--   A → B
--
-- A B : Prop
-- f : A → B
-- b : B
-- ⊢ A

example {A B C : Prop} (f : A → B) (g : B → C) : A → C := by
  intro a
  apply g
  apply f
  assumption

-- ERROR ESPERADO
-- example (A B : Prop) (a : A) : B := by
--   assumption
--
-- Pruebas.lean:2:2: error: Tactic `assumption` failed
--
-- A B : Prop
-- a : A
-- ⊢ B

-- --- 19.3 `constructor`, `·`; `And` e `Iff` ---

example (A B : Prop) (a : A) (b : B) : A ∧ B := by
  constructor
  · exact a
  · exact b

example (A B : Prop) (a : A) (b : B) : A ∧ B := by
  constructor
  case right => exact b
  case left => exact a

example (A B : Prop) (a : A) (b : B) : A ∧ B := by
  constructor <;> assumption

example (A B : Prop) (a : A) (b : B) : A ∧ B := by
  apply And.intro
  · exact a
  · exact b

namespace CH

theorem curry_iff {A B C : Prop} : (A ∧ B → C) ↔ (A → B → C) := by
  constructor
  · intro f a b
    apply f
    constructor
    · exact a
    · exact b
  · intro g p
    apply g
    · exact p.1
    · exact p.2

end CH

example : True := by
  constructor

example : True := by
  trivial

-- --- 19.4 `cases … with`, `rcases`, `obtain`; `left`, `right` ---

example (A B : Prop) (a : A) : A ∨ B := by
  left
  exact a

example (A B : Prop) (b : B) : A ∨ B := by
  right
  exact b

namespace CH

theorem or_swap {A B : Prop} : A ∨ B → B ∨ A := by
  intro s
  cases s with
  | inl a =>
    right
    exact a
  | inr b =>
    left
    exact b

end CH

-- ERROR ESPERADO
-- example {A B : Prop} : A ∨ B → B ∨ A := by
--   intro s
--   cases s with
--   | inl a =>
--     right
--     exact a
--
-- Pruebas.lean:3:2: error: Alternative `inr` has not been provided

example {A B : Prop} : A ∧ B → B ∧ A := by
  intro p
  cases p with
  | intro a b =>
    constructor
    · exact b
    · exact a

example {A B : Prop} : A ∨ B → B ∨ A := by
  intro s
  cases s
  · right
    assumption
  · left
    assumption

example {A B : Prop} : A ∧ B → B ∧ A := by
  intro p
  obtain ⟨a, b⟩ := p
  constructor
  · exact b
  · exact a

example {A B : Prop} : A ∨ B → B ∨ A := by
  intro s
  obtain a | b := s
  · right
    exact a
  · left
    exact b

example (A B C : Prop) (h : (A ∧ B) ∨ C) : B ∨ C := by
  rcases h with ⟨_, b⟩ | c
  · left
    exact b
  · right
    exact c

example {A B : Prop} : A ∧ B → B ∧ A := by
  intro ⟨a, b⟩
  constructor
  · exact b
  · exact a

namespace CH

theorem distribute {A B C : Prop} : A ∧ (B ∨ C) → (A ∧ B) ∨ (A ∧ C) := by
  intro ⟨a, s⟩
  cases s with
  | inl b =>
    left
    constructor
    · exact a
    · exact b
  | inr c =>
    right
    constructor
    · exact a
    · exact c

end CH

-- --- 19.5 `exfalso`, `contradiction`; negación ---

namespace CH

theorem contrapositive {A B : Prop} (f : A → B) (notB : ¬B) : ¬A := by
  intro a
  apply notB
  apply f
  exact a

theorem absurd {A : Prop} : False → A := by
  intro h
  contradiction

end CH

example {A : Prop} : False → A := by
  intro h
  cases h

example {A B : Prop} (a : A) (notA : ¬A) : B := by
  exfalso
  apply notA
  exact a

example {A B : Prop} (a : A) (notA : ¬A) : B := by
  contradiction

namespace CH

theorem disjunctive_syllogism {A B : Prop} (s : A ∨ B) (notA : ¬A) : B := by
  cases s with
  | inl a => contradiction
  | inr b => exact b

theorem not_not_excluded_middle {A : Prop} : ¬¬(A ∨ ¬A) := by
  intro k
  apply k
  right
  intro a
  apply k
  left
  exact a

end CH

-- --- 19.6 `∀` y `∃` con tácticas ---

theorem add_zero_all : ∀ n : Nat, n + 0 = n := by
  intro n
  exact rfl

theorem all_imp {α : Type} {p q : α → Prop} :
    (∀ x, p x → q x) → (∀ x, p x) → ∀ x, q x := by
  intro hpq hp x
  apply hpq
  apply hp

example {α : Type} {p q : α → Prop} :
    (∀ x, p x → q x) → (∀ x, p x) → ∀ x, q x := by
  intro hpq hp x
  exact hpq x (hp x)

theorem square_49 : ∃ n : Nat, n * n = 49 := by
  exists 7

example : ∃ n : Nat, n * n = 49 := by
  apply Exists.intro 7
  exact rfl

theorem ex_and {α : Type} {p q : α → Prop} :
    (∃ x, p x ∧ q x) → (∃ x, p x) ∧ (∃ x, q x) := by
  intro h
  obtain ⟨w, hp, hq⟩ := h
  constructor
  · exists w
  · exists w

theorem ex_not {α : Type} {p : α → Prop} : (∃ x, ¬p x) → ¬∀ x, p x := by
  intro ⟨w, hw⟩ hall
  apply hw
  apply hall

theorem not_ex_iff {α : Type} {p : α → Prop} : ¬(∃ x, p x) ↔ ∀ x, ¬p x := by
  constructor
  · intro h x hx
    apply h
    exists x
  · intro h ⟨w, hw⟩
    exact h w hw

-- ERROR ESPERADO
-- def witness (h : ∃ n : Nat, n * n = 49) : Nat := by
--   obtain ⟨w, _⟩ := h
--   exact w
--
-- Pruebas.lean:2:9: error(nested.lean.propRecLargeElim): Tactic `cases` failed with a nested error:
-- Tactic `induction` failed: recursor `Exists.casesOn` can only eliminate into `Prop`
--
-- h : ∃ n, n * n = 49
-- ⊢ Nat

-- --- 19.7 Los ocho ejemplos, con tácticas ---

namespace CH

theorem curry {A B C : Prop} : (A ∧ B → C) → (A → B → C) := by
  intro f a b
  apply f
  constructor
  · exact a
  · exact b

theorem uncurry {A B C : Prop} : (A → B → C) → (A ∧ B → C) := by
  intro g ⟨a, b⟩
  apply g
  · exact a
  · exact b

end CH

-- ERROR ESPERADO
-- theorem excluded_middle {A : Prop} : A ∨ ¬A := by
--   right
--   intro a
--
-- Pruebas.lean:1:47: error: unsolved goals
-- A : Prop
-- a : A
-- ⊢ False

-- --- 19.8 Qué construye una táctica: `show_term`, `#print` ---

example {A B : Prop} : A ∧ B → B ∧ A := by
  show_term
    intro p
    constructor
    · exact p.2
    · exact p.1
-- Try this:
--   [apply] exact fun p => ⟨p.right, p.left⟩

#print CH.compose
-- theorem CH.compose : ∀ {A B C : Prop}, (A → B) → (B → C) → A → C :=
-- fun {A B C} f g a => g (f a)

#print CH.not_not_excluded_middle
-- theorem CH.not_not_excluded_middle : ∀ {A : Prop}, ¬¬(A ∨ ¬A) :=
-- fun {A} k => k (Or.inr fun a => k (Or.inl a))

#print CH.curry_iff
-- theorem CH.curry_iff : ∀ {A B C : Prop}, A ∧ B → C ↔ A → B → C :=
-- fun {A B C} => { mp := fun f a b => f ⟨a, b⟩, mpr := fun g p => g p.left p.right }

#print CH.or_swap
-- theorem CH.or_swap : ∀ {A B : Prop}, A ∨ B → B ∨ A :=
-- fun {A B} s => Or.casesOn (motive := fun t => s = t → B ∨ A) s (fun a h => Or.inr a) (fun b h => Or.inl b) (Eq.refl s)

theorem swap_term {A B : Prop} : A ∧ B → B ∧ A :=
  fun p => ⟨p.2, p.1⟩

example {A B : Prop} : @CH.swap A B = @swap_term A B := rfl

#print CH.absurd
-- theorem CH.absurd : ∀ {A : Prop}, False → A :=
-- fun {A} h => absurd h (of_decide_eq_false (Eq.refl (decide False)))

-- --- 19.9 Mezclar términos y tácticas; `sorry` y `sorryAx` ---

example {A B : Prop} : A ∧ B → B ∧ A := by
  intro ⟨a, b⟩
  exact ⟨b, a⟩

example (A B : Prop) (a : A) (b : B) : A ∧ B :=
  ⟨a, by assumption⟩

example {A B C : Prop} (f : A → B) (g : B → C) : A → C :=
  fun a => g (by apply f; exact a)

theorem pending {A B : Prop} (a : A) (f : A → B) : B ∧ A := by
  constructor
  · sorry
  · exact a

#print axioms pending
-- 'pending' depends on axioms: [sorryAx]

#print axioms CH.swap
-- 'CH.swap' does not depend on any axioms

#check @sorryAx
-- sorryAx : (α : Sort u_1) → Bool → α
