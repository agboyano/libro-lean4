-- Capítulo 16 — Ejercicios
-- Sustituye cada `sorry` por un término (sin tácticas). Mientras queden, Lean avisa con
--   warning: declaration uses `sorry`
-- al ejecutar  lake lean Cap16_Ejercicios.lean  (desde la carpeta codigo/).
-- En el ejercicio 16.1, escribe tu predicción en un comentario ANTES de ejecutar.
-- Una línea del ejercicio 16.2 está comentada porque Lean la rechaza: va tras la
-- marca ERROR ESPERADO. En el ejercicio 16.6, tres de los diez `sorry` no se pueden
-- sustituir todavía: al terminar, esos tres ejemplos deben quedar comentados.

-- Del capítulo (secciones 16.1, 16.2, 16.4 y 16.5)

inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (head : α) (tail : Vec α n) : Vec α (n + 1)

def Vec.head {α : Type} {n : Nat} : Vec α (n + 1) → α
  | .cons x _ => x

def Vec.toList {α : Type} {n : Nat} : Vec α n → List α
  | .nil => []
  | .cons x v => x :: v.toList

def Vec.map {α β : Type} {n : Nat} (f : α → β) : Vec α n → Vec β n
  | .nil => .nil
  | .cons x v => .cons (f x) (v.map f)

def Vec.zip {α β : Type} {n : Nat} : Vec α n → Vec β n → Vec (α × β) n
  | .nil, .nil => .nil
  | .cons x v, .cons y w => .cons (x, y) (v.zip w)

def Vec.replicate {α : Type} : (n : Nat) → α → Vec α n
  | 0, _ => .nil
  | k + 1, x => .cons x (Vec.replicate k x)

def Twice (n m : Nat) : Prop := m = n + n

inductive Light where
  | red | amber | green

def Light.next : Light → Light
  | .red => .green
  | .green => .amber
  | .amber => .red

-- --- Ejercicio 16.1 ---

#check (n : Nat) → Vec Bool n
#check (n : Nat) → Vec Bool 3
#check ∀ n : Nat, Vec Bool n
#check (b : Bool) → b = b
#check Nat → Prop
#check ∀ p : Nat → Prop, p 0 → p 0
#check (α : Type) → (n : Nat) → Vec α n → List α
#check ∀ (α : Type) (x : α), [x].length = 1

-- --- Ejercicio 16.2 ---

def Vec.tail {α : Type} {n : Nat} : Vec α (n + 1) → Vec α n :=
  sorry

def Vec.snoc {α : Type} {n : Nat} : Vec α n → α → Vec α (n + 1) :=
  sorry

def Vec.zipWith {α β γ : Type} {n : Nat} (f : α → β → γ) : Vec α n → Vec β n → Vec γ n :=
  sorry

-- ERROR ESPERADO: descomenta, lee el mensaje y explícalo.
-- #eval ((Vec.replicate 3 1).zip (Vec.replicate 2 'a')).toList

-- --- Ejercicio 16.3 ---

theorem all_elim {α : Type} {r : α → α → Prop} (h : ∀ x y, r x y) (a : α) : r a a :=
  sorry

theorem all_self {α : Type} {p : α → Prop} : ∀ x, p x → p x :=
  sorry

theorem all_mp {α : Type} {p q : α → Prop} (h : ∀ x, p x → q x) (a : α) (ha : p a) : q a :=
  sorry

theorem twice_all : ∀ n : Nat, Twice n (n + n) :=
  sorry

-- --- Ejercicio 16.4 ---

theorem all_trans {α : Type} {p q s : α → Prop} :
    (∀ x, p x → q x) → (∀ x, q x → s x) → ∀ x, p x → s x :=
  sorry

theorem all_imp_const {α : Type} {A : Prop} {p : α → Prop} :
    (∀ x, A → p x) ↔ (A → ∀ x, p x) :=
  sorry

theorem all_iff {α : Type} {p q : α → Prop} :
    (∀ x, p x ↔ q x) → ((∀ x, p x) ↔ (∀ x, q x)) :=
  sorry

theorem all_contrapositive {α : Type} {p q : α → Prop} :
    (∀ x, p x → ¬q x) → ∀ x, q x → ¬p x :=
  sorry

theorem not_all_absurd {α : Type} {p : α → Prop} (a : α) : ¬(∀ x, p x ∧ ¬p x) :=
  sorry

-- --- Ejercicio 16.5 ---

theorem asymm_of_irrefl_trans {α : Type} {r : α → α → Prop}
    (irrefl : ∀ x, ¬r x x)
    (trans : ∀ x y z, r x y → r y z → r x z) :
    ∀ x y, r x y → ¬r y x :=
  sorry

theorem symm_of_refl_euclid {α : Type} {r : α → α → Prop}
    (refl : ∀ x, r x x)
    (euclid : ∀ x y z, r x y → r x z → r y z) :
    ∀ x y, r x y → r y x :=
  sorry

-- --- Ejercicio 16.6 ---

example : ∀ n : Nat, n + 1 = Nat.succ n := sorry

example : ∀ n : Nat, 1 + n = Nat.succ n := sorry

example : ∀ n : Nat, n * 0 = 0 := sorry

example : ∀ n : Nat, 0 * n = 0 := sorry

example : ∀ b : Bool, (false || b) = b := sorry

example : ∀ b : Bool, (b || false) = b := sorry

example : ∀ b : Bool, (!(!b)) = b := sorry

example : ∀ (α : Type) (xs : List α), xs ++ [] = xs := sorry

example : ∀ (α : Type) (x y : α), [x, y].length = 2 := sorry

example : ∀ (α : Type) (n : Nat) (x : α) (v : Vec α n), (Vec.cons x v).head = x := sorry

-- --- Ejercicio 16.7 ---

def Light.prev : Light → Light :=
  sorry

theorem prev_next : ∀ l : Light, l.next.prev = l :=
  sorry

theorem next_prev : ∀ l : Light, l.prev.next = l :=
  sorry

inductive Impossible where

theorem all_impossible (p : Impossible → Prop) : ∀ x, p x :=
  sorry

theorem impossible_false : ∀ _ : Impossible, False :=
  sorry

-- --- Ejercicio 16.8 ---

def Vec.append {α : Type} {n m : Nat} : Vec α n → Vec α m → Vec α (m + n) :=
  sorry

-- --- Ejercicio 16.9 ---

theorem dne_of_em : (∀ A : Prop, A ∨ ¬A) → ∀ A : Prop, ¬¬A → A :=
  sorry

theorem dne_of_peirce : (∀ A B : Prop, ((A → B) → A) → A) → ∀ A : Prop, ¬¬A → A :=
  sorry

def FalseEnc : Prop := ∀ C : Prop, C

theorem false_enc_def : FalseEnc = ((C : Prop) → C) :=
  sorry

def TrueEnc : Prop := ∀ C : Prop, C → C

theorem true_enc_iff : TrueEnc ↔ True :=
  sorry

def LeibnizEq {α : Type} (a b : α) : Prop := ∀ p : α → Prop, p a → p b

theorem LeibnizEq.refl {α : Type} (a : α) : LeibnizEq a a :=
  sorry

theorem LeibnizEq.trans {α : Type} {a b c : α}
    (h1 : LeibnizEq a b) (h2 : LeibnizEq b c) : LeibnizEq a c :=
  sorry

theorem LeibnizEq.symm {α : Type} {a b : α} (h : LeibnizEq a b) : LeibnizEq b a :=
  sorry
