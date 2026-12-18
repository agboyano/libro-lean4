-- Capítulo 23 — Ejercicios
-- Sustituye cada `sorry` por una prueba o una definición. Mientras queden, Lean avisa con
--   warning: declaration uses `sorry`
-- al ejecutar  lake -q lean Cap23_Ejercicios.lean  (desde la carpeta codigo/, tras `lake build`).
-- Importa `Cap23`: están disponibles `IsEven`, `Le`, `Star`, `Next`, `MyEq`, `MyOr`,
-- `Evaluator.BigStep` y todos los teoremas del capítulo.

import Cap23

-- --- Ejercicio 23.1 (★) ---

theorem isEven_six : IsEven 6 := sorry

example : IsEven 6 := by
  sorry

theorem not_isEven_five : ¬ IsEven 5 := sorry

-- --- Ejercicio 23.2 (★★) ---

-- Escribe las dos reglas (y borra la regla provisional, que está para que el archivo compile).
inductive IsOdd : Nat → Prop where
  | provisional (n : Nat) : IsOdd n

theorem isOdd_three : IsOdd 3 := sorry

theorem not_isOdd_zero : ¬ IsOdd 0 := sorry

theorem IsOdd.of_isEven {n : Nat} (h : IsEven n) : IsOdd (n + 1) := sorry

theorem IsEven.of_isOdd {n : Nat} (h : IsOdd n) : IsEven (n + 1) := sorry

-- --- Ejercicio 23.3 (★★) ---

theorem IsEven.not_succ {n : Nat} (h : IsEven n) : ¬ IsEven (n + 1) := sorry

-- --- Ejercicio 23.4 (★★) ---

theorem Le.succ_succ {m n : Nat} (h : Le m n) : Le (m + 1) (n + 1) := sorry

theorem Le.exists_add {m n : Nat} (h : Le m n) : ∃ k, n = m + k := sorry

theorem Le.not_succ_self (n : Nat) : ¬ Le (n + 1) n := sorry

-- --- Ejercicio 23.5 (★) ---

-- Escribe la regla (y borra la provisional).
inductive MyAnd (a b : Prop) : Prop where
  | provisional : MyAnd a b

theorem myAnd_iff (a b : Prop) : MyAnd a b ↔ a ∧ b := sorry

theorem MyEq.trans {α : Type} {a b c : α} (h₁ : MyEq a b) (h₂ : MyEq b c) : MyEq a c := sorry

#check @MyAnd.rec

-- --- Ejercicio 23.6 (★★★) ---

theorem star_of_le {m n : Nat} (h : Le m n) : Star Next m n := sorry

theorem le_of_star {m n : Nat} (h : Star Next m n) : Le m n := sorry

-- --- Ejercicio 23.7 (★★) ---

namespace Evaluator

example : BigStep sampleEnv (.div (.sub (.var "x") (.var "y")) (.num 3)) 1 := sorry

theorem BigStep.var_inv {env : Env} {name : String} {v : Int}
    (h : BigStep env (.var name) v) : env name = some v := sorry

theorem BigStep.add_inv {env : Env} {a b : Expr} {v : Int} (h : BigStep env (.add a b) v) :
    ∃ x y, BigStep env a x ∧ BigStep env b y ∧ v = x + y := sorry

-- --- Ejercicio 23.8 (★★★) ---

theorem bigStep_det {env : Env} {e : Expr} {v w : Int}
    (hv : BigStep env e v) (hw : BigStep env e w) : v = w := sorry

end Evaluator
