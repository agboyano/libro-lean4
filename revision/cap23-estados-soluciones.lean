-- Estados citados en F-soluciones-23.md. Ejecutar (tras `lake build`) con:  cd codigo && lake env lean ../revision/cap23-estados-soluciones.lean
import Cap23_Soluciones
open Evaluator
example : ¬ IsEven 5 := by
  intro h
  cases h with
  | add_two _ h =>
    trace_state
    cases h with
    | add_two _ h => trace_state; cases h
example {n : Nat} (h : IsEven n) : ¬ IsEven (n + 1) := by
  induction h with
  | zero => trace_state; exact not_isEven_one
  | add_two n _ ih =>
    trace_state
    intro h'
    exact ih h'.of_add_two
example {m n : Nat} (h : Le m n) : ∃ k, n = m + k := by
  induction h with
  | refl => exact ⟨0, rfl⟩
  | step _ ih =>
    trace_state
    obtain ⟨k, hk⟩ := ih
    exact ⟨k + 1, by omega⟩
example (n : Nat) : ¬ Le (n + 1) n := by
  intro h
  obtain ⟨k, hk⟩ := h.exists_add
  trace_state
  omega
example {m n : Nat} (h : Le m n) : Star Next m n := by
  induction h with
  | refl => exact .refl m
  | step _ ih => trace_state; exact ih.trans (.single (.intro _))
example {m n : Nat} (h : Star Next m n) : Le m n := by
  induction h with
  | refl a => exact .refl
  | step h rest ih =>
    trace_state
    cases h
    trace_state
    exact Le.trans (.step .refl) ih
example {env : Env} {e : Expr} {v w : Int}
    (hv : BigStep env e v) (hw : BigStep env e w) : v = w := by
  induction hv generalizing w with
  | num n => cases hw; rfl
  | var name v h =>
    cases hw with
    | var _ _ h' => trace_state; rw [h] at h'; trace_state; cases h'; rfl
  | add ha hb iha ihb =>
    trace_state
    cases hw with
    | add ha' hb' => trace_state; rw [iha ha', ihb hb']
  | sub ha hb iha ihb => exact bigStep_det (.sub ha hb) hw
  | mul ha hb iha ihb => exact bigStep_det (.mul ha hb) hw
  | div ha hb hy iha ihb => exact bigStep_det (.div ha hb hy) hw
example {env : Env} {e : Expr} {v w : Int}
    (hv : BigStep env e v) (hw : BigStep env e w) : v = w := by
  induction hv with
  | add ha hb iha ihb => trace_state; exact bigStep_det (.add ha hb) hw
  | _ => sorry
#check @MyAnd.rec
