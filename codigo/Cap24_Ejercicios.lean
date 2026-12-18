-- Capítulo 24 — Ejercicios
-- Sustituye cada `sorry` por una prueba o una definición. Mientras queden, Lean avisa con
--   warning: declaration uses `sorry`
-- al ejecutar  lake -q lean Cap24_Ejercicios.lean  (desde la carpeta codigo/, tras `lake build`).
-- Importa `Cap24`: están disponibles todas las definiciones y teoremas del capítulo
-- (y, a través de él, los de `Cap10`, `Cap13` y `Cap23`).

import Cap24

-- --- Ejercicio 24.1 (★) ---

namespace Sorting

example : Sorted [3, 3, 7] := sorry

example : Perm [1, 2, 3] [2, 3, 1] := sorry

example : ¬ Sorted [1, 3, 2] := sorry

end Sorting

-- --- Ejercicio 24.2 (★★) ---

namespace Evaluator

def mkSub' (a b : Expr) : Expr :=
  match a, b with
  | .num x, .num y => .num (x - y)
  | e, .num y => if y = 0 then e else .sub e (.num y)
  | _, _ => .sub a b

theorem eval_mkSub' (env : Env) (a b : Expr) : eval env (mkSub' a b) = eval env (.sub a b) := sorry

theorem sub_self_wrong :
    eval Env.empty (.num 0) ≠ eval Env.empty (.sub (.var "x") (.var "x")) := sorry

-- --- Ejercicio 24.3 (★★) ---

theorem evalOrZero_of_bigStep {env : Env} {e : Expr} {v : Int} (h : BigStep env e v) :
    evalOrZero env e = v := sorry

theorem eval_refines {env : Env} {e : Expr} {v : Int} (h : eval env e = .ok v) :
    evalOrZero env e = v := sorry

end Evaluator

-- --- Ejercicio 24.4 (★★) ---

namespace Sorting

theorem Perm.symm {l₁ l₂ : List Nat} (h : Perm l₁ l₂) : Perm l₂ l₁ := sorry

theorem insertionSort_length (l : List Nat) : (insertionSort l).length = l.length := sorry

-- --- Ejercicio 24.5 (★★) ---

theorem Sorted.tail {x : Nat} {l : List Nat} (h : Sorted (x :: l)) : Sorted l := sorry

def SortedList.tail (s : SortedList) : SortedList := sorry

-- --- Ejercicio 24.6 (★★) ---

-- Escribe aquí tu función y el teorema que dice que cumple la especificación.

-- --- Ejercicio 24.7 (★★★) ---

theorem insert_of_sorted {x : Nat} {l : List Nat} (h : Sorted (x :: l)) :
    insert x l = x :: l := sorry

theorem insertionSort_of_sorted {l : List Nat} (h : Sorted l) : insertionSort l = l := sorry

theorem insertionSort_idempotent (l : List Nat) :
    insertionSort (insertionSort l) = insertionSort l := sorry

end Sorting

-- --- Ejercicio 24.8 (★★★) ---

namespace Evaluator

theorem run_of_star {env : Env} {code : List Instr} {stack final : List Int}
    (h : Star (MStep env) (code, stack) ([], final)) : run env code stack = .ok final := sorry

end Evaluator
