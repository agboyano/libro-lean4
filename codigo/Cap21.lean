-- Capítulo 21 — Automatización y procedimientos de decisión
-- Ejecutar con:  lake lean Cap21.lean   (desde la carpeta codigo/; muestra la salida
--                de #print, #check, #synth y #eval). `lake build` lo compila con los demás.
-- Requiere la toolchain leanprover/lean4:v4.36.0 (archivo lean-toolchain).
--
-- No importa ningún otro capítulo.
-- Los bloques que fallan a propósito van comentados, tras la marca
-- ERROR ESPERADO y el mensaje real del compilador.
-- Los estados de prueba que el texto muestra se obtienen con
-- revision/cap21-estados.lean.

-- --- Motivación ---

example : 2 < 3 := by decide

example (a b c : Nat) (h1 : a ≤ b) (h2 : b ≤ c) : a ≤ c + 1 := by omega

example (xs ys : List Nat) : (xs.reverse ++ ys.reverse).reverse = ys ++ xs := by simp

example (a b : Nat) : (a + b) * (a + b) = a * a + 2 * (a * b) + b * b := by grind

-- --- 21.1 `rfl`, la táctica ---

example : 2 + 2 = 4 := by rfl

example (n : Nat) : n + 0 = n := by rfl

example (a b : Nat) (h : a = b) : a + 0 = b := by
  rw [h]
  rfl

-- ERROR ESPERADO
-- example (n : Nat) : 0 + n = n := by rfl
--
-- Pruebas.lean:1:36: error: Tactic `rfl` failed: The left-hand side
--   0 + n
-- is not definitionally equal to the right-hand side
--   n
--
-- n : Nat
-- ⊢ 0 + n = n

example (A : Prop) : A ↔ A := by rfl

-- --- 21.2 `Decidable` ---

def pred? (n : Nat) : Option Nat :=
  if n = 0 then none else some (n - 1)

#check @ite
-- @ite : {α : Sort u_1} → (c : Prop) → [h : Decidable c] → α → α → α

#print Decidable
-- class Decidable (p : Prop) : Type
-- number of parameters: 1
-- fields:
--   Decidable.decide : Bool
--   Decidable.reflects_decide : (decide p).Reflects p
-- constructor:
--   Decidable.intro {p : Prop} (decide : Bool) (reflects_decide : decide.Reflects p) : Decidable p

#print Bool.Reflects
-- @[reducible] def Bool.Reflects : Bool → Prop → Prop :=
-- fun x x_1 =>
--   match x, x_1 with
--   | false, p => ¬p
--   | true, p => p

#check @isTrue     -- @isTrue : {p : Prop} → p → Decidable p
#check @isFalse    -- @isFalse : {p : Prop} → ¬p → Decidable p

#check @decide     -- decide : (p : Prop) → [self : Decidable p] → Bool

#eval decide (2 < 3)                    -- true
#eval decide (7 * 7 = 49 ∧ 2 = 3)       -- false

#synth Decidable (2 < 3)                -- Nat.decLt 2 3
#synth Decidable (2 = 3)                -- instDecidableEqNat 2 3
#synth Decidable (7 * 7 = 49 ∧ 2 = 3)   -- instDecidableAnd

#check Nat.decEq    -- Nat.decEq (n m : Nat) : Decidable (n = m)
#check Nat.decLt    -- Nat.decLt (n m : Nat) : Decidable (n < m)

#check @instDecidableAnd
-- @instDecidableAnd : {p q : Prop} → [dp : Decidable p] → [dq : Decidable q] → Decidable (p ∧ q)
#check @instDecidableNot
-- @instDecidableNot : {p : Prop} → [dp : Decidable p] → Decidable ¬p

#print instDecidableAnd
-- @[instance_reducible] def instDecidableAnd : {p q : Prop} →
--   [dp : Decidable p] → [dq : Decidable q] → Decidable (p ∧ q) :=
-- fun {p q} [Decidable p] [Decidable q] => { decide := decide p && decide q, reflects_decide := ⋯ }

-- Una instancia escrita a mano, con `isTrue` e `isFalse`.
def IsZero (n : Nat) : Prop := n = 0

instance (n : Nat) : Decidable (IsZero n) :=
  match n with
  | 0 => isTrue rfl
  | _ + 1 => isFalse (fun h => nomatch h)

#eval decide (IsZero 0)    -- true
#eval decide (IsZero 5)    -- false

#eval if IsZero 5 then "cero" else "no cero"    -- "no cero"

-- `decide`, la táctica

theorem two_lt_three : 2 < 3 := by decide

#print two_lt_three
-- theorem two_lt_three : 2 < 3 :=
-- of_decide_eq_true (id (Eq.refl true))

#check @of_decide_eq_true
-- @of_decide_eq_true : ∀ {p : Prop} [inst : Decidable p], decide p = true → p

example : 2 < 3 := of_decide_eq_true rfl

example : 7 * 7 = 49 ∧ 2 ≠ 3 := by decide

example : "abc" ≠ "abd" := by decide

example : [1, 2, 3].reverse = [3, 2, 1] := by decide

example : ¬ IsZero 5 := by decide

theorem small_squares : ∀ n, n < 20 → n * n < 400 := by decide

#synth Decidable (∀ n, n < 20 → n * n < 400)
-- Nat.decidableBallLT 20 fun n a => n * n < 400

-- ERROR ESPERADO
-- example : 2 + 2 = 5 := by decide
--
-- Pruebas.lean:1:26: error: Tactic `decide` proved that the proposition
--   2 + 2 = 5
-- is false

-- ERROR ESPERADO
-- example (n : Nat) : n + 0 = n := by decide
--
-- Pruebas.lean:1:36: error: Expected type must not contain free variables
--   n + 0 = n

-- ERROR ESPERADO
-- example : ∀ n : Nat, n + 0 = n := by decide
--
-- Pruebas.lean:1:37: error: failed to synthesize
--   Decidable (∀ (n : Nat), n + 0 = n)

def bits (n : Nat) : Nat :=
  if n = 0 then 0 else 1 + bits (n / 2)
termination_by n

-- ERROR ESPERADO
-- example : bits 5 = 3 := by decide
--
-- Pruebas.lean:5:27: error: Tactic `decide` failed to reduce
--   @decide (bits 5 = 3) (instDecidableEqNat (bits 5) 3)
-- to `true` or `false`.
--
-- After unfolding the instances `instDecidableEqNat` and `Nat.decEq`, reduction got stuck at
--   (bits 5).beq 3

-- `DecidableEq`; `deriving`

#print DecidableEq
-- @[reducible] def DecidableEq.{u} : Sort u → Sort (max 1 u) :=
-- fun α => (a b : α) → Decidable (a = b)

#synth DecidableEq Nat    -- instDecidableEqNat

inductive Color where
  | red | green | blue
  deriving DecidableEq, Repr

example : Color.red ≠ Color.blue := by decide

#eval if Color.red = Color.blue then "iguales" else "distintos"    -- "distintos"

-- La deuda de 11.4: inserción genérica con `≤`.
def insertLE {α : Type} [LE α] [DecidableLE α] (x : α) : List α → List α
  | [] => [x]
  | y :: ys => if x ≤ y then x :: y :: ys else y :: insertLE x ys

#eval insertLE 3 [1, 2, 4, 5]    -- [1, 2, 3, 4, 5]

#print DecidableLE
-- @[reducible] def DecidableLE.{u} : (α : Type u) → [LE α] → Type (max 0 u) :=
-- fun α [LE α] => DecidableRel LE.le

-- `if h : c then … else …`

#check @dite
-- @dite : {α : Sort u_1} → (c : Prop) → [h : Decidable c] → (c → α) → (¬c → α) → α

theorem em_dec (p : Prop) [Decidable p] : p ∨ ¬p :=
  if h : p then Or.inl h else Or.inr h

#print axioms em_dec
-- 'em_dec' does not depend on any axioms

example (n : Nat) : n = 0 ∨ n ≠ 0 := em_dec (n = 0)

#check @Decidable.em
-- Decidable.em : ∀ (p : Prop) [Decidable p], p ∨ ¬p
#check @Decidable.byContradiction
-- @Decidable.byContradiction : ∀ {p : Prop} [dec : Decidable p], (¬p → False) → p

-- ERROR ESPERADO
-- example (p : Prop) : p ∨ ¬p := em_dec p
--
-- Pruebas.lean:4:31: error(lean.synthInstanceFailed): failed to synthesize instance of type class
--   Decidable p

-- --- 21.3 `Bool` y `Prop` ---

def isSmall (n : Nat) : Bool := n < 10

#print isSmall
-- def isSmall : Nat → Bool :=
-- fun n => decide (n < 10)

#check (true : Prop)    -- true = true : Prop

example (n : Nat) (h : isSmall n) : isSmall n = true := h

#check @decide_eq_true_iff
-- @decide_eq_true_iff : ∀ {p : Prop} [inst : Decidable p], decide p = true ↔ p

#check @instBEqOfDecidableEq
-- @instBEqOfDecidableEq : {α : Type u_1} → [DecidableEq α] → BEq α

#eval Color.red == Color.blue    -- false

#check @eq_of_beq
-- @eq_of_beq : ∀ {α : Type u_1} {inst : BEq α} [self : LawfulBEq α] {a b : α}, (a == b) = true → a = b
#check @beq_iff_eq
-- @beq_iff_eq : ∀ {α : Type u_1} [inst : BEq α] [LawfulBEq α] {a b : α}, (a == b) = true ↔ a = b
example (a b : Nat) (h : (a == b) = true) : a = b := eq_of_beq h

structure Coupon where
  code : String

instance : BEq Coupon := ⟨fun _ _ => true⟩

-- ERROR ESPERADO
-- #synth LawfulBEq Coupon
--
-- Pruebas.lean:6:0: error: failed to synthesize
--   LawfulBEq Coupon

example (b : Bool) : (b || !b) = true := by
  cases b <;> rfl

example : ∀ b : Bool, (b || !b) = true := by decide

-- --- 21.4 `simp` ---

example (xs : List Nat) : (xs ++ []).length + 0 = xs.length := by
  simp

example (xs ys : List Nat) : (xs.reverse ++ ys.reverse).reverse = ys ++ xs := by
  simp

example (xs : List Nat) : (xs ++ []).length + 0 = xs.length := by
  simp?
-- Try this:
--   [apply] simp only [List.append_nil, Nat.add_zero]

example (xs : List Nat) : (xs ++ []).length + 0 = xs.length := by
  simp only [List.append_nil, Nat.add_zero]

theorem simp_term (xs : List Nat) : (xs ++ []).length + 0 = xs.length := by
  simp

#print simp_term
-- theorem simp_term : ∀ (xs : List Nat), (xs ++ []).length + 0 = xs.length :=
-- fun xs =>
--   of_eq_true
--     (Eq.trans
--       (congrFun' (congrArg Eq (congrFun' (congrArg HAdd.hAdd (congrArg List.length (List.append_nil xs))) 0)) xs.length)
--       (eq_self xs.length))

-- Hipótesis y definiciones como lemas adicionales
def double (n : Nat) : Nat := n + n

-- ERROR ESPERADO
-- example (n : Nat) : double n = 2 * n := by
--   simp
--
-- Pruebas.lean:4:2: error: `simp` made no progress

example (n : Nat) : double n = 2 * n := by
  simp [double, Nat.two_mul]

example (a b : Nat) (h : a = b) (h2 : b + 0 = 5) : a = 5 := by
  simp [h]
  exact h2

-- `simp at`
example (n : Nat) (h : n + 0 = 3) : n = 3 := by
  simp at h
  exact h

example (a b : Nat) (h : (a == b) = true) : a = b := by
  simp at h
  exact h

-- `@[simp]`
@[simp] theorem double_eq (n : Nat) : double n = 2 * n := by
  simp [double, Nat.two_mul]

example (n : Nat) : double (n + 0) = 2 * n := by
  simp

-- Lo que `simp` no hace
-- ERROR ESPERADO
-- example (xs ys : List Nat) : (xs ++ ys).reverse.length = xs.length + ys.length := by
--   simp
--
-- Pruebas.lean:1:82: error: unsolved goals
-- xs ys : List Nat
-- ⊢ ys.length + xs.length = xs.length + ys.length

example (xs ys : List Nat) : (xs ++ ys).reverse.length = xs.length + ys.length := by
  simp
  rw [Nat.add_comm]

example (xs ys : List Nat) : (xs ++ ys).reverse.length = xs.length + ys.length := by
  simp [Nat.add_comm]

-- ERROR ESPERADO
-- example (a b c : Nat) : a + b + c = a + c + b := by
--   simp
--
-- Pruebas.lean:2:2: error: `simp` made no progress

-- `simp` con proposiciones
example (p q : Prop) (hp : p) (hq : q) : p ∧ (q ∨ False) := by
  simp [hp, hq]

-- --- 21.5 `omega` ---

example (a b c : Nat) : a + b + c = a + c + b := by omega

example (a b : Nat) (h : a ≤ b) : a + a ≤ b + b := by omega

example (a b c : Nat) (h1 : a < b) (h2 : b = c) : a ≤ c + 1 := by omega

example (n : Nat) (h : 0 < n) : n ≠ 0 := by omega

example (a b : Nat) (h1 : a ≤ b) (h2 : b ≤ a) : a = b := by omega

example (a b : Nat) : 2 * (a + b) = 2 * a + 2 * b := by omega

example (x y : Int) (h : 2 * x + 1 = 2 * y) : False := by omega

example (n : Nat) (h : n % 2 = 1) : (n + 1) % 2 = 0 := by omega

example (a b : Nat) (h : b ≤ a) : a - b + b = a := by omega

-- ERROR ESPERADO
-- example (a b : Nat) : a - b + b = a := by
--   omega
--
-- Pruebas.lean:2:2: error: omega could not prove the goal:
-- a possible counterexample may satisfy the constraints
--   d ≥ 0
--   c ≥ 0
--   c - d ≥ 1
-- where
--  c := ↑b
--  d := ↑a

#eval (2 - 5 + 5 : Nat)    -- 5

-- ERROR ESPERADO
-- example (a b : Nat) : a * b = b * a := by
--   omega
--
-- Pruebas.lean:2:2: error: omega could not prove the goal:
-- a possible counterexample may satisfy the constraints
--   d ≥ 0
--   c ≥ 0
--   c - d ≥ 1
-- where
--  c := ↑b * ↑a
--  d := ↑a * ↑b

-- ERROR ESPERADO
-- example (xs ys : List Nat) : (xs ++ ys).length = ys.length + xs.length := by
--   omega
--
-- Pruebas.lean:2:2: error: omega could not prove the goal:
-- a possible counterexample may satisfy the constraints
--   c ≥ 0
--   b ≥ 0
--   a ≥ 0
--   a + b - c ≥ 1
-- where
--  a := ↑ys.length
--  b := ↑xs.length
--  c := ↑(xs ++ ys).length

example (xs ys : List Nat) : (xs ++ ys).length = ys.length + xs.length := by
  rw [List.length_append]
  omega

example (xs ys : List Nat) : (xs ++ ys).reverse.length = xs.length + ys.length := by
  simp
  omega

-- --- 21.6 `grind` ---

example (f : Nat → Nat) (a b : Nat) (h1 : a = b) (h2 : f b = 0) : f a = 0 := by
  grind

example (f : Nat → Nat) (a b c : Nat) (h1 : f a = b) (h2 : f b = c) (h3 : a = b) :
    c = b := by
  grind

example (p q r : Prop) : (p ∨ q) ∧ (p → r) ∧ (q → r) → r := by
  grind

example (a b : Nat) : a * b = b * a := by
  grind

theorem square_add (a b : Nat) :
    (a + b) * (a + b) = a * a + 2 * (a * b) + b * b := by
  grind

example (xs ys : List Nat) : (xs ++ ys).reverse.length = xs.length + ys.length := by
  grind

example (f : Nat → Nat) (hf : ∀ x, f x = x + 1) : f (f 0) = 2 := by
  grind

-- ERROR ESPERADO
-- example (a b : Nat) (h : a * a = b) : b = a * a + 1 := by
--   grind
--
-- Pruebas.lean:2:2: error: `grind` failed
-- case grind
-- a b : Nat
-- h : a * a = b
-- h_1 : ¬b = a * a + 1
-- ⊢ False
-- [grind] Goal diagnostics
--   [facts] Asserted facts
--     [prop] a * a = b
--     [prop] ¬b = a * a + 1
--   [eqc] False propositions
--     [prop] b = a * a + 1
--   [eqc] Equivalence classes
--     [eqc] {b, a * a}

-- --- 21.7 Qué hay dentro: `#print axioms` ---

#print axioms two_lt_three
-- 'two_lt_three' does not depend on any axioms
#print axioms small_squares
-- 'small_squares' does not depend on any axioms
#print axioms simp_term
-- 'simp_term' depends on axioms: [propext]

theorem omega_ex (a b c : Nat) (h1 : a ≤ b) (h2 : b ≤ c) : a ≤ c + 1 := by omega

#print axioms omega_ex
-- 'omega_ex' depends on axioms: [propext, Quot.sound]

#print axioms square_add
-- 'square_add' depends on axioms: [propext, Classical.choice, Quot.sound]

theorem grind_ex (f : Nat → Nat) (a b : Nat) (h1 : a = b) (h2 : f b = 0) : f a = 0 := by
  grind

#print axioms grind_ex
-- 'grind_ex' depends on axioms: [propext, Classical.choice, Quot.sound]

theorem by_hand (f : Nat → Nat) (a b : Nat) (h1 : a = b) (h2 : f b = 0) : f a = 0 := by
  rw [h1]
  exact h2

#print axioms by_hand
-- 'by_hand' does not depend on any axioms

-- Un enunciado clásico, cerrado por la automatización
theorem dne_simp (p : Prop) : ¬¬p → p := by simp

#print axioms dne_simp
-- 'dne_simp' depends on axioms: [propext, Classical.choice, Quot.sound]

theorem em_grind (p : Prop) : p ∨ ¬p := by grind

#print axioms em_grind
-- 'em_grind' depends on axioms: [propext, Classical.choice, Quot.sound]

-- ERROR ESPERADO
-- example (p : Prop) : p ∨ ¬p := by
--   decide
--
-- Pruebas.lean:2:2: error: Expected type must not contain free variables
--   p ∨ ¬p

-- --- 21.8 Deudas saldadas: `a[i]` y `decreasing_by` ---

def scores : Array Nat := #[7, 9, 4]

#eval scores[1]    -- 9

-- ERROR ESPERADO
-- def nth (a : Array Nat) (i : Nat) : Nat :=
--   a[i]
--
-- Pruebas.lean:2:2: error: failed to prove index is valid, possible solutions:
--   - Use `have`-expressions to prove the index is valid
--   - Use `a[i]!` notation instead, runtime check is performed, and 'Panic' error message is produced if index is not valid
--   - Use `a[i]?` notation instead, result is an `Option` type
--   - Use `a[i]'h` notation instead, where `h` is a proof that index is valid
-- a : Array Nat
-- i : Nat
-- ⊢ i < a.size

def nth (a : Array Nat) (i : Nat) (h : i < a.size) : Nat :=
  a[i]

#eval nth scores 1 (by decide)    -- 9

def nthOr (a : Array Nat) (i : Nat) (fallback : Nat) : Nat :=
  if h : i < a.size then a[i] else fallback

#eval nthOr scores 1 0    -- 9
#eval nthOr scores 7 0    -- 0

def last (a : Array Nat) (h : 0 < a.size) : Nat :=
  a[a.size - 1]

def sumFrom (a : Array Nat) (i : Nat) : Nat :=
  if h : i < a.size then a[i] + sumFrom a (i + 1) else 0
termination_by a.size - i

#eval sumFrom scores 0    -- 20

-- `decreasing_by`

-- ERROR ESPERADO
-- def gcdMod (a b : Nat) : Nat :=
--   if b = 0 then a else gcdMod b (a % b)
-- termination_by b
--
-- Pruebas.lean:2:23: error: failed to prove termination, possible solutions:
--   - Use `have`-expressions to prove the remaining goals
--   - Use `termination_by` to specify a different well-founded relation
--   - Use `decreasing_by` to specify your own tactic for discharging this kind of goal
-- a b : Nat
-- h✝ : ¬b = 0
-- ⊢ a % b < b

#check @Nat.mod_lt
-- Nat.mod_lt : ∀ (x : Nat) {y : Nat}, 0 < y → x % y < y

def gcdMod (a b : Nat) : Nat :=
  if b = 0 then a else gcdMod b (a % b)
termination_by b
decreasing_by
  apply Nat.mod_lt
  omega

#eval gcdMod 12 18    -- 6

-- ERROR ESPERADO
-- def gcdBeq (a b : Nat) : Nat :=
--   if b == 0 then a else gcdBeq b (a % b)
-- termination_by b
--
-- Pruebas.lean:2:24: error: failed to prove termination, possible solutions:
--   - Use `have`-expressions to prove the remaining goals
--   - Use `termination_by` to specify a different well-founded relation
--   - Use `decreasing_by` to specify your own tactic for discharging this kind of goal
-- a b : Nat
-- h✝ : ¬(b == 0) = true
-- ⊢ a % b < b

-- `bits 5 = 3`, por fin
example : bits 5 = 3 := by
  simp [bits]
