# Soluciones del capítulo 8

Soluciones de los ejercicios de [Datos: estructuras, tipos inductivos y coincidencia de patrones](08-datos.md). El código está en `codigo/Cap08_Soluciones.lean`, comprobado con la toolchain `leanprover/lean4:v4.36.0`. Casi todos los ejercicios admiten varias soluciones correctas; si la tuya da los mismos resultados y Lean la acepta sin avisos, es buena.

## Ejercicio 8.1

```lean
def lunch : Time := ⟨14, 30⟩

def Time.toMinutes (t : Time) : Nat := 60 * t.hours + t.minutes

def Time.onTheHour (t : Time) : Time := { t with minutes := 0 }

def Time.ofMinutes (m : Nat) : Time := { hours := m / 60, minutes := m % 60 }

#eval lunch                    -- { hours := 14, minutes := 30 }
#eval lunch.toMinutes          -- 870
#eval lunch.onTheHour          -- { hours := 14, minutes := 0 }
#eval Time.ofMinutes 870       -- { hours := 14, minutes := 30 }
#eval Time.ofMinutes 5000      -- { hours := 83, minutes := 20 }
```

`⟨14, 30⟩` funciona porque la anotación `: Time` dice qué constructor usar. En `Time.ofMinutes`, la división y el resto de `Nat` son justo lo que hace falta.

Sí, `Time` tiene habitantes que no son horas: `⟨25, 99⟩` es un valor legítimo del tipo, y la última línea muestra que `Time.ofMinutes` fabrica uno si no se respeta la condición del enunciado. Una estructura garantiza que los dos campos existen y son naturales, pero no que `hours` sea menor que 24. Para garantizarlo en el tipo hace falta que un campo pueda ser una *demostración* de `hours < 24`. Es una de las cosas que permitirá la Parte III.

## Ejercicio 8.2

```lean
def TrafficLight.next (t : TrafficLight) : TrafficLight :=
  match t with
  | .red => .green
  | .green => .amber
  | .amber => .red

def TrafficLight.canGo (t : TrafficLight) : Bool :=
  match t with
  | .green => true
  | .red | .amber => false
```

En `canGo` se podría haber escrito `| _ => false`. La versión con los dos constructores nombrados tiene la ventaja que explica la sección 8.4: si alguien añade una luz intermitente, Lean obligará a decidir si con ella se puede pasar.

`TrafficLight` tiene tres habitantes, uno por constructor. Una función de tipo `TrafficLight → Bool` queda determinada por lo que responde a cada uno de los tres, y para cada uno hay dos respuestas posibles: $2 \cdot 2 \cdot 2 = 8$ funciones. Es la cuenta del ejercicio 1.1, donde `Callable[[bool], bool]` tenía cuatro habitantes. Que la cuenta se pueda hacer depende de que `match` sea la única manera de usar un `TrafficLight` y de que las funciones sean puras.

## Ejercicio 8.3

Lean acepta solo `third`.

`first` no es exhaustiva. El mensaje es:

```text
error: Missing cases:
Direction.east
Direction.west
```

`second` tiene una alternativa inalcanzable: el comodín de la segunda línea ya coincide con `.south`.

```text
error(lean.redundantMatchAlt): Redundant alternative: Any expression matching
  Direction.south
will match one of the preceding alternatives
```

`third` es correcta: la primera alternativa reúne dos patrones y el comodín recoge el este y el oeste.

```lean
def third (d : Direction) : Nat :=
  match d with
  | .north | .south => 0
  | _ => 1

#eval third .south    -- 0
#eval third .west     -- 1
```

`fourth` es la trampa de la advertencia de la sección 8.4. `north`, sin punto, es una variable que coincide con todo, y entonces el comodín de la segunda línea es redundante. Lean da el error y, además, el aviso que explica la causa:

```text
error(lean.redundantMatchAlt): Redundant alternative: Any expression matching
  x✝
will match one of the preceding alternatives
warning: Local variable 'north' resembles constructor 'Direction.north' - write '.north' (with a dot) or 'Direction.north' to use the constructor.
```

Si la función se hubiera llamado `Direction.fourth`, el espacio de nombres `Direction` estaría abierto dentro de ella, `north` sería el constructor y la definición sería correcta. Es un buen motivo para escribir siempre el punto.

`fifth` no es exhaustiva: faltan todos los naturales a partir del 2.

```text
error: Missing cases:
(Nat.succ (Nat.succ _))
```

No hay arreglo sin decidir qué dirección corresponde a los demás números: hace falta un comodín. No basta con calcular `n % 4` antes del `match`: Lean no sabe que ese resto es menor que 4, y sigue pidiendo el caso que falta.

## Ejercicio 8.4

```lean
inductive Shape where
  | circle (radius : Float)
  | rectangle (width height : Float)
  | triangle (a b c : Float)
  | square (side : Float)
deriving Repr

def Shape.area (s : Shape) : Float :=
  match s with
  | .circle r => 3.14159 * r * r
  | .rectangle w h => w * h
  | .triangle a b c =>
    let p := (a + b + c) / 2
    Float.sqrt (p * (p - a) * (p - b) * (p - c))
  | .square side => side * side

def Shape.name (s : Shape) : String :=
  match s with
  | .circle _ => "círculo"
  | .rectangle _ _ => "rectángulo"
  | .triangle _ _ _ => "triángulo"
  | .square _ => "cuadrado"

def Shape.isRound (s : Shape) : Bool :=
  match s with
  | .circle _ => true
  | _ => false
```

1. Lean señala `Shape.area` y `Shape.name`, las dos con `Missing cases`. La línea que describe el caso que falta es larga, por lo que cuenta la advertencia de la sección 8.4: empieza por `(square (Float.ofModel …`. No señala `Shape.isRound`.
2. A cada una hay que añadirle la alternativa del cuadrado.
3. `Shape.isRound` sigue siendo correcta, porque un cuadrado no es redondo y el comodín responde `false`. Con una elipse habría respondido `false` igualmente, y habría sido un error que Lean no puede detectar. El comodín decidió por adelantado sobre un caso que no existía cuando se escribió.

## Ejercicio 8.5

Tres valores sin sentido que mypy y pyright aceptan: `Payment("card")`, un pago con tarjeta sin tarjeta, que `describe` convierte en el texto `con la tarjeta acabada en None`; `Payment("cash", iban="ES00 0000")`, efectivo con cuenta bancaria; y `Payment("bizum")`, un método que no existe y que hace saltar el `raise` final.

```lean
inductive Payment where
  | cash
  | card (lastDigits : Nat)
  | transfer (iban : String)
deriving Repr

def Payment.describe (p : Payment) : String :=
  match p with
  | .cash => "en efectivo"
  | .card digits => s!"con la tarjeta acabada en {digits}"
  | .transfer iban => s!"por transferencia desde {iban}"
```

Cada constructor lleva exactamente los datos de su variante. Ninguno de los tres valores anteriores se puede escribir, y `describe` no necesita un caso final para los métodos desconocidos.

El tipo no lo garantiza todo: `Payment.card 7` es un valor legítimo, y `describe` diría «acabada en 7», no «en 0007». Que los dígitos sean cuatro es una propiedad que este tipo no expresa, como le pasaba a `Time` en el ejercicio 8.1.

## Ejercicio 8.6

```lean
def tenTwenty : MyList := .cons 10 (.cons 20 .nil)

def fiveThree : Tree := .node (.node .leaf 3 .leaf) 5 .leaf

def MyList.secondOr (l : MyList) (fallback : Nat) : Nat :=
  match l with
  | .cons _ (.cons second _) => second
  | _ => fallback

def Tree.hasTwoChildren (t : Tree) : Bool :=
  match t with
  | .node (.node _ _ _) _ (.node _ _ _) => true
  | _ => false
```

El patrón `.cons _ (.cons second _)` describe una lista con al menos dos elementos y da nombre al segundo. El comodín recoge las otras dos formas: la lista vacía y la de un solo elemento, `.cons _ .nil`. En `fiveThree`, «sin hijo derecho» se representa con una hoja, que es el árbol que no contiene nada.

Sin patrones anidados, `secondOr` necesitaría un `match` dentro de otro: primero sobre la lista y después sobre su cola.

## Ejercicio 8.7

```lean
def swap (p : NatAndString) : StringAndNat :=
  { text := p.text, number := p.number }

def orSwap (s : NatOrString) : StringOrNat :=
  match s with
  | .left n => .right n
  | .right t => .left t

def fromImpossible (i : Impossible) : NatAndString :=
  nomatch i
```

`swap` usa las dos proyecciones y el constructor: las dos eliminaciones y la introducción de la conjunción, como la derivación de `swap` del capítulo 2. `orSwap` hace un análisis por casos y en cada rama usa el otro constructor: es la derivación de `or_swap`. `fromImpossible` no construye ningún `NatAndString`, y no le hace falta.

Los habitantes: una estructura con un campo de tipo `A` y otro de tipo `B` tiene $m \cdot n$, porque cada elección del primer campo se combina con cada elección del segundo. Un tipo suma con una variante para cada uno tiene $m + n$: los de una variante más los de la otra. De ahí vienen los nombres *producto* y *suma*. Con `Bool` (2 habitantes) y `Direction` (4), la estructura tiene 8 y el tipo suma, 6.

Si `B` es `Impossible`, $n = 0$. La estructura tiene $m \cdot 0 = 0$ habitantes: no se puede construir, porque falta el segundo campo. El tipo suma tiene $m + 0 = m$: solo se puede usar la primera variante. Es la aritmética de las conectivas: $A \land \bot$ no se puede demostrar, igual que $\bot$, y $A \lor \bot$ se puede demostrar exactamente cuando se puede demostrar $A$.

## Ejercicio 8.8

```lean
def Direction.turnLeft (d : Direction) : Direction :=
  match d with
  | .north => .west
  | .west => .south
  | .south => .east
  | .east => .north

def Robot.execute (r : Robot) (c : Command) : Robot :=
  match c with
  | .turnLeft => { r with heading := r.heading.turnLeft }
  | .turnRight => { r with heading := r.heading.turnRight }
  | .forward steps =>
    match r.heading with
    | .north => { r with y := r.y + steps }
    | .south => { r with y := r.y - steps }
    | .east => { r with x := r.x + steps }
    | .west => { r with x := r.x - steps }
```

En `r.y + steps`, `r.y` es un `Int` y `steps`, un `Nat`. Lean convierte `steps` a `Int`, que es la única conversión numérica automática (sección 7.7). Con `x` e `y` de tipo `Nat`, la resta truncaría en cero y el robot chocaría con una pared invisible.

En los patrones, `.turnLeft` es el constructor `Command.turnLeft`. A la derecha de la flecha, `r.heading.turnLeft` es la función `Direction.turnLeft`. Se llaman igual y no chocan, porque viven en espacios de nombres distintos.

La variante que examina los dos valores a la vez evita el `match` anidado:

```lean
def Robot.execute' (r : Robot) (c : Command) : Robot :=
  match c, r.heading with
  | .turnLeft, _ => { r with heading := r.heading.turnLeft }
  | .turnRight, _ => { r with heading := r.heading.turnRight }
  | .forward steps, .north => { r with y := r.y + steps }
  | .forward steps, .south => { r with y := r.y - steps }
  | .forward steps, .east => { r with x := r.x + steps }
  | .forward steps, .west => { r with x := r.x - steps }

#eval (start.execute' .turnRight).execute' (.forward 2)
-- { x := 2, y := 0, heading := Direction.east }
```

Las dos versiones son exhaustivas sin comodín en la posición de la orientación de las alternativas de `forward`: si se añadiera una quinta dirección, Lean señalaría las dos.
