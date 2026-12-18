-- Capítulo 21 — Soluciones de los ejercicios
-- Ejecutar con:  lake lean Cap21_Soluciones.lean   (desde la carpeta codigo/)
-- Requiere la toolchain leanprover/lean4:v4.36.0. No importa nada.

-- --- Ejercicio 21.1 ---

-- (a) las cuatro
example : 2 ^ 10 = 1024 := by rfl
example : 2 ^ 10 = 1024 := by decide
example : 2 ^ 10 = 1024 := by simp
example : 2 ^ 10 = 1024 := by omega

-- (b) `simp` y `omega`
example (n : Nat) : 0 + n = n := by simp
example (n : Nat) : 0 + n = n := by omega

-- (c) solo `omega`
example (a b : Nat) : a + b = b + a := by omega

-- (d) solo `simp`
example (xs : List Nat) : xs ++ [] = xs := by simp

-- (e) solo `decide`
example : ∀ n, n < 5 → n * n < 25 := by decide

-- (f) solo `omega`
example (a b : Nat) (h : a < b) : ¬ (b ≤ a) := by omega

-- --- Ejercicio 21.2 ---

example : 17 * 3 = 51 ∧ 51 ≠ 50 := by decide

example : "lean".length = 4 := by decide

example : ∀ n, n < 10 → n * n ≠ 50 := by decide

-- ERROR ESPERADO
-- example (n : Nat) : n = n := by decide
--
-- Pruebas.lean:1:32: error: Expected type must not contain free variables
--   n = n

example (n : Nat) : n = n := by rfl

-- ERROR ESPERADO
-- example : ∀ n : Nat, n * 0 = 0 := by decide
--
-- Pruebas.lean:1:37: error: failed to synthesize
--   Decidable (∀ (n : Nat), n * 0 = 0)

example : ∀ n : Nat, n * 0 = 0 := by
  intro n
  rfl

-- --- Ejercicio 21.3 ---

def IsEven (n : Nat) : Prop := n % 2 = 0

instance (n : Nat) : Decidable (IsEven n) :=
  if h : n % 2 = 0 then isTrue h else isFalse h

#eval decide (IsEven 10)    -- true

example : IsEven 10 := by decide

example : ¬ IsEven 7 := by decide

#eval (List.range 10).filter (fun n => IsEven n)    -- [0, 2, 4, 6, 8]

-- --- Ejercicio 21.4 ---

example (xs : List Nat) : (xs.reverse.reverse ++ []).length = xs.length := by
  simp?
-- Try this:
--   [apply] simp only [List.reverse_reverse, List.append_nil]

example (xs : List Nat) : (xs.reverse.reverse ++ []).length = xs.length := by
  simp only [List.reverse_reverse, List.append_nil]

def triple (n : Nat) : Nat := n + n + n

example (n : Nat) : triple n = 3 * n := by
  simp [triple]
  omega

example (n : Nat) : triple n = 3 * n := by
  unfold triple
  omega

example (xs ys : List Nat) (h : xs ++ [] = ys) (h2 : ys.length = 3) : xs.length = 3 := by
  simp at h
  rw [h]
  exact h2

-- --- Ejercicio 21.5 ---

example (a b c : Nat) (h : a + b ≤ c) : a ≤ c := by omega

example (n : Nat) : n / 2 ≤ n := by omega

example (a b : Nat) (h : a - b = 0) : a ≤ b := by omega

#check @Nat.mul_le_mul
-- @Nat.mul_le_mul : ∀ {n₁ m₁ n₂ m₂ : Nat}, n₁ ≤ n₂ → m₁ ≤ m₂ → n₁ * m₁ ≤ n₂ * m₂

example (a b : Nat) (h : a ≤ b) : a * a ≤ b * b :=
  Nat.mul_le_mul h h

example (xs : List Nat) : (0 :: xs).length > 0 := by
  simp

-- --- Ejercicio 21.6 ---

theorem swap_term (p q : Prop) : p ∧ q → q ∧ p :=
  fun ⟨hp, hq⟩ => ⟨hq, hp⟩

theorem swap_tactic (p q : Prop) : p ∧ q → q ∧ p := by
  intro ⟨hp, hq⟩
  constructor
  · exact hq
  · exact hp

theorem swap_simp (p q : Prop) : p ∧ q → q ∧ p := by
  intro ⟨hp, hq⟩
  simp [hp, hq]

theorem swap_grind (p q : Prop) : p ∧ q → q ∧ p := by
  grind

#print axioms swap_term
-- 'swap_term' does not depend on any axioms
#print axioms swap_tactic
-- 'swap_tactic' does not depend on any axioms
#print axioms swap_simp
-- 'swap_simp' depends on axioms: [propext]
#print axioms swap_grind
-- 'swap_grind' depends on axioms: [propext, Classical.choice, Quot.sound]

def sumTo : Nat → Nat
  | 0 => 0
  | n + 1 => sumTo n + (n + 1)

theorem gauss : ∀ n : Nat, 2 * sumTo n = n * (n + 1)
  | 0 => rfl
  | n + 1 => by
    have ih := gauss n
    rw [sumTo]
    grind

#print axioms gauss
-- 'gauss' depends on axioms: [propext, Classical.choice, Quot.sound]

-- --- Ejercicio 21.7 ---

def firstPlusLast (a : Array Nat) (h : 0 < a.size) : Nat :=
  a[0] + a[a.size - 1]

#eval firstPlusLast #[3, 1, 4, 1, 5] (by decide)    -- 8

def isSortedFrom (a : Array Nat) (i : Nat) : Bool :=
  if h : i + 1 < a.size then a[i] ≤ a[i + 1] && isSortedFrom a (i + 1) else true
termination_by a.size - i

#eval isSortedFrom #[1, 2, 5, 7] 0    -- true
#eval isSortedFrom #[1, 2, 5, 3] 0    -- false

-- --- Ejercicio 21.8 ---

-- ERROR ESPERADO
-- def toBase (b n : Nat) : List Nat :=
--   if b ≤ 1 ∨ n = 0 then [] else n % b :: toBase b (n / b)
-- termination_by n
--
-- Pruebas.lean:2:41: error: failed to prove termination, possible solutions:
--   - Use `have`-expressions to prove the remaining goals
--   - Use `termination_by` to specify a different well-founded relation
--   - Use `decreasing_by` to specify your own tactic for discharging this kind of goal
-- b n : Nat
-- h✝ : ¬(b ≤ 1 ∨ n = 0)
-- ⊢ n / b < n

#check @Nat.div_lt_self
-- @Nat.div_lt_self : ∀ {n k : Nat}, 0 < n → 1 < k → n / k < n

def toBase (b n : Nat) : List Nat :=
  if b ≤ 1 ∨ n = 0 then [] else n % b :: toBase b (n / b)
termination_by n
decreasing_by
  apply Nat.div_lt_self
  · omega
  · omega

#eval toBase 2 6      -- [0, 1, 1]
#eval toBase 10 472   -- [2, 7, 4]
#eval toBase 1 5      -- []

-- --- Salidas citadas en F-soluciones-21.md (ejecuciones reales, bloque a bloque) ---

-- Ejercicio 21.4 b), tras `simp [triple]`:
-- n : Nat
-- ⊢ n + n + n = 3 * n

-- Ejercicio 21.4 c), tras `simp at h`:
-- xs ys : List Nat
-- h2 : ys.length = 3
-- h : xs = ys
-- ⊢ xs.length = 3

-- Ejercicio 21.5
-- ERROR ESPERADO
-- example (a b : Nat) (h : a ≤ b) : a * a ≤ b * b := by
--   omega
--
-- Pruebas.lean:2:2: error: omega could not prove the goal:
-- a possible counterexample may satisfy the constraints
--   f ≥ 0
--   e ≥ 0
--   e - f ≥ 1
--   d ≥ 0
--   c ≥ 0
--   c - d ≥ 0
-- where
--  c := ↑b
--  d := ↑a
--  e := ↑a * ↑a
--  f := ↑b * ↑b

-- ERROR ESPERADO
-- example (xs : List Nat) : (0 :: xs).length > 0 := by
--   omega
--
-- Pruebas.lean:2:2: error: omega could not prove the goal:
-- No usable constraints found. You may need to unfold definitions so `omega` can see linear arithmetic facts about `Nat` and `Int`, which may also involve multiplication, division, and modular remainder by constants.

-- Ejercicio 21.6 b), tras `have ih := gauss n` y `rw [sumTo]`:
-- n : Nat
-- ih : 2 * sumTo n = n * (n + 1)
-- ⊢ 2 * (sumTo n + (n + 1)) = (n + 1) * (n + 1 + 1)

-- Ejercicio 21.8, con la condición `n = 0` sola (Pruebas.lean:2:33):
-- b n : Nat
-- h✝ : ¬n = 0
-- ⊢ n / b < n
