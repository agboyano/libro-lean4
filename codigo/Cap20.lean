-- Capítulo 20 — Reescritura y cálculo
-- Ejecutar con:  lake lean Cap20.lean   (desde la carpeta codigo/; muestra la salida
--                de #print y #check). `lake build` lo compila con los demás.
-- Requiere la toolchain leanprover/lean4:v4.36.0 (archivo lean-toolchain).
--
-- No importa ningún otro capítulo.
-- Los bloques que fallan a propósito van comentados, tras la marca
-- ERROR ESPERADO y el mensaje real del compilador.
-- Los estados de prueba que el texto muestra se obtienen con
-- revision/cap20-estados.lean.

-- --- Motivación ---

example (a b : Nat) (h : a = b) : a * a + 1 = b * b + 1 :=
  congrArg (fun x => x * x + 1) h

example (a b : Nat) (h : a = b) : a * a + 1 = b * b + 1 := by
  rw [h]

example (a b c : Nat) : a + b + c = a + c + b :=
  calc a + b + c = a + (b + c) := Nat.add_assoc a b c
    _ = a + (c + b) := congrArg (a + ·) (Nat.add_comm b c)
    _ = a + c + b := (Nat.add_assoc a c b).symm

-- --- 20.1 `rw`: reescribir la meta y las hipótesis ---

example (a b c : Nat) (h1 : a = b) (h2 : b = c) : a + a = c + c := by
  rw [h1]
  rw [h2]

example (a b c : Nat) (h1 : a = b) (h2 : b = c) : a + a = c + c := by
  rw [h1, h2]

example (a b : Nat) (h : a = b) (ha : a + 1 = 5) : b + 1 = 5 := by
  rw [← h]
  exact ha

example (a b : Nat) (h : a = b) (ha : a + 1 = 5) : b + 1 = 5 := by
  rw [h] at ha
  exact ha

example (a b c : Nat) (h : a = b) (h1 : a + c = 0) (h2 : c + a = 1) :
    b + c = 0 ∧ c + b = 1 := by
  rw [h] at h1 h2
  exact ⟨h1, h2⟩

#check Nat.add_comm     -- Nat.add_comm (n m : Nat) : n + m = m + n
#check Nat.add_assoc    -- Nat.add_assoc (n m k : Nat) : n + m + k = n + (m + k)

theorem add_right_comm (a b c : Nat) : a + b + c = a + c + b := by
  rw [Nat.add_assoc]
  rw [Nat.add_comm b c]
  rw [← Nat.add_assoc]

example (f : Nat → Nat) (hf : ∀ x, f x = x + 1) : f (f 0) = 2 := by
  rw [hf, hf]

example (a b : Nat) (h : a = b) : a + 0 = b := by
  rw [h]
  exact rfl

theorem two_steps (a b c : Nat) (h1 : a = b) (h2 : b = c) : a + a = c + c := by
  rw [h1, h2]

#print two_steps
-- theorem two_steps : ∀ (a b c : Nat), a = b → b = c → a + a = c + c :=
-- fun a b c h1 h2 =>
--   Eq.mpr (id (congrArg (fun _a => _a + _a = c + c) h1))
--     (Eq.mpr (id (congrArg (fun _a => _a + _a = c + c) h2)) (Eq.refl (c + c)))

#check @Eq.mpr    -- @Eq.mpr : {α β : Sort u_1} → α = β → β → α

-- El tipo del primer argumento de `Eq.mpr`: una igualdad entre proposiciones.
example (a b c : Nat) (h1 : a = b) : (a + a = c + c) = (b + b = c + c) :=
  congrArg (fun _a => _a + _a = c + c) h1

-- --- 20.2 Errores típicos de `rw` ---

-- ERROR ESPERADO
-- example (a b : Nat) (h : a = b) (ha : a + 1 = 5) : b + 1 = 5 := by
--   rw [h]
--
-- Pruebas.lean:2:6: error: Tactic `rewrite` failed: Did not find an occurrence of the pattern
--   a
-- in the target expression
--   b + 1 = 5
--
-- a b : Nat
-- h : a = b
-- ha : a + 1 = 5
-- ⊢ b + 1 = 5

-- ERROR ESPERADO
-- example (a b c : Nat) : a + b + c = a + c + b := by
--   rw [Nat.add_comm]
--
-- Pruebas.lean:1:49: error: unsolved goals
-- a b c : Nat
-- ⊢ c + (a + b) = a + c + b

-- ERROR ESPERADO
-- example (a b c : Nat) : a + b + c = a + c + b := by
--   rw [Nat.add_comm b c]
--
-- Pruebas.lean:2:6: error: Tactic `rewrite` failed: Did not find an occurrence of the pattern
--   b + c
-- in the target expression
--   a + b + c = a + c + b
--
-- a b c : Nat
-- ⊢ a + b + c = a + c + b

example (a b c : Nat) : a + b + c = a + c + b := by
  rw [Nat.add_assoc, Nat.add_comm b c, Nat.add_assoc]

-- ERROR ESPERADO
-- example (a b : Nat) (h : a = b) : a + 0 = b := by
--   rw [h]
--
-- Pruebas.lean:1:47: error: unsolved goals
-- a b : Nat
-- h : a = b
-- ⊢ b + 0 = b

namespace Dep

inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (head : α) (tail : Vec α n) : Vec α (n + 1)

def Vec.toList {α : Type} {n : Nat} : Vec α n → List α
  | .nil => []
  | .cons x v => x :: v.toList

-- ERROR ESPERADO
-- example (α : Type) (n : Nat) (v : Vec α (0 + n)) :
--     v.toList.length = v.toList.length := by
--   rw [Nat.zero_add]
--
-- Pruebas.lean:11:6: error: Tactic `rewrite` failed: motive is not type correct:
--   fun _a => v.toList.length = v.toList.length
-- Error: Application type mismatch: The argument
--   v
-- has type
--   Vec α (0 + n)
-- but is expected to have type
--   Vec α _a
-- in the application
--   v.toList

end Dep

-- --- 20.3 `calc` ---

example (a b c : Nat) : a + b + c = a + c + b := by
  calc a + b + c
      = a + (b + c) := by rw [Nat.add_assoc]
    _ = a + (c + b) := by rw [Nat.add_comm b c]
    _ = a + c + b := by rw [Nat.add_assoc]

-- ERROR ESPERADO
-- example (a b c : Nat) : a + b + c = a + c + b := by
--   calc a + b + c
--       = a + (b + c) := by rw [Nat.add_assoc]
--     _ = a + c + b := by rw [Nat.add_assoc]
--
-- Pruebas.lean:4:21: error: unsolved goals
-- a b c : Nat
-- ⊢ a + (b + c) = a + (c + b)

#check @Nat.le_trans
-- @Nat.le_trans : ∀ {n m k : Nat}, n ≤ m → m ≤ k → n ≤ k
#check Nat.le_succ
-- Nat.le_succ (n : Nat) : n ≤ n.succ
#check @Nat.add_le_add_right
-- @Nat.add_le_add_right : ∀ {n m : Nat}, n ≤ m → ∀ (k : Nat), n + k ≤ m + k
#check @Nat.add_le_add_left
-- @Nat.add_le_add_left : ∀ {n m : Nat}, n ≤ m → ∀ (k : Nat), k + n ≤ k + m

example (a b c : Nat) (h1 : a ≤ b) (h2 : b = c) : a ≤ c + 1 := by
  calc a ≤ b := h1
    _ = c := h2
    _ ≤ c + 1 := Nat.le_succ c

example (a b c d : Nat) (h1 : a < b) (h2 : b ≤ c) (h3 : c = d) : a < d := by
  calc a < b := h1
    _ ≤ c := h2
    _ = d := h3

theorem add_le_add_both (a b : Nat) (h : a ≤ b) : a + a ≤ b + b := by
  calc a + a ≤ b + a := Nat.add_le_add_right h a
    _ ≤ b + b := Nat.add_le_add_left h b

-- --- 20.4 `have` y `show`: estructurar una prueba ---

example (a b c : Nat) (h1 : a ≤ b) (h2 : b ≤ c) : a ≤ c + 1 := by
  have h : a ≤ c := Nat.le_trans h1 h2
  have h' : c ≤ c + 1 := by
    apply Nat.le_succ
  exact Nat.le_trans h h'

-- `compose`, hacia atrás y hacia delante. Con `show_term` delante de las
-- tácticas, el primero da `exact fun a => g (f a)` y el segundo
-- `exact fun a => have b := f a; g b`.
example (A B C : Prop) (f : A → B) (g : B → C) : A → C := by
  intro a
  apply g
  apply f
  exact a

example (A B C : Prop) (f : A → B) (g : B → C) : A → C := by
  intro a
  have b : B := f a
  exact g b

example (A B : Prop) (a : A) (b : B) : A ∧ B := by
  constructor
  · show A
    exact a
  · show B
    exact b

-- ERROR ESPERADO
-- example (A B : Prop) (a : A) (b : B) : A ∧ B := by
--   constructor
--   · show B
--     exact b
--   · show A
--     exact a
--
-- Pruebas.lean:3:4: error: `show` tactic failed, pattern
--   B
-- is not definitionally equal to target
--   A
-- Pruebas.lean:5:4: error: `show` tactic failed, pattern
--   A
-- is not definitionally equal to target
--   B

def double (n : Nat) : Nat := n + n

example (n : Nat) : double n = 2 * n := by
  show n + n = 2 * n
  rw [Nat.two_mul]

theorem my_zero_add : ∀ n : Nat, 0 + n = n
  | 0 => rfl
  | n + 1 => by
    show (0 + n) + 1 = n + 1
    rw [my_zero_add n]

theorem my_append_nil {α : Type} : ∀ xs : List α, xs ++ [] = xs
  | [] => rfl
  | x :: xs => by
    show x :: (xs ++ []) = x :: xs
    rw [my_append_nil xs]

-- --- 20.5 `unfold`, `subst`, `congr` ---

example (n : Nat) : double n = 2 * n := by
  unfold double
  rw [Nat.two_mul]

example (n : Nat) : double n = 2 * n := by
  rw [double, Nat.two_mul]

def sumTo : Nat → Nat
  | 0 => 0
  | n + 1 => sumTo n + (n + 1)

example (n : Nat) : sumTo (n + 1) = n + 1 + sumTo n := by
  rw [sumTo, Nat.add_comm]

example (n : Nat) (h : double n = 6) : n + n = 6 := by
  unfold double at h
  exact h

example (a b : Nat) (h : b = a + 1) : b + b = a + 1 + b := by
  subst h
  exact rfl

-- ERROR ESPERADO
-- example (a : Nat) (h : a + 1 = 3) : a + 1 + 1 = 4 := by
--   subst h
--
-- Pruebas.lean:2:2: error: Tactic `subst` failed: invalid equality proof, it is not of the form (x = t) or (t = x)
--   a + 1 = 3
--
-- a : Nat
-- h : a + 1 = 3
-- ⊢ a + 1 + 1 = 4

example (a : Nat) (h : a + 1 = 3) : a + 1 + 1 = 4 := by
  rw [h]

example (f : Nat → Nat) (a b : Nat) (h : a = b) : f (a + 1) = f (b + 1) := by
  congr 1
  rw [h]

-- --- 20.6 Buscar lemas en el núcleo; convenciones de nombres ---

#check Nat.mul_comm      -- Nat.mul_comm (n m : Nat) : n * m = m * n
#check Nat.mul_assoc     -- Nat.mul_assoc (n m k : Nat) : n * m * k = n * (m * k)
#check Nat.mul_add       -- Nat.mul_add (n m k : Nat) : n * (m + k) = n * m + n * k
#check Nat.add_mul       -- Nat.add_mul (n m k : Nat) : (n + m) * k = n * k + m * k
#check Nat.add_zero      -- Nat.add_zero (n : Nat) : n + 0 = n
#check Nat.mul_one       -- Nat.mul_one (n : Nat) : n * 1 = n
#check Nat.two_mul       -- Nat.two_mul (n : Nat) : 2 * n = n + n

#check @List.length_append
-- @List.length_append : ∀ {α : Type u_1} {as bs : List α}, (as ++ bs).length = as.length + bs.length
#check @List.reverse_append
-- @List.reverse_append : ∀ {α : Type u_1} {as bs : List α}, (as ++ bs).reverse = bs.reverse ++ as.reverse
#check @List.reverse_reverse
-- @List.reverse_reverse : ∀ {α : Type u_1} (as : List α), as.reverse.reverse = as
#check @List.length_reverse
-- @List.length_reverse : ∀ {α : Type u_1} {as : List α}, as.reverse.length = as.length
#check @List.append_assoc
-- @List.append_assoc : ∀ {α : Type u_1} (as bs cs : List α), as ++ bs ++ cs = as ++ (bs ++ cs)

example (xs ys : List Nat) : (xs ++ ys).reverse.length = ys.length + xs.length := by
  rw [List.length_reverse, List.length_append, Nat.add_comm]

example (xs ys : List Nat) : (xs.reverse ++ ys.reverse).reverse = ys ++ xs := by
  rw [List.reverse_append, List.reverse_reverse, List.reverse_reverse]

example (a b : Nat) : a + b = b + a := by
  exact?
-- Try this:
--   [apply] exact Nat.add_comm a b

-- --- 20.7 Ejemplo mayor: el cuadrado de una suma ---

example (a b : Nat) : (a + b) * (a + b) = a * a + 2 * (a * b) + b * b := by
  rw [Nat.mul_add, Nat.add_mul, Nat.add_mul]
  rw [Nat.mul_comm b a, Nat.two_mul]
  rw [Nat.add_assoc, Nat.add_assoc, Nat.add_assoc]

theorem square_add (a b : Nat) :
    (a + b) * (a + b) = a * a + 2 * (a * b) + b * b := by
  calc (a + b) * (a + b)
      = (a + b) * a + (a + b) * b := by rw [Nat.mul_add]
    _ = a * a + b * a + (a * b + b * b) := by rw [Nat.add_mul, Nat.add_mul]
    _ = a * a + (b * a + a * b) + b * b := by
      rw [Nat.add_assoc, Nat.add_assoc, Nat.add_assoc]
    _ = a * a + (a * b + a * b) + b * b := by rw [Nat.mul_comm b a]
    _ = a * a + 2 * (a * b) + b * b := by rw [Nat.two_mul]

example (n : Nat) : (n + 1) * (n + 1) = n * n + 2 * (n * 1) + 1 * 1 :=
  square_add n 1

#print axioms add_right_comm
-- 'add_right_comm' does not depend on any axioms
#print axioms square_add
-- 'square_add' depends on axioms: [propext]
#print axioms Nat.add_mul
-- 'Nat.add_mul' depends on axioms: [propext]
