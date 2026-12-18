-- Capítulo 20 — Soluciones de los ejercicios
-- Ejecutar con:  lake lean Cap20_Soluciones.lean   (desde la carpeta codigo/)
-- Requiere la toolchain leanprover/lean4:v4.36.0. No importa nada.
-- Los estados de prueba que cita F-soluciones-20.md salen de revision/cap20-estados.lean.

-- --- Ejercicio 20.1 ---

example (a b c : Nat) (h1 : a = b + 1) (h2 : c = a) : c + a = b + 1 + (b + 1) := by
  rw [h2]
  rw [h1]

example (a b c : Nat) (h1 : b = a) (h2 : b + c = 7) : c + a = 7 := by
  rw [h1] at h2
  rw [Nat.add_comm]
  exact h2

-- --- Ejercicio 20.2 ---

example (a b c : Nat) (h1 : a = b) (h2 : c = b) : a + c = b + b := by
  rw [h1, h2]

example (f : Nat → Nat) (a b : Nat) (h1 : a = b) (h2 : f b = 0) : f a = 0 := by
  rw [h1]
  exact h2

example (f : Nat → Nat) (a b : Nat) (h1 : a = b) (h2 : f b = 0) : f a = 0 := by
  rw [← h1] at h2
  exact h2

example (a b : Nat) (h : a + 0 = b) : b = a := by
  rw [Nat.add_zero] at h
  rw [h]

example (a b : Nat) (h : a + 0 = b) : b = a := by
  rw [← h]
  exact rfl

-- --- Ejercicio 20.3 ---

example (a b c : Nat) : a * (b + c) = c * a + b * a := by
  rw [Nat.mul_add]
  rw [Nat.add_comm]
  rw [Nat.mul_comm a c, Nat.mul_comm a b]

example (a b c : Nat) : a + (b + c) = b + (a + c) := by
  rw [← Nat.add_assoc, Nat.add_comm a b, Nat.add_assoc]

example (a b : Nat) : (a + b) + (a + b) = 2 * a + 2 * b := by
  rw [← Nat.two_mul, Nat.mul_add]

-- --- Ejercicio 20.4 ---

-- ERROR ESPERADO
-- example (a b c : Nat) (h : a + b = c) : c = b + a := by
--   rw [h]
--
-- Pruebas.lean:2:6: error: Tactic `rewrite` failed: Did not find an occurrence of the pattern
--   a + b
-- in the target expression
--   c = b + a
--
-- a b c : Nat
-- h : a + b = c
-- ⊢ c = b + a

example (a b c : Nat) (h : a + b = c) : c = b + a := by
  rw [← h, Nat.add_comm]

-- ERROR ESPERADO
-- example (a b c : Nat) : a + b + c = c + (b + a) := by
--   rw [Nat.add_comm, Nat.add_comm]
--
-- Pruebas.lean:1:51: error: unsolved goals
-- a b c : Nat
-- ⊢ a + b + c = c + (b + a)

example (a b c : Nat) : a + b + c = c + (b + a) := by
  rw [Nat.add_comm, Nat.add_comm a b]

-- ERROR ESPERADO
-- example (a b c : Nat) (h : a = b) (h2 : b + 1 = c) : a + 1 = c := by
--   rw [h] at h2
--   exact h2
--
-- Pruebas.lean:2:6: error: Tactic `rewrite` failed: Did not find an occurrence of the pattern
--   a
-- in the target expression
--   b + 1 = c
--
-- a b c : Nat
-- h : a = b
-- h2 : b + 1 = c
-- ⊢ a + 1 = c

example (a b c : Nat) (h : a = b) (h2 : b + 1 = c) : a + 1 = c := by
  rw [← h] at h2
  exact h2

example (a b c : Nat) (h : a = b) (h2 : b + 1 = c) : a + 1 = c := by
  rw [h]
  exact h2

-- --- Ejercicio 20.5 ---

example (a b c d : Nat) (h1 : a ≤ b) (h2 : c ≤ d) : a + c ≤ b + d := by
  calc a + c ≤ b + c := Nat.add_le_add_right h1 c
    _ ≤ b + d := Nat.add_le_add_left h2 b

#check @Nat.le_of_lt    -- @Nat.le_of_lt : ∀ {n m : Nat}, n < m → n ≤ m

example (a b c : Nat) (h1 : a < b) (h2 : b = c) : a ≤ c + 1 := by
  calc a ≤ b := Nat.le_of_lt h1
    _ = c := h2
    _ ≤ c + 1 := Nat.le_succ c

example (a b c : Nat) (h1 : a < b) (h2 : b = c) : a ≤ c + 1 := by
  have h : a ≤ b := Nat.le_of_lt h1
  rw [h2] at h
  exact Nat.le_trans h (Nat.le_succ c)

-- --- Ejercicio 20.6 ---

#check @List.length_map
-- @List.length_map : ∀ {α : Type u_1} {β : Type u_2} {as : List α} (f : α → β), (List.map f as).length = as.length

example (xs : List Nat) (f g : Nat → Nat) : ((xs.map f).map g).length = xs.length := by
  rw [List.length_map, List.length_map]

example (xs ys zs : List Nat) :
    (xs ++ ys ++ zs).reverse = zs.reverse ++ ys.reverse ++ xs.reverse := by
  rw [List.reverse_append, List.reverse_append, List.append_assoc]

-- --- Ejercicio 20.7 ---

def double (n : Nat) : Nat := n + n
def square (n : Nat) : Nat := n * n

example (a b : Nat) (h : b = double a) : b + a = a + a + a := by
  subst h
  unfold double
  exact rfl

example (n : Nat) : double (double n) = 4 * n := by
  unfold double
  rw [← Nat.two_mul, ← Nat.two_mul, ← Nat.mul_assoc]

#check Nat.mul_left_comm
-- Nat.mul_left_comm (n m k : Nat) : n * (m * k) = m * (n * k)

example (n : Nat) : square (double n) = 4 * square n := by
  unfold square double
  rw [← Nat.two_mul]
  rw [Nat.mul_assoc]
  rw [Nat.mul_left_comm n 2 n]
  rw [← Nat.mul_assoc]

-- --- Ejercicio 20.8 ---

def sumTo : Nat → Nat
  | 0 => 0
  | n + 1 => sumTo n + (n + 1)

theorem gauss : ∀ n : Nat, 2 * sumTo n = n * (n + 1)
  | 0 => rfl
  | n + 1 => by
    rw [sumTo]
    rw [Nat.mul_add, gauss n]
    rw [← Nat.add_mul]
    rw [Nat.mul_comm]

theorem gauss_calc : ∀ n : Nat, 2 * sumTo n = n * (n + 1)
  | 0 => rfl
  | n + 1 =>
    calc 2 * sumTo (n + 1)
        = 2 * (sumTo n + (n + 1)) := rfl
      _ = 2 * sumTo n + 2 * (n + 1) := by rw [Nat.mul_add]
      _ = n * (n + 1) + 2 * (n + 1) := by rw [gauss_calc n]
      _ = (n + 2) * (n + 1) := by rw [Nat.add_mul]
      _ = (n + 1) * (n + 1 + 1) := by rw [Nat.mul_comm]

#print axioms gauss
-- 'gauss' depends on axioms: [propext]
