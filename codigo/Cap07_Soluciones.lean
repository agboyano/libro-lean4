-- Capítulo 7 — Soluciones de los ejercicios
-- Comprobar con:  lake build   (desde la carpeta codigo/)
--            o:   lean Cap07_Soluciones.lean
-- Las explicaciones están en F-soluciones-07.md. La solución del ejercicio
-- 7.6 (lápiz y papel) solo aparece aquí como comprobación con #eval.

-- Ejercicio 7.1

#check 2 + 3                                  -- 2 + 3 : Nat
#check (2 : Int) + 3                          -- 2 + 3 : Int
#check 2 + 3.0                                -- 2 + 3.0 : Float
#check 2 < 3                                  -- 2 < 3 : Prop
#check 2 == 3                                 -- 2 == 3 : Bool
#eval 10 - 4 - 3                              -- 3
#eval 4 - 10 + 10                             -- 10
#eval (4 - 10 + 10 : Int)                     -- 4
#eval 10 / 4                                  -- 2
#eval 10.0 / 4                                -- 2.500000
#eval "ab".length + 'a'.toNat                 -- 99
#eval if 2 + 2 == 4 then "bien" else "mal"    -- "bien"

-- Ejercicio 7.2

def cube (n : Nat) : Nat := n * n * n

def average (a b : Float) : Float := (a + b) / 2

def isVowel (c : Char) : Bool :=
  c == 'a' || c == 'e' || c == 'i' || c == 'o' || c == 'u'

#eval cube 3            -- 27
#eval average 3 4       -- 3.500000
#eval isVowel 'e'       -- true
#eval isVowel 'x'       -- false

-- Ejercicio 7.3

def distance (a b : Nat) : Nat :=
  if a < b then b - a else a - b

#eval distance 3 10    -- 7
#eval distance 10 3    -- 7
#eval distance 5 5     -- 0

def distance' (a b : Nat) : Nat := (a - b) + (b - a)

#eval distance' 3 10    -- 7
#eval distance' 10 3    -- 7

-- Ejercicio 7.4

def scale (factor n : Nat) : Nat := factor * n

#check (scale)      -- scale : Nat → Nat → Nat
#check scale 3      -- scale 3 : Nat → Nat
#check scale 3 5    -- scale 3 5 : Nat

def triple : Nat → Nat := scale 3

def swapArgs (f : Nat → Nat → Nat) : Nat → Nat → Nat :=
  fun a b => f b a

#eval triple 7                 -- 21
#eval swapArgs Nat.sub 2 10    -- 8

def swapArgs' (f : Nat → Nat → Nat) (a b : Nat) : Nat := f b a

#check (swapArgs')    -- swapArgs' : (Nat → Nat → Nat) → Nat → Nat → Nat

-- Ejercicio 7.5

-- Definiciones del capítulo que usan los ejercicios 7.5 y 7.6
def double (n : Nat) : Nat := n + n
def square (n : Nat) : Nat := n * n
def twice (f : Nat → Nat) (n : Nat) : Nat := f (f n)

#eval double (square (double 3))      -- 72
#eval 3 |> double |> square |> double -- 72
#eval double <| square <| double 3    -- 72
#eval (double ∘ square ∘ double) 3    -- 72

#eval 10 |> (· - 3) |> (2 * ·)    -- 14
#eval 10 |> (3 - ·) |> (2 * ·)    -- 0

#check fun (n : Nat) => n * 2 + 1    -- fun n => n * 2 + 1 : Nat → Nat
#eval (· * 2 + 1) 5                  -- 11

-- Ejercicio 7.6

#eval twice square 3            -- 81
#eval twice (twice double) 1    -- 16

-- Ejercicio 7.7

def isLeapYear (year : Nat) : Bool :=
  year % 4 == 0 && (year % 100 != 0 || year % 400 == 0)

def daysInFebruary (year : Nat) : Nat :=
  if isLeapYear year then 29 else 28

#eval isLeapYear 2024        -- true
#eval isLeapYear 1900        -- false
#eval isLeapYear 2000        -- true
#eval daysInFebruary 2026    -- 28

def isLeapYear' (year : Nat) : Bool :=
  if year % 400 == 0 then true
  else if year % 100 == 0 then false
  else year % 4 == 0

#eval isLeapYear' 1900    -- false
#eval isLeapYear' 2000    -- true

-- Ejercicio 7.8

def formatPrice (cents : Nat) : String :=
  let euros := cents / 100
  let rest := cents % 100
  s!"{euros},{pad rest} €"
where
  pad (n : Nat) : String :=
    if n < 10 then s!"0{n}" else s!"{n}"

def withDiscount (percent cents : Nat) : Nat :=
  cents * (100 - percent) / 100

#eval formatPrice 1205                       -- "12,05 €"
#eval formatPrice 99                         -- "0,99 €"
#eval formatPrice (withDiscount 20 1205)     -- "9,64 €"

#eval withDiscount 150 1205    -- 0

-- Ejercicio 7.9

namespace Circle

def pi : Float := 3.14159

section
variable (r : Float)

def area : Float := pi * r * r
def perimeter : Float := 2 * pi * r

end

end Circle

#eval Circle.area 2         -- 12.566360
#eval Circle.perimeter 2    -- 12.566360

#check Circle.area    -- Circle.area (r : Float) : Float
#check Circle.pi      -- Circle.pi : Float

def Float.squared (x : Float) : Float := x * x

#eval (1.5 : Float).squared    -- 2.250000

-- ERROR ESPERADO (Lean 4.36.0):
--   Pruebas.lean:5:20: error(lean.invalidField): Invalid field `squared`: The environment does not contain `Float.squared`, so it is not possible to project the field `squared` from an expression
--     1.5
--   of type `Float`
--
-- namespace Circle
--
-- def Float.squared (x : Float) : Float := x * x
--
-- #eval (1.5 : Float).squared
--
-- end Circle
