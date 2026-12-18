-- Apéndice B — Tabla de Curry-Howard (columna de Lean)
-- Comprobar con:  lake build   o   lake lean ApendiceB.lean   (desde codigo/)
-- Requiere la toolchain leanprover/lean4:v4.36.0. No importa nada.

namespace ApB

variable {A B C : Prop}

-- --- B.2 Las conectivas ---

-- 1. Implicación: función
example : A → A := fun a => a
-- 2. Modus ponens: aplicación
example (f : A → B) (a : A) : B := f a
-- 3. Conjunción: par
example (a : A) (b : B) : A ∧ B := ⟨a, b⟩
example (h : A ∧ B) : A := h.1
example (h : A ∧ B) : B := h.2
-- 4. Disyunción: suma
example (a : A) : A ∨ B := Or.inl a
example (h : A ∨ B) : B ∨ A :=
  match h with
  | Or.inl a => Or.inr a
  | Or.inr b => Or.inl b
-- 5. Verdadero: unit
example : True := trivial
-- 6 y 7. Falso: vacío; ex falso
example (h : False) : A := nomatch h
example (h : False) : A := False.elim h
-- 8. Negación: función al vacío
example (f : A → B) (nb : ¬B) : ¬A := fun a => nb (f a)
-- 9. Equivalencia: par de funciones
example : (A ∧ B → C) ↔ (A → B → C) :=
  ⟨fun f a b => f ⟨a, b⟩, fun g h => g h.1 h.2⟩
-- 10. Transitividad: composición
example (f : A → B) (g : B → C) : A → C := fun a => g (f a)

-- --- B.3 Cuantificadores e igualdad ---

-- 11. Para todo: función dependiente
example : ∀ n : Nat, n + 0 = n := fun _ => rfl
example (p : Nat → Prop) (h : ∀ n, p n) : p 7 := h 7
-- 12. Existe: par dependiente
example : ∃ n : Nat, n * n = 49 := ⟨7, rfl⟩
example (p : Nat → Prop) (h : ∃ n, p n ∧ n > 0) : ∃ n, p n :=
  match h with
  | ⟨n, hp, _⟩ => ⟨n, hp⟩
-- 13. Igualdad: reflexividad y sustitución
example : 2 + 2 = 4 := rfl
example (p : Nat → Prop) (a b : Nat) (h : a = b) (ha : p a) : p b := h ▸ ha

-- --- B.4 Inducción ---

-- 14. Inducción: recursión estructural
theorem zero_add : ∀ n : Nat, 0 + n = n
  | 0 => rfl
  | n + 1 => congrArg (· + 1) (zero_add n)

-- --- B.5 Las tres variantes del par dependiente ---

example : (n : Nat) × Fin (n + 1) := ⟨3, 2⟩
example : { n : Nat // n * n = 49 } := ⟨7, rfl⟩
example : ∃ n : Nat, n * n = 49 := ⟨7, rfl⟩

-- --- B.6 Lo clásico ---

example (p : Prop) [Decidable p] : p ∨ ¬p := Decidable.em p
example (p : Prop) : p ∨ ¬p := Classical.em p
example (p : Prop) : ¬¬(p ∨ ¬p) := fun k => k (Or.inr (fun hp => k (Or.inl hp)))

end ApB
