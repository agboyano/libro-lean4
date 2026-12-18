-- Capítulo 24 — Soluciones de los ejercicios
-- Ejecutar con:  lake -q lean Cap24_Soluciones.lean   (desde la carpeta codigo/)
-- Requiere la toolchain leanprover/lean4:v4.36.0. Importa `Cap24`, que contiene las
-- definiciones y los teoremas del capítulo.

import Cap24

-- --- Ejercicio 24.1 ---

namespace Sorting

example : Sorted [3, 3, 7] := .cons (by decide) (.cons (by decide) (.single 7))

example : ¬ Sorted [1, 3, 2] := by
  intro h
  cases h with
  | cons _ tail =>
    cases tail with
    | cons h _ => omega

example : Perm [1, 2, 3] [2, 3, 1] :=
  .trans (.swap 1 2 [3]) (.cons 2 (.swap 1 3 []))

end Sorting

-- --- Ejercicio 24.2 ---

namespace Evaluator

def mkSub' (a b : Expr) : Expr :=
  match a, b with
  | .num x, .num y => .num (x - y)
  | e, .num y => if y = 0 then e else .sub e (.num y)
  | _, _ => .sub a b

theorem eval_mkSub' (env : Env) (a b : Expr) : eval env (mkSub' a b) = eval env (.sub a b) := by
  fun_cases mkSub' a b with
  | case1 x y => rfl
  | case2 a ha =>
    rw [eval, eval]
    cases eval env a with
    | error err => rfl
    | ok x => simp [bind, Except.bind, pure, Except.pure]
  | case3 a y ha hy => rfl
  | case4 a b h₁ h₂ => rfl

theorem sub_self_wrong :
    eval Env.empty (.num 0) ≠ eval Env.empty (.sub (.var "x") (.var "x")) := by
  intro h
  cases h

-- --- Ejercicio 24.3 ---

theorem evalOrZero_of_bigStep {env : Env} {e : Expr} {v : Int} (h : BigStep env e v) :
    evalOrZero env e = v := by
  induction h with
  | num n => rfl
  | var name v h =>
    rw [evalOrZero, h]
    rfl
  | add ha hb iha ihb => rw [evalOrZero, iha, ihb]
  | sub ha hb iha ihb => rw [evalOrZero, iha, ihb]
  | mul ha hb iha ihb => rw [evalOrZero, iha, ihb]
  | div ha hb hy iha ihb => rw [evalOrZero, iha, ihb]

theorem eval_refines {env : Env} {e : Expr} {v : Int} (h : eval env e = .ok v) :
    evalOrZero env e = v :=
  evalOrZero_of_bigStep (bigStep_of_eval h)

end Evaluator

-- --- Ejercicio 24.4 ---

namespace Sorting

theorem Perm.symm {l₁ l₂ : List Nat} (h : Perm l₁ l₂) : Perm l₂ l₁ := by
  induction h with
  | nil => exact .nil
  | cons x _ ih => exact .cons x ih
  | swap x y l => exact .swap y x l
  | trans _ _ ih₁ ih₂ => exact .trans ih₂ ih₁

theorem insertionSort_length (l : List Nat) : (insertionSort l).length = l.length := by
  rw [(insertionSort_perm l).length_eq]

-- --- Ejercicio 24.5 ---

theorem Sorted.tail {x : Nat} {l : List Nat} (h : Sorted (x :: l)) : Sorted l := by
  cases h with
  | single => exact .nil
  | cons _ tail => exact tail

def SortedList.tail (s : SortedList) : SortedList :=
  match s with
  | ⟨[], _⟩ => .empty
  | ⟨_ :: l, h⟩ => ⟨l, h.tail⟩

#eval (SortedList.ofList [3, 1, 2]).tail.val    -- [2, 3]

-- --- Ejercicio 24.6 ---

def zeros : Nat → List Nat
  | 0 => []
  | n + 1 => 0 :: zeros n

theorem zeros_length (n : Nat) : (zeros n).length = n := by
  induction n with
  | zero => rfl
  | succ k ih => simp [zeros, ih]

theorem zeros_sorted (n : Nat) : Sorted (zeros n) := by
  induction n with
  | zero => exact .nil
  | succ k ih =>
    cases k with
    | zero => exact .single 0
    | succ j => exact .cons (Nat.le_refl 0) ih

def fakeSort (l : List Nat) : List Nat := zeros l.length

theorem fakeSort_spec (l : List Nat) :
    (fakeSort l).length = l.length ∧ Sorted (fakeSort l) :=
  ⟨zeros_length l.length, zeros_sorted l.length⟩

#eval fakeSort [3, 1, 2]    -- [0, 0, 0]

-- --- Ejercicio 24.7 ---

theorem insert_of_sorted {x : Nat} {l : List Nat} (h : Sorted (x :: l)) :
    insert x l = x :: l := by
  cases h with
  | single => rfl
  | cons hxy _ => simp [insert, hxy]

theorem insertionSort_of_sorted {l : List Nat} (h : Sorted l) : insertionSort l = l := by
  induction h with
  | nil => rfl
  | single x => rfl
  | @cons x y rest hxy tail ih =>
    rw [insertionSort, ih]
    exact insert_of_sorted (.cons hxy tail)

theorem insertionSort_idempotent (l : List Nat) :
    insertionSort (insertionSort l) = insertionSort l :=
  insertionSort_of_sorted (insertionSort_sorted l)

end Sorting

-- --- Ejercicio 24.8 ---

namespace Evaluator

theorem run_of_star_aux {env : Env} {c₁ c₂ : List Instr × List Int}
    (h : Star (MStep env) c₁ c₂) {final : List Int}
    (h₂ : run env c₂.1 c₂.2 = .ok final) : run env c₁.1 c₁.2 = .ok final := by
  induction h with
  | refl => exact h₂
  | step hstep rest ih =>
    cases hstep with
    | intro hs =>
      rw [run, hs]
      exact ih h₂

theorem run_of_star {env : Env} {code : List Instr} {stack final : List Int}
    (h : Star (MStep env) (code, stack) ([], final)) : run env code stack = .ok final :=
  run_of_star_aux h rfl

#print axioms run_of_star
-- 'Evaluator.run_of_star' depends on axioms: [propext]

end Evaluator
