-- Capítulo 6 — Instalación y entorno
-- Comprobar con:  lake build   (desde la carpeta codigo/)
--            o:   lean Cap06.lean   (para ver la salida de #eval y #check)
-- Requiere la toolchain leanprover/lean4:v4.36.0 (archivo lean-toolchain).
--
-- Los archivos Main.lean y MiProyecto.lean de la plantilla de `lake new`
-- empiezan por una línea `import MiProyecto`, que solo tiene sentido dentro
-- de ese proyecto. Por eso aparecen aquí comentados, tal como los genera
-- `lake +leanprover/lean4:v4.36.0 new MiProyecto`.

-- --- 6.4 El primer proyecto con `lake new` ---

-- MiProyecto/Basic.lean (plantilla)
namespace Template

def hello := "world"

end Template

-- MiProyecto.lean (plantilla; no se compila aquí)
--
-- -- This module serves as the root of the `MiProyecto` library.
-- -- Import modules here that should be built as part of the library.
-- import MiProyecto.Basic

-- Main.lean (plantilla; no se compila aquí)
--
-- import MiProyecto
--
-- def main : IO Unit :=
--   IO.println s!"Hello, {hello}!"

-- MiProyecto/Basic.lean (modificado en el ejemplo trabajado)
namespace Modified

def hello := "mundo"

end Modified

-- --- 6.5 Primeros pasos: `#eval` y `#check` ---

-- Pruebas.lean, primera versión
namespace First

#eval 1 + 2
#eval "Hola, " ++ "Lean"
#check 1 + 2

end First

-- `#eval`
#eval 1 + 2                 -- 3
#eval 2 * (3 + 4)           -- 14
#eval 2 ^ 10                -- 1024
#eval "Hola, " ++ "Lean"    -- "Hola, Lean"
#eval "Lean".length         -- 4

#eval 7 / 2    -- 3
#eval 7 % 2    -- 1

-- `#check`
#check 1 + 2                -- 1 + 2 : Nat
#check "Hola, " ++ "Lean"   -- "Hola, " ++ "Lean" : String
#check "Lean".length        -- "Lean".length : Nat
#check 2.5                  -- 2.5 : Float

-- Comentarios
-- Un comentario de línea empieza con dos guiones.
#eval 1 + 2    -- también puede ir al final de una línea

/- Un comentario de bloque
   puede ocupar varias líneas. -/
#eval "Lean" ++ " " ++ "4"    -- "Lean 4"

-- Cómo leer un mensaje de error

-- ERROR ESPERADO (Lean 4.36.0):
--   Pruebas.lean:1:6: error(lean.synthInstanceFailed): failed to synthesize instance of type class
--     HAdd String Nat ?m.1
--
--   Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
--   Pruebas.lean:2:10: error(lean.unknownIdentifier): Unknown identifier `dos`
--   Pruebas.lean:3:9: error: unexpected token '#eval'; expected term
--   3
--
-- #eval "uno" + 2
-- #eval 1 + dos
-- #eval 2 +
-- #eval 3

-- Para profundizar: una proposición también tiene tipo
#check 1 + 1 = 2    -- 1 + 1 = 2 : Prop
