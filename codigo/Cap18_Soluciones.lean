-- Capítulo 18 — Soluciones de los ejercicios
-- Ejecutar con:  lake lean Cap18_Soluciones.lean   (desde la carpeta codigo/).
-- Requiere la toolchain leanprover/lean4:v4.36.0. No importa ningún otro capítulo.
-- Todas las pruebas son términos: no hay tácticas ni `sorry`.
-- Los bloques que Lean rechaza van comentados, tras la marca ERROR ESPERADO.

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

-- --- Ejercicio 18.1 ---

def twice (f : Nat → Nat) (n : Nat) : Nat := f (f n)

example : twice (· + 3) 4 = 10 := rfl

example (f : Nat → Nat) : twice f = fun n => f (f n) := rfl

example (n : Nat) : n + 2 = (n + 1) + 1 := rfl

example (xs : List Nat) : ([] ++ xs).length = xs.length := rfl

example (p : Nat × Nat) : (p.1, p.2).1 = p.1 := rfl

example (h1 h2 : 2 + 2 = 4) : h1 = h2 := rfl

example (s : Unit → Nat) : (fun u => s u) = s := rfl

-- Las tres que `rfl` no demuestra (ERROR ESPERADO: `Type mismatch` en cada una):
--
-- example (n : Nat) : 2 + n = (1 + n) + 1 := rfl
--
-- example (xs : List Nat) : (xs ++ []).length = xs.length := rfl
--
-- example (b : Bool) : (if b then 1 else 1) = 1 := rfl

-- --- Ejercicio 18.2 ---

example (a b : Nat) (h : a = b) (ha : a * 2 = 10) : b * 2 = 10 := h ▸ ha

example (a b : Nat) (h : a = b) (ha : a * 2 = 10) : b * 2 = 10 :=
  Eq.subst (motive := fun x => x * 2 = 10) h ha

example (xs ys : List Nat) (h : xs = ys) (hx : xs.length = 3) : ys.length = 3 := h ▸ hx

example (xs ys : List Nat) (h : xs = ys) (hx : xs.length = 3) : ys.length = 3 :=
  Eq.subst (motive := fun l => l.length = 3) h hx

example (p q : Nat → Prop) (a b : Nat) (h : a = b) (hp : p a) (hq : q b) : p b ∧ q a :=
  ⟨h ▸ hp, h ▸ hq⟩

example (p q : Nat → Prop) (a b : Nat) (h : a = b) (hp : p a) (hq : q b) : p b ∧ q a :=
  ⟨Eq.subst (motive := p) h hp, Eq.subst (motive := q) h.symm hq⟩

example (f : Nat → Nat) (a : Nat) (h : f a = a) : f (f a) = a := h.symm ▸ h

example (f : Nat → Nat) (a : Nat) (h : f a = a) : f (f a) = a :=
  Eq.subst (motive := fun x => f x = a) h.symm h

-- --- Ejercicio 18.3 ---

theorem eq_trans_left {α : Type} {a b c : α} (h1 : a = c) (h2 : b = c) : a = b :=
  h2 ▸ h1

theorem congr_fun {α β : Type} {f g : α → β} (h : f = g) (a : α) : f a = g a :=
  h ▸ rfl

theorem congr_two {α β γ : Type} (f : α → β → γ) {a a' : α} {b b' : β}
    (h1 : a = a') (h2 : b = b') : f a b = f a' b' :=
  h1 ▸ h2 ▸ rfl

example {α : Type} {a b c : α} (h1 : a = c) (h2 : b = c) : a = b :=
  Eq.subst (motive := fun x => a = x) (Eq.subst (motive := fun x => x = b) h2 rfl) h1

example {α β : Type} {f g : α → β} (h : f = g) (a : α) : f a = g a :=
  Eq.subst (motive := fun k => f a = k a) h rfl

example {α β γ : Type} (f : α → β → γ) {a a' : α} {b b' : β}
    (h1 : a = a') (h2 : b = b') : f a b = f a' b' :=
  Eq.subst (motive := fun x => f a b = f x b') h1
    (Eq.subst (motive := fun y => f a b = f a y) h2 rfl)

-- --- Ejercicio 18.4 ---

theorem one_add : ∀ n : Nat, 1 + n = n + 1
  | 0 => rfl
  | n + 1 => congrArg (· + 1) (one_add n)

theorem zero_mul : ∀ n : Nat, 0 * n = 0
  | 0 => rfl
  | n + 1 => zero_mul n

theorem append_nil {α : Type} : ∀ xs : List α, xs ++ [] = xs
  | [] => rfl
  | x :: xs => congrArg (x :: ·) (append_nil xs)

theorem map_id {α : Type} : ∀ xs : List α, xs.map (fun x => x) = xs
  | [] => rfl
  | x :: xs => congrArg (x :: ·) (map_id xs)

-- --- Ejercicio 18.5 ---

def IsTrue : Bool → Prop
  | true => True
  | false => False

theorem true_not_false : true ≠ false :=
  fun h => Eq.subst (motive := IsTrue) h trivial

theorem cons_ne_nil {α : Type} (x : α) (xs : List α) : x :: xs ≠ [] :=
  fun h => nomatch h

theorem ne_of_apply {α β : Type} (f : α → β) {a b : α} (h : f a ≠ f b) : a ≠ b :=
  fun hab => h (congrArg f hab)

def headOr {α : Type} (d : α) : List α → α
  | [] => d
  | x :: _ => x

theorem cons_inj_head {α : Type} {x y : α} {xs ys : List α}
    (h : x :: xs = y :: ys) : x = y :=
  congrArg (headOr x) h

-- --- Ejercicio 18.6 ---

theorem add_assoc : ∀ a b c : Nat, (a + b) + c = a + (b + c)
  | _, _, 0 => rfl
  | a, b, c + 1 => congrArg (· + 1) (add_assoc a b c)

theorem add_left_comm (a b c : Nat) : a + (b + c) = b + (a + c) :=
  calc a + (b + c)
      = (a + b) + c := (add_assoc a b c).symm
    _ = (b + a) + c := congrArg (· + c) (add_comm a b)
    _ = b + (a + c) := add_assoc b a c

theorem length_append {α : Type} :
    ∀ xs ys : List α, (xs ++ ys).length = xs.length + ys.length
  | [], ys => (zero_add ys.length).symm
  | x :: xs, ys =>
    calc ((x :: xs) ++ ys).length
        = (xs ++ ys).length + 1 := rfl
      _ = (xs.length + ys.length) + 1 := congrArg (· + 1) (length_append xs ys)
      _ = (xs.length + 1) + ys.length := (succ_add xs.length ys.length).symm

-- --- Ejercicio 18.7 ---

inductive Light where
  | red | amber | green
  deriving BEq

theorem light_beq_refl : ∀ l : Light, (l == l) = true
  | .red => rfl
  | .amber => rfl
  | .green => rfl

-- ERROR ESPERADO
-- example : ∀ n : Nat, (n == n) = true := fun _ => rfl
--
-- Pruebas.lean:1:49: error: Type mismatch
--   rfl
-- has type
--   ?m.6 = ?m.6
-- but is expected to have type
--   (x✝ == x✝) = true

theorem beq_refl : ∀ n : Nat, (n == n) = true
  | 0 => rfl
  | n + 1 => beq_refl n

inductive Parity where
  | even | odd | alsoEven

instance : BEq Parity where
  beq
    | .odd, .odd => true
    | .odd, _ => false
    | _, .odd => false
    | _, _ => true

theorem parity_beq : (Parity.even == Parity.alsoEven) = true :=
  rfl

theorem parity_ne : Parity.even ≠ Parity.alsoEven :=
  fun h => nomatch h

#eval [0.0 / 0.0].contains (0.0 / 0.0 : Float)    -- false

-- --- Ejercicio 18.8 ---

namespace Dep

def Vec.append {α : Type} {n m : Nat} : Vec α n → Vec α m → Vec α (n + m)
  | .nil, w => Vec.cast (zero_add _).symm w
  | .cons x v, w => Vec.cast (succ_add _ _).symm (.cons x (v.append w))

#eval (abc.append abc).toList    -- ['a', 'b', 'c', 'a', 'b', 'c']

end Dep

-- --- Ejercicio 18.9 ---

def LeibnizEq {α : Type} (a b : α) : Prop := ∀ p : α → Prop, p a → p b

theorem leibniz_iff_eq {α : Type} (a b : α) : LeibnizEq a b ↔ a = b :=
  ⟨fun h => h (fun x => a = x) rfl, fun h _ ha => h ▸ ha⟩
