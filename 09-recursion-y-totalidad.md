# Capítulo 9. Recursión y totalidad

## Objetivos de aprendizaje

Al terminar este capítulo sabrás:

- escribir funciones recursivas sobre `Nat`, sobre listas y sobre árboles, con `match` o por ecuaciones, y explicar por qué Lean las acepta sin pedir nada;
- decir qué es una parte de un valor, reconocer si una llamada recursiva es estructural y explicar qué la distingue de la recursión habitual con `n - 1`;
- transformar una función recursiva en otra con acumulador, y decir qué se gana con la recursión de cola;
- explicar qué se rompería si Lean aceptara una función que no termina o un análisis por casos incompleto, y relacionarlo con las pruebas de lo falso del capítulo 4;
- indicar con `termination_by` la medida que decrece en una recursión que no es estructural, y leer el mensaje con el que Lean dice que no ha podido comprobarlo;
- usar `partial` cuando no hay otra salida, sabiendo qué se pierde.

## Prerrequisitos

Del registro de conceptos, este capítulo usa:

- del [capítulo 8](08-datos.md): `inductive`, los constructores, `match` y la exhaustividad (`Missing cases`); los tipos `MyList` y `Tree`; `Nat.zero` y `Nat.succ`; el tipo sin constructores `Impossible` y `nomatch`;
- del [capítulo 7](07-expresiones-y-funciones.md): `def`, `if … then … else`, `let`, `where`, las comparaciones, el razonamiento ecuacional y la aritmética de `Nat` (resta truncada, `n / 0 = 0`);
- del [capítulo 4](04-la-correspondencia.md), sección 4.6: las definiciones de función total, lenguaje total y consistencia, y el catálogo de «pruebas de lo falso» de Python y TypeScript;
- del [capítulo 1](01-tipos-habitados.md), sección 1.5: las dos trampas que permiten implementar cualquier firma, la excepción y la recursión sin fin.

Los ejemplos están en `codigo/Cap09.lean`, y las comparaciones con Python y TypeScript, en `codigo/cap09.py` y `codigo/cap09.ts`. `Cap09.lean` repite al principio las declaraciones de `MyList`, `Tree` e `Impossible`, para poder ejecutarse solo.

## Motivación: una función que pasa el verificador y no responde

Esta función calcula la mitad de un número, restando de dos en dos:

```python
def half(n: int) -> int:
    if n == 0:
        return 0
    return 1 + half(n - 2)
```

```typescript
function half(n: number): number {
  if (n === 0) {
    return 0;
  }
  return 1 + half(n - 2);
}
```

`mypy --strict`, pyright y `tsc --strict` la aceptan, y con razón según sus reglas: recibe un entero, y todo lo que devuelve es un entero. `half(6)` responde `3`. `half(7)` no responde: pasa por 5, 3, 1, −1, −3… y no encuentra nunca el cero. Python la interrumpe al cabo de unas mil llamadas con `RecursionError: maximum recursion depth exceeded`, y Node, con `RangeError: Maximum call stack size exceeded`.

Es un error de programación corriente. Pero mírala con los ojos de la Parte I. La firma `half(n: int) -> int` promete un entero para cada entero, y para la mitad de ellos no entrega nada. Es la segunda trampa de la sección 1.5, cometida esta vez sin querer. Allí la usamos adrede para «implementar» la conversa, y en la sección 4.6, para fabricar un habitante del tipo vacío. El verificador no distingue el descuido de la trampa, porque no comprueba que una función termine.

Lean sí lo comprueba. El capítulo 7 dijo, a propósito de `7 / 0`, que en Lean toda función debe dar un resultado para todos sus argumentos; el capítulo 8 lo repitió al presentar la exhaustividad de `match`, y dejó sin explicar por qué Lean aceptaba `MyList.length`, una función que se llama a sí misma. Este capítulo salda las tres deudas, y explica qué tiene que ver todo ello con que Lean sirva para demostrar.

## 9.1 Recursión estructural

### Recursión sobre `Nat`

Una función es *recursiva* cuando su definición se usa a sí misma. El capítulo 8 enseñó una, `MyList.length`, y dijo qué forma tenía: una alternativa por constructor, y una llamada recursiva por cada aparición del tipo dentro de sí mismo. Esa receta es la idea de toda esta sección: **la forma de la función copia la forma del tipo**.

Apliquémosla a `Nat`, que es un tipo inductivo con dos constructores (sección 8.5): `Nat.zero`, sin datos, y `Nat.succ`, que guarda otro natural. El ejemplo de siempre es el factorial: $0! = 1$ y $(k+1)! = (k+1) \cdot k!$.

```lean
def factorial (n : Nat) : Nat :=
  match n with
  | .zero => 1
  | .succ k => (k + 1) * factorial k

#eval factorial 5     -- 120
#eval factorial 25    -- 15511210043330985984000000
```

Compárala con la función sobre listas:

| | `MyList.length` | `factorial` |
|---|---|---|
| Constructor sin datos del mismo tipo | `.nil` | `.zero` |
| Constructor que guarda un valor del mismo tipo | `.cons _ tail` | `.succ k` |
| Llamada recursiva | sobre `tail` | sobre `k` |

El patrón `.succ k` coincide con cualquier natural que no sea el cero, y da el nombre `k` a su anterior. Si `n` vale 5, coincide con `k = 4`. Es importante ver lo que *no* ocurre: no se ha hecho ninguna resta. El 5 es `Nat.succ 4`, y el patrón se limita a desmontarlo, igual que `.cons _ tail` saca la cola de una lista sin calcular nada.

La evaluación de `factorial` sigue las reglas de siempre: sustituir un nombre por su definición, y un `match` sobre un valor construido, por la alternativa que coincide.

```text
  factorial 3
= 3 * factorial 2                  segunda alternativa, con k = 2
= 3 * (2 * factorial 1)            segunda alternativa, con k = 1
= 3 * (2 * (1 * factorial 0))      segunda alternativa, con k = 0
= 3 * (2 * (1 * 1))                primera alternativa
= 6                                aritmética
```

### Por qué Lean la acepta

En la sección 7.2 quedó dicho que una definición solo puede usar nombres definidos antes. `factorial` usa `factorial`, que está a medio definir. Lean lo permite, pero no a cualquier precio: antes de aceptar una definición recursiva comprueba que su evaluación termina siempre. Con `factorial` lo comprueba así:

- la función examina su argumento `n` con un `match`;
- la única llamada recursiva está en la alternativa `.succ k`, y recibe `k`;
- `k` es una *parte* de `n`: lo que queda al quitarle un constructor `Nat.succ`.

Cada llamada recibe, pues, un valor con un constructor menos que la anterior. Y un valor de un tipo inductivo es finito: como vimos en la sección 8.5, se ha construido en un número finito de pasos a partir de un caso base. Quitando constructores de uno en uno se llega por fuerza al final.

La palabra «parte» lleva todo el peso, así que conviene fijarla.

> **Definición (Parte de un valor).** Las *partes* de un valor de un tipo inductivo son los valores de ese mismo tipo que guarda su constructor, y las partes de estos.

| Valor | Sus partes | No son partes |
|---|---|---|
| `Nat.succ k` | `k`, y las partes de `k` | |
| `MyList.cons head tail` | `tail`, y las partes de `tail` | `head`, que es un `Nat` |
| `Tree.node left value right` | `left`, `right`, y las partes de ambos | `value`, que es un `Nat` |

Una parte se obtiene con un patrón, que le quita al valor uno o varios constructores. No se obtiene calculando.

> **Definición (Recursión estructural).** Una función es *recursiva estructural* (structurally recursive) si hay uno de sus argumentos, el mismo en todas las llamadas, tal que cada llamada recursiva recibe en su lugar una parte de él. Lean acepta toda definición recursiva estructural sin pedir ninguna justificación.

Unos casos, para afinar el criterio. `f` es la función que se está definiendo:

| Llamada recursiva | En la alternativa | ¿Estructural? |
|---|---|---|
| `factorial k` | `.succ k` | Sí: `k` es una parte de `Nat.succ k` |
| `tail.length` | `.cons _ tail` | Sí: `tail` es una parte de la lista |
| `f (n - 1)`, `f (n / 2)` | cualquiera | No: el argumento sale de una cuenta, no de un patrón |
| `f (k + 2)` | `.succ k` | No: `k + 2` no es una parte de `Nat.succ k`; es mayor |

La comprobación es puramente sintáctica. Lean no «entiende» qué calcula `factorial`, ni ejecuta nada: mira de dónde sale el argumento de cada llamada recursiva. Que una llamada no sea estructural no condena la función. Significa que su terminación necesita otro argumento, y de eso trata la sección 9.4.

### La solución habitual, y lo que cambia

En casi cualquier otro lenguaje el factorial se escribe con una comparación y una resta:

```python
def factorial(n: int) -> int:
    if n == 0:
        return 1
    return n * factorial(n - 1)
```

Se parece mucho a la versión de Lean, y la diferencia es fácil de pasar por alto. Aquí la llamada recursiva recibe `n - 1`, que es el resultado de una cuenta. Que ese resultado esté «más cerca del final», y que la cadena de restas pase alguna vez por el cero, son hechos de la aritmética que nadie ha comprobado. De hecho son falsos: `factorial(-1)` pasa por −2, −3, −4… y acaba en `RecursionError`. Es el defecto de `half` en la motivación, y mypy acepta la función por la misma razón.

En la versión de Lean no hay nada que comprobar sobre la aritmética, porque no hay aritmética. `k` no se calcula a partir de `n`: estaba dentro de `n`, y el patrón lo saca. Es menor por construcción. Y el argumento problemático no existe: no hay ningún `Nat` que no sea ni `Nat.zero` ni el `Nat.succ` de otro. Un tipo inductivo y una función que copia su forma dan la terminación gratis; eso es lo que hace tan cómoda la recursión estructural, y es la razón de que Lean la busque antes que ninguna otra cosa.

Lean admite también la versión con `n - 1`. Entonces la recursión deja de ser estructural y hay que justificar que `n - 1` es menor que `n`, cosa que a veces Lean hace solo y a veces no (sección 9.4).

### La escritura habitual: `0` y `k + 1`

Nadie escribe `.zero` y `.succ k`. Para los naturales Lean admite una escritura más cercana a las matemáticas, y es la que el libro usará desde aquí.

> **Nuevo concepto (Los patrones `0` y `k + 1`).** Sobre un `Nat`, el patrón `0` significa `Nat.zero` y el patrón `k + 1` significa `Nat.succ k`: coincide con cualquier natural que no sea el cero, y da el nombre `k` a su anterior. Entre los dos cubren todos los naturales.

```lean
def factorial' (n : Nat) : Nat :=
  match n with
  | 0 => 1
  | k + 1 => (k + 1) * factorial' k

#eval factorial' 5    -- 120
```

`factorial'` es la misma función que `factorial`, con los mismos dos patrones escritos de otra manera. El `k + 1` de la izquierda de la flecha no es una suma que Lean tenga que deshacer: es el constructor `Nat.succ`, con otra ropa. Del mismo modo, `k + 2` es `Nat.succ (Nat.succ k)`, y así sucesivamente. Cuando un patrón con `+` te haga dudar, tradúcelo a constructores.

### Definiciones por ecuaciones

Una función que empieza por un `match` sobre su argumento es tan frecuente que Lean tiene una forma abreviada de escribirla:

```lean
def sumTo : Nat → Nat
  | 0 => 0
  | n + 1 => (n + 1) + sumTo n

#eval sumTo 100    -- 5050
```

> **Nuevo concepto (Definición por ecuaciones).** Si en una definición se escribe el tipo completo de la función, con sus flechas, y a continuación las alternativas directamente, sin `:=` ni `match`, cada alternativa describe el resultado para los argumentos que coinciden con su patrón. Es una abreviatura de la definición con parámetros y `match`.

`sumTo` suma los naturales de 0 a `n`. Sus dos alternativas se leen como dos ecuaciones: `sumTo 0` es `0`, y `sumTo (n + 1)` es `(n + 1) + sumTo n`. Fíjate en que el argumento no tiene nombre fuera de los patrones; no lo necesita.

Las dos formas se pueden mezclar. Los parámetros que van antes de los dos puntos tienen nombre y valen para todas las alternativas; los que van después se examinan con los patrones:

```lean
def power (base : Nat) : Nat → Nat
  | 0 => 1
  | n + 1 => base * power base n

#eval power 2 10    -- 1024
#check (power)      -- power : Nat → Nat → Nat
```

Son cuatro líneas, y en ellas trabajan a la vez tres ideas que conviene separar:

- **Currificación** (sección 7.3). El tipo es `Nat → Nat → Nat`: `power` recibe la base y devuelve una función, que es la que recibe el exponente. Las dos alternativas definen esa segunda función, `power base`.
- **Patrones.** `0` y `n + 1` son los dos constructores de `Nat`, y examinan el exponente. La base no se examina: tiene nombre, y es la misma en las dos alternativas.
- **Recursión estructural.** La llamada `power base n` recibe, en el lugar del exponente, la parte `n` de `n + 1`. La base viaja sin cambios. No hay que decir en qué argumento es estructural la recursión: Lean busca uno que sirva.

```lean
#check power 2         -- power 2 : Nat → Nat
#eval (power 2) 10     -- 1024
```

`power 2` es una función completa, «dos elevado a», y aplicarla a `10` es el segundo paso de `power 2 10`.

Un patrón puede quitar más de un constructor, y entonces la llamada recursiva puede recibir una parte de una parte. La sucesión de Fibonacci necesita los dos anteriores:

```lean
def fib : Nat → Nat
  | 0 => 0
  | 1 => 1
  | n + 2 => fib n + fib (n + 1)

#eval fib 20    -- 6765
```

El patrón `n + 2` es `Nat.succ (Nat.succ n)`. Las dos llamadas reciben `n` y `n + 1`, que son partes de `n + 2`, y la definición es estructural. Los tres patrones cubren todos los naturales: el cero, el uno, y los que son el siguiente del siguiente de alguien.

### La mitad, en Lean

Ya se puede transcribir la función `half` de la motivación:

```lean
def half : Nat → Nat
  | 0 => 0
  | n + 2 => 1 + half n
```

Lean la rechaza, y el motivo es el defecto que en Python apareció al ejecutar:

```text
Pruebas.lean:2:2: error: Missing cases:
(Nat.succ Nat.zero)
```

Falta el caso `Nat.succ Nat.zero`, o sea, el 1. Todo impar acaba ahí al restar de dos en dos, y la definición no dice qué hacer con él. Lo que en Python era una ejecución que no acaba, aquí es un caso que falta, detectado sin ejecutar nada. Al añadirlo, la función queda completa:

```lean
def half : Nat → Nat
  | 0 => 0
  | 1 => 0
  | n + 2 => 1 + half n

#eval half 6    -- 3
#eval half 7    -- 3
```

Ha habido que decidir cuánto vale la mitad de 1. La decisión estaba pendiente también en Python; allí nadie obligó a tomarla.

### Recursión mutua

Dos funciones pueden llamarse la una a la otra. Como cada definición solo puede usar nombres anteriores, hay que declararlas juntas, en un bloque `mutual … end`:

```lean
mutual
  def isEven : Nat → Bool
    | 0 => true
    | n + 1 => isOdd n

  def isOdd : Nat → Bool
    | 0 => false
    | n + 1 => isEven n
end

#eval isEven 10    -- true
#eval isOdd 10     -- false
```

Lean comprueba la terminación del bloque entero, y aquí la ve por lo mismo que antes: cada llamada, sea a la propia función o a la compañera, recibe una parte del argumento. Basta por ahora con saber que existe.

## 9.2 Listas y árboles; acumuladores y recursión de cola

### Recursión sobre listas

Nada de lo dicho depende de `Nat`, y ya puede explicarse la función que el capítulo 8 adelantó:

```lean
def MyList.length (l : MyList) : Nat :=
  match l with
  | .nil => 0
  | .cons _ tail => 1 + tail.length

#eval oneTwoThree.length    -- 3
```

La llamada recursiva, `tail.length`, recibe `tail`, que es una parte de `l`: el segundo dato con el que se construyó el `cons`. La recursión es estructural, y Lean la acepta por la misma razón que `factorial`. Una lista es finita, y cada llamada recibe una con un `cons` menos.

La suma de los elementos tiene la misma forma, escrita ahora por ecuaciones:

```lean
def MyList.sum : MyList → Nat
  | .nil => 0
  | .cons head tail => head + tail.sum

#eval oneTwoThree.sum    -- 6
```

Para concatenar dos listas hay dos argumentos. En una definición por ecuaciones, los patrones de cada alternativa se separan con comas, como en `match a, b with`:

```lean
def MyList.append : MyList → MyList → MyList
  | .nil, other => other
  | .cons head tail, other => .cons head (tail.append other)

#eval oneTwoThree.append (.cons 4 .nil)
-- MyList.cons 1 (MyList.cons 2 (MyList.cons 3 (MyList.cons 4 (MyList.nil))))
```

La recursión es estructural en el primer argumento; el segundo viaja sin cambios, y Lean no necesita que nadie le diga cuál es cuál.

Las tres funciones siguen la receta que anunciaba la sección 8.5: una alternativa por constructor, y una llamada recursiva por cada dato del constructor que sea del mismo tipo.

### Recursión sobre árboles

El constructor `node` contiene dos árboles, así que la receta da dos llamadas recursivas:

```lean
def Tree.size : Tree → Nat
  | .leaf => 0
  | .node left _ right => left.size + 1 + right.size

def Tree.toList : Tree → MyList
  | .leaf => .nil
  | .node left value right => left.toList.append (.cons value right.toList)

def smallTree : Tree :=
  .node (.node .leaf 1 .leaf) 2 (.node .leaf 3 .leaf)

#eval smallTree.size      -- 3
#eval smallTree.toList
-- MyList.cons 1 (MyList.cons 2 (MyList.cons 3 (MyList.nil)))
```

`Tree.size` cuenta los nodos. `Tree.toList` reúne los valores en una lista, de izquierda a derecha: primero los del subárbol izquierdo, luego el del nodo, luego los del derecho. Las dos son estructurales, porque `left` y `right` son partes del árbol examinado.

### Ejemplo trabajado: ordenar con un árbol

> **Ejemplo.** Queremos ordenar una `MyList` de menor a mayor. Lo haremos con un árbol binario de búsqueda: un árbol en el que, en cada nodo, los valores del subárbol izquierdo son menores que el del nodo, y los del derecho, mayores o iguales.

El plan tiene tres pasos, y cada uno es una función recursiva estructural.

Primero, insertar un número en un árbol de búsqueda de modo que siga siéndolo. Se compara con la raíz y se baja por el lado que corresponda, hasta dar con una hoja:

```lean
def Tree.insert (t : Tree) (x : Nat) : Tree :=
  match t with
  | .leaf => .node .leaf x .leaf
  | .node left value right =>
    if x < value then .node (left.insert x) value right
    else .node left value (right.insert x)
```

Hay dos llamadas recursivas en el texto, pero en cada ejecución se hace una sola, la de la rama del `if` que toque. Como los valores son inmutables, «insertar» significa construir un árbol nuevo: el nodo se rehace con uno de sus subárboles cambiado y el otro tal cual.

Segundo, insertar uno a uno todos los elementos de la lista, empezando por un árbol vacío:

```lean
def MyList.toTree : MyList → Tree
  | .nil => .leaf
  | .cons head tail => tail.toTree.insert head
```

Tercero, recorrer el árbol de izquierda a derecha, que es lo que hace `Tree.toList`. En un árbol de búsqueda, ese recorrido da los valores en orden. La ordenación es la composición de los dos últimos pasos:

```lean
def MyList.sort (l : MyList) : MyList :=
  l.toTree.toList

def unsorted : MyList := .cons 3 (.cons 1 (.cons 4 (.cons 1 (.cons 5 .nil))))

#eval unsorted.toTree.size    -- 5
#eval unsorted.sort
-- MyList.cons 1 (MyList.cons 1 (MyList.cons 3 (MyList.cons 4 (MyList.cons 5 (MyList.nil)))))
```

`MyList.sort` no es recursiva; usa dos funciones que lo son. Observa qué garantiza Lean y qué no. Garantiza que las cuatro funciones terminan y dan un resultado para toda lista y todo árbol. No garantiza que el resultado esté ordenado: eso es una propiedad que habría que enunciar y demostrar, y el [capítulo 24](24-verificacion.md) lo hará con otro algoritmo de ordenación.

### Acumuladores y recursión de cola

Vuelve a `sumTo`. En `(n + 1) + sumTo n`, la llamada recursiva no es lo último que se hace: cuando vuelve, queda una suma pendiente. El cálculo de `factorial 3` de la sección 9.1 lo mostraba: la expresión crece con cada llamada, y solo al llegar al caso base empiezan a hacerse las cuentas. Al ejecutar, cada operación pendiente ocupa sitio en la pila de llamadas.

Hay otra manera de escribir la suma: llevar el resultado parcial en un argumento más, el *acumulador* (accumulator), y hacer la cuenta antes de la llamada en lugar de después.

```lean
def sumToAcc (n : Nat) : Nat :=
  go n 0
where
  go : Nat → Nat → Nat
    | 0, acc => acc
    | k + 1, acc => go k (acc + (k + 1))

#eval sumToAcc 100         -- 5050
```

La función que hace el trabajo es la auxiliar `go`, definida con el `where` de la sección 7.4; aquí es recursiva, cosa que entonces no vimos. Su segundo argumento, `acc`, lleva la suma de lo ya recorrido. `sumToAcc` solo la pone en marcha con el acumulador a cero. En `go` se juntan tres cosas ya vistas: una definición local, dos patrones separados por comas y la recursión estructural en el primer argumento. Lo único nuevo es el papel del segundo.

```text
  sumToAcc 3
= go 3 0
= go 2 3        acc + (k + 1) = 0 + 3
= go 1 5        3 + 2
= go 0 6        5 + 1
= 6             primera alternativa
```

Esta vez la expresión no crece: en la segunda alternativa de `go`, la llamada recursiva es la expresión completa.

> **Definición (Recursión de cola).** Una llamada recursiva está *en posición de cola* si su resultado es directamente el resultado de la función, sin ninguna operación pendiente. Una función es *recursiva de cola* (tail recursive) si todas sus llamadas recursivas están en posición de cola.

Una llamada en posición de cola no necesita guardar nada para la vuelta, y, cuando la función se llama a sí misma, Lean la ejecuta como un salto: una función recursiva de cola no gasta pila, por muchas vueltas que dé. (No ocurre lo mismo entre funciones mutuamente recursivas: `isEven` e `isOdd` sí gastan pila.) La diferencia se nota con números grandes:

```lean
#eval sumTo 100000         -- 5000050000
#eval sumToAcc 10000000    -- 50000005000000
```

`sumToAcc` suma diez millones de números sin problema. `sumTo 10000000`, en cambio, interrumpe a Lean. En la máquina en la que se preparó este libro, el mensaje empieza así:

```text
libc++abi: terminating due to uncaught exception of type lean::throwable: deep recursion was detected at 'interpreter' (potential solution: increase elaboration stack size using the `lean --tstack` flag).
```

y continúa con más de un millón de líneas `sumTo`, una por llamada pendiente.

Las dos versiones son recursivas estructurales, y Lean acepta las dos por la misma razón: `go` quita un constructor a su primer argumento en cada llamada. La recursión de cola no tiene que ver con que la función esté bien definida. Tiene que ver con lo que cuesta ejecutarla.

> **Advertencia (totalidad no es rapidez, ni memoria).** Que Lean acepte una definición garantiza que su evaluación termina en un número finito de pasos. No dice cuántos, ni cuánta memoria necesitan. `sumTo 10000000` tiene un valor bien definido, aunque esa manera de calcularlo agote la pila. `fib 100` también, aunque con la definición de la sección 9.1 su cálculo no acabaría en toda una vida: cada llamada hace otras dos. El ejercicio 9.5 pide una versión con acumuladores que responde al instante.

> **Advertencia (nadie vigila la posición de cola).** Que una función sea recursiva de cola no figura en su tipo, y Lean no lo comprueba: en la versión 4.36.0 no hay ninguna anotación para exigirlo. Un cambio pequeño la pierde sin que nada avise. Si en la segunda alternativa de `go` se escribe `(k + 1) + go k acc`, la función sigue pasando el verificador y sigue dando `5050` para `100`, pero con diez millones agota la pila igual que `sumTo`. Algunos lenguajes permiten marcar una función para que el compilador la rechace si deja de ser recursiva de cola, como hace Scala con `@tailrec`. En Lean la defensa es otra: probar con una entrada grande las funciones que deban aguantarla, o escribir el recorrido con la notación `for` del capítulo 12, que suma esos diez millones de números sin gastar pila.

El acumulador cambia a veces el coste de forma más drástica. Invertir una lista con la receta de la sección anterior obliga a añadir la cabeza al final de la cola invertida, y `append` recorre entera su primera lista cada vez:

```lean
def MyList.reverseSlow : MyList → MyList
  | .nil => .nil
  | .cons head tail => tail.reverseSlow.append (.cons head .nil)

def MyList.reverse (l : MyList) : MyList :=
  go l .nil
where
  go : MyList → MyList → MyList
    | .nil, acc => acc
    | .cons head tail, acc => go tail (.cons head acc)

#eval oneTwoThree.reverseSlow
-- MyList.cons 3 (MyList.cons 2 (MyList.cons 1 (MyList.nil)))
#eval oneTwoThree.reverse
-- MyList.cons 3 (MyList.cons 2 (MyList.cons 1 (MyList.nil)))
```

`reverseSlow` hace un número de pasos proporcional al cuadrado de la longitud. `reverse` va pasando las cabezas de una lista a la otra, y hace un paso por elemento.

### Comparación con Python y TypeScript

Las tres maneras de sumar, en Python:

```python
def sum_to(n: int) -> int:
    if n == 0:
        return 0
    return n + sum_to(n - 1)


def sum_to_acc(n: int, acc: int = 0) -> int:
    if n == 0:
        return acc
    return sum_to_acc(n - 1, acc + n)


def sum_to_loop(n: int) -> int:
    acc = 0
    while n > 0:
        acc += n
        n -= 1
    return acc
```

`sum_to(900)` responde `405450`. `sum_to(10000)` se detiene con `RecursionError`: Python limita la profundidad de las llamadas, por omisión a 1000. Y `sum_to_acc(10000)` se detiene igual, aunque sea recursiva de cola, porque Python no trata de manera especial las llamadas en posición de cola. La única versión que aguanta diez millones de vueltas es la del bucle.

En TypeScript ocurre lo mismo, con otros números:

```typescript
function sumTo(n: number): number {
  if (n === 0) {
    return 0;
  }
  return n + sumTo(n - 1);
}

function sumToAcc(n: number, acc: number): number {
  if (n === 0) {
    return acc;
  }
  return sumToAcc(n - 1, acc + n);
}
```

En Node 22, `sumTo(5000)` responde `12502500`, y tanto `sumTo(100000)` como `sumToAcc(100000, 0)` terminan en `RangeError: Maximum call stack size exceeded`.

En esos lenguajes lo normal para repetir algo es un bucle. En Lean, sin variables que cambien de valor, un `while` no tendría nada que hacer. La recursión de cola *es* el bucle, y el acumulador hace de variable que cambia: compara `go` con `sum_to_loop` y verás el mismo programa. (El capítulo 12 presenta una notación con `for` y con variables que parecen mutables; por debajo sigue habiendo funciones puras.)

La otra diferencia es la del principio del capítulo. Ni Python ni TypeScript comprueban que una recursión termine. Lo que ofrecen es un límite de profundidad, que convierte en una excepción tanto la recursión infinita como la que solo es más honda de la cuenta.

## 9.3 Qué pasaría sin totalidad

### La palabra, con precisión

La sección 4.6 definió una función *total* como aquella que, para cada argumento de su tipo de entrada, termina y entrega un valor de su tipo de salida, y señaló que son tres exigencias en una: que la evaluación termine, que termine en un valor y no en un error o en un caso que nadie previó, y que el valor sea del tipo anunciado. Un lenguaje es total si todo lo que su verificador acepta lo cumple.

Esta es la forma que toman las tres en Lean:

> **Definición (Totalidad en Lean).** Toda función que Lean acepta con `def` es total. Lo garantizan tres comprobaciones del lenguaje: toda recursión debe *terminar*, y Lean no acepta la definición hasta haberlo comprobado; todo `match` debe ser *exhaustivo*; y no existen las excepciones, los valores nulos ni las conversiones forzadas con que otros lenguajes dejan salir de una función sin entregar un valor del tipo prometido.

Las salvedades van marcadas en el código con una palabra: `sorry`, que deja un aviso; `partial`, que veremos en la sección 9.5; y alguna otra que este libro no usa en sus programas, como `unsafe`.

La tercera consiste más en ausencias que en reglas, y la hemos ido viendo en los capítulos 7 y 8. Esta sección trata de las otras dos, con una pregunta: ¿qué pasaría si Lean no las hiciera?

### Una función que no termina

Empecemos por la más simple de las recursiones sin fin:

```lean
def loop (n : Nat) : Nat := loop n + 1
```

Lean la rechaza con este mensaje:

```text
Pruebas.lean:1:4: error: fail to show termination for
  loop
with errors
failed to infer structural recursion:
Not considering parameter n of loop:
  it is unchanged in the recursive calls
no parameters suitable for structural recursion

well-founded recursion cannot be used, `loop` does not take any (non-fixed) arguments
```

La primera línea dice lo esencial: no ha podido mostrar que `loop` termina. El resto cuenta lo que ha intentado. Ha buscado un argumento sobre el que la recursión fuera estructural, y el único que hay no sirve, porque la llamada recursiva lo recibe sin cambios (`it is unchanged in the recursive calls`). Después ha intentado un segundo método, que el mensaje llama `well-founded recursion` y que es el tema de la sección 9.4, y tampoco: no hay ningún argumento que varíe de una llamada a otra.

Supongamos que Lean la hubiera aceptado. ¿Qué habría de malo, aparte de un programa que se cuelga si alguien lo ejecuta? El razonamiento ecuacional de la sección 7.6 da la respuesta. Una definición es una ecuación, y permite sustituir cada lado por el otro. La de `loop`, aplicada a 0, dice:

```text
loop 0 = loop 0 + 1
```

`loop 0` es de tipo `Nat`. Sería, pues, un número natural igual a su siguiente, y no hay ninguno. Con la definición aceptada, la aritmética de Lean contendría una contradicción, y a partir de una contradicción se demuestra cualquier cosa. Nadie habría tenido que ejecutar `loop`: bastaba con que existiera.

Esta es la diferencia de fondo con Python. Allí una función que no termina es un defecto de un programa. En Lean las definiciones son también el material con el que se razona.

### Un habitante de cualquier tipo

El ejemplo anterior necesitaba un poco de aritmética. Este otro no necesita nada, y es exactamente la trampa de la Parte I:

```lean
def anything (n : Nat) : Impossible := anything n
```

`Impossible` es el tipo sin constructores de la sección 8.7, el tipo vacío. La definición es la transcripción a Lean de `false_by_recursion`, del catálogo de la sección 4.6, y de `converse_loop`, de la sección 1.5. ¿De dónde saco un `Impossible`? Me llamo a mí misma, que según mi tipo devuelvo justo eso. Los tipos cuadran, y Lean la rechaza por el mismo motivo que a `loop`:

```text
Pruebas.lean:3:4: error: fail to show termination for
  anything
with errors
failed to infer structural recursion:
Not considering parameter n of anything:
  it is unchanged in the recursive calls
no parameters suitable for structural recursion

well-founded recursion cannot be used, `anything` does not take any (non-fixed) arguments
```

Si la aceptara, `anything 0` sería una expresión de tipo `Impossible`: el tipo vacío tendría un habitante. Y de un habitante del tipo vacío sale un habitante de cualquier otro, con la función que el capítulo 8 llamó «honrada»:

```lean
def Impossible.toTree (i : Impossible) : Tree :=
  nomatch i
```

Esta definición es legítima, y Lean la acepta: es la regla *ex falso quodlibet*. En lugar de `Tree` puede ponerse cualquier tipo. Hoy es inofensiva porque nadie puede llamarla. Con `anything` aceptada, `(anything 0).toTree` sería un árbol, y la misma construcción daría un valor de cualquier tipo que se quisiera, tuviera o no habitantes.

Recuerda la lectura de la Parte I: un tipo es un enunciado, y un habitante, una demostración. En la Parte III los tipos de Lean serán enunciados de verdad, y habrá uno, `False`, que hará el papel de `Impossible`. Un lenguaje en el que todo tipo tiene un habitante es una lógica en la que todo enunciado tiene una demostración: una lógica inconsistente, en el sentido de la sección 4.6. Aquella sección demostraba, además, que un lenguaje total con un tipo vacío sin valores es consistente. La comprobación de terminación es, por tanto, lo que separa a Lean de Python y TypeScript en este punto: los tres tienen funciones, tipos y un tipo vacío, y solo en uno de ellos decir que un programa tiene un tipo informa de algo.

> **Intuición (no terminar es razonar en círculo).** `anything`, leída como demostración, dice: «lo falso se cumple, porque lo falso se cumple». Una llamada recursiva es una apelación a la propia función, y es legítima solo cuando se hace sobre un caso más pequeño, porque entonces la cadena de apelaciones se acaba. Es la misma condición que separa una demostración por inducción de un argumento circular, como veremos en la sección 9.6.

### Un caso que falta

La segunda comprobación es la exhaustividad. En la sección 8.4 quedó pendiente explicar qué se rompería sin ella, y la respuesta ya se adivina. Tomemos una enumeración de dos valores:

```lean
inductive Coin where
  | heads
  | tails
deriving Repr
```

y una función que la examina con un `match` sin ninguna alternativa:

```lean
def fromCoin (c : Coin) : Impossible := nomatch c
```

```text
Pruebas.lean:8:40: error: Missing cases:
Coin.heads
Coin.tails
```

`nomatch c` afirma que `c` no puede haberse construido de ninguna manera, y Lean responde con las dos maneras que hay. Si lo dejara pasar, `fromCoin .heads` sería otro habitante del tipo vacío, obtenido esta vez sin recursión alguna.

El ejemplo es descarado a propósito, pero el caso general es el mismo. Una función con un `match` incompleto no tiene nada que entregar para ciertos argumentos. Los lenguajes con excepciones tapan el hueco lanzando una al llegar allí; es el `raise ValueError` «por si acaso» de la motivación del capítulo 8. Lean no tiene con qué taparlo, y por eso un caso que falta es un error y no un aviso. En la lectura lógica, un `match` es un razonamiento por casos, y uno al que le falta un caso no demuestra nada.

### Por qué `7 / 0` es `0`

Queda la deuda del capítulo 7:

```lean
#eval 7 / 0    -- 0
#eval 7 % 0    -- 7
```

La división de naturales es una función de tipo `Nat → Nat → Nat`. Por ser total, tiene que dar un `Nat` para cada par de naturales, incluido el par 7, 0. No puede lanzar una excepción, como Python (`ZeroDivisionError`), porque no las hay. Y dejarla sin resultado para ese par sería dejar el hueco que acabamos de ver.

Hay dos maneras honradas de resolverlo. Una es cambiar el tipo: que el resultado pueda faltar, o que la función exija, además de los dos números, una garantía de que el divisor no es cero. Las dos existen en Lean y las veremos, la primera en el capítulo 10. La otra es dejar el tipo como está y elegir un valor para el caso sin sentido. Es lo que hace la biblioteca: `n / 0` vale `0` por definición, y `n % 0` vale `n`.

No es un parche que rompa nada. `7 / 0 = 0` no afirma que siete entre cero «sea» cero en la aritmética de la escuela. Dice cuánto vale en ese punto una función llamada `/`, definida para todos los naturales, que coincide con la división entera siempre que el divisor no es cero. Las propiedades que solo valen con esa condición, como «`(n * d) / d` es `n`», tendrán que llevarla como hipótesis cuando se enuncien como teoremas. La resta truncada, con `3 - 5 = 0`, es otra decisión de la misma clase, y `MyList.headOr`, con su valor de reserva, una tercera, tomada esta vez por quien llama.

### Lo que Lean no puede hacer

Lean no decide si un programa cualquiera termina. Nadie puede: es el problema de la parada, que recordamos en la sección 4.6. Lo que hace es exigir una *justificación* de que la función termina. La forma estructural es una justificación que reconoce a simple vista. Cuando no encuentra ninguna, la definición no pasa, aunque la función termine. El precio, ya anunciado en el capítulo 4, es que Lean rechaza programas correctos, y entonces toca darle la justificación de otra manera.

## 9.4 Cuando la recursión no es estructural: `termination_by`

### Una llamada sobre algo que no es una parte

¿Cuántas cifras tiene un número escrito en binario? Las mismas que su mitad, más una; y el cero, ninguna:

```lean
def bits (n : Nat) : Nat :=
  if n = 0 then 0 else 1 + bits (n / 2)
termination_by n

#eval bits 5       -- 3
#eval bits 1000    -- 10
#eval bits 0       -- 0
```

Dos cosas son nuevas. La primera está en la condición del `if`.

> **Nuevo concepto (`=` en una condición, versión mínima).** `n = 0`, con un solo signo igual, es la proposición «`n` es igual a `0`». Como `n < m` en la sección 7.4, es un enunciado y no un `Bool`, y Lean sabe decidirlo cuando se trata de números. En la condición de un `if` se comporta como `n == 0`. La igualdad se estudia de verdad en el capítulo 18; hasta entonces solo la escribiremos en condiciones.

La segunda es la recursión. `bits` se llama sobre `n / 2`, que no es una parte de `n`: no se obtiene quitándole un constructor, sino haciendo una cuenta. La recursión no es estructural, y aun así la función termina, por una razón que cualquier programador daría: `n / 2` es *menor* que `n`, y un natural no puede hacerse menor indefinidamente.

Ese es el segundo método de Lean, la *recursión bien fundada* (well-founded recursion) que nombraban los mensajes de error de la sección anterior.

> **Definición (Medida de terminación).** Una *medida* (measure) para una función recursiva es una expresión de tipo `Nat`, calculada a partir de los argumentos, que se hace estrictamente menor en cada llamada recursiva. Si existe, la función termina: una sucesión de naturales no puede decrecer para siempre.

> **Nuevo concepto (`termination_by`).** La cláusula `termination_by e`, escrita tras el cuerpo de una definición recursiva, indica a Lean que use la expresión `e` como medida. Lean debe entonces comprobar, para cada llamada recursiva, que la medida de los argumentos nuevos es menor que la de los originales.

Para `bits`, la medida es el propio argumento, y hay una sola llamada. Lo que Lean tiene que comprobar es que `n / 2` es menor que `n`. Dicho así es falso, porque `0 / 2` no es menor que `0`. Pero la llamada está en la rama `else` de `if n = 0`, y Lean cuenta con ello: lo que comprueba es que `n / 2` es menor que `n` *sabiendo que `n` no es `0`*. Eso sí es cierto, y Lean lo demuestra solo, con un procedimiento automático para desigualdades sencillas entre naturales que estudiaremos en el capítulo 21.

Es una diferencia de naturaleza con la recursión estructural. Allí Lean miraba la forma del código. Aquí tiene que *demostrar un pequeño teorema* de aritmética por cada llamada recursiva, y no siempre lo consigue.

> **Advertencia (en estas condiciones, `=` y no `==`).** Si escribes la condición con el `==` de los booleanos, la misma función se rechaza:
>
> ```lean
> def bitsBool (n : Nat) : Nat :=
>   if n == 0 then 0 else 1 + bitsBool (n / 2)
> termination_by n
> ```
>
> ```text
> Pruebas.lean:2:28: error: failed to prove termination, possible solutions:
>   - Use `have`-expressions to prove the remaining goals
>   - Use `termination_by` to specify a different well-founded relation
>   - Use `decreasing_by` to specify your own tactic for discharging this kind of goal
> n : Nat
> h✝ : ¬(n == 0) = true
> ⊢ n / 2 < n
> ```
>
> Las dos funciones calculan lo mismo. La diferencia está en lo que Lean *sabe* dentro de la rama `else`. Con `n = 0`, sabe que la proposición «`n` es igual a `0`» es falsa. Con `n == 0`, sabe que una cierta comparación booleana no ha dado `true`, y su procedimiento automático no saca de ahí que `n` sea distinto de cero. Cuando una condición vaya a servir para justificar una terminación, escríbela con `=`, `<` o `≤`.

El mensaje de la advertencia merece una lectura atenta, porque todos los de esta sección tienen la misma forma. Tras tres sugerencias, que por ahora no podemos seguir, vienen tres líneas que describen lo que Lean no ha sabido demostrar:

- `n : Nat` es un dato: hay un natural `n`;
- `h✝ : ¬(n == 0) = true` es lo que se sabe de él, con un nombre interno que no importa. El símbolo `¬` es la negación: se sabe que `(n == 0) = true` *no* se cumple;
- `⊢ n / 2 < n` es lo que había que demostrar. El símbolo `⊢` separa lo que se sabe de lo que se quiere, igual que en los juicios $\Gamma \vdash A$ del capítulo 2.

Primero las hipótesis, y tras el `⊢`, la conclusión. Lean te está enseñando un enunciado que no ha podido probar, y casi siempre basta leerlo para saber qué ha fallado.

### La medida no siempre es un argumento

El máximo común divisor de dos números se puede calcular restando el menor del mayor hasta que uno se anule. Es la forma original del algoritmo de Euclides:

```lean
def gcdSub (a b : Nat) : Nat :=
  if a = 0 then b
  else if b = 0 then a
  else if a < b then gcdSub a (b - a)
  else gcdSub (a - b) b
termination_by a + b

#eval gcdSub 12 18    -- 6
#eval gcdSub 17 5     -- 1
#eval gcdSub 0 9      -- 9
```

En una llamada decrece `b` y en la otra, `a`: ninguno de los dos sirve por sí solo. Lo que decrece siempre es la suma, y esa es la medida. Comprobémoslo a mano, como hace Lean. En la primera llamada hay que ver que `a + (b - a)` es menor que `a + b`, sabiendo que `a` no es `0`, que `b` no es `0` y que `a` es menor que `b`. Es cierto: como `a` es menor que `b`, la suma `a + (b - a)` vale `b`, y `b` es menor que `a + b` porque `a` no es cero. En la segunda, que `(a - b) + b` es menor que `a + b`, sabiendo que `a` no es menor que `b` y que `b` no es `0`. También: la suma vale `a`, menor que `a + b` porque `b` no es cero. Sin las dos primeras ramas del `if` no saldría, porque restar cero no hace decrecer nada.

Con la misma idea se puede programar la división, restando el divisor mientras quepa:

```lean
def divide (n d : Nat) : Nat :=
  if d = 0 then 0
  else if n < d then 0
  else 1 + divide (n - d) d
termination_by n

#eval divide 17 5    -- 3
#eval divide 7 0     -- 0
```

Aquí se ve de cerca lo que contaba la sección 9.3. Sin la primera rama, `divide 7 0` se llamaría a sí misma con `7 - 0`, es decir, con los mismos argumentos, y no acabaría. Lean no lo permitiría: tendría que demostrar que `n - d` es menor que `n` sin saber que `d` no es cero, y eso es falso. La exigencia de terminación *obliga* a tratar aparte el divisor cero y a decidir qué se devuelve.

### Una medida que es una distancia

A veces los argumentos crecen. Lo que decrece entonces es lo que falta para llegar a un tope. El ejemplo clásico es la búsqueda binaria, que aquí hacemos sobre una función en lugar de sobre una tabla:

```lean
def search (f : Nat → Nat) (target lo hi : Nat) : Nat :=
  if lo < hi then
    let mid := (lo + hi) / 2
    if f mid < target then search f target (mid + 1) hi
    else search f target lo mid
  else lo
termination_by hi - lo

#eval search (fun x => x * x) 50 0 50                -- 8
#eval search (fun x => x * x * x) (10 ^ 18) 0 (10 ^ 18)    -- 1000000
```

Si `f` es creciente, `search f target lo hi` devuelve el menor `x` entre `lo` y `hi` para el que `f x` llega a `target` (o `hi`, si ninguno llega). La primera prueba encuentra el menor número cuyo cuadrado alcanza 50; la segunda, la raíz cúbica de un trillón, en unas sesenta llamadas.

En una llamada sube `lo` y en la otra baja `hi`. La medida es la anchura del intervalo, `hi - lo`, y Lean comprueba que se reduce en las dos, sabiendo que `lo` es menor que `hi` y que `mid` es su punto medio. La comprobación depende de que en la primera llamada se pase `mid + 1` y no `mid`. Con `mid` a secas, un intervalo de anchura 1 no se reduciría, y la búsqueda se quedaría dando vueltas. Es un error clásico de la búsqueda binaria, y Lean lo detecta: si cambias `mid + 1` por `mid`, la definición se rechaza, y el mensaje acaba con el enunciado que no ha podido probar, `⊢ hi - (lo + hi) / 2 < hi - lo`.

### Cuándo hace falta escribirla

Lean no espera siempre a que le digan la medida. Si una definición no es estructural y no lleva `termination_by`, prueba por su cuenta con unas cuantas medidas sencillas, y acepta la definición si alguna funciona:

```lean
def countFrom (lo hi : Nat) : Nat :=
  if lo < hi then 1 + countFrom (lo + 1) hi else 0

#eval countFrom 3 10    -- 7
```

Esta definición se acepta sin cláusula: Lean ha encontrado él solo la medida `hi - lo`. También habría aceptado `bits` sin ella. En este libro escribiremos siempre `termination_by` en las funciones que no sean estructurales: la medida dice a quien lee por qué termina la función, y cuando la comprobación falla, el mensaje es más corto si la medida la ha fijado uno mismo.

### Cuando Lean no lo consigue

El algoritmo de Euclides que se usa en la práctica no resta: toma el resto de la división, que hace de una vez todas las restas seguidas.

```lean
def gcdMod (a b : Nat) : Nat :=
  if b = 0 then a else gcdMod b (a % b)
termination_by b
```

La función termina: el segundo argumento pasa de `b` a `a % b`, y el resto de una división es siempre menor que el divisor, si este no es cero. Lean, sin embargo, la rechaza:

```text
Pruebas.lean:2:23: error: failed to prove termination, possible solutions:
  - Use `have`-expressions to prove the remaining goals
  - Use `termination_by` to specify a different well-founded relation
  - Use `decreasing_by` to specify your own tactic for discharging this kind of goal
a b : Nat
h✝ : ¬b = 0
⊢ a % b < b
```

Lee las tres últimas líneas: dados dos naturales `a` y `b`, y sabiendo que `b` no es `0`, hay que demostrar que `a % b` es menor que `b`. El enunciado es verdadero, y es justo el que hace falta. Lo que ocurre es que el procedimiento automático de Lean entiende de sumas, restas y de multiplicar o dividir por un número concreto, como el 2 de `bits`, pero no del resto entre dos variables. La medida es buena, y lo que falta es la demostración.

El mensaje sugiere el remedio, en la tercera de sus recomendaciones: una cláusula `decreasing_by`, en la que uno mismo escribe la demostración que Lean no ha encontrado. Para eso hay que saber demostrar, y este libro no ha empezado todavía a hacerlo. `gcdMod` queda como una deuda, que el [capítulo 21](21-automatizacion.md) saldará con una línea. Mientras tanto, el máximo común divisor de la biblioteca está disponible, y es este algoritmo:

```lean
#eval Nat.gcd 12 18    -- 6
```

> **Advertencia (una medida no arregla una función que no termina).** `termination_by` no es una orden que Lean obedezca, sino una propuesta que Lean comprueba. Si la función no termina, ninguna medida servirá:
>
> ```lean
> def grow (n : Nat) : Nat :=
>   if n = 0 then 0 else grow (n + 1)
> termination_by n
> ```
>
> El mensaje acaba con `⊢ n + 1 < n`, que es falso para todo `n`. Cuando el enunciado que Lean no puede probar es falso, el problema no está en Lean: o la medida está mal elegida, o la función no termina.

## 9.5 `partial`: la vía de escape y su precio

### Una función de la que nadie sabe si termina

Toma un número. Si es par, divídelo entre dos; si es impar, multiplícalo por tres y súmale uno. Repite hasta llegar a 1. La función siguiente cuenta los pasos:

```lean
def collatz (n : Nat) : Nat :=
  if n ≤ 1 then 0
  else if n % 2 = 0 then 1 + collatz (n / 2)
  else 1 + collatz (3 * n + 1)
termination_by n
```

Lean la rechaza, y el mensaje acaba con el enunciado correspondiente a la segunda llamada:

```text
n : Nat
h✝¹ : ¬n ≤ 1
h✝ : ¬n % 2 = 0
⊢ 3 * n + 1 < n
```

Es falso, claro: en esa llamada el argumento crece. Y no hay otra medida a la vista. Que este proceso llegue siempre a 1 es la *conjetura de Collatz*, un problema abierto de las matemáticas: se ha comprobado para todos los números que se han probado, y nadie ha conseguido demostrarlo.

Aun así, uno puede querer ejecutar la función. Para eso está la vía de escape:

```lean
partial def collatzSteps (n : Nat) : Nat :=
  if n ≤ 1 then 0
  else if n % 2 = 0 then 1 + collatzSteps (n / 2)
  else 1 + collatzSteps (3 * n + 1)

#eval collatzSteps 6     -- 8
#eval collatzSteps 27    -- 111
```

> **Nuevo concepto (`partial`).** La palabra `partial` delante de `def` pide a Lean que acepte una definición recursiva sin comprobar que termina. La función se compila y se ejecuta con normalidad; si para algún argumento no termina, el programa no terminará.

### Lo que se pierde

La sección 9.3 mostró que una función que no termina hace inconsistente el lenguaje. ¿Cómo puede Lean permitir `partial` sin venirse abajo? Separando dos cosas que hasta ahora iban juntas: el programa que se ejecuta y la definición con la que se razona.

```lean
#print collatzSteps
-- opaque collatzSteps : Nat → Nat
```

Compara con lo que `#print` mostraba en el capítulo 7 para una definición corriente: allí aparecía el cuerpo. Aquí no. La palabra `opaque` significa que, para todo lo que no sea ejecutar, Lean ha registrado solo esto: «existe una función llamada `collatzSteps`, de tipo `Nat → Nat`». El código está guardado para el compilador, y `#eval` lo usa. La parte de Lean que comprueba tipos y demostraciones no lo ve.

El precio es ese. De `collatzSteps` no se podrá demostrar nada razonando sobre su definición: ni que `collatzSteps 27` vale 111, ni siquiera que `collatzSteps 1` vale 0, aunque `#eval` lo calcule sin dificultad. Para la lógica de Lean es una función desconocida.

Y por eso es inofensiva. Veamos los dos ejemplos peligrosos de la sección 9.3 con `partial` delante. El primero se acepta:

```lean
partial def loop (n : Nat) : Nat := loop n + 1
```

La contradicción de entonces nacía de la ecuación `loop 0 = loop 0 + 1`. Con `partial` esa ecuación no está disponible para razonar: de `loop` solo se sabe que es alguna función de `Nat` en `Nat`, y de esas hay muchas e inocentes, como la que devuelve siempre cero. El segundo ejemplo se sigue rechazando:

```lean
partial def anything (n : Nat) : Impossible := anything n
```

```text
Pruebas.lean:3:0: error: failed to compile 'partial' definition `anything`, could not prove that the type
  Nat → Impossible
is nonempty.
```

(El mensaje continúa con una lista de lo que Lean ha intentado.) Para registrar «existe una función de este tipo» sin mirar el cuerpo, Lean necesita saber por otra vía que el tipo de la función tiene algún habitante, y tiene que encontrarlo él solo. `Nat → Nat` los tiene. `Nat → Impossible` no tiene ninguno, y `partial` no puede usarse para fabricárselo.

En resumen, `partial` permite escribir programas que quizá no terminen, y no permite demostrar con ellos nada falso, porque no permite demostrar con ellos nada.

Hay una pérdida más, menos visible. Una función definida con `def` que llame a `collatzSteps` no necesita ser `partial`, porque para Lean `collatzSteps` es una función cualquiera de su tipo. Pero al ejecutarse puede no terminar: la garantía de terminación deja de valer para la ejecución en cuanto hay un `partial` en la cadena de llamadas.

### Cuándo usarla, y una alternativa

`partial` tiene usos legítimos. Algunos programas no deben terminar: un servidor, o el bucle que lee órdenes del teclado. Otros terminan, pero demostrarlo cuesta más de lo que vale. En el código que solo se quiere ejecutar, `partial` es una herramienta razonable. En el código sobre el que se quiere razonar, es mejor evitarla.

Una técnica para evitarla, cuando no se encuentra una medida, es dar a la función un tope de pasos como argumento adicional y hacer la recursión sobre él. Se le suele llamar *combustible* (fuel):

```lean
def collatzFuel : Nat → Nat → Nat
  | 0, _ => 0
  | fuel + 1, n =>
    if n ≤ 1 then 0
    else if n % 2 = 0 then 1 + collatzFuel fuel (n / 2)
    else 1 + collatzFuel fuel (3 * n + 1)

#eval collatzFuel 1000 27    -- 111
#eval collatzFuel 50 27      -- 50
```

La recursión es estructural en el combustible: cada llamada gasta una unidad, pase lo que pase con `n`. Lean la acepta sin preguntar, y la función es total y transparente. A cambio, el resultado solo es el que se busca si el combustible alcanza: con 50 unidades, la cuenta para 27 se queda a medias y devuelve 50, que no es el número de pasos. Una versión cuidada distinguiría «terminé» de «me quedé sin combustible», con el tipo para resultados que pueden faltar del capítulo 10.

### Comparación con Python y TypeScript

En Python y TypeScript todas las funciones son, en el vocabulario de Lean, `partial`: cualquiera puede no terminar, y el verificador no dice nada. Lean invierte la situación: lo normal es que una función termine, y la excepción se declara. Como con `sorry`, la vía de escape existe, pero queda escrita en el código y no contamina la lógica.

## 9.6 Lectura lógica: funciones totales e inducción

### Función total ↔ prueba válida

En la sección 7.3 leímos una función de `A` en `B` como una demostración de «`A` implica `B`»: un método que convierte cualquier evidencia de `A` en evidencia de `B`. Ahora se ve qué hace falta para que esa lectura sea correcta. El método tiene que funcionar *siempre*: para cada evidencia de `A`, entregar de verdad una de `B`.

Las tres maneras de fallar tienen cada una su traducción:

| Defecto del programa | Defecto del argumento | Qué hace Lean |
|---|---|---|
| La recursión no termina | Razonamiento circular: «es cierto porque es cierto» | Exige recursión estructural o una medida |
| Falta un caso en un `match` | Razonamiento por casos al que le falta uno | `Missing cases` |
| Excepción, valor nulo | «Me niego a continuar» | No existen |

> **Intuición (función total ↔ prueba válida).** Una función que Lean acepta es un argumento sin huecos: cubre todos los casos y no apela a sí mismo en círculo. Por eso, en la Parte III, un término cuyo tipo es una proposición contará como demostración. Por ahora es una lectura; la sección 4.6 dio la razón de fondo, que un lenguaje total es consistente.

### Recursión estructural ↔ inducción

Mira otra vez la forma de `sumTo`:

```text
sumTo 0       = 0                       un resultado para el cero
sumTo (n + 1) = (n + 1) + sumTo n       un resultado para n + 1, a partir del de n
```

Y ahora la forma de una demostración por inducción de que una propiedad $P$ vale para todo natural:

- *caso base*: se demuestra $P(0)$;
- *paso inductivo*: se demuestra $P(n + 1)$ suponiendo $P(n)$, la *hipótesis de inducción*.

Es la misma forma. El caso base es la alternativa `0`. El paso inductivo es la alternativa `n + 1`. Y la hipótesis de inducción, eso que en clase de matemáticas se «supone» con cierta inquietud, es la llamada recursiva: el resultado para `n`, que se usa para fabricar el de `n + 1`.

La justificación también es la misma. La inducción es válida porque todo natural se alcanza desde el cero aplicando el siguiente un número finito de veces, y la recursión estructural termina porque todo natural se deshace hasta el cero en un número finito de pasos. Las dos descansan en lo que dijo la sección 8.5: los valores de un tipo inductivo son los que se construyen con sus constructores en un número finito de pasos, y ninguno más.

Lo mismo vale para cualquier tipo inductivo. Una demostración por inducción sobre listas tiene un caso para la lista vacía y otro para la lista con cabeza y cola, con una hipótesis de inducción sobre la cola. En un árbol hay dos llamadas, y dos hipótesis de inducción.

> **Intuición (recursión estructural ↔ inducción).** Una demostración por inducción es una función recursiva estructural cuyo resultado, en lugar de un número o una lista, es una demostración. Por ahora es una analogía de forma. El [capítulo 22](22-induccion.md) la convierte en un hecho de Lean: allí las pruebas por inducción se escribirán primero como funciones recursivas, con las mismas alternativas `0` y `n + 1` de este capítulo.

La analogía explica, de paso, por qué una prueba «por inducción» que apela al caso `n + 1` para demostrar el caso `n + 1` no vale nada. Es `anything`, con otro tipo.

## Ejercicios

Las plantillas están en `codigo/Cap09_Ejercicios.lean` y las soluciones, en [F-soluciones-09.md](F-soluciones-09.md) y en `codigo/Cap09_Soluciones.lean`. Cada `sorry` es un hueco; puedes cambiar la cabecera de una definición para escribirla por ecuaciones. Las órdenes `#eval` de comprobación van comentadas hasta que rellenes el hueco. Para ver los resultados, ejecuta `lake lean Cap09_Ejercicios.lean` desde la carpeta `codigo`.

**Ejercicio 9.1 (★).** Define por recursión estructural sobre `Nat`. Antes de comprobarlo, calcula a mano `sumOdds 3` paso a paso, como en el cálculo de `factorial 3` de la sección 9.1.

```lean
-- 2 elevado a `n`, sin usar `^`.
def powerOfTwo (n : Nat) : Nat := sorry

-- La suma de los `n` primeros impares: 1 + 3 + 5 + …
def sumOdds (n : Nat) : Nat := sorry

-- ¿Es `n` múltiplo de 3? Sin usar `%`: resta de tres en tres con un patrón.
def isMultipleOfThree (n : Nat) : Bool := sorry

-- #eval powerOfTwo 10           -- 1024
-- #eval sumOdds 5               -- 25
-- #eval sumOdds 12              -- 144
-- #eval isMultipleOfThree 21    -- true
-- #eval isMultipleOfThree 22    -- false
```

¿Qué te dice Lean si en `isMultipleOfThree` escribes solo las alternativas `0` y `n + 3`?

**Ejercicio 9.2 (★).** Define sobre `MyList`:

```lean
-- El mayor elemento, o 0 si la lista está vacía. Usa `max`.
def MyList.maximum (l : MyList) : Nat := sorry

-- ¿Está `x` en la lista?
def MyList.contains (l : MyList) (x : Nat) : Bool := sorry

-- La lista con cada elemento multiplicado por 2.
def MyList.doubleAll (l : MyList) : MyList := sorry

-- #eval oneTwoThree.maximum       -- 3
-- #eval MyList.nil.maximum        -- 0
-- #eval oneTwoThree.contains 2    -- true
-- #eval oneTwoThree.contains 7    -- false
-- #eval oneTwoThree.doubleAll
-- -- MyList.cons 2 (MyList.cons 4 (MyList.cons 6 (MyList.nil)))
```

**Ejercicio 9.3 (★★).** Define sobre `Tree`. La *profundidad* de un árbol es el número de nodos del camino más largo de la raíz a una hoja. Para `Tree.contains`, supón que el árbol es de búsqueda, como los que produce `Tree.insert`, y haz una sola llamada recursiva en cada caso.

```lean
def Tree.depth (t : Tree) : Nat := sorry

-- El árbol reflejado: en cada nodo, izquierda y derecha intercambiadas.
def Tree.mirror (t : Tree) : Tree := sorry

def Tree.contains (t : Tree) (x : Nat) : Bool := sorry

-- #eval smallTree.depth            -- 2
-- #eval Tree.leaf.depth            -- 0
-- #eval smallTree.mirror.toList
-- -- MyList.cons 3 (MyList.cons 2 (MyList.cons 1 (MyList.nil)))
-- #eval smallTree.contains 3       -- true
-- #eval smallTree.contains 4       -- false
```

**Ejercicio 9.4 (★★).** Predice cuáles de estas cinco definiciones acepta Lean. De las que acepte, di si la recursión es estructural. De las que rechace, di por qué. Compruébalo después.

```lean
def r1 : Nat → Nat
  | 0 => 1
  | 1 => 1
  | n + 2 => r1 n + r1 (n + 1)
```

```lean
def r2 : Nat → Nat
  | 0 => 0
  | n + 1 => r2 (n + 1)
```

```lean
def r3 : Nat → Nat
  | 0 => 0
  | n + 1 => r3 (n / 2) + 1
```

```lean
def r4 (n : Nat) : Nat :=
  if n = 0 then 0 else r4 (n - 1) + 1
```

```lean
def r5 : MyList → Nat
  | .nil => 0
  | .cons head tail => head + r5 (.cons head tail)
```

Una de las que Lean acepta tarda muchísimo con argumentos medianos, como 50. ¿Cuál, y por qué?

**Ejercicio 9.5 (★★).** Escribe versiones recursivas de cola, con una función auxiliar `go` y acumuladores. Para `fibFast` hacen falta dos acumuladores, que llevan dos términos consecutivos de la sucesión.

```lean
def factorialAcc (n : Nat) : Nat := sorry

def MyList.sumAcc (l : MyList) : Nat := sorry

def fibFast (n : Nat) : Nat := sorry

-- #eval factorialAcc 5        -- 120
-- #eval oneTwoThree.sumAcc    -- 6
-- #eval fibFast 20            -- 6765
-- #eval fibFast 90            -- 2880067194370816120
```

**Ejercicio 9.6 (★★).** Ninguna de estas tres funciones es estructural. Escríbelas con `termination_by`, eligiendo tú la medida. La primera es la traducción de este bucle de Python, que cuenta las cifras decimales de un número; tradúcelo a una función auxiliar recursiva de cola, en la que las dos variables del bucle sean los dos argumentos.

```python
def count_digits(n: int) -> int:
    count = 0
    while n > 0:
        n //= 10
        count += 1
    return count
```

```lean
def countDigits (n : Nat) : Nat := sorry

-- La suma de las cifras decimales de `n`.
def digitSum (n : Nat) : Nat := sorry

-- La suma de los naturales desde `lo` hasta `hi - 1`.
def sumRange (lo hi : Nat) : Nat := sorry

-- #eval countDigits 12345    -- 5
-- #eval countDigits 0        -- 0
-- #eval digitSum 12345       -- 15
-- #eval sumRange 3 6         -- 12
-- #eval sumRange 6 3         -- 0
```

**Ejercicio 9.7 (★★).** Sin escribir código, responde:

1. ¿Cuál de las tres exigencias de la totalidad (terminar; terminar en un valor; que el valor sea del tipo anunciado) incumple cada uno de estos programas de capítulos anteriores? (a) `half(7)`, de la motivación de este capítulo; (b) `loose_area(typo)`, de la motivación del capítulo 8, que lanza `ValueError`; (c) `noProofs[0]`, del catálogo de la sección 4.6.
2. Supón que Lean aceptara `def loop (n : Nat) : Nat := loop n + 1`. Explica, sin ejecutar nada, cómo se deduce de esa definición que un natural es igual a su siguiente.
3. ¿Por qué `partial def loop` no causa el mismo problema?
4. Lean acepta `partial def collatzSteps` y rechaza `partial def anything`. ¿Qué diferencia hay entre los tipos `Nat → Nat` y `Nat → Impossible` que lo explique?

**Ejercicio 9.8 (★★★).** Un árbol de búsqueda es rápido si es poco profundo. Define `Tree.build lo hi`, que construye un árbol de búsqueda *equilibrado* con los naturales desde `lo` hasta `hi - 1`: la raíz es el punto medio del intervalo, el subárbol izquierdo se construye con los menores y el derecho, con los mayores. Tiene dos llamadas recursivas y no es estructural: indica la medida. Necesitas `Tree.depth`, del ejercicio 9.3.

```lean
def Tree.build (lo hi : Nat) : Tree := sorry

-- #eval Tree.build 0 3
-- -- Tree.node (Tree.node (Tree.leaf) 0 (Tree.leaf)) 1 (Tree.node (Tree.leaf) 2 (Tree.leaf))
-- #eval (Tree.build 0 3).toList
-- -- MyList.cons 0 (MyList.cons 1 (MyList.cons 2 (MyList.nil)))
-- #eval (Tree.build 0 1000).depth    -- 10
-- #eval (Tree.build 5 5).depth       -- 0
```

Después compara. Esta función construye un árbol con los mismos números, insertándolos uno a uno con `Tree.insert`:

```lean
def chain : Nat → Tree
  | 0 => .leaf
  | n + 1 => (chain n).insert n
```

¿Qué profundidad tiene `chain 1000`? ¿Qué dice eso de lo que tarda `MyList.sort` con una lista que ya está ordenada?

## Resumen

- Una función recursiva sobre un tipo inductivo copia la forma del tipo: una alternativa por constructor, y una llamada recursiva por cada dato del mismo tipo que el constructor guarda.
- Sobre `Nat`, el patrón `0` es `Nat.zero` y el patrón `k + 1` es `Nat.succ k`: desmonta el número, no resta. Una definición por ecuaciones (`def f : Nat → Nat` seguida de alternativas) abrevia un `match` sobre los argumentos.
- Las partes de un valor son los valores del mismo tipo que guarda su constructor, y las partes de estos. Una función es recursiva estructural si cada llamada recursiva recibe una parte de uno de sus argumentos, siempre el mismo. Lean la acepta sin más, porque los valores de un tipo inductivo son finitos. En la recursión habitual, con `n - 1`, el argumento sale de una cuenta, y que sea menor hay que justificarlo aparte.
- Con un acumulador, la cuenta se hace antes de la llamada recursiva y esta queda en posición de cola. Una función recursiva de cola no gasta pila; es el bucle de Lean. Lean no comprueba que una función lo sea, ni permite exigirlo.
- Toda función aceptada con `def` es total: termina, cubre todos los casos y entrega un valor de su tipo. Si Lean aceptara una función que no termina o un `match` incompleto, el tipo vacío tendría habitantes y todo tipo los tendría: es la inconsistencia de Python y TypeScript que mostró el capítulo 4.
- `7 / 0` es `0` porque la división es una función total de tipo `Nat → Nat → Nat` y algún valor tiene que dar.
- Si la recursión no es estructural, hace falta una medida: un natural que decrece en cada llamada. `termination_by` la indica, y Lean tiene que demostrar que decrece, usando las condiciones de los `if` que rodean la llamada. A veces no lo consigue aunque sea cierto (`gcdMod`); el remedio, `decreasing_by`, llega en el capítulo 21.
- `partial def` renuncia a la comprobación. La función se puede ejecutar, pero la lógica de Lean no ve su cuerpo y no se puede demostrar nada sobre ella. Solo se admite si Lean encuentra por su cuenta un habitante del tipo de la función.
- Lectura lógica: una función total es un argumento sin huecos; la recursión estructural tiene la forma de la inducción, y la llamada recursiva hace de hipótesis de inducción.

## Conceptos introducidos

- Función recursiva; la forma de la función copia la forma del tipo; patrones `.zero` y `.succ k`, y su escritura habitual `0` y `k + 1` (sección 9.1)
- Parte de un valor; recursión estructural (structural recursion); por qué termina; contraste con la recursión sobre `n - 1` (sección 9.1)
- Definición por ecuaciones; parámetros antes de los dos puntos y patrones después; patrones como `n + 2` (sección 9.1)
- Recursión mutua, `mutual … end`, solo presentada (sección 9.1)
- Recursión sobre `MyList` y `Tree`: `length`, `sum`, `append`, `size`, `toList`, `insert`; árbol binario de búsqueda (sección 9.2)
- Acumulador (accumulator); recursión de cola (tail recursion); función auxiliar recursiva con `where`; Lean no comprueba la posición de cola (sección 9.2)
- Totalidad en Lean: terminación, exhaustividad, ausencia de excepciones; qué se rompería sin ellas (sección 9.3)
- Por qué `n / 0` es `0` (sección 9.3)
- `=` en la condición de un `if`, en versión mínima (sección 9.4)
- Recursión bien fundada (well-founded recursion); medida de terminación; `termination_by` (sección 9.4)
- Lectura de un mensaje `failed to prove termination`: hipótesis, `⊢`, conclusión; `decreasing_by` solo nombrado (sección 9.4)
- `partial def`; definición opaca (`opaque`); combustible (fuel) (sección 9.5)
- Lectura lógica: función total ↔ prueba válida; recursión estructural ↔ inducción, como anuncio del capítulo 22 (sección 9.6)
