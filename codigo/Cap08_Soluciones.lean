-- Capítulo 8 — Soluciones de los ejercicios
-- Comprobar con:  lake build   o   lake lean Cap08_Soluciones.lean
-- Requiere la toolchain leanprover/lean4:v4.36.0.

-- Ejercicio 8.1
structure Time where
  hours : Nat
  minutes : Nat
deriving Repr

def lunch : Time := ⟨14, 30⟩

def Time.toMinutes (t : Time) : Nat := 60 * t.hours + t.minutes

def Time.onTheHour (t : Time) : Time := { t with minutes := 0 }

def Time.ofMinutes (m : Nat) : Time := { hours := m / 60, minutes := m % 60 }

#eval lunch                    -- { hours := 14, minutes := 30 }
#eval lunch.toMinutes          -- 870
#eval lunch.onTheHour          -- { hours := 14, minutes := 0 }
#eval Time.ofMinutes 870       -- { hours := 14, minutes := 30 }
#eval Time.ofMinutes 5000      -- { hours := 83, minutes := 20 }

-- Ejercicio 8.2
inductive TrafficLight where
  | red
  | amber
  | green
deriving Repr

def TrafficLight.next (t : TrafficLight) : TrafficLight :=
  match t with
  | .red => .green
  | .green => .amber
  | .amber => .red

def TrafficLight.canGo (t : TrafficLight) : Bool :=
  match t with
  | .green => true
  | .red | .amber => false

#eval TrafficLight.red.next              -- TrafficLight.green
#eval TrafficLight.red.next.next.next    -- TrafficLight.red
#eval TrafficLight.amber.canGo           -- false

-- Ejercicio 8.3
inductive Direction where
  | north
  | east
  | south
  | west
deriving Repr

-- ERROR ESPERADO (Lean 4.36.0):
--   error: Missing cases:
--   Direction.east
--   Direction.west
--
-- def first (d : Direction) : Nat :=
--   match d with
--   | .north => 0
--   | .south => 1

-- ERROR ESPERADO (Lean 4.36.0):
--   error(lean.redundantMatchAlt): Redundant alternative: Any expression matching
--     Direction.south
--   will match one of the preceding alternatives
--
-- def second (d : Direction) : Nat :=
--   match d with
--   | .north => 0
--   | _ => 1
--   | .south => 2

def third (d : Direction) : Nat :=
  match d with
  | .north | .south => 0
  | _ => 1

#eval third .south    -- 0
#eval third .west     -- 1

-- ERROR ESPERADO (Lean 4.36.0); además, un aviso:
--   error(lean.redundantMatchAlt): Redundant alternative: Any expression matching
--     x✝
--   will match one of the preceding alternatives
--   warning: Local variable 'north' resembles constructor 'Direction.north' - write '.north' (with a dot) or 'Direction.north' to use the constructor.
--
-- def fourth (d : Direction) : Nat :=
--   match d with
--   | north => 0
--   | _ => 1

-- ERROR ESPERADO (Lean 4.36.0):
--   error: Missing cases:
--   (Nat.succ (Nat.succ _))
--
-- def fifth (n : Nat) : Direction :=
--   match n with
--   | 0 => .north
--   | 1 => .east

-- Ejercicio 8.4
inductive Shape where
  | circle (radius : Float)
  | rectangle (width height : Float)
  | triangle (a b c : Float)
  | square (side : Float)
deriving Repr

def Shape.area (s : Shape) : Float :=
  match s with
  | .circle r => 3.14159 * r * r
  | .rectangle w h => w * h
  | .triangle a b c =>
    let p := (a + b + c) / 2
    Float.sqrt (p * (p - a) * (p - b) * (p - c))
  | .square side => side * side

def Shape.name (s : Shape) : String :=
  match s with
  | .circle _ => "círculo"
  | .rectangle _ _ => "rectángulo"
  | .triangle _ _ _ => "triángulo"
  | .square _ => "cuadrado"

def Shape.isRound (s : Shape) : Bool :=
  match s with
  | .circle _ => true
  | _ => false

#eval (Shape.square 3.0).area       -- 9.000000
#eval (Shape.square 3.0).name       -- "cuadrado"
#eval (Shape.square 3.0).isRound    -- false

-- Ejercicio 8.5
inductive Payment where
  | cash
  | card (lastDigits : Nat)
  | transfer (iban : String)
deriving Repr

def Payment.describe (p : Payment) : String :=
  match p with
  | .cash => "en efectivo"
  | .card digits => s!"con la tarjeta acabada en {digits}"
  | .transfer iban => s!"por transferencia desde {iban}"

#eval Payment.cash.describe                        -- "en efectivo"
#eval (Payment.card 1234).describe                 -- "con la tarjeta acabada en 1234"
#eval (Payment.transfer "ES00 0000").describe      -- "por transferencia desde ES00 0000"

-- Ejercicio 8.6
inductive MyList where
  | nil
  | cons (head : Nat) (tail : MyList)
deriving Repr

inductive Tree where
  | leaf
  | node (left : Tree) (value : Nat) (right : Tree)
deriving Repr

def tenTwenty : MyList := .cons 10 (.cons 20 .nil)

def fiveThree : Tree := .node (.node .leaf 3 .leaf) 5 .leaf

def MyList.secondOr (l : MyList) (fallback : Nat) : Nat :=
  match l with
  | .cons _ (.cons second _) => second
  | _ => fallback

def Tree.hasTwoChildren (t : Tree) : Bool :=
  match t with
  | .node (.node _ _ _) _ (.node _ _ _) => true
  | _ => false

#eval tenTwenty.secondOr 0                 -- 20
#eval (MyList.cons 7 .nil).secondOr 0      -- 0
#eval fiveThree.hasTwoChildren             -- false
#eval (Tree.node fiveThree 8 fiveThree).hasTwoChildren    -- true

-- Ejercicio 8.7
structure NatAndString where
  number : Nat
  text : String
deriving Repr

structure StringAndNat where
  text : String
  number : Nat
deriving Repr

inductive NatOrString where
  | left (number : Nat)
  | right (text : String)
deriving Repr

inductive StringOrNat where
  | left (text : String)
  | right (number : Nat)
deriving Repr

inductive Impossible where

def swap (p : NatAndString) : StringAndNat :=
  { text := p.text, number := p.number }

def orSwap (s : NatOrString) : StringOrNat :=
  match s with
  | .left n => .right n
  | .right t => .left t

def fromImpossible (i : Impossible) : NatAndString :=
  nomatch i

#eval swap { number := 3, text := "tres" }    -- { text := "tres", number := 3 }
#eval orSwap (.left 3)                        -- StringOrNat.right 3
#eval orSwap (.right "tres")                  -- StringOrNat.left "tres"

-- Ejercicio 8.8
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

def Direction.turnRight (d : Direction) : Direction :=
  match d with
  | .north => .east
  | .east => .south
  | .south => .west
  | .west => .north

def Direction.turnLeft (d : Direction) : Direction :=
  match d with
  | .north => .west
  | .west => .south
  | .south => .east
  | .east => .north

def Robot.execute (r : Robot) (c : Command) : Robot :=
  match c with
  | .turnLeft => { r with heading := r.heading.turnLeft }
  | .turnRight => { r with heading := r.heading.turnRight }
  | .forward steps =>
    match r.heading with
    | .north => { r with y := r.y + steps }
    | .south => { r with y := r.y - steps }
    | .east => { r with x := r.x + steps }
    | .west => { r with x := r.x - steps }

def start : Robot := { x := 0, y := 0, heading := .north }

#eval start.execute (.forward 3)
-- { x := 0, y := 3, heading := Direction.north }
#eval ((start.execute (.forward 3)).execute .turnLeft).execute (.forward 5)
-- { x := -5, y := 3, heading := Direction.west }

-- Variante con dos valores examinados a la vez.
def Robot.execute' (r : Robot) (c : Command) : Robot :=
  match c, r.heading with
  | .turnLeft, _ => { r with heading := r.heading.turnLeft }
  | .turnRight, _ => { r with heading := r.heading.turnRight }
  | .forward steps, .north => { r with y := r.y + steps }
  | .forward steps, .south => { r with y := r.y - steps }
  | .forward steps, .east => { r with x := r.x + steps }
  | .forward steps, .west => { r with x := r.x - steps }

#eval (start.execute' .turnRight).execute' (.forward 2)
-- { x := 2, y := 0, heading := Direction.east }
