-- Capítulo 4 — La correspondencia
-- Único fragmento de Lean de la Parte I (caja «Vista previa», sección 4.8).
-- Comprobar con:  lake build   (desde la carpeta codigo/)

theorem swap (A B : Prop) : A ∧ B → B ∧ A :=
  fun p => ⟨p.2, p.1⟩
