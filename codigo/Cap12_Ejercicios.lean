-- Capítulo 12 — Ejercicios
-- Cada `sorry` es un hueco que debes sustituir por una expresión. Mientras
-- queden huecos, `lake build` y `lake lean Cap12_Ejercicios.lean` muestran el aviso
--   warning: declaration uses `sorry`
-- por cada declaración incompleta. Las órdenes `#eval` de comprobación están
-- comentadas porque Lean se niega a evaluar una definición con `sorry`:
-- quita los guiones cuando hayas rellenado el hueco.
-- En una instancia puedes sustituir `:= sorry` por `where` y los campos.
-- El ejercicio 12.8 es un programa: se escribe en el proyecto `Pedidos` de la
-- sección 12.8 (carpeta `cap12-pedidos/`), no en este archivo.

-- --- Ejercicio 12.1 ---

#eval some 3 >>= fun x => some (x + 1)
#eval (none : Option Nat) >>= fun x => some (x + 1)
#eval some 3 >>= fun _ => (none : Option Nat)
#eval (· * 2) <$> [1, 2, 3]
#eval (· * 2) <$> some 4
#eval String.length <$> (Except.error 7 : Except Nat String)
#eval (pure 5 : Except String Nat)
#eval ["1", "2"].mapM String.toNat?
#eval ["1", "x"].mapM String.toNat?

#eval (do
  let x ← some 1
  let y ← none
  return x + y : Option Nat)

-- --- Ejercicio 12.2 ---

def addTexts (a b : String) : Option Nat :=
  match a.toNat? with
  | none => none
  | some x =>
    match b.toNat? with
    | none => none
    | some y => some (x + y)

-- Con `>>=` y `fun`, sin `match` ni `do`.
def addTextsBind (a b : String) : Option Nat := sorry

-- Con `do`.
def addTextsDo (a b : String) : Option Nat := sorry

def sumOfThree (l : List Nat) : Option Nat := do
  let a ← l[0]?
  let b ← l[1]?
  let c ← l[2]?
  return a + b + c

-- La traducción de `sumOfThree`, con `>>=`, `fun` y `pure`.
def sumOfThreeBind (l : List Nat) : Option Nat := sorry

-- #eval addTextsBind "20" "22"         -- some 42
-- #eval addTextsBind "20" "veintidós"  -- none
-- #eval addTextsDo "20" "22"           -- some 42
-- #eval addTextsDo "" "22"             -- none
-- #eval sumOfThreeBind [1, 2, 3, 4]    -- some 6
-- #eval sumOfThreeBind [1, 2]          -- none

-- --- Ejercicio 12.3 ---

inductive TimeError where
  | badFormat (text : String)
  | badNumber (text : String)
  | outOfRange (field : String) (value : Nat)
deriving Repr

-- Un número menor que `limit`, leído de `text`; `field` es "hora" o "minuto".
def parseField (field text : String) (limit : Nat) : Except TimeError Nat := sorry

-- De "07:45", el par (7, 45).
def parseTime (text : String) : Except TimeError (Nat × Nat) := sorry

-- Los minutos que van de una hora a otra del mismo día.
def minutesBetween (start finish : String) : Except TimeError Nat := sorry

-- #eval parseTime "07:45"                 -- Except.ok (7, 45)
-- #eval parseTime "7h45"                  -- Except.error (TimeError.badFormat "7h45")
-- #eval parseTime "07:xx"                 -- Except.error (TimeError.badNumber "xx")
-- #eval parseTime "25:00"                 -- Except.error (TimeError.outOfRange "hora" 25)
-- #eval parseTime "12:60"                 -- Except.error (TimeError.outOfRange "minuto" 60)
-- #eval minutesBetween "07:45" "09:15"    -- Except.ok 90
-- #eval minutesBetween "07:45" "9.15"     -- Except.error (TimeError.badFormat "9.15")

-- --- Ejercicio 12.4 ---

inductive Tree (α : Type) where
  | leaf
  | node (left : Tree α) (value : α) (right : Tree α)
deriving Repr

def wordTree : Tree String := .node (.node .leaf "a" .leaf) "b" .leaf

def Tree.map {α β : Type} (f : α → β) : Tree α → Tree β := sorry

instance : Functor Tree := sorry

-- #eval String.length <$> wordTree
-- -- Tree.node (Tree.node (Tree.leaf) 1 (Tree.leaf)) 1 (Tree.leaf)

structure Logged (α : Type) where
  log : List String
  value : α
deriving Repr

instance : Monad Logged := sorry

def note (message : String) : Logged Unit := { log := [message], value := () }

def halve (n : Nat) : Logged Nat := do
  note s!"mitad de {n}"
  return n / 2

def quarterPlusHalf (n : Nat) : Logged Nat := do
  let a ← halve n
  let b ← halve a
  return a + b

-- #eval quarterPlusHalf 20
-- -- { log := ["mitad de 20", "mitad de 10"], value := 15 }
-- #eval (· + 1) <$> halve 10
-- -- { log := ["mitad de 10"], value := 6 }

-- --- Ejercicio 12.5 ---

-- El número escrito en `s`, si `s` no está vacía y todos sus caracteres son cifras.
def digitsToNat (s : String) : Option Nat := sorry

-- Las sumas parciales: de #[1, 2, 3, 4] se obtiene #[1, 3, 6, 10].
def runningTotals (a : Array Nat) : Array Nat := sorry

-- #eval digitsToNat "2026"            -- some 2026
-- #eval digitsToNat "20x6"            -- none
-- #eval digitsToNat ""                -- none
-- #eval digitsToNat "1_000"           -- none
-- #eval runningTotals #[1, 2, 3, 4]   -- #[1, 3, 6, 10]
-- #eval runningTotals #[]             -- #[]

-- --- Ejercicio 12.6 ---

-- La suma de los números que `f` produce para cada elemento, en cualquier mónada.
def sumAll {m : Type → Type} [Monad m] {α : Type} (f : α → m Nat) (l : List α) : m Nat := sorry

def announceLength (s : String) : IO Nat := do
  IO.println s
  return s.length

-- #eval sumAll String.toNat? ["1", "2", "3"]    -- some 6
-- #eval sumAll String.toNat? ["1", "dos"]       -- none
-- #eval sumAll announceLength ["sol", "luna"]
-- -- sol
-- -- luna
-- -- 7
-- #eval Id.run (sumAll (fun (n : Nat) => pure (n * n)) [1, 2, 3])    -- 14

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

-- Escribe n, n-1, …, 1, cada uno en una línea, y después «¡Despegue!».
def countdown : Nat → IO Unit := sorry

-- Escribe la tabla de multiplicar de `n`, del 1 al 10.
def printTable (n : Nat) : IO Unit := sorry

-- #eval countdown 3
-- -- 3
-- -- 2
-- -- 1
-- -- ¡Despegue!
-- #eval printTable 7
-- -- 7 × 1 = 7
-- -- 7 × 2 = 14
-- -- … (diez líneas)
-- -- 7 × 10 = 70
