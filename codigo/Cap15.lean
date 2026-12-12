-- Capítulo 15 — Universos: `Prop`, `Type` y `Sort`
-- Ejecutar con:  lake lean Cap15.lean   (desde la carpeta codigo/; muestra la salida
--                de #check, #print y #eval). `lake build` lo compila con los demás.
-- Requiere la toolchain leanprover/lean4:v4.36.0 (archivo lean-toolchain).
--
-- No importa ningún otro capítulo: repite el teorema `CH.swap` del capítulo 14.
-- Los bloques que fallan a propósito van comentados, tras la marca
-- ERROR ESPERADO y el mensaje real del compilador.
-- Este archivo no contiene ninguna táctica ni ningún `sorry`.

-- --- 15.1 #check Type: una torre ---

#check 5         -- 5 : Nat
#check Nat       -- Nat : Type
#check Type      -- Type : Type 1
#check Type 1    -- Type 1 : Type 2
#check Type 2    -- Type 2 : Type 3

#check Type 0    -- Type : Type 1

#check [Nat, String]    -- [Nat, String] : List Type
#check List Type        -- List Type : Type 1
#check Nat → Type       -- Nat → Type : Type 1
#check Type → Type      -- Type → Type : Type 1

structure Catalog where
  name : String
  types : List Type

#check Catalog    -- Catalog : Type 1

def basics : Catalog := ⟨"básicos", [Nat, String, Bool]⟩

#eval basics.types.length    -- 3

-- --- 15.2 Por qué no Type : Type ---

-- ERROR ESPERADO
-- example : Type := Type
--
-- Pruebas.lean:1:18: error: Type mismatch
--   Type
-- has type
--   Type 1
-- of sort `Type 2` but is expected to have type
--   Type
-- of sort `Type 1`

-- --- 15.3 Sort u, Prop y Type u; universe u ---

#check Sort 0    -- Prop : Type
#check Sort 1    -- Type : Type 1
#check Sort 2    -- Type 1 : Type 2
#check Prop      -- Prop : Type

-- ERROR ESPERADO
-- structure Catalog : Type where
--   name : String
--   types : List Type
--
-- Pruebas.lean:3:2: error: Invalid universe level for field `types`: Field has type
--   List Type
-- at universe level
--   2
-- which is not less than or equal to the structure's resulting universe level
--   1

universe u v

def idSort {α : Sort u} (x : α) : α := x

#check idSort 5          -- idSort 5 : Nat
#check idSort Nat        -- idSort Nat : Type
#check idSort Type       -- idSort Type : Type 1
#check idSort trivial    -- idSort trivial : True

#print idSort
-- def idSort.{u} : {α : Sort u} → α → α :=
-- fun {α} x => x

#check @idSort.{0}    -- @idSort : ∀ {α : Prop}, α → α
#check @idSort.{1}    -- @idSort : {α : Type} → α → α
#check @idSort.{2}    -- @idSort : {α : Type 1} → α → α

#check @Option.getD
-- @Option.getD : {α : Type u_1} → Option α → α → α

#check Function.comp
-- Function.comp.{u, v, w} {α : Sort u} {β : Sort v} {δ : Sort w} (f : β → δ) (g : α → β) : α → δ

section
variable (α : Type u) (β : Type v)

#check α → β       -- α → β : Type (max u v)
#check α × β       -- α × β : Type (max u v)
#check α ⊕ β       -- α ⊕ β : Type (max u v)
#check List α      -- List α : Type u
#check Option α    -- Option α : Type u
end

#check List    -- List.{u} (α : Type u) : Type u
#check Prod    -- Prod.{u, v} (α : Type u) (β : Type v) : Type (max u v)

structure Pair (α : Type u) (β : Type v) where
  first : α
  second : β

#check Pair             -- Pair.{u, v} (α : Type u) (β : Type v) : Type (max u v)
#check Pair Nat String  -- Pair Nat String : Type
#check Pair Nat Type    -- Pair Nat Type : Type 1

-- --- 15.4 Irrelevancia de pruebas ---

example : 2 + 2 = 4 := rfl

#check 2 + 2 = 4    -- 2 + 2 = 4 : Prop

-- ERROR ESPERADO
-- example : (Sum.inl 1 : Nat ⊕ Nat) = Sum.inr 1 := rfl
--
-- Pruebas.lean:1:49: error: Type mismatch
--   rfl
-- has type
--   ?m.11 = ?m.11
-- but is expected to have type
--   Sum.inl 1 = Sum.inr 1

example (A B : Prop) (p : A ∧ B) : (Or.inl p.1 : A ∨ B) = Or.inr p.2 := rfl

example (P : Prop) (h1 h2 : P) : h1 = h2 := rfl

namespace CH

theorem swap {A B : Prop} : A ∧ B → B ∧ A :=
  fun p => ⟨p.2, p.1⟩

end CH

example (A B : Prop) (x : A) (y : B) : CH.swap ⟨x, y⟩ = ⟨y, x⟩ := rfl

structure Checked (P : Prop) where
  value : Nat
  ok : P

example (P : Prop) (h1 h2 : P) : (⟨5, h1⟩ : Checked P) = ⟨5, h2⟩ := rfl

-- --- 15.5 Impredicatividad de Prop ---

def idType (α : Type) (x : α) : α := x

theorem idProp (A : Prop) (a : A) : A := a

#check (idType)    -- idType : (α : Type) → α → α
#check (idProp)    -- idProp : ∀ (A : Prop), A → A

#check (α : Type) → α → α    -- (α : Type) → α → α : Type 1
#check (A : Prop) → A → A    -- ∀ (A : Prop), A → A : Prop

#check (α : Type) → (x : α) → x = x      -- ∀ (α : Type) (x : α), x = x : Prop
#check (α : Type 7) → (x : α) → x = x    -- ∀ (α : Type 7) (x : α), x = x : Prop

#check idProp ((A : Prop) → A → A)
-- idProp (∀ (A : Prop), A → A) : (∀ (A : Prop), A → A) → ∀ (A : Prop), A → A

#check idProp ((A : Prop) → A → A) idProp
-- idProp (∀ (A : Prop), A → A) idProp : ∀ (A : Prop), A → A

-- ERROR ESPERADO
-- #check idType ((α : Type) → α → α) idType
--
-- Pruebas.lean:3:14: error: Application type mismatch: The argument
--   (α : Type) → α → α
-- has type
--   Type 1
-- of sort `Type 2` but is expected to have type
--   Type
-- of sort `Type 1` in the application
--   idType ((α : Type) → α → α)

section
variable (α : Sort u) (β : Sort v)

#check α → β    -- α → β : Sort (imax u v)
end

#check Nat → False     -- ∀ (a : Nat), False : Prop
#check True → False    -- True → False : Prop
#check False → Nat     -- False → Nat : Type

-- --- 15.6 Dos consecuencias: pruebas que se borran, pruebas que no se pueden mirar ---

def certified : Checked (True ∨ ¬True) := ⟨5, Classical.em True⟩

#eval certified.value    -- 5
#eval certified          -- { value := 5, ok := _ }

-- ERROR ESPERADO
-- def side {A B : Prop} (s : A ∨ B) : Bool :=
--   match s with
--   | Or.inl _ => true
--   | Or.inr _ => false
--
-- Pruebas.lean:2:2: error(nested.lean.propRecLargeElim): Tactic `cases` failed with a nested error:
-- Tactic `induction` failed: recursor `Or.casesOn` can only eliminate into `Prop`

def fromFalse (h : False) : Nat := nomatch h

def fromAnd (A B : Prop) (p : A ∧ B) : Nat :=
  match p with
  | ⟨_, _⟩ => 5

-- --- 15.7 Prop frente a Bool: primer contacto ---

#check true             -- Bool.true : Bool
#check True             -- True : Prop
#check Bool             -- Bool : Type
#check true && false    -- true && false : Bool
#check True ∧ False     -- True ∧ False : Prop
#eval true && false     -- false

example (b : Bool) : (b || !b) = true :=
  match b with
  | true => rfl
  | false => rfl

#check (true : Prop)    -- true = true : Prop

#eval 2 < 3    -- true

-- ERROR ESPERADO
-- #eval (fun (n : Nat) => n) = (fun n => n + 0)
--
-- Pruebas.lean:1:0: error: failed to synthesize
--   Decidable ((fun n => n) = fun n => n + 0)

-- --- 15.8 La teoría de Lean en un párrafo; el kernel ---

set_option pp.explicit true in
#print CH.swap
-- theorem CH.swap : ∀ {A B : Prop}, And A B → And B A :=
-- fun {A B} p => @And.intro B A (@And.right A B p) (@And.left A B p)
