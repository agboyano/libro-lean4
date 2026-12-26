-- Capítulo 8 — Datos: estructuras, tipos inductivos y coincidencia de patrones
-- Comprobar con:  lake build   (desde la carpeta codigo/)
--            o:   lake lean Cap08.lean   (para ver la salida de #eval, #check y #print)
-- Requiere la toolchain leanprover/lean4:v4.36.0 (archivo lean-toolchain).
--
-- Los bloques que fallan a propósito van comentados, tras la marca
-- ERROR ESPERADO y el mensaje real del compilador.

-- --- 8.1 Estructuras ---

structure Point where
  x : Float
  y : Float
deriving Repr

def origin : Point := { x := 0.0, y := 0.0 }
def corner : Point := { x := 3.0, y := 4.0 }

#check Point     -- Point : Type
#check corner    -- corner : Point
#eval corner     -- { x := 3.000000, y := 4.000000 }

#eval corner.x          -- 3.000000
#eval Point.y corner    -- 4.000000
#check (Point.x)        -- Point.x : Point → Float

#check (Point.mk)             -- Point.mk : Float → Float → Point
#eval Point.mk 1.0 2.0        -- { x := 1.000000, y := 2.000000 }

def unitPoint : Point := ⟨1.0, 1.0⟩

#eval (⟨1.0, 2.0⟩ : Point)    -- { x := 1.000000, y := 2.000000 }

-- ERROR ESPERADO (Lean 4.36.0):
--   Pruebas.lean:1:6: error: Invalid `⟨...⟩` notation: The expected type of this term could not be determined
--
-- #eval ⟨1.0, 2.0⟩

-- ERROR ESPERADO (Lean 4.36.0); tras esta línea, el mensaje añade una sugerencia (`Hint`):
--   Pruebas.lean:6:26: error: Fields missing: `y`
--
-- def incomplete : Point := { x := 1.0 }

#print Point
-- structure Point : Type
-- number of parameters: 0
-- fields:
--   Point.x : Float
--   Point.y : Float
-- constructor:
--   Point.mk (x y : Float) : Point

def Point.add (p q : Point) : Point :=
  { x := p.x + q.x, y := p.y + q.y }

def Point.distance (p q : Point) : Float :=
  let dx := p.x - q.x
  let dy := p.y - q.y
  Float.sqrt (dx * dx + dy * dy)

#eval corner.add unitPoint       -- { x := 4.000000, y := 5.000000 }
#eval origin.distance corner     -- 5.000000

def shifted : Point := { corner with x := 0.0 }

#eval shifted    -- { x := 0.000000, y := 4.000000 }
#eval corner     -- { x := 3.000000, y := 4.000000 }

def Point.moveRight (p : Point) (dx : Float) : Point :=
  { p with x := p.x + dx }

#eval corner.moveRight 2.0    -- { x := 5.000000, y := 4.000000 }

structure Segment where
  source : Point
  target : Point
deriving Repr

def Segment.length (s : Segment) : Float :=
  s.source.distance s.target

def diagonal : Segment := { source := origin, target := corner }

#eval diagonal.target.y    -- 4.000000
#eval diagonal.length      -- 5.000000
#eval { diagonal with target.x := 0.0 }
-- { source := { x := 0.000000, y := 0.000000 }, target := { x := 0.000000, y := 4.000000 } }

structure Velocity where
  x : Float
  y : Float
deriving Repr

-- ERROR ESPERADO (Lean 4.36.0):
--   Pruebas.lean:13:23: error: Type mismatch
--     corner
--   has type
--     Point
--   but is expected to have type
--     Velocity
--
-- def wind : Velocity := corner

-- --- 8.2 Enumeraciones ---

inductive Direction where
  | north
  | east
  | south
  | west
deriving Repr

#check Direction.north    -- Direction.north : Direction
#eval Direction.west      -- Direction.west

-- ERROR ESPERADO (Lean 4.36.0):
--   Pruebas.lean:8:6: error(lean.unknownIdentifier): Unknown identifier `north`
--
-- #eval north

def heading : Direction := .south

#eval heading    -- Direction.south

def Direction.turnRight (d : Direction) : Direction :=
  match d with
  | .north => .east
  | .east => .south
  | .south => .west
  | .west => .north

#eval Direction.north.turnRight      -- Direction.east
#eval heading.turnRight.turnRight    -- Direction.north

def Direction.degrees (d : Direction) : Nat :=
  match d with
  | .north => 0
  | .east => 90
  | .south => 180
  | .west => 270

#eval heading.degrees    -- 180

#print Bool
-- inductive Bool : Type
-- number of parameters: 0
-- constructors:
-- Bool.false : Bool
-- Bool.true : Bool

def negate (b : Bool) : Bool :=
  match b with
  | true => false
  | false => true

#eval negate true    -- false

-- --- 8.3 Tipos suma con datos ---

inductive Shape where
  | circle (radius : Float)
  | rectangle (width height : Float)
  | triangle (a b c : Float)
deriving Repr

def disc : Shape := Shape.circle 1.0
def door : Shape := .rectangle 0.8 2.0
def sail : Shape := .triangle 3.0 4.0 5.0

#eval door                  -- Shape.rectangle 0.800000 2.000000
#check (Shape.circle)       -- Shape.circle : Float → Shape
#check (Shape.rectangle)    -- Shape.rectangle : Float → Float → Shape

def Shape.area (s : Shape) : Float :=
  match s with
  | .circle r => 3.14159 * r * r
  | .rectangle w h => w * h
  | .triangle a b c =>
    let p := (a + b + c) / 2
    Float.sqrt (p * (p - a) * (p - b) * (p - c))

#eval disc.area    -- 3.141590
#eval door.area    -- 1.600000
#eval sail.area    -- 6.000000

def Shape.name (s : Shape) : String :=
  match s with
  | .circle _ => "círculo"
  | .rectangle _ _ => "rectángulo"
  | .triangle _ _ _ => "triángulo"

#eval sail.name    -- "triángulo"

-- ERROR ESPERADO (Lean 4.36.0):
--   Pruebas.lean:8:11: error(lean.invalidField): Invalid field `width`: The environment does not contain `Shape.width`, so it is not possible to project the field `width` from an expression
--     door
--   of type `Shape`
--
-- #eval door.width

-- --- 8.4 match a fondo ---

-- ERROR ESPERADO (Lean 4.36.0):
--   Pruebas.lean:9:2: error: Missing cases:
--   south
--   west
--
-- def Direction.isVertical (d : Direction) : Bool :=
--   match d with
--   | .north => true
--   | .east => false

def Shape.isRound (s : Shape) : Bool :=
  match s with
  | .circle _ => true
  | _ => false

#eval disc.isRound    -- true
#eval door.isRound    -- false

def Direction.isVertical (d : Direction) : Bool :=
  match d with
  | .north | .south => true
  | .east | .west => false

#eval heading.isVertical    -- true

-- ERROR ESPERADO (Lean 4.36.0):
--   Pruebas.lean:11:4: error(lean.redundantMatchAlt): Redundant alternative: Any expression matching
--     north
--   will match one of the preceding alternatives
--
-- def Direction.isNorth (d : Direction) : Bool :=
--   match d with
--   | _ => false
--   | .north => true

-- ERROR ESPERADO (Lean 4.36.0); tras el aviso, el mensaje añade una nota (`Note`):
--   Pruebas.lean:11:4: error(lean.redundantMatchAlt): Redundant alternative: Any expression matching
--     x✝
--   will match one of the preceding alternatives
--   Pruebas.lean:10:4: warning: Local variable 'north' resembles constructor 'Direction.north' - write '.north' (with a dot) or 'Direction.north' to use the constructor.
--
-- def pointsNorth (d : Direction) : Bool :=
--   match d with
--   | north => true
--   | _ => false

def Shape.sameKind (s t : Shape) : Bool :=
  match s, t with
  | .circle _, .circle _ => true
  | .rectangle _ _, .rectangle _ _ => true
  | .triangle _ _ _, .triangle _ _ _ => true
  | _, _ => false

#eval disc.sameKind (.circle 7.0)    -- true
#eval disc.sameKind door             -- false

def countWord (n : Nat) : String :=
  match n with
  | 0 => "ninguno"
  | 1 => "uno"
  | 2 => "dos"
  | _ => "muchos"

#eval countWord 2     -- "dos"
#eval countWord 40    -- "muchos"

def Segment.horizontalSpan (s : Segment) : Float :=
  match s with
  | Segment.mk (Point.mk x1 _) (Point.mk x2 _) => if x1 < x2 then x2 - x1 else x1 - x2

#eval diagonal.horizontalSpan    -- 3.000000

def Shape.isSquare (s : Shape) : Bool :=
  match s with
  | .rectangle w h => w == h
  | _ => false

#eval (Shape.rectangle 2.0 2.0).isSquare    -- true

-- Ejemplo trabajado: figuras con etiqueta y posición

def Shape.perimeter (s : Shape) : Float :=
  match s with
  | .circle r => 2 * 3.14159 * r
  | .rectangle w h => 2 * (w + h)
  | .triangle a b c => a + b + c

def Shape.scale (s : Shape) (k : Float) : Shape :=
  match s with
  | .circle r => .circle (k * r)
  | .rectangle w h => .rectangle (k * w) (k * h)
  | .triangle a b c => .triangle (k * a) (k * b) (k * c)

structure Figure where
  label : String
  position : Point
  shape : Shape
deriving Repr

def Figure.describe (f : Figure) : String :=
  s!"{f.label}: {f.shape.name} en ({f.position.x}, {f.position.y}), área {f.shape.area}"

def Figure.enlarge (f : Figure) (k : Float) : Figure :=
  { f with shape := f.shape.scale k }

def Figure.moveTo (f : Figure) (p : Point) : Figure :=
  { f with position := p }

def mainSail : Figure := { label := "vela mayor", position := origin, shape := sail }

#eval mainSail.describe
-- "vela mayor: triángulo en (0.000000, 0.000000), área 6.000000"
#eval (mainSail.enlarge 2.0).shape
-- Shape.triangle 6.000000 8.000000 10.000000
#eval ((mainSail.enlarge 2.0).moveTo corner).describe
-- "vela mayor: triángulo en (3.000000, 4.000000), área 24.000000"
#eval mainSail.shape.perimeter    -- 12.000000

-- --- 8.5 Tipos recursivos ---

inductive MyList where
  | nil
  | cons (head : Nat) (tail : MyList)
deriving Repr

def emptyList : MyList := .nil
def oneTwoThree : MyList := .cons 1 (.cons 2 (.cons 3 .nil))

#eval oneTwoThree
-- MyList.cons 1 (MyList.cons 2 (MyList.cons 3 (MyList.nil)))

def MyList.isEmpty (l : MyList) : Bool :=
  match l with
  | .nil => true
  | .cons _ _ => false

def MyList.headOr (l : MyList) (fallback : Nat) : Nat :=
  match l with
  | .nil => fallback
  | .cons head _ => head

#eval emptyList.isEmpty       -- true
#eval oneTwoThree.headOr 0    -- 1
#eval emptyList.headOr 0      -- 0

inductive Tree where
  | leaf
  | node (left : Tree) (value : Nat) (right : Tree)
deriving Repr

def smallTree : Tree :=
  .node (.node .leaf 1 .leaf) 2 (.node .leaf 3 .leaf)

def Tree.rootOr (t : Tree) (fallback : Nat) : Nat :=
  match t with
  | .leaf => fallback
  | .node _ value _ => value

#eval smallTree.rootOr 0    -- 2
#eval Tree.leaf.rootOr 0    -- 0

def Tree.leftChild (t : Tree) : Tree :=
  match t with
  | .leaf => .leaf
  | .node left _ _ => left

#eval smallTree.leftChild
-- Tree.node (Tree.leaf) 1 (Tree.leaf)

-- Un adelanto del capítulo 9: una función recursiva.
def MyList.length (l : MyList) : Nat :=
  match l with
  | .nil => 0
  | .cons _ tail => 1 + tail.length

#eval oneTwoThree.length    -- 3

#print Nat
-- inductive Nat : Type
-- number of parameters: 0
-- constructors:
-- Nat.zero : Nat
-- Nat.succ : Nat → Nat

#eval Nat.succ (Nat.succ Nat.zero)    -- 2

-- ERROR ESPERADO (Lean 4.36.0):
--   Pruebas.lean:1:0: error: (kernel) arg #1 of 'Bad.mk' has a non positive occurrence of the datatypes being declared
--
-- inductive Bad where
--   | mk (f : Bad → Nat)

-- --- 8.6 deriving ---

structure Celsius where
  degrees : Float

structure Reading where
  place : String
  temperature : Celsius

def soria : Reading := { place := "Soria", temperature := { degrees := -3.5 } }

#eval soria.temperature    -- { degrees := -3.500000 }

-- ERROR ESPERADO (Lean 4.36.0):
--   Pruebas.lean:10:0: error: could not synthesize a `Repr` or `ToString` instance for type
--     Reading
--
-- #eval soria

-- ERROR ESPERADO (Lean 4.36.0):
--   Pruebas.lean:10:6: error(lean.synthInstanceFailed): failed to synthesize instance of type class
--     BEq Celsius
--
--   Hint: Adding the command `deriving instance BEq for Celsius` may allow Lean to derive the missing instance.
--
-- #eval soria.temperature == soria.temperature

deriving instance Repr, BEq for Celsius

#eval soria.temperature == soria.temperature    -- true
#eval soria
-- { place := "Soria", temperature := { degrees := -3.500000 } }

inductive Suit where
  | clubs
  | diamonds
  | hearts
  | spades
deriving Repr, BEq

structure Card where
  rank : Nat
  suit : Suit
deriving Repr, BEq

def aceOfSpades : Card := { rank := 1, suit := .spades }

#eval aceOfSpades == { rank := 1, suit := .spades }    -- true
#eval aceOfSpades == { aceOfSpades with rank := 2 }    -- false
#eval aceOfSpades.suit != Suit.hearts                  -- true

def Suit.isRed (s : Suit) : Bool :=
  s == .diamonds || s == .hearts

#eval aceOfSpades.suit.isRed    -- false

-- --- 8.7 Lectura lógica de los datos ---

structure NatAndString where
  number : Nat
  text : String
deriving Repr

inductive NatOrString where
  | left (number : Nat)
  | right (text : String)
deriving Repr

inductive Impossible where

#print Impossible
-- inductive Impossible : Type
-- number of parameters: 0
-- constructors:

def Impossible.toNat (i : Impossible) : Nat :=
  nomatch i

#check (Impossible.toNat)    -- Impossible.toNat : Impossible → Nat
