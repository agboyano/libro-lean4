-- Capítulo 17 — Ejercicios
-- Sustituye cada `sorry` por un término (sin tácticas). Mientras queden, Lean avisa con
--   warning: declaration uses `sorry`
-- al ejecutar  lake lean Cap17_Ejercicios.lean  (desde la carpeta codigo/).
-- En los ejercicios 17.1 y 17.6, escribe tu predicción en un comentario ANTES de ejecutar.
-- Los bloques comentados tras la marca ERROR ESPERADO son los que Lean rechaza:
-- descoméntalos uno a uno para leer el mensaje y vuelve a comentarlos.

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

-- --- Ejercicio 17.1 (★) ---

#check (n : Nat) × Vec Bool n
#check { n : Nat // n = 0 }
#check ∃ n : Nat, n = 0
#check (α : Type) × (α → α)
#check ∃ α : Type, ∀ x : α, x = x
#check { xs : List Nat // xs.length = 2 }
#check Nonempty (Nat → Nat)
#check (_ : Bool) × Fin 2

-- --- Ejercicio 17.2 (★) ---

def Vec.ofList {α : Type} : List α → (n : Nat) × Vec α n :=
  sorry

def packedToList {α : Type} (s : (n : Nat) × Vec α n) : List α :=
  sorry

-- #eval (Vec.ofList ['x', 'y', 'z']).1                -- 3
-- #eval packedToList (Vec.ofList ['x', 'y', 'z'])     -- ['x', 'y', 'z']

def toProd {α β : Type} : (_ : α) × β → α × β :=
  fun ⟨a, b⟩ => (a, b)

def ofProd {α β : Type} : α × β → (_ : α) × β :=
  fun p => ⟨p.1, p.2⟩

example {α β : Type} : ∀ p : α × β, toProd (ofProd p) = p :=
  sorry

example {α β : Type} : ∀ s : (_ : α) × β, ofProd (toProd s) = s :=
  sorry

-- --- Ejercicio 17.3 (★) ---

example : ∃ n : Nat, n + n = 10 := sorry

example : ∃ n : Nat, 2 * n = n + 3 := sorry

example : ∃ xs : List Nat, xs.reverse = [1, 2, 3] := sorry

example : ∃ x y : Nat, x * y = 12 ∧ x + y = 7 := sorry

example : ∃ f : Nat → Nat, f 0 = 1 ∧ f 1 = 0 := sorry

example : ∀ n : Nat, ∃ m : Nat, m = n + n := sorry

theorem twice_ex : ∀ n : Nat, ∃ m : Nat, Twice n m :=
  sorry

-- --- Ejercicio 17.4 (★★) ---

def first {α : Type} : { xs : List α // 0 < xs.length } → α :=
  sorry

-- #eval first ⟨[7, 8, 9], Nat.zero_lt_succ 2⟩    -- 7

def lastIndex (n : Nat) : Fin (n + 1) :=
  sorry

def toSub {n : Nat} (i : Fin n) : { k : Nat // k < n } :=
  sorry

def ofSub {n : Nat} (s : { k : Nat // k < n }) : Fin n :=
  sorry

def Vec.head {α : Type} {n : Nat} (v : Vec α (n + 1)) : α :=
  sorry

def Vec.last {α : Type} {n : Nat} (v : Vec α (n + 1)) : α :=
  sorry

def abc : Vec Char 3 := .cons 'a' (.cons 'b' (.cons 'c' .nil))

-- #eval abc.head    -- 'a'
-- #eval abc.last    -- 'c'

end Dep

-- --- Ejercicio 17.5 (★★) ---

section
variable {α : Type} {p q : α → Prop} {A B : Prop}

theorem ex_imp : (∀ x, p x → q x) → (∃ x, p x) → ∃ x, q x :=
  sorry

theorem ex_or : (∃ x, p x ∨ q x) ↔ (∃ x, p x) ∨ (∃ x, q x) :=
  sorry

theorem ex_curry : ((∃ x, p x) → B) ↔ (∀ x, p x → B) :=
  sorry

theorem ex_const : (∃ _ : A, B) ↔ A ∧ B :=
  sorry

theorem nonempty_iff : Nonempty α ↔ ∃ _ : α, True :=
  sorry

end

-- --- Ejercicio 17.6 (★★) ---

def e1 (_ : ∃ n : Nat, n = 0) : Nat := 0

theorem e2 (h : ∃ n : Nat, n + 1 = 3) : ∃ m : Nat, m + 1 = 3 ∨ m = 0 :=
  match h with
  | ⟨w, hw⟩ => ⟨w, Or.inl hw⟩

def e4 (A : Prop) (h : A ↔ A) : Nat :=
  match h with
  | ⟨_, _⟩ => 0

def e5 (s : { n : Nat // n = 0 }) : Nat := s.val

-- ERROR ESPERADO (una de las cinco definiciones; el mensaje lo lees tú)
-- def e3 (h : Nonempty Bool) : Bool :=
--   match h with
--   | ⟨b⟩ => b

inductive Two (A : Prop) : Prop where
  | left (a : A) : Two A
  | right (a : A) : Two A

inductive Both (A B : Prop) : Prop where
  | mk (a : A) (b : B) : Both A B

inductive Tagged (A : Prop) : Prop where
  | mk (tag : Bool) (a : A) : Tagged A

-- Escribe aquí tus intentos: fromTwo, fromBoth, fromTagged.

-- --- Ejercicio 17.7 (★★, el último ★★★) ---

section
variable {α : Type} {p : α → Prop}

theorem not_all_not : (∃ x, p x) → ¬∀ x, ¬p x :=
  sorry

theorem all_to_ex (a : α) : (∀ x, p x) → ∃ x, p x :=
  sorry

theorem not_not_ex : ¬¬(∃ x, p x) ↔ ¬∀ x, ¬p x :=
  sorry

theorem not_all_ex_not (dne : ∀ A : Prop, ¬¬A → A) : ¬(∀ x, p x) → ∃ x, ¬p x :=
  sorry

end

-- --- Ejercicio 17.8 (★★★) ---

def choice_sub {α β : Type} {r : α → β → Prop} :
    ((x : α) → { y : β // r x y }) → { f : α → β // ∀ x, r x (f x) } :=
  sorry

theorem ex_fun {α β : Type} {r : α → β → Prop} :
    (∃ f : α → β, ∀ x, r x (f x)) → ∀ x, ∃ y, r x y :=
  sorry

-- ERROR ESPERADO (apartado 3)
-- def pickY {α β : Type} {r : α → β → Prop} (h : ∀ x, ∃ y, r x y) : α → β :=
--   fun x => match h x with | ⟨y, _⟩ => y
