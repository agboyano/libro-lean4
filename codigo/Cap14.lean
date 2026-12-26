-- Capítulo 14 — La Parte I, en Lean: conectivas y términos de prueba
-- Comprobar con:  lake build   (desde la carpeta codigo/)
--            o:   lake lean Cap14.lean   (para ver la salida de #check, #print y #reduce)
-- Requiere la toolchain leanprover/lean4:v4.36.0 (archivo lean-toolchain).
--
-- Los teoremas del capítulo van en `namespace CH` (decisión C15: `absurd` y otros
-- nombres de la Parte I ya existen en la biblioteca). El archivo abre y cierra ese
-- espacio de nombres alrededor de cada bloque del texto.
-- Los bloques que fallan a propósito van comentados, tras la marca
-- ERROR ESPERADO (o AVISO ESPERADO) y el mensaje real del compilador.
-- Este archivo no contiene ninguna táctica ni ningún `sorry` sin comentar.

-- --- Motivación: el mismo término, sin pacto ---

namespace CurryHoward

def swap {α β : Type} : α × β → β × α :=
  fun p => ⟨p.2, p.1⟩

end CurryHoward

-- --- 14.1 Proposiciones son tipos; `theorem` es `def` ---

namespace CH

theorem swap {A B : Prop} : A ∧ B → B ∧ A :=
  fun p => ⟨p.2, p.1⟩

end CH

#check Prop    -- Prop : Type

section
variable (A B : Prop)

#check A ∧ B            -- A ∧ B : Prop
#check A ∧ B → B ∧ A    -- A ∧ B → B ∧ A : Prop
#check Nat × String     -- Nat × String : Type
end

#check CH.swap
-- CH.swap {A B : Prop} : A ∧ B → B ∧ A

#print CH.swap
-- theorem CH.swap : ∀ {A B : Prop}, A ∧ B → B ∧ A :=
-- fun {A B} p => ⟨p.right, p.left⟩

-- ERROR ESPERADO (Lean 4.36.0):
--   Pruebas.lean:1:0: error: type of theorem `five` is not a proposition
--     Nat
--
-- Lo produce:
--     theorem five : Nat := 5

-- AVISO ESPERADO (Lean 4.36.0):
--   Pruebas.lean:1:0: warning: Definition `swap` is a proposition; use `theorem` instead of `def`
--
-- Lo produce:
--     def swap {A B : Prop} : A ∧ B → B ∧ A :=
--       fun p => ⟨p.2, p.1⟩

example (A B : Prop) (a : A) (b : B) : B ∧ A :=
  CH.swap ⟨a, b⟩

namespace Preview

theorem swap (A B : Prop) : A ∧ B → B ∧ A :=
  fun p => ⟨p.2, p.1⟩

end Preview

example (A B : Prop) (h : A ∧ B) : B ∧ A := Preview.swap A B h
example (A B : Prop) (h : A ∧ B) : B ∧ A := CH.swap h

-- --- 14.2 Implicación: `modus_ponens`, `compose` ---

namespace CH

theorem modus_ponens {A B : Prop} (f : A → B) (a : A) : B :=
  f a

end CH

namespace CH

example (A B : Prop) : (A → B) → A → B :=
  fun f a => f a

end CH

namespace CH

theorem compose {A B C : Prop} (f : A → B) (g : B → C) : A → C :=
  fun a => g (f a)

end CH

namespace CH

example (A B C D : Prop) (f : A → B) (g : B → C) (h : C → D) : A → D :=
  compose (compose f g) h

end CH

namespace CH

#check Function.comp
-- Function.comp.{u, v, w} {α : Sort u} {β : Sort v} {δ : Sort w} (f : β → δ) (g : α → β) : α → δ

example (A B C : Prop) (f : A → B) (g : B → C) : A → C := g ∘ f

end CH

-- --- 14.3 Conjunción: `swap`; `And` es una estructura ---

#print And
-- structure And (a b : Prop) : Prop
-- number of parameters: 2
-- fields:
--   And.left : a
--   And.right : b
-- constructor:
--   And.intro {a b : Prop} (left : a) (right : b) : a ∧ b

namespace CH

structure MyAnd (A B : Prop) : Prop where
  left : A
  right : B

theorem my_swap {A B : Prop} : MyAnd A B → MyAnd B A :=
  fun p => ⟨p.right, p.left⟩

end CH

namespace CH

example (A B : Prop) (a : A) (b : B) : A ∧ B := And.intro a b
example (A B : Prop) (a : A) (b : B) : A ∧ B := ⟨a, b⟩
example (A B : Prop) (p : A ∧ B) : A := p.left
example (A B : Prop) (p : A ∧ B) : B := p.2

end CH

namespace CH

example (A B : Prop) : A ∧ B → B ∧ A :=
  fun p =>
    match p with
    | ⟨a, b⟩ => ⟨b, a⟩

end CH

namespace CH

example (A B C : Prop) (a : A) (b : B) (c : C) : A ∧ B ∧ C := ⟨a, b, c⟩
example (A B C : Prop) (p : A ∧ B ∧ C) : B := p.2.1

end CH

-- ERROR ESPERADO (Lean 4.36.0):
--   Pruebas.lean:2:12: error: Application type mismatch: The argument
--     p.left
--   has type
--     A
--   but is expected to have type
--     B
--   in the application
--     And.intro p.left
--
-- Lo produce:
--     theorem not_swap {A B : Prop} : A ∧ B → B ∧ A :=
--       fun p => ⟨p.1, p.2⟩

-- ERROR ESPERADO (Lean 4.36.0):
--   Pruebas.lean:1:48: error: Type mismatch
--     (?m.3, ?m.4)
--   has type
--     ?m.1 × ?m.2
--   of sort `Type (max ?u.7 ?u.6)` but is expected to have type
--     B ∧ A
--   of sort `Prop`
--
-- Lo produce:
--     example (A B : Prop) (a : A) (b : B) : B ∧ A := (b, a)

#check And.symm    -- And.symm {a b : Prop} : a ∧ b → b ∧ a

-- --- 14.4 Disyunción: `or_swap`; `Or` es un tipo inductivo ---

#print Or
-- inductive Or : Prop → Prop → Prop
-- number of parameters: 2
-- constructors:
-- Or.inl : ∀ {a b : Prop}, a → a ∨ b
-- Or.inr : ∀ {a b : Prop}, b → a ∨ b

namespace CH

theorem or_swap {A B : Prop} : A ∨ B → B ∨ A :=
  fun s =>
    match s with
    | Or.inl a => Or.inr a
    | Or.inr b => Or.inl b

end CH

-- ERROR ESPERADO (Lean 4.36.0):
--   Pruebas.lean:3:4: error: Missing cases:
--   (Or.inr _)
--
-- Lo produce:
--     theorem or_swap_incomplete {A B : Prop} : A ∨ B → B ∨ A :=
--       fun s =>
--         match s with
--         | Or.inl a => Or.inr a

namespace CH

example (A B : Prop) : A ∨ B → B ∨ A
  | .inl a => .inr a
  | .inr b => .inl b

end CH

namespace CH

#check Or.elim
-- Or.elim {a b c : Prop} (h : a ∨ b) (left : a → c) (right : b → c) : c

example (A B : Prop) (s : A ∨ B) : B ∨ A :=
  Or.elim s (fun a => Or.inr a) (fun b => Or.inl b)

example (A B : Prop) (s : A ∨ B) : B ∨ A :=
  s.elim Or.inr Or.inl

end CH

-- ERROR ESPERADO (Lean 4.36.0):
--   Pruebas.lean:1:40: error: Type mismatch
--     a
--   has type
--     A
--   but is expected to have type
--     A ∨ B
--
-- example (A B : Prop) (a : A) : A ∨ B := a

-- ERROR ESPERADO (Lean 4.36.0):
--   recursor `Or.casesOn` can only eliminate into `Prop`
--
-- Lo produce:
--     def side {A B : Prop} (s : A ∨ B) : Bool :=
--       match s with
--       | Or.inl _ => true
--       | Or.inr _ => false

#check Or.symm    -- Or.symm {a b : Prop} : a ∨ b → b ∨ a

-- --- 14.5 `True`, `False` y `absurd` ---

#print True
-- inductive True : Prop
-- number of parameters: 0
-- constructors:
-- True.intro : True

namespace CH

example : True := True.intro
example : True := trivial

#check trivial    -- trivial : True

end CH

#print False
-- inductive False : Prop
-- number of parameters: 0
-- constructors:

#check False.elim
-- False.elim.{u} {C : Sort u} (h : False) : C

namespace CH

theorem absurd {A : Prop} : False → A :=
  fun h => False.elim h

end CH

namespace CH

example (A : Prop) : False → A :=
  fun h => nomatch h

end CH

-- ERROR ESPERADO (Lean 4.36.0):
--   Pruebas.lean:1:8: error: `absurd` has already been declared
--
-- Lo produce:
--     theorem absurd {A : Prop} : False → A :=
--       fun h => False.elim h
--     (fuera de `namespace CH`)

-- ERROR ESPERADO (Lean 4.36.0):
--   Pruebas.lean:1:8: error: fail to show termination for
--     bad
--   with errors
--   failed to infer structural recursion:
--   no parameters suitable for structural recursion
--
--   well-founded recursion cannot be used, `bad` does not take any (non-fixed) arguments
--
-- theorem bad : False := bad

-- --- 14.6 Negación: `contrapositive` ---

#print Not
-- @[implicit_reducible] def Not : Prop → Prop :=
-- fun a => a → False

namespace CH

example (A : Prop) (notA : ¬A) (a : A) : False := notA a

example : ¬False := fun h => h

end CH

-- ERROR ESPERADO (Lean 4.36.0):
--   Pruebas.lean:1:50: error: Function expected at
--     a
--   but this term has type
--     A
--
--   Note: Expected a function because this term is being applied to the argument
--     notA
--
-- Lo produce:
--     example (A : Prop) (notA : ¬A) (a : A) : False := a notA

namespace CH

theorem contrapositive {A B : Prop} (f : A → B) (notB : ¬B) : ¬A :=
  compose f notB

end CH

#check absurd
-- absurd.{v} {a : Prop} {b : Sort v} (h₁ : a) (h₂ : ¬a) : b

#check CH.absurd
-- CH.absurd {A : Prop} : False → A

namespace CH

theorem disjunctive_syllogism {A B : Prop} (s : A ∨ B) (notA : ¬A) : B :=
  match s with
  | Or.inl a => absurd (notA a)
  | Or.inr b => b

end CH

namespace CH

theorem double_negation_intro {A : Prop} (a : A) : ¬¬A :=
  fun notA => notA a

end CH

namespace CH

theorem triple_negation {A : Prop} (nnnA : ¬¬¬A) : ¬A :=
  contrapositive double_negation_intro nnnA

end CH

#check mt
-- mt {a b : Prop} (h₁ : a → b) (h₂ : ¬b) : ¬a

#check Or.resolve_left
-- Or.resolve_left {a b : Prop} (h : a ∨ b) (na : ¬a) : b

#check not_not_intro
-- not_not_intro {p : Prop} (h : p) : ¬¬p

-- --- 14.7 `↔`: `curry` y `uncurry` ---

#print Iff
-- structure Iff (a b : Prop) : Prop
-- number of parameters: 2
-- fields:
--   Iff.mp : a → b
--   Iff.mpr : b → a
-- constructor:
--   Iff.intro {a b : Prop} (mp : a → b) (mpr : b → a) : a ↔ b

namespace CH

example (A B : Prop) (f : A → B) (g : B → A) : A ↔ B := Iff.intro f g
example (A B : Prop) (f : A → B) (g : B → A) : A ↔ B := ⟨f, g⟩
example (A B : Prop) (h : A ↔ B) (a : A) : B := h.mp a
example (A B : Prop) (h : A ↔ B) (b : B) : A := h.mpr b

end CH

namespace CH

theorem curry {A B C : Prop} : (A ∧ B → C) → (A → B → C) :=
  fun f a b => f ⟨a, b⟩

theorem uncurry {A B C : Prop} : (A → B → C) → (A ∧ B → C) :=
  fun g p => g p.1 p.2

end CH

namespace CH

theorem curry_iff {A B C : Prop} : (A ∧ B → C) ↔ (A → B → C) :=
  Iff.intro curry uncurry

end CH

namespace CH

theorem and_swap_iff {A B : Prop} : A ∧ B ↔ B ∧ A :=
  ⟨swap, swap⟩

theorem triple_negation_iff {A : Prop} : ¬¬¬A ↔ ¬A :=
  ⟨triple_negation, double_negation_intro⟩

end CH

#check @CH.curry_iff
-- @CH.curry_iff : ∀ {A B C : Prop}, A ∧ B → C ↔ A → B → C

#check and_imp
-- and_imp {a b c : Prop} : a ∧ b → c ↔ a → b → c

#check And.comm
-- And.comm {a b : Prop} : a ∧ b ↔ b ∧ a

#check not_not_not
-- not_not_not {a : Prop} : ¬¬¬a ↔ ¬a

-- --- 14.8 `excluded_middle`: el intento fallido ---

-- ERROR ESPERADO (Lean 4.36.0):
--   Pruebas.lean:6:26: error: Application type mismatch: The argument
--     a
--   has type
--     A
--   but is expected to have type
--     False
--   in the application
--     absurd a
--
-- theorem excluded_middle {A : Prop} : A ∨ ¬A :=
--   Or.inr (fun a => absurd a)

-- AVISO ESPERADO (Lean 4.36.0):
--   Pruebas.lean:1:8: warning: declaration uses `sorry`
--
-- theorem excluded_middle {A : Prop} : A ∨ ¬A :=
--   sorry

#check Classical.em
-- Classical.em (p : Prop) : p ∨ ¬p

namespace CH

theorem not_not_excluded_middle {A : Prop} : ¬¬(A ∨ ¬A) :=
  fun k => k (Or.inr (fun a => k (Or.inl a)))

end CH

namespace CH

theorem dne_from_em {A : Prop} (em : A ∨ ¬A) (nnA : ¬¬A) : A :=
  match em with
  | Or.inl a => a
  | Or.inr notA => absurd (nnA notA)

end CH

namespace CH

theorem em_from_dne {A : Prop} (dne : ¬¬(A ∨ ¬A) → A ∨ ¬A) : A ∨ ¬A :=
  dne not_not_excluded_middle

end CH

namespace CH

theorem peirce_from_em {A B : Prop} (em : A ∨ ¬A) (f : (A → B) → A) : A :=
  match em with
  | Or.inl a => a
  | Or.inr notA => f (fun a => absurd (notA a))

theorem dne_from_peirce {A : Prop} (peirce : (¬A → A) → A) (nnA : ¬¬A) : A :=
  peirce (fun notA => absurd (nnA notA))

end CH

#check not_not_em
-- not_not_em (a : Prop) : ¬¬(a ∨ ¬a)

-- --- 14.9 Normalización, otra vez: `#reduce` sobre una prueba con rodeo ---

section
variable (α β : Type) (x : α) (y : β)

#reduce CurryHoward.swap (x, y)    -- (y, x)
end

section
variable (A B : Prop) (x : A) (y : B)

#reduce CH.swap ⟨x, y⟩
-- CH.swap ⟨x, y⟩
end

section
variable (A B : Prop) (x : A) (y : B)

#reduce (proofs := true) CH.swap ⟨x, y⟩
-- CH.swap ⟨x, y⟩

#reduce (proofs := true) (fun (p : A ∧ B) => (⟨p.2, p.1⟩ : B ∧ A)) ⟨x, y⟩
-- ⟨⟨x, y⟩.right, ⟨x, y⟩.left⟩
end

section
variable (A B : Prop) (x : A)

#reduce (proofs := true)
  (match (Or.inl x : A ∨ B) with
   | Or.inl a => (Or.inr a : B ∨ A)
   | Or.inr b => Or.inl b)
-- Or.inr x
end

namespace CH

example (A B : Prop) (x : A) (y : B) : B ∧ A := CH.swap ⟨x, y⟩
example (A B : Prop) (x : A) (y : B) : B ∧ A := ⟨y, x⟩

end CH

-- --- 14.10 `have` y `show` en modo término; `fun ⟨a, b⟩ => …` ---

namespace CH

example (A B C D : Prop) (f : A → B) (g : B → C) (h : C → D) (a : A) : D :=
  h (g (f a))

end CH

namespace CH

example (A B C D : Prop) (f : A → B) (g : B → C) (h : C → D) (a : A) : D :=
  have b : B := f a
  have c : C := g b
  h c

end CH

namespace CH

example (A : Prop) : ¬(A ∧ ¬A) :=
  show A ∧ ¬A → False from
    fun p => p.2 p.1

example (A : Prop) : ¬(A ∧ ¬A) :=
  fun p => show False from p.2 p.1

end CH

namespace CH

example (A B : Prop) : A ∧ B → B ∧ A :=
  fun ⟨a, b⟩ => ⟨b, a⟩

end CH

namespace CH

theorem distribute {A B C : Prop} : A ∧ (B ∨ C) → (A ∧ B) ∨ (A ∧ C) :=
  fun ⟨a, s⟩ =>
    match s with
    | Or.inl b =>
      have ab : A ∧ B := ⟨a, b⟩
      Or.inl ab
    | Or.inr c =>
      show (A ∧ B) ∨ (A ∧ C) from Or.inr ⟨a, c⟩

end CH

-- ERROR ESPERADO (Lean 4.36.0):
--   Pruebas.lean:2:15: error: don't know how to synthesize placeholder for argument `right`
--   context:
--   A B : Prop
--   p : A ∧ B
--   ⊢ A
--   Pruebas.lean:2:12: error: don't know how to synthesize placeholder for argument `left`
--   context:
--   A B : Prop
--   p : A ∧ B
--   ⊢ B
--
-- example (A B : Prop) : A ∧ B → B ∧ A :=
--   fun p => ⟨_, _⟩
