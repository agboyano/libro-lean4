-- Capítulo 9 — Recursión y totalidad
-- Comprobar con:  lake build   (desde la carpeta codigo/)
--            o:   lake lean Cap09.lean   (para ver la salida de #eval, #check y #print)
-- Requiere la toolchain leanprover/lean4:v4.36.0 (archivo lean-toolchain).
--
-- Los bloques que fallan a propósito van comentados, tras la marca
-- ERROR ESPERADO y el mensaje real del compilador.

-- --- Tipos del capítulo 8 que este capítulo usa (repetidos aquí) ---

inductive MyList where
  | nil
  | cons (head : Nat) (tail : MyList)
deriving Repr

inductive Tree where
  | leaf
  | node (left : Tree) (value : Nat) (right : Tree)
deriving Repr

inductive Impossible where

def oneTwoThree : MyList := .cons 1 (.cons 2 (.cons 3 .nil))

-- --- 9.1 Recursión estructural ---

def factorial (n : Nat) : Nat :=
  match n with
  | .zero => 1
  | .succ k => (k + 1) * factorial k

#eval factorial 5     -- 120
#eval factorial 25    -- 15511210043330985984000000

-- La misma función, con la escritura habitual de los patrones.
def factorial' (n : Nat) : Nat :=
  match n with
  | 0 => 1
  | k + 1 => (k + 1) * factorial' k

#eval factorial' 5    -- 120

def sumTo : Nat → Nat
  | 0 => 0
  | n + 1 => (n + 1) + sumTo n

#eval sumTo 100    -- 5050

def power (base : Nat) : Nat → Nat
  | 0 => 1
  | n + 1 => base * power base n

#eval power 2 10    -- 1024
#check (power)      -- power : Nat → Nat → Nat

#check power 2         -- power 2 : Nat → Nat
#eval (power 2) 10     -- 1024

def fib : Nat → Nat
  | 0 => 0
  | 1 => 1
  | n + 2 => fib n + fib (n + 1)

#eval fib 20    -- 6765

-- ERROR ESPERADO (Lean 4.36.0):
--   Pruebas.lean:2:2: error: Missing cases:
--   (Nat.succ Nat.zero)
--
-- def half : Nat → Nat
--   | 0 => 0
--   | n + 2 => 1 + half n

def half : Nat → Nat
  | 0 => 0
  | 1 => 0
  | n + 2 => 1 + half n

#eval half 6    -- 3
#eval half 7    -- 3

mutual
  def isEven : Nat → Bool
    | 0 => true
    | n + 1 => isOdd n

  def isOdd : Nat → Bool
    | 0 => false
    | n + 1 => isEven n
end

#eval isEven 10    -- true
#eval isOdd 10     -- false

-- --- 9.2 Listas y árboles; acumuladores y recursión de cola ---

def MyList.length (l : MyList) : Nat :=
  match l with
  | .nil => 0
  | .cons _ tail => 1 + tail.length

#eval oneTwoThree.length    -- 3

def MyList.sum : MyList → Nat
  | .nil => 0
  | .cons head tail => head + tail.sum

#eval oneTwoThree.sum    -- 6

def MyList.append : MyList → MyList → MyList
  | .nil, other => other
  | .cons head tail, other => .cons head (tail.append other)

#eval oneTwoThree.append (.cons 4 .nil)
-- MyList.cons 1 (MyList.cons 2 (MyList.cons 3 (MyList.cons 4 (MyList.nil))))

def Tree.size : Tree → Nat
  | .leaf => 0
  | .node left _ right => left.size + 1 + right.size

def Tree.toList : Tree → MyList
  | .leaf => .nil
  | .node left value right => left.toList.append (.cons value right.toList)

def smallTree : Tree :=
  .node (.node .leaf 1 .leaf) 2 (.node .leaf 3 .leaf)

#eval smallTree.size      -- 3
#eval smallTree.toList
-- MyList.cons 1 (MyList.cons 2 (MyList.cons 3 (MyList.nil)))

def Tree.insert (t : Tree) (x : Nat) : Tree :=
  match t with
  | .leaf => .node .leaf x .leaf
  | .node left value right =>
    if x < value then .node (left.insert x) value right
    else .node left value (right.insert x)

def MyList.toTree : MyList → Tree
  | .nil => .leaf
  | .cons head tail => tail.toTree.insert head

def MyList.sort (l : MyList) : MyList :=
  l.toTree.toList

def unsorted : MyList := .cons 3 (.cons 1 (.cons 4 (.cons 1 (.cons 5 .nil))))

#eval unsorted.toTree.size    -- 5
#eval unsorted.sort
-- MyList.cons 1 (MyList.cons 1 (MyList.cons 3 (MyList.cons 4 (MyList.cons 5 (MyList.nil)))))

def sumToAcc (n : Nat) : Nat :=
  go n 0
where
  go : Nat → Nat → Nat
    | 0, acc => acc
    | k + 1, acc => go k (acc + (k + 1))

#eval sumToAcc 100         -- 5050
#eval sumTo 100000         -- 5000050000
#eval sumToAcc 10000000    -- 50000005000000

-- ERROR ESPERADO (Lean 4.36.0): el proceso `lean` se interrumpe. El mensaje empieza así
-- y sigue con una traza de más de un millón de líneas `sumTo`:
--   libc++abi: terminating due to uncaught exception of type lean::throwable: deep recursion was detected at 'interpreter' (potential solution: increase elaboration stack size using the `lean --tstack` flag).
--
-- #eval sumTo 10000000

def MyList.reverseSlow : MyList → MyList
  | .nil => .nil
  | .cons head tail => tail.reverseSlow.append (.cons head .nil)

def MyList.reverse (l : MyList) : MyList :=
  go l .nil
where
  go : MyList → MyList → MyList
    | .nil, acc => acc
    | .cons head tail, acc => go tail (.cons head acc)

#eval oneTwoThree.reverseSlow
-- MyList.cons 3 (MyList.cons 2 (MyList.cons 1 (MyList.nil)))
#eval oneTwoThree.reverse
-- MyList.cons 3 (MyList.cons 2 (MyList.cons 1 (MyList.nil)))

-- --- 9.3 Qué pasaría sin totalidad ---

-- ERROR ESPERADO (Lean 4.36.0):
--   Pruebas.lean:1:4: error: fail to show termination for
--     loop
--   with errors
--   failed to infer structural recursion:
--   Not considering parameter n of loop:
--     it is unchanged in the recursive calls
--   no parameters suitable for structural recursion
--
--   well-founded recursion cannot be used, `loop` does not take any (non-fixed) arguments
--
-- def loop (n : Nat) : Nat := loop n + 1

-- ERROR ESPERADO (Lean 4.36.0):
--   Pruebas.lean:3:4: error: fail to show termination for
--     anything
--   with errors
--   failed to infer structural recursion:
--   Not considering parameter n of anything:
--     it is unchanged in the recursive calls
--   no parameters suitable for structural recursion
--
--   well-founded recursion cannot be used, `anything` does not take any (non-fixed) arguments
--
-- def anything (n : Nat) : Impossible := anything n

def Impossible.toTree (i : Impossible) : Tree :=
  nomatch i

inductive Coin where
  | heads
  | tails
deriving Repr

-- ERROR ESPERADO (Lean 4.36.0):
--   Pruebas.lean:8:40: error: Missing cases:
--   Coin.heads
--   Coin.tails
--
-- def fromCoin (c : Coin) : Impossible := nomatch c

#eval 7 / 0    -- 0
#eval 7 % 0    -- 7

-- --- 9.4 Cuando la recursión no es estructural: `termination_by` ---

def bits (n : Nat) : Nat :=
  if n = 0 then 0 else 1 + bits (n / 2)
termination_by n

#eval bits 5       -- 3
#eval bits 1000    -- 10
#eval bits 0       -- 0

-- ERROR ESPERADO (Lean 4.36.0):
--   Pruebas.lean:2:28: error: failed to prove termination, possible solutions:
--     - Use `have`-expressions to prove the remaining goals
--     - Use `termination_by` to specify a different well-founded relation
--     - Use `decreasing_by` to specify your own tactic for discharging this kind of goal
--   n : Nat
--   h✝ : ¬(n == 0) = true
--   ⊢ n / 2 < n
--
-- def bitsBool (n : Nat) : Nat :=
--   if n == 0 then 0 else 1 + bitsBool (n / 2)
-- termination_by n

def gcdSub (a b : Nat) : Nat :=
  if a = 0 then b
  else if b = 0 then a
  else if a < b then gcdSub a (b - a)
  else gcdSub (a - b) b
termination_by a + b

#eval gcdSub 12 18    -- 6
#eval gcdSub 17 5     -- 1
#eval gcdSub 0 9      -- 9

def divide (n d : Nat) : Nat :=
  if d = 0 then 0
  else if n < d then 0
  else 1 + divide (n - d) d
termination_by n

#eval divide 17 5    -- 3
#eval divide 7 0     -- 0

def search (f : Nat → Nat) (target lo hi : Nat) : Nat :=
  if lo < hi then
    let mid := (lo + hi) / 2
    if f mid < target then search f target (mid + 1) hi
    else search f target lo mid
  else lo
termination_by hi - lo

#eval search (fun x => x * x) 50 0 50                -- 8
#eval search (fun x => x * x * x) (10 ^ 18) 0 (10 ^ 18)    -- 1000000

def countFrom (lo hi : Nat) : Nat :=
  if lo < hi then 1 + countFrom (lo + 1) hi else 0

#eval countFrom 3 10    -- 7

-- ERROR ESPERADO (Lean 4.36.0):
--   Pruebas.lean:2:23: error: failed to prove termination, possible solutions:
--     - Use `have`-expressions to prove the remaining goals
--     - Use `termination_by` to specify a different well-founded relation
--     - Use `decreasing_by` to specify your own tactic for discharging this kind of goal
--   a b : Nat
--   h✝ : ¬b = 0
--   ⊢ a % b < b
--
-- def gcdMod (a b : Nat) : Nat :=
--   if b = 0 then a else gcdMod b (a % b)
-- termination_by b

#eval Nat.gcd 12 18    -- 6

-- ERROR ESPERADO (Lean 4.36.0):
--   Pruebas.lean:2:22: error: failed to prove termination, possible solutions:
--     - Use `have`-expressions to prove the remaining goals
--     - Use `termination_by` to specify a different well-founded relation
--     - Use `decreasing_by` to specify your own tactic for discharging this kind of goal
--   n : Nat
--   h✝ : ¬n = 0
--   ⊢ n + 1 < n
--
-- def grow (n : Nat) : Nat :=
--   if n = 0 then 0 else grow (n + 1)
-- termination_by n

-- --- 9.5 `partial`: la vía de escape y su precio ---

-- ERROR ESPERADO (Lean 4.36.0); el mensaje empieza como los anteriores
-- (`Pruebas.lean:4:11: error: failed to prove termination, possible solutions:` y tres sugerencias) y acaba así:
--   n : Nat
--   h✝¹ : ¬n ≤ 1
--   h✝ : ¬n % 2 = 0
--   ⊢ 3 * n + 1 < n
--
-- def collatz (n : Nat) : Nat :=
--   if n ≤ 1 then 0
--   else if n % 2 = 0 then 1 + collatz (n / 2)
--   else 1 + collatz (3 * n + 1)
-- termination_by n

partial def collatzSteps (n : Nat) : Nat :=
  if n ≤ 1 then 0
  else if n % 2 = 0 then 1 + collatzSteps (n / 2)
  else 1 + collatzSteps (3 * n + 1)

#eval collatzSteps 6     -- 8
#eval collatzSteps 27    -- 111

#print collatzSteps
-- opaque collatzSteps : Nat → Nat

partial def loop (n : Nat) : Nat := loop n + 1

-- ERROR ESPERADO (Lean 4.36.0); tras estas líneas, el mensaje enumera lo que Lean ha intentado:
--   Pruebas.lean:3:0: error: failed to compile 'partial' definition `anything`, could not prove that the type
--     Nat → Impossible
--   is nonempty.
--
-- partial def anything (n : Nat) : Impossible := anything n

def collatzFuel : Nat → Nat → Nat
  | 0, _ => 0
  | fuel + 1, n =>
    if n ≤ 1 then 0
    else if n % 2 = 0 then 1 + collatzFuel fuel (n / 2)
    else 1 + collatzFuel fuel (3 * n + 1)

#eval collatzFuel 1000 27    -- 111
#eval collatzFuel 50 27      -- 50
