-- Capítulo 24 — Especificar y verificar funciones
-- Comprobar con:  lake build   (desde la carpeta codigo/)
--            o:   lake -q lean Cap24.lean   (para ver la salida de #eval y #print)
-- Requiere la toolchain leanprover/lean4:v4.36.0 (archivo lean-toolchain).
--
-- Importa `Cap10` (ordenación por inserción, `Sorting.insert` y `Sorting.insertionSort`)
-- y `Cap23` (que a su vez importa `Cap13`: el evaluador, el simplificador y la máquina
-- de pila, más `BigStep` y `Star`). Ninguna definición de esos capítulos se modifica.
-- Los bloques que fallan a propósito van comentados, tras la marca ERROR ESPERADO
-- y el mensaje real del compilador.

import Cap10
import Cap23

namespace Evaluator

-- --- 24.1 Especificaciones: tests, propiedades, teoremas ---

example : eval sampleEnv (simplify sample) = eval sampleEnv sample := rfl

#eval holdsForSamples fun e => sameResult (eval sampleEnv (simplify e)) (eval sampleEnv e)
-- true

-- --- 24.2 simplify preserva eval ---

theorem eval_mkAdd (env : Env) (a b : Expr) : eval env (mkAdd a b) = eval env (.add a b) := by
  fun_cases mkAdd a b with
  | case1 x y => rfl
  | case2 b hb =>
    rw [eval, eval]
    cases eval env b with
    | error err => rfl
    | ok y => simp [bind, Except.bind, pure, Except.pure]
  | case3 x b hb hx => rfl
  | case4 a ha =>
    rw [eval, eval]
    cases eval env a with
    | error err => rfl
    | ok x => simp [bind, Except.bind, pure, Except.pure]
  | case5 a y ha hy => rfl
  | case6 a b ha hb hab => rfl

theorem eval_mkSub (env : Env) (a b : Expr) : eval env (mkSub a b) = eval env (.sub a b) := by
  fun_cases mkSub a b with
  | case1 x y => rfl
  | case2 a b h => rfl

theorem eval_mkMul (env : Env) (a b : Expr) : eval env (mkMul a b) = eval env (.mul a b) := by
  fun_cases mkMul a b with
  | case1 x y => rfl
  | case2 b hb =>
    rw [eval, eval]
    cases eval env b with
    | error err => rfl
    | ok y => simp [bind, Except.bind, pure, Except.pure]
  | case3 x b hb hx => rfl
  | case4 a ha =>
    rw [eval, eval]
    cases eval env a with
    | error err => rfl
    | ok x => simp [bind, Except.bind, pure, Except.pure]
  | case5 a y ha hy => rfl
  | case6 a b ha hb hab => rfl

theorem eval_mkDiv (env : Env) (a b : Expr) : eval env (mkDiv a b) = eval env (.div a b) := by
  fun_cases mkDiv a b with
  | case1 x => rfl
  | case2 x y hy =>
    simp [eval, bind, Except.bind, pure, Except.pure, hy]
  | case3 a b h => rfl

theorem simplify_correct (env : Env) (e : Expr) : eval env (simplify e) = eval env e := by
  induction e with
  | num n => rfl
  | var name => rfl
  | add a b iha ihb => rw [simplify, eval_mkAdd, eval, iha, ihb, eval]
  | sub a b iha ihb => rw [simplify, eval_mkSub, eval, iha, ihb, eval]
  | mul a b iha ihb => rw [simplify, eval_mkMul, eval, iha, ihb, eval]
  | div a b iha ihb => rw [simplify, eval_mkDiv, eval, iha, ihb, eval]

def mkMulBad (a b : Expr) : Expr :=
  match a, b with
  | e, .num y => if y = 0 then .num 0 else .mul e (.num y)
  | _, _ => .mul a b

-- ERROR ESPERADO (la regla `e * 0 = 0` no preserva los errores)
-- theorem eval_mkMulBad (env : Env) (a b : Expr) :
--     eval env (mkMulBad a b) = eval env (.mul a b) := by
--   fun_cases mkMulBad a b with
--   | case1 a =>
--     rw [eval, eval]
--     cases eval env a with
--     | error err => rfl
--     | ok x => simp [eval, bind, Except.bind, pure, Except.pure]
--   | case2 a y hy => rfl
--   | case3 a b h => rfl
--
-- Pruebas.lean:10:19: error: Tactic `rfl` failed: The left-hand side
--   Except.ok 0
-- is not definitionally equal to the right-hand side
--   do
--     let x ← Except.error err
--     let y ← eval env (Expr.num 0)
--     pure (x * y)
--
-- case case1.error
-- env : Env
-- a : Expr
-- err : EvalError
-- ⊢ Except.ok 0 = do
--     let x ← Except.error err
--     let y ← eval env (Expr.num 0)
--     pure (x * y)

theorem mkMulBad_wrong :
    eval Env.empty (mkMulBad (.var "x") (.num 0)) ≠ eval Env.empty (.mul (.var "x") (.num 0)) := by
  intro h
  cases h

-- --- 24.3 Corrección del compilador a la máquina de pila ---

theorem run_append (env : Env) (is₁ is₂ : List Instr) (stack : List Int) :
    run env (is₁ ++ is₂) stack = (run env is₁ stack >>= fun next => run env is₂ next) := by
  induction is₁ generalizing stack with
  | nil => rfl
  | cons instr rest ih =>
    rw [List.cons_append, run, run]
    cases step env instr stack with
    | error err => rfl
    | ok next => exact ih next

theorem compile_correct (env : Env) (e : Expr) (stack : List Int) :
    run env (compile e) stack =
      match eval env e with
      | .ok v => .ok (v :: stack)
      | .error err => .error err := by
  induction e generalizing stack with
  | num n => rfl
  | var name =>
    rw [compile, run, step, eval]
    cases env name with
    | none => rfl
    | some v => rfl
  | add a b iha ihb =>
    simp only [compile, run_append, iha, ihb, eval]
    cases eval env a with
    | error err => rfl
    | ok x =>
      cases eval env b with
      | error err => rfl
      | ok y => rfl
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
          rfl
        · simp [bind, Except.bind, pure, Except.pure, run, step, hy]
  | sub a b iha ihb =>
    simp only [compile, run_append, iha, ihb, eval]
    cases eval env a <;> cases eval env b <;> rfl
  | mul a b iha ihb =>
    simp only [compile, run_append, iha, ihb, eval]
    cases eval env a <;> cases eval env b <;> rfl

theorem evalCompiled_eq (env : Env) (e : Expr) : evalCompiled env e = eval env e := by
  rw [evalCompiled, compile_correct]
  cases eval env e with
  | error err => rfl
  | ok v => rfl

theorem evaluate_eq (useMachine : Bool) (env : Env) (e : Expr) :
    evaluate useMachine env e = eval env e := by
  cases useMachine with
  | false => rfl
  | true =>
    show evalCompiled env (simplify e) = eval env e
    rw [evalCompiled_eq, simplify_correct]

inductive MStep (env : Env) : List Instr × List Int → List Instr × List Int → Prop where
  | intro {instr : Instr} {rest : List Instr} {stack next : List Int}
      (h : step env instr stack = .ok next) : MStep env (instr :: rest, stack) (rest, next)

theorem star_of_run {env : Env} {code : List Instr} {stack final : List Int}
    (h : run env code stack = .ok final) : Star (MStep env) (code, stack) ([], final) := by
  induction code generalizing stack with
  | nil =>
    cases h
    exact .refl _
  | cons instr rest ih =>
    rw [run] at h
    cases hs : step env instr stack with
    | error err =>
      rw [hs] at h
      cases h
    | ok next =>
      rw [hs] at h
      exact .step (.intro hs) (ih h)

end Evaluator

-- --- 24.4 Ordenación: definir «ordenada» y «permutación» ---

namespace Sorting

inductive Sorted : List Nat → Prop where
  | nil : Sorted []
  | single (x : Nat) : Sorted [x]
  | cons {x y : Nat} {rest : List Nat} (h : x ≤ y) (tail : Sorted (y :: rest)) :
      Sorted (x :: y :: rest)

example : Sorted [1, 2, 2, 5] :=
  .cons (by decide) (.cons (by decide) (.cons (by decide) (.single 5)))

example : ¬ Sorted [2, 1] := by
  intro h
  cases h with
  | cons h _ => omega

def badSort (_ : List Nat) : List Nat := []

theorem badSort_sorted (l : List Nat) : Sorted (badSort l) := .nil

inductive Perm : List Nat → List Nat → Prop where
  | nil : Perm [] []
  | cons (x : Nat) {l₁ l₂ : List Nat} (h : Perm l₁ l₂) : Perm (x :: l₁) (x :: l₂)
  | swap (x y : Nat) (l : List Nat) : Perm (x :: y :: l) (y :: x :: l)
  | trans {l₁ l₂ l₃ : List Nat} (h₁ : Perm l₁ l₂) (h₂ : Perm l₂ l₃) : Perm l₁ l₃

example : Perm [1, 2, 3] [3, 1, 2] :=
  .trans (.cons 1 (.swap 2 3 [])) (.swap 1 3 [2])

theorem Perm.refl (l : List Nat) : Perm l l := by
  induction l with
  | nil => exact .nil
  | cons x xs ih => exact .cons x ih

theorem Perm.length_eq {l₁ l₂ : List Nat} (h : Perm l₁ l₂) : l₁.length = l₂.length := by
  induction h with
  | nil => rfl
  | cons x _ ih => simp [ih]
  | swap x y l => simp
  | trans _ _ ih₁ ih₂ => rw [ih₁, ih₂]

-- --- 24.5 La ordenación por inserción es correcta ---

theorem insert_perm (x : Nat) (l : List Nat) : Perm (x :: l) (insert x l) := by
  fun_induction insert x l with
  | case1 => exact .refl [x]
  | case2 y ys h => exact .refl (x :: y :: ys)
  | case3 y ys h ih => exact .trans (.swap x y ys) (.cons y ih)

theorem insertionSort_perm (l : List Nat) : Perm l (insertionSort l) := by
  induction l with
  | nil => exact .nil
  | cons x xs ih =>
    rw [insertionSort]
    exact .trans (.cons x ih) (insert_perm x (insertionSort xs))

theorem insert_sorted (x : Nat) {l : List Nat} (h : Sorted l) : Sorted (insert x l) := by
  induction h with
  | nil => exact .single x
  | single y =>
    by_cases hxy : x ≤ y
    · simp [insert, hxy]
      exact .cons hxy (.single y)
    · simp [insert, hxy]
      exact .cons (by omega) (.single x)
  | @cons y z rest hyz tail ih =>
    by_cases hxy : x ≤ y
    · simp [insert, hxy]
      exact .cons hxy (.cons hyz tail)
    · by_cases hxz : x ≤ z
      · simp [insert, hxy, hxz] at ih ⊢
        exact .cons (by omega) ih
      · simp [insert, hxy, hxz] at ih ⊢
        exact .cons hyz ih

theorem insertionSort_sorted (l : List Nat) : Sorted (insertionSort l) := by
  induction l with
  | nil => exact .nil
  | cons x xs ih => exact insert_sorted x ih

theorem insertionSort_correct (l : List Nat) :
    Sorted (insertionSort l) ∧ Perm l (insertionSort l) :=
  ⟨insertionSort_sorted l, insertionSort_perm l⟩

-- --- 24.6 Verificación intrínseca: devolver un subtipo ---

def sort (l : List Nat) : { r : List Nat // Sorted r ∧ Perm l r } :=
  ⟨insertionSort l, insertionSort_correct l⟩

#eval (sort [3, 1, 2]).val    -- [1, 2, 3]

def SortedList : Type := { l : List Nat // Sorted l }

def SortedList.empty : SortedList := ⟨[], .nil⟩

def SortedList.insert (x : Nat) (s : SortedList) : SortedList :=
  ⟨Sorting.insert x s.val, insert_sorted x s.property⟩

def SortedList.ofList : List Nat → SortedList
  | [] => .empty
  | x :: xs => (SortedList.ofList xs).insert x

#eval (SortedList.ofList [3, 1, 2]).val    -- [1, 2, 3]

end Sorting

-- --- 24.7 Qué confía uno al final ---

#print axioms Evaluator.simplify_correct
-- 'Evaluator.simplify_correct' depends on axioms: [propext]
#print axioms Evaluator.compile_correct
-- 'Evaluator.compile_correct' depends on axioms: [propext, Quot.sound]
#print axioms Evaluator.evaluate_eq
-- 'Evaluator.evaluate_eq' depends on axioms: [propext, Quot.sound]
#print axioms Sorting.insert_perm
-- 'Sorting.insert_perm' does not depend on any axioms
#print axioms Sorting.insertionSort_correct
-- 'Sorting.insertionSort_correct' depends on axioms: [propext, Quot.sound]
#print axioms Sorting.sort
-- 'Sorting.sort' depends on axioms: [propext, Quot.sound]
