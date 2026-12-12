-- Capítulo 8 — Ejercicios
-- Cada `sorry` es un hueco que debes sustituir por una expresión. Mientras
-- queden huecos, `lake build` y `lake lean Cap08_Ejercicios.lean` muestran el aviso
--   warning: declaration uses `sorry`
-- por cada definición incompleta. Las órdenes `#eval` de comprobación están
-- comentadas porque Lean se niega a evaluar una definición con `sorry`:
-- quita los guiones cuando hayas rellenado el hueco.
-- El archivo repite los tipos del capítulo que los ejercicios necesitan.

-- Ejercicio 8.1
structure Time where
  hours : Nat
  minutes : Nat
deriving Repr

-- Las 14:30, escritas con el constructor anónimo.
def lunch : Time := sorry

-- Minutos transcurridos desde las 0:00.
def Time.toMinutes (t : Time) : Nat := sorry

-- La misma hora, con los minutos a cero. Usa `with`.
def Time.onTheHour (t : Time) : Time := sorry

-- La hora que corresponde a `m` minutos desde las 0:00 (con `m` menor que 1440).
def Time.ofMinutes (m : Nat) : Time := sorry

-- #eval lunch                    -- { hours := 14, minutes := 30 }
-- #eval lunch.toMinutes          -- 870
-- #eval lunch.onTheHour          -- { hours := 14, minutes := 0 }
-- #eval Time.ofMinutes 870       -- { hours := 14, minutes := 30 }

-- Ejercicio 8.2
inductive TrafficLight where
  | red
  | amber
  | green
deriving Repr

-- El color siguiente: rojo, verde, ámbar, rojo…
def TrafficLight.next (t : TrafficLight) : TrafficLight := sorry

-- Solo se puede pasar en verde.
def TrafficLight.canGo (t : TrafficLight) : Bool := sorry

-- #eval TrafficLight.red.next              -- TrafficLight.green
-- #eval TrafficLight.red.next.next.next    -- TrafficLight.red
-- #eval TrafficLight.amber.canGo           -- false

-- Ejercicio 8.3
-- Predice qué definiciones acepta Lean; después, quita los guiones de una en una.
inductive Direction where
  | north
  | east
  | south
  | west
deriving Repr

-- def first (d : Direction) : Nat :=
--   match d with
--   | .north => 0
--   | .south => 1

-- def second (d : Direction) : Nat :=
--   match d with
--   | .north => 0
--   | _ => 1
--   | .south => 2

-- def third (d : Direction) : Nat :=
--   match d with
--   | .north | .south => 0
--   | _ => 1

-- def fourth (d : Direction) : Nat :=
--   match d with
--   | north => 0
--   | _ => 1

-- def fifth (n : Nat) : Direction :=
--   match n with
--   | 0 => .north
--   | 1 => .east

-- Ejercicio 8.4
-- Añade a `Shape` el constructor `square (side : Float)` y arregla lo que Lean señale.
inductive Shape where
  | circle (radius : Float)
  | rectangle (width height : Float)
  | triangle (a b c : Float)
deriving Repr

def Shape.area (s : Shape) : Float :=
  match s with
  | .circle r => 3.14159 * r * r
  | .rectangle w h => w * h
  | .triangle a b c =>
    let p := (a + b + c) / 2
    Float.sqrt (p * (p - a) * (p - b) * (p - c))

def Shape.name (s : Shape) : String :=
  match s with
  | .circle _ => "círculo"
  | .rectangle _ _ => "rectángulo"
  | .triangle _ _ _ => "triángulo"

def Shape.isRound (s : Shape) : Bool :=
  match s with
  | .circle _ => true
  | _ => false

-- #eval (Shape.square 3.0).area       -- 9.000000
-- #eval (Shape.square 3.0).name       -- "cuadrado"
-- #eval (Shape.square 3.0).isRound    -- false

-- Ejercicio 8.5
-- Traduce a Lean el modelo de `cap08_ejercicios.py`, de modo que
-- los datos sin sentido no se puedan construir.
inductive Payment where
  | todo    -- sustituye este constructor por los tuyos
deriving Repr

def Payment.describe (p : Payment) : String := sorry

-- #eval Payment.cash.describe                        -- "en efectivo"
-- #eval (Payment.card 1234).describe                 -- "con la tarjeta acabada en 1234"
-- #eval (Payment.transfer "ES00 0000").describe      -- "por transferencia desde ES00 0000"

-- Ejercicio 8.6
inductive MyList where
  | nil
  | cons (head : Nat) (tail : MyList)
deriving Repr

inductive Tree where
  | leaf
  | node (left : Tree) (value : Nat) (right : Tree)
deriving Repr

-- La lista 10, 20.
def tenTwenty : MyList := sorry

-- El árbol con raíz 5, un hijo izquierdo con valor 3 (sin hijos) y sin hijo derecho.
def fiveThree : Tree := sorry

-- El segundo elemento de la lista, o `fallback` si no lo hay.
def MyList.secondOr (l : MyList) (fallback : Nat) : Nat := sorry

-- ¿Tiene la raíz dos hijos que no son hojas?
def Tree.hasTwoChildren (t : Tree) : Bool := sorry

-- #eval tenTwenty.secondOr 0                 -- 20
-- #eval (MyList.cons 7 .nil).secondOr 0      -- 0
-- #eval fiveThree.hasTwoChildren             -- false
-- #eval (Tree.node fiveThree 8 fiveThree).hasTwoChildren    -- true

-- Ejercicio 8.7
-- Los tres primeros tipos son los de la sección 8.7.
structure NatAndString where
  number : Nat
  text : String
deriving Repr

inductive NatOrString where
  | left (number : Nat)
  | right (text : String)
deriving Repr

inductive Impossible where

structure StringAndNat where
  text : String
  number : Nat
deriving Repr

inductive StringOrNat where
  | left (text : String)
  | right (number : Nat)
deriving Repr

def swap (p : NatAndString) : StringAndNat := sorry

def orSwap (s : NatOrString) : StringOrNat := sorry

def fromImpossible (i : Impossible) : NatAndString := sorry

-- #eval swap { number := 3, text := "tres" }    -- { text := "tres", number := 3 }
-- #eval orSwap (.left 3)                        -- StringOrNat.right 3
-- #eval orSwap (.right "tres")                  -- StringOrNat.left "tres"

-- Ejercicio 8.8
-- `Direction.turnRight` es la del capítulo.
def Direction.turnRight (d : Direction) : Direction :=
  match d with
  | .north => .east
  | .east => .south
  | .south => .west
  | .west => .north

structure Robot where
  x : Int
  y : Int
  heading : Direction
deriving Repr

inductive Command where
  | forward (steps : Nat)
  | turnLeft
  | turnRight
deriving Repr

def Direction.turnLeft (d : Direction) : Direction := sorry

-- El robot tras obedecer una orden. El norte es el sentido en que crece `y`
-- y el este, el sentido en que crece `x`.
def Robot.execute (r : Robot) (c : Command) : Robot := sorry

def start : Robot := { x := 0, y := 0, heading := .north }

-- #eval start.execute (.forward 3)
-- -- { x := 0, y := 3, heading := Direction.north }
-- #eval ((start.execute (.forward 3)).execute .turnLeft).execute (.forward 5)
-- -- { x := -5, y := 3, heading := Direction.west }
