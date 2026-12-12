import Calculadora
open Evaluator

-- Atiende una línea: escribe el resultado o el error, y devuelve el entorno que queda.
def processLine (useMachine : Bool) (env : Env) (line : String) : IO Env := do
  match parseLine line with
  | .error err =>
    IO.eprintln s!"error de sintaxis: {err}"
    return env
  | .ok (.compute e) =>
    match evaluate useMachine env e with
    | .ok value =>
      IO.println value
      return env
    | .error err =>
      IO.eprintln s!"error: {err}"
      return env
  | .ok (.assign name e) =>
    match evaluate useMachine env e with
    | .ok value =>
      IO.println s!"{name} = {value}"
      return env.set name value
    | .error err =>
      IO.eprintln s!"error: {err}"
      return env

-- Lee líneas de la entrada estándar hasta que se acaba; las líneas en blanco se saltan.
partial def loop (useMachine : Bool) (stdin : IO.FS.Stream) (env : Env) : IO Unit := do
  let line ← stdin.getLine
  if line.isEmpty then
    return ()
  else if line.trimAscii.toString.isEmpty then
    loop useMachine stdin env
  else
    let next ← processLine useMachine env line
    loop useMachine stdin next

def main (args : List String) : IO UInt32 := do
  match args with
  | [] =>
    loop false (← IO.getStdin) Env.empty
    return 0
  | ["--pila"] =>
    loop true (← IO.getStdin) Env.empty
    return 0
  | _ =>
    IO.eprintln "uso: sin argumentos, o con --pila para calcular con la máquina de pila"
    return 1
