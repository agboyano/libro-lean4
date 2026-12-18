-- Estados citados en F-soluciones-24.md. Ejecutar (tras `lake build`) con:  cd codigo && lake env lean ../revision/cap24-estados-soluciones.lean
import Cap24_Soluciones
namespace Sorting
example : ¬ Sorted [1, 3, 2] := by
  intro h
  cases h with
  | cons _ tail =>
    trace_state
    cases tail with
    | cons h _ => trace_state; omega
example {l₁ l₂ : List Nat} (h : Perm l₁ l₂) : Perm l₂ l₁ := by
  induction h with
  | nil => exact .nil
  | cons x _ ih => exact .cons x ih
  | swap x y l => trace_state; exact .swap y x l
  | trans _ _ ih₁ ih₂ => trace_state; exact .trans ih₂ ih₁
example (n : Nat) : Sorted (zeros n) := by
  induction n with
  | zero => exact .nil
  | succ k ih =>
    trace_state
    cases k with
    | zero => exact .single 0
    | succ j => trace_state; exact .cons (Nat.le_refl 0) ih
example {l : List Nat} (h : Sorted l) : insertionSort l = l := by
  induction h with
  | nil => rfl
  | single x => rfl
  | @cons x y rest hxy tail ih =>
    trace_state
    rw [insertionSort, ih]
    trace_state
    exact insert_of_sorted (.cons hxy tail)
end Sorting
namespace Evaluator
example (env : Env) (a b : Expr) : eval env (mkSub' a b) = eval env (.sub a b) := by
  fun_cases mkSub' a b with
  | case1 x y => rfl
  | case2 a ha => trace_state; exact eval_mkSub' env a (.num 0)
  | case3 a y ha hy => rfl
  | case4 a b h₁ h₂ => rfl
example {env : Env} {e : Expr} {v : Int} (h : BigStep env e v) : evalOrZero env e = v := by
  induction h with
  | var name v h => trace_state; rw [evalOrZero, h]; trace_state; rfl
  | add ha hb iha ihb => trace_state; rw [evalOrZero, iha, ihb]
  | _ => sorry
example {env : Env} {c₁ c₂ : List Instr × List Int}
    (h : Star (MStep env) c₁ c₂) {final : List Int}
    (h₂ : run env c₂.1 c₂.2 = .ok final) : run env c₁.1 c₁.2 = .ok final := by
  induction h with
  | refl => exact h₂
  | step hstep rest ih =>
    trace_state
    cases hstep with
    | intro hs =>
      trace_state
      rw [run, hs]
      trace_state
      exact ih h₂
example {env : Env} {code : List Instr} {stack final : List Int}
    (h : Star (MStep env) (code, stack) ([], final)) : run env code stack = .ok final := by
  induction h with
  | refl => sorry
  | step hstep rest ih => sorry
end Evaluator
