-- Capítulo 23 — Soluciones de los ejercicios
-- Ejecutar con:  lake -q lean Cap23_Soluciones.lean   (desde la carpeta codigo/)
-- Requiere la toolchain leanprover/lean4:v4.36.0. Importa `Cap23`, que contiene las
-- definiciones del capítulo (`IsEven`, `Le`, `Star`, `Next`, `MyEq`, `BigStep`…).

import Cap23

-- --- Ejercicio 23.1 ---

theorem isEven_six : IsEven 6 :=
  .add_two 4 (.add_two 2 (.add_two 0 .zero))

example : IsEven 6 := by
  apply IsEven.add_two
  apply IsEven.add_two
  apply IsEven.add_two
  exact IsEven.zero

theorem not_isEven_five : ¬ IsEven 5 := by
  intro h
  cases h with
  | add_two _ h =>
    cases h with
    | add_two _ h => cases h

-- --- Ejercicio 23.2 ---

inductive IsOdd : Nat → Prop where
  | one : IsOdd 1
  | add_two (n : Nat) (h : IsOdd n) : IsOdd (n + 2)

theorem isOdd_three : IsOdd 3 := .add_two 1 .one

theorem not_isOdd_zero : ¬ IsOdd 0 := by
  intro h
  cases h

theorem IsOdd.of_isEven {n : Nat} (h : IsEven n) : IsOdd (n + 1) := by
  induction h with
  | zero => exact .one
  | add_two n _ ih => exact .add_two _ ih

theorem IsEven.of_isOdd {n : Nat} (h : IsOdd n) : IsEven (n + 1) := by
  induction h with
  | one => exact .add_two 0 .zero
  | add_two n _ ih => exact .add_two _ ih

-- --- Ejercicio 23.3 ---

theorem IsEven.not_succ {n : Nat} (h : IsEven n) : ¬ IsEven (n + 1) := by
  induction h with
  | zero => exact not_isEven_one
  | add_two n _ ih =>
    intro h'
    exact ih h'.of_add_two

-- --- Ejercicio 23.4 ---

theorem Le.succ_succ {m n : Nat} (h : Le m n) : Le (m + 1) (n + 1) := by
  induction h with
  | refl => exact .refl
  | step _ ih => exact .step ih

theorem Le.exists_add {m n : Nat} (h : Le m n) : ∃ k, n = m + k := by
  induction h with
  | refl => exact ⟨0, rfl⟩
  | step _ ih =>
    obtain ⟨k, hk⟩ := ih
    exact ⟨k + 1, by omega⟩

-- ERROR ESPERADO (la inversión directa no termina)
-- example (n : Nat) : ¬ Le (n + 1) n := by
--   intro h
--   cases h
--
-- Pruebas.lean:5:38: error: unsolved goals
-- case step
-- n✝ : Nat
-- h✝ : Le (n✝ + 1 + 1) n✝
-- ⊢ False

theorem Le.not_succ_self (n : Nat) : ¬ Le (n + 1) n := by
  intro h
  obtain ⟨k, hk⟩ := h.exists_add
  omega

-- --- Ejercicio 23.5 ---

inductive MyAnd (a b : Prop) : Prop where
  | intro (ha : a) (hb : b) : MyAnd a b

theorem myAnd_iff (a b : Prop) : MyAnd a b ↔ a ∧ b := by
  constructor
  · intro h
    cases h with
    | intro ha hb => exact ⟨ha, hb⟩
  · intro ⟨ha, hb⟩
    exact .intro ha hb

theorem MyEq.trans {α : Type} {a b c : α} (h₁ : MyEq a b) (h₂ : MyEq b c) : MyEq a c := by
  cases h₂
  exact h₁

#check @MyAnd.rec
-- @MyAnd.rec : {a b : Prop} →
--   {motive : MyAnd a b → Sort u_1} → ((ha : a) → (hb : b) → motive ⋯) → (t : MyAnd a b) → motive t

-- --- Ejercicio 23.6 ---

theorem star_of_le {m n : Nat} (h : Le m n) : Star Next m n := by
  induction h with
  | refl => exact .refl m
  | step _ ih => exact ih.trans (.single (.intro _))

theorem le_of_star {m n : Nat} (h : Star Next m n) : Le m n := by
  induction h with
  | refl a => exact .refl
  | step h rest ih =>
    cases h
    exact Le.trans (.step .refl) ih

-- --- Ejercicio 23.7 ---

namespace Evaluator

example : BigStep sampleEnv (.div (.sub (.var "x") (.var "y")) (.num 3)) 1 :=
  .div (.sub (.var "x" 5 rfl) (.var "y" 2 rfl)) (.num 3) (by decide)

theorem BigStep.var_inv {env : Env} {name : String} {v : Int}
    (h : BigStep env (.var name) v) : env name = some v := by
  cases h with
  | var _ _ h => exact h

theorem BigStep.add_inv {env : Env} {a b : Expr} {v : Int} (h : BigStep env (.add a b) v) :
    ∃ x y, BigStep env a x ∧ BigStep env b y ∧ v = x + y := by
  cases h with
  | add ha hb => exact ⟨_, _, ha, hb, rfl⟩

-- --- Ejercicio 23.8 ---

theorem bigStep_det {env : Env} {e : Expr} {v w : Int}
    (hv : BigStep env e v) (hw : BigStep env e w) : v = w := by
  induction hv generalizing w with
  | num n =>
    cases hw
    rfl
  | var name v h =>
    cases hw with
    | var _ _ h' =>
      rw [h] at h'
      cases h'
      rfl
  | add ha hb iha ihb =>
    cases hw with
    | add ha' hb' => rw [iha ha', ihb hb']
  | sub ha hb iha ihb =>
    cases hw with
    | sub ha' hb' => rw [iha ha', ihb hb']
  | mul ha hb iha ihb =>
    cases hw with
    | mul ha' hb' => rw [iha ha', ihb hb']
  | div ha hb hy iha ihb =>
    cases hw with
    | div ha' hb' hy' => rw [iha ha', ihb hb']

#print axioms bigStep_det
-- 'Evaluator.bigStep_det' does not depend on any axioms
#print axioms bigStep_deterministic
-- 'Evaluator.bigStep_deterministic' depends on axioms: [propext]

end Evaluator
