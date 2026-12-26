-- Capítulo 18 — La igualdad
-- Ejecutar con:  lake lean Cap18.lean   (desde la carpeta codigo/; muestra la salida
--                de #check, #print, #reduce y #eval). `lake build` lo compila con los demás.
-- Requiere la toolchain leanprover/lean4:v4.36.0 (archivo lean-toolchain).
--
-- No importa ningún otro capítulo: repite, en `namespace Dep`, la declaración de
-- `Vec` del capítulo 16.
-- Los bloques que fallan a propósito van comentados, tras la marca
-- ERROR ESPERADO y el mensaje real del compilador.
-- Este archivo no contiene ninguna táctica ni ningún `sorry`.

-- --- 18.1 ¿Qué es una prueba de `a = b`? ---

#check 2 + 2 = 4    -- 2 + 2 = 4 : Prop
#check 2 + 2 = 5    -- 2 + 2 = 5 : Prop

#check @Eq        -- @Eq : {α : Sort u_1} → α → α → Prop
#check Eq 2 3     -- 2 = 3 : Prop

-- --- 18.2 `Eq` y `rfl` ---

#print Eq
-- inductive Eq.{u_1} : {α : Sort u_1} → α → α → Prop
-- number of parameters: 2
-- constructors:
-- Eq.refl : ∀ {α : Sort u_1} (a : α), a = a

universe u

inductive MyEq {α : Sort u} (a : α) : α → Prop where
  | refl : MyEq a a

#check @MyEq.refl    -- @MyEq.refl : ∀ {α : Sort u_1} {a : α}, MyEq a a

example : MyEq 4 4 := MyEq.refl

#check Eq.refl 4    -- Eq.refl 4 : 4 = 4

example : 4 = 4 := Eq.refl 4

#print rfl
-- def rfl.{u} : ∀ {α : Sort u} {a : α}, a = a :=
-- fun {α} {a} => Eq.refl a

example : 2 + 2 = 4 := Eq.refl 4

-- ERROR ESPERADO
-- example : 2 + 2 = 5 := rfl
--
-- Pruebas.lean:1:23: error: Type mismatch
--   rfl
-- has type
--   ?m.16 = ?m.16
-- but is expected to have type
--   2 + 2 = 5

-- --- 18.3 Igualdad definicional: lo que el kernel calcula ---

def double (n : Nat) : Nat := n + n

-- δ: desplegar una definición
example (n : Nat) : double n = n + n := rfl

-- β: aplicar una función a su argumento
example (f : Nat → Nat) (a : Nat) : (fun x => f (f x)) a = f (f a) := rfl

-- ι: un análisis por casos ante un constructor
example (α : Type) (x : α) (xs : List α) : (x :: xs).length = xs.length + 1 := rfl

example (b c : Nat) : (match true with | true => b | false => c) = b := rfl

-- η: una función es igual a su envoltorio
example (f : Nat → Nat) : (fun x => f x) = f := rfl

-- η de estructuras: un valor es igual a la reconstrucción de sus campos
example (α β : Type) (p : α × β) : (p.1, p.2) = p := rfl

example (u : Unit) : u = () := rfl

-- ζ: un `let` es igual a su cuerpo con el valor sustituido
example (n : Nat) : (let x := n + 1; x + x) = (n + 1) + (n + 1) := rfl

-- irrelevancia de pruebas
example (a b : Nat) (h1 h2 : a = b) : h1 = h2 := rfl

-- todas juntas
example : double (2 + 1) = 6 := rfl

example : (fun n : Nat => n + 0) = (fun n => n) := rfl

#reduce fun n : Nat => n + 2
-- fun n => n.succ.succ
#reduce fun xs : List Nat => [1, 2] ++ xs
-- fun xs => 1 :: 2 :: xs

-- ERROR ESPERADO
-- example : (fun n : Nat => 0 + n) = (fun n => n) := rfl
--
-- Pruebas.lean:1:51: error: Type mismatch
--   rfl
-- has type
--   ?m.11 = ?m.11
-- but is expected to have type
--   (fun n => 0 + n) = fun n => n

def bits (n : Nat) : Nat :=
  if n = 0 then 0 else 1 + bits (n / 2)
termination_by n

#eval bits 5    -- 3

-- ERROR ESPERADO
-- example : bits 5 = 3 := rfl
--
-- Pruebas.lean:5:24: error: Type mismatch
--   rfl
-- has type
--   ?m.7 = ?m.7
-- but is expected to have type
--   bits 5 = 3

#eval (0.1 + 0.2 : Float)    -- 0.300000

-- ERROR ESPERADO
-- example : (0.1 + 0.2 : Float) = 0.3 := rfl
--
-- Pruebas.lean:1:39: error: Type mismatch
--   rfl
-- has type
--   ?m.13 = ?m.13
-- but is expected to have type
--   0.1 + 0.2 = 0.3

-- --- 18.4 Sustituir iguales por iguales: `Eq.subst` y `▸` ---

theorem subst_by_match {α : Type} {p : α → Prop} {a b : α}
    (h : a = b) (ha : p a) : p b :=
  match h with
  | rfl => ha

#check @Eq.subst
-- @Eq.subst : ∀ {α : Sort u_1} {motive : α → Prop} {a b : α}, a = b → motive a → motive b

example (p : Nat → Prop) (a b : Nat) (h : a = b) (ha : p a) : p b :=
  Eq.subst h ha

-- ERROR ESPERADO
-- example (a b : Nat) (h : a = b) (ha : a + 1 = 5) : b + 1 = 5 :=
--   Eq.subst h ha
--
-- Pruebas.lean:2:13: error: Application type mismatch: The argument
--   ha
-- has type
--   a + 1 = 5
-- but is expected to have type
--   b + 1 = ?m.22
-- in the application
--   Eq.subst ?m.24 ha
-- Pruebas.lean:2:11: error: Application type mismatch: The argument
--   h
-- has type
--   a = b
-- but is expected to have type
--   ?m.22 = 5
-- in the application
--   Eq.subst h

example (a b : Nat) (h : a = b) (ha : a + 1 = 5) : b + 1 = 5 :=
  Eq.subst (motive := fun x => x + 1 = 5) h ha

example (a b : Nat) (h : a = b) (ha : a + 1 = 5) : b + 1 = 5 :=
  h ▸ ha

example (p : Nat → Prop) (a b : Nat) (h : a = b) (hb : p b) : p a :=
  h ▸ hb

example (n : Nat) (h : n = 3) : n + 1 = 4 :=
  h ▸ rfl

example (xs : List Nat) (h : xs = []) : xs.length = 0 :=
  h ▸ rfl

namespace Dep

inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (head : α) (tail : Vec α n) : Vec α (n + 1)

def Vec.toList {α : Type} {n : Nat} : Vec α n → List α
  | .nil => []
  | .cons x v => x :: v.toList

example {α : Type} {n m : Nat} (h : n = m) (v : Vec α n) : Vec α m :=
  match h with
  | rfl => v

def Vec.cast {α : Type} {n m : Nat} (h : n = m) (v : Vec α n) : Vec α m :=
  h ▸ v

def abc : Vec Char 3 := .cons 'a' (.cons 'b' (.cons 'c' .nil))

example : Vec Char (1 + 2) := abc

example (k : Nat) (h : 3 = k) : Vec Char k := Vec.cast h abc

#eval (Vec.cast rfl abc).toList    -- ['a', 'b', 'c']

example : Vec.cast rfl abc = abc := rfl

end Dep

-- --- 18.5 `Eq.symm`, `Eq.trans`, `congrArg` ---

theorem eq_symm {α : Type} {a b : α} (h : a = b) : b = a :=
  Eq.subst (motive := fun x => x = a) h rfl

theorem eq_trans {α : Type} {a b c : α} (h1 : a = b) (h2 : b = c) : a = c :=
  Eq.subst (motive := fun x => a = x) h2 h1

theorem eq_congr {α β : Type} {a b : α} (f : α → β) (h : a = b) : f a = f b :=
  Eq.subst (motive := fun x => f a = f x) h rfl

example {α : Type} {a b : α} (h : a = b) : b = a := h ▸ rfl

example {α : Type} {a b c : α} (h1 : a = b) (h2 : b = c) : a = c := h2 ▸ h1

example {α β : Type} {a b : α} (f : α → β) (h : a = b) : f a = f b := h ▸ rfl

#check @Eq.symm
-- @Eq.symm : ∀ {α : Sort u_1} {a b : α}, a = b → b = a
#check @Eq.trans
-- @Eq.trans : ∀ {α : Sort u_1} {a b c : α}, a = b → b = c → a = c
#check @congrArg
-- @congrArg : ∀ {α : Sort u_1} {β : Sort u_2} {a₁ a₂ : α} (f : α → β), a₁ = a₂ → f a₁ = f a₂
#check @congrFun
-- @congrFun : ∀ {α : Sort u_1} {β : α → Sort u_2} {f g : (x : α) → β x}, f = g → ∀ (a : α), f a = g a

example (a b c : Nat) (h1 : a = b) (h2 : c = b) : a = c :=
  h1.trans h2.symm

example (a b : Nat) (h : a = b) : a * a + 1 = b * b + 1 :=
  congrArg (fun x => x * x + 1) h

example (f g : Nat → Nat) (h : f = g) : f 0 = g 0 :=
  congrFun h 0

-- --- 18.6 Donde `rfl` no llega: `0 + n = n` como función recursiva ---

theorem zero_add : ∀ n : Nat, 0 + n = n
  | 0 => rfl
  | n + 1 => congrArg (· + 1) (zero_add n)

#check zero_add 5    -- zero_add 5 : 0 + 5 = 5

-- ERROR ESPERADO
-- theorem circular : ∀ n : Nat, 0 + n = n
--   | n => circular n
--
-- Pruebas.lean:1:8: error: fail to show termination for
--   circular
-- with errors
-- failed to infer structural recursion:
-- Not considering parameter n of circular:
--   it is unchanged in the recursive calls
-- no parameters suitable for structural recursion
--
-- well-founded recursion cannot be used, `circular` does not take any (non-fixed) arguments

theorem succ_add : ∀ n m : Nat, (n + 1) + m = (n + m) + 1
  | _, 0 => rfl
  | n, m + 1 => congrArg (· + 1) (succ_add n m)

namespace Dep

example (α : Type) (n : Nat) (v : Vec α (0 + n)) : Vec α n :=
  zero_add n ▸ v

example (α : Type) (n : Nat) (v : Vec α n) : Vec α (0 + n) :=
  (zero_add n).symm ▸ v

-- ERROR ESPERADO
-- example (α : Type) (n : Nat) (v : Vec α n) : Vec α (0 + n) :=
--   zero_add n ▸ v
--
-- Pruebas.lean:10:15: error: Type mismatch
--   v
-- has type
--   Vec α n
-- but is expected to have type
--   Vec α (0 + (0 + n))

end Dep

#check Nat.zero_add    -- Nat.zero_add (n : Nat) : 0 + n = n
#check Nat.succ_add    -- Nat.succ_add (n m : Nat) : n.succ + m = (n + m).succ

-- --- 18.7 `=` frente a `==`; `≠` ---

#check 2 ≠ 3    -- 2 ≠ 3 : Prop

#print Ne
-- @[reducible] def Ne.{u} : {α : Sort u} → α → α → Prop :=
-- fun {α} a b => ¬a = b

example : (2 ≠ 3) = (2 = 3 → False) := rfl

def AtZero : Nat → Prop
  | 0 => True
  | _ + 1 => False

theorem zero_ne_one : 0 ≠ 1 :=
  fun h => Eq.subst (motive := AtZero) h trivial

theorem succ_ne_zero (n : Nat) : n + 1 ≠ 0 :=
  fun h => Eq.subst (motive := AtZero) h.symm trivial

example : 2 ≠ 3 := fun h => nomatch h

example : true ≠ false := fun h => nomatch h

def pred : Nat → Nat
  | 0 => 0
  | n + 1 => n

theorem succ_inj {n m : Nat} (h : n + 1 = m + 1) : n = m :=
  congrArg pred h

theorem ne_symm {α : Type} {a b : α} (h : a ≠ b) : b ≠ a :=
  fun hba => h hba.symm

#check 2 == 3    -- 2 == 3 : Bool
#check 2 = 3     -- 2 = 3 : Prop

structure Coupon where
  code : Nat

instance : BEq Coupon where
  beq _ _ := true

#eval Coupon.mk 1 == Coupon.mk 2    -- true

example : Coupon.mk 1 ≠ Coupon.mk 2 :=
  fun h => zero_ne_one (succ_inj (congrArg Coupon.code h))

#eval (0.0 / 0.0 : Float)                   -- NaN
#eval (0.0 / 0.0 : Float) == 0.0 / 0.0      -- false

example : (0.0 / 0.0 : Float) = 0.0 / 0.0 := rfl

example : (fun n : Nat => n + 0) = (fun n => n) := rfl

-- ERROR ESPERADO
-- #eval (fun n : Nat => n + 0) == (fun n => n)
--
-- Pruebas.lean:1:6: error(lean.synthInstanceFailed): failed to synthesize instance of type class
--   BEq (Nat → Nat)
--
-- Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.

example : (2 == 2) = true := rfl

#check @eq_of_beq
-- @eq_of_beq : ∀ {α : Type u_1} {inst : BEq α} [self : LawfulBEq α] {a b : α}, (a == b) = true → a = b

example (a b : Nat) (h : (a == b) = true) : a = b := eq_of_beq h

-- --- 18.8 `calc` en modo término ---

example (a b c d : Nat) (h1 : a = b) (h2 : b = c) (h3 : c = d) : a = d :=
  (h1.trans h2).trans h3

example (a b c d : Nat) (h1 : a = b) (h2 : b = c) (h3 : c = d) : a = d :=
  calc a = b := h1
    _ = c := h2
    _ = d := h3

-- ERROR ESPERADO
-- example (a b c : Nat) (h1 : a = b) (h2 : c = b) : a = c :=
--   calc a = b := h1
--     _ = c := h2
--
-- Pruebas.lean:3:13: error: Type mismatch
--   h2
-- has type
--   c = b
-- but is expected to have type
--   b = c

theorem add_comm : ∀ n m : Nat, n + m = m + n
  | n, 0 => (zero_add n).symm
  | n, m + 1 =>
    calc n + (m + 1)
        = (n + m) + 1 := rfl
      _ = (m + n) + 1 := congrArg (· + 1) (add_comm n m)
      _ = (m + 1) + n := (succ_add m n).symm

example : ∀ n m : Nat, n + m = m + n
  | n, 0 => (zero_add n).symm
  | n, m + 1 => (congrArg (· + 1) (add_comm n m)).trans (succ_add m n).symm

#check Nat.add_comm    -- Nat.add_comm (n m : Nat) : n + m = m + n

namespace Dep

#eval (Vec.cast (add_comm 1 2) abc).toList    -- ['a', 'b', 'c']

-- ERROR ESPERADO
-- example (α : Type) (n : Nat) (v : Vec α n) (w : Vec α (0 + n)) : Prop :=
--   v = w
--
-- Pruebas.lean:10:6: error: Type mismatch
--   w
-- has type
--   Vec α (0 + n)
-- but is expected to have type
--   Vec α n

end Dep

#check @funext
-- @funext : ∀ {α : Sort u_1} {β : α → Sort u_2} {f g : (x : α) → β x}, (∀ (x : α), f x = g x) → f = g
#check @propext
-- @propext : ∀ {a b : Prop}, (a ↔ b) → a = b
