-- Capítulo 15 — Soluciones de los ejercicios
-- Ejecutar con:  lake lean Cap15_Soluciones.lean   (desde la carpeta codigo/)
-- Requiere la toolchain leanprover/lean4:v4.36.0.
-- Los bloques que fallan a propósito van comentados, tras la marca ERROR ESPERADO
-- y el mensaje real del compilador. Sin tácticas y sin `sorry`.

universe u v

-- Del capítulo (sección 15.4)

structure Checked (P : Prop) where
  value : Nat
  ok : P

-- --- Ejercicio 15.1 ---

#check Bool                    -- Bool : Type
#check List Bool               -- List Bool : Type
#check Bool → Type             -- Bool → Type : Type 1
#check List (Type → Type)      -- List (Type → Type) : Type 1
#check Type 3                  -- Type 3 : Type 4
#check Prop → Prop             -- Prop → Prop : Type
#check Nat × Prop              -- Nat × Prop : Type
#check List (List Type)        -- List (List Type) : Type 1

-- --- Ejercicio 15.2 ---

section
variable (α : Type u) (β : Type v) (P : Prop)

#check α → List β        -- α → List β : Type (max u v)
#check Option (α × β)    -- Option (α × β) : Type (max v u)
#check List (α → Type)   -- List (α → Type) : Type (max 1 u)
#check P → α             -- P → α : Type u
#check α → Prop          -- α → Prop : Type u
#check α → P             -- ∀ (a : α), P : Prop
end

-- --- Ejercicio 15.3 ---

structure Tagged (α : Type u) where
  tag : String
  item : α

#check Tagged                  -- Tagged.{u} (α : Type u) : Type u
#check Tagged Nat              -- Tagged Nat : Type
#check Tagged Type             -- Tagged Type : Type 1
#check Tagged (Tagged Prop)    -- Tagged (Tagged Prop) : Type

-- ERROR ESPERADO (el de la declaración del enunciado)
-- Pruebas.lean:2:2: error: Invalid universe level in constructor `TypeTree.leaf`: Parameter `α` has type
--   Type
-- at universe level
--   2
-- which is not less than or equal to the inductive type's resulting universe level
--   1

inductive TypeTree : Type 1 where
  | leaf (α : Type)
  | node (left right : TypeTree)

inductive TypeTree2 where
  | leaf (α : Type)
  | node (left right : TypeTree2)

#check TypeTree2    -- TypeTree2 : Type 1

-- ERROR ESPERADO
-- example : Type 1 := Nat
--
-- Pruebas.lean:1:20: error: Type mismatch
--   Nat
-- has type
--   Type
-- of sort `Type 1` but is expected to have type
--   Type 1
-- of sort `Type 2`

-- --- Ejercicio 15.4 ---

example (A : Prop) (a : A) : (Or.inl a : A ∨ A) = Or.inr a := rfl

example (A B : Prop) (f g : A → B) : f = g := rfl

example (P : Prop) (h1 h2 : P) : (⟨7, h1⟩ : Checked P) = ⟨7, h2⟩ := rfl

example (A : Prop) (h1 h2 : ¬¬A) : h1 = h2 := rfl

example : (trivial : True) = True.intro := rfl

-- ERROR ESPERADO
-- example (b1 b2 : Bool) : b1 = b2 := rfl
--
-- example (α : Type) (x : α) : (Sum.inl x : α ⊕ α) = Sum.inr x := rfl
--
-- Pruebas.lean:1:36: error: Type mismatch
--   rfl
-- has type
--   ?m.3 = ?m.3
-- but is expected to have type
--   b1 = b2

-- --- Ejercicio 15.5 ---

#check (A : Prop) → A ∨ ¬A
-- ∀ (A : Prop), A ∨ ¬A : Prop

#check (α : Type) → List α → Nat
-- (α : Type) → List α → Nat : Type 1

#check (A : Prop) → Prop
-- Prop → Prop : Type

#check (n : Nat) → Type
-- Nat → Type : Type 1

#check (A : Prop) → (B : Prop) → (A → B) → B
-- ∀ (A B : Prop), (A → B) → B : Prop

#check (f : Nat → Nat) → f = f
-- ∀ (f : Nat → Nat), f = f : Prop

-- --- Ejercicio 15.6 ---

def AndEnc (A B : Prop) : Prop := (C : Prop) → (A → B → C) → C

def FalseEnc : Prop := (C : Prop) → C

theorem AndEnc.intro {A B : Prop} (a : A) (b : B) : AndEnc A B :=
  fun _ f => f a b

theorem AndEnc.left {A B : Prop} (p : AndEnc A B) : A :=
  p A (fun a _ => a)

theorem AndEnc.right {A B : Prop} (p : AndEnc A B) : B :=
  p B (fun _ b => b)

theorem and_enc_iff {A B : Prop} : AndEnc A B ↔ A ∧ B :=
  ⟨fun p => ⟨p.left, p.right⟩, fun ⟨a, b⟩ => AndEnc.intro a b⟩

theorem false_enc_iff : FalseEnc ↔ False :=
  ⟨fun h => h False, fun h _ => False.elim h⟩

def OrEnc (A B : Prop) : Prop := (C : Prop) → (A → C) → (B → C) → C

theorem OrEnc.inl {A B : Prop} (a : A) : OrEnc A B :=
  fun _ f _ => f a

theorem OrEnc.inr {A B : Prop} (b : B) : OrEnc A B :=
  fun _ _ g => g b

theorem or_enc_iff {A B : Prop} : OrEnc A B ↔ A ∨ B :=
  ⟨fun s => s (A ∨ B) Or.inl Or.inr, fun s _ f g => s.elim f g⟩

def PairEnc (α β : Type) := (γ : Type) → (α → β → γ) → γ

#check PairEnc Nat String    -- PairEnc Nat String : Type 1
#check Nat × String          -- Nat × String : Type

-- ERROR ESPERADO
-- #check PairEnc (PairEnc Nat String) Bool
--
-- Pruebas.lean:3:15: error: Application type mismatch: The argument
--   PairEnc Nat String
-- has type
--   Type 1
-- of sort `Type 2` but is expected to have type
--   Type
-- of sort `Type 1` in the application
--   PairEnc (PairEnc Nat String)

-- --- Ejercicio 15.7 ---

-- ERROR ESPERADO
-- def whichSide (A B : Prop) (s : A ∨ B) : Nat :=
--   match s with
--   | Or.inl _ => 0
--   | Or.inr _ => 1
--
-- Pruebas.lean:2:2: error(nested.lean.propRecLargeElim): Tactic `cases` failed with a nested error:
-- Tactic `induction` failed: recursor `Or.casesOn` can only eliminate into `Prop`

example : (Or.inl trivial : True ∨ True) = Or.inr trivial := rfl

-- --- Ejercicio 15.8 ---

#check 3 == 4                    -- 3 == 4 : Bool
#check 3 < 4                     -- 3 < 4 : Prop
#check !true                     -- !true : Bool
#check ¬True                     -- ¬True : Prop
#check true || false             -- true || false : Bool
#check (true || false : Prop)    -- (true || false) = true : Prop

example (b : Bool) : (b && !b) = false :=
  match b with
  | true => rfl
  | false => rfl
