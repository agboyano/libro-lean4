-- Capítulo 16 — Tipos función dependientes y `∀`
-- Ejecutar con:  lake lean Cap16.lean   (desde la carpeta codigo/; muestra la salida
--                de #check, #print y #eval). `lake build` lo compila con los demás.
-- Requiere la toolchain leanprover/lean4:v4.36.0 (archivo lean-toolchain).
--
-- No importa ningún otro capítulo: repite, en `namespace CH`, el teorema `swap`
-- del capítulo 14 (no lo importes junto con Cap14 ni Cap15).
-- Los bloques que fallan a propósito van comentados, tras la marca
-- ERROR ESPERADO (o AVISO ESPERADO) y el mensaje real del compilador.
-- Este archivo no contiene ninguna táctica ni ningún `sorry`.

-- --- Motivación: lo que el tipo no sabe decir ---

#eval List.replicate 3 'a'          -- ['a', 'a', 'a']
#eval List.zip [1, 2, 3] ["uno"]    -- [(1, "uno")]
#eval ([] : List Nat).head?         -- none

-- --- 16.1 Familias de tipos: tipos indexados por valores ---

def Tuple (α : Type) : Nat → Type
  | 0 => Unit
  | n + 1 => α × Tuple α n

#check Tuple Nat      -- Tuple Nat : Nat → Type
#check Tuple Nat 3    -- Tuple Nat 3 : Type

def triple : Tuple Nat 3 := (1, 2, 3, ())

#eval triple.2.1    -- 2

example : Tuple Nat 3 = (Nat × Nat × Nat × Unit) := rfl

inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (head : α) (tail : Vec α n) : Vec α (n + 1)

#check Vec          -- Vec (α : Type) : Nat → Type
#check Vec Nat 3    -- Vec Nat 3 : Type
#check @Vec.nil     -- @Vec.nil : {α : Type} → Vec α 0
#check @Vec.cons    -- @Vec.cons : {α : Type} → {n : Nat} → α → Vec α n → Vec α (n + 1)

#check Vec.cons 1 (Vec.cons 2 Vec.nil)
-- Vec.cons 1 (Vec.cons 2 Vec.nil) : Vec Nat (0 + 1 + 1)

example : Vec Nat 2 := Vec.cons 1 (Vec.cons 2 Vec.nil)

-- ERROR ESPERADO
-- example : Vec Nat 3 := Vec.cons 1 (Vec.cons 2 Vec.nil)
--
-- Pruebas.lean:5:46: error: Application type mismatch: The argument
--   Vec.nil
-- has type
--   Vec ?m.11 0
-- but is expected to have type
--   Vec Nat 1
-- in the application
--   Vec.cons 2 Vec.nil

def Vec.head {α : Type} {n : Nat} : Vec α (n + 1) → α
  | .cons x _ => x

#eval (Vec.cons 1 (Vec.cons 2 Vec.nil)).head    -- 1

-- ERROR ESPERADO
-- #eval (Vec.nil : Vec Nat 0).head
--
-- Pruebas.lean:8:6: error: Application type mismatch: The argument
--   Vec.nil
-- has type
--   Vec Nat 0
-- but is expected to have type
--   Vec ?m.5 (?m.6 + 1)
-- in the application
--   Vec.nil.head

def Vec.toList {α : Type} {n : Nat} : Vec α n → List α
  | .nil => []
  | .cons x v => x :: v.toList

def Vec.map {α β : Type} {n : Nat} (f : α → β) : Vec α n → Vec β n
  | .nil => .nil
  | .cons x v => .cons (f x) (v.map f)

def Vec.zip {α β : Type} {n : Nat} : Vec α n → Vec β n → Vec (α × β) n
  | .nil, .nil => .nil
  | .cons x v, .cons y w => .cons (x, y) (v.zip w)

#eval ((Vec.cons 1 (Vec.cons 2 Vec.nil)).map (· * 10)).toList    -- [10, 20]

-- --- 16.2 Funciones dependientes: (x : α) → β x ---

def Vec.replicate {α : Type} : (n : Nat) → α → Vec α n
  | 0, _ => .nil
  | k + 1, x => .cons x (Vec.replicate k x)

#check @Vec.replicate
-- @Vec.replicate : {α : Type} → (n : Nat) → α → Vec α n

#check Vec.replicate 2 'a'    -- Vec.replicate 2 'a' : Vec Char 2
#check Vec.replicate 3 'a'    -- Vec.replicate 3 'a' : Vec Char 3

#eval (Vec.replicate 3 'a').toList    -- ['a', 'a', 'a']

#check fun (n : Nat) => Vec.replicate n 'a'
-- fun n => Vec.replicate n 'a' : (n : Nat) → Vec Char n

-- --- 16.3 → es un Π que no usa su variable ---

#check (n : Nat) → Bool    -- Nat → Bool : Type

example : ((n : Nat) → Bool) = (Nat → Bool) := rfl

-- --- 16.4 Predicados y ∀; ejemplos como términos ---

def IsZero (n : Nat) : Prop := n = 0

def Twice (n m : Nat) : Prop := m = n + n

#check (IsZero)    -- IsZero : Nat → Prop
#check (Twice)     -- Twice : Nat → Nat → Prop
#check IsZero 3    -- IsZero 3 : Prop

example : IsZero 0 := rfl
example : Twice 3 6 := rfl

def isZero (n : Nat) : Bool := n == 0

#eval isZero 3     -- false
#check IsZero 3    -- IsZero 3 : Prop

#check (n : Nat) → n + 0 = n    -- ∀ (n : Nat), n + 0 = n : Prop
#check ∀ n : Nat, n + 0 = n     -- ∀ (n : Nat), n + 0 = n : Prop

example : (∀ n : Nat, n + 0 = n) = ((n : Nat) → n + 0 = n) := rfl

theorem add_zero_all : ∀ n : Nat, n + 0 = n :=
  fun n => show n + 0 = n from rfl

#check add_zero_all 3    -- add_zero_all 3 : 3 + 0 = 3
#check add_zero_all 5    -- add_zero_all 5 : 5 + 0 = 5

example : 3 + 0 = 3 := add_zero_all 3

#check add_zero_all     -- add_zero_all (n : Nat) : n + 0 = n
#check @add_zero_all    -- add_zero_all : ∀ (n : Nat), n + 0 = n

-- AVISO ESPERADO
-- example : ∀ n : Nat, n + 0 = n := fun n => rfl
--
-- Pruebas.lean:1:38: warning: Variable name `n` is not explicitly referenced.

section
variable (α : Type) (p q : α → Prop) (r : α → α → Prop) (a : α)

#check ∀ x, p x → q a      -- ∀ (x : α), p x → q a : Prop
#check (∀ x, p x) → q a    -- (∀ (x : α), p x) → q a : Prop

#check ∀ x, ∀ y, r x y           -- ∀ (x y : α), r x y : Prop
#check ∀ x y, r x y              -- ∀ (x y : α), r x y : Prop
#check ∀ x, ∀ y, r x y → r y x   -- ∀ (x y : α), r x y → r y x : Prop
end

theorem all_imp {α : Type} {p q : α → Prop} :
    (∀ x, p x → q x) → (∀ x, p x) → ∀ x, q x :=
  fun hpq hp x => hpq x (hp x)

theorem all_and {α : Type} {p q : α → Prop} :
    (∀ x, p x ∧ q x) ↔ (∀ x, p x) ∧ (∀ x, q x) :=
  Iff.intro
    (fun h => ⟨fun x => (h x).1, fun x => (h x).2⟩)
    (fun ⟨hp, hq⟩ x => ⟨hp x, hq x⟩)

theorem all_or {α : Type} {p q : α → Prop} :
    (∀ x, p x) ∨ (∀ x, q x) → ∀ x, p x ∨ q x :=
  fun h x =>
    match h with
    | Or.inl hp => Or.inl (hp x)
    | Or.inr hq => Or.inr (hq x)

example (α : Type) (r : α → α → Prop) : (∀ x y, r x y) → ∀ y x, r x y :=
  fun h y x => h x y

example (α : Type) (p : α → Prop) (a : α) : (∀ x, ¬p x) → ¬(∀ x, p x) :=
  fun hn h => hn a (h a)

theorem refl_of_symm_trans {α : Type} {r : α → α → Prop}
    (symm : ∀ x y, r x y → r y x)
    (trans : ∀ x y z, r x y → r y z → r x z) :
    ∀ x y, r x y → r x x :=
  fun x y h =>
    have hyx : r y x := symm x y h
    trans x y x h hyx

#check @forall_imp
-- @forall_imp : ∀ {α : Sort u_1} {p q : α → Prop}, (∀ (a : α), p a → q a) → (∀ (a : α), p a) → ∀ (a : α), q a

#check @forall_and
-- @forall_and : ∀ {α : Sort u_1} {p q : α → Prop}, (∀ (x : α), p x ∧ q x) ↔ (∀ (x : α), p x) ∧ ∀ (x : α), q x

-- --- 16.5 Igualdades que se cumplen calculando: rfl con variables ---

example : ∀ n : Nat, n + 0 = n := fun _ => rfl

example : ∀ b : Bool, (true && b) = b := fun _ => rfl

example : ∀ (α : Type) (xs : List α), [] ++ xs = xs := fun _ _ => rfl

example : ∀ (α : Type) (x : α), (Vec.replicate 3 x).toList = [x, x, x] :=
  fun _ _ => rfl

-- ERROR ESPERADO
-- example : ∀ n : Nat, 0 + n = n := fun n => rfl
--
-- Pruebas.lean:1:43: error: Type mismatch
--   rfl
-- has type
--   ?m.10 = ?m.10
-- but is expected to have type
--   0 + n = n

example : 0 + 3 = 3 := rfl

example : ∀ b : Bool, (b && true) = b :=
  fun b =>
    match b with
    | true => rfl
    | false => rfl

inductive Light where
  | red | amber | green

def Light.next : Light → Light
  | .red => .green
  | .green => .amber
  | .amber => .red

theorem next_three : ∀ l : Light, l.next.next.next = l
  | .red => rfl
  | .amber => rfl
  | .green => rfl

example (α : Type) (n : Nat) (v : Vec α n) : Vec α (n + 0) := v

-- ERROR ESPERADO
-- example (α : Type) (n : Nat) (v : Vec α n) : Vec α (0 + n) := v
--
-- Pruebas.lean:5:62: error: Type mismatch
--   v
-- has type
--   Vec α n
-- but is expected to have type
--   Vec α (0 + n)

-- --- 16.6 Implícitos, ahora entendidos del todo ---

example : ({n : Nat} → Vec Nat n) = ((n : Nat) → Vec Nat n) := rfl

#check @Vec.cons
-- @Vec.cons : {α : Type} → {n : Nat} → α → Vec α n → Vec α (n + 1)

example : Vec Char 1 := Vec.cons 'a' Vec.nil
example : Vec Char 1 := @Vec.cons Char 0 'a' Vec.nil

def Vec.fill {α : Type} {n : Nat} (x : α) : Vec α n :=
  Vec.replicate n x

#eval (Vec.fill 'a' : Vec Char 3).toList    -- ['a', 'a', 'a']

-- ERROR ESPERADO
-- #eval (Vec.fill 'a').toList
--
-- Pruebas.lean:16:6: error: don't know how to synthesize implicit argument `n`
--   @Vec.toList Char ?m.5 (Vec.fill 'a')
-- context:
-- ⊢ Nat

namespace CH

theorem swap {A B : Prop} : A ∧ B → B ∧ A :=
  fun p => ⟨p.2, p.1⟩

theorem swap_all : ∀ {A B : Prop}, A ∧ B → B ∧ A :=
  fun p => ⟨p.2, p.1⟩

end CH

#check @CH.swap        -- @CH.swap : ∀ {A B : Prop}, A ∧ B → B ∧ A
#check @CH.swap_all    -- @CH.swap_all : ∀ {A B : Prop}, A ∧ B → B ∧ A

example (α : Type) (p q : α → Prop) (h : ∀ x, p x → q x) (a : α) (ha : p a) : q a :=
  h a ha

example (α : Type) (p q : α → Prop) (h : ∀ {x}, p x → q x) (a : α) (ha : p a) : q a :=
  h ha

#check Nat.le_refl       -- Nat.le_refl (n : Nat) : n ≤ n
#check Nat.le_succ       -- Nat.le_succ (n : Nat) : n ≤ n.succ
#check @Nat.le_trans     -- @Nat.le_trans : ∀ {n m k : Nat}, n ≤ m → m ≤ k → n ≤ k

example (n : Nat) : n ≤ n + 2 :=
  Nat.le_trans (Nat.le_succ n) (Nat.le_succ (n + 1))

#print Equivalence
-- structure Equivalence.{u} {α : Sort u} (r : α → α → Prop) : Prop
-- number of parameters: 2
-- fields:
--   Equivalence.refl : ∀ (x : α), r x x
--   Equivalence.symm : ∀ {x y : α}, r x y → r y x
--   Equivalence.trans : ∀ {x y z : α}, r x y → r y z → r x z
-- constructor:
--   Equivalence.mk.{u} {α : Sort u} {r : α → α → Prop} (refl : ∀ (x : α), r x x) (symm : ∀ {x y : α}, r x y → r y x)
--     (trans : ∀ {x y z : α}, r x y → r y z → r x z) : Equivalence r

#print List.Subset
-- protected def List.Subset.{u} : {α : Type u} → List α → List α → Prop :=
-- fun {α} l₁ l₂ => ∀ ⦃a : α⦄, a ∈ l₁ → a ∈ l₂

section
variable (α : Type) (p q : α → Prop)
variable (h1 : ∀ {x : α}, p x → q x) (h2 : ∀ ⦃x : α⦄, p x → q x)

#check h1    -- h1 : p ?m.1 → q ?m.1
#check h2    -- h2 : ∀ ⦃x : α⦄, p x → q x

example : ∀ x, p x → q x := h2
end

-- --- 16.7 Los genéricos de la Parte I, revisitados ---

theorem imp_self_all : ∀ A : Prop, A → A :=
  fun _ a => a

#check imp_self_all (2 + 2 = 4)    -- imp_self_all (2 + 2 = 4) : 2 + 2 = 4 → 2 + 2 = 4
#check add_zero_all 7              -- add_zero_all 7 : 7 + 0 = 7

theorem em_of_dne : (∀ A : Prop, ¬¬A → A) → ∀ A : Prop, A ∨ ¬A :=
  fun dne A => dne (A ∨ ¬A) (fun k => k (Or.inr (fun a => k (Or.inl a))))
