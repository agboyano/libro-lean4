-- Estados y errores citados en 24-verificacion.md. Ejecutar (tras `lake build`) con:
--   cd codigo && lake env lean ../revision/cap24-estados.lean
import Cap24
namespace Evaluator

-- 24.2
example (env : Env) (a b : Expr) : eval env (mkAdd a b) = eval env (.add a b) := by
  fun_cases mkAdd a b with
  | case1 x y => trace_state; rfl
  | case2 b hb =>
    trace_state
    rw [eval, eval]
    trace_state
    cases eval env b with
    | error err => trace_state; rfl
    | ok y => trace_state; simp [bind, Except.bind, pure, Except.pure]
  | case3 x b hb hx => trace_state; rfl
  | case4 a ha =>
    rw [eval, eval]
    cases eval env a with
    | error err => rfl
    | ok x => simp [bind, Except.bind, pure, Except.pure]
  | case5 a y ha hy => rfl
  | case6 a b ha hb hab => trace_state; rfl

example (env : Env) (a b : Expr) : eval env (mkDiv a b) = eval env (.div a b) := by
  fun_cases mkDiv a b with
  | case1 x => trace_state; rfl
  | case2 x y hy =>
    trace_state
    simp [eval, bind, Except.bind, hy]
    trace_state
    rfl
  | case3 a b h => rfl

example (env : Env) (e : Expr) : eval env (simplify e) = eval env e := by
  induction e with
  | add a b iha ihb =>
    trace_state
    rw [simplify]
    trace_state
    rw [eval_mkAdd, eval, iha, ihb]
    trace_state
    rw [eval]
  | _ => exact simplify_correct env _

-- ERROR (24.2): la regla e * 0 = 0
theorem eval_mkMulBad (env : Env) (a b : Expr) :
    eval env (mkMulBad a b) = eval env (.mul a b) := by
  fun_cases mkMulBad a b with
  | case1 a =>
    rw [eval, eval]
    cases eval env a with
    | error err => rfl
    | ok x => simp [eval, bind, Except.bind, pure, Except.pure]
  | case2 a y hy => rfl
  | case3 a b h => rfl

-- 24.3
example (env : Env) (is₁ is₂ : List Instr) (stack : List Int) :
    run env (is₁ ++ is₂) stack = (run env is₁ stack >>= fun next => run env is₂ next) := by
  induction is₁ generalizing stack with
  | nil => trace_state; rfl
  | cons instr rest ih =>
    trace_state
    rw [List.cons_append, run, run]
    trace_state
    cases step env instr stack with
    | error err => rfl
    | ok next => trace_state; exact ih next

-- sin generalizar la pila
example (env : Env) (e : Expr) :
    run env (compile e) [] =
      match eval env e with
      | .ok v => .ok [v]
      | .error err => .error err := by
  induction e with
  | add a b iha ihb =>
    trace_state
    simp only [compile, run_append, iha]
    trace_state
    sorry
  | _ => sorry

-- ERROR (24.3): rw no reescribe bajo un ligador
example (env : Env) (a b : Expr) (stack : List Int)
    (iha : ∀ stack, run env (compile a) stack =
      match eval env a with
      | .ok v => .ok (v :: stack)
      | .error err => .error err)
    (ihb : ∀ stack, run env (compile b) stack =
      match eval env b with
      | .ok v => .ok (v :: stack)
      | .error err => .error err) :
    run env (compile (.add a b)) stack =
      match eval env (.add a b) with
      | .ok v => .ok (v :: stack)
      | .error err => .error err := by
  rw [compile, run_append, run_append, iha, ihb]

example (env : Env) (e : Expr) (stack : List Int) :
    run env (compile e) stack =
      match eval env e with
      | .ok v => .ok (v :: stack)
      | .error err => .error err := by
  induction e generalizing stack with
  | var name =>
    rw [compile, run, step, eval]
    trace_state
    cases env name with
    | none => rfl
    | some v => rfl
  | add a b iha ihb =>
    trace_state
    simp only [compile, run_append, iha, ihb, eval]
    trace_state
    cases eval env a with
    | error err => trace_state; rfl
    | ok x =>
      cases eval env b with
      | error err => rfl
      | ok y => trace_state; rfl
  | div a b iha ihb =>
    simp only [compile, run_append, iha, ihb, eval]
    cases eval env a with
    | error err => rfl
    | ok x =>
      cases eval env b with
      | error err => rfl
      | ok y =>
        by_cases hy : y = 0
        · subst hy
          trace_state
          rfl
        · trace_state
          simp [bind, Except.bind, run, step, hy]
          trace_state
          rfl
  | _ => exact compile_correct env _ stack

example (env : Env) (e : Expr) : evalCompiled env e = eval env e := by
  rw [evalCompiled, compile_correct]
  trace_state
  cases eval env e with
  | error err => rfl
  | ok v => trace_state; rfl

example (useMachine : Bool) (env : Env) (e : Expr) :
    evaluate useMachine env e = eval env e := by
  cases useMachine with
  | false => trace_state; rfl
  | true => trace_state; simp [evaluate, evalCompiled_eq, simplify_correct]

example {env : Env} {code : List Instr} {stack final : List Int}
    (h : run env code stack = .ok final) : Star (MStep env) (code, stack) ([], final) := by
  induction code generalizing stack with
  | nil =>
    trace_state
    cases h
    exact .refl _
  | cons instr rest ih =>
    rw [run] at h
    trace_state
    cases hs : step env instr stack with
    | error err =>
      rw [hs] at h
      cases h
    | ok next =>
      rw [hs] at h
      trace_state
      exact .step (.intro hs) (ih h)

end Evaluator

namespace Sorting

-- 24.4
example : ¬ Sorted [2, 1] := by
  intro h
  cases h with
  | cons h _ => trace_state; omega

example {l₁ l₂ : List Nat} (h : Perm l₁ l₂) : l₁.length = l₂.length := by
  induction h with
  | nil => rfl
  | cons x _ ih => trace_state; simp [ih]
  | swap x y l => trace_state; simp
  | trans _ _ ih₁ ih₂ => trace_state; rw [ih₁, ih₂]

-- 24.5
example (x : Nat) (l : List Nat) : Perm (x :: l) (insert x l) := by
  fun_induction insert x l with
  | case1 => trace_state; exact .refl [x]
  | case2 y ys h => trace_state; exact .refl (x :: y :: ys)
  | case3 y ys h ih => trace_state; exact .trans (.swap x y ys) (.cons y ih)

example (l : List Nat) : Perm l (insertionSort l) := by
  induction l with
  | nil => exact .nil
  | cons x xs ih =>
    trace_state
    rw [insertionSort]
    trace_state
    exact .trans (.cons x ih) (insert_perm x (insertionSort xs))

example (x : Nat) (l : List Nat) (h : Sorted l) : Sorted (insert x l) := by
  fun_induction insert x l with
  | case1 => exact .single x
  | case2 y ys hxy => exact .cons hxy h
  | case3 y ys hxy ih => trace_state; sorry

example (x : Nat) {l : List Nat} (h : Sorted l) : Sorted (insert x l) := by
  induction h with
  | nil => trace_state; exact .single x
  | single y =>
    trace_state
    by_cases hxy : x ≤ y
    · simp [insert, hxy]
      trace_state
      exact .cons hxy (.single y)
    · simp [insert, hxy]
      trace_state
      exact .cons (by omega) (.single x)
  | @cons y z rest hyz tail ih =>
    trace_state
    by_cases hxy : x ≤ y
    · simp [insert, hxy]
      trace_state
      exact .cons hxy (.cons hyz tail)
    · by_cases hxz : x ≤ z
      · simp [insert, hxy, hxz] at ih ⊢
        trace_state
        exact .cons (by omega) ih
      · simp [insert, hxy, hxz] at ih ⊢
        trace_state
        exact .cons hyz ih

example (l : List Nat) : Sorted (insertionSort l) := by
  induction l with
  | nil => exact .nil
  | cons x xs ih => trace_state; exact insert_sorted x ih

end Sorting
