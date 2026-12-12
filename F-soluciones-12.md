# Soluciones del capítulo 12

Soluciones de los ejercicios de [Efectos: `Except`, mónadas, notación `do` e `IO`](12-efectos.md). El código está en `codigo/Cap12_Soluciones.lean` y, para el ejercicio 12.8, en `codigo/cap12-pedidos/Sumar.lean`; todo comprobado con la toolchain `leanprover/lean4:v4.36.0`. Casi todos los ejercicios admiten varias soluciones correctas; si la tuya da los mismos resultados y Lean la acepta sin avisos, es buena.

## Ejercicio 12.1

```lean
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
```

Las tres primeras son el `bind` de `Option`: con `some 3` se aplica la función; con `none` no se llega a llamarla; y si la función devuelve `none`, ese es el resultado, aunque el primer paso fuera bien. `<$>` aplica la función dentro de la lista y dentro del `some`. En la sexta no hay nada dentro: el valor es un error, y `<$>` lo deja como está, sin mirar siquiera qué función le han dado. Fíjate en que el tipo sí cambia, de `Except Nat String` a `Except Nat Nat`. `pure 5`, con ese tipo esperado, es `.ok 5`. `mapM` es el `mapAll` de la sección 12.4: da `some` de la lista de resultados si todos los pasos van bien, y `none` en cuanto uno falla. El bloque `do` final es `some 1 >>= fun x => none >>= fun y => pure (x + y)`: el segundo paso es `none`, y la suma no se calcula.

## Ejercicio 12.2

```lean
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
```

En `addTextsDo`, la última línea podría ser también `some (x + y)` o `pure (x + y)`: para `Option`, las tres cosas son lo mismo. `sumOfThreeBind` sale de aplicar tres veces la primera fila de la tabla, y una la última. `l[0]?` devuelve un `Option`, de modo que es un paso de esta mónada sin tener que adaptarlo.

## Ejercicio 12.3

```lean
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
```

`parseField` reúne los dos fallos de un trozo, y por eso `parseTime` puede usarlo dos veces. En `parseTime`, el `match` sobre la lista que devuelve `splitOn` distingue el caso bueno, exactamente dos trozos, de todos los demás. `minutesBetween` desmonta el par con un patrón directamente en la flecha: `let (h1, m1) ← …`. Ninguna de las tres funciones contiene un `match` sobre un `Except`: los errores de `parseField` suben solos hasta quien llame a `minutesBetween`.

La instancia de `ToString`, y un uso:

```lean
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
```

En una instancia, un campo que es una función puede definirse por casos, igual que un `def`.

`minutesBetween "09:15" "07:45"` responde `Except.ok 0`. No hay ningún error en los textos, y la resta de naturales es truncada (sección 7.7): `465 - 555` es `0`. Lean no puede saber que para nosotros eso es un fallo. Para convertirlo en un error habría que añadir un constructor a `TimeError`, por ejemplo `endsBeforeStart`, y comparar antes de restar: `if finishMinutes < startMinutes then throw .endsBeforeStart`. Es la lección de `Option` en la sección 10.2: un valor de compromiso esconde el caso raro, y un constructor lo pone en el tipo.

## Ejercicio 12.4

```lean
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
```

`Tree.map` es la del ejercicio 10.5, y la instancia de `Functor` se limita a entregarla. La forma del árbol no cambia; cambian los valores, y con ellos el tipo: de `Tree String` a `Tree Nat`.

En `Logged`, `pure x` es el paso que devuelve `x` sin anotar nada. `bind` ejecuta el primer paso, entrega su valor a la función para obtener el segundo, y junta las dos listas de anotaciones. En `quarterPlusHalf 20` hay tres pasos encadenados: `halve 20` anota y da 10, `halve 10` anota y da 5, y `return` no anota nada.

No hemos declarado `Functor Logged`, y `<$>` funciona. La clase `Monad` de la biblioteca incluye a `Functor`, y trae una definición de `map` para quien no dé la suya: `map f x` es `x >>= fun a => pure (f a)`. `#print Monad` la muestra, escrita como `x >>= pure ∘ f`. Toda mónada es un funtor, y Lean lo sabe.

## Ejercicio 12.5

```lean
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
```

En `digitsToNat` hay dos `return` anticipados: uno para la cadena vacía y otro dentro del bucle. El tipo del bloque es `Id (Option Nat)`, así que lo que se devuelve son valores `none` y `some n`, escritos tal cual. La resta `c.toNat - '0'.toNat` da el valor de la cifra porque los códigos de `'0'` a `'9'` son consecutivos.

El último ejemplo distingue esta función de la de la biblioteca, que es más tolerante:

```lean
#eval "1_000".toNat?                -- some 1000
```

`String.toNat?` admite guiones bajos entre las cifras, como los literales de Lean.

En `runningTotals` hay dos variables `mut`, y el `foldl` de la solución 10.6 llevaba un par `(suma, array)`. Es lo mismo. Para traducir el bucle, Lean reúne las variables `mut` que el cuerpo modifica en una tupla, que cada vuelta recibe y entrega a la siguiente: el acumulador del `foldl`, con un nombre para cada componente.

## Ejercicio 12.6

```lean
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
```

El bucle es siempre el mismo: «para cada `x`, da el paso `f x`, llama `n` a su resultado y pasa a la vuelta siguiente con `total + n`». Lo que cambia es el `bind` con que Lean une una vuelta con la siguiente.

- En `Option`, pasar a la vuelta siguiente exige que `f x` haya dado un `some`. Con `"dos"`, el paso es `none`, y el bucle entero es `none`.
- En `IO`, pasar a la vuelta siguiente es ejecutar la acción `f x`, que aquí escribe la palabra, y después continuar. Por eso se ven `sol` y `luna` antes del resultado.
- En `Id` no pasa nada más: el paso es su resultado, y el bucle es un `foldl`.

En la última llamada, Lean deduce que `m` es `Id` porque el resultado se entrega a `Id.run`.

## Ejercicio 12.7

```lean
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
```

`let a := step 1` no ejecuta nada: llama `a` a la acción. Lo primero que se ejecuta es `step 10`, en la línea siguiente. Después `a` se ejecuta dos veces, una por cada flecha, y las dos veces escribe `paso 1` y produce `2`. Una acción es una receta, y se puede seguir cuantas veces se quiera.

```lean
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
```

`countdown` es una función recursiva estructural que devuelve una acción. La alternativa de `n + 1` necesita su propio `do`, porque son dos pasos; la de `0` es una sola acción y no lo necesita. `IO.println (n + 1)` escribe un número directamente, porque `Nat` tiene `ToString`.

## Ejercicio 12.8

Se añade al final de `lakefile.toml` la declaración del ejecutable:

```toml
[[lean_exe]]
name = "sumar"
root = "Sumar"
```

Y este es `Sumar.lean`:

```lean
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
```

```bash
lake exe sumar < numeros.txt
echo $?
```

```text
línea 2: «diez» no es un número
línea 4: «2.5» no es un número
Suma: 3
1
```

`lake exe sumar` construye solo lo que ese ejecutable necesita. `lake build` a secas sigue construyendo `pedidos`, porque es el único objetivo de `defaultTargets`; para construir el otro sin ejecutarlo, `lake build sumar`.

`sumLines` lleva tres acumuladores: el número de línea, la suma y el número de fallos. Es `partial` por la misma razón que `readOrder`. Distingue el final de la entrada, donde `getLine` da la cadena vacía, de una línea en blanco, que tras `trimAscii` queda vacía pero no lo era. `main` no recibe argumentos y devuelve el código de salida.

Con `#eval` se puede probar `parseNumber`, que es pura: `#eval parseNumber "-7"` responde `Except.ok (-7)`. No se puede probar cómodamente `sumLines`, que necesita una entrada estándar de la que leer. Es un argumento más para que la parte pura sea lo más grande posible: si la decisión de qué hacer con cada línea estuviera en una función pura que recibiera la lista de líneas, también ella se podría probar.
