-- Capítulo 20 — Ejercicios
-- Sustituye cada `sorry` por una prueba. Mientras queden, Lean avisa con
--   warning: declaration uses `sorry`
-- al ejecutar  lake lean Cap20_Ejercicios.lean  (desde la carpeta codigo/).
-- En el ejercicio 20.1, escribe tu predicción en un comentario ANTES de mirar el Infoview.
-- Los tres guiones del ejercicio 20.4 fallan a propósito y están comentados:
-- descoméntalos uno a uno, lee el mensaje y corrígelos.

-- --- Ejercicio 20.1 (★) ---

example (a b c : Nat) (h1 : a = b + 1) (h2 : c = a) : c + a = b + 1 + (b + 1) := by
  rw [h2]
  rw [h1]

example (a b c : Nat) (h1 : b = a) (h2 : b + c = 7) : c + a = 7 := by
  rw [h1] at h2
  rw [Nat.add_comm]
  exact h2

-- --- Ejercicio 20.2 (★) ---

example (a b c : Nat) (h1 : a = b) (h2 : c = b) : a + c = b + b := sorry

example (f : Nat → Nat) (a b : Nat) (h1 : a = b) (h2 : f b = 0) : f a = 0 := sorry

example (a b : Nat) (h : a + 0 = b) : b = a := sorry

-- --- Ejercicio 20.3 (★) ---

example (a b c : Nat) : a * (b + c) = c * a + b * a := sorry

example (a b c : Nat) : a + (b + c) = b + (a + c) := sorry

example (a b : Nat) : (a + b) + (a + b) = 2 * a + 2 * b := sorry

-- --- Ejercicio 20.4 (★★) ---

-- example (a b c : Nat) (h : a + b = c) : c = b + a := by
--   rw [h]

-- example (a b c : Nat) : a + b + c = c + (b + a) := by
--   rw [Nat.add_comm, Nat.add_comm]

-- example (a b c : Nat) (h : a = b) (h2 : b + 1 = c) : a + 1 = c := by
--   rw [h] at h2
--   exact h2

-- --- Ejercicio 20.5 (★★) ---

example (a b c d : Nat) (h1 : a ≤ b) (h2 : c ≤ d) : a + c ≤ b + d := sorry

example (a b c : Nat) (h1 : a < b) (h2 : b = c) : a ≤ c + 1 := sorry

-- --- Ejercicio 20.6 (★★) ---

example (xs : List Nat) (f g : Nat → Nat) : ((xs.map f).map g).length = xs.length := sorry

example (xs ys zs : List Nat) :
    (xs ++ ys ++ zs).reverse = zs.reverse ++ ys.reverse ++ xs.reverse := sorry

-- --- Ejercicio 20.7 (★★) ---

def double (n : Nat) : Nat := n + n
def square (n : Nat) : Nat := n * n

example (a b : Nat) (h : b = double a) : b + a = a + a + a := sorry

example (n : Nat) : double (double n) = 4 * n := sorry

example (n : Nat) : square (double n) = 4 * square n := sorry

-- --- Ejercicio 20.8 (★★★) ---

def sumTo : Nat → Nat
  | 0 => 0
  | n + 1 => sumTo n + (n + 1)

theorem gauss : ∀ n : Nat, 2 * sumTo n = n * (n + 1) := sorry
