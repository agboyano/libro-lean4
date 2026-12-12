# Soluciones del capítulo 9

Soluciones de los ejercicios de [Recursión y totalidad](09-recursion-y-totalidad.md). El código está en `codigo/Cap09_Soluciones.lean`, comprobado con la toolchain `leanprover/lean4:v4.36.0`. Casi todos los ejercicios admiten varias soluciones correctas; si la tuya da los mismos resultados y Lean la acepta sin avisos, es buena.

## Ejercicio 9.1

```lean
def powerOfTwo : Nat → Nat
  | 0 => 1
  | n + 1 => 2 * powerOfTwo n

def sumOdds : Nat → Nat
  | 0 => 0
  | n + 1 => sumOdds n + (2 * n + 1)

def isMultipleOfThree : Nat → Bool
  | 0 => true
  | 1 => false
  | 2 => false
  | n + 3 => isMultipleOfThree n

#eval powerOfTwo 10           -- 1024
#eval sumOdds 5               -- 25
#eval sumOdds 12              -- 144
#eval isMultipleOfThree 21    -- true
#eval isMultipleOfThree 22    -- false
```

En `sumOdds`, el impar que se añade al pasar de `n` a `n + 1` es el que ocupa el lugar `n + 1`, que es `2 * n + 1`: el primero es 1, el segundo 3, el tercero 5. El cálculo a mano:

```text
  sumOdds 3
= sumOdds 2 + 5                  segunda alternativa, con n = 2
= (sumOdds 1 + 3) + 5            segunda alternativa, con n = 1
= ((sumOdds 0 + 1) + 3) + 5      segunda alternativa, con n = 0
= ((0 + 1) + 3) + 5              primera alternativa
= 9                              aritmética
```

Los resultados 25 y 144 no son casualidad: la suma de los `n` primeros impares es `n * n`. Lean lo ha calculado para dos valores; demostrarlo para todos es un ejercicio clásico de inducción, y con la sección 9.6 ya sabes qué forma tendrá la prueba.

Si en `isMultipleOfThree` se dejan solo las alternativas `0` y `n + 3`, faltan los naturales a los que se llega restando de tres en tres sin pasar por el cero:

```text
Pruebas.lean:2:2: error: Missing cases:
(Nat.succ Nat.zero)
(Nat.succ (Nat.succ Nat.zero))
```

Son el 1 y el 2. Es el mismo defecto que el de `half` en la sección 9.1.

## Ejercicio 9.2

```lean
def MyList.maximum : MyList → Nat
  | .nil => 0
  | .cons head tail => max head tail.maximum

def MyList.contains (l : MyList) (x : Nat) : Bool :=
  match l with
  | .nil => false
  | .cons head tail => head == x || tail.contains x

def MyList.doubleAll : MyList → MyList
  | .nil => .nil
  | .cons head tail => .cons (2 * head) tail.doubleAll
```

Las tres siguen la receta: una alternativa para `nil`, otra para `cons`, y una llamada recursiva sobre la cola. En `MyList.contains` hay un parámetro, `x`, que no cambia de una llamada a otra; por eso es cómodo darle nombre antes de los dos puntos y examinar solo la lista. Como `||` no evalúa su segundo operando cuando el primero es `true` (sección 7.6), la búsqueda se detiene en cuanto encuentra el elemento.

El `0` de `maximum` para la lista vacía es una decisión como la de `7 / 0`: la lista vacía no tiene máximo, y la función tiene que devolver algo. Aquí además es una elección cómoda, porque `max 0 n` es `n`.

## Ejercicio 9.3

```lean
def Tree.depth : Tree → Nat
  | .leaf => 0
  | .node left _ right => 1 + max left.depth right.depth

def Tree.mirror : Tree → Tree
  | .leaf => .leaf
  | .node left value right => .node right.mirror value left.mirror

def Tree.contains (t : Tree) (x : Nat) : Bool :=
  match t with
  | .leaf => false
  | .node left value right =>
    if x == value then true
    else if x < value then left.contains x
    else right.contains x
```

`depth` y `mirror` tienen dos llamadas recursivas, una por subárbol. `Tree.contains` tiene dos en el texto, pero en cada ejecución hace una sola: en un árbol de búsqueda, si `x` es menor que la raíz solo puede estar a la izquierda. Baja por una única rama, y hace tantos pasos como profundidad tenga el árbol, no tantos como nodos. Si el árbol no fuera de búsqueda, la función podría responder `false` aunque el número estuviera: `smallTree.mirror.contains 1` da `false`.

## Ejercicio 9.4

Lean acepta `r1`, `r3` y `r4`, y rechaza `r2` y `r5`.

- `r1` es estructural: las llamadas reciben `n` y `n + 1`, partes de `n + 2`. Es la sucesión de Fibonacci con otros valores iniciales.
- `r2` se llama con `n + 1`, que es el argumento entero y no una parte suya. La función no termina para ningún argumento distinto de cero. El mensaje acaba con un enunciado elocuente:

```text
n : Nat
⊢ False
```

El enunciado que Lean tendría que demostrar para dar por buena la llamada ha quedado reducido a `False`: tendría que demostrar lo falso.

- `r3` no es estructural, porque `n / 2` no es una parte de `n + 1`. Lean la acepta de todos modos: al no ver recursión estructural, prueba él solo con la medida «el argumento» y consigue demostrar que `n / 2` es menor que `n + 1`. Es el comportamiento descrito en «Cuándo hace falta escribirla» (sección 9.4). Siguiendo la costumbre del libro, convendría añadirle `termination_by`.
- `r4` tampoco es estructural, aunque lo parezca. `n - 1` es el resultado de una resta, no una parte de `n` obtenida con un patrón. Lean la acepta por el segundo método, demostrando que `n - 1` es menor que `n` cuando `n` no es `0`. La versión estructural de la misma función se escribe con los patrones `0` y `k + 1`.
- `r5` reconstruye en la llamada el mismo valor que acaba de desmontar: `.cons head tail` es la lista entera. El mensaje acaba igual que el de `r2`, con `⊢ False`.

La que tarda es `r1`. Cada llamada hace otras dos, sobre argumentos una y dos unidades menores, así que el número de llamadas crece como la propia sucesión de Fibonacci: se multiplica por algo más de 1,6 cada vez que el argumento sube uno. En la máquina del libro, `r1 30` tarda medio segundo y `r1 33`, dos; `r1 50` tardaría horas. Es total y Lean la acepta sin objeción: la totalidad no dice nada del coste.

## Ejercicio 9.5

```lean
def factorialAcc (n : Nat) : Nat :=
  go n 1
where
  go : Nat → Nat → Nat
    | 0, acc => acc
    | k + 1, acc => go k (acc * (k + 1))

def MyList.sumAcc (l : MyList) : Nat :=
  go l 0
where
  go : MyList → Nat → Nat
    | .nil, acc => acc
    | .cons head tail, acc => go tail (acc + head)

def fibFast (n : Nat) : Nat :=
  go n 0 1
where
  go : Nat → Nat → Nat → Nat
    | 0, a, _ => a
    | k + 1, a, b => go k b (a + b)

#eval factorialAcc 5        -- 120
#eval oneTwoThree.sumAcc    -- 6
#eval fibFast 20            -- 6765
#eval fibFast 90            -- 2880067194370816120
```

El valor inicial del acumulador es el resultado del caso base de la versión sin acumulador: 1 para el producto, 0 para la suma.

En `fibFast`, los acumuladores `a` y `b` son dos términos consecutivos de la sucesión, que empiezan siendo `fib 0` y `fib 1`. Cada llamada avanza un puesto: el par `a`, `b` pasa a ser `b`, `a + b`. Tras `n` pasos, `a` es `fib n`. Es el bucle que cualquiera escribiría en Python con dos variables, y hace `n` pasos, no un número que se multiplica con cada unidad. Por eso `fibFast 90` responde al instante.

Las tres funciones `go` son estructurales en su primer argumento.

## Ejercicio 9.6

```lean
def countDigits (n : Nat) : Nat :=
  go n 0
where
  go (n count : Nat) : Nat :=
    if n = 0 then count else go (n / 10) (count + 1)
  termination_by n

def digitSum (n : Nat) : Nat :=
  if n = 0 then 0 else n % 10 + digitSum (n / 10)
termination_by n

def sumRange (lo hi : Nat) : Nat :=
  if lo < hi then lo + sumRange (lo + 1) hi else 0
termination_by hi - lo

#eval countDigits 12345    -- 5
#eval countDigits 0        -- 0
#eval digitSum 12345       -- 15
#eval sumRange 3 6         -- 12
#eval sumRange 6 3         -- 0
```

En `countDigits`, las dos variables del bucle, `n` y `count`, son los dos argumentos de `go`; la condición del `while` es la del `if`, negada; y el cuerpo del bucle es la llamada recursiva, con los valores nuevos de las variables. La cláusula `termination_by` de una función auxiliar va con ella, dentro del `where`. La medida es `n`: aunque `count` crece, `n / 10` es menor que `n` cuando `n` no es cero.

La condición está escrita con `n = 0` y no con `n == 0`, como pedía la advertencia de la sección 9.4. También habría servido `0 < n`, intercambiando las ramas.

En `sumRange` crece `lo`, y lo que decrece es la distancia a `hi`. La medida `hi - lo` funciona porque la llamada está en la rama en la que `lo` es menor que `hi`: ahí `hi - (lo + 1)` es menor que `hi - lo`. Fuera de esa rama no lo sería, porque la resta truncada daría cero en los dos lados.

## Ejercicio 9.7

1. (a) `half(7)` no termina: es la primera exigencia. Que en la práctica acabe en `RecursionError` es un límite de la implementación, no un resultado. (b) `loose_area(typo)` termina, pero no en un valor: acaba en una excepción. Es la segunda. (c) `noProofs[0]` termina en un valor, `undefined`, que no es del tipo anunciado, `never`. Es la tercera.

2. La definición es una ecuación entre `loop n` y `loop n + 1`, válida para todo `n`. Para `n = 0` dice que `loop 0` es igual a `loop 0 + 1`. Como `loop 0` es de tipo `Nat`, es un natural; llámalo `m`. La ecuación dice que `m` es igual a `m + 1`. No hace falta saber cuánto vale `m`, ni ejecutar nada: basta con que la definición se haya aceptado y con poder sustituir un lado por otro.

3. Con `partial`, Lean no pone esa ecuación a disposición del razonamiento. Registra `loop` como una función opaca de tipo `Nat → Nat`, de la que no se sabe nada más. El cuerpo solo lo usa el compilador. Sin la ecuación no hay contradicción: hay funciones de `Nat` en `Nat` de sobra, y `loop` podría ser cualquiera de ellas.

4. `Nat → Nat` está habitado: por ejemplo, por `fun n => n`. `Nat → Impossible` no lo está, porque una función de ese tipo, aplicada a `0`, daría un valor de `Impossible`, y no hay ninguno. Al aceptar un `partial def`, Lean afirma «existe una función de este tipo» sin mirar el cuerpo, y solo puede afirmarlo de un tipo que sepa habitado. Si lo afirmara de `Nat → Impossible`, habría creado un habitante del tipo vacío por decreto.

## Ejercicio 9.8

```lean
def Tree.build (lo hi : Nat) : Tree :=
  if lo < hi then
    let mid := (lo + hi) / 2
    .node (Tree.build lo mid) mid (Tree.build (mid + 1) hi)
  else .leaf
termination_by hi - lo

#eval Tree.build 0 3
-- Tree.node (Tree.node (Tree.leaf) 0 (Tree.leaf)) 1 (Tree.node (Tree.leaf) 2 (Tree.leaf))
#eval (Tree.build 0 3).toList
-- MyList.cons 0 (MyList.cons 1 (MyList.cons 2 (MyList.nil)))
#eval (Tree.build 0 1000).depth    -- 10
#eval (Tree.build 5 5).depth       -- 0
```

La medida es la anchura del intervalo, como en `search`. Hay dos llamadas, y Lean comprueba las dos: que `mid - lo` es menor que `hi - lo`, y que `hi - (mid + 1)` también, sabiendo que `lo` es menor que `hi` y que `mid` es el punto medio. Cada llamada recibe un intervalo de la mitad de anchura, más o menos, y por eso mil números caben en un árbol de profundidad 10.

```lean
def chain : Nat → Tree
  | 0 => .leaf
  | n + 1 => (chain n).insert n

#eval (chain 1000).depth    -- 1000
```

`chain 1000` inserta 0, 1, 2… en ese orden. Cada número es mayor que todos los anteriores, así que `Tree.insert` baja siempre por la derecha y lo cuelga al final: el árbol es una lista disfrazada, con mil nodos en fila. Tiene los mismos valores que `Tree.build 0 1000` y cien veces su profundidad.

Para `MyList.sort` es el peor caso. `MyList.toTree` inserta los elementos uno a uno; si llegan ordenados (o en orden inverso), cada inserción recorre todos los nodos que ya hay, y el total de pasos es proporcional al cuadrado de la longitud. Con datos desordenados el árbol sale más repartido y la ordenación es mucho más rápida. Lean garantiza que `MyList.sort` termina siempre; cuánto tarda es asunto de quien diseña el algoritmo.
