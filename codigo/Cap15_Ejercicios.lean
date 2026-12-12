-- Capítulo 15 — Ejercicios
-- En los ejercicios de predicción, escribe tu respuesta en un comentario ANTES de
-- ejecutar  lake lean Cap15_Ejercicios.lean  (desde la carpeta codigo/).
-- Cada `sorry` ocupa el lugar de una prueba; mientras queden, Lean avisa con
--   warning: declaration uses `sorry`
-- Dos bloques están comentados porque Lean los rechaza (ejercicios 15.3 y 15.7):
-- van tras la marca ERROR ESPERADO.
-- En el ejercicio 15.4, dos de los siete `sorry` no se pueden sustituir por `rfl`:
-- al terminar, esos dos ejemplos deben quedar comentados.

universe u v

-- Del capítulo (sección 15.4)

structure Checked (P : Prop) where
  value : Nat
  ok : P

-- --- Ejercicio 15.1 ---

#check Bool
#check List Bool
#check Bool → Type
#check List (Type → Type)
#check Type 3
#check Prop → Prop
#check Nat × Prop
#check List (List Type)

-- --- Ejercicio 15.2 ---

section
variable (α : Type u) (β : Type v) (P : Prop)

#check α → List β
#check Option (α × β)
#check List (α → Type)
#check P → α
#check α → Prop
#check α → P
end

-- --- Ejercicio 15.3 ---

structure Tagged (α : Type u) where
  tag : String
  item : α

#check Tagged
#check Tagged Nat
#check Tagged Type
#check Tagged (Tagged Prop)

-- ERROR ESPERADO: descomenta, lee el mensaje y corrige.
-- inductive TypeTree : Type where
--   | leaf (α : Type)
--   | node (left right : TypeTree)

-- --- Ejercicio 15.4 ---

example (A : Prop) (a : A) : (Or.inl a : A ∨ A) = Or.inr a := sorry

example (A B : Prop) (f g : A → B) : f = g := sorry

example (b1 b2 : Bool) : b1 = b2 := sorry

example (P : Prop) (h1 h2 : P) : (⟨7, h1⟩ : Checked P) = ⟨7, h2⟩ := sorry

example (α : Type) (x : α) : (Sum.inl x : α ⊕ α) = Sum.inr x := sorry

example (A : Prop) (h1 h2 : ¬¬A) : h1 = h2 := sorry

example : (trivial : True) = True.intro := sorry

-- --- Ejercicio 15.5 ---

#check (A : Prop) → A ∨ ¬A
#check (α : Type) → List α → Nat
#check (A : Prop) → Prop
#check (n : Nat) → Type
#check (A : Prop) → (B : Prop) → (A → B) → B
#check (f : Nat → Nat) → f = f

-- --- Ejercicio 15.6 ---

def AndEnc (A B : Prop) : Prop := (C : Prop) → (A → B → C) → C

def FalseEnc : Prop := (C : Prop) → C

theorem AndEnc.intro {A B : Prop} (a : A) (b : B) : AndEnc A B :=
  sorry

theorem AndEnc.left {A B : Prop} (p : AndEnc A B) : A :=
  sorry

theorem AndEnc.right {A B : Prop} (p : AndEnc A B) : B :=
  sorry

theorem and_enc_iff {A B : Prop} : AndEnc A B ↔ A ∧ B :=
  sorry

theorem false_enc_iff : FalseEnc ↔ False :=
  sorry

def PairEnc (α β : Type) := (γ : Type) → (α → β → γ) → γ

-- --- Ejercicio 15.7 ---

def fromFalse (h : False) : Nat := nomatch h

def ignoring (A B : Prop) (_ : A ∨ B) : Nat := 0

theorem toProp (A B : Prop) (s : A ∨ B) : B ∨ A :=
  match s with
  | Or.inl a => Or.inr a
  | Or.inr b => Or.inl b

-- ERROR ESPERADO: recursor `Or.casesOn` can only eliminate into `Prop`
-- def whichSide (A B : Prop) (s : A ∨ B) : Nat :=
--   match s with
--   | Or.inl _ => 0
--   | Or.inr _ => 1

-- --- Ejercicio 15.8 ---

#check 3 == 4
#check 3 < 4
#check !true
#check ¬True
#check true || false
#check (true || false : Prop)

example (b : Bool) : (b && !b) = false :=
  sorry
