-- Capítulo 9 — Soluciones de los ejercicios
-- Comprobar con:  lake lean Cap09_Soluciones.lean   (desde la carpeta codigo/)
-- Requiere la toolchain leanprover/lean4:v4.36.0.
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

-- Ejercicio 9.1

def powerOfTwo : Nat → Nat
  | 0 => 1
  | n + 1 => 2 * powerOfTwo n

def sumOdds : Nat → Nat
  | 0 => 0
  | n + 1 => sumOdds n + (2 * n + 1)

def isMultipleOfThree : Nat → Bool
  | 0 => true
  | 1 => false
  | 2 => false
  | n + 3 => isMultipleOfThree n

#eval powerOfTwo 10           -- 1024
#eval sumOdds 5               -- 25
#eval sumOdds 12              -- 144
#eval isMultipleOfThree 21    -- true
#eval isMultipleOfThree 22    -- false

-- ERROR ESPERADO (Lean 4.36.0), si se olvidan las alternativas `1` y `2`:
--   Pruebas.lean:2:2: error: Missing cases:
--   (Nat.succ Nat.zero)
--   (Nat.succ (Nat.succ Nat.zero))
--
-- def isMultipleOfThree : Nat → Bool
--   | 0 => true
--   | n + 3 => isMultipleOfThree n

-- Ejercicio 9.2

def MyList.maximum : MyList → Nat
  | .nil => 0
  | .cons head tail => max head tail.maximum

def MyList.contains (l : MyList) (x : Nat) : Bool :=
  match l with
  | .nil => false
  | .cons head tail => head == x || tail.contains x

def MyList.doubleAll : MyList → MyList
  | .nil => .nil
  | .cons head tail => .cons (2 * head) tail.doubleAll

#eval oneTwoThree.maximum       -- 3
#eval MyList.nil.maximum        -- 0
#eval oneTwoThree.contains 2    -- true
#eval oneTwoThree.contains 7    -- false
#eval oneTwoThree.doubleAll
-- MyList.cons 2 (MyList.cons 4 (MyList.cons 6 (MyList.nil)))

-- Ejercicio 9.3

def Tree.depth : Tree → Nat
  | .leaf => 0
  | .node left _ right => 1 + max left.depth right.depth

def Tree.mirror : Tree → Tree
  | .leaf => .leaf
  | .node left value right => .node right.mirror value left.mirror

def Tree.contains (t : Tree) (x : Nat) : Bool :=
  match t with
  | .leaf => false
  | .node left value right =>
    if x == value then true
    else if x < value then left.contains x
    else right.contains x

#eval smallTree.depth            -- 2
#eval Tree.leaf.depth            -- 0
#eval smallTree.mirror.toList
-- MyList.cons 3 (MyList.cons 2 (MyList.cons 1 (MyList.nil)))
#eval smallTree.contains 3       -- true
#eval smallTree.contains 4       -- false
#eval smallTree.mirror.contains 1    -- false (el árbol reflejado no es de búsqueda)

-- Ejercicio 9.4

def r1 : Nat → Nat
  | 0 => 1
  | 1 => 1
  | n + 2 => r1 n + r1 (n + 1)

-- ERROR ESPERADO (Lean 4.36.0); el mensaje acaba así:
--   n : Nat
--   ⊢ False
--
-- def r2 : Nat → Nat
--   | 0 => 0
--   | n + 1 => r2 (n + 1)

def r3 : Nat → Nat
  | 0 => 0
  | n + 1 => r3 (n / 2) + 1

def r4 (n : Nat) : Nat :=
  if n = 0 then 0 else r4 (n - 1) + 1

-- ERROR ESPERADO (Lean 4.36.0); el mensaje acaba así:
--   head : Nat
--   tail : MyList
--   ⊢ False
--
-- def r5 : MyList → Nat
--   | .nil => 0
--   | .cons head tail => head + r5 (.cons head tail)

#eval r1 10    -- 89
#eval r3 1000  -- 9
#eval r4 1000  -- 1000

-- Ejercicio 9.5

def factorialAcc (n : Nat) : Nat :=
  go n 1
where
  go : Nat → Nat → Nat
    | 0, acc => acc
    | k + 1, acc => go k (acc * (k + 1))

def MyList.sumAcc (l : MyList) : Nat :=
  go l 0
where
  go : MyList → Nat → Nat
    | .nil, acc => acc
    | .cons head tail, acc => go tail (acc + head)

def fibFast (n : Nat) : Nat :=
  go n 0 1
where
  go : Nat → Nat → Nat → Nat
    | 0, a, _ => a
    | k + 1, a, b => go k b (a + b)

#eval factorialAcc 5        -- 120
#eval oneTwoThree.sumAcc    -- 6
#eval fibFast 20            -- 6765
#eval fibFast 90            -- 2880067194370816120

-- Ejercicio 9.6

def countDigits (n : Nat) : Nat :=
  go n 0
where
  go (n count : Nat) : Nat :=
    if n = 0 then count else go (n / 10) (count + 1)
  termination_by n

def digitSum (n : Nat) : Nat :=
  if n = 0 then 0 else n % 10 + digitSum (n / 10)
termination_by n

def sumRange (lo hi : Nat) : Nat :=
  if lo < hi then lo + sumRange (lo + 1) hi else 0
termination_by hi - lo

#eval countDigits 12345    -- 5
#eval countDigits 0        -- 0
#eval digitSum 12345       -- 15
#eval sumRange 3 6         -- 12
#eval sumRange 6 3         -- 0

-- Ejercicio 9.8

def Tree.build (lo hi : Nat) : Tree :=
  if lo < hi then
    let mid := (lo + hi) / 2
    .node (Tree.build lo mid) mid (Tree.build (mid + 1) hi)
  else .leaf
termination_by hi - lo

#eval Tree.build 0 3
-- Tree.node (Tree.node (Tree.leaf) 0 (Tree.leaf)) 1 (Tree.node (Tree.leaf) 2 (Tree.leaf))
#eval (Tree.build 0 3).toList
-- MyList.cons 0 (MyList.cons 1 (MyList.cons 2 (MyList.nil)))
#eval (Tree.build 0 1000).depth    -- 10
#eval (Tree.build 5 5).depth       -- 0

def Tree.insert (t : Tree) (x : Nat) : Tree :=
  match t with
  | .leaf => .node .leaf x .leaf
  | .node left value right =>
    if x < value then .node (left.insert x) value right
    else .node left value (right.insert x)

def chain : Nat → Tree
  | 0 => .leaf
  | n + 1 => (chain n).insert n

#eval (chain 1000).depth    -- 1000
