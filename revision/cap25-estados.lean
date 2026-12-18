-- Capítulo 25: bloques que fallan a propósito, reunidos para volver a capturar los mensajes.
-- Los mensajes del libro se capturaron ejecutando cada bloque solo, en un Pruebas.lean
-- (de ahí los números de línea). Aquí van juntos, cada uno en su namespace:
--   cd codigo && lake env lean ../revision/cap25-estados.lean

namespace E1
example : (fun n : Nat => 0 + n) = (fun n => n) := rfl
end E1

namespace E2
def indicator (p : Prop) : Nat := if p then 1 else 0
end E2

namespace E3
open Classical in
def indicator (p : Prop) : Nat := if p then 1 else 0
end E3

namespace E4
open Classical in
noncomputable def indicator (p : Prop) : Nat := if p then 1 else 0

#eval indicator (2 + 2 = 4)

example : indicator True = 1 := by decide
end E4

namespace E5
theorem exists_root : ∃ n : Nat, n * n = 49 := ⟨7, rfl⟩

def root : Nat :=
  match exists_root with
  | ⟨n, _⟩ => n

def root' : Nat := Classical.choose exists_root
end E5
