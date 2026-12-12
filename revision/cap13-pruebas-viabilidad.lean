import Cap13

/-
Pruebas de viabilidad del capítulo 13. Archivo de trabajo: NO forma parte del libro,
NO está en `roots` y usa tácticas que el lector no conoce hasta la Parte IV.

Sirve para garantizar que el diseño de `codigo/Cap13.lean` es verificable tal cual:
los capítulos 23 y 24 pueden partir de estos enunciados y de estas pruebas (y
mejorarlas). Comprobar desde la carpeta `codigo/`:

    lake build Cap13 && lake env lean ../revision/cap13-pruebas-viabilidad.lean

Compila sin errores ni avisos con leanprover/lean4:v4.36.0. Ningún teorema usa
`Classical.choice`; `simp` introduce `propext` y, en algunos, `Quot.sound`
(ver la salida de `#print axioms` al final).
-/
namespace Evaluator

-- Las ecuaciones de las definiciones valen por `rfl`.
example (env : Env) (n : Int) : eval env (.num n) = .ok n := rfl
example (env : Env) (a b : Expr) :
    eval env (.add a b) = (eval env a >>= fun x => eval env b >>= fun y => pure (x + y)) := rfl
example (a b : Expr) : compile (.add a b) = compile a ++ compile b ++ [.add] := rfl
example (env : Env) (i : Instr) (is : List Instr) (s : List Int) :
    run env (i :: is) s = (step env i s >>= fun next => run env is next) := rfl
example : eval Env.empty (.add (.num 1) (.num 2)) = .ok 3 := rfl
example : eval Env.empty (.div (.num 1) (.num 0)) = .error .divByZero := rfl
example : eval (Env.empty.set "x" 5) (.var "x") = .ok 5 := rfl
example : run Env.empty (compile (.add (.num 1) (.num 2))) [] = .ok [3] := rfl
example : simplify (.add (.num 1) (.num 2)) = .num 3 := rfl
example : simplify (.add (.var "x") (.num 0)) = .var "x" := rfl

/-! ## Capítulo 24: corrección del compilador -/

theorem run_append (env : Env) (is₁ is₂ : List Instr) (stack : List Int) :
    run env (is₁ ++ is₂) stack = (run env is₁ stack >>= fun next => run env is₂ next) := by
  induction is₁ generalizing stack with
  | nil => rfl
  | cons instr rest ih =>
    simp only [List.cons_append, run]
    cases step env instr stack with
    | error err => rfl
    | ok next => exact ih next

theorem compile_correct (env : Env) (e : Expr) (stack : List Int) :
    run env (compile e) stack = (eval env e).map (· :: stack) := by
  induction e generalizing stack with
  | num n => rfl
  | var name =>
    simp only [compile, run, step, eval]
    cases env name <;> rfl
  | add a b iha ihb =>
    simp only [compile, run_append, iha, ihb, eval]
    cases eval env a <;> cases eval env b <;> rfl
  | sub a b iha ihb =>
    simp only [compile, run_append, iha, ihb, eval]
    cases eval env a <;> cases eval env b <;> rfl
  | mul a b iha ihb =>
    simp only [compile, run_append, iha, ihb, eval]
    cases eval env a <;> cases eval env b <;> rfl
  | div a b iha ihb =>
    simp only [compile, run_append, iha, ihb, eval]
    cases eval env a with
    | error err => rfl
    | ok x =>
      cases eval env b with
      | error err => rfl
      | ok y =>
        by_cases h : y = 0
        · subst h; rfl
        · simp only [Except.map, bind, Except.bind, run, step, h, ite_false]; rfl

/-- La misma corrección, enunciada con `match` en lugar de `Except.map`. -/
theorem compile_correct' (env : Env) (e : Expr) (stack : List Int) :
    run env (compile e) stack =
      match eval env e with
      | .ok value => .ok (value :: stack)
      | .error err => .error err := by
  rw [compile_correct]; cases eval env e <;> rfl

theorem evalCompiled_eq (env : Env) (e : Expr) : evalCompiled env e = eval env e := by
  simp only [evalCompiled, compile_correct]
  cases eval env e <;> rfl

/-! ## Capítulo 24: `simplify` preserva `eval` -/

theorem eval_mkAdd (env : Env) (a b : Expr) : eval env (mkAdd a b) = eval env (.add a b) := by
  unfold mkAdd
  split
  · rfl
  · split
    · next h =>
      subst h
      simp only [eval, bind, Except.bind]
      cases eval env _ <;> simp only [pure, Except.pure, Int.zero_add]
    · rfl
  · split
    · next h =>
      subst h
      simp only [eval, bind, Except.bind]
      cases eval env _ <;> simp only [pure, Except.pure, Int.add_zero]
    · rfl
  · rfl

theorem eval_mkSub (env : Env) (a b : Expr) : eval env (mkSub a b) = eval env (.sub a b) := by
  unfold mkSub
  split <;> rfl

theorem eval_mkMul (env : Env) (a b : Expr) : eval env (mkMul a b) = eval env (.mul a b) := by
  unfold mkMul
  split
  · rfl
  · split
    · next h =>
      subst h
      simp only [eval, bind, Except.bind]
      cases eval env _ <;> simp only [pure, Except.pure, Int.one_mul]
    · rfl
  · split
    · next h =>
      subst h
      simp only [eval, bind, Except.bind]
      cases eval env _ <;> simp only [pure, Except.pure, Int.mul_one]
    · rfl
  · rfl

theorem eval_mkDiv (env : Env) (a b : Expr) : eval env (mkDiv a b) = eval env (.div a b) := by
  unfold mkDiv
  split
  · split
    · rfl
    · next h => simp only [eval, bind, Except.bind, h, ite_false]; rfl
  · rfl

theorem simplify_correct (env : Env) (e : Expr) : eval env (simplify e) = eval env e := by
  induction e with
  | num n => rfl
  | var name => rfl
  | add a b iha ihb => simp only [simplify, eval_mkAdd, eval, iha, ihb]
  | sub a b iha ihb => simp only [simplify, eval_mkSub, eval, iha, ihb]
  | mul a b iha ihb => simp only [simplify, eval_mkMul, eval, iha, ihb]
  | div a b iha ihb => simp only [simplify, eval_mkDiv, eval, iha, ihb]

/-- Las dos rutas del programa (`evaluate true` y `evaluate false`) coinciden. -/
theorem evaluate_eq (useMachine : Bool) (env : Env) (e : Expr) :
    evaluate useMachine env e = eval env e := by
  cases useMachine
  · rfl
  · simp only [evaluate, evalCompiled_eq, simplify_correct, ite_true]

/-- `eval` nunca devuelve el error de la máquina. -/
theorem eval_ne_underflow (env : Env) (e : Expr) : eval env e ≠ .error .stackUnderflow := by
  induction e with
  | num n => simp [eval]
  | var name => simp only [eval]; cases env name <;> simp
  | add a b iha ihb =>
    simp only [eval]; revert iha ihb
    cases eval env a <;> cases eval env b <;> simp_all [bind, Except.bind, pure, Except.pure]
  | sub a b iha ihb =>
    simp only [eval]; revert iha ihb
    cases eval env a <;> cases eval env b <;> simp_all [bind, Except.bind, pure, Except.pure]
  | mul a b iha ihb =>
    simp only [eval]; revert iha ihb
    cases eval env a <;> cases eval env b <;> simp_all [bind, Except.bind, pure, Except.pure]
  | div a b iha ihb =>
    simp only [eval]; revert iha ihb
    cases eval env a <;> cases eval env b <;> simp_all [bind, Except.bind, pure, Except.pure]
    split <;> simp [throw, throwThe, MonadExceptOf.throw]

/-! ## Capítulo 23: semántica relacional de paso grande -/

inductive BigStep (env : Env) : Expr → Int → Prop where
  | num (n : Int) : BigStep env (.num n) n
  | var (name : String) (v : Int) : env name = some v → BigStep env (.var name) v
  | add {a b : Expr} {x y : Int} : BigStep env a x → BigStep env b y → BigStep env (.add a b) (x + y)
  | sub {a b : Expr} {x y : Int} : BigStep env a x → BigStep env b y → BigStep env (.sub a b) (x - y)
  | mul {a b : Expr} {x y : Int} : BigStep env a x → BigStep env b y → BigStep env (.mul a b) (x * y)
  | div {a b : Expr} {x y : Int} : BigStep env a x → BigStep env b y → y ≠ 0 →
      BigStep env (.div a b) (x / y)

theorem eval_of_bigStep {env : Env} {e : Expr} {v : Int} (h : BigStep env e v) :
    eval env e = .ok v := by
  induction h with
  | num n => rfl
  | var name v hv => simp only [eval, hv]
  | add _ _ iha ihb => simp only [eval, iha, ihb]; rfl
  | sub _ _ iha ihb => simp only [eval, iha, ihb]; rfl
  | mul _ _ iha ihb => simp only [eval, iha, ihb]; rfl
  | div _ _ hy iha ihb => simp only [eval, iha, ihb, bind, Except.bind, hy, ite_false]; rfl

theorem bigStep_of_eval {env : Env} {e : Expr} {v : Int} (h : eval env e = .ok v) :
    BigStep env e v := by
  induction e generalizing v with
  | num n =>
    cases h; exact .num n
  | var name =>
    simp only [eval] at h
    cases hv : env name with
    | none => rw [hv] at h; cases h
    | some w => rw [hv] at h; cases h; exact .var name _ hv
  | add a b iha ihb =>
    simp only [eval] at h
    cases ha : eval env a with
    | error err => rw [ha] at h; cases h
    | ok x =>
      cases hb : eval env b with
      | error err => rw [ha, hb] at h; cases h
      | ok y => rw [ha, hb] at h; cases h; exact .add (iha ha) (ihb hb)
  | sub a b iha ihb =>
    simp only [eval] at h
    cases ha : eval env a with
    | error err => rw [ha] at h; cases h
    | ok x =>
      cases hb : eval env b with
      | error err => rw [ha, hb] at h; cases h
      | ok y => rw [ha, hb] at h; cases h; exact .sub (iha ha) (ihb hb)
  | mul a b iha ihb =>
    simp only [eval] at h
    cases ha : eval env a with
    | error err => rw [ha] at h; cases h
    | ok x =>
      cases hb : eval env b with
      | error err => rw [ha, hb] at h; cases h
      | ok y => rw [ha, hb] at h; cases h; exact .mul (iha ha) (ihb hb)
  | div a b iha ihb =>
    simp only [eval] at h
    cases ha : eval env a with
    | error err => rw [ha] at h; cases h
    | ok x =>
      cases hb : eval env b with
      | error err => rw [ha, hb] at h; cases h
      | ok y =>
        rw [ha, hb] at h
        by_cases hy : y = 0
        · subst hy; cases h
        · simp only [bind, Except.bind, hy, ite_false] at h
          cases h; exact .div (iha ha) (ihb hb) hy

theorem bigStep_iff_eval (env : Env) (e : Expr) (v : Int) :
    BigStep env e v ↔ eval env e = .ok v :=
  ⟨eval_of_bigStep, bigStep_of_eval⟩

#print axioms run_append
#print axioms compile_correct
#print axioms evalCompiled_eq
#print axioms simplify_correct
#print axioms evaluate_eq
#print axioms eval_ne_underflow
#print axioms bigStep_iff_eval

end Evaluator
