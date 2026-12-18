-- Capítulo 23 — Proposiciones definidas inductivamente
-- Comprobar con:  lake build   (desde la carpeta codigo/)
--            o:   lake -q lean Cap23.lean   (para ver la salida de #check y #print)
-- Requiere la toolchain leanprover/lean4:v4.36.0 (archivo lean-toolchain).
--
-- Importa `Cap13` para las secciones 23.7 y 23.8, que trabajan sobre el evaluador
-- del capítulo 13 (`Evaluator.Expr`, `Evaluator.Env`, `Evaluator.eval`).
-- Los bloques que fallan a propósito van comentados, tras la marca ERROR ESPERADO
-- y el mensaje real del compilador.

import Cap13

-- --- 23.1 Un predicado definido por reglas: IsEven ---

inductive IsEven : Nat → Prop where
  | zero : IsEven 0
  | add_two (n : Nat) (h : IsEven n) : IsEven (n + 2)

#check IsEven
-- IsEven : Nat → Prop
#check IsEven 4
-- IsEven 4 : Prop
#check IsEven.zero
-- IsEven.zero : IsEven 0
#check @IsEven.add_two
-- IsEven.add_two : ∀ (n : Nat), IsEven n → IsEven (n + 2)

-- --- 23.2 Construir derivaciones; IsEven frente a isEven ---

theorem isEven_four : IsEven 4 :=
  IsEven.add_two 2 (IsEven.add_two 0 IsEven.zero)

example : IsEven 4 := by
  apply IsEven.add_two
  apply IsEven.add_two
  exact IsEven.zero

example : IsEven 4 := by
  constructor
  constructor
  constructor

def isEven : Nat → Bool
  | 0 => true
  | 1 => false
  | n + 2 => isEven n

#eval isEven 4    -- true

example : isEven 4 = true := rfl

-- ERROR ESPERADO (no hay instancia de Decidable para un predicado inductivo)
-- example : IsEven 4 := by decide
--
-- Pruebas.lean:5:25: error: failed to synthesize
--   Decidable (IsEven 4)
--
-- Hint: Additional diagnostic information may be available using the `set_option diagnostics true` command.

-- --- 23.3 Inducción sobre la derivación; inversión con cases ---

theorem IsEven.exists_double {n : Nat} (h : IsEven n) : ∃ k, n = 2 * k := by
  induction h with
  | zero => exact ⟨0, rfl⟩
  | add_two n h ih =>
    obtain ⟨k, hk⟩ := ih
    exact ⟨k + 1, by omega⟩

theorem isEven_double (k : Nat) : IsEven (2 * k) := by
  induction k with
  | zero => exact .zero
  | succ k ih => exact .add_two _ ih

theorem IsEven.add {m n : Nat} (hm : IsEven m) (hn : IsEven n) : IsEven (m + n) := by
  induction hn with
  | zero => exact hm
  | add_two n _ ih => exact .add_two _ ih

theorem not_isEven_one : ¬ IsEven 1 := by
  intro h
  cases h

theorem IsEven.of_add_two {n : Nat} (h : IsEven (n + 2)) : IsEven n := by
  cases h with
  | add_two _ h' => exact h'

theorem not_isEven_three : ¬ IsEven 3 := by
  intro h
  cases h with
  | add_two _ h' => cases h'

-- ERROR ESPERADO (induction exige que los índices sean variables)
-- example (n : Nat) (h : IsEven (n + 2)) : IsEven n := by
--   induction h with
--   | zero => sorry
--   | add_two n h ih => sorry
--
-- Pruebas.lean:6:2: error: Invalid target: Index in target's type is not a variable (consider using the `cases` tactic instead)
--   n + 2

theorem isEven_iff (n : Nat) : IsEven n ↔ isEven n = true := by
  fun_induction isEven n with
  | case1 => simp [IsEven.zero]
  | case2 => simp [not_isEven_one]
  | case3 n ih =>
    rw [← ih]
    exact ⟨IsEven.of_add_two, IsEven.add_two n⟩

-- --- 23.4 Familias indexadas: parámetros e índices ---

#print IsEven
-- inductive IsEven : Nat → Prop
-- number of parameters: 0
-- constructors:
-- IsEven.zero : IsEven 0
-- IsEven.add_two : ∀ (n : Nat), IsEven n → IsEven (n + 2)

#check @IsEven.rec
-- @IsEven.rec : ∀ {motive : (a : Nat) → IsEven a → Prop},
--   motive 0 IsEven.zero →
--     (∀ (n : Nat) (h : IsEven n), motive n h → motive (n + 2) ⋯) → ∀ {a : Nat} (t : IsEven a), motive a t

#print Eq
-- inductive Eq.{u_1} : {α : Sort u_1} → α → α → Prop
-- number of parameters: 2
-- constructors:
-- Eq.refl : ∀ {α : Sort u_1} (a : α), a = a

inductive MyEq {α : Type} (a : α) : α → Prop where
  | refl : MyEq a a

theorem MyEq.symm {α : Type} {a b : α} (h : MyEq a b) : MyEq b a := by
  cases h
  exact .refl

theorem MyEq.subst {α : Type} {a b : α} (p : α → Prop) (h : MyEq a b) (ha : p a) : p b := by
  cases h
  exact ha

-- --- 23.5 Relaciones: Nat.le; cierre reflexivo-transitivo ---

#print Nat.le
-- protected inductive Nat.le : Nat → Nat → Prop
-- number of parameters: 1
-- constructors:
-- Nat.le.refl : ∀ {n : Nat}, n.le n
-- Nat.le.step : ∀ {n m : Nat}, n.le m → n.le m.succ

example : 2 ≤ 4 := Nat.le.step (Nat.le.step Nat.le.refl)

inductive Le (m : Nat) : Nat → Prop where
  | refl : Le m m
  | step {n : Nat} (h : Le m n) : Le m (n + 1)

theorem le_two_four : Le 2 4 := .step (.step .refl)

theorem not_le_one_zero : ¬ Le 1 0 := by
  intro h
  cases h

theorem Le.zero (n : Nat) : Le 0 n := by
  induction n with
  | zero => exact .refl
  | succ k ih => exact .step ih

theorem Le.trans {a b c : Nat} (h₁ : Le a b) (h₂ : Le b c) : Le a c := by
  induction h₂ with
  | refl => exact h₁
  | step h ih => exact .step ih

theorem le_iff (m n : Nat) : Le m n ↔ m ≤ n := by
  constructor
  · intro h
    induction h with
    | refl => exact Nat.le.refl
    | step _ ih => exact Nat.le.step ih
  · intro h
    induction h with
    | refl => exact .refl
    | step _ ih => exact .step ih

inductive Star {α : Type} (r : α → α → Prop) : α → α → Prop where
  | refl (a : α) : Star r a a
  | step {a b c : α} (h : r a b) (rest : Star r b c) : Star r a c

theorem Star.single {α : Type} {r : α → α → Prop} {a b : α} (h : r a b) : Star r a b :=
  .step h (.refl b)

theorem Star.trans {α : Type} {r : α → α → Prop} {x y z : α}
    (h₁ : Star r x y) (h₂ : Star r y z) : Star r x z := by
  induction h₁ with
  | refl => exact h₂
  | step h rest ih => exact .step h (ih h₂)

inductive Next : Nat → Nat → Prop where
  | intro (n : Nat) : Next n (n + 1)

example : Star Next 2 4 := .step (.intro 2) (.step (.intro 3) (.refl 4))

-- --- 23.6 Las conectivas, otra vez: todo eran tipos inductivos ---

#print Or
-- inductive Or : Prop → Prop → Prop
-- number of parameters: 2
-- constructors:
-- Or.inl : ∀ {a b : Prop}, a → a ∨ b
-- Or.inr : ∀ {a b : Prop}, b → a ∨ b

#print And
-- structure And (a b : Prop) : Prop
-- number of parameters: 2
-- fields:
--   And.left : a
--   And.right : b
-- constructor:
--   And.intro {a b : Prop} (left : a) (right : b) : a ∧ b

#print False
-- inductive False : Prop
-- number of parameters: 0
-- constructors:

#print True
-- inductive True : Prop
-- number of parameters: 0
-- constructors:
-- True.intro : True

#print Exists
-- inductive Exists.{u} : {α : Sort u} → (α → Prop) → Prop
-- number of parameters: 2
-- constructors:
-- Exists.intro : ∀ {α : Sort u} {p : α → Prop} (w : α), p w → Exists p

inductive MyOr (a b : Prop) : Prop where
  | inl (h : a) : MyOr a b
  | inr (h : b) : MyOr a b

theorem MyOr.symm {a b : Prop} (h : MyOr a b) : MyOr b a := by
  cases h with
  | inl ha => exact .inr ha
  | inr hb => exact .inl hb

inductive MyFalse : Prop where

theorem MyFalse.elim {p : Prop} (h : MyFalse) : p := by
  cases h

#check @MyOr.rec
-- @MyOr.rec : ∀ {a b : Prop} {motive : MyOr a b → Prop},
--   (∀ (h : a), motive ⋯) → (∀ (h : b), motive ⋯) → ∀ (t : MyOr a b), motive t

-- --- 23.7 Semántica relacional de Expr ---

namespace Evaluator

inductive BigStep (env : Env) : Expr → Int → Prop where
  | num (n : Int) : BigStep env (.num n) n
  | var (name : String) (v : Int) (h : env name = some v) : BigStep env (.var name) v
  | add {a b : Expr} {x y : Int} (ha : BigStep env a x) (hb : BigStep env b y) :
      BigStep env (.add a b) (x + y)
  | sub {a b : Expr} {x y : Int} (ha : BigStep env a x) (hb : BigStep env b y) :
      BigStep env (.sub a b) (x - y)
  | mul {a b : Expr} {x y : Int} (ha : BigStep env a x) (hb : BigStep env b y) :
      BigStep env (.mul a b) (x * y)
  | div {a b : Expr} {x y : Int} (ha : BigStep env a x) (hb : BigStep env b y) (hy : y ≠ 0) :
      BigStep env (.div a b) (x / y)

theorem bigStep_sample : BigStep sampleEnv sample 16 :=
  .add (.num 1) (.mul (.var "x" 5 rfl) (.num 3))

example : BigStep sampleEnv sample 16 := by
  apply BigStep.add (x := 1) (y := 15)
  · exact .num 1
  · apply BigStep.mul (x := 5) (y := 3)
    · exact .var "x" 5 rfl
    · exact .num 3

theorem not_bigStep_unbound (v : Int) : ¬ BigStep Env.empty (.var "z") v := by
  intro h
  cases h with
  | var _ _ h => cases h

theorem not_bigStep_div_zero (env : Env) (a : Expr) (v : Int) :
    ¬ BigStep env (.div a (.num 0)) v := by
  intro h
  cases h with
  | div ha hb hy =>
    cases hb
    exact hy rfl

-- --- 23.8 eval es correcta y completa respecto a la semántica ---

theorem eval_of_bigStep {env : Env} {e : Expr} {v : Int} (h : BigStep env e v) :
    eval env e = .ok v := by
  induction h with
  | num n => rfl
  | var name v h => rw [eval, h]
  | add ha hb iha ihb =>
    rw [eval, iha, ihb]
    rfl
  | sub ha hb iha ihb =>
    rw [eval, iha, ihb]
    rfl
  | mul ha hb iha ihb =>
    rw [eval, iha, ihb]
    rfl
  | div ha hb hy iha ihb =>
    rw [eval, iha, ihb]
    simp [bind, Except.bind, hy]
    rfl

example (y : Int) : y = 0 ∨ y ≠ 0 := by
  by_cases hy : y = 0
  · exact .inl hy
  · exact .inr hy

theorem bigStep_of_eval {env : Env} {e : Expr} {v : Int} (h : eval env e = .ok v) :
    BigStep env e v := by
  induction e generalizing v with
  | num n =>
    cases h
    exact .num n
  | var name =>
    rw [eval] at h
    cases hv : env name with
    | none =>
      rw [hv] at h
      cases h
    | some w =>
      rw [hv] at h
      cases h
      exact .var name _ hv
  | add a b iha ihb =>
    rw [eval] at h
    cases ha : eval env a with
    | error err =>
      rw [ha] at h
      cases h
    | ok x =>
      cases hb : eval env b with
      | error err =>
        rw [ha, hb] at h
        cases h
      | ok y =>
        rw [ha, hb] at h
        cases h
        exact .add (iha ha) (ihb hb)
  | div a b iha ihb =>
    rw [eval] at h
    cases ha : eval env a with
    | error err =>
      rw [ha] at h
      cases h
    | ok x =>
      cases hb : eval env b with
      | error err =>
        rw [ha, hb] at h
        cases h
      | ok y =>
        rw [ha, hb] at h
        by_cases hy : y = 0
        · subst hy
          cases h
        · simp [bind, Except.bind, hy] at h
          cases h
          exact .div (iha ha) (ihb hb) hy
  | sub a b iha ihb =>
    rw [eval] at h
    cases ha : eval env a with
    | error err =>
      rw [ha] at h
      cases h
    | ok x =>
      cases hb : eval env b with
      | error err =>
        rw [ha, hb] at h
        cases h
      | ok y =>
        rw [ha, hb] at h
        cases h
        exact .sub (iha ha) (ihb hb)
  | mul a b iha ihb =>
    rw [eval] at h
    cases ha : eval env a with
    | error err =>
      rw [ha] at h
      cases h
    | ok x =>
      cases hb : eval env b with
      | error err =>
        rw [ha, hb] at h
        cases h
      | ok y =>
        rw [ha, hb] at h
        cases h
        exact .mul (iha ha) (ihb hb)

theorem bigStep_iff_eval (env : Env) (e : Expr) (v : Int) :
    BigStep env e v ↔ eval env e = .ok v :=
  ⟨eval_of_bigStep, bigStep_of_eval⟩

theorem bigStep_deterministic {env : Env} {e : Expr} {v w : Int}
    (hv : BigStep env e v) (hw : BigStep env e w) : v = w := by
  have h₁ := eval_of_bigStep hv
  have h₂ := eval_of_bigStep hw
  rw [h₁] at h₂
  cases h₂
  rfl

example : BigStep sampleEnv sample 16 := by
  rw [bigStep_iff_eval]
  rfl

end Evaluator

#print axioms isEven_four
-- 'isEven_four' does not depend on any axioms
#print axioms IsEven.add
-- 'IsEven.add' does not depend on any axioms
#print axioms not_isEven_one
-- 'not_isEven_one' depends on axioms: [propext]
#print axioms Le.trans
-- 'Le.trans' does not depend on any axioms
#print axioms Evaluator.bigStep_iff_eval
-- 'Evaluator.bigStep_iff_eval' depends on axioms: [propext]
