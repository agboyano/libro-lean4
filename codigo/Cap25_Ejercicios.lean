-- Capítulo 25 — Ejercicios
-- Sustituye cada `sorry` por una prueba o una definición. Mientras queden, Lean avisa con
--   warning: declaration uses `sorry`
-- al ejecutar  lake -q lean Cap25_Ejercicios.lean  (desde la carpeta codigo/).
-- El archivo no importa nada: los ejercicios solo usan la biblioteca de Lean.

namespace Ch25

-- --- Ejercicio 25.1 (★) ---

theorem not_and_or (p q : Prop) : ¬(p ∧ q) → ¬p ∨ ¬q := sorry

theorem or_of_imp (p q : Prop) : (p → q) → ¬p ∨ q := sorry

-- --- Ejercicio 25.2 (★★) ---

theorem triple_neg (p : Prop) : ¬¬¬p → ¬p := sorry

theorem contra (p q : Prop) : (p → q) → (¬q → ¬p) := sorry

theorem contra_conv (p q : Prop) : (¬q → ¬p) → (p → q) := sorry

theorem not_not_em (p : Prop) : ¬¬(p ∨ ¬p) := sorry

-- #print axioms triple_neg
-- #print axioms contra
-- #print axioms contra_conv
-- #print axioms not_not_em

-- --- Ejercicio 25.3 (★★) ---

theorem and_true_fun : (fun (p : Prop) => p ∧ True) = (fun p => p) := sorry

theorem double_fun : (fun n : Nat => n + n) = (fun n => 2 * n) := sorry

-- --- Ejercicio 25.4 (★★) ---

theorem not_and_or_dec (p q : Prop) [Decidable p] : ¬(p ∧ q) → ¬p ∨ ¬q := sorry

example (a b : Nat) : ¬(a = 0 ∧ b = 0) → a ≠ 0 ∨ b ≠ 0 := sorry

-- --- Ejercicio 25.5 (★★★) ---

theorem drinker {α : Type} [Inhabited α] (p : α → Prop) : ∃ x, p x → ∀ y, p y := sorry

-- --- Ejercicio 25.6 (★★) ---

theorem exists_big : ∃ n : Nat, 1000 < n := ⟨1001, by decide⟩

-- noncomputable def big : Nat := …
-- theorem big_spec : 1000 < big := …
-- theorem big_pos : 0 < big := …
-- def bigComputable : { n : Nat // 1000 < n } := …

-- --- Ejercicio 25.7 (★★) ---

theorem t_simp (xs : List Nat) : (xs ++ []).length = xs.length := by simp
theorem t_omega (a b : Nat) (h : a ≤ b) : a < b + 1 := by omega
theorem t_grind (a b : Nat) (h : a ≤ b) : a < b + 1 := by grind
theorem t_decide : 17 * 3 = 51 := by decide

-- #print axioms t_simp
-- #print axioms t_omega
-- #print axioms t_grind
-- #print axioms t_decide

theorem t_hand (a b : Nat) (h : a ≤ b) : a < b + 1 := sorry

-- --- Ejercicio 25.8 (★★★) ---

noncomputable def decideAll (p : Prop) : Decidable p := sorry

end Ch25
