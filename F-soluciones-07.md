# Soluciones del capítulo 7

Soluciones de los ejercicios de [Expresiones, funciones y tipos básicos](07-expresiones-y-funciones.md). El código está en `codigo/Cap07_Soluciones.lean`, comprobado con la toolchain `leanprover/lean4:v4.36.0`. Casi todos los ejercicios admiten varias soluciones correctas; si la tuya da los mismos resultados y Lean la acepta sin avisos, es buena.

## Ejercicio 7.1

```lean
#check 2 + 3                                  -- 2 + 3 : Nat
#check (2 : Int) + 3                          -- 2 + 3 : Int
#check 2 + 3.0                                -- 2 + 3.0 : Float
#check 2 < 3                                  -- 2 < 3 : Prop
#check 2 == 3                                 -- 2 == 3 : Bool
#eval 10 - 4 - 3                              -- 3
#eval 4 - 10 + 10                             -- 10
#eval (4 - 10 + 10 : Int)                     -- 4
#eval 10 / 4                                  -- 2
#eval 10.0 / 4                                -- 2.500000
#eval "ab".length + 'a'.toNat                 -- 99
#eval if 2 + 2 == 4 then "bien" else "mal"    -- "bien"
```

Comentarios:

- En las tres primeras, los literales toman el tipo que pide el contexto. En la segunda, `#check` muestra `2 + 3 : Int` y no repite la adscripción: los dos literales son ya enteros. En la tercera, `3.0` no puede ser un `Nat`: es un `Float`, y arrastra al `2`.
- `2 < 3` es una proposición y `2 == 3`, un booleano. Recuerda que `#check` no evalúa: no dice si son ciertos.
- `10 - 4 - 3` es `(10 - 4) - 3`: la resta asocia a la izquierda, como siempre.
- `4 - 10 + 10` es `(4 - 10) + 10`. En `Nat`, `4 - 10` es `0`, así que el total es `10`. En `Int`, la misma expresión da `4`.
- `10 / 4` es división de naturales; `10.0 / 4`, de `Float`.
- `"ab".length` es `2` y `'a'.toNat` es `97`.

## Ejercicio 7.2

```lean
def cube (n : Nat) : Nat := n * n * n

def average (a b : Float) : Float := (a + b) / 2

def isVowel (c : Char) : Bool :=
  c == 'a' || c == 'e' || c == 'i' || c == 'o' || c == 'u'

#eval cube 3            -- 27
#eval average 3 4       -- 3.500000
#eval isVowel 'e'       -- true
#eval isVowel 'x'       -- false
```

`cube` también se puede escribir `n ^ 3`. En `average`, el literal `2` es un `Float` porque divide a un `Float`, y en `average 3 4` los literales `3` y `4` son `Float` porque ese es el tipo de los parámetros. Los paréntesis de `(a + b) / 2` son necesarios: sin ellos se calcularía `a + (b / 2)`.

## Ejercicio 7.3

```lean
def distance (a b : Nat) : Nat :=
  if a < b then b - a else a - b

#eval distance 3 10    -- 7
#eval distance 10 3    -- 7
#eval distance 5 5     -- 0
```

El condicional garantiza que siempre se resta el menor del mayor, así que la resta nunca trunca. Hay una solución sin condicional que aprovecha el truncamiento:

```lean
def distance' (a b : Nat) : Nat := (a - b) + (b - a)

#eval distance' 3 10    -- 7
#eval distance' 10 3    -- 7
```

De las dos restas, una da la diferencia y la otra da `0`.

## Ejercicio 7.4

**1.** Los tipos son:

```lean
def scale (factor n : Nat) : Nat := factor * n

#check (scale)      -- scale : Nat → Nat → Nat
#check scale 3      -- scale 3 : Nat → Nat
#check scale 3 5    -- scale 3 5 : Nat
```

Cada argumento que se da «consume» una flecha del tipo, empezando por la izquierda.

**2 y 3.**

```lean
def triple : Nat → Nat := scale 3

def swapArgs (f : Nat → Nat → Nat) : Nat → Nat → Nat :=
  fun a b => f b a

#eval triple 7                 -- 21
#eval swapArgs Nat.sub 2 10    -- 8
```

`triple` es `scale` con el primer argumento fijado. `swapArgs f` debe ser una función de dos argumentos, así que la escribimos con `fun a b => …`, y su cuerpo llama a `f` con los argumentos cambiados. `swapArgs Nat.sub 2 10` es `Nat.sub 10 2`, o sea, `8`.

Como el tipo `Nat → Nat → Nat` del resultado es el final del tipo de `swapArgs`, y la flecha asocia a la derecha, también vale poner los dos argumentos como parámetros:

```lean
def swapArgs' (f : Nat → Nat → Nat) (a b : Nat) : Nat := f b a

#check (swapArgs')    -- swapArgs' : (Nat → Nat → Nat) → Nat → Nat → Nat
```

El tipo es el mismo: `(Nat → Nat → Nat) → (Nat → Nat → Nat)` y `(Nat → Nat → Nat) → Nat → Nat → Nat` solo se diferencian en unos paréntesis que la asociatividad hace innecesarios. Es la currificación otra vez: no hay diferencia entre «recibir una función y devolver una función de dos argumentos» y «recibir una función y dos argumentos».

## Ejercicio 7.5

**1.**

```lean
#eval double (square (double 3))      -- 72
#eval 3 |> double |> square |> double -- 72
#eval double <| square <| double 3    -- 72
#eval (double ∘ square ∘ double) 3    -- 72
```

Con `|>` las funciones se leen en el orden en que se aplican; con `<|` y con `∘`, en el orden en que se escriben en la versión con paréntesis. En la versión con `∘` hacen falta los paréntesis alrededor de la composición, porque la aplicación liga más fuerte que cualquier operador: `double ∘ square ∘ double 3` intentaría componer con `double 3`, que es un número.

**2.**

```lean
#eval 10 |> (· - 3) |> (2 * ·)    -- 14
#eval 10 |> (3 - ·) |> (2 * ·)    -- 0
```

En la primera, `10 - 3` es `7` y `2 * 7` es `14`. En la segunda, el punto está en el otro lado de la resta: `(3 - ·)` es `fun x => 3 - x`, así que se calcula `3 - 10`, que en `Nat` es `0`, y `2 * 0` es `0`.

**3.** `(· * 2 + 1)` es:

```lean
#check fun (n : Nat) => n * 2 + 1    -- fun n => n * 2 + 1 : Nat → Nat
#eval (· * 2 + 1) 5                  -- 11
```

El punto abarca toda la expresión que hay entre los paréntesis, no solo la multiplicación.

## Ejercicio 7.6

**1.**

```text
  twice square 3
= square (square 3)        definición de twice
= square (3 * 3)           definición de square
= square 9                 aritmética
= 9 * 9                    definición de square
= 81                       aritmética
```

**2.**

```text
  twice (twice double) 1
= twice double (twice double 1)       definición de twice, con f = twice double
= twice double (double (double 1))    definición de twice
= twice double (double (1 + 1))       definición de double
= twice double (double 2)             aritmética
= twice double (2 + 2)                definición de double
= twice double 4                      aritmética
= double (double 4)                   definición de twice
= double (4 + 4)                      definición de double
= double 8                            aritmética
= 8 + 8                               definición de double
= 16                                  aritmética
```

En la primera línea se usa la aplicación parcial: `twice double` es una función de `Nat` en `Nat`, y por eso puede ser el argumento `f` del `twice` de fuera. Duplicar dos veces, dos veces, es multiplicar por 16. Lean lo confirma:

```lean
#eval twice square 3            -- 81
#eval twice (twice double) 1    -- 16
```

**3.** En Python, `f` puede tener efectos: modificar una variable global, como `next_id` en la motivación, leer la entrada o consultar el reloj. Entonces dos llamadas con el mismo argumento pueden devolver valores distintos, y además `f(x) + f(x)` produce los efectos dos veces y `2 * f(x)`, una. En Lean, una función `f : Nat → Nat` es pura: `f x` depende solo de `x`. Las dos apariciones de `f x` en `f x + f x` valen lo mismo, y sustituir una expresión por otra del mismo valor no cambia nada, porque no hay nada más que el valor.

## Ejercicio 7.7

```lean
def isLeapYear (year : Nat) : Bool :=
  year % 4 == 0 && (year % 100 != 0 || year % 400 == 0)

def daysInFebruary (year : Nat) : Nat :=
  if isLeapYear year then 29 else 28

#eval isLeapYear 2024        -- true
#eval isLeapYear 1900        -- false
#eval isLeapYear 2000        -- true
#eval daysInFebruary 2026    -- 28
```

La condición traduce el enunciado: divisible entre 4 y, además, o no es divisible entre 100 o lo es entre 400. La condición del `if` de `daysInFebruary` es un `Bool`, no una proposición; el `if` admite las dos cosas.

Una versión con condicionales encadenados, quizá más fácil de leer:

```lean
def isLeapYear' (year : Nat) : Bool :=
  if year % 400 == 0 then true
  else if year % 100 == 0 then false
  else year % 4 == 0

#eval isLeapYear' 1900    -- false
#eval isLeapYear' 2000    -- true
```

## Ejercicio 7.8

```lean
def formatPrice (cents : Nat) : String :=
  let euros := cents / 100
  let rest := cents % 100
  s!"{euros},{pad rest} €"
where
  pad (n : Nat) : String :=
    if n < 10 then s!"0{n}" else s!"{n}"

def withDiscount (percent cents : Nat) : Nat :=
  cents * (100 - percent) / 100

#eval formatPrice 1205                       -- "12,05 €"
#eval formatPrice 99                         -- "0,99 €"
#eval formatPrice (withDiscount 20 1205)     -- "9,64 €"
```

`formatPrice` tiene la misma estructura que `clock`, del ejemplo trabajado. En `withDiscount` el orden de las operaciones importa: hay que multiplicar antes de dividir. `cents / 100 * (100 - percent)` perdería los céntimos en la división entera antes de aplicar el descuento. Como `/` y `*` tienen la misma precedencia y asocian a la izquierda, `cents * (100 - percent) / 100` ya significa `(cents * (100 - percent)) / 100`.

La resta truncada hace aquí algo razonable por casualidad: con un descuento mayor que 100, `100 - percent` es `0` y el precio queda en `0`, no en una cantidad negativa.

```lean
#eval withDiscount 150 1205    -- 0
```

¿Por qué `Nat` y no `Float`? Porque las cantidades de dinero son exactas y la coma flotante no lo es: `0.1 + 0.2 == 0.3` es `false`, y los errores de redondeo se acumulan al sumar muchos precios. Con un `Nat` de céntimos, las sumas y los productos son exactos y sin límite de tamaño, el tipo excluye los precios negativos, y los únicos redondeos son los que tú escribes con `/`. Hay además un motivo propio de este libro: sobre `Nat` se puede demostrar, y sobre `Float` casi nada.

## Ejercicio 7.9

**1.**

```lean
namespace Circle

def pi : Float := 3.14159

section
variable (r : Float)

def area : Float := pi * r * r
def perimeter : Float := 2 * pi * r

end

end Circle

#eval Circle.area 2         -- 12.566360
#eval Circle.perimeter 2    -- 12.566360
```

La sección sin nombre limita el alcance de `variable`. Aquí no es imprescindible, porque `variable` tampoco sobrevive al `end Circle`, pero deja claro a qué definiciones afecta.

**2.**

```lean
#check Circle.area    -- Circle.area (r : Float) : Float
#check Circle.pi      -- Circle.pi : Float
```

`area` tiene el parámetro `r` porque lo menciona. `pi` no lo tiene, y no lo tendría aunque estuviera definida después de la línea `variable`: Lean añade a cada definición solo las variables que esa definición usa.

**3.** Hay que definirla **fuera** de `namespace Circle`:

```lean
def Float.squared (x : Float) : Float := x * x

#eval (1.5 : Float).squared    -- 2.250000
```

La notación `(1.5 : Float).squared` busca una función que se llame exactamente `Float.squared`. Dentro de `namespace Circle`, todas las definiciones reciben el prefijo `Circle.`, también las que ya llevan un punto en el nombre. La función se llamaría `Circle.Float.squared`, y la notación de punto no la encontraría. Este es el archivo de prueba:

```lean
namespace Circle

def Float.squared (x : Float) : Float := x * x

#eval (1.5 : Float).squared

end Circle
```

Y esta, la respuesta de Lean:

```text
Pruebas.lean:5:20: error(lean.invalidField): Invalid field `squared`: The environment does not contain `Float.squared`, so it is not possible to project the field `squared` from an expression
  1.5
of type `Float`
```

El mensaje lo dice con precisión: en el entorno no hay nada llamado `Float.squared`. Lo que hay es `Circle.Float.squared`, como muestra `#check Circle.Float.squared`. Es el mismo mensaje que da Lean cuando te equivocas al teclear el nombre de una función tras un punto, y lo viste en el ejercicio 6.6.

La regla práctica: una función pensada para usarse con punto sobre valores del tipo `T` debe llamarse `T.nombre`, sin más prefijos, y para eso se define en el nivel superior o dentro de `namespace T`.
