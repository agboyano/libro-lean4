-- Estados de prueba del capítulo 21, obtenidos con `trace_state`.
-- Ejecutar con:  cd codigo && lake env lean ../revision/cap21-estados.lean
-- No forma parte del libro ni de `lake build`.

-- 21.4
example (a b : Nat) (h : a = b) (h2 : b + 0 = 5) : a = 5 := by
  simp [h]
  trace_state
  exact h2

example (n : Nat) (h : n + 0 = 3) : n = 3 := by
  simp at h
  trace_state
  exact h

example (a b : Nat) (h : (a == b) = true) : a = b := by
  simp at h
  trace_state
  exact h

example (xs ys : List Nat) : (xs ++ ys).reverse.length = xs.length + ys.length := by
  simp
  trace_state
  rw [Nat.add_comm]

-- 21.8
def gcdMod (a b : Nat) : Nat :=
  if b = 0 then a else gcdMod b (a % b)
termination_by b
decreasing_by
  trace_state
  apply Nat.mod_lt
  trace_state
  omega

-- Ejercicios
example (xs : List Nat) (x : Nat) : (x :: xs ++ []).length = xs.length + 1 := by
  simp?

example (a b : Nat) (h : a + 0 = b) (h2 : b * 1 = 7) : a = 7 := by
  simp at h h2
  trace_state
  omega
