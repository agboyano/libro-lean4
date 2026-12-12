-- Capítulo 12 — Soluciones de los ejercicios
-- Comprobar con:  lake lean Cap12_Soluciones.lean   (desde la carpeta codigo/)
-- La solución del ejercicio 12.8 es un programa: está en `cap12-pedidos/Sumar.lean`.

-- --- Ejercicio 12.1 ---

#eval some 3 >>= fun x => some (x + 1)                          -- some 4
#eval (none : Option Nat) >>= fun x => some (x + 1)             -- none
#eval some 3 >>= fun _ => (none : Option Nat)                   -- none
#eval (· * 2) <$> [1, 2, 3]                                     -- [2, 4, 6]
#eval (· * 2) <$> some 4                                        -- some 8
#eval String.length <$> (Except.error 7 : Except Nat String)    -- Except.error 7
#eval (pure 5 : Except String Nat)                              -- Except.ok 5
#eval ["1", "2"].mapM String.toNat?                             -- some [1, 2]
#eval ["1", "x"].mapM String.toNat?                             -- none

#eval (do
  let x ← some 1
  let y ← none
  return x + y : Option Nat)
-- none

-- --- Ejercicio 12.2 ---

def addTextsBind (a b : String) : Option Nat :=
  a.toNat? >>= fun x =>
  b.toNat? >>= fun y =>
  some (x + y)

def addTextsDo (a b : String) : Option Nat := do
  let x ← a.toNat?
  let y ← b.toNat?
  return x + y

def sumOfThreeBind (l : List Nat) : Option Nat :=
  l[0]? >>= fun a =>
  l[1]? >>= fun b =>
  l[2]? >>= fun c =>
  pure (a + b + c)

#eval addTextsBind "20" "22"         -- some 42
#eval addTextsBind "20" "veintidós"  -- none
#eval addTextsDo "20" "22"           -- some 42
#eval addTextsDo "" "22"             -- none
#eval sumOfThreeBind [1, 2, 3, 4]    -- some 6
#eval sumOfThreeBind [1, 2]          -- none

-- --- Ejercicio 12.3 ---

inductive TimeError where
  | badFormat (text : String)
  | badNumber (text : String)
  | outOfRange (field : String) (value : Nat)
deriving Repr

def parseField (field text : String) (limit : Nat) : Except TimeError Nat := do
  match text.toNat? with
  | none => throw (.badNumber text)
  | some value =>
    if value < limit then return value else throw (.outOfRange field value)

def parseTime (text : String) : Except TimeError (Nat × Nat) := do
  match text.splitOn ":" with
  | [hoursText, minutesText] =>
    let hours ← parseField "hora" hoursText 24
    let minutes ← parseField "minuto" minutesText 60
    return (hours, minutes)
  | _ => throw (.badFormat text)

def minutesBetween (start finish : String) : Except TimeError Nat := do
  let (h1, m1) ← parseTime start
  let (h2, m2) ← parseTime finish
  return (60 * h2 + m2) - (60 * h1 + m1)

#eval parseTime "07:45"                 -- Except.ok (7, 45)
#eval parseTime "7h45"                  -- Except.error (TimeError.badFormat "7h45")
#eval parseTime "07:xx"                 -- Except.error (TimeError.badNumber "xx")
#eval parseTime "25:00"                 -- Except.error (TimeError.outOfRange "hora" 25)
#eval parseTime "12:60"                 -- Except.error (TimeError.outOfRange "minuto" 60)
#eval minutesBetween "07:45" "09:15"    -- Except.ok 90
#eval minutesBetween "07:45" "9.15"     -- Except.error (TimeError.badFormat "9.15")
#eval minutesBetween "09:15" "07:45"    -- Except.ok 0

instance : ToString TimeError where
  toString
    | .badFormat text => s!"«{text}» no tiene la forma HH:MM"
    | .badNumber text => s!"«{text}» no es un número"
    | .outOfRange field value => s!"{value} no vale como {field}"

def describeTime (text : String) : String :=
  match parseTime text with
  | .ok (hours, minutes) => s!"las {hours} y {minutes}"
  | .error e => s!"error: {e}"

#eval describeTime "07:45"    -- "las 7 y 45"
#eval describeTime "25:00"    -- "error: 25 no vale como hora"

-- --- Ejercicio 12.4 ---

inductive Tree (α : Type) where
  | leaf
  | node (left : Tree α) (value : α) (right : Tree α)
deriving Repr

def wordTree : Tree String := .node (.node .leaf "a" .leaf) "b" .leaf

def Tree.map {α β : Type} (f : α → β) : Tree α → Tree β
  | .leaf => .leaf
  | .node left value right => .node (left.map f) (f value) (right.map f)

instance : Functor Tree where
  map := Tree.map

#eval String.length <$> wordTree
-- Tree.node (Tree.node (Tree.leaf) 1 (Tree.leaf)) 1 (Tree.leaf)

structure Logged (α : Type) where
  log : List String
  value : α
deriving Repr

instance : Monad Logged where
  pure x := { log := [], value := x }
  bind step next :=
    let result := next step.value
    { log := step.log ++ result.log, value := result.value }

def note (message : String) : Logged Unit := { log := [message], value := () }

def halve (n : Nat) : Logged Nat := do
  note s!"mitad de {n}"
  return n / 2

def quarterPlusHalf (n : Nat) : Logged Nat := do
  let a ← halve n
  let b ← halve a
  return a + b

#eval quarterPlusHalf 20
-- { log := ["mitad de 20", "mitad de 10"], value := 15 }
#eval (· + 1) <$> halve 10
-- { log := ["mitad de 10"], value := 6 }

-- --- Ejercicio 12.5 ---

def digitsToNat (s : String) : Option Nat := Id.run do
  if s.isEmpty then
    return none
  let mut n := 0
  for c in s.toList do
    if !c.isDigit then
      return none
    n := 10 * n + (c.toNat - '0'.toNat)
  return some n

def runningTotals (a : Array Nat) : Array Nat := Id.run do
  let mut sum := 0
  let mut totals := #[]
  for x in a do
    sum := sum + x
    totals := totals.push sum
  return totals

#eval digitsToNat "2026"            -- some 2026
#eval digitsToNat "20x6"            -- none
#eval digitsToNat ""                -- none
#eval digitsToNat "1_000"           -- none
#eval runningTotals #[1, 2, 3, 4]   -- #[1, 3, 6, 10]
#eval runningTotals #[]             -- #[]

#eval "1_000".toNat?                -- some 1000

-- --- Ejercicio 12.6 ---

def sumAll {m : Type → Type} [Monad m] {α : Type} (f : α → m Nat) (l : List α) : m Nat := do
  let mut total := 0
  for x in l do
    let n ← f x
    total := total + n
  return total

def announceLength (s : String) : IO Nat := do
  IO.println s
  return s.length

#eval sumAll String.toNat? ["1", "2", "3"]    -- some 6
#eval sumAll String.toNat? ["1", "dos"]       -- none
#eval sumAll announceLength ["sol", "luna"]
-- sol
-- luna
-- 7
#eval Id.run (sumAll (fun (n : Nat) => pure (n * n)) [1, 2, 3])    -- 14

-- --- Ejercicio 12.7 ---

def step (n : Nat) : IO Nat := do
  IO.println s!"paso {n}"
  return n + 1

#eval do
  let a := step 1
  let b ← step 10
  let c ← a
  let d ← a
  IO.println s!"{b} {c} {d}"
-- paso 10
-- paso 1
-- paso 1
-- 11 2 2

def countdown : Nat → IO Unit
  | 0 => IO.println "¡Despegue!"
  | n + 1 => do
    IO.println (n + 1)
    countdown n

def printTable (n : Nat) : IO Unit := do
  for i in List.range 10 do
    IO.println s!"{n} × {i + 1} = {n * (i + 1)}"

#eval countdown 3
-- 3
-- 2
-- 1
-- ¡Despegue!
#eval printTable 7
-- 7 × 1 = 7
-- 7 × 2 = 14
-- 7 × 3 = 21
-- 7 × 4 = 28
-- 7 × 5 = 35
-- 7 × 6 = 42
-- 7 × 7 = 49
-- 7 × 8 = 56
-- 7 × 9 = 63
-- 7 × 10 = 70
