-- Estados de prueba del capítulo 20, obtenidos con `trace_state`.
-- Ejecutar con:  cd codigo && lake env lean ../revision/cap20-estados.lean
-- No forma parte del libro ni de `lake build`.

-- 20.1
example (a b c : Nat) (h1 : a = b) (h2 : b = c) : a + a = c + c := by
  trace_state
  rw [h1]
  trace_state
  rw [h2]

example (a b : Nat) (h : a = b) (ha : a + 1 = 5) : b + 1 = 5 := by
  rw [← h]
  trace_state
  exact ha

example (a b : Nat) (h : a = b) (ha : a + 1 = 5) : b + 1 = 5 := by
  rw [h] at ha
  trace_state
  exact ha

example (a b c : Nat) : a + b + c = a + c + b := by
  rw [Nat.add_assoc]
  trace_state
  rw [Nat.add_comm b c]
  trace_state
  rw [← Nat.add_assoc]

example (f : Nat → Nat) (hf : ∀ x, f x = x + 1) : f (f 0) = 2 := by
  rw [hf]
  trace_state
  rw [hf]

example (a b : Nat) (h : a = b) : a + 0 = b := by
  rw [h]
  trace_state
  exact rfl

-- 20.4
example (a b c : Nat) (h1 : a ≤ b) (h2 : b ≤ c) : a ≤ c + 1 := by
  have h : a ≤ c := Nat.le_trans h1 h2
  trace_state
  have h' : c ≤ c + 1 := by
    apply Nat.le_succ
  trace_state
  exact Nat.le_trans h h'

theorem my_zero_add : ∀ n : Nat, 0 + n = n
  | 0 => rfl
  | n + 1 => by
    trace_state
    show (0 + n) + 1 = n + 1
    trace_state
    rw [my_zero_add n]

-- 20.5
def double (n : Nat) : Nat := n + n

example (n : Nat) : double n = 2 * n := by
  unfold double
  trace_state
  rw [Nat.two_mul]

example (a b : Nat) (h : b = a + 1) : b + b = a + 1 + b := by
  subst h
  trace_state
  exact rfl

example (f : Nat → Nat) (a b : Nat) (h : a = b) : f (a + 1) = f (b + 1) := by
  congr 1
  trace_state
  rw [h]

-- 20.7
example (a b : Nat) : (a + b) * (a + b) = a * a + 2 * (a * b) + b * b := by
  rw [Nat.mul_add]
  trace_state
  rw [Nat.add_mul, Nat.add_mul]
  trace_state
  rw [Nat.mul_comm b a, Nat.two_mul]
  trace_state
  rw [Nat.add_assoc, Nat.add_assoc, Nat.add_assoc]

-- Ejercicio 20.1
example (a b c : Nat) (h1 : a = b + 1) (h2 : c = a) : c + a = b + 1 + (b + 1) := by
  rw [h2]
  trace_state
  rw [h1]

example (a b c : Nat) (h1 : b = a) (h2 : b + c = 7) : c + a = 7 := by
  rw [h1] at h2
  trace_state
  rw [Nat.add_comm]
  trace_state
  exact h2

-- Soluciones
example (a b c : Nat) : a * (b + c) = c * a + b * a := by
  rw [Nat.mul_add]
  trace_state
  rw [Nat.add_comm]
  trace_state
  rw [Nat.mul_comm a c, Nat.mul_comm a b]

def square (n : Nat) : Nat := n * n

example (n : Nat) : square (double n) = 4 * square n := by
  unfold square double
  trace_state
  rw [← Nat.two_mul]
  trace_state
  rw [Nat.mul_assoc]
  trace_state
  rw [Nat.mul_left_comm n 2 n]
  trace_state
  rw [← Nat.mul_assoc]

def sumTo : Nat → Nat
  | 0 => 0
  | n + 1 => sumTo n + (n + 1)

theorem gauss : ∀ n : Nat, 2 * sumTo n = n * (n + 1)
  | 0 => rfl
  | n + 1 => by
    trace_state
    rw [sumTo]
    trace_state
    rw [Nat.mul_add, gauss n]
    trace_state
    rw [← Nat.add_mul]
    trace_state
    rw [Nat.mul_comm]
