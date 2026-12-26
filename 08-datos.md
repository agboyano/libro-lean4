# Capítulo 8. Datos: estructuras, tipos inductivos y coincidencia de patrones

## Objetivos de aprendizaje

Al terminar este capítulo sabrás:

- declarar una estructura con `structure`, construir sus valores de tres maneras, leer sus campos y obtener una copia con algún campo cambiado;
- declarar con `inductive` una enumeración, un tipo suma cuyas variantes llevan datos y un tipo recursivo, como una lista o un árbol;
- escribir funciones sobre esos tipos con `match`, y leer los mensajes con los que Lean rechaza un análisis por casos incompleto o con alternativas inútiles;
- pedir con `deriving` que Lean genere el código para mostrar y comparar valores de un tipo propio;
- decir a qué conectiva lógica corresponden una estructura, un tipo suma y un tipo sin constructores.

## Prerrequisitos

Del registro de conceptos, este capítulo usa:

- del [capítulo 7](07-expresiones-y-funciones.md): `def`, `fun`, `let`, `if … then … else`, los tipos básicos, la notación de punto `e.f` (que significa `T.f e` cuando `e` tiene tipo `T`), los espacios de nombres, `#eval`, `#check`, `#print`, la interpolación `s!"…"` y `sorry`;
- del [capítulo 3](03-calculo-lambda.md): los tipos producto y suma del cálculo lambda, con sus formas de construir y de usar (el par $\langle e_1, e_2 \rangle$ y las proyecciones; las inyecciones y $\mathsf{case}$), el tipo vacío $\mathbf{0}$, y las clases `Left` y `Right` de Python y el tipo `Either` de TypeScript;
- del [capítulo 4](04-la-correspondencia.md): la unión discriminada de TypeScript y la exhaustividad del análisis por casos, con su rama final `assert_never` o `absurd`. Las recordamos al usarlas;
- del [capítulo 2](02-deduccion-natural.md): las reglas de la conjunción, la disyunción y el falso, solo para la sección 8.7.

Los ejemplos están reunidos en `codigo/Cap08.lean`, y las comparaciones con Python y TypeScript, en `codigo/cap08.py` y `codigo/cap08.ts`.

## Motivación: datos que no deberían existir

Un programa de dibujo maneja figuras: círculos, con un radio, y rectángulos, con un ancho y un alto. Esta es una manera muy corriente de representarlas en Python, con una sola clase que sirve para todo:

```python
@dataclass
class LooseShape:
    kind: str
    radius: float | None = None
    width: float | None = None
    height: float | None = None


def loose_area(s: LooseShape) -> float:
    if s.kind == "circle":
        assert s.radius is not None
        return 3.14159 * s.radius * s.radius
    if s.kind == "rectangle":
        assert s.width is not None and s.height is not None
        return s.width * s.height
    raise ValueError(f"figura desconocida: {s.kind}")
```

El código funciona con las figuras bien formadas. El problema son las otras, las que la clase permite construir aunque no signifiquen nada:

```python
ok = LooseShape("circle", radius=1.0)
no_radius = LooseShape("circle")
typo = LooseShape("cirle", radius=1.0)
mixed = LooseShape("circle", radius=1.0, width=5.0)
```

`mypy --strict` y pyright aceptan las cuatro líneas. La segunda es un círculo sin radio, y `loose_area(no_radius)` se detiene con un `AssertionError`. La tercera tiene una errata en el nombre, y `loose_area(typo)` lanza `ValueError: figura desconocida: cirle`. La cuarta es un círculo con ancho, y nadie protesta nunca. El tipo `LooseShape` tiene muchos más habitantes que figuras hay, y cada función que recibe uno tiene que defenderse de los sobrantes con comprobaciones, con `assert` y con un `raise` final «por si acaso».

Hay un segundo problema, que aparece el día en que se añade una figura nueva. Nada indica qué funciones hay que revisar. La que se olvide seguirá pasando el verificador y fallará al ejecutarse.

En Lean, además, ninguna de esas defensas está disponible. Una función es pura y debe dar un resultado para todos sus argumentos: no puede lanzar una excepción cuando el dato no le gusta. La salida es otra: definir el tipo de manera que **sus habitantes sean exactamente los datos con sentido**. Si no se puede construir un círculo sin radio, ninguna función tiene que preguntarse qué hacer con él. Y si Lean conoce la lista completa de las formas que puede tener una figura, puede comprobar que cada función las trata todas.

Este capítulo presenta las dos herramientas con las que se definen tipos así, las estructuras y los tipos inductivos, y la construcción con la que se usan sus valores: `match`.

## 8.1 Estructuras

### Declarar y construir

Una *estructura* (structure) agrupa varios valores, cada uno con un nombre y un tipo. Este es un punto del plano:

```lean
structure Point where
  x : Float
  y : Float
deriving Repr
```

La orden `structure` declara un tipo nuevo, `Point`. Tras `where` va la lista de sus *campos* (fields), uno por línea, con su tipo. (Este `where` no tiene relación con el de las definiciones locales de la sección 7.4; es la misma palabra en otro papel.) La última línea, `deriving Repr`, pide a Lean que genere el código necesario para mostrar en pantalla valores de este tipo. La añadiremos a todos los tipos del capítulo, y la sección 8.6 explica qué hace.

Para construir un valor se da un valor a cada campo, entre llaves. Las llaves son una notación: debajo hay una función corriente que fabrica el punto, y la veremos dentro de dos apartados.

```lean
def origin : Point := { x := 0.0, y := 0.0 }
def corner : Point := { x := 3.0, y := 4.0 }

#check Point     -- Point : Type
#check corner    -- corner : Point
#eval corner     -- { x := 3.000000, y := 4.000000 }
```

`Point` es un tipo como `Nat` o `String`: su tipo es `Type`, se puede usar en una anotación, y sus valores se pasan a funciones y se devuelven. Lean exige todos los campos. Si falta alguno, como en `def incomplete : Point := { x := 1.0 }`, el mensaje empieza así:

```text
Pruebas.lean:6:26: error: Fields missing: `y`
```

No existe el punto a medio construir, ni un valor `null` que ocupe el sitio del campo que falta.

### Proyecciones

Para leer un campo se usa el punto:

```lean
#eval corner.x          -- 3.000000
#eval Point.y corner    -- 4.000000
#check (Point.x)        -- Point.x : Point → Float
```

Al declarar la estructura, Lean ha definido una función por cada campo: `Point.x` y `Point.y`, las dos de tipo `Point → Float`. Se llaman *proyecciones* (projections). Así que `corner.x` no es una sintaxis nueva: es la notación de punto de la sección 7.1. Como `corner` tiene tipo `Point`, `corner.x` significa `Point.x corner`.

### El constructor y la notación `⟨…⟩`

Lean ha definido también una función que fabrica puntos, el *constructor* de la estructura. Si no se le pone otro nombre, se llama `mk`:

```lean
#check (Point.mk)             -- Point.mk : Float → Float → Point
#eval Point.mk 1.0 2.0        -- { x := 1.000000, y := 2.000000 }

def unitPoint : Point := ⟨1.0, 1.0⟩

#eval (⟨1.0, 2.0⟩ : Point)    -- { x := 1.000000, y := 2.000000 }
```

`Point.mk` recibe los valores de los campos en el orden en que se declararon. La notación con llaves, `{ x := 1.0, y := 2.0 }`, es una manera más legible de llamarlo, en la que los campos van con su nombre y en cualquier orden.

La tercera manera es el *constructor anónimo* (anonymous constructor): los valores de los campos, en orden, entre los corchetes angulares `⟨` y `⟩`, que se escriben `\<` y `\>` en el editor. `⟨1.0, 1.0⟩` significa «aplica a estos argumentos el constructor del tipo que se espera aquí», y por eso solo sirve para tipos que tienen un único constructor, como las estructuras. En `unitPoint`, el tipo esperado lo da la anotación, y por tanto es `Point.mk 1.0 1.0`. Es la notación del par $\langle e_1, e_2 \rangle$ del capítulo 3, y no por casualidad: una estructura con dos campos es un tipo producto, y sus proyecciones son las $\pi_1$ y $\pi_2$ de entonces.

> **Advertencia (`⟨…⟩` necesita saber qué tipo se espera).** El constructor anónimo no nombra ningún tipo, así que Lean tiene que deducirlo del contexto. Si no hay contexto, como en `#eval ⟨1.0, 2.0⟩`, no puede:
>
> ```text
> Pruebas.lean:1:6: error: Invalid `⟨...⟩` notation: The expected type of this term could not be determined
> ```
>
> La solución es una anotación o una adscripción de tipo, como en `(⟨1.0, 2.0⟩ : Point)`. Lo mismo ocurre con las llaves: `#check { x := 1.0, y := 2.0 }` falla por el mismo motivo.

La orden `#print` resume todo lo que la declaración ha creado:

```lean
#print Point
-- structure Point : Type
-- number of parameters: 0
-- fields:
--   Point.x : Float
--   Point.y : Float
-- constructor:
--   Point.mk (x y : Float) : Point
```

### Funciones sobre estructuras

Una función que trabaja con puntos es una función corriente. Si su nombre empieza por `Point.`, se puede llamar con la notación de punto, como vimos en la sección 7.8:

```lean
def Point.add (p q : Point) : Point :=
  { x := p.x + q.x, y := p.y + q.y }

def Point.distance (p q : Point) : Float :=
  let dx := p.x - q.x
  let dy := p.y - q.y
  Float.sqrt (dx * dx + dy * dy)

#eval corner.add unitPoint       -- { x := 4.000000, y := 5.000000 }
#eval origin.distance corner     -- 5.000000
```

`corner.add unitPoint` es `Point.add corner unitPoint`. Parece una llamada a un método, pero `Point.add` no está «dentro» de `Point`: está definida aparte, después, y podría estar en otro archivo. Una estructura de Lean solo contiene datos.

### Copiar cambiando un campo

Los valores son inmutables, también los de una estructura. No hay manera de cambiar la `x` de `corner`. Lo que se hace es construir otro punto, y hay una notación para no tener que copiar a mano los campos que no cambian:

```lean
def shifted : Point := { corner with x := 0.0 }

#eval shifted    -- { x := 0.000000, y := 4.000000 }
#eval corner     -- { x := 3.000000, y := 4.000000 }
```

`{ corner with x := 0.0 }` es un punto nuevo, igual que `corner` salvo en los campos que se indican tras `with`. La segunda línea confirma que `corner` sigue como estaba. Con dos campos el ahorro es pequeño; con diez, es la diferencia entre un código legible y uno que no lo es.

```lean
def Point.moveRight (p : Point) (dx : Float) : Point :=
  { p with x := p.x + dx }

#eval corner.moveRight 2.0    -- { x := 5.000000, y := 4.000000 }
```

Una función que «modifica» una estructura es, en Lean, una función que recibe un valor y devuelve otro.

### Estructuras dentro de estructuras

El tipo de un campo puede ser cualquier tipo, incluida otra estructura:

```lean
structure Segment where
  source : Point
  target : Point
deriving Repr

def Segment.length (s : Segment) : Float :=
  s.source.distance s.target

def diagonal : Segment := { source := origin, target := corner }

#eval diagonal.target.y    -- 4.000000
#eval diagonal.length      -- 5.000000
#eval { diagonal with target.x := 0.0 }
-- { source := { x := 0.000000, y := 0.000000 }, target := { x := 0.000000, y := 4.000000 } }
```

Las proyecciones se encadenan, y `with` admite una ruta como `target.x` para cambiar un campo de un campo. En `Segment.length` hay dos cosas distintas con el mismo punto: `s.source` y `s.target` son proyecciones, y `.distance` es una llamada con la notación de punto de la sección 7.1. La expresión entera es `Point.distance s.source s.target`.

### Dos estructuras iguales son dos tipos distintos

Una velocidad en el plano tiene también dos componentes:

```lean
structure Velocity where
  x : Float
  y : Float
deriving Repr
```

`Velocity` tiene los mismos campos que `Point`, con los mismos nombres y tipos. Aun así es otro tipo, y Lean no deja usar un punto donde se espera una velocidad. Para `def wind : Velocity := corner`:

```text
Pruebas.lean:13:23: error: Type mismatch
  corner
has type
  Point
but is expected to have type
  Velocity
```

En Lean un tipo se identifica por su declaración, no por su contenido. Es justo lo que se busca al declararlos por separado: que el verificador impida confundir una posición con una velocidad.

### Comparación con Python y TypeScript

Lo más parecido en Python es una clase de datos (data class) *congelada*:

```python
@dataclass(frozen=True)
class Point:
    x: float
    y: float


corner = Point(x=3.0, y=4.0)
shifted = replace(corner, x=0.0)

print(corner.x)  # 3.0
print(shifted)  # Point(x=0.0, y=4.0)
print(corner)  # Point(x=3.0, y=4.0)
print(corner == Point(3.0, 4.0))  # True
```

`replace`, del módulo `dataclasses`, hace el papel de `{ corner with x := 0.0 }`. Con `frozen=True`, una asignación como `corner.x = 0.0` es un error para mypy (`Property "x" defined in "Point" is read-only`) y una excepción al ejecutar. Sin `frozen=True`, la clase es mutable, que es el comportamiento por omisión.

En TypeScript se usa una interfaz, o un tipo objeto, con campos de solo lectura:

```typescript
interface Point {
  readonly x: number;
  readonly y: number;
}

const corner: Point = { x: 3, y: 4 };
const shifted: Point = { ...corner, x: 0 };

console.log(corner.x); // 3
console.log(shifted); // { x: 0, y: 4 }
console.log(corner); // { x: 3, y: 4 }
```

La copia con cambios se escribe con el operador de propagación, `{ ...corner, x: 0 }`.

Las diferencias con Lean son tres:

- **La inmutabilidad no es opcional.** En Python hay que pedirla con `frozen=True` y en TypeScript, campo a campo con `readonly`. Además, `readonly` solo lo comprueba el verificador. En Lean no hay nada que pedir, porque no existe la asignación.
- **No hay métodos.** Una clase de Python reúne datos y funciones. En Lean la estructura son los datos; las funciones se definen fuera, y el espacio de nombres hace que se puedan llamar con punto.
- **TypeScript compara los tipos por su forma.** Si declaras allí una interfaz `Velocity` con los mismos campos que `Point`, las dos son intercambiables:

```typescript
interface Velocity {
  readonly x: number;
  readonly y: number;
}

const wind: Velocity = corner;
```

`tsc --strict` acepta esa asignación, que Lean rechazaba unos párrafos más arriba. Python se comporta en esto como Lean: dos clases de datos con los mismos campos son tipos distintos.

## 8.2 Enumeraciones

### Un tipo con unos cuantos valores

Una estructura dice «un punto es una `x` *y* una `y`». Muchos datos tienen otra forma: «una dirección es el norte, *o* el este, *o* el sur, *o* el oeste». Para ellos está la orden `inductive`:

```lean
inductive Direction where
  | north
  | east
  | south
  | west
deriving Repr
```

Esto declara un tipo, `Direction`, y cuatro valores suyos. Cada línea que empieza por una barra declara un *constructor* (constructor): una manera de fabricar un valor del tipo. Aquí los constructores no reciben ningún dato, así que cada uno *es* un valor. Un tipo como este, definido por la lista de sus valores, es una *enumeración* (enumeration).

> **Definición (Tipo inductivo, constructor).** Un *tipo inductivo* (inductive type) es un tipo que se define enumerando sus *constructores*: las únicas maneras de construir sus valores. Todo valor del tipo se ha construido con exactamente uno de ellos.

La segunda frase de la definición es la que importa: `Direction` tiene cuatro habitantes y ninguno más. No hay un quinto valor «desconocido», ni `null`, ni manera de añadir otro desde fuera de la declaración. El porqué del nombre «inductivo» se verá en la sección 8.5.

Los constructores viven en el espacio de nombres del tipo:

```lean
#check Direction.north    -- Direction.north : Direction
#eval Direction.west      -- Direction.west
```

Su nombre completo es `Direction.north`. El nombre corto no existe por sí solo, y `#eval north` da el error `Unknown identifier` que ya conoces del capítulo 6. Para no repetir el prefijo hay dos recursos. Uno es `open Direction`, de la sección 7.8. El otro es nuevo y se usa mucho más:

```lean
def heading : Direction := .south

#eval heading    -- Direction.south
```

Un nombre que empieza por un punto, como `.south`, se completa con el tipo que Lean espera en ese lugar. La anotación dice que `heading` es un `Direction`, de modo que `.south` es `Direction.south`. Como con `⟨…⟩`, hace falta que el contexto determine el tipo. Ese contexto no es siempre una anotación: también sirven el tipo del parámetro al que se pasa el valor y el tipo de resultado de la definición en la que aparece, y más adelante veremos otros.

### Usar una enumeración: `match`

Construir direcciones no sirve de mucho si no se puede hacer nada con ellas. La manera de *usar* un valor de un tipo inductivo es averiguar con qué constructor se hizo, y responder según el caso:

```lean
def Direction.turnRight (d : Direction) : Direction :=
  match d with
  | .north => .east
  | .east => .south
  | .south => .west
  | .west => .north

#eval Direction.north.turnRight      -- Direction.east
#eval heading.turnRight.turnRight    -- Direction.north
```

`match d with` examina el valor `d`. Debajo hay una *alternativa* por línea: una barra, un *patrón* (pattern), la flecha `=>` y una expresión. Lean compara `d` con los patrones, de arriba abajo, y el valor del `match` es el de la expresión que acompaña al primero que coincide. Esto es la *coincidencia de patrones* (pattern matching). Aquí cada patrón es un constructor, y `.north` vale por `Direction.north` porque Lean sabe que `d` es un `Direction`. A la derecha de la flecha, `.east` vale por `Direction.east` por otro motivo: el tipo de resultado declarado es `Direction`. La primera alternativa, escrita entera, sería `| Direction.north => Direction.east`.

`match` es una expresión, como el `if`: tiene un tipo y un valor, y todas las alternativas deben dar un resultado del mismo tipo. El resultado no tiene por qué ser del tipo que se examina:

```lean
def Direction.degrees (d : Direction) : Nat :=
  match d with
  | .north => 0
  | .east => 90
  | .south => 180
  | .west => 270

#eval heading.degrees    -- 180
```

### `Bool` es una enumeración

Ya conocías un tipo inductivo sin saberlo:

```lean
#print Bool
-- inductive Bool : Type
-- number of parameters: 0
-- constructors:
-- Bool.false : Bool
-- Bool.true : Bool
```

`Bool` no es un tipo especial del lenguaje. Está declarado en la biblioteca, con `inductive`, como una enumeración de dos constructores, y `true` y `false` son los nombres cortos de `Bool.true` y `Bool.false`. Son una excepción a lo dicho sobre los nombres cortos: la biblioteca los deja al alcance sin prefijo y sin punto, cosa que no ocurre con los constructores de `Direction`. Se puede examinar con `match`:

```lean
def negate (b : Bool) : Bool :=
  match b with
  | true => false
  | false => true

#eval negate true    -- false
```

Sobre un `Bool`, `if b then x else y` y `match b with | true => x | false => y` dan el mismo resultado.

### Comparación con Python y TypeScript

Python tiene la clase `Enum`, y su sentencia `match` admite los miembros de la enumeración como patrones:

```python
class Direction(Enum):
    NORTH = auto()
    EAST = auto()
    SOUTH = auto()
    WEST = auto()


def turn_right(d: Direction) -> Direction:
    match d:
        case Direction.NORTH:
            return Direction.EAST
        case Direction.EAST:
            return Direction.SOUTH
        case Direction.SOUTH:
            return Direction.WEST
        case Direction.WEST:
            return Direction.NORTH
```

En TypeScript, lo habitual es una unión de tipos literales y un `switch`:

```typescript
type Direction = "north" | "east" | "south" | "west";

function turnRight(d: Direction): Direction {
  switch (d) {
    case "north":
      return "east";
    case "east":
      return "south";
    case "south":
      return "west";
    case "west":
      return "north";
  }
}
```

Los tres programas se parecen mucho. Hay una diferencia de fondo: en Python y en TypeScript los valores de la enumeración son, o llevan dentro, otra cosa, números o cadenas, y esa representación se puede ver. En TypeScript, `"north"` es una cadena, con su `length` y sus métodos. En Lean, `Direction.north` no es un número ni un texto. Lo que se hace con él es compararlo con los constructores en un `match`.

## 8.3 Tipos suma con datos

### Constructores con argumentos

Volvamos a las figuras de la motivación. Una figura es un círculo, o un rectángulo, o un triángulo; hasta aquí, una enumeración. Pero cada variante lleva sus propios datos: el círculo, un radio; el rectángulo, un ancho y un alto; el triángulo, las longitudes de sus tres lados. En Lean los constructores pueden tener argumentos:

```lean
inductive Shape where
  | circle (radius : Float)
  | rectangle (width height : Float)
  | triangle (a b c : Float)
deriving Repr
```

Los argumentos de un constructor se declaran como los parámetros de una función. Y los constructores con argumentos *son* funciones, que fabrican figuras a partir de sus datos:

```lean
def disc : Shape := Shape.circle 1.0
def door : Shape := .rectangle 0.8 2.0
def sail : Shape := .triangle 3.0 4.0 5.0

#eval door                  -- Shape.rectangle 0.800000 2.000000
#check (Shape.circle)       -- Shape.circle : Float → Shape
#check (Shape.rectangle)    -- Shape.rectangle : Float → Float → Shape
```

Un constructor es una función peculiar: no calcula nada. `Shape.rectangle 0.8 2.0` no se evalúa a otra cosa; ese *es* el valor, como muestra `#eval`. Un valor de un tipo inductivo es un constructor aplicado a valores, y guarda dos informaciones: qué constructor se usó y con qué argumentos.

> **Definición (Tipo suma).** Un *tipo suma* (sum type) es un tipo inductivo con varios constructores, cada uno de los cuales puede llevar datos distintos. Un valor suyo es *una* de las variantes, y recuerda cuál.

Compara con la clase `LooseShape` de la motivación. Para construir un círculo hay que llamar a `Shape.circle`, que exige un radio y no admite nada más. El círculo sin radio, la figura con el nombre mal escrito y el círculo con ancho no se pueden escribir. Los habitantes de `Shape` son exactamente las figuras.

El nombre «tipo suma» viene del capítulo 3. Allí el tipo $A + B$ tenía dos maneras de construir un valor, las inyecciones $\mathsf{in}_1$ y $\mathsf{in}_2$, y una manera de usarlo, $\mathsf{case}$. `Shape` es una suma de tres sumandos, sus constructores son las inyecciones, y lo que falta por ver es su $\mathsf{case}$.

### Los patrones dan nombre a los datos

Para calcular el área hay que saber qué figura es y, además, recuperar sus datos. El patrón hace las dos cosas a la vez:

```lean
def Shape.area (s : Shape) : Float :=
  match s with
  | .circle r => 3.14159 * r * r
  | .rectangle w h => w * h
  | .triangle a b c =>
    let p := (a + b + c) / 2
    Float.sqrt (p * (p - a) * (p - b) * (p - c))

#eval disc.area    -- 3.141590
#eval door.area    -- 1.600000
#eval sail.area    -- 6.000000
```

El patrón `.rectangle w h` coincide con cualquier valor construido con `Shape.rectangle`, y da los nombres `w` y `h` a los dos argumentos con los que se construyó. Esos nombres son variables nuevas, que solo existen en la expresión que sigue a la flecha, y los elige quien escribe el patrón: no tienen que coincidir con los de la declaración. (La tercera alternativa calcula el área de un triángulo a partir de sus lados con la fórmula de Herón.)

La evaluación sigue el razonamiento ecuacional de la sección 7.6, con una regla más: un `match` sobre un valor ya construido se sustituye por la alternativa que coincide, con las variables del patrón reemplazadas por los datos.

```text
  door.area
= Shape.area (Shape.rectangle 0.8 2.0)       definición de door
= match Shape.rectangle 0.8 2.0 with …       definición de Shape.area
= 0.8 * 2.0                                  segunda alternativa, con w = 0.8 y h = 2.0
= 1.6                                        aritmética
```

Es la regla de reducción de $\mathsf{case}$ del capítulo 3: un $\mathsf{case}$ aplicado a una inyección se reduce a la rama correspondiente, sustituyendo la variable por el contenido.

Cuando un dato no hace falta, se escribe un guion bajo en su lugar, y no recibe nombre:

```lean
def Shape.name (s : Shape) : String :=
  match s with
  | .circle _ => "círculo"
  | .rectangle _ _ => "rectángulo"
  | .triangle _ _ _ => "triángulo"

#eval sail.name    -- "triángulo"
```

> **Advertencia (los datos de un tipo suma no se leen con punto).** Los nombres `radius`, `width` y `height` de la declaración no son campos. `door.width` es un error:
>
> ```text
> Pruebas.lean:8:11: error(lean.invalidField): Invalid field `width`: The environment does not contain `Shape.width`, so it is not possible to project the field `width` from an expression
>   door
> of type `Shape`
> ```
>
> Tiene sentido: una proyección `Shape.width` debería dar un resultado para *toda* figura, y un círculo no tiene ancho. La única manera de llegar a los datos de una variante es un `match`, que obliga a decir qué se hace en las demás.

### Comparación con Python y TypeScript

En el capítulo 3 construimos un tipo suma de dos variantes en los dos lenguajes: las clases `Left` y `Right` en Python, y el tipo `Either`, con un campo `tag`, en TypeScript. La misma técnica sirve para `Shape`. En Python, una clase de datos por variante y una unión:

```python
@dataclass(frozen=True)
class Circle:
    radius: float


@dataclass(frozen=True)
class Rectangle:
    width: float
    height: float


@dataclass(frozen=True)
class Triangle:
    a: float
    b: float
    c: float


type Shape = Circle | Rectangle | Triangle


def area(s: Shape) -> float:
    match s:
        case Circle(radius=r):
            return 3.14159 * r * r
        case Rectangle(width=w, height=h):
            return w * h
        case Triangle(a=a, b=b, c=c):
            p = (a + b + c) / 2
            return math.sqrt(p * (p - a) * (p - b) * (p - c))
```

En TypeScript, la unión discriminada del capítulo 4: una unión de tipos objeto que comparten un campo, aquí `tag`, cuyo valor literal distingue las variantes.

```typescript
type Shape =
  | { tag: "circle"; radius: number }
  | { tag: "rectangle"; width: number; height: number }
  | { tag: "triangle"; a: number; b: number; c: number };

function area(s: Shape): number {
  switch (s.tag) {
    case "circle":
      return 3.14159 * s.radius * s.radius;
    case "rectangle":
      return s.width * s.height;
    case "triangle": {
      const p = (s.a + s.b + s.c) / 2;
      return Math.sqrt(p * (p - s.a) * (p - s.b) * (p - s.c));
    }
  }
}
```

En los dos lenguajes el tipo suma se *monta* con piezas que sirven para otras cosas: clases y uniones en uno, objetos, literales y uniones en el otro. La etiqueta que distingue las variantes es la clase del objeto en Python y un campo escrito a mano en TypeScript. En Lean el tipo suma es una construcción del lenguaje, y la etiqueta es el constructor.

Hay otra diferencia en la manera de llegar a los datos. TypeScript no les da nombre en un patrón: dentro de `case "circle"`, el verificador sabe que `s` es la primera variante y permite escribir `s.radius`. Fuera de un `case`, `s.radius` es un error, igual que `door.width` en Lean.

## 8.4 `match` a fondo

### Todos los casos, siempre

¿Qué pasa si se olvida un caso? Esta definición solo trata dos de las cuatro direcciones:

```lean
def Direction.isVertical (d : Direction) : Bool :=
  match d with
  | .north => true
  | .east => false
```

Lean la rechaza:

```text
Pruebas.lean:9:2: error: Missing cases:
south
west
```

> **Nuevo concepto (Exhaustividad).** Un `match` debe ser *exhaustivo* (exhaustive): sus patrones tienen que cubrir todos los valores posibles del tipo examinado. Lean lo comprueba al compilar y, si falta algún caso, no acepta la definición y dice cuáles faltan.

Es un error, no un aviso, y no hay modo de pasarlo por alto. Tiene que ser así: una función de Lean debe devolver un resultado para todos sus argumentos, y `Direction.isVertical .south` no tendría ninguno. El capítulo 9 vuelve sobre esta exigencia y sobre lo que se rompería sin ella.

La exhaustividad convierte al compilador en un asistente cuando el programa cambia. Si mañana se añade a `Shape` un cuarto constructor, Lean señalará con `Missing cases` cada función que no lo trate: `Shape.area`, `Shape.name` y las demás. La lista de errores es la lista de tareas pendientes. Lo comprobarás en el ejercicio 8.4.

Python y TypeScript llegan a algo parecido por otro camino. Si en las funciones `area` de la sección anterior se quita una variante, mypy responde `Missing return statement` y tsc, `Function lacks ending return statement and return type does not include 'undefined'`. Ninguno de los dos mensajes habla de casos: los verificadores han visto que la función puede acabar sin devolver nada, y eso choca con el tipo de retorno anunciado. Por eso la comprobación depende de cómo esté escrita la función, y el capítulo 4 enseñó a dejarla a la vista con una rama final, `assert_never` en Python y `absurd` en TypeScript. Además, es una comprobación de la herramienta, no del lenguaje: el programa incompleto se ejecuta igualmente.

> **Advertencia (mensajes de casos que faltan con `Float` o `String`).** Cuando el constructor que falta lleva un dato de tipo `Float` o `String`, Lean 4.36.0 escribe el caso mostrando la representación interna de esos tipos. Si a `Shape.name` le quitas la alternativa del rectángulo, la lista de casos que faltan no dice `(Shape.rectangle _ _)`, sino una línea muy larga que empieza por `(rectangle (Float.ofModel (Float.Model.mk …`. No te asustes: basta con leer la primera palabra, que es el nombre del constructor olvidado.

### El comodín

A veces varias alternativas dan el mismo resultado. Un patrón puede ser un guion bajo solo, el *comodín* (wildcard), que coincide con cualquier valor:

```lean
def Shape.isRound (s : Shape) : Bool :=
  match s with
  | .circle _ => true
  | _ => false

#eval disc.isRound    -- true
#eval door.isRound    -- false
```

Como los patrones se prueban de arriba abajo, el comodín del final recoge «todo lo demás». También se pueden reunir varios patrones en una alternativa, separados por barras:

```lean
def Direction.isVertical (d : Direction) : Bool :=
  match d with
  | .north | .south => true
  | .east | .west => false

#eval heading.isVertical    -- true
```

Las dos formas no son equivalentes cuando el programa crece. Si se añade un constructor a `Direction`, la segunda definición deja de compilar y avisa de que hay que decidir algo. Si se añade uno a `Shape`, `Shape.isRound` sigue compilando y responde `false` para la figura nueva, sea o no redonda. El comodín renuncia a la ayuda de la exhaustividad. Úsalo cuando «todo lo demás» sea de verdad lo que quieres decir, también para los casos que aún no existen.

El orden de las alternativas importa, y Lean vigila también el error contrario al del caso olvidado, el caso inalcanzable. Para esta definición:

```lean
def Direction.isNorth (d : Direction) : Bool :=
  match d with
  | _ => false
  | .north => true
```

la respuesta es:

```text
Pruebas.lean:11:4: error(lean.redundantMatchAlt): Redundant alternative: Any expression matching
  north
will match one of the preceding alternatives
```

La segunda alternativa es *redundante*: el comodín de la primera ya coincide con todo, y nunca se llegaría a ella.

> **Advertencia (un constructor sin punto puede ser una variable).** Un patrón que es un nombre suelto, si ese nombre no es el de un constructor que esté al alcance en ese punto (como lo están `true` y `false`), coincide con cualquier valor y le da ese nombre: se comporta como el comodín. Si olvidas el punto delante de un constructor, eso es lo que sueles escribir:
>
> ```lean
> def pointsNorth (d : Direction) : Bool :=
>   match d with
>   | north => true
>   | _ => false
> ```
>
> Aquí `north` no es `Direction.north`, que fuera del espacio de nombres `Direction` no se puede escribir abreviado. Es una variable nueva, que coincide con todo, y la función respondería `true` a cualquier dirección. Lean lo detecta por partida doble: la segunda alternativa es redundante, y la primera recibe un aviso específico. (En el mensaje, `x✝` es el nombre que Lean da a un valor al que el programa no ha puesto ninguno.)
>
> ```text
> Pruebas.lean:11:4: error(lean.redundantMatchAlt): Redundant alternative: Any expression matching
>   x✝
> will match one of the preceding alternatives
> Pruebas.lean:10:4: warning: Local variable 'north' resembles constructor 'Direction.north' - write '.north' (with a dot) or 'Direction.north' to use the constructor.
> ```
>
> Escribe siempre los constructores con su punto, `.north`, o con el nombre completo. La excepción son las definiciones cuyo nombre empieza por el del tipo, como `Direction.turnRight`: dentro de ellas el espacio de nombres `Direction` está abierto y `north` a secas es el constructor. Por eso los mensajes de error de esta sección los nombran sin prefijo. Este libro pone el punto en todos los casos, para no depender de esa regla.

### Varios valores a la vez

`match` puede examinar varios valores, separados por comas. Cada alternativa lleva entonces un patrón por valor:

```lean
def Shape.sameKind (s t : Shape) : Bool :=
  match s, t with
  | .circle _, .circle _ => true
  | .rectangle _ _, .rectangle _ _ => true
  | .triangle _ _ _, .triangle _ _ _ => true
  | _, _ => false

#eval disc.sameKind (.circle 7.0)    -- true
#eval disc.sameKind door             -- false
```

Hay nueve combinaciones de dos figuras. Tres alternativas tratan las que interesan y la última recoge las otras seis.

### Literales

Los números, los caracteres y las cadenas también pueden ser patrones:

```lean
def countWord (n : Nat) : String :=
  match n with
  | 0 => "ninguno"
  | 1 => "uno"
  | 2 => "dos"
  | _ => "muchos"

#eval countWord 2     -- "dos"
#eval countWord 40    -- "muchos"
```

Aquí el comodín es obligatorio. `Nat` tiene infinitos valores, y ninguna lista de literales los cubre todos. Si lo quitas, Lean responde `Missing cases`, y el caso que dice echar en falta es `(Nat.succ (Nat.succ (Nat.succ _)))`. La forma de ese mensaje se entenderá en la sección 8.5.

### Patrones dentro de patrones

Un patrón es un constructor aplicado a patrones. Hasta ahora los patrones de dentro eran variables o comodines, pero pueden ser cualquier patrón. Como una estructura tiene un constructor, también se puede examinar con `match`:

```lean
def Segment.horizontalSpan (s : Segment) : Float :=
  match s with
  | Segment.mk (Point.mk x1 _) (Point.mk x2 _) => if x1 < x2 then x2 - x1 else x1 - x2

#eval diagonal.horizontalSpan    -- 3.000000
```

El patrón dice: un segmento hecho de dos puntos, cada uno hecho de dos números, de los que interesan el primero de cada uno. Como cada uno de los dos tipos tiene un solo constructor, el constructor anónimo `⟨…⟩` sirve también de patrón, y el mismo se abrevia `⟨⟨x1, _⟩, ⟨x2, _⟩⟩`. Hay una sola alternativa y el `match` es exhaustivo, porque `Segment` y `Point` tienen un único constructor. El mismo resultado se obtiene con proyecciones, `s.source.x` y `s.target.x`. Con las estructuras suele ser cuestión de gusto. Con los tipos suma, los patrones anidados ahorran escribir un `match` dentro de otro, como verás en el ejercicio 8.6.

> **Nuevo concepto (Patrón).** Un *patrón* describe la forma de un valor. Puede ser: una variable, que coincide con todo y le da nombre; el comodín `_`, que coincide con todo sin dar nombre; un literal; o un constructor aplicado a tantos patrones como argumentos tenga. Las variables de un patrón son nombres nuevos, visibles solo en su alternativa.

### Ejemplo trabajado: figuras con etiqueta y posición

> **Ejemplo.** El programa de dibujo de la motivación necesita figuras colocadas en el plano y con un nombre. Queremos poder describirlas en una línea de texto, ampliarlas y moverlas.

Primero los tipos, que es donde se toman las decisiones. Toda figura colocada tiene una etiqueta, una posición *y* una forma: tres datos que están siempre, luego una estructura. La forma es un círculo *o* un rectángulo *o* un triángulo: un tipo suma, que ya tenemos. La posición es un `Point`.

```lean
structure Figure where
  label : String
  position : Point
  shape : Shape
deriving Repr
```

Después las operaciones sobre la forma. Cada una es un `match` con una alternativa por constructor. Añadimos el perímetro y el cambio de escala:

```lean
def Shape.perimeter (s : Shape) : Float :=
  match s with
  | .circle r => 2 * 3.14159 * r
  | .rectangle w h => 2 * (w + h)
  | .triangle a b c => a + b + c

def Shape.scale (s : Shape) (k : Float) : Shape :=
  match s with
  | .circle r => .circle (k * r)
  | .rectangle w h => .rectangle (k * w) (k * h)
  | .triangle a b c => .triangle (k * a) (k * b) (k * c)
```

`Shape.scale` devuelve una figura, así que a la derecha de cada flecha hay un constructor. En `.circle r => .circle (k * r)`, el primer `.circle` es un patrón, que desmonta el valor, y el segundo es una llamada, que monta otro. Lean distingue los dos usos por el lado de la flecha en que están.

Por último las operaciones sobre la figura colocada. No necesitan `match`: `Figure` es una estructura, y basta con leer campos y copiar con cambios.

```lean
def Figure.describe (f : Figure) : String :=
  s!"{f.label}: {f.shape.name} en ({f.position.x}, {f.position.y}), área {f.shape.area}"

def Figure.enlarge (f : Figure) (k : Float) : Figure :=
  { f with shape := f.shape.scale k }

def Figure.moveTo (f : Figure) (p : Point) : Figure :=
  { f with position := p }
```

Y la comprobación:

```lean
def mainSail : Figure := { label := "vela mayor", position := origin, shape := sail }

#eval mainSail.describe
-- "vela mayor: triángulo en (0.000000, 0.000000), área 6.000000"
#eval (mainSail.enlarge 2.0).shape
-- Shape.triangle 6.000000 8.000000 10.000000
#eval ((mainSail.enlarge 2.0).moveTo corner).describe
-- "vela mayor: triángulo en (3.000000, 4.000000), área 24.000000"
#eval mainSail.shape.perimeter    -- 12.000000
```

Fíjate en lo que no hay: ninguna comprobación de que los datos tengan sentido, ningún `assert`, ningún caso «no debería ocurrir». El método de trabajo es el que seguiremos en el resto de la Parte II: se eligen los tipos de modo que solo existan los datos válidos, usando una estructura donde el enunciado dice «y» y un tipo suma donde dice «o», y las funciones salen casi dictadas por la forma de los tipos.

## 8.5 Tipos recursivos

### Una lista propia

El argumento de un constructor puede ser de cualquier tipo. También del tipo que se está definiendo:

```lean
inductive MyList where
  | nil
  | cons (head : Nat) (tail : MyList)
deriving Repr
```

`MyList` es el tipo de las listas de números naturales. La declaración dice que una lista es una de dos cosas: la lista vacía, `nil`, o un número seguido de otra lista, `cons head tail`. El primer elemento es la *cabeza* (head) y la lista con los demás, la *cola* (tail). Es la lista enlazada de cualquier curso de estructuras de datos, sin punteros a la vista.

Un tipo que aparece en los argumentos de sus propios constructores es un *tipo recursivo* (recursive type). Sus valores se construyen de dentro afuera, empezando por un constructor que no necesite una lista previa:

```lean
def emptyList : MyList := .nil
def oneTwoThree : MyList := .cons 1 (.cons 2 (.cons 3 .nil))

#eval oneTwoThree
-- MyList.cons 1 (MyList.cons 2 (MyList.cons 3 (MyList.nil)))
```

`oneTwoThree` es la lista 1, 2, 3: el 1 seguido de la lista 2, 3, que es el 2 seguido de la lista 3, que es el 3 seguido de la lista vacía. La definición de `MyList` cabe en tres líneas y describe infinitos valores, de todas las longitudes. Cada uno de ellos es finito, porque se ha construido en un número finito de pasos a partir de `nil`. De ahí viene la palabra «inductivo»: los valores del tipo son los que se obtienen empezando por los casos base y aplicando los constructores una y otra vez, como en una definición por inducción de las matemáticas.

`match` funciona como con cualquier otro tipo inductivo:

```lean
def MyList.isEmpty (l : MyList) : Bool :=
  match l with
  | .nil => true
  | .cons _ _ => false

def MyList.headOr (l : MyList) (fallback : Nat) : Nat :=
  match l with
  | .nil => fallback
  | .cons head _ => head

#eval emptyList.isEmpty       -- true
#eval oneTwoThree.headOr 0    -- 1
#eval emptyList.headOr 0      -- 0
```

Mira el tipo de `MyList.headOr`. Una función «primer elemento» de tipo `MyList → Nat` tendría que devolver un número también para la lista vacía, que no tiene primer elemento. Python lanzaría una excepción y TypeScript devolvería `undefined`. En Lean hay que decidir, y aquí la decisión es que quien llama aporte el valor de reserva. El capítulo 10 presenta una solución mejor, un tipo para los resultados que pueden faltar.

### Un árbol propio

El segundo tipo recursivo clásico tiene dos apariciones de sí mismo en un constructor:

```lean
inductive Tree where
  | leaf
  | node (left : Tree) (value : Nat) (right : Tree)
deriving Repr
```

Un árbol binario de naturales es una hoja (leaf), que no contiene nada, o un nodo (node), con un subárbol izquierdo, un valor y un subárbol derecho.

```lean
def smallTree : Tree :=
  .node (.node .leaf 1 .leaf) 2 (.node .leaf 3 .leaf)

def Tree.rootOr (t : Tree) (fallback : Nat) : Nat :=
  match t with
  | .leaf => fallback
  | .node _ value _ => value

#eval smallTree.rootOr 0    -- 2
#eval Tree.leaf.rootOr 0    -- 0

def Tree.leftChild (t : Tree) : Tree :=
  match t with
  | .leaf => .leaf
  | .node left _ _ => left

#eval smallTree.leftChild
-- Tree.node (Tree.leaf) 1 (Tree.leaf)
```

`smallTree` tiene un 2 en la raíz, un 1 a la izquierda y un 3 a la derecha.

`MyList` y `Tree` contienen naturales y nada más. Para una lista de cadenas habría que declarar otro tipo, casi idéntico. El capítulo 10 enseña a definir de una vez la lista de elementos de un tipo cualquiera, y presenta la que trae la biblioteca.

### Un adelanto: funciones recursivas

Las funciones de arriba solo miran la capa exterior del valor. Para recorrerlo entero, por ejemplo para contar los elementos de una lista, hace falta que la función se llame a sí misma:

```lean
def MyList.length (l : MyList) : Nat :=
  match l with
  | .nil => 0
  | .cons _ tail => 1 + tail.length

#eval oneTwoThree.length    -- 3
```

La lista vacía tiene longitud 0, y una lista con cabeza y cola tiene uno más que su cola. La forma de la función copia la forma del tipo: una alternativa por constructor y una llamada recursiva por cada aparición del tipo dentro de sí mismo. El capítulo 9 está dedicado a estas funciones. Explica por qué Lean acepta esta, que se llama a sí misma sobre un trozo de su argumento, y qué ocurre con las que no son así.

### `Nat` también es un tipo inductivo

El tipo recursivo más sencillo lo llevas usando dos capítulos:

```lean
#print Nat
-- inductive Nat : Type
-- number of parameters: 0
-- constructors:
-- Nat.zero : Nat
-- Nat.succ : Nat → Nat

#eval Nat.succ (Nat.succ Nat.zero)    -- 2
```

Un natural es el cero o el siguiente (successor) de otro natural. El literal `2` denota el mismo valor que `Nat.succ (Nat.succ Nat.zero)`. Esto explica el mensaje de la sección anterior: tras los patrones `0`, `1` y `2`, los naturales que faltan son los de la forma «el siguiente del siguiente del siguiente de alguien», o sea, `Nat.succ (Nat.succ (Nat.succ _))`.

Que `Nat` esté definido así no significa que Lean calcule contando palitos. Al ejecutar, los naturales se guardan como números binarios, y por eso `2 ^ 100` es instantáneo. La definición inductiva dice qué *son* los naturales; es la que usa `match`, y la que usaremos en la Parte V para demostrar propiedades por inducción.

### Comparación con Python y TypeScript

Los dos lenguajes admiten tipos que se mencionan a sí mismos. El árbol, con la técnica de la sección 8.3:

```python
@dataclass(frozen=True)
class Leaf:
    pass


@dataclass(frozen=True)
class Node:
    left: "Tree"
    value: int
    right: "Tree"


type Tree = Leaf | Node
```

```typescript
type Tree =
  | { tag: "leaf" }
  | { tag: "node"; left: Tree; value: number; right: Tree };
```

La diferencia está en qué tipos recursivos se admiten. El capítulo 3 advertía de que Python y TypeScript aceptan tipos definidos en función de sí mismos que permiten escribir la autoaplicación y, con ella, un programa que no termina. Lean es más estricto.

> **Para profundizar.** Lean rechaza los tipos recursivos en los que el tipo que se define aparece como *argumento* de una función dentro de un constructor:
>
> ```lean
> inductive Bad where
>   | mk (f : Bad → Nat)
> ```
>
> ```text
> Pruebas.lean:1:0: error: (kernel) arg #1 of 'Bad.mk' has a non positive occurrence of the datatypes being declared
> ```
>
> Con tipos de esta clase se puede reconstruir la autoaplicación del capítulo 3 sin ninguna función recursiva, y con ella, cálculos que no terminan. En `MyList` y `Tree` el tipo aparece solo como dato guardado, y eso es inofensivo. La palabra `kernel` del mensaje nombra al núcleo de Lean, el componente que tiene la última palabra sobre qué definiciones son válidas. Lo presentaremos en el capítulo 15.

## 8.6 `deriving`

### Lo que un tipo nuevo no sabe hacer

Un tipo recién declarado no trae consigo ninguna operación, aparte de sus constructores y, si es una estructura, de sus proyecciones. Dos tipos sin `deriving` lo muestran:

```lean
structure Celsius where
  degrees : Float

structure Reading where
  place : String
  temperature : Celsius

def soria : Reading := { place := "Soria", temperature := { degrees := -3.5 } }

#eval soria.temperature    -- { degrees := -3.500000 }
```

La última línea funciona, quizá contra lo esperado. En la versión 4.36.0, cuando `#eval` no sabe mostrar un valor, intenta generar él mismo el código que haría falta. Lo consigue con `Celsius`, pero no llega más lejos. `#eval soria` falla:

```text
Pruebas.lean:10:0: error: could not synthesize a `Repr` or `ToString` instance for type
  Reading
```

Es el mensaje del capítulo 7, el de cuando se intentaba mostrar una función. Para mostrar un `Reading` hay que saber mostrar un `Celsius`, y esa capacidad no está registrada en ninguna parte: `#eval` la improvisó para su uso y no la guardó.

Tampoco se pueden comparar dos valores. `#eval soria.temperature == soria.temperature` responde:

```text
Pruebas.lean:10:6: error(lean.synthInstanceFailed): failed to synthesize instance of type class
  BEq Celsius

Hint: Adding the command `deriving instance BEq for Celsius` may allow Lean to derive the missing instance.
```

Lean no supone que dos temperaturas sean iguales cuando lo son sus campos. Puede que sí; puede que para tu tipo la igualdad deba ser otra cosa. Hay que decirlo.

### Pedir el código a Lean

`Repr` y `BEq` son los nombres de dos capacidades que un tipo puede tener o no: `Repr`, la de convertir sus valores en el texto que muestra `#eval`; `BEq`, la de compararlos con `==` y `!=`. En los dos casos hay detrás una función que alguien tiene que escribir. Para `Celsius` serían una función que produce el texto `{ degrees := … }` y otra que compara los grados.

> **Nuevo concepto (`deriving`, versión mínima).** La cláusula `deriving`, al final de una declaración `structure` o `inductive`, pide a Lean que genere por su cuenta el código de las capacidades que se nombran, separadas por comas. El código generado sigue la forma del tipo.

El mensaje de error sugería la otra forma de pedirlo, una orden aparte que sirve para tipos ya declarados. Por ahora, lee `deriving instance` como una sola palabra; qué es una `instance` se explica en el capítulo 11:

```lean
deriving instance Repr, BEq for Celsius

#eval soria.temperature == soria.temperature    -- true
#eval soria
-- { place := "Soria", temperature := { degrees := -3.500000 } }
```

Ahora `Celsius` sabe mostrarse, y con eso `#eval` ya puede arreglárselas con `Reading`. Lo normal es no llegar a este punto y escribir la cláusula en la declaración:

```lean
inductive Suit where
  | clubs
  | diamonds
  | hearts
  | spades
deriving Repr, BEq

structure Card where
  rank : Nat
  suit : Suit
deriving Repr, BEq

def aceOfSpades : Card := { rank := 1, suit := .spades }

#eval aceOfSpades == { rank := 1, suit := .spades }    -- true
#eval aceOfSpades == { aceOfSpades with rank := 2 }    -- false
#eval aceOfSpades.suit != Suit.hearts                  -- true
```

La igualdad que genera `deriving BEq` es la *estructural*: dos valores son iguales si se construyeron con el mismo constructor y sus argumentos son iguales uno a uno, comparados a su vez con `==`. Por eso `Card` puede derivar `BEq` solo si `Suit` lo tiene ya, igual que `Reading` necesitaba el `Repr` de `Celsius`.

Con `BEq` disponible, algunas funciones se escriben sin `match`:

```lean
def Suit.isRed (s : Suit) : Bool :=
  s == .diamonds || s == .hearts

#eval aceOfSpades.suit.isRed    -- false
```

La regla práctica de este libro: toda declaración de un tipo de datos lleva `deriving Repr`, y además `BEq` cuando haga falta comparar.

Las clases de datos de Python hacen lo mismo sin que se les pida: `@dataclass` genera `__repr__` y `__eq__`, y por eso `print(corner)` y `corner == Point(3.0, 4.0)` funcionaban en la sección 8.1. TypeScript no genera nada: `console.log` muestra cualquier objeto, y `===` entre dos objetos compara si son *el mismo* objeto, no si tienen el mismo contenido.

Queda mucho sin explicar: qué son exactamente `Repr` y `BEq`, cómo encuentra Lean el código cuando escribes `==`, cómo se escribe a mano cuando el generado no conviene, y qué otras capacidades existen. Todo eso es el mecanismo de las *clases de tipos*, y es el tema del capítulo 11. Hasta entonces, lee `deriving Repr, BEq` como «Lean, escribe tú las funciones de mostrar y de comparar».

## 8.7 Lectura lógica de los datos

En la Parte I leímos los tipos como enunciados: un tipo habitado es un enunciado con una demostración. El par correspondía a la conjunción; la suma, a la disyunción; el tipo vacío, al falso. Los tipos de este capítulo son los mismos de entonces, con nombres en los campos y en las variantes.

> **Intuición (lectura lógica).** Lo que sigue es, por ahora, una manera de leer. Con tipos como `Nat` y `String`, que tienen habitantes de sobra, no dice nada interesante. Se convertirá en definiciones de Lean en el capítulo 14, cuando los campos sean demostraciones.

**Una estructura es una conjunción.** Para construir un valor de esta estructura hay que aportar un `Nat` *y* un `String`:

```lean
structure NatAndString where
  number : Nat
  text : String
deriving Repr
```

Es la regla de introducción de la conjunción del capítulo 2: para demostrar $A \land B$ hay que demostrar $A$ y demostrar $B$. Las dos proyecciones son las dos reglas de eliminación: de $A \land B$ se obtiene $A$, y se obtiene $B$.

**Un tipo suma es una disyunción.** Para construir un valor de este tipo basta con aportar un `Nat` *o* un `String`, diciendo cuál:

```lean
inductive NatOrString where
  | left (number : Nat)
  | right (text : String)
deriving Repr
```

Los dos constructores son las dos reglas de introducción de la disyunción. Y `match` es la regla de eliminación, el razonamiento por casos: para obtener una conclusión $C$ a partir de $A \lor B$ hay que obtenerla suponiendo $A$ y obtenerla suponiendo $B$. Una alternativa por caso, todas con el mismo tipo de resultado. La exhaustividad de `match` es la exigencia de que el razonamiento por casos no se deje ninguno.

**Un tipo sin constructores es el falso.** Una declaración `inductive` puede tener cualquier número de constructores. También cero:

```lean
inductive Impossible where

#print Impossible
-- inductive Impossible : Type
-- number of parameters: 0
-- constructors:
```

`Impossible` es un tipo sin habitantes: el tipo vacío $\mathbf{0}$ del capítulo 3. No hay manera de construir un valor suyo, como no hay regla de introducción para $\bot$. ¿Y la eliminación? Un `match` sobre un `Impossible` necesita una alternativa por constructor, es decir, ninguna. Lean escribe `nomatch` ese `match` sin alternativas:

```lean
def Impossible.toNat (i : Impossible) : Nat :=
  nomatch i

#check (Impossible.toNat)    -- Impossible.toNat : Impossible → Nat
```

La función está completa: cubre todos los casos, porque no hay ninguno. En lugar de `Nat` podría devolver cualquier otro tipo, sin cambiar el cuerpo. Es la regla *ex falso quodlibet* del capítulo 2, de lo falso se sigue cualquier cosa, y es una función honrada: nunca se podrá llamar, porque nadie tendrá un `Impossible` que pasarle. (El tipo `Unit` de la sección 7.7 completa el cuadro: un constructor sin datos, un único habitante, el enunciado verdadero.)

| Tipo de datos | Se construye con | Se usa con | Conectiva |
|---|---|---|---|
| Estructura con campos `A` y `B` | El constructor, que pide los dos | Las proyecciones | $A \land B$ |
| Tipo suma con variantes `A` y `B` | Uno de los constructores | `match`, una alternativa por variante | $A \lor B$ |
| Tipo con un constructor sin datos (`Unit`) | El constructor, que no pide nada | Nada que extraer | $\top$ |
| Tipo sin constructores | No se puede | `nomatch`, sin alternativas | $\bot$ |

La tabla es, fila a fila, la de construir y usar del capítulo 3. Lo que añade Lean es que no hay cuatro mecanismos, sino uno. Una `structure` es, en esencia, un `inductive` con un solo constructor al que Lean añade las proyecciones, y con `inductive` y `match` se obtienen el producto, la suma, el tipo unit y el vacío. En la Parte III veremos que la conjunción y la disyunción de Lean están definidas exactamente así, con una estructura y un tipo inductivo de dos constructores, y que demostrar con ellas es construir valores y hacer `match`.

## Ejercicios

Las plantillas están en `codigo/Cap08_Ejercicios.lean` y las soluciones, en [F-soluciones-08.md](F-soluciones-08.md) y en `codigo/Cap08_Soluciones.lean`. Como en el capítulo 7, cada `sorry` es un hueco que debes rellenar, y las órdenes `#eval` de comprobación van comentadas hasta que lo hagas. Para ver los resultados, ejecuta `lake lean Cap08_Ejercicios.lean` desde la carpeta `codigo`.

**Ejercicio 8.1 (★).** Completa las definiciones sobre esta estructura, que representa una hora del día.

```lean
structure Time where
  hours : Nat
  minutes : Nat
deriving Repr

-- Las 14:30, escritas con el constructor anónimo.
def lunch : Time := sorry

-- Minutos transcurridos desde las 0:00.
def Time.toMinutes (t : Time) : Nat := sorry

-- La misma hora, con los minutos a cero. Usa `with`.
def Time.onTheHour (t : Time) : Time := sorry

-- La hora que corresponde a `m` minutos desde las 0:00 (con `m` menor que 1440).
def Time.ofMinutes (m : Nat) : Time := sorry

-- #eval lunch                    -- { hours := 14, minutes := 30 }
-- #eval lunch.toMinutes          -- 870
-- #eval lunch.onTheHour          -- { hours := 14, minutes := 0 }
-- #eval Time.ofMinutes 870       -- { hours := 14, minutes := 30 }
```

¿Tiene el tipo `Time` habitantes que no son horas del día? Da un ejemplo.

**Ejercicio 8.2 (★).** Completa las dos funciones. Después responde sin ayuda de Lean: ¿cuántos habitantes tiene `TrafficLight`? ¿Cuántas funciones distintas de tipo `TrafficLight → Bool` existen?

```lean
inductive TrafficLight where
  | red
  | amber
  | green
deriving Repr

-- El color siguiente: rojo, verde, ámbar, rojo…
def TrafficLight.next (t : TrafficLight) : TrafficLight := sorry

-- Solo se puede pasar en verde.
def TrafficLight.canGo (t : TrafficLight) : Bool := sorry

-- #eval TrafficLight.red.next              -- TrafficLight.green
-- #eval TrafficLight.red.next.next.next    -- TrafficLight.red
-- #eval TrafficLight.amber.canGo           -- false
```

**Ejercicio 8.3 (★★).** Con el tipo `Direction` del capítulo, predice cuáles de estas cinco definiciones acepta Lean y, para las que rechaza, por qué. Compruébalo después.

```lean
def first (d : Direction) : Nat :=
  match d with
  | .north => 0
  | .south => 1
```

```lean
def second (d : Direction) : Nat :=
  match d with
  | .north => 0
  | _ => 1
  | .south => 2
```

```lean
def third (d : Direction) : Nat :=
  match d with
  | .north | .south => 0
  | _ => 1
```

```lean
def fourth (d : Direction) : Nat :=
  match d with
  | north => 0
  | _ => 1
```

```lean
def fifth (n : Nat) : Direction :=
  match n with
  | 0 => .north
  | 1 => .east
```

**Ejercicio 8.4 (★★).** En `Cap08_Ejercicios.lean` están el tipo `Shape` y las funciones `Shape.area`, `Shape.name` y `Shape.isRound` del capítulo. Añade a `Shape` un cuarto constructor, `square (side : Float)`.

1. Antes de tocar nada más, compila. ¿Qué funciones señala Lean y cuáles no?
2. Arregla las que señala.
3. ¿Es correcta, tal como está, la que no ha señalado? ¿Lo sería si el constructor nuevo hubiera sido una elipse?

```lean
-- #eval (Shape.square 3.0).area       -- 9.000000
-- #eval (Shape.square 3.0).name       -- "cuadrado"
-- #eval (Shape.square 3.0).isRound    -- false
```

**Ejercicio 8.5 (★★).** Este modelo de un pago, en Python, tiene el defecto de la clase `LooseShape` de la motivación:

```python
@dataclass
class Payment:
    method: str  # "cash", "card" o "transfer"
    card_last_digits: int | None = None
    iban: str | None = None


def describe(p: Payment) -> str:
    if p.method == "cash":
        return "en efectivo"
    if p.method == "card":
        return f"con la tarjeta acabada en {p.card_last_digits}"
    if p.method == "transfer":
        return f"por transferencia desde {p.iban}"
    raise ValueError(p.method)
```

1. Escribe tres valores de tipo `Payment` que el verificador acepte y que no tengan sentido.
2. Define en Lean un tipo `Payment` en el que no se puedan construir, con constructores `cash`, `card` y `transfer`, y la función `Payment.describe`.

```lean
-- #eval Payment.cash.describe                        -- "en efectivo"
-- #eval (Payment.card 1234).describe                 -- "con la tarjeta acabada en 1234"
-- #eval (Payment.transfer "ES00 0000").describe      -- "por transferencia desde ES00 0000"
```

**Ejercicio 8.6 (★★).** Con los tipos `MyList` y `Tree` del capítulo, construye los dos valores y completa las dos funciones. Ninguna necesita recursión; las dos se resuelven con un patrón dentro de otro.

```lean
-- La lista 10, 20.
def tenTwenty : MyList := sorry

-- El árbol con raíz 5, un hijo izquierdo con valor 3 (sin hijos) y sin hijo derecho.
def fiveThree : Tree := sorry

-- El segundo elemento de la lista, o `fallback` si no lo hay.
def MyList.secondOr (l : MyList) (fallback : Nat) : Nat := sorry

-- ¿Tiene la raíz dos hijos que no son hojas?
def Tree.hasTwoChildren (t : Tree) : Bool := sorry

-- #eval tenTwenty.secondOr 0                 -- 20
-- #eval (MyList.cons 7 .nil).secondOr 0      -- 0
-- #eval fiveThree.hasTwoChildren             -- false
-- #eval (Tree.node fiveThree 8 fiveThree).hasTwoChildren    -- true
```

**Ejercicio 8.7 (★★★).** La lectura lógica, con las manos. Las tres funciones siguientes son versiones con tipos concretos de tres ejemplos de la Parte I: `swap` ($A \land B \to B \land A$), `or_swap` ($A \lor B \to B \lor A$) y `absurd` ($\bot \to A$).

```lean
structure StringAndNat where
  text : String
  number : Nat
deriving Repr

inductive StringOrNat where
  | left (text : String)
  | right (number : Nat)
deriving Repr

def swap (p : NatAndString) : StringAndNat := sorry

def orSwap (s : NatOrString) : StringOrNat := sorry

def fromImpossible (i : Impossible) : NatAndString := sorry

-- #eval swap { number := 3, text := "tres" }    -- { text := "tres", number := 3 }
-- #eval orSwap (.left 3)                        -- StringOrNat.right 3
-- #eval orSwap (.right "tres")                  -- StringOrNat.left "tres"
```

1. Complétalas.
2. Cuenta habitantes. Si un tipo `A` tiene $m$ habitantes y un tipo `B` tiene $n$, ¿cuántos tiene una estructura con un campo de cada tipo? ¿Y un tipo suma con una variante para cada uno? Compruébalo con `Bool` y `Direction`. ¿Qué ocurre en los dos casos si `B` es `Impossible`? Relaciona la respuesta con $A \land \bot$ y $A \lor \bot$.

**Ejercicio 8.8 (★★★).** Un robot se mueve por una cuadrícula. Tiene una posición y una orientación, y obedece tres órdenes. Completa `Direction.turnLeft` y `Robot.execute`.

```lean
structure Robot where
  x : Int
  y : Int
  heading : Direction
deriving Repr

inductive Command where
  | forward (steps : Nat)
  | turnLeft
  | turnRight
deriving Repr

def Direction.turnLeft (d : Direction) : Direction := sorry

-- El robot tras obedecer una orden. El norte es el sentido en que crece `y`
-- y el este, el sentido en que crece `x`.
def Robot.execute (r : Robot) (c : Command) : Robot := sorry

def start : Robot := { x := 0, y := 0, heading := .north }

-- #eval start.execute (.forward 3)
-- -- { x := 0, y := 3, heading := Direction.north }
-- #eval ((start.execute (.forward 3)).execute .turnLeft).execute (.forward 5)
-- -- { x := -5, y := 3, heading := Direction.west }
```

Pista: en `Robot.execute` hay que examinar la orden y, para `forward`, también la orientación. Puedes anidar un `match` en otro o examinar los dos valores a la vez. Recuerda de la sección 7.7 que un `Nat` se convierte en `Int` sin más que usarlo donde se espera un `Int`.

## Resumen

- Una estructura (`structure`) agrupa campos con nombre. Sus valores se construyen con `{ x := …, y := … }`, con el constructor `Point.mk` o con el constructor anónimo `⟨…, …⟩`; sus campos se leen con las proyecciones, `p.x`; y `{ p with x := … }` da una copia con campos cambiados. No hay mutación ni métodos.
- Dos estructuras con los mismos campos son tipos distintos.
- Un tipo inductivo (`inductive`) se define por sus constructores, y todo valor suyo está hecho con exactamente uno. Si los constructores no llevan datos, es una enumeración; si llevan datos distintos, un tipo suma; si llevan valores del propio tipo, un tipo recursivo, como `MyList`, `Tree` y `Nat`.
- Los constructores viven en el espacio de nombres del tipo: `Shape.circle`, o `.circle` cuando el contexto dice qué tipo se espera.
- `match` examina un valor comparándolo con patrones, de arriba abajo. Un patrón es una variable, el comodín `_`, un literal o un constructor aplicado a patrones, y da nombre a los datos de la variante.
- Lean exige que un `match` sea exhaustivo (`Missing cases`) y rechaza las alternativas inalcanzables (`Redundant alternative`). El comodín cubre también los constructores que se añadan después, sin avisar.
- Diseñar los tipos para que solo existan los datos con sentido evita comprobaciones en las funciones: «y» es una estructura, «o» es un tipo suma.
- `deriving Repr, BEq` pide a Lean el código para mostrar valores y para compararlos con `==`. El mecanismo es el del capítulo 11.
- Lectura lógica: estructura ↔ conjunción, tipo suma ↔ disyunción, `match` ↔ razonamiento por casos, tipo sin constructores ↔ falso.

## Conceptos introducidos

- Estructura (structure), campo (field), proyección (projection); `structure … where` (sección 8.1)
- Constructor de una estructura, `Point.mk`; notación `{ x := …, y := … }`; constructor anónimo (anonymous constructor) `⟨…⟩` (sección 8.1)
- Actualización `{ s with campo := … }`, también con rutas como `target.x` (sección 8.1)
- Los tipos se distinguen por su declaración, no por sus campos (sección 8.1)
- Tipo inductivo (inductive type), constructor; `inductive … where`; enumeración (enumeration) (sección 8.2)
- Notación `.constructor` cuando el tipo esperado se conoce (sección 8.2)
- `match … with`, alternativa, patrón (pattern), coincidencia de patrones (pattern matching), en su forma básica; `Bool` como enumeración (sección 8.2)
- Tipo suma (sum type); constructores con argumentos, que son funciones; patrones que dan nombre a los datos (sección 8.3)
- Exhaustividad (`Missing cases`); comodín (wildcard) `_`; varios patrones en una alternativa; alternativa redundante (sección 8.4)
- `match` sobre varios valores; literales como patrones; patrones anidados; `⟨…⟩` como patrón (sección 8.4)
- Tipo recursivo (recursive type); `MyList` (`nil`, `cons`) y `Tree` (`leaf`, `node`); `Nat.zero` y `Nat.succ` (sección 8.5)
- Una función recursiva, `MyList.length`, solo como adelanto del capítulo 9 (sección 8.5)
- `deriving`, en versión mínima; `Repr` y `BEq` como nombres de capacidades; `deriving instance … for …`; igualdad estructural (sección 8.6)
- Tipo sin constructores; `nomatch` (sección 8.7)
- Lectura lógica: estructura ↔ conjunción, tipo suma ↔ disyunción, tipo sin constructores ↔ falso, como intuición (sección 8.7)
