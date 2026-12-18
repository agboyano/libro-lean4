-- Capítulo 18 — Ejercicios
-- Sustituye cada `sorry` por un término (sin tácticas). Mientras queden, Lean avisa con
--   warning: declaration uses `sorry`
-- al ejecutar  lake lean Cap18_Ejercicios.lean  (desde la carpeta codigo/).
-- En el ejercicio 18.1, escribe tu predicción en un comentario ANTES de ejecutar, y deja
-- comentadas las tres igualdades que `rfl` no demuestra.

-- Del capítulo (secciones 18.4, 18.6 y 18.8)

namespace Dep

inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (head : α) (tail : Vec α n) : Vec α (n + 1)

def Vec.toList {α : Type} {n : Nat} : Vec α n → List α
  | .nil => []
  | .cons x v => x :: v.toList

def Vec.cast {α : Type} {n m : Nat} (h : n = m) (v : Vec α n) : Vec α m :=
  h ▸ v

def abc : Vec Char 3 := .cons 'a' (.cons 'b' (.cons 'c' .nil))

end Dep

theorem zero_add : ∀ n : Nat, 0 + n = n
  | 0 => rfl
  | n + 1 => congrArg (· + 1) (zero_add n)

theorem succ_add : ∀ n m : Nat, (n + 1) + m = (n + m) + 1
  | _, 0 => rfl
  | n, m + 1 => congrArg (· + 1) (succ_add n m)

theorem add_comm : ∀ n m : Nat, n + m = m + n
  | n, 0 => (zero_add n).symm
  | n, m + 1 =>
    calc n + (m + 1)
        = (n + m) + 1 := rfl
      _ = (m + n) + 1 := congrArg (· + 1) (add_comm n m)
      _ = (m + 1) + n := (succ_add m n).symm

-- --- Ejercicio 18.1 (★) ---

def twice (f : Nat → Nat) (n : Nat) : Nat := f (f n)

example : twice (· + 3) 4 = 10 := sorry

example (f : Nat → Nat) : twice f = fun n => f (f n) := sorry

example (n : Nat) : n + 2 = (n + 1) + 1 := sorry

example (n : Nat) : 2 + n = (1 + n) + 1 := sorry

example (xs : List Nat) : ([] ++ xs).length = xs.length := sorry

example (xs : List Nat) : (xs ++ []).length = xs.length := sorry

example (p : Nat × Nat) : (p.1, p.2).1 = p.1 := sorry

example (b : Bool) : (if b then 1 else 1) = 1 := sorry

example (h1 h2 : 2 + 2 = 4) : h1 = h2 := sorry

example (s : Unit → Nat) : (fun u => s u) = s := sorry

-- --- Ejercicio 18.2 (★) ---

example (a b : Nat) (h : a = b) (ha : a * 2 = 10) : b * 2 = 10 := sorry

example (xs ys : List Nat) (h : xs = ys) (hx : xs.length = 3) : ys.length = 3 := sorry

example (p q : Nat → Prop) (a b : Nat) (h : a = b) (hp : p a) (hq : q b) : p b ∧ q a := sorry

example (f : Nat → Nat) (a : Nat) (h : f a = a) : f (f a) = a := sorry

-- --- Ejercicio 18.3 (★★) ---

theorem eq_trans_left {α : Type} {a b c : α} (h1 : a = c) (h2 : b = c) : a = b :=
  sorry

theorem congr_fun {α β : Type} {f g : α → β} (h : f = g) (a : α) : f a = g a :=
  sorry

theorem congr_two {α β γ : Type} (f : α → β → γ) {a a' : α} {b b' : β}
    (h1 : a = a') (h2 : b = b') : f a b = f a' b' :=
  sorry

-- --- Ejercicio 18.4 (★★) ---

theorem one_add : ∀ n : Nat, 1 + n = n + 1 :=
  sorry

theorem zero_mul : ∀ n : Nat, 0 * n = 0 :=
  sorry

theorem append_nil {α : Type} : ∀ xs : List α, xs ++ [] = xs :=
  sorry

theorem map_id {α : Type} : ∀ xs : List α, xs.map (fun x => x) = xs :=
  sorry

-- --- Ejercicio 18.5 (★★) ---

theorem true_not_false : true ≠ false :=
  sorry

theorem cons_ne_nil {α : Type} (x : α) (xs : List α) : x :: xs ≠ [] :=
  sorry

theorem ne_of_apply {α β : Type} (f : α → β) {a b : α} (h : f a ≠ f b) : a ≠ b :=
  sorry

theorem cons_inj_head {α : Type} {x y : α} {xs ys : List α}
    (h : x :: xs = y :: ys) : x = y :=
  sorry

-- --- Ejercicio 18.6 (★★) ---

theorem add_assoc : ∀ a b c : Nat, (a + b) + c = a + (b + c) :=
  sorry

theorem add_left_comm (a b c : Nat) : a + (b + c) = b + (a + c) :=
  sorry

theorem length_append {α : Type} :
    ∀ xs ys : List α, (xs ++ ys).length = xs.length + ys.length :=
  sorry

-- --- Ejercicio 18.7 (★★) ---

inductive Light where
  | red | amber | green
  deriving BEq

theorem light_beq_refl : ∀ l : Light, (l == l) = true :=
  sorry

theorem beq_refl : ∀ n : Nat, (n == n) = true :=
  sorry

inductive Parity where
  | even | odd | alsoEven

instance : BEq Parity where
  beq := sorry

theorem parity_beq : (Parity.even == Parity.alsoEven) = true :=
  sorry

theorem parity_ne : Parity.even ≠ Parity.alsoEven :=
  sorry

-- #eval [0.0 / 0.0].contains (0.0 / 0.0 : Float)

-- --- Ejercicio 18.8 (★★★) ---

namespace Dep

def Vec.append {α : Type} {n m : Nat} : Vec α n → Vec α m → Vec α (n + m) :=
  sorry

-- #eval (abc.append abc).toList    -- ['a', 'b', 'c', 'a', 'b', 'c']

end Dep

-- --- Ejercicio 18.9 (★★★) ---

def LeibnizEq {α : Type} (a b : α) : Prop := ∀ p : α → Prop, p a → p b

theorem leibniz_iff_eq {α : Type} (a b : α) : LeibnizEq a b ↔ a = b :=
  sorry
