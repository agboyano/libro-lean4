-- Capítulo 9 — Ejercicios
-- Cada `sorry` es un hueco que debes sustituir por una expresión. Mientras
-- queden huecos, `lake build` y `lake lean Cap09_Ejercicios.lean` muestran el aviso
--   warning: declaration uses `sorry`
-- por cada definición incompleta. Las órdenes `#eval` de comprobación están
-- comentadas porque Lean se niega a evaluar una definición con `sorry`:
-- quita los guiones cuando hayas rellenado el hueco.
-- Puedes cambiar la cabecera de una definición para escribirla por ecuaciones:
--   def powerOfTwo : Nat → Nat
--     | 0 => …
--     | n + 1 => …
-- El archivo repite los tipos y las funciones del capítulo que los ejercicios necesitan.

inductive MyList where
  | nil
  | cons (head : Nat) (tail : MyList)
deriving Repr

inductive Tree where
  | leaf
  | node (left : Tree) (value : Nat) (right : Tree)
deriving Repr

def oneTwoThree : MyList := .cons 1 (.cons 2 (.cons 3 .nil))

def smallTree : Tree :=
  .node (.node .leaf 1 .leaf) 2 (.node .leaf 3 .leaf)

def MyList.append : MyList → MyList → MyList
  | .nil, other => other
  | .cons head tail, other => .cons head (tail.append other)

def Tree.toList : Tree → MyList
  | .leaf => .nil
  | .node left value right => left.toList.append (.cons value right.toList)

def Tree.insert (t : Tree) (x : Nat) : Tree :=
  match t with
  | .leaf => .node .leaf x .leaf
  | .node left value right =>
    if x < value then .node (left.insert x) value right
    else .node left value (right.insert x)

-- Ejercicio 9.1

-- 2 elevado a `n`, sin usar `^`.
def powerOfTwo (n : Nat) : Nat := sorry

-- La suma de los `n` primeros impares: 1 + 3 + 5 + …
def sumOdds (n : Nat) : Nat := sorry

-- ¿Es `n` múltiplo de 3? Sin usar `%`: resta de tres en tres con un patrón.
def isMultipleOfThree (n : Nat) : Bool := sorry

-- #eval powerOfTwo 10           -- 1024
-- #eval sumOdds 5               -- 25
-- #eval sumOdds 12              -- 144
-- #eval isMultipleOfThree 21    -- true
-- #eval isMultipleOfThree 22    -- false

-- Ejercicio 9.2

-- El mayor elemento, o 0 si la lista está vacía. Usa `max`.
def MyList.maximum (l : MyList) : Nat := sorry

-- ¿Está `x` en la lista?
def MyList.contains (l : MyList) (x : Nat) : Bool := sorry

-- La lista con cada elemento multiplicado por 2.
def MyList.doubleAll (l : MyList) : MyList := sorry

-- #eval oneTwoThree.maximum       -- 3
-- #eval MyList.nil.maximum        -- 0
-- #eval oneTwoThree.contains 2    -- true
-- #eval oneTwoThree.contains 7    -- false
-- #eval oneTwoThree.doubleAll
-- -- MyList.cons 2 (MyList.cons 4 (MyList.cons 6 (MyList.nil)))

-- Ejercicio 9.3

def Tree.depth (t : Tree) : Nat := sorry

-- El árbol reflejado: en cada nodo, izquierda y derecha intercambiadas.
def Tree.mirror (t : Tree) : Tree := sorry

def Tree.contains (t : Tree) (x : Nat) : Bool := sorry

-- #eval smallTree.depth            -- 2
-- #eval Tree.leaf.depth            -- 0
-- #eval smallTree.mirror.toList
-- -- MyList.cons 3 (MyList.cons 2 (MyList.cons 1 (MyList.nil)))
-- #eval smallTree.contains 3       -- true
-- #eval smallTree.contains 4       -- false

-- Ejercicio 9.4
-- Las cinco definiciones están comentadas: predice primero y quita después
-- los guiones de una en una.

-- def r1 : Nat → Nat
--   | 0 => 1
--   | 1 => 1
--   | n + 2 => r1 n + r1 (n + 1)

-- def r2 : Nat → Nat
--   | 0 => 0
--   | n + 1 => r2 (n + 1)

-- def r3 : Nat → Nat
--   | 0 => 0
--   | n + 1 => r3 (n / 2) + 1

-- def r4 (n : Nat) : Nat :=
--   if n = 0 then 0 else r4 (n - 1) + 1

-- def r5 : MyList → Nat
--   | .nil => 0
--   | .cons head tail => head + r5 (.cons head tail)

-- Ejercicio 9.5

def factorialAcc (n : Nat) : Nat := sorry

def MyList.sumAcc (l : MyList) : Nat := sorry

def fibFast (n : Nat) : Nat := sorry

-- #eval factorialAcc 5        -- 120
-- #eval oneTwoThree.sumAcc    -- 6
-- #eval fibFast 20            -- 6765
-- #eval fibFast 90            -- 2880067194370816120

-- Ejercicio 9.6
-- El bucle de Python del enunciado está en cap09_ejercicios.py.

def countDigits (n : Nat) : Nat := sorry

-- La suma de las cifras decimales de `n`.
def digitSum (n : Nat) : Nat := sorry

-- La suma de los naturales desde `lo` hasta `hi - 1`.
def sumRange (lo hi : Nat) : Nat := sorry

-- #eval countDigits 12345    -- 5
-- #eval countDigits 0        -- 0
-- #eval digitSum 12345       -- 15
-- #eval sumRange 3 6         -- 12
-- #eval sumRange 6 3         -- 0

-- Ejercicio 9.7: no pide código.

-- Ejercicio 9.8

def Tree.build (lo hi : Nat) : Tree := sorry

-- #eval Tree.build 0 3
-- -- Tree.node (Tree.node (Tree.leaf) 0 (Tree.leaf)) 1 (Tree.node (Tree.leaf) 2 (Tree.leaf))
-- #eval (Tree.build 0 3).toList
-- -- MyList.cons 0 (MyList.cons 1 (MyList.cons 2 (MyList.nil)))
-- #eval (Tree.build 0 1000).depth    -- 10
-- #eval (Tree.build 5 5).depth       -- 0

def chain : Nat → Tree
  | 0 => .leaf
  | n + 1 => (chain n).insert n

-- #eval (chain 1000).depth
