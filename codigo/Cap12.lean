-- Capítulo 12 — Efectos: `Except`, mónadas, notación `do` e `IO`
-- Comprobar con:  lake build   (desde la carpeta codigo/)
--            o:   lake lean Cap12.lean   (para ver la salida de #eval y #check)
-- Requiere la toolchain leanprover/lean4:v4.36.0 (archivo lean-toolchain).
--
-- Los bloques que fallan a propósito van comentados, tras la marca
-- ERROR ESPERADO y el mensaje real del compilador.
--
-- Los programas con `main` no están aquí:
--   · `Cap12Saludo.lean` (sección 12.7) se ejecuta con `lean --run Cap12Saludo.lean`;
--   · el proyecto de la sección 12.8 está en la carpeta `cap12-pedidos/`, que es un
--     proyecto de Lake aparte: `cd cap12-pedidos && lake exe pedidos "café 2"`.
-- Este archivo repite las definiciones puras de ese proyecto, para poder evaluarlas.

-- --- Motivación: tres pasos que pueden fallar ---

def menu : List (String × Nat) := [("café", 150), ("tostada", 220), ("zumo", 280)]
def stock : List (String × Nat) := [("café", 40), ("tostada", 3), ("zumo", 0)]

#eval menu.lookup "café"      -- some 150
#eval menu.lookup "paella"    -- none
#eval "2".toNat?              -- some 2
#eval "dos".toNat?            -- none

-- --- 12.1 Encadenar fallos con `Option`: la escalera de `match` ---

def costMatch (product quantityText : String) : Option Nat :=
  match menu.lookup product with
  | none => none
  | some price =>
    match quantityText.toNat? with
    | none => none
    | some quantity =>
      match stock.lookup product with
      | none => none
      | some available =>
        if quantity ≤ available then some (price * quantity) else none

#eval costMatch "café" "2"       -- some 300
#eval costMatch "paella" "2"     -- none
#eval costMatch "café" "dos"     -- none
#eval costMatch "tostada" "5"    -- none

-- --- 12.2 Extraer el patrón: `bind` y `>>=` ---

def andThen {α β : Type} (step : Option α) (next : α → Option β) : Option β :=
  match step with
  | none => none
  | some x => next x

def costAndThen (product quantityText : String) : Option Nat :=
  andThen (menu.lookup product) (fun price =>
  andThen quantityText.toNat? (fun quantity =>
  andThen (stock.lookup product) (fun available =>
  if quantity ≤ available then some (price * quantity) else none)))

#eval costAndThen "café" "2"       -- some 300
#eval costAndThen "tostada" "5"    -- none

#check @Option.bind
-- @Option.bind : {α : Type u_1} → {β : Type u_2} → Option α → (α → Option β) → Option β

#eval some 3 >>= fun x => some (x + 1)                  -- some 4
#eval (none : Option Nat) >>= fun x => some (x + 1)     -- none

def costBind (product quantityText : String) : Option Nat :=
  menu.lookup product >>= fun price =>
  quantityText.toNat? >>= fun quantity =>
  stock.lookup product >>= fun available =>
  if quantity ≤ available then some (price * quantity) else none

#eval costBind "café" "2"       -- some 300
#eval costBind "tostada" "5"    -- none

-- --- 12.3 `Except ε α`: errores con información ---

namespace Sketch  -- declaración simplificada de la que trae la biblioteca
inductive Except (ε α : Type) where
  | error (e : ε)
  | ok (value : α)
end Sketch

inductive OrderError where
  | unknownProduct (name : String)
  | badQuantity (text : String)
  | outOfStock (name : String) (available : Nat)
deriving Repr

def priceOf (product : String) : Except OrderError Nat :=
  match menu.lookup product with
  | some price => .ok price
  | none => .error (.unknownProduct product)

def parseQuantity (text : String) : Except OrderError Nat :=
  match text.toNat? with
  | some quantity => .ok quantity
  | none => .error (.badQuantity text)

def checkStock (product : String) (quantity : Nat) : Except OrderError Unit :=
  let available := (stock.lookup product).getD 0
  if quantity ≤ available then .ok () else .error (.outOfStock product available)

#eval priceOf "café"            -- Except.ok 150
#eval priceOf "paella"          -- Except.error (OrderError.unknownProduct "paella")
#eval checkStock "tostada" 2    -- Except.ok ()
#eval checkStock "tostada" 5    -- Except.error (OrderError.outOfStock "tostada" 3)

def lineCostBind (product quantityText : String) : Except OrderError Nat :=
  priceOf product >>= fun price =>
  parseQuantity quantityText >>= fun quantity =>
  checkStock product quantity >>= fun _ =>
  .ok (price * quantity)

#eval lineCostBind "café" "2"       -- Except.ok 300
#eval lineCostBind "paella" "2"     -- Except.error (OrderError.unknownProduct "paella")
#eval lineCostBind "café" "dos"     -- Except.error (OrderError.badQuantity "dos")
#eval lineCostBind "tostada" "5"    -- Except.error (OrderError.outOfStock "tostada" 3)

def OrderError.message : OrderError → String
  | .unknownProduct name => s!"no tenemos «{name}»"
  | .badQuantity text => s!"«{text}» no es una cantidad"
  | .outOfStock name available => s!"de «{name}» solo quedan {available}"

instance : ToString OrderError where
  toString := OrderError.message

def describeCost (product quantityText : String) : String :=
  match lineCostBind product quantityText with
  | .ok cost => s!"son {cost} céntimos"
  | .error e => s!"no puede ser: {e}"

#eval describeCost "café" "2"       -- "son 300 céntimos"
#eval describeCost "tostada" "5"    -- "no puede ser: de «tostada» solo quedan 3"

-- --- 12.4 `Functor` y `Monad` como clases ---

namespace Sketch  -- declaración simplificada de la que trae la biblioteca
class Functor (f : Type → Type) where
  map : {α β : Type} → (α → β) → f α → f β
end Sketch

#eval (· + 1) <$> some 3                              -- some 4
#eval (· + 1) <$> [1, 2, 3]                           -- [2, 3, 4]
#eval (· + 1) <$> #[1, 2, 3]                          -- #[2, 3, 4]
#eval (· + 1) <$> (.ok 3 : Except OrderError Nat)     -- Except.ok 4
#eval Functor.map (· + 1) (some 3)                    -- some 4

#synth Functor Option    -- instFunctorOption
#synth Functor List      -- List.instFunctor

-- ERROR ESPERADO (Lean 4.36.0):
--   Pruebas.lean:1:15: error: Application type mismatch: The argument
--     Option Nat
--   has type
--     Type
--   but is expected to have type
--     Type → Type
--   in the application
--     Functor (Option Nat)
--
-- #synth Functor (Option Nat)

namespace SketchMonad  -- declaración simplificada de la que trae la biblioteca
class Monad (m : Type → Type) where
  pure : {α : Type} → α → m α
  bind : {α β : Type} → m α → (α → m β) → m β

instance : Monad Option where
  pure := some
  bind := Option.bind

instance {ε : Type} : Monad (Except ε) where
  pure := .ok
  bind := Except.bind
end SketchMonad

#check (Except OrderError)          -- Except OrderError : Type u_1 → Type u_1
#synth Monad Option                 -- instMonadOption
#synth Monad (Except OrderError)    -- Except.instMonad

#eval (pure 5 : Option Nat)                  -- some 5
#eval (pure 5 : Except OrderError Nat)       -- Except.ok 5

def mapAll {m : Type → Type} [Monad m] {α β : Type} (f : α → m β) : List α → m (List β)
  | [] => pure []
  | x :: xs =>
    f x >>= fun y =>
    mapAll f xs >>= fun ys =>
    pure (y :: ys)

#eval mapAll String.toNat? ["1", "2", "3"]    -- some [1, 2, 3]
#eval mapAll String.toNat? ["1", "dos", "3"]  -- none
#eval mapAll priceOf ["café", "zumo"]         -- Except.ok [150, 280]
#eval mapAll parseQuantity ["1", "dos", "tres"]
-- Except.error (OrderError.badQuantity "dos")
#eval ["café", "zumo"].mapM priceOf           -- Except.ok [150, 280]

-- --- 12.5 Notación `do` ---

def lineCost (product quantityText : String) : Except OrderError Nat := do
  let price ← priceOf product
  let quantity ← parseQuantity quantityText
  checkStock product quantity
  return price * quantity

#eval lineCost "café" "2"       -- Except.ok 300
#eval lineCost "tostada" "5"    -- Except.error (OrderError.outOfStock "tostada" 3)

def costDo (product quantityText : String) : Option Nat := do
  let price ← menu.lookup product
  let quantity ← quantityText.toNat?
  let available ← stock.lookup product
  if quantity ≤ available then some (price * quantity) else none

#eval costDo "café" "2"       -- some 300
#eval costDo "tostada" "5"    -- none

def lineCostShort (product quantityText : String) : Except OrderError Nat := do
  let quantity ← parseQuantity quantityText
  checkStock product quantity
  return (← priceOf product) * quantity

#eval lineCostShort "café" "2"    -- Except.ok 300
#eval lineCostShort "paella" "2"  -- Except.error (OrderError.outOfStock "paella" 0)

-- ERROR ESPERADO (Lean 4.36.0): `:=` donde hacía falta `←`
--   Pruebas.lean:5:9: error(lean.synthInstanceFailed): failed to synthesize instance of type class
--     HMul Nat (Option Nat) ?m.9
--
--   Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
--
-- def costWrong (product quantityText : String) : Option Nat := do
--   let price ← menu.lookup product
--   let quantity := quantityText.toNat?
--   return price * quantity

-- ERROR ESPERADO (Lean 4.36.0): un resultado que no se recoge
--   Pruebas.lean:2:2: error: Type mismatch
--     priceOf product
--   has type
--     Except OrderError Nat
--   but is expected to have type
--     Except OrderError Unit
--
-- def forgotten (product : String) : Except OrderError Nat := do
--   priceOf product
--   return 0

#eval (throw (.badQuantity "dos") : Except OrderError Nat)
-- Except.error (OrderError.badQuantity "dos")

def lineCostLenient (product quantityText : String) : Except OrderError Nat := do
  try
    lineCost product quantityText
  catch
    | .outOfStock name available => lineCost name (toString available)
    | other => throw other

#eval lineCostLenient "tostada" "5"    -- Except.ok 660
#eval lineCostLenient "paella" "5"     -- Except.error (OrderError.unknownProduct "paella")

def lineCostLenientMatch (product quantityText : String) : Except OrderError Nat :=
  match lineCost product quantityText with
  | .error (.outOfStock name available) => lineCost name (toString available)
  | other => other

#eval lineCostLenientMatch "tostada" "5"    -- Except.ok 660

-- --- 12.6 `let mut`, `for`, `if` sin `else`: imperativo solo en apariencia ---

def orderTotal (lines : List (String × String)) : Except OrderError Nat := do
  let mut total := 0
  for (product, quantityText) in lines do
    let cost ← lineCost product quantityText
    total := total + cost
  return total

#eval orderTotal [("café", "2"), ("tostada", "1")]    -- Except.ok 520
#eval orderTotal [("café", "2"), ("paella", "1"), ("tostada", "9")]
-- Except.error (OrderError.unknownProduct "paella")
#eval orderTotal []                                   -- Except.ok 0

def orderTotalLoop (total : Nat) : List (String × String) → Except OrderError Nat
  | [] => pure total
  | (product, quantityText) :: rest =>
    lineCost product quantityText >>= fun cost =>
    orderTotalLoop (total + cost) rest

#eval orderTotalLoop 0 [("café", "2"), ("tostada", "1")]    -- Except.ok 520

-- ERROR ESPERADO (Lean 4.36.0): asignar a una variable que no es `mut`
--   Pruebas.lean:4:4: error: Variable `sum` cannot be mutated. Only variables declared using `let mut` can be mutated.
--         If you did not intend to mutate but define `sum`, consider using `let sum` instead
--
-- def total (l : List Nat) : Nat := Id.run do
--   let sum := 0
--   for x in l do
--     sum := sum + x
--   return sum

def squares (n : Nat) : Array Nat := Id.run do
  let mut result := #[]
  for i in List.range n do
    result := result.push (i * i)
  return result

#eval squares 6    -- #[0, 1, 4, 9, 16, 25]

-- ERROR ESPERADO (Lean 4.36.0): `do` en un tipo que no es una mónada
--   Pruebas.lean:1:30: error: invalid `do` notation, expected type is not a monad application
--     Nat
--   You can use the `do` notation in pure code by writing `Id.run do` instead of `do`, where `Id` is the identity monad.
--
-- def double (n : Nat) : Nat := do
--   IO.println "calculando"
--   return 2 * n

#eval "a1b2".toList                   -- ['a', '1', 'b', '2']
#eval String.ofList ['s', 'o', 'l']   -- "sol"

def onlyDigits (s : String) : String := Id.run do
  let mut kept := ""
  for c in s.toList do
    if c.isDigit then
      kept := kept.push c
  return kept

#eval onlyDigits "tel. 91 555 01 23"    -- "915550123"

def firstNegative? (l : List Int) : Option Int := Id.run do
  for x in l do
    if x < 0 then
      return some x
  return none

#eval firstNegative? [3, -1, 4, -5]    -- some (-1)
#eval firstNegative? [3, 1]            -- none

-- --- 12.7 `IO`: efectos en el tipo ---

#check IO.println "hola"    -- IO.println "hola" : IO Unit
#eval IO.println "hola"     -- hola

def greet : IO Unit := IO.println "¡Hola!"

def twiceIO (action : IO Unit) : IO Unit := do
  action
  action

#eval twiceIO greet
-- ¡Hola!
-- ¡Hola!

#eval [greet, greet, greet].length    -- 3

def doubleQuietly (n : Nat) : Nat :=
  let _ := IO.println "calculando"
  2 * n

#eval doubleQuietly 4    -- 8

#check (IO)         -- IO : Type → Type
#synth Monad IO     -- instMonadEIO

def reportCost (product quantityText : String) : IO Unit := do
  match lineCost product quantityText with
  | .ok cost => IO.println s!"{quantityText} × {product}: {cost} céntimos"
  | .error e => IO.eprintln s!"error: {e}"

#eval reportCost "café" "2"      -- 2 × café: 300 céntimos
#eval reportCost "paella" "2"    -- error: no tenemos «paella»

def reportAll (lines : List (String × String)) : IO Nat := do
  let mut count := 0
  for (product, quantityText) in lines do
    reportCost product quantityText
    count := count + 1
  return count

#eval reportAll [("café", "2"), ("zumo", "1")]
-- 2 × café: 300 céntimos
-- error: de «zumo» solo quedan 0
-- 2

def failing : IO Nat := do
  IO.println "antes"
  throw (IO.userError "algo ha ido mal")

def recovered : IO Nat := do
  try
    failing
  catch e =>
    IO.println s!"capturado: {e}"
    return 0

#eval recovered
-- antes
-- capturado: algo ha ido mal
-- 0

-- ERROR ESPERADO (Lean 4.36.0): `:=` donde hacía falta `←`, en `IO`
--   Pruebas.lean:4:2: error(lean.synthInstanceFailed): failed to synthesize instance of type class
--     ToString (IO String)
--
--   Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
--
-- def echo : IO Unit := do
--   let stdin ← IO.getStdin
--   let line := stdin.getLine
--   IO.println line

-- --- 12.8 `def main`: lo que el proyecto añade a la parte pura ---
-- (El resto de `Pedidos/Basic.lean` son las definiciones de las secciones 12.3 y 12.5.)

-- Un precio en céntimos, escrito en euros.
def euros (cents : Nat) : String :=
  let rest := cents % 100
  if rest < 10 then s!"{cents / 100},0{rest} €" else s!"{cents / 100},{rest} €"

-- Las dos palabras de una línea como «café 2», si son exactamente dos.
def splitLine (line : String) : Option (String × String) :=
  match (line.trimAscii.toString.splitOn " ").filter (· != "") with
  | [product, quantityText] => some (product, quantityText)
  | _ => none

-- Lo que llevamos de pedido: el importe y el número de líneas fallidas.
structure Summary where
  total : Nat
  failures : Nat

def Summary.add (summary : Summary) : Option Nat → Summary
  | some cost => { summary with total := summary.total + cost }
  | none => { summary with failures := summary.failures + 1 }

#eval euros 520                    -- "5,20 €"
#eval "  café 2\n".trimAscii.toString    -- "café 2"
#eval "café  2".splitOn " "        -- ["café", "", "2"]
#eval splitLine "  café 2\n"       -- some ("café", "2")
#eval splitLine "café"             -- none
