-- Estados citados en 23-predicados-inductivos.md. Ejecutar (tras `lake build`) con:
--   cd codigo && lake env lean ../revision/cap23-estados.lean
import Cap23
open Evaluator

-- 23.2
example : IsEven 4 := by
  apply IsEven.add_two
  trace_state
  apply IsEven.add_two
  trace_state
  exact IsEven.zero

-- 23.3
example {n : Nat} (h : IsEven n) : ∃ k, n = 2 * k := by
  induction h with
  | zero => trace_state; exact ⟨0, rfl⟩
  | add_two n h ih =>
    trace_state
    obtain ⟨k, hk⟩ := ih
    trace_state
    exact ⟨k + 1, by omega⟩

example (k : Nat) : IsEven (2 * k) := by
  induction k with
  | zero => exact .zero
  | succ k ih => trace_state; exact .add_two _ ih

example {m n : Nat} (hm : IsEven m) (hn : IsEven n) : IsEven (m + n) := by
  induction hn with
  | zero => trace_state; exact hm
  | add_two n _ ih => trace_state; exact .add_two _ ih

example {n : Nat} (h : IsEven (n + 2)) : IsEven n := by
  cases h with
  | add_two _ h' => trace_state; exact h'

example : ¬ IsEven 3 := by
  intro h
  cases h with
  | add_two _ h' => trace_state; cases h'

example (n : Nat) : IsEven n ↔ isEven n = true := by
  fun_induction isEven n with
  | case1 => trace_state; simp [IsEven.zero]
  | case2 => trace_state; simp [not_isEven_one]
  | case3 n ih =>
    trace_state
    rw [← ih]
    trace_state
    exact ⟨IsEven.of_add_two, IsEven.add_two n⟩

-- 23.4
example {α : Type} {a b : α} (h : MyEq a b) : MyEq b a := by
  trace_state
  cases h
  trace_state
  exact .refl

-- 23.5
example {a b c : Nat} (h₁ : Le a b) (h₂ : Le b c) : Le a c := by
  induction h₂ with
  | refl => trace_state; exact h₁
  | step h ih => trace_state; exact .step ih

example {α : Type} {r : α → α → Prop} {x y z : α}
    (h₁ : Star r x y) (h₂ : Star r y z) : Star r x z := by
  induction h₁ with
  | refl => trace_state; exact h₂
  | step h rest ih => trace_state; exact .step h (ih h₂)

-- 23.7
example (v : Int) : ¬ BigStep Env.empty (.var "z") v := by
  intro h
  cases h with
  | var _ _ h => trace_state; cases h

example (env : Env) (a : Expr) (v : Int) : ¬ BigStep env (.div a (.num 0)) v := by
  intro h
  cases h with
  | div ha hb hy =>
    trace_state
    cases hb
    trace_state
    exact hy rfl

-- 23.8
example {env : Env} {e : Expr} {v : Int} (h : BigStep env e v) : eval env e = .ok v := by
  induction h with
  | num n => rfl
  | var name v h => trace_state; rw [eval, h]
  | add ha hb iha ihb =>
    trace_state
    rw [eval, iha, ihb]
    trace_state
    rfl
  | sub ha hb iha ihb => rw [eval, iha, ihb]; rfl
  | mul ha hb iha ihb => rw [eval, iha, ihb]; rfl
  | div ha hb hy iha ihb =>
    rw [eval, iha, ihb]
    trace_state
    simp [bind, Except.bind, hy]
    trace_state
    rfl

example {env : Env} {e : Expr} {v : Int} (h : eval env e = .ok v) : BigStep env e v := by
  induction e generalizing v with
  | num n => trace_state; cases h; trace_state; exact .num n
  | var name =>
    rw [eval] at h
    trace_state
    cases hv : env name with
    | none => rw [hv] at h; trace_state; cases h
    | some w => rw [hv] at h; trace_state; cases h; exact .var name _ hv
  | add a b iha ihb =>
    trace_state
    rw [eval] at h
    trace_state
    cases ha : eval env a with
    | error err => rw [ha] at h; trace_state; cases h
    | ok x =>
      cases hb : eval env b with
      | error err => rw [ha, hb] at h; cases h
      | ok y =>
        rw [ha, hb] at h
        trace_state
        cases h
        trace_state
        exact .add (iha ha) (ihb hb)
  | sub a b iha ihb => exact bigStep_of_eval h
  | mul a b iha ihb => exact bigStep_of_eval h
  | div a b iha ihb =>
    rw [eval] at h
    cases ha : eval env a with
    | error err => rw [ha] at h; cases h
    | ok x =>
      cases hb : eval env b with
      | error err => rw [ha, hb] at h; cases h
      | ok y =>
        rw [ha, hb] at h
        trace_state
        by_cases hy : y = 0
        · subst hy
          trace_state
          cases h
        · trace_state
          simp [bind, Except.bind, hy] at h
          trace_state
          cases h
          exact .div (iha ha) (ihb hb) hy

example {env : Env} {e : Expr} {v w : Int}
    (hv : BigStep env e v) (hw : BigStep env e w) : v = w := by
  have h₁ := eval_of_bigStep hv
  have h₂ := eval_of_bigStep hw
  rw [h₁] at h₂
  trace_state
  cases h₂
  rfl
