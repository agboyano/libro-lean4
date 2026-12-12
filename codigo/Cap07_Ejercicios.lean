-- Capítulo 7 — Ejercicios
-- Cada `sorry` es un hueco que debes sustituir por una expresión. Mientras
-- queden huecos, `lake build` y `lean Cap07_Ejercicios.lean` muestran el aviso
--   warning: declaration uses `sorry`
-- por cada definición incompleta. Las órdenes `#eval` de comprobación están
-- comentadas porque Lean se niega a evaluar una definición con `sorry`:
-- quita los guiones cuando hayas rellenado el hueco.
-- Los ejercicios 7.5 (en parte) y 7.6 son de lápiz y papel.

-- Ejercicio 7.1
-- Predice la respuesta antes de mirarla.
#check 2 + 3
#check (2 : Int) + 3
#check 2 + 3.0
#check 2 < 3
#check 2 == 3
#eval 10 - 4 - 3
#eval 4 - 10 + 10
#eval (4 - 10 + 10 : Int)
#eval 10 / 4
#eval 10.0 / 4
#eval "ab".length + 'a'.toNat
#eval if 2 + 2 == 4 then "bien" else "mal"

-- Ejercicio 7.2
-- El cubo de un número natural.
def cube (n : Nat) : Nat := sorry

-- La media de dos números en coma flotante.
def average (a b : Float) : Float := sorry

-- ¿Es `c` una vocal minúscula sin tilde?
def isVowel (c : Char) : Bool := sorry

-- #eval cube 3            -- 27
-- #eval average 3 4       -- 3.500000
-- #eval isVowel 'e'       -- true
-- #eval isVowel 'x'       -- false

-- Ejercicio 7.3
def distance (a b : Nat) : Nat := sorry

-- #eval distance 3 10    -- 7
-- #eval distance 10 3    -- 7
-- #eval distance 5 5     -- 0

-- Ejercicio 7.4
def scale (factor n : Nat) : Nat := factor * n

def triple : Nat → Nat := sorry

def swapArgs (f : Nat → Nat → Nat) : Nat → Nat → Nat := sorry

-- #eval triple 7                 -- 21
-- #eval swapArgs Nat.sub 2 10    -- 8

-- Ejercicio 7.5
-- Las funciones del capítulo, para que puedas probar tus respuestas aquí.
def double (n : Nat) : Nat := n + n
def square (n : Nat) : Nat := n * n

#eval double (square (double 3))    -- 72
-- Escribe debajo las tres versiones: con |>, con <| y con ∘.

-- Ejercicio 7.7
def isLeapYear (year : Nat) : Bool := sorry

def daysInFebruary (year : Nat) : Nat := sorry

-- #eval isLeapYear 2024        -- true
-- #eval isLeapYear 1900        -- false
-- #eval isLeapYear 2000        -- true
-- #eval daysInFebruary 2026    -- 28

-- Ejercicio 7.8
def formatPrice (cents : Nat) : String := sorry

def withDiscount (percent cents : Nat) : Nat := sorry

-- #eval formatPrice 1205                       -- "12,05 €"
-- #eval formatPrice 99                         -- "0,99 €"
-- #eval formatPrice (withDiscount 20 1205)     -- "9,64 €"

-- Ejercicio 7.9
-- Reorganiza estas tres definiciones.
def circlePi : Float := 3.14159
def circleArea (r : Float) : Float := circlePi * r * r
def circlePerimeter (r : Float) : Float := 2 * circlePi * r
