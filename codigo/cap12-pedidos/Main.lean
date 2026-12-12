import Pedidos

-- Atiende una línea: escribe su importe o su error, y devuelve el importe si lo hay.
def processLine (line : String) : IO (Option Nat) := do
  match splitLine line with
  | none =>
    IO.eprintln s!"error: no entiendo «{line.trimAscii.toString}»"
    return none
  | some (product, quantityText) =>
    match lineCost product quantityText with
    | .ok cost =>
      IO.println s!"{quantityText} × {product}: {euros cost}"
      return some cost
    | .error e =>
      IO.eprintln s!"error: {e}"
      return none

-- Lee líneas de la entrada estándar hasta que se acaba.
partial def readOrder (stdin : IO.FS.Stream) (summary : Summary) : IO Summary := do
  let line ← stdin.getLine
  if line.isEmpty then
    return summary
  else
    let result ← processLine line
    readOrder stdin (summary.add result)

def main (args : List String) : IO UInt32 := do
  let mut summary : Summary := { total := 0, failures := 0 }
  if args.isEmpty then
    summary ← readOrder (← IO.getStdin) summary
  else
    for arg in args do
      summary := summary.add (← processLine arg)
  IO.println s!"Total: {euros summary.total}"
  return if summary.failures == 0 then 0 else 1
