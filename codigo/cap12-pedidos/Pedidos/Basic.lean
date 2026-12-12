-- La parte pura del programa: datos, errores y cálculo.

def menu : List (String × Nat) := [("café", 150), ("tostada", 220), ("zumo", 280)]
def stock : List (String × Nat) := [("café", 40), ("tostada", 3), ("zumo", 0)]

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

def OrderError.message : OrderError → String
  | .unknownProduct name => s!"no tenemos «{name}»"
  | .badQuantity text => s!"«{text}» no es una cantidad"
  | .outOfStock name available => s!"de «{name}» solo quedan {available}"

instance : ToString OrderError where
  toString := OrderError.message

def lineCost (product quantityText : String) : Except OrderError Nat := do
  let price ← priceOf product
  let quantity ← parseQuantity quantityText
  checkStock product quantity
  return price * quantity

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
