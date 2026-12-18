-- Capítulo 25 — Soluciones de los ejercicios
-- Ejecutar con:  lake lean Cap25_Soluciones.lean   (desde la carpeta codigo/)
-- Requiere la toolchain leanprover/lean4:v4.36.0. No importa nada.

namespace Ch25

-- --- Ejercicio 25.1 ---

theorem not_and_or (p q : Prop) : ¬(p ∧ q) → ¬p ∨ ¬q := by
  intro h
  by_cases hp : p
  · exact .inr (fun hq => h ⟨hp, hq⟩)
  · exact .inl hp

theorem or_of_imp (p q : Prop) : (p → q) → ¬p ∨ q :=
  fun h => (Classical.em p).elim (fun hp => .inr (h hp)) (fun hnp => .inl hnp)

#print axioms not_and_or
-- 'Ch25.not_and_or' depends on axioms: [propext, Classical.choice, Quot.sound]

-- --- Ejercicio 25.2 ---

theorem triple_neg (p : Prop) : ¬¬¬p → ¬p :=
  fun h hp => h (fun hnp => hnp hp)

theorem contra (p q : Prop) : (p → q) → (¬q → ¬p) :=
  fun h hnq hp => hnq (h hp)

theorem not_not_em (p : Prop) : ¬¬(p ∨ ¬p) :=
  fun h => h (.inr (fun hp => h (.inl hp)))

theorem contra_conv (p q : Prop) : (¬q → ¬p) → (p → q) := by
  intro h hp
  apply Classical.byContradiction
  intro hnq
  exact h hnq hp

#print axioms triple_neg
-- 'Ch25.triple_neg' does not depend on any axioms
#print axioms contra
-- 'Ch25.contra' does not depend on any axioms
#print axioms contra_conv
-- 'Ch25.contra_conv' depends on axioms: [propext, Classical.choice, Quot.sound]
#print axioms not_not_em
-- 'Ch25.not_not_em' does not depend on any axioms

-- --- Ejercicio 25.3 ---

theorem and_true_fun : (fun (p : Prop) => p ∧ True) = (fun p => p) :=
  funext fun _ => propext ⟨fun h => h.1, fun h => ⟨h, trivial⟩⟩

#print axioms and_true_fun
-- 'Ch25.and_true_fun' depends on axioms: [propext, Quot.sound]

theorem double_fun : (fun n : Nat => n + n) = (fun n => 2 * n) :=
  funext fun n => by omega

#print axioms double_fun
-- 'Ch25.double_fun' depends on axioms: [propext, Quot.sound]

theorem double_fun' : (fun n : Nat => n + n) = (fun n => 2 * n) :=
  funext fun n => (Nat.two_mul n).symm

#print axioms double_fun'
-- 'Ch25.double_fun'' depends on axioms: [Quot.sound]

-- --- Ejercicio 25.4 ---

theorem not_and_or_dec (p q : Prop) [Decidable p] : ¬(p ∧ q) → ¬p ∨ ¬q := by
  intro h
  by_cases hp : p
  · exact .inr (fun hq => h ⟨hp, hq⟩)
  · exact .inl hp

#print axioms not_and_or_dec
-- 'Ch25.not_and_or_dec' does not depend on any axioms

example (a b : Nat) : ¬(a = 0 ∧ b = 0) → a ≠ 0 ∨ b ≠ 0 := not_and_or_dec _ _

-- --- Ejercicio 25.5 ---

theorem drinker {α : Type} [Inhabited α] (p : α → Prop) : ∃ x, p x → ∀ y, p y := by
  by_cases h : ∀ y, p y
  · exact ⟨default, fun _ => h⟩
  · obtain ⟨x, hx⟩ := Classical.not_forall.mp h
    exact ⟨x, fun hpx => absurd hpx hx⟩

#print axioms drinker
-- 'Ch25.drinker' depends on axioms: [propext, Classical.choice, Quot.sound]

-- --- Ejercicio 25.6 ---

theorem exists_big : ∃ n : Nat, 1000 < n := ⟨1001, by decide⟩

noncomputable def big : Nat := Classical.choose exists_big

theorem big_spec : 1000 < big := Classical.choose_spec exists_big

theorem big_pos : 0 < big := by
  have h := big_spec
  omega

-- ERROR ESPERADO (no se puede evaluar)
-- #eval big
--
-- Pruebas.lean:5:0: error(lean.dependsOnNoncomputable): failed to compile definition, consider marking it as 'noncomputable' because it depends on 'big', which is 'noncomputable'

def bigComputable : { n : Nat // 1000 < n } := ⟨1001, by decide⟩

#eval bigComputable.val    -- 1001

-- --- Ejercicio 25.7 ---

theorem t_simp (xs : List Nat) : (xs ++ []).length = xs.length := by simp
theorem t_omega (a b : Nat) (h : a ≤ b) : a < b + 1 := by omega
theorem t_grind (a b : Nat) (h : a ≤ b) : a < b + 1 := by grind
theorem t_decide : 17 * 3 = 51 := by decide

#print axioms t_simp
-- 'Ch25.t_simp' depends on axioms: [propext]
#print axioms t_omega
-- 'Ch25.t_omega' depends on axioms: [propext, Quot.sound]
#print axioms t_grind
-- 'Ch25.t_grind' depends on axioms: [propext, Classical.choice, Quot.sound]
#print axioms t_decide
-- 'Ch25.t_decide' does not depend on any axioms

theorem t_hand (a b : Nat) (h : a ≤ b) : a < b + 1 := Nat.lt_succ_of_le h

#print axioms t_hand
-- 'Ch25.t_hand' does not depend on any axioms

-- --- Ejercicio 25.8 ---

-- ERROR ESPERADO (la restricción de eliminación)
-- def decideAll (p : Prop) : Decidable p :=
--   match Classical.em p with
--   | .inl hp => isTrue hp
--   | .inr hnp => isFalse hnp
--
-- Pruebas.lean:2:2: error(nested.lean.propRecLargeElim): Tactic `cases` failed with a nested error:
-- Tactic `induction` failed: recursor `Or.casesOn` can only eliminate into `Prop`

noncomputable def decideAll (p : Prop) : Decidable p :=
  Classical.choice
    ((Classical.em p).elim (fun hp => ⟨isTrue hp⟩) (fun hnp => ⟨isFalse hnp⟩))

#print axioms decideAll
-- 'Ch25.decideAll' depends on axioms: [propext, Classical.choice, Quot.sound]

end Ch25
