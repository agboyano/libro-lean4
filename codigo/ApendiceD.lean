-- Apéndice D — Chuleta de Lean como lenguaje (lado Lean)
-- Comprobar con:  lake build   o   lake lean ApendiceD.lean   (desde codigo/)
-- Requiere la toolchain leanprover/lean4:v4.36.0. No importa nada.

namespace ApD

-- --- D.1 Definiciones y funciones ---

def limit : Nat := 100

def add (a b : Nat) : Nat := a + b

def increment : Nat → Nat := fun n => n + 1

def addThree : Nat → Nat := add 3

#eval addThree 4    -- 7

-- --- D.2 Definiciones locales y condicionales ---

def hypotenuseSquared (a b : Nat) : Nat :=
  let a2 := a * a
  let b2 := b * b
  a2 + b2

def sign (n : Int) : String :=
  if n < 0 then "negativo" else if n = 0 then "cero" else "positivo"

-- --- D.3 Estructuras ---

structure Point where
  x : Float
  y : Float
deriving Repr

def origin : Point := { x := 0.0, y := 0.0 }
def moved : Point := { origin with x := 3.0 }

#eval moved.x    -- 3.000000

-- --- D.4 Tipos suma y coincidencia de patrones ---

inductive Shape where
  | circle (radius : Float)
  | rectangle (width height : Float)

def area (s : Shape) : Float :=
  match s with
  | .circle radius => 3.14159 * radius * radius
  | .rectangle width height => width * height

-- --- D.5 Recursión ---

def factorial : Nat → Nat
  | 0 => 1
  | n + 1 => (n + 1) * factorial n

#eval factorial 5    -- 120

-- --- D.6 Genéricos ---

def swap {α β : Type} (p : α × β) : β × α := (p.2, p.1)

-- --- D.7 Valores que pueden faltar ---

def first {α : Type} (xs : List α) : Option α :=
  match xs with
  | [] => none
  | x :: _ => some x

def firstOr {α : Type} (xs : List α) (fallback : α) : α :=
  match first xs with
  | none => fallback
  | some x => x

-- --- D.8 Listas y funciones de orden superior ---

def numbers : List Nat := [1, 2, 3, 4]
def doubled : List Nat := numbers.map (2 * ·)
def evens : List Nat := numbers.filter (· % 2 == 0)
def total : Nat := numbers.foldl (· + ·) 0

#eval doubled    -- [2, 4, 6, 8]
#eval evens      -- [2, 4]
#eval total      -- 10

-- --- D.9 Clases de tipos ---

class Describable (α : Type) where
  describe : α → String

structure Dog where
  name : String

instance : Describable Dog where
  describe d := s!"perro {d.name}"

def announce {α : Type} [Describable α] (x : α) : String :=
  "Aquí hay un " ++ Describable.describe x

#eval announce (Dog.mk "Laika")    -- "Aquí hay un perro Laika"

-- --- D.10 Efectos ---

def main : IO Unit := do
  let stdin ← IO.getStdin
  let name ← stdin.getLine
  IO.println s!"Hola, {name.trimAscii}"

-- --- D.11 Lo que no tiene equivalente ---

theorem add_comm' (a b : Nat) : add a b = add b a := Nat.add_comm a b

def safeHead {α : Type} (xs : List α) (h : xs ≠ []) : α :=
  match xs, h with
  | x :: _, _ => x

#eval safeHead [1, 2, 3] (by decide)    -- 1

-- --- Apéndice E.8: el mismo enunciado, con y sin Unicode ---

example (p q : Prop) : p ∧ q → q ∧ p := fun h => ⟨h.2, h.1⟩

example (p q : Prop) : p /\ q -> q /\ p := fun h => And.intro h.2 h.1

end ApD
