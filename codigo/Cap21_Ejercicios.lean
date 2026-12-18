-- Capítulo 21 — Ejercicios
-- Sustituye cada `sorry` por una prueba o una definición. Mientras queden, Lean avisa con
--   warning: declaration uses `sorry`
-- al ejecutar  lake lean Cap21_Ejercicios.lean  (desde la carpeta codigo/).
-- La función del ejercicio 21.8 no compila tal como está y va comentada.

-- --- Ejercicio 21.1 (★) ---

example : 2 ^ 10 = 1024 := sorry

example (n : Nat) : 0 + n = n := sorry

example (a b : Nat) : a + b = b + a := sorry

example (xs : List Nat) : xs ++ [] = xs := sorry

example : ∀ n, n < 5 → n * n < 25 := sorry

example (a b : Nat) (h : a < b) : ¬ (b ≤ a) := sorry

-- --- Ejercicio 21.2 (★) ---

example : 17 * 3 = 51 ∧ 51 ≠ 50 := sorry

example : "lean".length = 4 := sorry

example : ∀ n, n < 10 → n * n ≠ 50 := sorry

example (n : Nat) : n = n := sorry

example : ∀ n : Nat, n * 0 = 0 := sorry

-- --- Ejercicio 21.3 (★★) ---

def IsEven (n : Nat) : Prop := n % 2 = 0

-- instance (n : Nat) : Decidable (IsEven n) := …

-- --- Ejercicio 21.4 (★★) ---

example (xs : List Nat) : (xs.reverse.reverse ++ []).length = xs.length := sorry

def triple (n : Nat) : Nat := n + n + n

example (n : Nat) : triple n = 3 * n := sorry

example (xs ys : List Nat) (h : xs ++ [] = ys) (h2 : ys.length = 3) : xs.length = 3 := sorry

-- --- Ejercicio 21.5 (★★) ---

example (a b c : Nat) (h : a + b ≤ c) : a ≤ c := sorry

example (n : Nat) : n / 2 ≤ n := sorry

example (a b : Nat) (h : a - b = 0) : a ≤ b := sorry

example (a b : Nat) (h : a ≤ b) : a * a ≤ b * b := sorry

example (xs : List Nat) : (0 :: xs).length > 0 := sorry

-- --- Ejercicio 21.6 (★★) ---

theorem swap_term (p q : Prop) : p ∧ q → q ∧ p := sorry

theorem swap_tactic (p q : Prop) : p ∧ q → q ∧ p := sorry

theorem swap_simp (p q : Prop) : p ∧ q → q ∧ p := sorry

theorem swap_grind (p q : Prop) : p ∧ q → q ∧ p := sorry

def sumTo : Nat → Nat
  | 0 => 0
  | n + 1 => sumTo n + (n + 1)

theorem gauss : ∀ n : Nat, 2 * sumTo n = n * (n + 1) := sorry

-- --- Ejercicio 21.7 (★★) ---

def firstPlusLast (a : Array Nat) (h : 0 < a.size) : Nat := sorry

def isSortedFrom (a : Array Nat) (i : Nat) : Bool := sorry

-- --- Ejercicio 21.8 (★★★) ---

-- def toBase (b n : Nat) : List Nat :=
--   if b ≤ 1 ∨ n = 0 then [] else n % b :: toBase b (n / b)
-- termination_by n
