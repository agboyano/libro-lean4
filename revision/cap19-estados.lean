-- Capítulo 19 — estados de prueba que muestra el texto.
-- Archivo de trabajo; no forma parte del libro ni de `lake build`.
-- Ejecutar con:  lean revision/cap19-estados.lean
-- Cada `trace_state` imprime el estado en ese punto (lo que el lector ve en el Infoview,
-- sin el encabezado «N goals»).

-- 19.1: swap
example {A B : Prop} : A ∧ B → B ∧ A := by
  trace_state
  intro p
  trace_state
  constructor
  trace_state
  · trace_state
    exact p.2
  · exact p.1

-- 19.2: A → B → A
example (A B : Prop) : A → B → A := by
  intro a
  trace_state
  intro b
  trace_state
  exact a

-- 19.2: modus_ponens
example {A B : Prop} (f : A → B) (a : A) : B := by
  trace_state
  apply f
  trace_state
  exact a

-- 19.2: compose
example {A B C : Prop} (f : A → B) (g : B → C) : A → C := by
  intro a
  trace_state
  apply g
  trace_state
  apply f
  trace_state
  exact a

-- 19.3: curry_iff
example {A B C : Prop} : (A ∧ B → C) ↔ (A → B → C) := by
  constructor
  trace_state
  · intro f a b
    trace_state
    apply f
    trace_state
    constructor
    · exact a
    · exact b
  · intro g p
    trace_state
    apply g
    trace_state
    · exact p.1
    · exact p.2

-- 19.4: left
example (A B : Prop) (a : A) : A ∨ B := by
  left
  trace_state
  exact a

-- 19.4: or_swap
example {A B : Prop} : A ∨ B → B ∨ A := by
  intro s
  trace_state
  cases s with
  | inl a =>
    trace_state
    right
    trace_state
    exact a
  | inr b =>
    trace_state
    left
    exact b

-- 19.4: cases sobre And
example {A B : Prop} : A ∧ B → B ∧ A := by
  intro p
  cases p with
  | intro a b =>
    trace_state
    constructor
    · exact b
    · exact a

-- 19.4: cases sin nombres
example {A B : Prop} : A ∨ B → B ∨ A := by
  intro s
  cases s
  trace_state
  · right
    assumption
  · left
    assumption

-- 19.4: obtain
example {A B : Prop} : A ∧ B → B ∧ A := by
  intro p
  obtain ⟨a, b⟩ := p
  trace_state
  constructor
  · exact b
  · exact a

-- 19.4: rcases
example (A B C : Prop) (h : (A ∧ B) ∨ C) : B ∨ C := by
  rcases h with ⟨_, b⟩ | c
  trace_state
  · left
    exact b
  · right
    exact c

-- 19.4: distribute
example {A B C : Prop} : A ∧ (B ∨ C) → (A ∧ B) ∨ (A ∧ C) := by
  intro ⟨a, s⟩
  trace_state
  cases s with
  | inl b =>
    left
    trace_state
    constructor
    · exact a
    · exact b
  | inr c =>
    right
    constructor
    · exact a
    · exact c

-- 19.5: contrapositive
example {A B : Prop} (f : A → B) (notB : ¬B) : ¬A := by
  trace_state
  intro a
  trace_state
  apply notB
  trace_state
  apply f
  exact a

-- 19.5: exfalso
example {A B : Prop} (a : A) (notA : ¬A) : B := by
  exfalso
  trace_state
  apply notA
  trace_state
  exact a

-- 19.5: not_not_excluded_middle
example {A : Prop} : ¬¬(A ∨ ¬A) := by
  intro k
  trace_state
  apply k
  trace_state
  right
  trace_state
  intro a
  trace_state
  apply k
  left
  exact a

-- 19.6
example : ∀ n : Nat, n + 0 = n := by
  intro n
  trace_state
  exact rfl

example {α : Type} {p q : α → Prop} :
    (∀ x, p x → q x) → (∀ x, p x) → ∀ x, q x := by
  intro hpq hp x
  trace_state
  apply hpq
  trace_state
  apply hp

example : ∃ n : Nat, n * n = 49 := by
  apply Exists.intro 7
  trace_state
  exact rfl

example {α : Type} {p q : α → Prop} :
    (∃ x, p x ∧ q x) → (∃ x, p x) ∧ (∃ x, q x) := by
  intro h
  obtain ⟨w, hp, hq⟩ := h
  trace_state
  constructor
  · trace_state
    exists w
  · exists w

example {α : Type} {p : α → Prop} : (∃ x, ¬p x) → ¬∀ x, p x := by
  intro ⟨w, hw⟩ hall
  trace_state
  apply hw
  trace_state
  apply hall

-- 19.7: excluded_middle, los dos intentos
example {A : Prop} : A ∨ ¬A := by
  left
  trace_state
  sorry

example {A : Prop} : A ∨ ¬A := by
  right
  trace_state
  intro a
  trace_state
  sorry

-- 19.9: pending
example {A B : Prop} (a : A) (f : A → B) : B ∧ A := by
  constructor
  · trace_state
    sorry
  · exact a

-- Solución 19.1
example (A B C : Prop) : (A → B) ∧ (A → C) → A → B ∧ C := by
  intro h
  trace_state
  intro a
  trace_state
  constructor
  trace_state
  · apply h.1
    trace_state
    exact a
  · apply h.2
    trace_state
    exact a

-- Solución 19.8
example (A : Prop) : ¬¬(¬¬A → A) := by
  intro h
  apply h
  intro nnA
  trace_state
  exfalso
  apply nnA
  intro a
  trace_state
  apply h
  intro _
  exact a

example (peirce : ∀ P Q : Prop, ((P → Q) → P) → P) (A : Prop) : A ∨ ¬A := by
  apply peirce (A ∨ ¬A) False
  trace_state
  intro k
  right
  intro a
  apply k
  left
  exact a
