-- Solución del ejercicio 12.8: suma los enteros de la entrada estándar, uno por línea.

def parseNumber (text : String) : Except String Int :=
  match text.toInt? with
  | some n => .ok n
  | none => .error s!"«{text}» no es un número"

partial def sumLines (stdin : IO.FS.Stream) (lineNumber : Nat) (sum : Int) (failures : Nat) :
    IO (Int × Nat) := do
  let line ← stdin.getLine
  if line.isEmpty then
    return (sum, failures)
  else
    let text := line.trimAscii.toString
    if text.isEmpty then
      sumLines stdin (lineNumber + 1) sum failures
    else
      match parseNumber text with
      | .ok n => sumLines stdin (lineNumber + 1) (sum + n) failures
      | .error message =>
        IO.eprintln s!"línea {lineNumber}: {message}"
        sumLines stdin (lineNumber + 1) sum (failures + 1)

def main : IO UInt32 := do
  let (sum, failures) ← sumLines (← IO.getStdin) 1 0 0
  IO.println s!"Suma: {sum}"
  return if failures == 0 then 0 else 1
