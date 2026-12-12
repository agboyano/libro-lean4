-- Capítulo 6 — Soluciones de los ejercicios
-- Las soluciones de los ejercicios 6.1, 6.2, 6.5, 6.8 y 6.9 están en
-- F-soluciones-06.md: son órdenes de terminal y manejo del editor.

-- Ejercicio 6.3
#eval 2 + 3 * 4                        -- 14
#eval (2 + 3) * 4                      -- 20
#eval 17 / 5                           -- 3
#eval 17 % 5                           -- 2
#eval "ja" ++ "ja" ++ "ja"             -- "jajaja"
#eval ("ja" ++ "ja" ++ "ja").length    -- 6

-- Ejercicio 6.4
#check 42                  -- 42 : Nat
#check "42"                -- "42" : String
#check 42 + 1              -- 42 + 1 : Nat
#check "42" ++ "1"         -- "42" ++ "1" : String
#check "42".length + 1     -- "42".length + 1 : Nat
#check 3.14                -- 3.14 : Float
#check "3.14".length       -- "3.14".length : Nat

-- Ejercicio 6.5 (contenido de MiProyecto/Basic.lean)
namespace Exercise5

def hello := "Ana"

end Exercise5

-- Ejercicio 6.6

-- ERROR ESPERADO (Lean 4.36.0):
--   Pruebas.lean:1:16: error(lean.synthInstanceFailed): failed to synthesize instance of type class
--     OfNat String 4
--   numerals are polymorphic in Lean, but the numeral `4` cannot be used in a context where the expected type is
--     String
--   due to the absence of the instance above
--
--   Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
--   Pruebas.lean:2:13: error(lean.invalidField): Invalid field `lenght`: The environment does not contain `String.lenght`, so it is not possible to project the field `lenght` from an expression
--     "Lean"
--   of type `String`
--   Pruebas.lean:4:0: error: unexpected end of input; expected ')', ',' or ':'
--
-- #eval "Lean" ++ 4
-- #eval "Lean".lenght
-- #eval (1 + 2

#eval "Lean" ++ "4"    -- "Lean4"
#eval "Lean".length    -- 4
#eval (1 + 2)          -- 3

-- Ejercicio 6.7
#eval 366 * 24 * 60 * 60            -- 31622400
#eval 2 ^ 64                        -- 18446744073709551616
#eval ("ab" ++ "cde").length        -- 5
#eval "ab".length + "cde".length    -- 5
#eval 7 / 2 * 2 + 7 % 2             -- 7
