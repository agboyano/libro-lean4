# Apéndice D. Chuleta de Lean como lenguaje

La sintaxis de Lean como lenguaje de programación, frente a la de Python y TypeScript. Cada apartado muestra la misma idea en los tres lenguajes y remite a la sección del libro que la explica.

El código está en `codigo/ApendiceD.lean`, `codigo/apendice_d.py` y `codigo/apendice_d.ts`, comprobado con Lean 4.36.0, mypy 2.3.1 (`--strict`), pyright 1.1.414 y TypeScript 6.0.2 (`--strict`). El código Lean va dentro de `namespace ApD`.

Las equivalencias son de sintaxis. Lo que cada lenguaje garantiza es distinto, y el apartado D.12 lo recuerda.

## D.1 Definiciones y funciones

```lean
def limit : Nat := 100

def add (a b : Nat) : Nat := a + b

def increment : Nat → Nat := fun n => n + 1

def addThree : Nat → Nat := add 3

#eval addThree 4    -- 7
```

```python
limit: int = 100


def add(a: int, b: int) -> int:
    return a + b


increment: Callable[[int], int] = lambda n: n + 1


def add_curried(a: int) -> Callable[[int], int]:
    return lambda b: a + b


add_three = add_curried(3)
```

```typescript
const limit: number = 100;

function add(a: number, b: number): number {
  return a + b;
}

const increment = (n: number): number => n + 1;

const addCurried = (a: number) => (b: number): number => a + b;

const addThree = addCurried(3);
```

| | Lean | Python | TypeScript | Sección |
|---|---|---|---|---|
| definir | `def f (x : T) : U := e` | `def f(x: T) -> U: return e` | `function f(x: T): U { return e; }` | 7.2 |
| llamar | `f x y` | `f(x, y)` | `f(x, y)` | 7.1 |
| función anónima | `fun x => e` | `lambda x: e` | `(x) => e` | 7.3 |
| tipo función | `A → B` | `Callable[[A], B]` | `(a: A) => B` | 7.2 |
| varios argumentos | `A → B → C` (currificada) | `Callable[[A, B], C]` | `(a: A, b: B) => C` | 7.3 |
| aplicación parcial | `add 3` | hay que escribirla currificada | hay que escribirla currificada | 7.3 |
| composición | `f ∘ g` | — | — | 7.5 |
| tubería | `x \|> f` | — | — | 7.5 |
| evaluar | `#eval e` | `print(e)` | `console.log(e)` | 6.5 |
| ver el tipo | `#check e` | `reveal_type(e)` | pasar el ratón | 6.5 |

En Lean no hay `return` en una definición: el cuerpo es una expresión, y su valor es el resultado. La aplicación no lleva paréntesis ni comas, y liga más fuerte que cualquier operador: `f x + 1` es `(f x) + 1`. Toda función de varios argumentos está currificada.

## D.2 Definiciones locales y condicionales

```lean
def hypotenuseSquared (a b : Nat) : Nat :=
  let a2 := a * a
  let b2 := b * b
  a2 + b2

def sign (n : Int) : String :=
  if n < 0 then "negativo" else if n = 0 then "cero" else "positivo"
```

```python
def hypotenuse_squared(a: int, b: int) -> int:
    a2 = a * a
    b2 = b * b
    return a2 + b2


def sign(n: int) -> str:
    return "negativo" if n < 0 else "cero" if n == 0 else "positivo"
```

```typescript
function hypotenuseSquared(a: number, b: number): number {
  const a2 = a * a;
  const b2 = b * b;
  return a2 + b2;
}

function sign(n: number): string {
  return n < 0 ? "negativo" : n === 0 ? "cero" : "positivo";
}
```

`let` no es una asignación: da nombre a un valor, y el nombre no cambia (sección 7.4). `if … then … else` es una expresión, como el operador condicional de los otros dos lenguajes, y el `else` es obligatorio. La variable mutable y el bucle existen solo dentro de un bloque `do` (`let mut`, `for`; sección 12.6).

## D.3 Tipos básicos

| Lean | Python | TypeScript | Notas sobre Lean | Sección |
|---|---|---|---|---|
| `Nat` | `int` (no negativo) | `number`, `bigint` | sin límite; la resta trunca; `n / 0 = 0` | 7.7 |
| `Int` | `int` | `number`, `bigint` | sin límite | 7.7 |
| `Float` | `float` | `number` | coma flotante de 64 bits | 7.7 |
| `Bool` | `bool` | `boolean` | `true`, `false`; `&&`, `\|\|`, `!` | 7.7 |
| `String` | `str` | `string` | `++` concatena; `s!"…{x}…"` interpola | 7.7 |
| `Char` | — (`str` de longitud 1) | — | `'a'` | 7.7 |
| `Unit` | `None` | `void`, `null` | un solo valor, `()` | 7.7 |
| `α × β` | `tuple[A, B]` | `[A, B]` | `(a, b)`, `p.1`, `p.2` | 10.2 |
| `List α` | `list[A]` | `A[]` | enlazada e inmutable; `[1, 2]`, `x :: xs` | 10.3 |
| `Array α` | `list[A]` | `A[]` | acceso rápido; `#[1, 2]` | 10.5 |
| `Option α` | `A \| None` | `A \| undefined` | `none`, `some x` | 10.2 |
| `α ⊕ β` | `A \| B` con etiqueta | unión discriminada | `.inl a`, `.inr b` | 10.2 |
| `Except ε α` | excepciones | excepciones | `.ok x`, `.error e` | 12.3 |
| `Empty`, `False` | `Never` | `never` | sin valores | 8.7, 14.5 |

`==` devuelve un `Bool` y sirve para calcular; `=` forma una proposición y sirve para enunciar (sección 18.7). En una condición de `if` valen las dos, si la proposición es decidible.

## D.4 Estructuras

```lean
structure Point where
  x : Float
  y : Float
deriving Repr

def origin : Point := { x := 0.0, y := 0.0 }
def moved : Point := { origin with x := 3.0 }

#eval moved.x    -- 3.000000
```

```python
@dataclass(frozen=True)
class Point:
    x: float
    y: float


origin = Point(x=0.0, y=0.0)
moved = replace(origin, x=3.0)
```

```typescript
interface Point {
  readonly x: number;
  readonly y: number;
}

const origin: Point = { x: 0, y: 0 };
const moved: Point = { ...origin, x: 3 };
```

Una estructura de Lean es siempre inmutable y no tiene métodos; lo más parecido es una función definida en su espacio de nombres, `def Point.norm (p : Point) : Float`, que se llama con `p.norm` (sección 8.1). También se construye con `Point.mk 0.0 0.0` y con `⟨0.0, 0.0⟩`. Dos estructuras con los mismos campos son tipos distintos, como las clases de Python y al contrario que las interfaces de TypeScript.

## D.5 Tipos suma y coincidencia de patrones

```lean
inductive Shape where
  | circle (radius : Float)
  | rectangle (width height : Float)

def area (s : Shape) : Float :=
  match s with
  | .circle radius => 3.14159 * radius * radius
  | .rectangle width height => width * height
```

```python
@dataclass(frozen=True)
class Circle:
    radius: float


@dataclass(frozen=True)
class Rectangle:
    width: float
    height: float


type Shape = Circle | Rectangle


def area(s: Shape) -> float:
    match s:
        case Circle(radius):
            return 3.14159 * radius * radius
        case Rectangle(width, height):
            return width * height
        case _:
            assert_never(s)
```

```typescript
type Shape =
  | { tag: "circle"; radius: number }
  | { tag: "rectangle"; width: number; height: number };

function area(s: Shape): number {
  switch (s.tag) {
    case "circle":
      return 3.14159 * s.radius * s.radius;
    case "rectangle":
      return s.width * s.height;
  }
}
```

En Lean, el tipo suma es una sola declaración y el `match` debe cubrir todos los casos: si falta uno, la definición se rechaza (sección 8.4). En Python y TypeScript la exhaustividad hay que pedirla, con `assert_never` o con las opciones estrictas.

## D.6 Recursión

```lean
def factorial : Nat → Nat
  | 0 => 1
  | n + 1 => (n + 1) * factorial n

#eval factorial 5    -- 120
```

```python
def factorial(n: int) -> int:
    return 1 if n == 0 else n * factorial(n - 1)
```

```typescript
function factorial(n: number): number {
  return n === 0 ? 1 : n * factorial(n - 1);
}
```

La versión de Lean es la única de las tres que termina para toda entrada, y Lean lo comprueba antes de aceptarla: la llamada recursiva recibe `n`, una parte del argumento `n + 1` (sección 9.1). Las otras dos no terminan con `-1`. Una recursión que no sea estructural necesita `termination_by` (sección 9.4) o la marca `partial` (sección 9.5).

## D.7 Genéricos

```lean
def swap {α β : Type} (p : α × β) : β × α := (p.2, p.1)
```

```python
def swap[A, B](p: tuple[A, B]) -> tuple[B, A]:
    return (p[1], p[0])
```

```typescript
function swap<A, B>(p: [A, B]): [B, A] {
  return [p[1], p[0]];
}
```

En Lean, un parámetro de tipo es un argumento como los demás, de tipo `Type`. Las llaves lo hacen implícito: Lean lo deduce (sección 10.1). Con paréntesis, `(α : Type)`, habría que escribirlo en cada llamada.

## D.8 Valores que pueden faltar

```lean
def first {α : Type} (xs : List α) : Option α :=
  match xs with
  | [] => none
  | x :: _ => some x

def firstOr {α : Type} (xs : List α) (fallback : α) : α :=
  match first xs with
  | none => fallback
  | some x => x
```

```python
def first[A](xs: list[A]) -> A | None:
    return xs[0] if xs else None


def first_or[A](xs: list[A], fallback: A) -> A:
    x = first(xs)
    return fallback if x is None else x
```

```typescript
function first<A>(xs: A[]): A | undefined {
  return xs.length > 0 ? xs[0] : undefined;
}

function firstOr<A>(xs: A[], fallback: A): A {
  const x = first(xs);
  return x === undefined ? fallback : x;
}
```

No hay `null` ni `undefined` en Lean. Un valor que puede faltar tiene tipo `Option α`, y para usarlo hay que examinarlo (sección 10.2). `Option (Option α)` distingue «no hay» de «hay un no hay»; `A | None | None` no.

## D.9 Listas y funciones de orden superior

```lean
def numbers : List Nat := [1, 2, 3, 4]
def doubled : List Nat := numbers.map (2 * ·)
def evens : List Nat := numbers.filter (· % 2 == 0)
def total : Nat := numbers.foldl (· + ·) 0

#eval doubled    -- [2, 4, 6, 8]
#eval evens      -- [2, 4]
#eval total      -- 10
```

```python
numbers = [1, 2, 3, 4]
doubled = [2 * n for n in numbers]
evens = [n for n in numbers if n % 2 == 0]
total = sum(numbers)
```

```typescript
const numbers = [1, 2, 3, 4];
const doubled = numbers.map((n) => 2 * n);
const evens = numbers.filter((n) => n % 2 === 0);
const total = numbers.reduce((acc, n) => acc + n, 0);
```

`(2 * ·)` abrevia `fun n => 2 * n` (sección 7.5). No hay listas por comprensión; se usan `map` y `filter` (sección 10.4), o un bucle `for` en un bloque `do`.

## D.10 Clases de tipos

```lean
class Describable (α : Type) where
  describe : α → String

structure Dog where
  name : String

instance : Describable Dog where
  describe d := s!"perro {d.name}"

def announce {α : Type} [Describable α] (x : α) : String :=
  "Aquí hay un " ++ Describable.describe x

#eval announce (Dog.mk "Laika")    -- "Aquí hay un perro Laika"
```

```python
class Describable(Protocol):
    def describe(self) -> str: ...


@dataclass(frozen=True)
class Dog:
    name: str

    def describe(self) -> str:
        return f"perro {self.name}"


def announce(x: Describable) -> str:
    return "Aquí hay un " + x.describe()
```

```typescript
interface Describable {
  describe(): string;
}

class Dog implements Describable {
  constructor(readonly name: string) {}
  describe(): string {
    return `perro ${this.name}`;
  }
}

function announce(x: Describable): string {
  return "Aquí hay un " + x.describe();
}
```

La diferencia está en dónde vive la operación. En Python y TypeScript, `describe` es un método del objeto. En Lean, la instancia es un valor aparte, que el compilador busca a partir del tipo (sección 11.3): por eso se puede dar una instancia a un tipo ajeno, como `Nat`, sin tocarlo. Las clases de la biblioteca que más se usan son `BEq` (`==`), `Ord`, `ToString`, `Repr`, `Add` y compañía, `Inhabited` y `Monad` (sección 11.4).

## D.11 Efectos

```lean
def main : IO Unit := do
  let stdin ← IO.getStdin
  let name ← stdin.getLine
  IO.println s!"Hola, {name.trimAscii}"
```

```python
def main() -> None:
    name = input()
    print(f"Hola, {name}")
```

```typescript
async function main(read: () => Promise<string>): Promise<void> {
  const name = await read();
  console.log(`Hola, ${name}`);
}
```

En Lean el efecto está en el tipo. Una función que lee o escribe tiene tipo `IO α`, y una función sin `IO` en el tipo no puede hacerlo (sección 12.7). El bloque `do` con `←` se parece a `async`/`await`, y la sección 12.9 dice hasta dónde llega el parecido.

| | Lean | Python | TypeScript | Sección |
|---|---|---|---|---|
| paso con efecto | `let x ← acción` | `x = acción()` | `const x = await acción()` | 12.5 |
| devolver | `return e`, `pure e` | `return e` | `return e` | 12.5 |
| variable mutable | `let mut x := e`; `x := e'` | `x = e` | `let x = e` | 12.6 |
| bucle | `for x in xs do …` | `for x in xs:` | `for (const x of xs)` | 12.6 |
| lanzar un error | `throw e` | `raise e` | `throw e` | 12.5 |
| capturar | `try … catch e => …` | `try: … except E as e:` | `try { … } catch (e) { … }` | 12.7 |
| punto de entrada | `def main : IO Unit` | `if __name__ == "__main__":` | el propio archivo | 12.8 |

## D.12 Lo que no tiene equivalente

```lean
theorem add_comm' (a b : Nat) : add a b = add b a := Nat.add_comm a b

def safeHead {α : Type} (xs : List α) (h : xs ≠ []) : α :=
  match xs, h with
  | x :: _, _ => x

#eval safeHead [1, 2, 3] (by decide)    -- 1
```

La primera declaración es un teorema sobre la función `add` de D.1: vale para todos los `a` y `b`, y lo comprueba el compilador. La segunda es una función que exige, como argumento, una prueba de que la lista no está vacía; por eso su `match` no necesita el caso `[]` y no devuelve un `Option`. Ni Python ni TypeScript pueden expresar ninguna de las dos cosas: sus tipos no pueden hablar de valores (sección 4.6).

| Lean | Qué es | Sección |
|---|---|---|
| `theorem`, `example` | definición cuyo tipo es una proposición | 14.1 |
| `(x : α) → β x` | función cuyo tipo de resultado depende del argumento | 16.2 |
| `{ x : α // p x }` | dato con una prueba sobre él | 17.2 |
| `Vec α n`, `Fin n` | tipos indexados por un valor | 16.1, 17.2 |
| `by …` | bloque de tácticas que construye un término | 19.1 |
| totalidad | todo `def` termina y cubre todos los casos | 9.3 |

## D.13 Organización del código

| | Lean | Python | TypeScript | Sección |
|---|---|---|---|---|
| importar | `import Modulo` (al principio) | `import modulo` | `import … from "…"` | 7.8 |
| espacio de nombres | `namespace N … end N` | el módulo | el módulo, `namespace` | 7.8 |
| abrirlo | `open N` | `from n import *` | — | 7.8 |
| comentario | `-- …`, `/- … -/` | `# …` | `// …`, `/* … */` | 6.5 |
| hueco por rellenar | `sorry` | `...`, `raise NotImplementedError` | `throw new Error()` | 7.9 |
| gestor de versiones | elan | pyenv | nvm | 6.1 |
| proyecto y dependencias | lake, `lakefile.toml` | pip/uv, `pyproject.toml` | npm, `package.json` | 6.4 |
| versión fijada | `lean-toolchain` | `.python-version` | `.nvmrc` | 6.2 |
