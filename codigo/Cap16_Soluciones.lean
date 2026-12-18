-- Capítulo 16 — Soluciones de los ejercicios
-- Ejecutar con:  lake lean Cap16_Soluciones.lean   (desde la carpeta codigo/)
-- Requiere la toolchain leanprover/lean4:v4.36.0.
-- Los bloques que fallan a propósito van comentados, tras la marca ERROR ESPERADO
-- y el mensaje real del compilador. Sin tácticas y sin `sorry`.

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
-- (n : Nat) → Vec Bool n : Type
#check (n : Nat) → Vec Bool 3
-- Nat → Vec Bool 3 : Type
#check ∀ n : Nat, Vec Bool n
-- (n : Nat) → Vec Bool n : Type
#check (b : Bool) → b = b
-- ∀ (b : Bool), b = b : Prop
#check Nat → Prop
-- Nat → Prop : Type
#check ∀ p : Nat → Prop, p 0 → p 0
-- ∀ (p : Nat → Prop), p 0 → p 0 : Prop
#check (α : Type) → (n : Nat) → Vec α n → List α
-- (α : Type) → (n : Nat) → Vec α n → List α : Type 1
#check ∀ (α : Type) (x : α), [x].length = 1
-- ∀ (α : Type) (x : α), [x].length = 1 : Prop

-- --- Ejercicio 16.2 ---

def Vec.tail {α : Type} {n : Nat} : Vec α (n + 1) → Vec α n
  | .cons _ v => v

def Vec.snoc {α : Type} {n : Nat} : Vec α n → α → Vec α (n + 1)
  | .nil, y => .cons y .nil
  | .cons x v, y => .cons x (v.snoc y)

def Vec.zipWith {α β γ : Type} {n : Nat} (f : α → β → γ) : Vec α n → Vec β n → Vec γ n
  | .nil, .nil => .nil
  | .cons x v, .cons y w => .cons (f x y) (v.zipWith f w)

#eval ((Vec.replicate 3 'a').snoc 'b').toList
-- ['a', 'a', 'a', 'b']
#eval ((Vec.replicate 2 10).zipWith (· + ·) (Vec.replicate 2 5)).toList
-- [15, 15]

-- ERROR ESPERADO
-- #eval ((Vec.replicate 3 1).zip (Vec.replicate 2 'a')).toList
--
-- Pruebas.lean:34:31: error: Application type mismatch: The argument
--   Vec.replicate 2 'a'
-- has type
--   Vec Char 2
-- but is expected to have type
--   Vec ?m.8 3
-- in the application
--   (Vec.replicate 3 1).zip (Vec.replicate 2 'a')

-- --- Ejercicio 16.3 ---

theorem all_elim {α : Type} {r : α → α → Prop} (h : ∀ x y, r x y) (a : α) : r a a :=
  h a a

theorem all_self {α : Type} {p : α → Prop} : ∀ x, p x → p x :=
  fun _ hx => hx

theorem all_mp {α : Type} {p q : α → Prop} (h : ∀ x, p x → q x) (a : α) (ha : p a) : q a :=
  h a ha

theorem twice_all : ∀ n : Nat, Twice n (n + n) :=
  fun _ => rfl

-- --- Ejercicio 16.4 ---

theorem all_trans {α : Type} {p q s : α → Prop} :
    (∀ x, p x → q x) → (∀ x, q x → s x) → ∀ x, p x → s x :=
  fun hpq hqs x hx => hqs x (hpq x hx)

theorem all_imp_const {α : Type} {A : Prop} {p : α → Prop} :
    (∀ x, A → p x) ↔ (A → ∀ x, p x) :=
  ⟨fun h a x => h x a, fun h x a => h a x⟩

theorem all_iff {α : Type} {p q : α → Prop} :
    (∀ x, p x ↔ q x) → ((∀ x, p x) ↔ (∀ x, q x)) :=
  fun h => ⟨fun hp x => (h x).mp (hp x), fun hq x => (h x).mpr (hq x)⟩

theorem all_contrapositive {α : Type} {p q : α → Prop} :
    (∀ x, p x → ¬q x) → ∀ x, q x → ¬p x :=
  fun h x hq hp => h x hp hq

theorem not_all_absurd {α : Type} {p : α → Prop} (a : α) : ¬(∀ x, p x ∧ ¬p x) :=
  fun h => (h a).2 (h a).1

-- --- Ejercicio 16.5 ---

theorem asymm_of_irrefl_trans {α : Type} {r : α → α → Prop}
    (irrefl : ∀ x, ¬r x x)
    (trans : ∀ x y z, r x y → r y z → r x z) :
    ∀ x y, r x y → ¬r y x :=
  fun x y hxy hyx => irrefl x (trans x y x hxy hyx)

theorem symm_of_refl_euclid {α : Type} {r : α → α → Prop}
    (refl : ∀ x, r x x)
    (euclid : ∀ x y z, r x y → r x z → r y z) :
    ∀ x y, r x y → r y x :=
  fun x y h => euclid x y x h (refl x)

-- --- Ejercicio 16.6 ---

example : ∀ n : Nat, n + 1 = Nat.succ n := fun _ => rfl

example : ∀ n : Nat, n * 0 = 0 := fun _ => rfl

example : ∀ b : Bool, (false || b) = b := fun _ => rfl

example : ∀ (α : Type) (x y : α), [x, y].length = 2 := fun _ _ _ => rfl

example : ∀ (α : Type) (n : Nat) (x : α) (v : Vec α n), (Vec.cons x v).head = x :=
  fun _ _ _ _ => rfl

example : ∀ b : Bool, (b || false) = b :=
  fun b =>
    match b with
    | true => rfl
    | false => rfl

example : ∀ b : Bool, (!(!b)) = b
  | true => rfl
  | false => rfl

-- ERROR ESPERADO
-- example : ∀ n : Nat, 1 + n = Nat.succ n := fun n => rfl
--
-- Pruebas.lean:34:52: error: Type mismatch
--   rfl
-- has type
--   ?m.10 = ?m.10
-- but is expected to have type
--   1 + n = n.succ

-- --- Ejercicio 16.7 ---

def Light.prev : Light → Light
  | .red => .amber
  | .amber => .green
  | .green => .red

theorem prev_next : ∀ l : Light, l.next.prev = l
  | .red => rfl
  | .amber => rfl
  | .green => rfl

theorem next_prev : ∀ l : Light, l.prev.next = l
  | .red => rfl
  | .amber => rfl
  | .green => rfl

inductive Impossible where

theorem all_impossible (p : Impossible → Prop) : ∀ x, p x :=
  fun x => nomatch x

theorem impossible_false : ∀ _ : Impossible, False :=
  fun x => nomatch x

-- --- Ejercicio 16.8 ---

def Vec.append {α : Type} {n m : Nat} : Vec α n → Vec α m → Vec α (m + n)
  | .nil, w => w
  | .cons x v, w => .cons x (v.append w)

#eval ((Vec.replicate 2 'a').append (Vec.replicate 1 'b')).toList
-- ['a', 'a', 'b']

-- ERROR ESPERADO
-- def Vec.append {α : Type} {n m : Nat} : Vec α n → Vec α m → Vec α (n + m)
--   | .nil, w => w
--   | .cons x v, w => .cons x (v.append w)
--
-- Pruebas.lean:35:2: error: Type mismatch
--   w
-- has type
--   Vec α m
-- but is expected to have type
--   Vec α (0 + m)
-- Pruebas.lean:36:2: error: Type mismatch
--   cons x (append v w)
-- has type
--   Vec α (n✝ + m + 1)
-- but is expected to have type
--   Vec α (n✝ + 1 + m)

#check ∀ m : Nat, 0 + m = m
-- ∀ (m : Nat), 0 + m = m : Prop
#check ∀ k m : Nat, (k + 1) + m = (k + m) + 1
-- ∀ (k m : Nat), k + 1 + m = k + m + 1 : Prop

-- --- Ejercicio 16.9 ---

theorem dne_of_em : (∀ A : Prop, A ∨ ¬A) → ∀ A : Prop, ¬¬A → A :=
  fun em A nnA =>
    match em A with
    | Or.inl a => a
    | Or.inr notA => False.elim (nnA notA)

theorem dne_of_peirce : (∀ A B : Prop, ((A → B) → A) → A) → ∀ A : Prop, ¬¬A → A :=
  fun peirce A nnA => peirce A False (fun notA => False.elim (nnA notA))

def FalseEnc : Prop := ∀ C : Prop, C

theorem false_enc_def : FalseEnc = ((C : Prop) → C) :=
  rfl

def TrueEnc : Prop := ∀ C : Prop, C → C

theorem true_enc_iff : TrueEnc ↔ True :=
  ⟨fun _ => True.intro, fun _ _ c => c⟩

def LeibnizEq {α : Type} (a b : α) : Prop := ∀ p : α → Prop, p a → p b

theorem LeibnizEq.refl {α : Type} (a : α) : LeibnizEq a a :=
  fun _ pa => pa

theorem LeibnizEq.trans {α : Type} {a b c : α}
    (h1 : LeibnizEq a b) (h2 : LeibnizEq b c) : LeibnizEq a c :=
  fun p pa => h2 p (h1 p pa)

theorem LeibnizEq.symm {α : Type} {a b : α} (h : LeibnizEq a b) : LeibnizEq b a :=
  fun p => h (fun x => p x → p a) (fun pa => pa)
