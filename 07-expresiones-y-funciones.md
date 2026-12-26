# Capítulo 7. Expresiones, funciones y tipos básicos

## Objetivos de aprendizaje

Al terminar este capítulo sabrás:

- escribir definiciones y funciones con `def`, `fun`, `let`, `where` e `if … then … else`, y leer el tipo que Lean les asigna;
- explicar por qué una función de dos argumentos tiene el tipo `A → B → C`, y aprovecharlo para aplicarla parcialmente;
- decir qué significa que las funciones de Lean sean puras y los datos inmutables, y calcular a mano el valor de una expresión sustituyendo iguales por iguales;
- predecir el resultado de las operaciones básicas sobre `Nat`, `Int`, `Float`, `Bool`, `Char`, `String` y `Unit`, incluidas sus sorpresas (la resta de naturales, la división, los literales numéricos);
- organizar un archivo con `namespace`, `open`, `section` y `variable`, repartir el código en módulos con `import`, y dejar un hueco con `sorry`.

## Prerrequisitos

Del registro de conceptos, este capítulo usa:

- del [capítulo 6](06-instalacion-y-entorno.md): el proyecto `MiProyecto` y su archivo `Pruebas.lean`; las órdenes `#eval` y `#check`; los comentarios; los operadores `+`, `*`, `^`, `/`, `%` y `++`; la notación `"Lean".length`; la forma de un mensaje de error; y la idea de que un archivo `.lean` es un módulo;
- del [capítulo 1](01-tipos-habitados.md): el tipo de las funciones de `A` en `B`, que allí se escribía `Callable[[A], B]` o `(a: A) => B`; qué es un habitante de un tipo; y las «trampas» con las que Python y TypeScript permiten implementar cualquier firma;
- del [capítulo 2](02-deduccion-natural.md): las reglas de introducción y de eliminación de la implicación, solo para un comentario de la sección 7.3;
- del [capítulo 3](03-calculo-lambda.md): la abstracción $\lambda x.\, e$, la β-reducción, la currificación, la confluencia y la idea de estrategia de reducción. Cada una se recuerda en una frase en el momento de usarla.

Todos los ejemplos se pueden teclear en `Pruebas.lean`. Están reunidos en `codigo/Cap07.lean`.

## Motivación: ¿puedo sustituir?

En el instituto aprendiste que $x + x = 2x$, y nunca te preguntaste si esa igualdad dependía de qué fuera $x$ o de cuántas veces la hubieras escrito antes. Prueba ahora con un programa. Esta función de Python reparte números de identificación consecutivos:

```python
counter = 0


def next_id() -> int:
    global counter
    counter += 1
    return counter


print(next_id() + next_id())  # 3
print(2 * next_id())  # 6
```

La expresión `next_id() + next_id()` no vale lo mismo que `2 * next_id()`. Ni siquiera vale lo mismo dos veces seguidas. En TypeScript ocurre igual:

```typescript
let counter = 0;

function nextId(): number {
  counter += 1;
  return counter;
}

console.log(nextId() + nextId()); // 3
console.log(2 * nextId()); // 6
```

No hay ningún error en estos programas. Pero `next_id()` no es una expresión en el sentido del álgebra: además de producir un valor, *hace* algo, y lo que hace cambia el resultado de la llamada siguiente. Para saber cuánto vale una llamada hay que conocer la historia del programa hasta ese punto.

Ahora recuerda adónde va este libro. Queremos escribir programas y demostrar cosas sobre ellos, y la forma más básica de demostrar algo sobre un programa es calcular: sustituir una llamada por su resultado, una definición por su cuerpo, una expresión por otra igual. Si $x + x = 2x$ deja de valer en cuanto $x$ es una llamada a una función, no hay por dónde empezar.

Lean resuelve el problema de raíz: una función no puede hacer nada más que calcular su resultado a partir de sus argumentos, y un nombre significa siempre lo mismo. Este capítulo muestra qué aspecto tiene un lenguaje construido sobre esa regla: cómo se definen las cosas, cómo son las funciones, qué tipos básicos hay y cómo se organiza el código. La respuesta a «¿puedo sustituir?» será siempre que sí, y la sección 7.6 explica por qué eso es lo que se necesita para razonar.

## 7.1 Expresiones y valores

### Órdenes y expresiones

Un archivo de Lean es una lista de *órdenes* (commands). Ya conoces dos, `#eval` y `#check`, y en este capítulo aparecerán unas cuantas más. Las órdenes solo pueden estar en el nivel superior del archivo, una detrás de otra.

Todo lo demás, lo que va *dentro* de una orden, son expresiones.

> **Definición (Expresión, valor).** Una *expresión* (expression) es un fragmento de programa que tiene un tipo y que, al evaluarse, produce un *valor* (value): un resultado que ya no se puede calcular más, como `7` o `"Lean"`. Los mensajes de Lean llaman *término* (term) a una expresión.

En Python y en TypeScript hay expresiones (`2 + 3`, `f(x)`) y hay *sentencias* (statements), que no valen nada y se ejecutan por su efecto: una asignación, un `if`, un `while`, un `return`. En Lean no hay sentencias. Un condicional es una expresión y tiene un valor; el cuerpo de una función es una sola expresión, y por eso no existe ningún `return`. A cualquier fragmento de programa se le pueden hacer las dos preguntas del capítulo 6: qué tipo tiene (`#check`) y cuánto vale (`#eval`).

### Aplicar una función

Para aplicar una función a un argumento se escribe la función, un espacio y el argumento, sin paréntesis y sin comas:

```lean
#eval Nat.succ 5         -- 6
#eval Nat.gcd 12 18      -- 6
#eval max 3 7            -- 7
#eval String.length "Lean"    -- 4
```

`Nat.succ` es la función «siguiente» de los naturales; `Nat.gcd`, el máximo común divisor; `max`, el mayor de dos valores; y `String.length`, la longitud de una cadena. Donde Python y TypeScript escriben `gcd(12, 18)`, Lean escribe `Nat.gcd 12 18`. Es la notación del cálculo lambda del capítulo 3, en el que aplicar $f$ a $x$ se escribía $f\ x$. Con dos argumentos, `Nat.gcd 12 18` es `(Nat.gcd 12) 18`: la llamada currificada de aquel capítulo, que la sección 7.3 mira de cerca.

Los paréntesis solo sirven para agrupar, y hacen falta cuando un argumento no es un nombre o un literal suelto. La regla que hay que recordar es que **la aplicación de una función liga más fuerte que cualquier operador**:

```lean
#eval Nat.succ 5 * 2      -- 12
#eval Nat.succ (5 * 2)    -- 11
```

La primera línea es `(Nat.succ 5) * 2`. Para pasar `5 * 2` como argumento hay que encerrarlo entre paréntesis, como en la segunda.

> **Advertencia (`f(x)` no es la sintaxis de Lean).** La costumbre empuja a escribir `Nat.succ(5)`, con el paréntesis pegado al nombre. Lean no lo entiende como una llamada. Este es el mensaje real de `#eval Nat.succ(5)`:
>
> ```text
> Pruebas.lean:1:0: error: could not synthesize a `Repr` or `ToString` instance for type
>   Nat → Nat
> Pruebas.lean:1:14: error: unexpected token '('; expected command
> ```
>
> Lean ha leído `#eval Nat.succ`, ha dado la orden por terminada y se ha encontrado con un paréntesis que no sabe dónde colocar. El primer error dice que no sabe mostrar en pantalla una función (`Nat → Nat` es el tipo de `Nat.succ`, como veremos en la sección 7.2); volverá en la sección 7.3. Escribe siempre un espacio: `Nat.succ 5`.

### La notación de punto

En el capítulo 6 leímos el punto de `"Lean".length` como el acceso a un método. Ya podemos precisar: es otra manera de escribir `String.length "Lean"`. La regla general es que, si `e` es una expresión de tipo `T`, entonces `e.f` significa `T.f e`. Lean mira el tipo de lo que hay a la izquierda del punto y busca una función con ese prefijo.

```lean
#eval "Lean".length    -- 4
#eval (5).succ         -- 6
```

Como `5` es de tipo `Nat`, `(5).succ` es `Nat.succ 5`. Los paréntesis alrededor del `5` son necesarios: `5.succ` empieza como un número decimal y Lean protesta.

No hay objetos ni métodos: hay funciones cuyo nombre empieza por el nombre de un tipo, y una notación cómoda para llamarlas. La sección 7.8 explica de dónde salen esos prefijos.

## 7.2 Definiciones: `def`

### Dar nombre a un valor

La orden `def` da nombre a una expresión:

```lean
def answer : Nat := 42
def greeting := "hola"

#eval answer + 1           -- 43
#eval greeting ++ "!"      -- "hola!"
#check answer              -- answer : Nat
#check greeting            -- greeting : String
```

Las partes son: la palabra `def`; el nombre; opcionalmente, dos puntos y el tipo, que es la *anotación de tipo* (type annotation); el símbolo `:=`, que se lee «se define como»; y la expresión. Los dos puntos se leen como en la respuesta de `#check`: «`answer` tiene tipo `Nat`».

En `greeting` no hemos escrito el tipo y `#check` lo conoce de todos modos. Lean lo ha deducido de la expresión `"hola"`. Eso es la *inferencia de tipos* (type inference), la misma que hace TypeScript con `const greeting = "hola"`.

Una definición no es una variable. No hay ninguna manera de cambiar después el valor de `answer`: no existe la asignación. Tampoco se puede definir el mismo nombre dos veces. Si añades una segunda línea `def answer : Nat := 43`, Lean responde:

```text
Pruebas.lean:2:4: error: `answer` has already been declared
```

Además, el orden importa. Lean procesa el archivo de arriba abajo, y una definición solo puede usar nombres definidos antes que ella.

### Definiciones con parámetros

Una definición puede tener parámetros, y entonces define una función:

```lean
def double (n : Nat) : Nat := n + n

#eval double 21        -- 42
#eval double (2 + 3)   -- 10
```

`(n : Nat)` declara un parámetro llamado `n` de tipo `Nat`. El `: Nat` que sigue es el tipo del resultado. Después de `:=` va el cuerpo, que es una expresión: su valor es lo que devuelve la función. Cada parámetro va en su paréntesis con su tipo, no hay comas y no hay `return`:

| Lean | Python | TypeScript |
|---|---|---|
| `def double (n : Nat) : Nat := n + n` | `def double(n: int) -> int: return n + n` | `function double(n: number): number { return n + n; }` |

Con varios parámetros, cada uno lleva su paréntesis. Si varios seguidos tienen el mismo tipo, pueden compartirlo:

```lean
def add (a : Nat) (b : Nat) : Nat := a + b
def volume (width height depth : Nat) : Nat := width * height * depth

#eval add 3 4          -- 7
#eval volume 2 3 4     -- 24
```

¿Qué tipo tiene una función? Preguntémoslo de dos maneras:

```lean
#check double      -- double (n : Nat) : Nat
#check (double)    -- double : Nat → Nat
```

Si a `#check` se le da solo el nombre de una definición, muestra su cabecera, con los nombres de los parámetros. Si el nombre va entre paréntesis, lo trata como una expresión cualquiera y muestra su tipo: `Nat → Nat`. La flecha se escribe `\to` en el editor, o con los dos caracteres `->`. `Nat → Nat` es el tipo de las funciones que reciben un `Nat` y devuelven un `Nat`: lo que en el capítulo 1 era `Callable[[int], int]` en Python y `(n: number) => number` en TypeScript.

La tercera orden de exploración, junto a `#eval` y `#check`, es `#print`, que muestra la definición completa de un nombre:

```lean
#print answer
-- def answer : Nat :=
-- 42
```

Cuando la respuesta de Lean ocupa varias líneas, como aquí, la escribimos en comentarios debajo de la orden.

### ¿Cuándo se puede omitir un tipo?

Lean infiere el tipo del resultado si no lo escribes, pero rara vez puede inferir el de un parámetro: en `def double (n) := n + n` nada dice si `n` es un natural, un entero o un número en coma flotante. Este libro anota siempre los parámetros y el resultado de las definiciones del nivel superior. La anotación documenta y comprueba: si el cuerpo no tiene el tipo anunciado, Lean lo dice.

> **Advertencia (`Type mismatch`).** Es el error de tipos más corriente. Para `def count : Nat := "tres"`, Lean responde:
>
> ```text
> Pruebas.lean:1:19: error: Type mismatch
>   "tres"
> has type
>   String
> but is expected to have type
>   Nat
> ```
>
> El mensaje tiene siempre tres partes: la expresión problemática, el tipo que tiene (`has type`) y el tipo que el contexto esperaba (`is expected to have type`).

### Los tipos también son expresiones

Hemos escrito `Nat` y `String` en las anotaciones como si fueran una categoría sintáctica aparte. No lo son. En Lean un tipo es una expresión más, y se le puede preguntar el tipo:

```lean
#check Nat          -- Nat : Type
#check String       -- String : Type
#check Nat → Nat    -- Nat → Nat : Type
```

> **Nuevo concepto (`Type`).** `Type` es el tipo de los tipos de datos. Igual que `42 : Nat` dice que `42` es un natural, `Nat : Type` dice que `Nat` es un tipo. Los tipos de función, como `Nat → Nat`, también son habitantes de `Type`.

Por ahora basta con esa lectura: donde veas `Type`, lee «un tipo». Queda una pregunta flotando: si todo tiene tipo, ¿qué tipo tiene `Type`? Puedes preguntárselo a Lean, y la respuesta, `Type : Type 1`, abre más preguntas de las que cierra. Es el tema del capítulo 15.

## 7.3 Funciones

### Funciones sin nombre: `fun`

En Lean las funciones son valores como los demás, y se pueden escribir sin darles nombre:

```lean
#check fun (n : Nat) => n + 1      -- fun n => n + 1 : Nat → Nat
#eval (fun (n : Nat) => n + 1) 41  -- 42
```

`fun (n : Nat) => n + 1` es la abstracción del capítulo 3, donde se escribía $\lambda n.\, n + 1$: una función anónima con un parámetro, `n`, y un cuerpo, `n + 1`. En Python sería `lambda n: n + 1` y en TypeScript, `(n: number) => n + 1`. La flecha de `fun` es `=>`, con el signo igual; no la confundas con la flecha `→` de los tipos.

La segunda línea aplica la función a `41`. Lean la evalúa como dicta la β-reducción del capítulo 3, que es la regla que dice cómo se calcula la aplicación de una función anónima: se sustituye el parámetro por el argumento en el cuerpo. Aquí, `n` por `41` en `n + 1`, lo que da `41 + 1`, es decir, `42`.

Si el contexto deja claro el tipo del parámetro, se puede omitir. La definición con parámetros de la sección anterior no era más que una abreviatura de esto:

```lean
def double' : Nat → Nat := fun n => n + n

#eval double' 21    -- 42

#print double
-- def double : Nat → Nat :=
-- fun n => n + n
```

`double'` (el apóstrofo es un carácter válido en un nombre) está definida como un valor de tipo `Nat → Nat`, y ese valor es una función anónima. No hace falta anotar `n`: el tipo ya dice que es un `Nat`. Y `#print double` enseña que la `double` original, la escrita con parámetros, es por dentro lo mismo. En Lean no hay dos clases de definiciones. Solo hay `def nombre : tipo := valor`, y a veces el valor es una función.

> **Intuición (lectura lógica).** En el capítulo 1 leímos el tipo de las funciones de `A` en `B` como la implicación «si `A`, entonces `B`». Con esa lectura, `fun` es la regla de introducción de la implicación del capítulo 2: para construir un habitante de `A → B` se supone que se tiene un `a : A` y se produce un `B`. Y aplicar una función a un argumento es la regla de eliminación, el modus ponens. Con tipos como `Nat` la lectura no dice nada interesante, porque `Nat` tiene habitantes de sobra. Pero en la Parte III las pruebas de las implicaciones se escribirán así, con `fun`.

### Varios argumentos: currificación

Preguntemos por el tipo de `add`, que recibe dos naturales:

```lean
#check (add)      -- add : Nat → Nat → Nat
```

No hay ningún par ni ninguna lista de argumentos en ese tipo: solo flechas. La clave es que **la flecha asocia a la derecha**: `Nat → Nat → Nat` significa `Nat → (Nat → Nat)`. Es decir, `add` es una función que recibe *un* natural y devuelve *otra función*, la cual recibe el segundo natural y devuelve el resultado.

Esto es la currificación (currying) del capítulo 3: una función de dos argumentos se representa como una función de un argumento que devuelve otra función de un argumento. En Lean no es una técnica opcional, sino la única manera que hay de tener varios argumentos. La definición de `add` con dos parámetros es una abreviatura de dos `fun` anidados:

```lean
def add' : Nat → Nat → Nat := fun a => fun b => a + b

#eval add' 3 4      -- 7
#eval (add' 3) 4    -- 7
```

La otra mitad del convenio es que **la aplicación asocia a la izquierda**: `add' 3 4` significa `(add' 3) 4`. Primero se aplica `add'` a `3`, lo que produce una función, y esa función se aplica a `4`. Los dos convenios están hechos el uno para el otro, y gracias a ellos casi nunca hay que escribir paréntesis. Lean admite además la abreviatura `fun a b => a + b` para los `fun` anidados.

Seguiremos diciendo «función de dos argumentos» y «segundo argumento». Es una manera de hablar de una función currificada, de tipo `A → B → C`, y no otra clase de función.

La currificación tiene una lectura lógica que ya conoces del capítulo 2, donde derivamos `curry` y `uncurry`: decir «de $A$ y $B$ se sigue $C$» equivale a decir «de $A$ se sigue que de $B$ se sigue $C$». El tipo `A → B → C` es la segunda forma.

En Python y en TypeScript hay que currificar a propósito, y la versión currificada es una función distinta de la normal, con otro tipo y otra forma de llamarla:

```python
def add(a: int, b: int) -> int:
    return a + b


def add_curried(a: int) -> Callable[[int], int]:
    return lambda b: a + b


add_three = add_curried(3)
print(add(3, 4))  # 7
print(add_curried(3)(4))  # 7
print(add_three(4))  # 7
```

```typescript
function add(a: number, b: number): number {
  return a + b;
}

const addCurried = (a: number) => (b: number) => a + b;

const addThree = addCurried(3);
console.log(add(3, 4)); // 7
console.log(addCurried(3)(4)); // 7
console.log(addThree(4)); // 7
```

(El fragmento de Python necesita `from collections.abc import Callable` al principio del archivo.) En Lean, `add` ya es `add_curried`.

### Aplicación parcial

Si `add 3 4` es `(add 3) 4`, entonces `add 3` es una expresión con sentido por sí sola:

```lean
#check add 3      -- add 3 : Nat → Nat

def addThree : Nat → Nat := add 3

#eval addThree 4     -- 7
#eval addThree 10    -- 13
```

Dar a una función menos argumentos de los que admite se llama *aplicación parcial* (partial application). El resultado es una función que espera los argumentos restantes. `addThree` es «sumar tres», obtenida sin escribir ningún `fun`.

> **Advertencia (una función no se puede mostrar).** Si olvidas un argumento, no obtienes un error de tipos, porque la aplicación parcial es legal. Lo que obtienes, al evaluar, es esto. Para `#eval add 3`:
>
> ```text
> Pruebas.lean:2:0: error: could not synthesize a `Repr` or `ToString` instance for type
>   Nat → Nat
> ```
>
> `Repr` y `ToString` son los mecanismos con los que Lean convierte un valor en texto (capítulo 11). El mensaje dice que no sabe mostrar un valor de tipo `Nat → Nat`. Cuando lo veas con un tipo que contiene una flecha, cuenta los argumentos: casi seguro que falta uno.

### Funciones que reciben funciones

Si las funciones son valores, se pueden pasar como argumento:

```lean
def twice (f : Nat → Nat) (n : Nat) : Nat := f (f n)

#eval twice double 5                  -- 20
#eval twice addThree 5                -- 11
#eval twice (fun n => n * n) 3        -- 81
#check (twice)    -- twice : (Nat → Nat) → Nat → Nat
```

`twice` aplica dos veces la función que recibe. En su tipo, los paréntesis de `(Nat → Nat) → Nat → Nat` son imprescindibles: indican que el primer argumento es una función. Sin ellos sería el tipo de una función de tres naturales. También lo son en el cuerpo: `f f n` significaría `(f f) n`, que aplica `f` a sí misma y no tiene tipo correcto.

## 7.4 Definiciones locales y condicionales

### `let`

Dentro de una expresión se puede dar nombre a un resultado intermedio con `let`:

```lean
def sumOfSquares (a b : Nat) : Nat :=
  let a2 := a * a
  let b2 := b * b
  a2 + b2

#eval sumOfSquares 3 4    -- 25
```

Cada `let nombre := valor` introduce un nombre que se puede usar en lo que viene después. La expresión completa vale lo que valga su última línea. Para escribirlo en una sola línea, separa con punto y coma:

```lean
#eval let x := 5; x * x    -- 25
```

`let` se parece al `const` de TypeScript: el nombre no se puede reasignar. Y no es una sentencia: `let x := v; e` es una expresión, que vale lo que valga `e` cuando `x` significa `v`. Sí se puede *volver a declarar* un nombre con otro `let`, y entonces el nuevo oculta al antiguo de ahí en adelante:

```lean
def shadow (n : Nat) : Nat :=
  let n := n + 1
  let n := n * 2
  n

#eval shadow 3    -- 8
```

Parece una mutación, pero no lo es: hay tres nombres distintos que se escriben igual, cada uno con un único valor. Es legal y poco recomendable.

### `where`

A veces la definición auxiliar es una función entera, y resulta más claro leer primero la expresión principal y después los detalles. Para eso sirve `where`:

```lean
def hypotenuseSquared (a b : Nat) : Nat :=
  square a + square b
where
  square (n : Nat) : Nat := n * n

#eval hypotenuseSquared 3 4    -- 25
```

Tras `where` van una o más definiciones, escritas como las de `def` pero sin la palabra `def`. Pertenecen a la definición a la que acompañan: fuera de ella su nombre lleva el de esta como prefijo (`hypotenuseSquared.square`), y por eso no chocan con otras definiciones que se llamen igual. `let` va antes de la expresión que lo usa y `where`, después.

### `if … then … else`

El condicional de Lean es una expresión:

```lean
def larger (n m : Nat) : Nat :=
  if n < m then m else n

#eval larger 3 7                              -- 7
#eval if 3 < 5 then "menor" else "mayor"      -- "menor"
#eval (if 3 < 5 then 10 else 20) + 1          -- 11
```

`if c then a else b` vale `a` si la condición `c` se cumple y `b` si no. Como es una expresión, puede aparecer donde quepa un valor: como cuerpo de una función, como argumento, dentro de una suma. Es el operador condicional que Python y TypeScript tienen además de su sentencia `if`:

```python
def describe(n: int, m: int) -> str:
    return "menor" if n < m else "mayor o igual"
```

```typescript
function describe(n: number, m: number): string {
  return n < m ? "menor" : "mayor o igual";
}
```

De que sea una expresión se siguen dos consecuencias:

- **El `else` es obligatorio.** Una expresión tiene que valer algo en todos los casos. Si lo omites, el error de sintaxis dice `expected 'else'`.
- **Las dos ramas deben tener el mismo tipo**, que es el tipo del condicional. `if 3 < 5 then "menor" else true` da un error de tipos, que aquí Lean titula `Application type mismatch`: el mensaje dice que `true` tiene tipo `Bool`, el de los booleanos, y que se esperaba un `String`.

Los condicionales se encadenan con `else if`:

```lean
def classify (n : Nat) : String :=
  if n == 0 then "cero"
  else if n % 2 == 0 then "par"
  else "impar"

#eval classify 0    -- "cero"
#eval classify 7    -- "impar"
```

El operador `==` compara dos valores y dice si son iguales. Los demás operadores de comparación son `!=` (distinto), `<`, `>`, `<=` y `>=`. Los dos últimos tienen una forma Unicode, `≤` y `≥`, que se escriben `\le` y `\ge` y que Lean usa al mostrar resultados.

### Qué es exactamente la condición

Hay un detalle que conviene mirar de cerca. Preguntemos por el tipo de las dos clases de condición que han aparecido:

```lean
#check 2 == 3     -- 2 == 3 : Bool
#check 2 < 3      -- 2 < 3 : Prop
#eval 2 < 3       -- true
```

`2 == 3` tiene tipo `Bool`, el tipo de los valores `true` y `false` de cualquier lenguaje. Pero `2 < 3` tiene tipo `Prop`, y `Prop` es el tipo de las *proposiciones*: enunciados matemáticos, de los que tiene sentido preguntarse si son ciertos y que se pueden demostrar. Un enunciado no es un dato `true` o `false`; es una afirmación.

> **Nuevo concepto (Decidibilidad, versión mínima).** En `if n < m then … else …`, la condición `n < m` es una proposición, no un booleano. Para elegir una rama, Lean necesita un procedimiento que *decida*, calculando, si esa proposición se cumple. Para las comparaciones entre números, caracteres y cadenas ese procedimiento existe y Lean lo encuentra solo; por eso el `if` funciona y por eso `#eval 2 < 3` responde `true`. Una proposición con un procedimiento así se llama *decidible* (decidable). Una condición booleana, como `n == 0`, también sirve: donde espera una proposición, Lean lee un booleano `b` como la proposición «`b` vale `true`», que siempre es decidible.

No todas las proposiciones son decidibles, pero sí todas las condiciones que escribiremos en la Parte II. El [capítulo 21](21-automatizacion.md) explica el mecanismo completo y la relación entre `Bool` y `Prop`.

## 7.5 Encadenar funciones

Al componer varias funciones, los paréntesis se acumulan. Lean ofrece cuatro notaciones para evitarlo; ninguna añade capacidad al lenguaje. Usaremos `double`, de la sección 7.2, y esta otra:

```lean
def square (n : Nat) : Nat := n * n

#eval double (square (3 + 1))    -- 32
```

### Tuberías: `|>` y `<|`

El operador `|>` pasa el valor de su izquierda a la función de su derecha: `x |> f` significa `f x`.

```lean
#eval 3 + 1 |> square |> double    -- 32
```

Se lee de izquierda a derecha, en el orden en que ocurren las cosas, como la tubería `|` de la terminal. Para leerlo así hacen falta dos convenios: `|>` liga más débil que `+`, y encadena hacia la izquierda. La línea es `((3 + 1) |> square) |> double`, es decir, `double (square (3 + 1))`.

El operador `<|` hace lo contrario: `f <| x` significa `f x`. Parece inútil, pero tiene una precedencia muy baja, así que todo lo que queda a su derecha se agrupa sin necesidad de paréntesis:

```lean
#eval double <| square <| 3 + 1    -- 32
```

Piensa en `<|` como en un paréntesis que se abre ahí y se cierra al final de la expresión.

### Composición: `∘`

`f ∘ g` es la composición de funciones de las matemáticas: la función que aplica primero `g` y después `f`. Es decir, `f ∘ g` es `fun x => f (g x)`. El símbolo se escribe `\circ`.

```lean
#check double ∘ square       -- double ∘ square : Nat → Nat
#eval (double ∘ square) 4    -- 32
```

A diferencia de una tubería, `double ∘ square` no necesita ningún argumento: es una función, y se puede pasar a otra, como en `twice (double ∘ square) 1`. En la lectura lógica, componer funciones es la transitividad de la implicación, el `compose` del capítulo 1.

### Funciones abreviadas: `(· + 1)`

Las funciones anónimas pequeñas, como `fun n => n + 1`, son tan frecuentes que tienen una abreviatura. Se escribe la expresión entre paréntesis y se pone un punto centrado, `·`, en el lugar del argumento:

```lean
#check (· + 1)                -- fun x => x + 1 : Nat → Nat
#eval twice (· + 3) 10        -- 16
#eval twice (2 * ·) 10        -- 40
#eval 5 |> (· + 1) |> double  -- 12
```

`(· + 1)` es `fun x => x + 1`, como muestra la respuesta de `#check`. El punto centrado se escribe `\.` en el editor. Los paréntesis son obligatorios y marcan dónde empieza y dónde acaba la función. Si aparecen dos puntos, la función tiene dos argumentos, en orden de izquierda a derecha: `(· + ·)` es `fun x y => x + y`.

La abreviatura conviene para funciones de una sola operación. Si la expresión se complica, un `fun` se lee mejor.

## 7.6 Pureza, inmutabilidad y orden de evaluación

### Funciones puras

Volvamos a la pregunta de la motivación.

> **Definición (Función pura).** Una función es *pura* (pure) si su resultado depende únicamente de sus argumentos y evaluarla no tiene ningún otro efecto observable: no modifica ninguna variable, no escribe en pantalla ni en un archivo, no lee la hora, no lanza excepciones.

En Lean, **todas las funciones son puras**. No es una disciplina que se pida al programador, sino una propiedad del lenguaje: no existe la asignación, no hay variables globales modificables, y una función de tipo `Nat → Nat` no tiene manera de imprimir un mensaje ni de consultar el reloj. La función `next_id` de la motivación no se puede escribir.

Los programas de verdad necesitan efectos, como leer un archivo o escribir un resultado. Lean los permite, pero obliga a declararlos en el tipo: eso significaba el `IO` de `main : IO Unit` en el capítulo 6, y es el tema del capítulo 12.

La otra cara de la pureza es la *inmutabilidad* (immutability). Un valor, una vez construido, no cambia, y un nombre, una vez definido, significa siempre lo mismo. Las operaciones que en otros lenguajes modifican un dato, en Lean devuelven un dato nuevo.

### Razonar sustituyendo

La recompensa es que el álgebra de la escuela vuelve a funcionar. Como una función pura devuelve siempre lo mismo para los mismos argumentos, cualquier expresión se puede sustituir por otra igual sin que cambie el significado del programa. Calcular el valor de una expresión es sustituir repetidamente cada nombre por su definición:

```text
  twice double 5
= double (double 5)        definición de twice
= double (5 + 5)           definición de double
= double 10                aritmética
= 10 + 10                  definición de double
= 20                       aritmética
```

Esta manera de trabajar se llama *razonamiento ecuacional* (equational reasoning). Cada línea es igual a la anterior. Cada paso de «definición» junta dos cosas: sustituir el nombre por el `fun` que abrevia (sección 7.3) y hacer una β-reducción del capítulo 3 por cada argumento, que sustituye el parámetro por el argumento en el cuerpo. En el primer paso hay dos: `f` por `double` y después `n` por `5`.

La cadena se podía haber hecho en otro orden. Por ejemplo, desplegando primero la `double` de fuera:

```text
  double (double 5)
= double 5 + double 5      definición de double (la de fuera)
= (5 + 5) + (5 + 5)        definición de double, dos veces
= 20                       aritmética
```

El resultado es el mismo. En Lean lo es siempre: el valor de una expresión no depende del orden en que se hagan las sustituciones. Es el comportamiento que el capítulo 3 enunció para el cálculo lambda con el nombre de confluencia: se reduzca por donde se reduzca, la forma normal es única. En Python esto es falso, y la motivación lo demostraba: el paso de la primera línea a la segunda, que duplica la expresión `double 5`, es justo el que convertiría `2 * next_id()` en `next_id() + next_id()`.

> **Nuevo concepto (Razonamiento ecuacional).** En un lenguaje puro, una expresión se puede sustituir siempre por su valor, y un nombre por su definición, en cualquier contexto. Para saber qué hace una función basta con leer su definición: no hay que conocer el estado del programa, porque no hay estado.

Esto no es un teorema que hayamos demostrado: es la descripción de cómo se comporta el lenguaje. Pero es la base de casi todo lo que viene. Cuando en la Parte III demostremos que dos expresiones son iguales, la prueba más sencilla consistirá en pedirle a Lean que calcule las dos y compruebe que llega al mismo sitio. Y la idea de la Parte I de que normalizar una prueba es evaluar un programa (capítulos 2 y 4) solo tiene sentido en un lenguaje en el que evaluar es sustituir.

### Orden de evaluación

Al ejecutar un programa, Lean sí sigue un orden: la *evaluación estricta* (strict evaluation). Antes de llamar a una función, evalúa todos sus argumentos. Es la estrategia de reducción que el capítulo 3 atribuía a Python y a TypeScript, y el primer orden que seguimos arriba, el que calculó `double 5` una sola vez.

Hay tres construcciones que no evalúan todo lo que contienen:

- `if c then a else b` evalúa solo la rama elegida;
- `a && b` (la conjunción de booleanos, sección 7.7) no evalúa `b` si `a` es `false`;
- `a || b` (la disyunción) no evalúa `b` si `a` es `true`.

En un lenguaje puro, y en el que además toda función termina, el orden de evaluación solo influye en el coste: cuánto tarda el programa y cuánta memoria usa. Nunca en el resultado. La exigencia de que toda función termine la estudia el capítulo 9.

## 7.7 Tipos básicos

Esta sección recorre los tipos de los datos elementales y se detiene en lo que sorprende.

### `Nat`: los números naturales

`Nat` es el tipo de los números naturales: 0, 1, 2, y así sin límite. No hay desbordamiento. Un `Nat` crece lo que haga falta, como un `int` de Python y a diferencia de un `number` de TypeScript:

```lean
#eval 2 ^ 100    -- 1267650600228229401496703205376
```

La primera sorpresa es la resta:

```lean
#eval 5 - 2    -- 3
#eval 2 - 5    -- 0
```

En `Nat` no hay números negativos, así que `2 - 5` no puede valer `-3`. Lean define la resta de naturales como *resta truncada* (truncated subtraction): si el resultado debería ser negativo, es `0`.

La segunda es la división por cero:

```lean
#eval 7 / 0    -- 0
#eval 7 % 0    -- 7
```

No hay error ni excepción: una función pura no puede lanzarlas. Como veremos en el capítulo 9, en Lean toda función debe devolver un resultado para todos sus argumentos, y el valor elegido para `n / 0` es `0`.

> **Advertencia (la aritmética de `Nat` no es la de los enteros).** Con resta truncada, identidades que das por supuestas dejan de valer. `3 - 5 + 5` es `5`, no `3`, porque `3 - 5` ya es `0`. Si un cálculo puede pasar por valores negativos, usa `Int`. Estas definiciones parecen arbitrarias, pero tienen una ventaja que apreciaremos al demostrar: la resta y la división están definidas para todos los argumentos. A cambio, propiedades como $(a - b) + b = a$ solo valen con una hipótesis, aquí $b \le a$.

Son convenciones peligrosas para quien las olvida, y conviene saber desde ahora cómo se convive con ellas. Para la lógica son inofensivas: ningún teorema dirá que siete entre cero «es» cero en la aritmética de la escuela, y las propiedades de la división que solo valen con divisor distinto de cero llevarán esa condición como hipótesis (sección 9.3). El riesgo está en el programa, que puede seguir adelante con un `0` donde debería haberse detenido. Hay tres defensas, y las veremos por este orden: usar `Int` cuando el cálculo puede pasar por negativos; devolver un tipo que admita que falte el resultado, como hace el capítulo 10 con `Option` y el evaluador del capítulo 13 con la división entre cero; y pedir como argumento la prueba de que el divisor no es cero, que es lo que permiten los tipos de la Parte III.

### Literales numéricos e `Int`

`Int` es el tipo de los números enteros, positivos y negativos, también sin límite de tamaño. ¿Cómo se escribe un entero? El literal `2` es un `Nat`, según nos dijo `#check` en el capítulo 6. Pero eso no era toda la verdad:

```lean
#check 2            -- 2 : Nat
#check (2 : Int)    -- 2 : Int
#check (2 : Float)  -- 2 : Float
```

La notación `(e : T)` es una *adscripción de tipo* (type ascription): le dice a Lean que la expresión `e` debe tener el tipo `T`. No es una operación de conversión: informa de lo que se espera.

> **Nuevo concepto (Literal numérico polimórfico, versión mínima).** Un literal como `2` no pertenece a un tipo fijo. Toma el tipo numérico que el contexto espere: `Nat`, `Int`, `Float` u otro. Solo cuando el contexto no dice nada, Lean elige `Nat`. El mecanismo que lo hace posible se explica en el capítulo 11.

Esto explica el `7 / 2` del capítulo 6: nada indicaba un tipo, así que los dos literales fueron `Nat` y la división fue la de los naturales. El contexto puede venir de una adscripción, de una anotación en un `def`, del tipo de un parámetro o del otro operando:

```lean
#eval (2 : Int) - 5      -- -3
#eval (2 - 5 : Int)      -- -3
#check 2 + 2.5           -- 2 + 2.5 : Float
#check -3                -- -3 : Int
```

En la primera línea basta con adscribir un operando: la resta opera entre dos valores del mismo tipo, así que el `5` es también un `Int`. En la segunda, la adscripción alcanza a los dos literales. En la tercera, `2.5` no puede ser un `Nat` y, a falta de otra indicación, es un `Float`, que arrastra al `2`. La cuarta muestra una cortesía de Lean: como en `Nat` no hay opuestos, un literal con signo menos se toma como `Int` si nada indica otra cosa.

La división de enteros redondea de manera que el resto nunca sea negativo:

```lean
#eval (-7 : Int) / 2    -- -4
#eval (-7 : Int) % 2    -- 1
```

Con divisor positivo coincide con `//` y `%` de Python. No coincide con TypeScript, donde `Math.trunc(-7 / 2)` es `-3` y `-7 % 2` es `-1`. Con divisor negativo tampoco coincide con Python: `7 % -2` vale `1` en Lean y `-1` en Python.

### Convertir entre tipos numéricos

Lean no mezcla tipos numéricos por su cuenta. Si `n` es un `Nat` y hace falta un `Float`, hay que pedirlo:

```lean
def count : Nat := 7

#eval count.toFloat / 2      -- 3.500000
#eval (count : Int) - 10     -- -3
#eval Int.toNat (-3)         -- 0
#eval Int.natAbs (-3)        -- 3
```

`Nat.toFloat` convierte un natural en un `Float`. La única conversión que Lean inserta por su cuenta es la de `Nat` a `Int`, que no pierde información: basta la adscripción `(count : Int)`, porque al pedir un `Int` donde hay un `Nat` Lean añade la conversión él mismo (con `(count : Float)` no lo hace, y da un error de tipos). En sentido contrario hay que elegir qué hacer con los negativos: `Int.toNat` los convierte en `0` e `Int.natAbs` da el valor absoluto.

> **Advertencia (los literales se adaptan; las variables no).** `2 + 2.5` funciona porque `2` es un literal y puede ser un `Float`. Pero `count` ya es un `Nat` y no puede ser otra cosa. `#eval count + 2.5` falla con este mensaje:
>
> ```text
> Pruebas.lean:3:14: error(lean.synthInstanceFailed): failed to synthesize instance of type class
>   OfScientific Nat
>
> Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
> ```
>
> Lean ha decidido que la suma es de naturales, porque `count` lo es, y no sabe leer `2.5` como un `Nat`: `OfScientific` es el nombre interno de los literales con punto decimal. La solución es convertir: `count.toFloat + 2.5`.

### `Float`: coma flotante

`Float` es el tipo de los números en coma flotante de doble precisión de la norma IEEE 754: el `float` de Python y el `number` de TypeScript. Un literal con punto decimal o con exponente es un `Float`. Ya podemos cumplir la promesa del capítulo 6 y obtener `3.5`:

```lean
#eval 7.0 / 2            -- 3.500000
#eval (7 : Float) / 2    -- 3.500000
#eval (7 / 2 : Float)    -- 3.500000
#eval Float.sqrt 2       -- 1.414214
#eval 1.5e3              -- 1500.000000
```

Lean muestra los `Float` con seis decimales. El valor guardado tiene toda la precisión; solo es la presentación.

`Float` trae consigo todas las rarezas de la coma flotante, que no son de Lean sino de la norma:

```lean
#eval 0.1 + 0.2 == 0.3          -- false
#eval (1 : Float) / 0           -- inf
#eval (0 : Float) / 0           -- NaN
#eval (0 : Float) / 0 == (0 : Float) / 0    -- false
```

`NaN` («no es un número») no es igual ni a sí mismo. `Float` sirve para calcular y es un mal terreno para demostrar; en este libro aparecerá poco.

> **Para profundizar.** En la versión 4.36.0, `min` y `max` sobre `Float` siguen la norma IEEE 754-2019 en dos detalles: si un argumento es `NaN`, el resultado es `NaN`, y el cero negativo cuenta como menor que el positivo.

```lean
#eval min (0.0 : Float) (-0.0)      -- -0.000000
#eval max (-0.0 : Float) 0.0        -- 0.000000
#eval max 1 ((0 : Float) / 0)       -- NaN
#eval (-0.0 : Float) < 0.0          -- false
```

La última línea muestra que el operador `<` no hace esa distinción: para él, los dos ceros son iguales.

### `Bool`

`Bool` tiene dos valores, `true` y `false`, en minúsculas. Las operaciones son las habituales: `&&` (y), `||` (o) y `!` (no).

```lean
#eval true && false      -- false
#eval true || false      -- true
#eval !true              -- false
#eval 3 == 3 && 2 < 5    -- true
```

En la última línea, `2 < 5` es una proposición y `&&` espera un `Bool`. Lean la convierte solo, por el mismo motivo por el que funciona el `if`: es decidible. `#check 3 == 3 && 2 < 5` muestra la conversión, escrita `decide (2 < 5)`. Así, una función que devuelve `Bool` puede usar comparaciones:

```lean
def isTeen (age : Nat) : Bool := 13 <= age && age <= 19

#eval isTeen 15    -- true
#eval isTeen 30    -- false
```

### `Char` y `String`

Un `Char` es un carácter Unicode y se escribe entre comillas simples. Un `String` es una cadena de caracteres y se escribe entre comillas dobles. A diferencia de Python y de TypeScript, las dos clases de comillas no son intercambiables.

```lean
#check 'a'                -- 'a' : Char
#eval 'a'.toNat           -- 97
#eval Char.ofNat 98       -- 'b'
#eval 'a'.isDigit         -- false
#eval 'a'.toUpper         -- 'A'
#eval 'a' < 'b'           -- true
```

`Char.toNat` da el código Unicode del carácter y `Char.ofNat` hace el camino inverso. Los caracteres se comparan por su código.

Las cadenas son inmutables, como en Python y en TypeScript:

```lean
#eval "año".length              -- 3
#eval "Lean".toUpper            -- "LEAN"
#eval "Lean".push '4'           -- "Lean4"
#eval "Lean" == "lean"          -- false
#eval "abeja" < "zebra"         -- true
#eval "Zebra" < "abeja"         -- true
#eval toString 42 ++ " años"    -- "42 años"
```

`length` cuenta caracteres, no bytes. `push` añade un carácter al final y, como todo en Lean, devuelve una cadena nueva. `toString` convierte en texto un valor de cualquiera de los tipos de esta sección.

El orden `<` entre cadenas es el lexicográfico, el del diccionario, pero comparando los caracteres por su código. Por eso `"Zebra"` va antes que `"abeja"`: todas las mayúsculas tienen un código menor que las minúsculas. En la versión 4.36.0 la comparación está definida sobre los bytes de la codificación UTF-8 de la cadena, lo que produce el mismo orden que comparar los códigos de los caracteres.

Dentro de una cadena, la barra invertida introduce los caracteres especiales de costumbre: `\n` es un salto de línea, `\t` un tabulador, `\"` unas comillas y `\\` la propia barra.

### Interpolación: `s!"…"`

Para construir un texto a partir de valores, concatenar con `++` y `toString` resulta pesado. Una cadena precedida de `s!` admite huecos entre llaves, y cada hueco contiene una expresión cualquiera:

```lean
def user := "Ana"

#eval s!"Hola, {user}. Tu nombre tiene {user.length} letras."
-- "Hola, Ana. Tu nombre tiene 3 letras."
#eval s!"7 / 2 = {7 / 2}, pero 7.0 / 2 = {7.0 / 2}"
-- "7 / 2 = 3, pero 7.0 / 2 = 3.500000"
```

Es la *interpolación de cadenas* (string interpolation), como `f"Hola, {user}"` en Python y `` `Hola, ${user}` `` en TypeScript. Lean evalúa cada hueco, lo convierte en texto con `toString` y lo concatena todo. Estaba en el `main` de la plantilla del capítulo 6.

### `Unit`

`Unit` es el tipo que tiene un único valor, que se escribe `()`:

```lean
#check ()      -- () : Unit
```

Un valor de tipo `Unit` no lleva información. Sirve para decir «aquí no hay nada que devolver», como `None` de tipo de retorno en Python y `void` en TypeScript. En `main : IO Unit`, el `Unit` decía que el programa no produce ningún resultado, aparte de sus efectos. Es el tipo unit del capítulo 3; en la lectura lógica, un tipo con exactamente un habitante corresponde al enunciado verdadero $\top$ del capítulo 2, que se demuestra sin aportar nada.

### Resumen de los tipos básicos

| Tipo | Valores | Ejemplo de literal | Python | TypeScript |
|---|---|---|---|---|
| `Nat` | Naturales, sin límite | `42` | `int` (sin negativos) | `bigint` (sin negativos) |
| `Int` | Enteros, sin límite | `(-3 : Int)` | `int` | `bigint` |
| `Float` | Coma flotante de 64 bits | `2.5` | `float` | `number` |
| `Bool` | `true`, `false` | `true` | `bool` | `boolean` |
| `Char` | Un carácter Unicode | `'a'` | No tiene | No tiene |
| `String` | Texto | `"hola"` | `str` | `string` |
| `Unit` | Solo `()` | `()` | `None` | `void`, `undefined` |

Las correspondencias son aproximadas. Indican qué tipo usarías para lo mismo, no que se comporten igual.

### Ejemplo trabajado: formatear una duración

> **Ejemplo.** Queremos una función que reciba una cantidad de segundos y devuelva un texto como `"1:02:05"`: horas, minutos y segundos, estos dos últimos siempre con dos cifras.

Primero el tipo. La entrada no puede ser negativa, así que es un `Nat`; la salida es un `String`. Después el cálculo: las horas son el cociente entre 3600; los minutos, lo que sobra de las horas dividido entre 60; los segundos, el resto entre 60. La división entera de `Nat` es aquí justo la que queremos. El relleno con un cero lo necesitan los minutos y los segundos: una función auxiliar.

```lean
def clock (seconds : Nat) : String :=
  let h := seconds / 3600
  let m := seconds % 3600 / 60
  let s := seconds % 60
  s!"{h}:{pad m}:{pad s}"
where
  pad (n : Nat) : String :=
    if n < 10 then s!"0{n}" else s!"{n}"

#eval clock 3725    -- "1:02:05"
#eval clock 59      -- "0:00:59"
```

Ahí está casi todo el capítulo: tres `let`, una función local con `where`, un `if` con una condición decidible, aritmética de naturales e interpolación. No hay ninguna variable que cambie ni ningún `return`. Para comprobar `clock 3725` a mano se sustituye: `h` es `3725 / 3600`, o sea `1`; `m` es `3725 % 3600 / 60`, es decir, `125 / 60`, que es `2`; `s` es `3725 % 60`, que es `5`; y el resultado es `s!"{1}:{pad 2}:{pad 5}"`, que da `"1:02:05"`.

## 7.8 Organizar el código

Con unas decenas de definiciones aparecen dos problemas: los nombres chocan y los archivos crecen. Lean tiene un mecanismo para cada uno y, a diferencia de Python, son independientes entre sí.

### Espacios de nombres: `namespace`

Un *espacio de nombres* (namespace) es un prefijo que comparten varias definiciones:

```lean
namespace Geometry

def pi : Float := 3.14159

def circleArea (r : Float) : Float := pi * r * r

end Geometry

#eval Geometry.circleArea 2    -- 12.566360
#check Geometry.pi             -- Geometry.pi : Float
```

Entre `namespace Geometry` y `end Geometry`, cada definición recibe el prefijo `Geometry.`. Dentro del bloque se usan los nombres cortos, y por eso `circleArea` menciona `pi` a secas. Fuera hay que escribir el nombre completo. Así, otro espacio de nombres puede tener su propio `pi` sin conflicto.

Un espacio de nombres es solo una convención sobre los nombres. Se puede cerrar y volver a abrir más abajo, o en otro archivo, y se puede prescindir del bloque escribiendo el prefijo en el `def`:

```lean
def Geometry.squareArea (side : Float) : Float := side * side

#eval Geometry.squareArea 3    -- 9.000000
```

Aquí está el origen de la notación de punto de la sección 7.1. `String.length` es una función llamada `length` en el espacio de nombres `String`, que se llama igual que el tipo. Cuando escribes `"Lean".length`, Lean ve que `"Lean"` es un `String` y busca `String.length`. Nada te impide añadir funciones al espacio de nombres de un tipo que ya existe, y usarlas con punto:

```lean
def Nat.double (n : Nat) : Nat := n + n

#eval Nat.double 21    -- 42
#eval (21).double      -- 42
```

No se ha modificado el tipo `Nat`: `Nat.double` es una función corriente con un nombre bien elegido.

### `open`

Para no escribir el prefijo una y otra vez, `open` hace accesibles los nombres cortos de un espacio de nombres:

```lean
open Geometry

#eval circleArea 1     -- 3.141590
#eval squareArea 2     -- 4.000000
```

`open` no define nada ni cambia ningún nombre: `circleArea` sigue llamándose `Geometry.circleArea`. Solo autoriza a escribirlo abreviado desde ese punto.

### Secciones y `variable`

Una *sección* (section) delimita un trozo del archivo, entre `section` y `end`. Sirve para dos cosas. La primera es limitar el alcance de un `open`: uno escrito dentro de una sección deja de tener efecto cuando la sección termina. La segunda es declarar parámetros comunes con `variable`:

```lean
section Rectangle

variable (width height : Nat)

def area : Nat := width * height
def perimeter : Nat := 2 * (width + height)
def isSquare : Bool := width == height

end Rectangle

#check area         -- area (width height : Nat) : Nat
#eval area 3 4      -- 12
#eval perimeter 3 4 -- 14
#eval isSquare 3 4  -- false
```

`variable (width height : Nat)` no define nada. Declara que, hasta el final de la sección, las definiciones que mencionen `width` o `height` los recibirán como parámetros. `area` parece no tener parámetros, pero `#check` muestra que tiene dos. Lean solo añade los que la definición usa.

> **Advertencia (`variable` no es una variable).** A pesar del nombre, `variable` no declara nada que se pueda asignar. Es una comodidad para no repetir `(width height : Nat)` en cada definición, y nada más.

El nombre de la sección es opcional. Si se pone, hay que repetirlo en el `end`. A diferencia de un espacio de nombres, una sección no añade ningún prefijo: `area` se llama `area`.

### Módulos e `import`

El segundo mecanismo reparte el código en archivos. Como vimos en el capítulo 6, cada archivo `.lean` es un módulo, y su nombre es su ruta con puntos en lugar de barras: `MiProyecto/Basic.lean` es el módulo `MiProyecto.Basic`. La orden `import` pone a disposición de un archivo todo lo definido en otro módulo.

Vamos a comprobarlo. En el proyecto `MiProyecto` del capítulo 6, crea el archivo `MiProyecto/Geometry.lean` con este contenido:

```lean
namespace Geometry

def rectArea (width height : Nat) : Nat := width * height

end Geometry
```

Y sustituye el contenido de `Pruebas.lean` por este:

```lean
import MiProyecto.Geometry

#eval Geometry.rectArea 3 4    -- 12
```

En VS Code no hay que hacer nada especial, porque la extensión trabaja a través de lake. En la terminal hay un cambio respecto al capítulo 6: la orden `lean Pruebas.lean` ya no basta. `lean` a secas no sabe nada del proyecto, no encuentra el módulo y responde `unknown module prefix 'MiProyecto'`. Hay que pedírselo a lake:

```bash
lake lean Pruebas.lean
```

```text
✔ [2/4] Built MiProyecto.Geometry (209ms)
12
```

`lake lean` compila primero los módulos que el archivo importa y después ejecuta `lean` sobre él. Sirve también para los archivos sin `import`.

Las reglas de `import` son pocas:

- **Va al principio del archivo**, antes de cualquier otra orden. En otro sitio, el error es `invalid 'import' command, it must be used in the beginning of the file`.
- **Lo importa todo.** No hay un equivalente de `from m import f` ni de `import { f } from "m"`: quedan disponibles todas las definiciones del módulo, y las de los módulos que él importe.
- **No abrevia nombres.** La función se sigue llamando `Geometry.rectArea`; para escribir `rectArea` a secas hace falta, además, `open Geometry`.
- **El nombre del módulo y el del espacio de nombres son independientes.** Aquí coinciden por costumbre. Un módulo puede contener varios espacios de nombres, y un espacio de nombres puede repartirse entre varios módulos.

En Python, el archivo *es* el espacio de nombres: `import geometry` te da `geometry.rect_area`. En Lean son dos decisiones separadas: `import` responde a «¿qué archivos necesito?» y `namespace`/`open`, a «¿cómo se llaman las cosas?».

Queda una pregunta: ¿de dónde han salido `Nat`, `String` o `Nat.gcd`, si no hemos importado nada? De la biblioteca que acompaña a Lean. Su parte básica se importa sola en todos los archivos.

## 7.9 Un hueco en el programa: `sorry`

Los ejercicios de este capítulo, y los de toda la Parte II, te darán definiciones a medio escribir para que las completes. Lean tiene una palabra para marcar el sitio que falta:

```lean
def triple (n : Nat) : Nat := sorry
```

> **Nuevo concepto (`sorry`, versión mínima).** `sorry` es un hueco. Se puede escribir en el lugar de cualquier expresión, del tipo que sea, y Lean lo acepta como si fuera una expresión de ese tipo. A cambio, marca la definición con un aviso.

El aviso es este, y aparece subrayado en naranja en el editor:

```text
Pruebas.lean:1:4: warning: declaration uses `sorry`
```

Es un aviso (`warning`), no un error: el archivo compila, y las definiciones que vienen después pueden usar `triple`. Lo que no se puede hacer es ejecutar el hueco. `#eval triple 3` se niega:

```text
Pruebas.lean:2:0: error: Aborting evaluation since the expression depends on the 'sorry' axiom, which can lead to runtime instability and crashes.

To attempt to evaluate anyway despite the risks, use the '#eval!' command.
```

`sorry` sirve para trabajar de fuera adentro: escribes los tipos de todas las funciones, dejas los cuerpos como `sorry`, compruebas que las piezas encajan y rellenas los huecos de uno en uno. Un programa terminado no contiene ninguno.

Desde el punto de vista de la Parte I, `sorry` es una expresión que habita cualquier tipo: exactamente la clase de trampa que en el capítulo 1 hacían `raise` y los bucles infinitos, y con la que se podía «implementar» cualquier firma. Lean tiene la trampa, pero con dos diferencias: la deja a la vista, con un aviso, y recuerda qué definiciones dependen de ella. Cuando los tipos sean enunciados y los programas, demostraciones, un `sorry` será una demostración que falta, y Lean sabrá decir de qué teoremas no hay que fiarse por culpa suya. Lo veremos en los capítulos 19 y 25.

## Ejercicios

Las plantillas están en `codigo/Cap07_Ejercicios.lean` y las soluciones, en [F-soluciones-07.md](F-soluciones-07.md) y en `codigo/Cap07_Soluciones.lean`. Cada `sorry` es un hueco que debes sustituir por una expresión. Las órdenes `#eval` de comprobación van comentadas, porque Lean se niega a evaluar una definición con `sorry`: quita los guiones cuando hayas rellenado el hueco.

**Ejercicio 7.1 (★).** Predice la respuesta de Lean a cada orden antes de comprobarla.

```lean
#check 2 + 3
#check (2 : Int) + 3
#check 2 + 3.0
#check 2 < 3
#check 2 == 3
#eval 10 - 4 - 3
#eval 4 - 10 + 10
#eval (4 - 10 + 10 : Int)
#eval 10 / 4
#eval 10.0 / 4
#eval "ab".length + 'a'.toNat
#eval if 2 + 2 == 4 then "bien" else "mal"
```

**Ejercicio 7.2 (★).** Completa las tres definiciones.

```lean
-- El cubo de un número natural.
def cube (n : Nat) : Nat := sorry

-- La media de dos números en coma flotante.
def average (a b : Float) : Float := sorry

-- ¿Es `c` una vocal minúscula sin tilde?
def isVowel (c : Char) : Bool := sorry

-- #eval cube 3            -- 27
-- #eval average 3 4       -- 3.500000
-- #eval isVowel 'e'       -- true
-- #eval isVowel 'x'       -- false
```

**Ejercicio 7.3 (★).** La resta de `Nat` trunca. Escribe `distance`, que devuelve la diferencia entre dos naturales sin importar cuál es el mayor.

```lean
def distance (a b : Nat) : Nat := sorry

-- #eval distance 3 10    -- 7
-- #eval distance 10 3    -- 7
-- #eval distance 5 5     -- 0
```

**Ejercicio 7.4 (★★).** Sobre currificación y aplicación parcial. Parte de esta definición:

```lean
def scale (factor n : Nat) : Nat := factor * n
```

1. Sin preguntar a Lean, escribe el tipo de `scale`, de `scale 3` y de `scale 3 5`. Compruébalo después con `#check`.
2. Define `triple` por aplicación parcial de `scale`, sin usar `fun` ni parámetros.
3. Define `swapArgs`, que recibe una función de dos argumentos y devuelve la misma función con los argumentos en el orden contrario.

```lean
def triple : Nat → Nat := sorry

def swapArgs (f : Nat → Nat → Nat) : Nat → Nat → Nat := sorry

-- #eval triple 7                 -- 21
-- #eval swapArgs Nat.sub 2 10    -- 8
```

`Nat.sub` es la resta de naturales como función: `Nat.sub 10 2` es `10 - 2`.

**Ejercicio 7.5 (★★).** Con las funciones `double` y `square` del capítulo:

1. Escribe `double (square (double 3))` de tres maneras: con `|>`, con `<|` y con `∘`.
2. Predice el valor de `10 |> (· - 3) |> (2 * ·)` y el de `10 |> (3 - ·) |> (2 * ·)`.
3. Escribe con `fun` la función `(· * 2 + 1)`.

**Ejercicio 7.6 (★★).** Razonamiento ecuacional, con lápiz y papel.

1. Calcula `twice square 3` paso a paso, como en la sección 7.6, indicando en cada paso qué definición usas.
2. Calcula `twice (twice double) 1` del mismo modo. Pista: empieza desplegando el `twice` de fuera, con `f` igual a `twice double`.
3. Explica por qué en Python no se puede asegurar que `f(x) + f(x)` y `2 * f(x)` valgan lo mismo, y por qué en Lean sí.

**Ejercicio 7.7 (★★).** Un año es bisiesto si es divisible entre 4, salvo que lo sea entre 100; pero los divisibles entre 400 sí lo son. Completa:

```lean
def isLeapYear (year : Nat) : Bool := sorry

def daysInFebruary (year : Nat) : Nat := sorry

-- #eval isLeapYear 2024        -- true
-- #eval isLeapYear 1900        -- false
-- #eval isLeapYear 2000        -- true
-- #eval daysInFebruary 2026    -- 28
```

**Ejercicio 7.8 (★★★).** Escribe `formatPrice`, que recibe un precio en céntimos y lo devuelve como texto en euros, con coma decimal y dos cifras para los céntimos. Usa `let` o `where` para los cálculos intermedios. Después escribe `withDiscount`, que aplica un descuento dado en tanto por ciento a un precio en céntimos, redondeando hacia abajo el precio final (no el importe del descuento). ¿Por qué es mejor guardar el precio como un `Nat` de céntimos que como un `Float` de euros?

```lean
def formatPrice (cents : Nat) : String := sorry

def withDiscount (percent cents : Nat) : Nat := sorry

-- #eval formatPrice 1205                       -- "12,05 €"
-- #eval formatPrice 99                         -- "0,99 €"
-- #eval formatPrice (withDiscount 20 1205)     -- "9,64 €"
```

**Ejercicio 7.9 (★★★).** Este código funciona, pero repite el parámetro `r` y usa nombres con prefijo escrito a mano:

```lean
def circlePi : Float := 3.14159
def circleArea (r : Float) : Float := circlePi * r * r
def circlePerimeter (r : Float) : Float := 2 * circlePi * r
```

1. Reorganízalo dentro de un espacio de nombres `Circle`, con los nombres `pi`, `area` y `perimeter`, y declara `r` una sola vez con `variable`.
2. Fuera del espacio de nombres, ¿qué responde `#check Circle.area`? ¿Y `#check Circle.pi`? ¿Tiene `pi` un parámetro `r`? ¿Por qué?
3. Define una función `Float.squared` que eleve al cuadrado, y úsala con notación de punto: `(1.5 : Float).squared`. ¿Dónde hay que definirla, dentro o fuera de `namespace Circle`? Comprueba qué ocurre en cada caso y explícalo.

## Resumen

- Un archivo de Lean es una lista de órdenes, y dentro de ellas todo son expresiones, con un tipo y un valor. No hay sentencias ni `return`; `if … then … else` y `let` son expresiones.
- `def nombre : tipo := valor` da nombre a un valor. Una definición con parámetros abrevia una cuyo valor es una función `fun x => …`. Los tipos también son expresiones, y su tipo es `Type`.
- La aplicación se escribe por yuxtaposición, `f x y`, y liga más fuerte que cualquier operador. `e.f` es `T.f e` cuando `e` tiene tipo `T`.
- Las funciones de varios argumentos están currificadas: `A → B → C` es `A → (B → C)` y `f a b` es `(f a) b`. Por eso se pueden aplicar parcialmente.
- `|>`, `<|`, `∘` y `(· + 1)` ahorran paréntesis y funciones anónimas.
- Todas las funciones son puras y todos los valores, inmutables. Por eso cualquier expresión se puede sustituir por otra igual. La evaluación es estricta, pero el orden solo afecta al coste.
- La condición de un `if`, como `n < m`, es una proposición (`Prop`), no un `Bool`. Funciona porque Lean sabe decidirla; el capítulo 21 lo explica. Un `Bool`, como `n == 0`, también sirve de condición: Lean lo lee como la proposición «vale `true`».
- En `Nat` la resta trunca (`2 - 5` es `0`) y dividir entre cero da `0`. Un literal numérico toma el tipo que espere el contexto y, si no lo hay, es un `Nat`. Las conversiones entre tipos numéricos son explícitas, salvo la de `Nat` a `Int`.
- `namespace` pone un prefijo a los nombres y `open` permite omitirlo; `section` delimita el alcance de `open` y de `variable`, que añade parámetros comunes. `import` trae otro módulo entero y no tiene que ver con los espacios de nombres.
- `sorry` es un hueco de cualquier tipo. Lean lo acepta con un aviso y se niega a evaluarlo.

## Conceptos introducidos

- Orden (command); expresión (expression) y valor (value) (sección 7.1)
- Aplicación de funciones por yuxtaposición; precedencia de la aplicación; notación de punto `e.f` como `T.f e` (sección 7.1)
- `def`, `:=`, anotación de tipo; inferencia de tipos (type inference); `#print`; error `Type mismatch` (sección 7.2)
- Tipo función `A → B` en Lean; `Type` como el tipo de los tipos de datos, en versión mínima (sección 7.2)
- `fun x => e`; las definiciones con parámetros como abreviatura de `fun` (sección 7.3)
- Currificación y aplicación parcial (partial application) en Lean; `→` asocia a la derecha y la aplicación a la izquierda; funciones como argumentos (sección 7.3)
- `let`, `where`; ocultación de nombres (sección 7.4)
- `if … then … else` como expresión; `==`, `!=`, `<`, `>`, `<=`, `>=`, `≤`, `≥` (sección 7.4)
- Decidibilidad, en versión mínima: la condición de un `if` es una proposición (`Prop`) que Lean debe poder decidir (sección 7.4)
- `|>`, `<|`, `∘`, `(· + 1)` (sección 7.5)
- Función pura (pure), inmutabilidad (immutability), razonamiento ecuacional (equational reasoning) (sección 7.6)
- Evaluación estricta (strict evaluation); `&&` y `||` en cortocircuito (sección 7.6)
- `Nat` (resta truncada, división entre cero), `Int`, `Float`, `Bool`, `Char`, `String`, `Unit` y `()` (sección 7.7)
- Literal numérico polimórfico, en versión mínima; adscripción de tipo `(e : T)`; conversiones `Nat.toFloat`, `Int.toNat`, `Int.natAbs` (sección 7.7)
- `&&`, `||`, `!`; conversión automática de una proposición decidible en `Bool` (sección 7.7)
- `toString`; interpolación de cadenas `s!"…{e}…"` (sección 7.7)
- Espacio de nombres (namespace), `namespace … end`, `open`; `def T.f` para usar la notación de punto (sección 7.8)
- Sección (section) y `variable` (sección 7.8)
- Módulos e `import`, completo; `lake lean` (sección 7.8)
- `sorry`, en versión mínima: hueco de cualquier tipo aceptado con aviso (sección 7.9)
