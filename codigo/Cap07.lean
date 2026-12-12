-- Capítulo 7 — Expresiones, funciones y tipos básicos
-- Comprobar con:  lake build   (desde la carpeta codigo/)
--            o:   lean Cap07.lean   (para ver la salida de #eval, #check y #print)
-- Requiere la toolchain leanprover/lean4:v4.36.0 (archivo lean-toolchain).
--
-- Los bloques que fallan a propósito van comentados, tras la marca
-- ERROR ESPERADO y el mensaje real del compilador.

-- --- 7.1 Expresiones y valores ---

#eval Nat.succ 5         -- 6
#eval Nat.gcd 12 18      -- 6
#eval max 3 7            -- 7
#eval String.length "Lean"    -- 4

#eval Nat.succ 5 * 2      -- 12
#eval Nat.succ (5 * 2)    -- 11

-- ERROR ESPERADO (Lean 4.36.0):
--   Pruebas.lean:1:0: error: could not synthesize a `Repr` or `ToString` instance for type
--     Nat → Nat
--   Pruebas.lean:1:14: error: unexpected token '('; expected command
--
-- #eval Nat.succ(5)

#eval "Lean".length    -- 4
#eval (5).succ         -- 6

-- ERROR ESPERADO (Lean 4.36.0):
--   Pruebas.lean:1:6: error: unexpected identifier after decimal point; consider parenthesizing the number
--
-- #eval 5.succ

-- --- 7.2 Definiciones: def ---

def answer : Nat := 42
def greeting := "hola"

#eval answer + 1           -- 43
#eval greeting ++ "!"      -- "hola!"
#check answer              -- answer : Nat
#check greeting            -- greeting : String

-- ERROR ESPERADO (Lean 4.36.0), al añadir una segunda definición del mismo nombre:
--   Pruebas.lean:2:4: error: `answer` has already been declared
--
-- def answer : Nat := 43

def double (n : Nat) : Nat := n + n

#eval double 21        -- 42
#eval double (2 + 3)   -- 10

def add (a : Nat) (b : Nat) : Nat := a + b
def volume (width height depth : Nat) : Nat := width * height * depth

#eval add 3 4          -- 7
#eval volume 2 3 4     -- 24

#check double      -- double (n : Nat) : Nat
#check (double)    -- double : Nat → Nat

#print answer
-- def answer : Nat :=
-- 42

-- ERROR ESPERADO (Lean 4.36.0):
--   Pruebas.lean:1:19: error: Type mismatch
--     "tres"
--   has type
--     String
--   but is expected to have type
--     Nat
--
-- def count : Nat := "tres"

#check Nat          -- Nat : Type
#check String       -- String : Type
#check Nat → Nat    -- Nat → Nat : Type

-- --- 7.3 Funciones ---

#check fun (n : Nat) => n + 1      -- fun n => n + 1 : Nat → Nat
#eval (fun (n : Nat) => n + 1) 41  -- 42

def double' : Nat → Nat := fun n => n + n

#eval double' 21    -- 42

#print double
-- def double : Nat → Nat :=
-- fun n => n + n

#check (add)      -- add : Nat → Nat → Nat

def add' : Nat → Nat → Nat := fun a => fun b => a + b

#eval add' 3 4      -- 7
#eval (add' 3) 4    -- 7

#check add 3      -- add 3 : Nat → Nat

def addThree : Nat → Nat := add 3

#eval addThree 4     -- 7
#eval addThree 10    -- 13

-- ERROR ESPERADO (Lean 4.36.0), con `def add` en la línea 1 y esta orden en la 2:
--   Pruebas.lean:2:0: error: could not synthesize a `Repr` or `ToString` instance for type
--     Nat → Nat
--
-- #eval add 3

def twice (f : Nat → Nat) (n : Nat) : Nat := f (f n)

#eval twice double 5                  -- 20
#eval twice addThree 5                -- 11
#eval twice (fun n => n * n) 3        -- 81
#check (twice)    -- twice : (Nat → Nat) → Nat → Nat

-- --- 7.4 Definiciones locales y condicionales ---

def sumOfSquares (a b : Nat) : Nat :=
  let a2 := a * a
  let b2 := b * b
  a2 + b2

#eval sumOfSquares 3 4    -- 25

#eval let x := 5; x * x    -- 25

def shadow (n : Nat) : Nat :=
  let n := n + 1
  let n := n * 2
  n

#eval shadow 3    -- 8

def hypotenuseSquared (a b : Nat) : Nat :=
  square a + square b
where
  square (n : Nat) : Nat := n * n

#eval hypotenuseSquared 3 4    -- 25

def larger (n m : Nat) : Nat :=
  if n < m then m else n

#eval larger 3 7                              -- 7
#eval if 3 < 5 then "menor" else "mayor"      -- "menor"
#eval (if 3 < 5 then 10 else 20) + 1          -- 11

-- ERROR ESPERADO (Lean 4.36.0), al final del archivo:
--   Pruebas.lean:3:0: error: unexpected end of input; expected 'else'
--
-- def larger (n m : Nat) : Nat :=
--   if n < m then m
--
-- ERROR ESPERADO (Lean 4.36.0):
--   Pruebas.lean:1:33: error: Application type mismatch: The argument
--     true
--   has type
--     Bool
--   but is expected to have type
--     String
--   in the application
--     if 3 < 5 then "menor" else true
--
-- #eval if 3 < 5 then "menor" else true

def classify (n : Nat) : String :=
  if n == 0 then "cero"
  else if n % 2 == 0 then "par"
  else "impar"

#eval classify 0    -- "cero"
#eval classify 7    -- "impar"

#check 2 == 3     -- 2 == 3 : Bool
#check 2 < 3      -- 2 < 3 : Prop
#eval 2 < 3       -- true

-- --- 7.5 Encadenar funciones ---

def square (n : Nat) : Nat := n * n

#eval double (square (3 + 1))    -- 32

#eval 3 + 1 |> square |> double    -- 32

#eval double <| square <| 3 + 1    -- 32

#check double ∘ square       -- double ∘ square : Nat → Nat
#eval (double ∘ square) 4    -- 32

#check (· + 1)                -- fun x => x + 1 : Nat → Nat
#eval twice (· + 3) 10        -- 16
#eval twice (2 * ·) 10        -- 40
#eval 5 |> (· + 1) |> double  -- 12

-- --- 7.7 Tipos básicos ---

#eval 2 ^ 100    -- 1267650600228229401496703205376

#eval 5 - 2    -- 3
#eval 2 - 5    -- 0

#eval 7 / 0    -- 0
#eval 7 % 0    -- 7

#check 2            -- 2 : Nat
#check (2 : Int)    -- 2 : Int
#check (2 : Float)  -- 2 : Float

#eval (2 : Int) - 5      -- -3
#eval (2 - 5 : Int)      -- -3
#check 2 + 2.5           -- 2 + 2.5 : Float
#check -3                -- -3 : Int

#eval (-7 : Int) / 2    -- -4
#eval (-7 : Int) % 2    -- 1

def count : Nat := 7

#eval count.toFloat / 2      -- 3.500000
#eval (count : Int) - 10     -- -3
#eval Int.toNat (-3)         -- 0
#eval Int.natAbs (-3)        -- 3

-- ERROR ESPERADO (Lean 4.36.0), con `def count` en la línea 1 y esta orden en la 3:
--   Pruebas.lean:3:14: error(lean.synthInstanceFailed): failed to synthesize instance of type class
--     OfScientific Nat
--
--   Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
--
-- #eval count + 2.5

#eval 7.0 / 2            -- 3.500000
#eval (7 : Float) / 2    -- 3.500000
#eval (7 / 2 : Float)    -- 3.500000
#eval Float.sqrt 2       -- 1.414214
#eval 1.5e3              -- 1500.000000

#eval 0.1 + 0.2 == 0.3          -- false
#eval (1 : Float) / 0           -- inf
#eval (0 : Float) / 0           -- NaN
#eval (0 : Float) / 0 == (0 : Float) / 0    -- false

-- Para profundizar: `min` y `max` sobre `Float` en la versión 4.36.0
#eval min (0.0 : Float) (-0.0)      -- -0.000000
#eval max (-0.0 : Float) 0.0        -- 0.000000
#eval max 1 ((0 : Float) / 0)       -- NaN
#eval (-0.0 : Float) < 0.0          -- false

#eval true && false      -- false
#eval true || false      -- true
#eval !true              -- false
#eval 3 == 3 && 2 < 5    -- true

def isTeen (age : Nat) : Bool := 13 <= age && age <= 19

#eval isTeen 15    -- true
#eval isTeen 30    -- false

#check 'a'                -- 'a' : Char
#eval 'a'.toNat           -- 97
#eval Char.ofNat 98       -- 'b'
#eval 'a'.isDigit         -- false
#eval 'a'.toUpper         -- 'A'
#eval 'a' < 'b'           -- true

#eval "año".length              -- 3
#eval "Lean".toUpper            -- "LEAN"
#eval "Lean".push '4'           -- "Lean4"
#eval "Lean" == "lean"          -- false
#eval "abeja" < "zebra"         -- true
#eval "Zebra" < "abeja"         -- true
#eval toString 42 ++ " años"    -- "42 años"

def user := "Ana"

#eval s!"Hola, {user}. Tu nombre tiene {user.length} letras."
-- "Hola, Ana. Tu nombre tiene 3 letras."
#eval s!"7 / 2 = {7 / 2}, pero 7.0 / 2 = {7.0 / 2}"
-- "7 / 2 = 3, pero 7.0 / 2 = 3.500000"

#check ()      -- () : Unit

-- Ejemplo trabajado: formatear una duración
def clock (seconds : Nat) : String :=
  let h := seconds / 3600
  let m := seconds % 3600 / 60
  let s := seconds % 60
  s!"{h}:{pad m}:{pad s}"
where
  pad (n : Nat) : String :=
    if n < 10 then s!"0{n}" else s!"{n}"

#eval clock 3725    -- "1:02:05"
#eval clock 59      -- "0:00:59"

-- --- 7.8 Organizar el código ---

namespace Geometry

def pi : Float := 3.14159

def circleArea (r : Float) : Float := pi * r * r

end Geometry

#eval Geometry.circleArea 2    -- 12.566360
#check Geometry.pi             -- Geometry.pi : Float

def Geometry.squareArea (side : Float) : Float := side * side

#eval Geometry.squareArea 3    -- 9.000000

def Nat.double (n : Nat) : Nat := n + n

#eval Nat.double 21    -- 42
#eval (21).double      -- 42

open Geometry

#eval circleArea 1     -- 3.141590
#eval squareArea 2     -- 4.000000

section Rectangle

variable (width height : Nat)

def area : Nat := width * height
def perimeter : Nat := 2 * (width + height)
def isSquare : Bool := width == height

end Rectangle

#check area         -- area (width height : Nat) : Nat
#eval area 3 4      -- 12
#eval perimeter 3 4 -- 14
#eval isSquare 3 4  -- false

-- Contenido de MiProyecto/Geometry.lean (en el proyecto del capítulo 6)
namespace Geometry

def rectArea (width height : Nat) : Nat := width * height

end Geometry

-- Contenido de Pruebas.lean (no se compila aquí: el `import` solo tiene
-- sentido dentro del proyecto MiProyecto; ejecutar con `lake lean Pruebas.lean`)
--
-- import MiProyecto.Geometry
--
-- #eval Geometry.rectArea 3 4    -- 12

#eval Geometry.rectArea 3 4    -- 12

-- --- 7.9 Un hueco en el programa: sorry ---

-- El único `sorry` del capítulo fuera de los ejercicios: produce el aviso
--   warning: declaration uses `sorry`
def triple (n : Nat) : Nat := sorry

-- ERROR ESPERADO (Lean 4.36.0), con `def triple` en la línea 1 y esta orden en la 2:
--   Pruebas.lean:2:0: error: Aborting evaluation since the expression depends on the 'sorry' axiom, which can lead to runtime instability and crashes.
--
--   To attempt to evaluate anyway despite the risks, use the '#eval!' command.
--
-- #eval triple 3
