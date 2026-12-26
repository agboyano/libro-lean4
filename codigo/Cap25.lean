-- Capítulo 25 — Lógica clásica en Lean
-- Comprobar con:  lake build   (desde la carpeta codigo/)
--            o:   lake lean Cap25.lean   (para ver la salida de #check y #print)
-- Requiere la toolchain leanprover/lean4:v4.36.0 (archivo lean-toolchain).
--
-- El archivo no importa nada. Todo está en `namespace Ch25` para no chocar con los
-- nombres de la biblioteca. Los bloques que fallan a propósito van comentados, tras
-- la marca ERROR ESPERADO y el mensaje real del compilador.

namespace Ch25

-- --- 25.1 Lo que no pudimos demostrar en el capítulo 14 ---

#check Classical.em
-- Classical.em (p : Prop) : p ∨ ¬p

theorem dne (p : Prop) : ¬¬p → p :=
  fun h => (Classical.em p).elim (fun hp => hp) (fun hnp => absurd hnp h)

#print axioms dne
-- 'Ch25.dne' depends on axioms: [propext, Classical.choice, Quot.sound]

-- --- 25.2 Axiomas en Lean: axiom, y los tres del núcleo ---

axiom myEm : ∀ p : Prop, p ∨ ¬p

theorem dne_of_myEm (p : Prop) : ¬¬p → p :=
  fun h => (myEm p).elim (fun hp => hp) (fun hnp => absurd hnp h)

#print axioms dne_of_myEm
-- 'Ch25.dne_of_myEm' depends on axioms: [myEm]

axiom bad : False

theorem one_eq_two : 1 = 2 := bad.elim

#print axioms one_eq_two
-- 'Ch25.one_eq_two' depends on axioms: [bad]

#print propext
-- axiom propext : ∀ {a b : Prop}, (a ↔ b) → a = b
#check @Quot.sound
-- @Quot.sound : ∀ {α : Sort u_1} {r : α → α → Prop} {a b : α}, r a b → Quot.mk r a = Quot.mk r b
#print Classical.choice
-- axiom Classical.choice.{u} : {α : Sort u} → Nonempty α → α

-- --- 25.3 propext y funext ---

theorem and_comm_eq (p q : Prop) : (p ∧ q) = (q ∧ p) :=
  propext ⟨fun ⟨hp, hq⟩ => ⟨hq, hp⟩, fun ⟨hq, hp⟩ => ⟨hp, hq⟩⟩

#print axioms and_comm_eq
-- 'Ch25.and_comm_eq' depends on axioms: [propext]

example (p q : Prop) (h : (q ∧ p) → False) : (p ∧ q) → False := by
  rw [and_comm_eq]
  exact h

#check @funext
-- @funext : ∀ {α : Sort u_1} {β : α → Sort u_2} {f g : (x : α) → β x}, (∀ (x : α), f x = g x) → f = g

example : (fun n : Nat => n + 0) = (fun n => n) := rfl

-- ERROR ESPERADO (las dos funciones no son definicionalmente iguales)
-- example : (fun n : Nat => 0 + n) = (fun n => n) := rfl
--
-- Pruebas.lean:1:51: error: Type mismatch
--   rfl
-- has type
--   ?m.11 = ?m.11
-- but is expected to have type
--   (fun n => 0 + n) = fun n => n

theorem zero_add_fun : (fun n : Nat => 0 + n) = (fun n => n) :=
  funext fun n => Nat.zero_add n

#print axioms zero_add_fun
-- 'Ch25.zero_add_fun' depends on axioms: [Quot.sound]
#print axioms funext
-- 'funext' depends on axioms: [Quot.sound]

#print Quot
-- Quotient primitive Quot.{u} : {α : Sort u} → (α → α → Prop) → Sort u
#check @Quot.mk
-- @Quot.mk : {α : Sort u_1} → (r : α → α → Prop) → α → Quot r
#check @Quot.lift
-- @Quot.lift : {α : Sort u_1} →
--   {r : α → α → Prop} → {β : Sort u_2} → (f : α → β) → (∀ (a b : α), r a b → f a = f b) → Quot r → β

-- --- 25.4 Classical.choice y el teorema de Diaconescu ---

#print Nonempty
-- inductive Nonempty.{u} : Sort u → Prop
-- number of parameters: 1
-- constructors:
-- Nonempty.intro : ∀ {α : Sort u} (val : α), Nonempty α

#check @Classical.choose
-- @Classical.choose : {α : Sort u_1} → {p : α → Prop} → (∃ x, p x) → α
#check @Classical.choose_spec
-- @Classical.choose_spec : ∀ {α : Sort u_1} {p : α → Prop} (h : ∃ x, p x), p (Classical.choose h)

theorem exists_root : ∃ n : Nat, n * n = 49 := ⟨7, rfl⟩

-- ERROR ESPERADO (la restricción de eliminación, sección 17.5)
-- def root : Nat :=
--   match exists_root with
--   | ⟨n, _⟩ => n
--
-- Pruebas.lean:4:2: error(nested.lean.propRecLargeElim): Tactic `cases` failed with a nested error:
-- Tactic `induction` failed: recursor `Exists.casesOn` can only eliminate into `Prop`

-- ERROR ESPERADO (falta `noncomputable`)
-- def root : Nat := Classical.choose exists_root
--
-- Pruebas.lean:3:4: error(lean.dependsOnNoncomputable): failed to compile definition, consider marking it as 'noncomputable' because it depends on 'Classical.choose', which is 'noncomputable'

noncomputable def root : Nat := Classical.choose exists_root

theorem root_spec : root * root = 49 := Classical.choose_spec exists_root

#print axioms root_spec
-- 'Ch25.root_spec' depends on axioms: [Classical.choice]

noncomputable def rootSub : { n : Nat // n * n = 49 } :=
  Classical.choice (match exists_root with
    | ⟨n, h⟩ => ⟨⟨n, h⟩⟩)

-- La prueba de Diaconescu, adaptada de la de la biblioteca (`Classical.em`).
-- El texto explica la idea; aquí está completa para quien quiera seguirla.
theorem em_diaconescu (p : Prop) : p ∨ ¬p :=
  let U (x : Prop) : Prop := x = True ∨ p
  let V (x : Prop) : Prop := x = False ∨ p
  have exU : ∃ x, U x := ⟨True, Or.inl rfl⟩
  have exV : ∃ x, V x := ⟨False, Or.inl rfl⟩
  let u : Prop := Classical.choose exU
  let v : Prop := Classical.choose exV
  have u_def : U u := Classical.choose_spec exU
  have v_def : V v := Classical.choose_spec exV
  have not_uv_or_p : u ≠ v ∨ p :=
    match u_def, v_def with
    | Or.inr h, _ => Or.inr h
    | _, Or.inr h => Or.inr h
    | Or.inl hut, Or.inl hvf =>
      have hne : u ≠ v := by simp [hvf, hut]
      Or.inl hne
  have p_implies_uv : p → u = v :=
    fun hp =>
    have hpred : U = V :=
      funext fun x =>
        have hl : (x = True ∨ p) → (x = False ∨ p) := fun _ => Or.inr hp
        have hr : (x = False ∨ p) → (x = True ∨ p) := fun _ => Or.inr hp
        show (x = True ∨ p) = (x = False ∨ p) from propext (Iff.intro hl hr)
    have h₀ : ∀ exU exV, @Classical.choose _ U exU = @Classical.choose _ V exV := by
      rw [hpred]; intros; rfl
    show u = v from h₀ _ _
  match not_uv_or_p with
  | Or.inl hne => Or.inr (fun hp => hne (p_implies_uv hp))
  | Or.inr h => Or.inl h

#print axioms em_diaconescu
-- 'Ch25.em_diaconescu' depends on axioms: [propext, Classical.choice, Quot.sound]
#print axioms Classical.em
-- 'Classical.em' depends on axioms: [propext, Classical.choice, Quot.sound]

-- --- 25.5 Demostrar por contradicción: Classical.byContradiction, by_cases ---

#check @Classical.byContradiction
-- @Classical.byContradiction : ∀ {p : Prop}, (¬p → False) → p

theorem contrapositive_conv (p q : Prop) : (¬q → ¬p) → (p → q) := by
  intro h hp
  apply Classical.byContradiction
  intro hnq
  exact h hnq hp

theorem peirce (p q : Prop) : ((p → q) → p) → p := by
  intro h
  by_cases hp : p
  · exact hp
  · exact h (fun hp' => absurd hp' hp)

theorem imp_or (p q : Prop) : (p → q) → ¬p ∨ q := by
  intro h
  by_cases hp : p
  · exact .inr (h hp)
  · exact .inl hp

theorem not_forall_exists {α : Type} (p : α → Prop) (h : ¬ ∀ x, p x) : ∃ x, ¬ p x := by
  apply Classical.byContradiction
  intro hne
  apply h
  intro x
  apply Classical.byContradiction
  intro hnp
  exact hne ⟨x, hnp⟩

#print axioms not_forall_exists
-- 'Ch25.not_forall_exists' depends on axioms: [propext, Classical.choice, Quot.sound]

-- --- 25.6 Decidable frente a Classical.em: computar o solo saber ---

theorem zero_or_not_dec (n : Nat) : n = 0 ∨ n ≠ 0 := Decidable.em (n = 0)

theorem zero_or_not_cl (n : Nat) : n = 0 ∨ n ≠ 0 := Classical.em (n = 0)

#print axioms zero_or_not_dec
-- 'Ch25.zero_or_not_dec' does not depend on any axioms
#print axioms zero_or_not_cl
-- 'Ch25.zero_or_not_cl' depends on axioms: [propext, Classical.choice, Quot.sound]

theorem dne_dec (p : Prop) [Decidable p] (h : ¬¬p) : p := by
  by_cases hp : p
  · exact hp
  · exact absurd hp h

theorem dne_cl (p : Prop) (h : ¬¬p) : p := by
  by_cases hp : p
  · exact hp
  · exact absurd hp h

#print axioms dne_dec
-- 'Ch25.dne_dec' does not depend on any axioms
#print axioms dne_cl
-- 'Ch25.dne_cl' depends on axioms: [propext, Classical.choice, Quot.sound]

-- ERROR ESPERADO (un `if` necesita decidir su condición)
-- def indicator (p : Prop) : Nat := if p then 1 else 0
--
-- Pruebas.lean:1:34: error(lean.synthInstanceFailed): failed to synthesize instance of type class
--   Decidable p
--
-- Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.

def indicatorDec (p : Prop) [Decidable p] : Nat := if p then 1 else 0

#eval indicatorDec (2 + 2 = 4)    -- 1

#check @Classical.propDecidable
-- Classical.propDecidable : (a : Prop) → Decidable a

-- --- 25.7 noncomputable ---

-- ERROR ESPERADO (no hay código para la instancia clásica)
-- open Classical in
-- def indicator (p : Prop) : Nat := if p then 1 else 0
--
-- Pruebas.lean:2:4: error(lean.dependsOnNoncomputable): failed to compile definition, consider marking it as 'noncomputable' because it depends on 'propDecidable', which is 'noncomputable'

open Classical in
noncomputable def indicator (p : Prop) : Nat := if p then 1 else 0

-- ERROR ESPERADO (no se puede evaluar)
-- #eval indicator (2 + 2 = 4)
--
-- Pruebas.lean:4:0: error(lean.dependsOnNoncomputable): failed to compile definition, consider marking it as 'noncomputable' because it depends on 'indicator', which is 'noncomputable'

theorem indicator_true : indicator True = 1 := by simp [indicator]

-- ERROR ESPERADO (tampoco calcula el kernel)
-- example : indicator True = 1 := by decide
--
-- Pruebas.lean:4:35: error: Tactic `decide` failed to reduce
--   @decide (indicator True = 1) (instDecidableEqNat (indicator True) 1)
-- to `true` or `false`.
--
-- After unfolding the instances `instDecidableEqNat`, `Classical.propDecidable`, and `Nat.decEq`, reduction got stuck at
--   (indicator True).beq 1

open Classical in
noncomputable def allZero (f : Nat → Nat) : Bool := if ∀ n, f n = 0 then true else false

theorem allZero_const : allZero (fun _ => 0) = true := by simp [allZero]

def half (n : Nat) (h : ¬¬(n % 2 = 0)) : { k : Nat // 2 * k = n } :=
  ⟨n / 2, by
    have h' : n % 2 = 0 := Classical.byContradiction h
    omega⟩

#eval (half 10 (by decide)).val    -- 5

#print axioms half
-- 'Ch25.half' depends on axioms: [propext, Classical.choice, Quot.sound]

-- --- 25.8 Auditar: #print axioms; sorryAx; lo que añaden las tácticas ---

theorem lt_succ_hand (a b : Nat) (h : a < b) : a + 1 ≤ b := h
theorem lt_succ_omega (a b : Nat) (h : a < b) : a + 1 ≤ b := by omega
theorem lt_succ_grind (a b : Nat) (h : a < b) : a + 1 ≤ b := by grind

#print axioms lt_succ_hand
-- 'Ch25.lt_succ_hand' does not depend on any axioms
#print axioms lt_succ_omega
-- 'Ch25.lt_succ_omega' depends on axioms: [propext, Quot.sound]
#print axioms lt_succ_grind
-- 'Ch25.lt_succ_grind' depends on axioms: [propext, Classical.choice, Quot.sound]

theorem dne_simp (p : Prop) : ¬¬p → p := by simp

#print axioms dne_simp
-- 'Ch25.dne_simp' depends on axioms: [propext, Classical.choice, Quot.sound]

theorem hole (p : Prop) : p ∨ ¬p := sorry

theorem uses_hole : True ∨ ¬True := hole True

#print axioms uses_hole
-- 'Ch25.uses_hole' depends on axioms: [sorryAx]

theorem pow_native : 2 ^ 10 = 1024 := by native_decide

#print axioms pow_native
-- 'Ch25.pow_native' depends on axioms: [pow_native._native.native_decide.ax_1_1]

end Ch25
