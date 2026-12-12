-- Capítulo 17 — Soluciones de los ejercicios
-- Ejecutar con:  lake lean Cap17_Soluciones.lean   (desde la carpeta codigo/).
-- Requiere la toolchain leanprover/lean4:v4.36.0. No importa ningún otro capítulo.
-- Todas las pruebas son términos: no hay tácticas ni `sorry`.
-- Los bloques que Lean rechaza van comentados, tras la marca ERROR ESPERADO.

-- Del capítulo (secciones 17.1 y 17.2, y `Twice` de la sección 16.4)

namespace Dep

inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (head : α) (tail : Vec α n) : Vec α (n + 1)

def Vec.toList {α : Type} {n : Nat} : Vec α n → List α
  | .nil => []
  | .cons x v => x :: v.toList

def Vec.get {α : Type} {n : Nat} : Vec α n → Fin n → α
  | .cons x _, ⟨0, _⟩ => x
  | .cons _ v, ⟨k + 1, h⟩ => v.get ⟨k, Nat.lt_of_succ_lt_succ h⟩

def Pos : Type := { n : Nat // 0 < n }

def Twice (n m : Nat) : Prop := m = n + n

-- --- Ejercicio 17.1 ---

#check (n : Nat) × Vec Bool n
-- (n : Nat) × Vec Bool n : Type
#check { n : Nat // n = 0 }
-- { n // n = 0 } : Type
#check ∃ n : Nat, n = 0
-- ∃ n, n = 0 : Prop
#check (α : Type) × (α → α)
-- (α : Type) × (α → α) : Type 1
#check ∃ α : Type, ∀ x : α, x = x
-- ∃ α, ∀ (x : α), x = x : Prop
#check { xs : List Nat // xs.length = 2 }
-- { xs // xs.length = 2 } : Type
#check Nonempty (Nat → Nat)
-- Nonempty (Nat → Nat) : Prop
#check (_ : Bool) × Fin 2
-- (_ : Bool) × Fin 2 : Type

-- --- Ejercicio 17.2 ---

def Vec.ofList {α : Type} : List α → (n : Nat) × Vec α n
  | [] => ⟨0, .nil⟩
  | x :: xs =>
    let ⟨n, v⟩ := Vec.ofList xs
    ⟨n + 1, .cons x v⟩

def packedToList {α : Type} (s : (n : Nat) × Vec α n) : List α :=
  s.2.toList

#eval (Vec.ofList ['x', 'y', 'z']).1
-- 3
#eval packedToList (Vec.ofList ['x', 'y', 'z'])
-- ['x', 'y', 'z']

example : packedToList (Vec.ofList [1, 2, 3]) = [1, 2, 3] := rfl

def toProd {α β : Type} : (_ : α) × β → α × β :=
  fun ⟨a, b⟩ => (a, b)

def ofProd {α β : Type} : α × β → (_ : α) × β :=
  fun p => ⟨p.1, p.2⟩

example {α β : Type} : ∀ p : α × β, toProd (ofProd p) = p :=
  fun _ => rfl

example {α β : Type} : ∀ s : (_ : α) × β, ofProd (toProd s) = s :=
  fun _ => rfl

-- --- Ejercicio 17.3 ---

example : ∃ n : Nat, n + n = 10 := ⟨5, rfl⟩

example : ∃ n : Nat, 2 * n = n + 3 := ⟨3, rfl⟩

example : ∃ xs : List Nat, xs.reverse = [1, 2, 3] := ⟨[3, 2, 1], rfl⟩

example : ∃ x y : Nat, x * y = 12 ∧ x + y = 7 := ⟨3, 4, rfl, rfl⟩

example : ∃ f : Nat → Nat, f 0 = 1 ∧ f 1 = 0 := ⟨fun n => 1 - n, rfl, rfl⟩

example : ∀ n : Nat, ∃ m : Nat, m = n + n := fun n => ⟨n + n, rfl⟩

theorem twice_ex : ∀ n : Nat, ∃ m : Nat, Twice n m :=
  fun n => ⟨n + n, rfl⟩

-- --- Ejercicio 17.4 ---

def first {α : Type} : { xs : List α // 0 < xs.length } → α
  | ⟨[], h⟩ => absurd h (Nat.lt_irrefl 0)
  | ⟨x :: _, _⟩ => x

#eval first ⟨[7, 8, 9], Nat.zero_lt_succ 2⟩
-- 7

def lastIndex (n : Nat) : Fin (n + 1) := ⟨n, Nat.lt_add_one n⟩

def toSub {n : Nat} (i : Fin n) : { k : Nat // k < n } := ⟨i.val, i.isLt⟩

def ofSub {n : Nat} (s : { k : Nat // k < n }) : Fin n := ⟨s.val, s.property⟩

example {n : Nat} : ∀ i : Fin n, ofSub (toSub i) = i := fun _ => rfl

def Vec.head {α : Type} {n : Nat} (v : Vec α (n + 1)) : α :=
  v.get ⟨0, Nat.zero_lt_succ n⟩

def Vec.last {α : Type} {n : Nat} (v : Vec α (n + 1)) : α :=
  v.get (lastIndex n)

def abc : Vec Char 3 := .cons 'a' (.cons 'b' (.cons 'c' .nil))

#eval abc.head
-- 'a'
#eval abc.last
-- 'c'

end Dep

-- --- Ejercicio 17.5 ---

section
variable {α : Type} {p q : α → Prop} {A B : Prop}

theorem ex_imp : (∀ x, p x → q x) → (∃ x, p x) → ∃ x, q x :=
  fun h ⟨w, hw⟩ => ⟨w, h w hw⟩

theorem ex_or : (∃ x, p x ∨ q x) ↔ (∃ x, p x) ∨ (∃ x, q x) :=
  Iff.intro
    (fun ⟨w, h⟩ =>
      match h with
      | Or.inl hp => Or.inl ⟨w, hp⟩
      | Or.inr hq => Or.inr ⟨w, hq⟩)
    (fun h =>
      match h with
      | Or.inl ⟨w, hp⟩ => ⟨w, Or.inl hp⟩
      | Or.inr ⟨w, hq⟩ => ⟨w, Or.inr hq⟩)

theorem ex_curry : ((∃ x, p x) → B) ↔ (∀ x, p x → B) :=
  Iff.intro
    (fun h x hx => h ⟨x, hx⟩)
    (fun h ⟨w, hw⟩ => h w hw)

theorem ex_const : (∃ _ : A, B) ↔ A ∧ B :=
  Iff.intro
    (fun ⟨a, b⟩ => ⟨a, b⟩)
    (fun ⟨a, b⟩ => ⟨a, b⟩)

theorem nonempty_iff : Nonempty α ↔ ∃ _ : α, True :=
  Iff.intro
    (fun ⟨a⟩ => ⟨a, trivial⟩)
    (fun ⟨a, _⟩ => ⟨a⟩)

end

-- --- Ejercicio 17.6 ---

-- ERROR ESPERADO
-- def e3 (h : Nonempty Bool) : Bool :=
--   match h with
--   | ⟨b⟩ => b
--
-- Pruebas.lean:2:2: error(nested.lean.propRecLargeElim): Tactic `cases` failed with a nested error:
-- Tactic `induction` failed: recursor `Nonempty.casesOn` can only eliminate into `Prop`

def e1 (_ : ∃ n : Nat, n = 0) : Nat := 0

theorem e2 (h : ∃ n : Nat, n + 1 = 3) : ∃ m : Nat, m + 1 = 3 ∨ m = 0 :=
  match h with
  | ⟨w, hw⟩ => ⟨w, Or.inl hw⟩

def e4 (A : Prop) (h : A ↔ A) : Nat :=
  match h with
  | ⟨_, _⟩ => 0

def e5 (s : { n : Nat // n = 0 }) : Nat := s.val

example : (⟨true⟩ : Nonempty Bool) = ⟨false⟩ := rfl

inductive Two (A : Prop) : Prop where
  | left (a : A) : Two A
  | right (a : A) : Two A

inductive Both (A B : Prop) : Prop where
  | mk (a : A) (b : B) : Both A B

inductive Tagged (A : Prop) : Prop where
  | mk (tag : Bool) (a : A) : Tagged A

def fromBoth (A B : Prop) (h : Both A B) : Nat :=
  match h with
  | .mk _ _ => 0

-- ERROR ESPERADO
-- def fromTwo (A : Prop) (h : Two A) : Nat :=
--   match h with
--   | .left _ => 0
--   | .right _ => 1
--
-- Pruebas.lean:12:2: error(nested.lean.propRecLargeElim): Tactic `cases` failed with a nested error:
-- Tactic `induction` failed: recursor `Two.casesOn` can only eliminate into `Prop`

-- ERROR ESPERADO
-- def fromTagged (A : Prop) (h : Tagged A) : Bool :=
--   match h with
--   | .mk tag _ => tag
--
-- Pruebas.lean:12:2: error(nested.lean.propRecLargeElim): Tactic `cases` failed with a nested error:
-- Tactic `induction` failed: recursor `Tagged.casesOn` can only eliminate into `Prop`

-- --- Ejercicio 17.7 ---

section
variable {α : Type} {p : α → Prop}

theorem not_all_not : (∃ x, p x) → ¬∀ x, ¬p x :=
  fun ⟨w, hw⟩ h => h w hw

theorem all_to_ex (a : α) : (∀ x, p x) → ∃ x, p x :=
  fun h => ⟨a, h a⟩

theorem not_not_ex : ¬¬(∃ x, p x) ↔ ¬∀ x, ¬p x :=
  Iff.intro
    (fun h k => h (fun ⟨w, hw⟩ => k w hw))
    (fun h k => h (fun x hx => k ⟨x, hx⟩))

theorem not_all_ex_not (dne : ∀ A : Prop, ¬¬A → A) : ¬(∀ x, p x) → ∃ x, ¬p x :=
  fun h =>
    dne (∃ x, ¬p x) (fun k =>
      h (fun x => dne (p x) (fun npx => k ⟨x, npx⟩)))

end

-- --- Ejercicio 17.8 ---

def choice_sub {α β : Type} {r : α → β → Prop} :
    ((x : α) → { y : β // r x y }) → { f : α → β // ∀ x, r x (f x) } :=
  fun g => ⟨fun x => (g x).val, fun x => (g x).property⟩

theorem ex_fun {α β : Type} {r : α → β → Prop} :
    (∃ f : α → β, ∀ x, r x (f x)) → ∀ x, ∃ y, r x y :=
  fun ⟨f, h⟩ x => ⟨f x, h x⟩

-- ERROR ESPERADO
-- def pickY {α β : Type} {r : α → β → Prop} (h : ∀ x, ∃ y, r x y) : α → β :=
--   fun x => match h x with | ⟨y, _⟩ => y
--
-- Pruebas.lean:2:11: error(nested.lean.propRecLargeElim): Tactic `cases` failed with a nested error:
-- Tactic `induction` failed: recursor `Exists.casesOn` can only eliminate into `Prop`
