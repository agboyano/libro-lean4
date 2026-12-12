def main : IO Unit := do
  IO.print "¿Cómo te llamas? "
  let stdin ← IO.getStdin
  let name ← stdin.getLine
  IO.println s!"Hola, {name.trimAscii.toString}."
