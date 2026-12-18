-- Capítulo 22 — Inducción como recursión dependiente
-- Ejecutar con:  lake lean Cap22.lean   (desde la carpeta codigo/; muestra la salida
--                de #check, #print y #eval). `lake build` lo compila con los demás.
-- Requiere la toolchain leanprover/lean4:v4.36.0 (archivo lean-toolchain).
--
-- No importa ningún otro capítulo.
-- Los bloques que fallan a propósito van comentados, tras la marca
-- ERROR ESPERADO y el mensaje real del compilador.
-- Los estados de prueba que el texto muestra se obtienen con
-- revision/cap22-estados.lean.

-- --- 22.1 De la prueba recursiva al principio de inducción ---

theorem zero_add_rec : ∀ n : Nat, 0 + n = n
  | 0 => rfl
  | n + 1 => congrArg (· + 1) (zero_add_rec n)

def factorial : Nat → Nat
  | 0 => 1
  | n + 1 => (n + 1) * factorial n

def nat_iter {α : Type} (base : α) (step : Nat → α → α) : Nat → α
  | 0 => base
  | n + 1 => step n (nat_iter base step n)

def factorial' : Nat → Nat :=
  nat_iter 1 (fun n r => (n + 1) * r)

#eval factorial' 5    -- 120

theorem nat_ind (P : Nat → Prop) (base : P 0) (step : ∀ n, P n → P (n + 1)) :
    ∀ n, P n
  | 0 => base
  | n + 1 => step n (nat_ind P base step n)

theorem zero_add_ind : ∀ n : Nat, 0 + n = n :=
  nat_ind (fun n => 0 + n = n) rfl (fun _ ih => congrArg (· + 1) ih)

-- --- 22.2 El recursor ---

#check @Nat.rec
-- @Nat.rec : {motive : Nat → Sort u_1} → motive Nat.zero → ((n : Nat) → motive n → motive n.succ) → (t : Nat) → motive t

theorem zero_add_by_rec (n : Nat) : 0 + n = n :=
  Nat.rec (motive := fun n => 0 + n = n) rfl (fun _ ih => congrArg (· + 1) ih) n

def addRec (m n : Nat) : Nat :=
  Nat.rec (motive := fun _ => Nat) m (fun _ r => r + 1) n

#eval addRec 2 3    -- 5

example (m : Nat) : addRec m 0 = m := rfl
example (m n : Nat) : addRec m (n + 1) = addRec m n + 1 := rfl

#print Nat.rec
-- recursor Nat.rec.{u} {motive : Nat → Sort u} (zero : motive Nat.zero) (succ : (n : Nat) → motive n → motive n.succ)
--   (t : Nat) : motive t
-- number of parameters: 0
-- number of motives: 1 (position 1)
-- number of minor premises: 2 (positions 2–3)
-- number of indices: 0
-- major premise position: 4
-- rules:
--   Nat.rec zero succ Nat.zero
--     ==> zero
--   Nat.rec zero succ n.succ
--     ==> succ n (Nat.rec zero succ n)

#check @List.rec
-- @List.rec : {α : Type u_2} →
--   {motive : List α → Sort u_1} →
--     motive [] → ((head : α) → (tail : List α) → motive tail → motive (head :: tail)) → (t : List α) → motive t

#check @Bool.rec
-- @Bool.rec : {motive : Bool → Sort u_1} → motive false → motive true → (t : Bool) → motive t

#check @False.rec
-- False.rec : (motive : False → Sort u_1) → (t : False) → motive t

#check @Exists.rec
-- @Exists.rec : ∀ {α : Sort u_1} {p : α → Prop} {motive : Exists p → Prop},
--   (∀ (w : α) (h : p w), motive ⋯) → ∀ (t : Exists p), motive t

-- --- 22.3 La táctica `induction` ---

theorem zero_add (n : Nat) : 0 + n = n := by
  induction n with
  | zero => rfl
  | succ k ih =>
    rw [← Nat.add_assoc, ih]

#print zero_add
-- theorem zero_add : ∀ (n : Nat), 0 + n = n :=
-- fun n =>
--   Nat.recAux (Eq.refl (0 + 0))
--     (fun k ih =>
--       Eq.mpr (id (congrArg (fun _a => _a = k + 1) (Eq.symm (Nat.add_assoc 0 k 1))))
--         (Eq.mpr (id (congrArg (fun _a => _a + 1 = k + 1) ih)) (Eq.refl (k + 1))))
--     n

#check @Nat.recAux
-- @Nat.recAux : {motive : Nat → Sort u_1} → motive 0 → ((n : Nat) → motive n → motive (n + 1)) → (t : Nat) → motive t

-- ERROR ESPERADO
-- theorem zero_add_missing (n : Nat) : 0 + n = n := by
--   induction n with
--   | zero => rfl
--
-- Pruebas.lean:2:2: error: Alternative `succ` has not been provided

def sumOdds : Nat → Nat
  | 0 => 0
  | n + 1 => sumOdds n + (2 * n + 1)

#eval [sumOdds 1, sumOdds 2, sumOdds 3, sumOdds 4]    -- [1, 4, 9, 16]

theorem sumOdds_eq (n : Nat) : sumOdds n = n * n := by
  induction n with
  | zero => rfl
  | succ k ih =>
    rw [sumOdds, ih, Nat.add_mul, Nat.mul_add]
    omega

theorem sumOdds_eq' (n : Nat) : sumOdds n = n * n := by
  induction n with
  | zero => rfl
  | succ k ih =>
    rw [sumOdds, ih]
    grind

-- --- 22.4 Inducción sobre listas ---

namespace Lst

def append {α : Type} : List α → List α → List α
  | [], ys => ys
  | x :: xs, ys => x :: append xs ys

def length {α : Type} : List α → Nat
  | [] => 0
  | _ :: xs => length xs + 1

def map {α β : Type} (f : α → β) : List α → List β
  | [] => []
  | x :: xs => f x :: map f xs

theorem append_nil {α : Type} (xs : List α) : append xs [] = xs := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    rw [append, ih]

theorem append_assoc {α : Type} (xs ys zs : List α) :
    append (append xs ys) zs = append xs (append ys zs) := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    rw [append, append, append, ih]

theorem length_append {α : Type} (xs ys : List α) :
    length (append xs ys) = length xs + length ys := by
  induction xs with
  | nil => simp [append, length]
  | cons x xs ih =>
    simp [append, length, ih]
    omega

-- ERROR ESPERADO (inducción sobre la variable equivocada)
-- theorem length_append_wrong {α : Type} (xs ys : List α) :
--     length (append xs ys) = length xs + length ys := by
--   induction ys with
--   | nil => rfl
--   | cons y ys ih => sorry
--
-- Pruebas.lean:12:11: error: Tactic `rfl` failed: The left-hand side
--   length (append xs [])
-- is not definitionally equal to the right-hand side
--   length xs + length []
--
-- case nil
-- α : Type
-- xs : List α
-- ⊢ length (append xs []) = length xs + length []

theorem length_map {α β : Type} (f : α → β) (xs : List α) :
    length (map f xs) = length xs := by
  induction xs with
  | nil => rfl
  | cons x xs ih => simp [map, length, ih]

-- --- 22.5 Generalizar la hipótesis: `generalizing`; lemas auxiliares ---

def reverse {α : Type} : List α → List α
  | [] => []
  | x :: xs => append (reverse xs) [x]

def revAcc {α : Type} : List α → List α → List α
  | [], acc => acc
  | x :: xs, acc => revAcc xs (x :: acc)

#eval reverse [1, 2, 3]      -- [3, 2, 1]
#eval revAcc [1, 2, 3] []    -- [3, 2, 1]

theorem revAcc_eq {α : Type} (xs acc : List α) :
    revAcc xs acc = append (reverse xs) acc := by
  induction xs generalizing acc with
  | nil => rfl
  | cons x xs ih =>
    rw [revAcc, ih, reverse, append_assoc]
    rfl

theorem revAcc_eq' {α : Type} (xs : List α) :
    ∀ acc, revAcc xs acc = append (reverse xs) acc := by
  induction xs with
  | nil =>
    intro acc
    rfl
  | cons x xs ih =>
    intro acc
    rw [revAcc, ih, reverse, append_assoc]
    rfl

theorem revAcc_nil {α : Type} (xs : List α) : revAcc xs [] = reverse xs := by
  rw [revAcc_eq, append_nil]

end Lst

-- --- 22.6 Inducción sobre árboles ---

inductive Tree where
  | leaf
  | node (left : Tree) (value : Nat) (right : Tree)
deriving Repr

def Tree.size : Tree → Nat
  | .leaf => 0
  | .node left _ right => left.size + 1 + right.size

def Tree.mirror : Tree → Tree
  | .leaf => .leaf
  | .node left value right => .node right.mirror value left.mirror

#check @Tree.rec
-- @Tree.rec : {motive : Tree → Sort u_1} →
--   motive Tree.leaf →
--     ((left : Tree) → (value : Nat) → (right : Tree) → motive left → motive right → motive (left.node value right)) →
--       (t : Tree) → motive t

theorem Tree.mirror_mirror (t : Tree) : t.mirror.mirror = t := by
  induction t with
  | leaf => rfl
  | node left value right ihl ihr =>
    rw [mirror, mirror, ihl, ihr]

theorem Tree.size_mirror (t : Tree) : t.mirror.size = t.size := by
  induction t with
  | leaf => rfl
  | node left value right ihl ihr =>
    simp [mirror, size, ihl, ihr]
    omega

-- --- 22.7 Inducción siguiendo la forma de una función ---

def halve : Nat → Nat
  | 0 => 0
  | 1 => 0
  | n + 2 => halve n + 1

#eval [halve 6, halve 7]    -- [3, 3]

theorem halve_le (n : Nat) : 2 * halve n ≤ n := by
  fun_induction halve n with
  | case1 => omega
  | case2 => omega
  | case3 n ih => omega

#check @halve.induct
-- halve.induct : ∀ (motive : Nat → Prop),
--   motive 0 → motive 1 → (∀ (n : Nat), motive n → motive n.succ.succ) → ∀ (a : Nat), motive a

theorem halve_le' : ∀ n : Nat, 2 * halve n ≤ n
  | 0 => by simp [halve]
  | 1 => by simp [halve]
  | n + 2 => by
    have ih := halve_le' n
    simp [halve]
    omega

def merge : List Nat → List Nat → List Nat
  | [], ys => ys
  | xs, [] => xs
  | x :: xs, y :: ys =>
    if x ≤ y then x :: merge xs (y :: ys) else y :: merge (x :: xs) ys

#eval merge [1, 4, 6] [2, 3, 7]    -- [1, 2, 3, 4, 6, 7]

theorem merge_length (xs ys : List Nat) :
    (merge xs ys).length = xs.length + ys.length := by
  fun_induction merge xs ys with
  | case1 ys => simp
  | case2 xs h => simp
  | case3 x xs y ys h ih =>
    simp [ih]
    omega
  | case4 x xs y ys h ih =>
    simp [ih]
    omega

-- --- 22.8 Ejemplo mayor: `reverse (reverse xs) = xs` ---

namespace Lst

theorem reverse_append {α : Type} (xs ys : List α) :
    reverse (append xs ys) = append (reverse ys) (reverse xs) := by
  induction xs with
  | nil =>
    rw [append, reverse, append_nil]
  | cons x xs ih =>
    rw [append, reverse, ih, reverse, append_assoc]

theorem reverse_reverse {α : Type} (xs : List α) : reverse (reverse xs) = xs := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    rw [reverse, reverse_append, ih]
    rfl

end Lst

#print axioms zero_add
-- 'zero_add' does not depend on any axioms
#print axioms sumOdds_eq
-- 'sumOdds_eq' depends on axioms: [propext, Quot.sound]
#print axioms Lst.reverse_reverse
-- 'Lst.reverse_reverse' does not depend on any axioms
#print axioms Lst.length_append
-- 'Lst.length_append' depends on axioms: [propext, Quot.sound]
