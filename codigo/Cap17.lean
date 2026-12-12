-- Capítulo 17 — Pares dependientes, subtipos y `∃`
-- Ejecutar con:  lake lean Cap17.lean   (desde la carpeta codigo/; muestra la salida
--                de #check, #print y #eval). `lake build` lo compila con los demás.
-- Requiere la toolchain leanprover/lean4:v4.36.0 (archivo lean-toolchain).
--
-- No importa ningún otro capítulo: repite, en `namespace Dep`, la declaración de
-- `Vec` del capítulo 16 y la estructura `Checked` del capítulo 15.
-- Los bloques que fallan a propósito van comentados, tras la marca
-- ERROR ESPERADO y el mensaje real del compilador.
-- Este archivo no contiene ninguna táctica ni ningún `sorry`.

-- --- Motivación: tres deudas ---

#eval [3, 8, 1, 9].filter (· > 2)    -- [3, 8, 9]

-- --- 17.1 Un par cuyo segundo tipo depende del primero: `Sigma` ---

namespace Dep

inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (head : α) (tail : Vec α n) : Vec α (n + 1)

def Vec.toList {α : Type} {n : Nat} : Vec α n → List α
  | .nil => []
  | .cons x v => x :: v.toList

def packed : (n : Nat) × Vec Char n :=
  ⟨2, .cons 'a' (.cons 'b' .nil)⟩

#check packed.1    -- packed.fst : Nat
#check packed.2    -- packed.snd : Vec Char packed.fst

#eval packed.1           -- 2
#eval packed.2.toList    -- ['a', 'b']

-- ERROR ESPERADO
-- example : (n : Nat) × Vec Char n :=
--   ⟨3, .cons 'a' (.cons 'b' .nil)⟩
--
-- Pruebas.lean:8:27: error: Application type mismatch: The argument
--   Vec.nil
-- has type
--   Vec ?m.10 0
-- but is expected to have type
--   Vec Char 1
-- in the application
--   Vec.cons 'b' Vec.nil

#print Sigma
-- structure Sigma.{u, v} {α : Type u} (β : α → Type v) : Type (max u v)
-- number of parameters: 2
-- fields:
--   Sigma.fst : α
--   Sigma.snd : β self.fst
-- constructor:
--   Sigma.mk.{u, v} {α : Type u} {β : α → Type v} (fst : α) (snd : β fst) : Sigma β

example : ((n : Nat) × Vec Char n) = Sigma (Vec Char) := rfl
example : ((n : Nat) × Vec Char n) = (Σ n : Nat, Vec Char n) := rfl

example : (n : Nat) × Vec Char n := Sigma.mk 2 (.cons 'a' (.cons 'b' .nil))

def Vec.filter {α : Type} {n : Nat} (f : α → Bool) : Vec α n → (m : Nat) × Vec α m
  | .nil => ⟨0, .nil⟩
  | .cons x v =>
    let ⟨m, w⟩ := v.filter f
    if f x then ⟨m + 1, .cons x w⟩ else ⟨m, w⟩

def sample : Vec Nat 4 := .cons 3 (.cons 8 (.cons 1 (.cons 9 .nil)))

#eval (sample.filter (· > 2)).1           -- 3
#eval (sample.filter (· > 2)).2.toList    -- [3, 8, 9]

#check Nat × String          -- Nat × String : Type
#check (_ : Nat) × String    -- (_ : Nat) × String : Type

def toProd {α β : Type} : (_ : α) × β → α × β :=
  fun ⟨a, b⟩ => (a, b)

def ofProd {α β : Type} : α × β → (_ : α) × β :=
  fun p => ⟨p.1, p.2⟩

structure SizedText where
  size : Nat
  chars : Vec Char size

#check @SizedText.chars
-- SizedText.chars : (self : SizedText) → Vec Char self.size

def ab : SizedText := { size := 2, chars := .cons 'a' (.cons 'b' .nil) }

-- --- 17.2 Subtipos: dato más prueba; `Fin n` ---

structure Checked (P : Prop) where
  value : Nat
  ok : P

structure Refined (p : Nat → Prop) where
  value : Nat
  ok : p value

example : Refined (fun n => n + n = 6) := ⟨3, rfl⟩

-- ERROR ESPERADO
-- example : Refined (fun n => n + n = 6) := ⟨4, rfl⟩
--
-- Pruebas.lean:5:46: error: Application type mismatch: The argument
--   rfl
-- has type
--   ?m.13 = ?m.13
-- but is expected to have type
--   4 + 4 = 6
-- in the application
--   { value := 4, ok := ⋯ }

#print Subtype
-- structure Subtype.{u} {α : Sort u} (p : α → Prop) : Sort (max 1 u)
-- number of parameters: 2
-- fields:
--   Subtype.val : α
--   Subtype.property : p self.val
-- constructor:
--   Subtype.mk.{u} {α : Sort u} {p : α → Prop} (val : α) (property : p val) : Subtype p

def half : { n : Nat // n + n = 6 } := ⟨3, rfl⟩

#eval half.val          -- 3
#eval half              -- 3
#check half.property    -- half.property : half.val + half.val = 6

example : { n : Nat // n + n = 6 } = Subtype (fun n => n + n = 6) := rfl

#check Nat.zero_lt_succ    -- Nat.zero_lt_succ (n : Nat) : 0 < n.succ
#check Nat.lt_irrefl       -- Nat.lt_irrefl (n : Nat) : ¬n < n

def Pos : Type := { n : Nat // 0 < n }

def three : Pos := ⟨3, Nat.zero_lt_succ 2⟩

def Pos.succ (n : Nat) : Pos := ⟨n + 1, Nat.zero_lt_succ n⟩

def Pos.pred : Pos → Nat
  | ⟨0, h⟩ => absurd h (Nat.lt_irrefl 0)
  | ⟨k + 1, _⟩ => k

#eval three.pred             -- 2
#eval (Pos.succ 9).val       -- 10
#check three.property        -- three.property : 0 < three.val

example (h1 h2 : 0 < 3) : (⟨3, h1⟩ : Pos) = ⟨3, h2⟩ := rfl

#print Fin
-- structure Fin (n : Nat) : Type
-- number of parameters: 1
-- fields:
--   Fin.val : Nat
--   Fin.isLt : ↑self < n
-- constructor:
--   Fin.mk {n : Nat} (val : Nat) (isLt : val < n) : Fin n

#check Nat.lt_add_one    -- Nat.lt_add_one (n : Nat) : n < n + 1

def firstOfFive : Fin 5 := ⟨0, Nat.zero_lt_succ 4⟩
def lastOfFive : Fin 5 := ⟨4, Nat.lt_add_one 4⟩
def third : Fin 5 := 3

#eval lastOfFive        -- 4
#eval third.val         -- 3
#check third.isLt       -- third.isLt : ↑third < 5

#eval (7 : Fin 5)    -- 2

#check @Nat.lt_of_succ_lt_succ
-- @Nat.lt_of_succ_lt_succ : ∀ {n m : Nat}, n.succ < m.succ → n < m

def Vec.get {α : Type} {n : Nat} : Vec α n → Fin n → α
  | .cons x _, ⟨0, _⟩ => x
  | .cons _ v, ⟨k + 1, h⟩ => v.get ⟨k, Nat.lt_of_succ_lt_succ h⟩

def abc : Vec Char 3 := .cons 'a' (.cons 'b' (.cons 'c' .nil))

#eval abc.get 1                         -- 'b'
#eval abc.get ⟨2, Nat.lt_add_one 2⟩     -- 'c'

end Dep

-- --- 17.3 `∃`: `Exists.intro`, `⟨w, h⟩`, eliminación con `match` ---

theorem square_49 : ∃ n : Nat, n * n = 49 :=
  ⟨7, rfl⟩

-- ERROR ESPERADO
-- example : ∃ n : Nat, n * n = 49 :=
--   ⟨6, rfl⟩
--
-- Pruebas.lean:2:6: error: Application type mismatch: The argument
--   rfl
-- has type
--   ?m.14 = ?m.14
-- but is expected to have type
--   6 * 6 = 49
-- in the application
--   Exists.intro 6 rfl

#print Exists
-- inductive Exists.{u} : {α : Sort u} → (α → Prop) → Prop
-- number of parameters: 2
-- constructors:
-- Exists.intro : ∀ {α : Sort u} {p : α → Prop} (w : α), p w → Exists p

example : ∃ n : Nat, n * n = 49 := Exists.intro 7 rfl

example : (∃ n : Nat, n * n = 49) = Exists (fun n : Nat => n * n = 49) := rfl

example : ∃ n : Nat, n + 2 = 5 := ⟨3, rfl⟩

example : ∃ xs : List Nat, xs.length = 3 := ⟨[1, 2, 3], rfl⟩

example : ∃ b : Bool, (b && true) = false := ⟨false, rfl⟩

example : ∃ f : Nat → Nat, f 3 = 9 := ⟨fun n => n * n, rfl⟩

#check ∃ x y : Nat, x + y = 5    -- ∃ x y, x + y = 5 : Prop

example : ∃ x y : Nat, x + y = 5 := ⟨2, 3, rfl⟩

theorem ex_weaken {α : Type} {p q : α → Prop} (h : ∃ x, p x ∧ q x) : ∃ x, p x :=
  match h with
  | ⟨w, hw⟩ => ⟨w, hw.1⟩

example {α : Type} {p q : α → Prop} (h : ∃ x, p x ∧ q x) : ∃ x, p x :=
  let ⟨w, hw⟩ := h
  ⟨w, hw.1⟩

example {α : Type} {p q : α → Prop} : (∃ x, p x ∧ q x) → ∃ x, p x :=
  fun ⟨w, hw⟩ => ⟨w, hw.1⟩

#check @Exists.elim
-- @Exists.elim : ∀ {α : Sort u_1} {p : α → Prop} {b : Prop}, (∃ x, p x) → (∀ (a : α), p a → b) → b

example {α : Type} {p q : α → Prop} (h : ∃ x, p x ∧ q x) : ∃ x, p x :=
  Exists.elim h (fun w hw => ⟨w, hw.1⟩)

-- ERROR ESPERADO
-- example {α : Type} {p : α → Prop} (h : ∃ x, p x) : α := h.1
--
-- Pruebas.lean:1:56: error(lean.projNonPropFromProp): Invalid projection: Cannot project a value of non-propositional type
--   α
-- from the expression
--   h
-- which has propositional type
--   ∃ x, p x

-- ERROR ESPERADO
-- structure MyExists (p : Nat → Prop) : Prop where
--   w : Nat
--   h : p w
--
-- Pruebas.lean:2:2: error: failed to generate projection `MyExists.w` for the 'Prop'-valued type `MyExists`, field must be a proof, but it has type
--   Nat

-- --- 17.4 Tres variantes, tres universos ---

section
universe u v
variable (α : Type u) (β : α → Type v) (p : α → Prop)

#check (x : α) × β x      -- (x : α) × β x : Type (max u v)
#check { x : α // p x }   -- { x // p x } : Type u
#check ∃ x : α, p x       -- ∃ x, p x : Prop
end

#check (α : Type) × List α                          -- (α : Type) × List α : Type 1
#check { xs : List Type // xs.length = 2 }          -- { xs // xs.length = 2 } : Type 1
#check ∃ xs : List Type, xs.length = 2              -- ∃ xs, xs.length = 2 : Prop

-- ERROR ESPERADO
-- #check ¬{ n : Nat // n * n = 49 }
--
-- Pruebas.lean:1:8: error: Application type mismatch: The argument
--   { n // n * n = 49 }
-- has type
--   Type
-- of sort `Type 1` but is expected to have type
--   Prop
-- of sort `Type` in the application
--   ¬{ n // n * n = 49 }

#check ¬∃ n : Nat, n * n = 50    -- ¬∃ n, n * n = 50 : Prop

theorem exists_of_sub {α : Type} {p : α → Prop} (s : { x : α // p x }) : ∃ x, p x :=
  ⟨s.val, s.property⟩

-- --- 17.5 La restricción de eliminación: el mensaje de error y su porqué ---

-- ERROR ESPERADO
-- def witness {p : Nat → Prop} (h : ∃ n : Nat, p n) : Nat :=
--   match h with
--   | ⟨w, _⟩ => w
--
-- Pruebas.lean:2:2: error(nested.lean.propRecLargeElim): Tactic `cases` failed with a nested error:
-- Tactic `induction` failed: recursor `Exists.casesOn` can only eliminate into `Prop`

-- ERROR ESPERADO
-- def witness {p : Nat → Prop} (h : ∃ n : Nat, p n) : Nat :=
--   Exists.elim h (fun w _ => w)
--
-- Pruebas.lean:2:2: error: Type mismatch
--   Exists.elim h fun w x => ?m.7
-- has type
--   ?m.4
-- of sort `Prop` but is expected to have type
--   Nat
-- of sort `Type`

example : (⟨3, rfl⟩ : ∃ n : Nat, n + 0 = n) = ⟨5, rfl⟩ := rfl

-- ERROR ESPERADO
-- example : (⟨3, rfl⟩ : { n : Nat // n + 0 = n }) = ⟨5, rfl⟩ := rfl
--
-- Pruebas.lean:1:62: error: Type mismatch
--   rfl
-- has type
--   ?m.25 = ?m.25
-- but is expected to have type
--   ⟨3, ⋯⟩ = ⟨5, ⋯⟩

-- ERROR ESPERADO
-- def sub_of_exists {α : Type} {p : α → Prop} (h : ∃ x, p x) : { x : α // p x } :=
--   match h with
--   | ⟨w, hw⟩ => ⟨w, hw⟩
--
-- Pruebas.lean:2:2: error(nested.lean.propRecLargeElim): Tactic `cases` failed with a nested error:
-- Tactic `induction` failed: recursor `Exists.casesOn` can only eliminate into `Prop`

-- --- 17.6 Eliminación de singleton; `Nonempty` frente a `Inhabited` ---

def fromFalse (h : False) : Nat := nomatch h

def fromAnd (A B : Prop) (p : A ∧ B) : Nat :=
  match p with
  | ⟨_, _⟩ => 5

inductive Wrap (A : Prop) : Prop where
  | mk (a : A) : Wrap A

def fromWrap (A : Prop) (h : Wrap A) : Nat :=
  match h with
  | .mk _ => 1

inductive Boxed : Prop where
  | mk (n : Nat) : Boxed

-- ERROR ESPERADO
-- def fromBoxed (h : Boxed) : Nat :=
--   match h with
--   | .mk n => n
--
-- Pruebas.lean:5:2: error(nested.lean.propRecLargeElim): Tactic `cases` failed with a nested error:
-- Tactic `induction` failed: recursor `Boxed.casesOn` can only eliminate into `Prop`

#print Nonempty
-- inductive Nonempty.{u} : Sort u → Prop
-- number of parameters: 1
-- constructors:
-- Nonempty.intro : ∀ {α : Sort u} (val : α), Nonempty α

#check Inhabited Nat    -- Inhabited Nat : Type
#check Nonempty Nat     -- Nonempty Nat : Prop

#eval (default : Nat)    -- 0

example : Nonempty Nat := ⟨5⟩

example : (⟨0⟩ : Nonempty Nat) = ⟨1⟩ := rfl

theorem nonempty_of_inhabited {α : Type} [Inhabited α] : Nonempty α :=
  ⟨default⟩

-- ERROR ESPERADO
-- def pick {α : Type} (h : Nonempty α) : α :=
--   match h with
--   | ⟨a⟩ => a
--
-- Pruebas.lean:2:2: error(nested.lean.propRecLargeElim): Tactic `cases` failed with a nested error:
-- Tactic `induction` failed: recursor `Nonempty.casesOn` can only eliminate into `Prop`

#check @Classical.choice
-- @Classical.choice : {α : Sort u_1} → Nonempty α → α

-- --- 17.7 ∀ y ∃ juntos: ejemplos como términos ---

section
variable {α : Type} {p q : α → Prop} {r : α → α → Prop}

theorem ex_and : (∃ x, p x ∧ q x) → (∃ x, p x) ∧ (∃ x, q x) :=
  fun ⟨w, hp, hq⟩ => ⟨⟨w, hp⟩, ⟨w, hq⟩⟩

theorem not_ex_iff : ¬(∃ x, p x) ↔ ∀ x, ¬p x :=
  Iff.intro
    (fun h x hx => h ⟨x, hx⟩)
    (fun h ⟨w, hw⟩ => h w hw)

theorem ex_not : (∃ x, ¬p x) → ¬∀ x, p x :=
  fun ⟨w, hw⟩ h => hw (h w)

theorem ex_all_swap : (∃ x, ∀ y, r x y) → ∀ y, ∃ x, r x y :=
  fun ⟨w, h⟩ y => ⟨w, h y⟩

end

example : ∀ n : Nat, ∃ m : Nat, m = n + 1 :=
  fun n => ⟨n + 1, rfl⟩

#check @not_exists
-- @not_exists : ∀ {α : Sort u_1} {p : α → Prop}, (¬∃ x, p x) ↔ ∀ (x : α), ¬p x

#check @not_forall_of_exists_not
-- @not_forall_of_exists_not : ∀ {α : Sort u_1} {p : α → Prop}, (∃ x, ¬p x) → ¬∀ (x : α), p x

#check @Exists.imp
-- @Exists.imp : ∀ {α : Sort u_1} {p q : α → Prop}, (∀ (a : α), p a → q a) → (∃ a, p a) → ∃ a, q a
