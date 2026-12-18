-- Capítulo 25, soluciones: bloques que fallan a propósito.
--   cd codigo && lake env lean ../revision/cap25-estados-soluciones.lean

namespace S6
theorem exists_big : ∃ n : Nat, 1000 < n := ⟨1001, by decide⟩

noncomputable def big : Nat := Classical.choose exists_big

#eval big
end S6

namespace S8
def decideAll (p : Prop) : Decidable p :=
  match Classical.em p with
  | .inl hp => isTrue hp
  | .inr hnp => isFalse hnp
end S8
