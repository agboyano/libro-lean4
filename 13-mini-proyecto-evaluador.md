# Capítulo 13. Mini-proyecto: un evaluador de expresiones como programa completo

## Objetivos de aprendizaje

Al terminar este capítulo sabrás:

- diseñar un programa de varias etapas empezando por sus tipos, y repartirlo en módulos de un proyecto de Lake;
- representar un lenguaje pequeño con un tipo inductivo, su *árbol de sintaxis*, y escribir sobre él un evaluador, un simplificador y un compilador, todos por recursión estructural;
- escribir un analizador léxico y un analizador sintáctico descendente, con precedencias, paréntesis y errores que digan qué ha fallado;
- decidir qué partes de un programa conviene escribir como funciones totales y transparentes, cuáles pueden llevar `partial`, y qué se pierde en cada caso;
- enunciar con precisión propiedades de un programa y distinguir entre comprobarlas con ejemplos y demostrarlas.

## Prerrequisitos

Del registro de conceptos, este capítulo usa:

- del [capítulo 12](12-efectos.md): `Except` con un tipo propio de errores, `do`, `←`, `return`, `throw`, `IO`, la lectura de la entrada estándar, `main`, `lake build` y `lake exe`;
- del [capítulo 11](11-clases-de-tipos.md): `ToString`, `Repr`, `BEq`, `Inhabited` y `deriving`;
- del [capítulo 10](10-polimorfismo.md): `Option`, los pares, `List` con `++`, `map` y `all`, y `let (a, b) := …`;
- del [capítulo 9](09-recursion-y-totalidad.md): la recursión estructural, la recursión mutua, `termination_by`, `partial` y lo que se pierde con ella, y la lectura de la recursión estructural como inducción;
- del [capítulo 8](08-datos.md): los tipos inductivos recursivos y `match`;
- del [capítulo 7](07-expresiones-y-funciones.md): `namespace`, `open`, los módulos e `import`, la división de `Int` y las condiciones proposicionales de `if`.

El código está en `codigo/Cap13.lean`, con el programa principal en `codigo/Cap13Main.lean`. El mismo código, repartido en módulos como se propone en la sección 13.1, está en la carpeta `codigo/cap13-calculadora`, que es un proyecto de Lake completo. Las comparaciones con Python y TypeScript están en `codigo/cap13.py` y `codigo/cap13.ts`.

## Motivación: una calculadora de la que podamos fiarnos

Llevamos siete capítulos reuniendo piezas: funciones, tipos inductivos, recursión, genéricos, clases, mónadas, `IO`. En este casi no hay piezas nuevas: un `def` que da nombre a un tipo (sección 13.2), la forma `let (a, b) ← …` (sección 13.5) y unas pocas funciones de biblioteca, señaladas donde aparecen. Vamos a montar con ellas un programa entero, de unas trescientas líneas, que hace algo reconocible: una calculadora con variables. Lee una línea, la entiende, calcula y responde.

| Escribes | Responde |
|---|---|
| `x = 3 + 4` | `x = 7` |
| `x * 2` | `14` |
| `y = (x - 1) / 2` | `y = 3` |
| `x / (y - 3)` | `error: división entre cero` |
| `z + 1` | `error: la variable «z» no está definida` |
| `2 * (3 +` | `error de sintaxis: la expresión está incompleta` |

Es un programa pequeño, y tiene la forma de casi todos los que procesan un lenguaje, de un compilador a un lector de archivos de configuración. Un texto entra como una fila de caracteres, se trocea en palabras, las palabras se organizan en un árbol, y al árbol se le da un significado. Cada etapa usará lo aprendido en un capítulo distinto.

Hay una segunda razón para elegirlo, que es la que explica el título de esta sección. Este es el programa sobre el que el libro *demostrará* cosas. El capítulo 23 describirá con reglas de inferencia, como las del capítulo 2, lo que significa una expresión, y probará que nuestro evaluador calcula justo eso. El capítulo 24 demostrará que el simplificador no cambia el resultado de ninguna expresión y que el compilador que escribiremos aquí es correcto. Todavía no sabemos demostrar nada en Lean, pero sí podemos escribir el programa de manera que demostrar sea posible, y esa preocupación guiará varias decisiones. El capítulo termina con la lista de lo que querríamos demostrar, que es el puente al resto del libro.

## 13.1 Diseño: módulos y tipos

### Las etapas

El programa es una cadena de transformaciones. Conviene verla entera antes de escribir nada:

```text
texto ── tokenize ──▶ tokens ── parse ──▶ Expr ── eval ──────────────────▶ resultado o error
                                           │
                                           ├── simplify ──▶ Expr
                                           │
                                           └── compile ──▶ instrucciones ── run ──▶ pila o error
```

En el centro está `Expr`, el tipo de las expresiones ya entendidas: un árbol. A su izquierda, dos etapas convierten el texto en un árbol. La primera es el *analizador léxico* (lexer), que agrupa los caracteres en piezas con significado, los *tokens*: un número, un nombre, un signo. La segunda es el *analizador sintáctico* (parser), que organiza los tokens en un árbol según las reglas de la aritmética. A la derecha de `Expr` hay tres cosas que hacer con un árbol. Se puede *evaluar*, que es calcular su valor. Se puede *simplificar*, que es convertirlo en otro árbol más pequeño que valga lo mismo. Y se puede *compilar* a una lista de instrucciones para una máquina muy sencilla, que después las ejecuta.

Dos caminos hacia el resultado son un lujo para una calculadora. Los incluimos porque plantean la pregunta más interesante del capítulo: ¿dan siempre lo mismo?

### Primero los tipos

En un lenguaje con tipos expresivos, diseñar es en buena parte elegir los tipos de las funciones, antes de escribirlas. Estos son los de las nuestras, con los nombres que tendrán:

| Función | Tipo | Recursión |
|---|---|---|
| `tokenize` | `String → Except ParseError (List Token)` | estructural, sobre la lista de caracteres |
| `parse` | `String → Except ParseError Expr` | `partial` |
| `eval` | `Env → Expr → Except EvalError Int` | estructural, sobre `Expr` |
| `simplify` | `Expr → Expr` | estructural, sobre `Expr` |
| `compile` | `Expr → List Instr` | estructural, sobre `Expr` |
| `run` | `Env → List Instr → List Int → Except EvalError (List Int)` | estructural, sobre la lista de instrucciones |

La tabla ya cuenta mucho. Analizar un texto puede fallar, y con errores distintos de los de calcular: hay dos tipos de error, `ParseError` y `EvalError`. Para evaluar hace falta saber cuánto valen las variables, y eso es `Env`, el *entorno* (environment). Simplificar y compilar no pueden fallar: sus tipos no mencionan `Except`. Y ninguna de estas funciones tiene `IO` en el tipo. Como en el capítulo 12, `IO` quedará para una capa fina, `main`, que lee líneas y escribe respuestas.

### Reglas para el código que querremos verificar

La tercera columna es la que mira al futuro. Sobre `eval`, `simplify`, `compile` y `run` demostraremos teoremas, y para ellas nos imponemos cuatro reglas:

1. **Sin `partial`.** La sección 9.5 lo dejó claro: una función `partial` es opaca, y sobre ella no se puede demostrar nada.
2. **Recursión estructural, sin `termination_by`.** La recursión estructural es la que la sección 9.6 leyó como inducción, y una demostración sobre una función sigue la forma de su recursión.
3. **Sin bucles.** `for` y `let mut` son azúcar para una recursión (sección 12.6), pero la que Lean escribe por nosotros es incómoda para razonar. Aquí la escribiremos a mano. La notación `do` con `←` sí la usaremos: su traducción a `>>=` es directa.
4. **Condiciones con `=`, no con `==`.** Para saber si un divisor es cero escribiremos `if y = 0`, con la igualdad de las proposiciones, y no `if y == 0`, con la función de `BEq`. Para ejecutar da lo mismo. Pero los teoremas hablarán de `y = 0`, y es más cómodo que el programa pregunte por lo mismo de lo que hablan los teoremas. (Lean sabe decidir `y = 0` para los enteros, que es lo que el `if` necesita; el capítulo 21 lo explica.)

El analizador sintáctico queda fuera de estas reglas, y la sección 13.5 explicará por qué.

### El proyecto

Crea un proyecto como en la sección 12.8:

```bash
lake new Calculadora
cd Calculadora
```

La plantilla trae una biblioteca `Calculadora`, con un solo módulo `Calculadora/Basic.lean`, y un ejecutable `calculadora` cuyo punto de partida es `Main.lean`. Vamos a repartir la biblioteca en tres módulos, uno por cada zona del diagrama:

| Archivo | Contiene | Empieza con |
|---|---|---|
| `Calculadora/Expr.lean` | `Expr`, `Env`, `EvalError`, `eval` (secciones 13.2 y 13.3) | nada |
| `Calculadora/Parser.lean` | `Token`, `ParseError`, `tokenize`, `parse` (13.4 y 13.5) | `import Calculadora.Expr` |
| `Calculadora/Machine.lean` | `simplify`, `Instr`, `compile`, `run` (13.6) | `import Calculadora.Expr` |
| `Main.lean` | `main` (13.7) | `import Calculadora` |

Recuerda de la sección 7.8 que el nombre de un módulo es la ruta de su archivo con puntos en lugar de barras: `Calculadora/Expr.lean` es el módulo `Calculadora.Expr`. Borra `Calculadora/Basic.lean`, que ya no hace falta, y sustituye el contenido de `Calculadora.lean`, el archivo raíz de la biblioteca, por la lista de sus módulos:

```lean
import Calculadora.Expr
import Calculadora.Parser
import Calculadora.Machine
```

Quien escriba `import Calculadora` recibirá los tres. El analizador y la máquina necesitan `Expr`, y por eso importan su módulo; entre ellos no se necesitan, y ninguno importa al otro.

Todo el código de la biblioteca irá dentro de un mismo espacio de nombres, `Evaluator`. Cada uno de los tres archivos, después de sus `import`, abre con `namespace Evaluator` y cierra con `end Evaluator`: un espacio de nombres se puede abrir y cerrar cuantas veces haga falta, en el mismo archivo o en varios. Los nombres completos serán `Evaluator.Expr`, `Evaluator.eval`…, y no chocarán con los de nadie.

Un consejo práctico. Mientras escribes una función, pon sus `#eval` de prueba debajo de ella y míralos en el Infoview. Cuando funcione, bórralos o pásalos a un archivo aparte, por ejemplo `Pruebas.lean` en la raíz del proyecto, que empiece con `import Calculadora` y `open Evaluator` y se ejecute con `lake lean Pruebas.lean`. Un `#eval` que se queda en un módulo de la biblioteca se ejecuta cada vez que el módulo se compila, y Lake repite su salida en cada construcción.

En `codigo/Cap13.lean` está todo en un solo archivo, con los `#eval` intercalados, en el orden de este capítulo.

## 13.2 `Expr` y un primer evaluador

### El árbol de sintaxis

Las expresiones de la calculadora son las de la aritmética escolar: números enteros, variables y las cuatro operaciones. El texto `1 + x * 3` tiene una estructura que la fila de caracteres no muestra. Es una suma. Su primer sumando es el número 1, y el segundo es un producto, el de la variable `x` por el número 3. Esa estructura es un árbol, y un árbol es un valor de un tipo inductivo recursivo, como los de la sección 8.5:

```lean
inductive Expr where
  | num (value : Int)
  | var (name : String)
  | add (left right : Expr)
  | sub (left right : Expr)
  | mul (left right : Expr)
  | div (left right : Expr)
deriving Repr, BEq
```

> **Definición (Árbol de sintaxis abstracta).** El *árbol de sintaxis abstracta* (abstract syntax tree, AST) de una expresión es un valor que representa su estructura: qué operación es, y cuáles son sus operandos, que a su vez son árboles. Se llama *abstracta* porque prescinde de los detalles del texto: los espacios, los paréntesis y la forma de escribir cada cosa.

Hay un constructor por cada forma de expresión. Dos son hojas: un número con su valor, y una variable con su nombre. Los otros cuatro tienen dos hijos, que son expresiones. En el árbol no hay paréntesis ni precedencias, porque no hacen falta: quién es operando de quién está dicho por la forma del árbol. Los paréntesis son la manera de decirlo en un texto.

```lean
-- 1 + x * 3
def sample : Expr := .add (.num 1) (.mul (.var "x") (.num 3))

#eval sample
-- Evaluator.Expr.add (Evaluator.Expr.num 1) (Evaluator.Expr.mul (Evaluator.Expr.var "x") (Evaluator.Expr.num 3))
```

La instancia de `Repr` que ha generado `deriving` escribe cada constructor con su nombre completo, espacio de nombres incluido. Es fiel y se lee mal. Para mirar árboles nos servirá mejor una función que los escriba como texto, con todos los paréntesis:

```lean
def Expr.render : Expr → String
  | .num value => toString value
  | .var name => name
  | .add left right => s!"({left.render} + {right.render})"
  | .sub left right => s!"({left.render} - {right.render})"
  | .mul left right => s!"({left.render} * {right.render})"
  | .div left right => s!"({left.render} / {right.render})"

#eval sample.render                                             -- "(1 + (x * 3))"
#eval (Expr.mul (.add (.num 1) (.var "x")) (.num 3)).render     -- "((1 + x) * 3)"
```

`Expr.render` es la primera de muchas funciones con esta forma, la receta de la sección 9.2: una alternativa por constructor y una llamada recursiva por cada hijo. Lean acepta la recursión sin preguntar, porque cada llamada recibe una parte del argumento. Los paréntesis de la salida dejan a la vista la forma del árbol, y los dos ejemplos, con los mismos números y las mismas operaciones, son árboles distintos.

### El entorno

El valor de `1 + x * 3` depende de cuánto valga `x`. Quien lo sabe es el entorno, que asocia nombres con valores. Podría ser una lista de pares, como la carta de la cafetería del capítulo 12. Usaremos algo más directo. Lo único que hace un entorno es contestar a una pregunta, «¿cuánto vale este nombre?», con un valor o con «no lo sé». Eso es una función:

```lean
def Env : Type := String → Option Int

def Env.empty : Env := fun _ => none

def Env.set (env : Env) (name : String) (value : Int) : Env :=
  fun other => if other = name then some value else env other
```

La primera línea da nombre a un tipo: los tipos son expresiones, y `def` sirve también para ellos. `Env.empty` es el entorno que no sabe nada. `Env.set` no modifica un entorno, porque en Lean nada se modifica: construye otro, una función que contesta `some value` cuando le preguntan por `name` y que para cualquier otro nombre pasa la pregunta al entorno anterior. Si el nombre ya tenía valor, el nuevo lo tapa.

Dos cosas hacen que esto funcione. Lean despliega el nombre `Env` cuando lo necesita: por eso un `fun` vale como `Env`, y un `Env` se aplica a un nombre como cualquier función. Y como el tipo se llama `Env`, la notación de punto busca en ese espacio de nombres: `env.set name value` es `Env.set env name value`.

```lean
def sampleEnv : Env := (Env.empty.set "x" 5).set "y" 2

#eval sampleEnv "x"                -- some 5
#eval sampleEnv "z"                -- none
#eval (sampleEnv.set "x" 7) "x"    -- some 7
```

Un entorno se usa aplicándolo a un nombre. La elección tiene un coste: una función no se puede mostrar ni recorrer, y a `#eval sampleEnv` Lean responde que no encuentra una instancia de `Repr` ni de `ToString` para el tipo `Env`. Nuestra calculadora no podrá listar sus variables. A cambio, cuando haya que razonar sobre el evaluador no habrá ninguna función de búsqueda sobre la que demostrar nada: mirar una variable es aplicar una función.

### Evaluar, primera versión

Evaluar un árbol es recorrerlo. El valor de una hoja es inmediato, y el de una operación se obtiene evaluando sus dos hijos y operando los resultados:

```lean
def evalOrZero (env : Env) : Expr → Int
  | .num value => value
  | .var name => (env name).getD 0
  | .add left right => evalOrZero env left + evalOrZero env right
  | .sub left right => evalOrZero env left - evalOrZero env right
  | .mul left right => evalOrZero env left * evalOrZero env right
  | .div left right => evalOrZero env left / evalOrZero env right

#eval evalOrZero sampleEnv sample    -- 16
```

Con `x` igual a 5, `1 + x * 3` vale 16. La función es total, y para serlo ha tenido que decidir algo en dos casos difíciles. Una variable sin valor vale cero, por el `getD 0`. Y la división entre cero también da cero, porque así es la división de `Int` en Lean, igual que la de `Nat` (sección 9.3):

```lean
#eval evalOrZero Env.empty sample                                         -- 1
#eval evalOrZero sampleEnv (.div (.num 7) (.sub (.var "y") (.num 2)))     -- 0
```

Para la lógica de Lean, que `7 / 0` sea `0` es una convención inofensiva. Para quien usa una calculadora, es una respuesta falsa. Si tecleas `precoi * 2` por `precio * 2`, lo último que quieres es un cero tranquilizador. La función es total a costa de inventarse resultados, y lo honrado es que el tipo diga que a veces no hay resultado.

## 13.3 Errores con `Except`

### El tipo de los errores

Seguimos la receta de la sección 12.3: un tipo inductivo con un constructor por cada manera de fallar, cada uno con los datos necesarios para explicarla.

```lean
inductive EvalError where
  | divByZero
  | unboundVar (name : String)
  | stackUnderflow
deriving Repr, BEq

def EvalError.message : EvalError → String
  | .divByZero => "división entre cero"
  | .unboundVar name => s!"la variable «{name}» no está definida"
  | .stackUnderflow => "la pila no tiene bastantes valores"

instance : ToString EvalError where
  toString := EvalError.message
```

Los dos primeros errores son los que acabamos de encontrar. El tercero no puede ocurrir al evaluar un árbol: es un error de la máquina de la sección 13.6, que compartirá este tipo con el evaluador para que sus resultados se puedan comparar. Hasta entonces, ignóralo.

### `eval`

```lean
def eval (env : Env) : Expr → Except EvalError Int
  | .num value => .ok value
  | .var name =>
    match env name with
    | some value => .ok value
    | none => .error (.unboundVar name)
  | .add left right => do
    let x ← eval env left
    let y ← eval env right
    return x + y
  | .sub left right => do
    let x ← eval env left
    let y ← eval env right
    return x - y
  | .mul left right => do
    let x ← eval env left
    let y ← eval env right
    return x * y
  | .div left right => do
    let x ← eval env left
    let y ← eval env right
    if y = 0 then throw .divByZero else return x / y
```

Esta es la función central del proyecto, y conviene leerla despacio. Tiene la forma de `evalOrZero`, alternativa por alternativa. Un número se evalúa bien, a sí mismo. Una variable se busca en el entorno, y si no está, el resultado es un error que dice cuál. En cada operación, un bloque `do` evalúa el hijo izquierdo y llama `x` a su valor, evalúa el derecho y lo llama `y`, y devuelve el resultado de operarlos. La división mira antes si el divisor es cero.

Lo que no está escrito importa tanto como lo que sí. En ninguna parte dice qué pasa si la evaluación de un hijo falla. Lo dice el `bind` de `Except`, escondido tras cada `←`: el error se propaga y lo que sigue no se ejecuta. De ahí salen dos hechos sobre el comportamiento de `eval` que nadie ha decidido expresamente, y que están ahí. El primero es que los operandos se evalúan de izquierda a derecha. El segundo, que si fallan los dos, el error es el del izquierdo.

```lean
#eval eval sampleEnv sample
-- Except.ok 16
#eval eval Env.empty sample
-- Except.error (Evaluator.EvalError.unboundVar "x")
#eval eval sampleEnv (.div (.num 7) (.sub (.var "y") (.num 2)))
-- Except.error (Evaluator.EvalError.divByZero)
#eval eval sampleEnv (.div (.num (-7)) (.var "y"))
-- Except.ok (-4)
#eval eval Env.empty (.add (.div (.num 1) (.num 0)) (.var "z"))
-- Except.error (Evaluator.EvalError.divByZero)
#eval eval Env.empty (.add (.var "z") (.div (.num 1) (.num 0)))
-- Except.error (Evaluator.EvalError.unboundVar "z")
```

Los dos últimos ejemplos tienen dos errores cada uno, y gana el de la izquierda. El cuarto recuerda que la división de enteros de Lean redondea de modo que el resto nunca sea negativo (sección 7.7): `-7 / 2` es `-4`. Nuestra calculadora hereda esa convención.

La recursión sigue siendo estructural, aunque las llamadas estén dentro de un bloque `do`: `left` y `right` son partes del argumento, y eso es todo lo que Lean mira. `eval` cumple las cuatro reglas de la sección 13.1.

### Comparación con Python y TypeScript

El mismo árbol, en Python, son clases de datos, como en la sección 8.5. Para abreviar dejamos solo la suma y la división:

```python
@dataclass(frozen=True)
class Num:
    value: int


@dataclass(frozen=True)
class Var:
    name: str


@dataclass(frozen=True)
class Add:
    left: "Expr"
    right: "Expr"


@dataclass(frozen=True)
class Div:
    left: "Expr"
    right: "Expr"


type Expr = Num | Var | Add | Div


def evaluate(env: dict[str, int], e: Expr) -> int:
    match e:
        case Num(value):
            return value
        case Var(name):
            return env[name]
        case Add(left, right):
            return evaluate(env, left) + evaluate(env, right)
        case Div(left, right):
            return evaluate(env, left) // evaluate(env, right)
        case _:
            assert_never(e)
```

Es `evalOrZero`, casi línea por línea, y pasa `mypy --strict`. La firma promete un `int`, y la función tiene dos maneras de no darlo que la firma calla: `env[name]` lanza `KeyError` si la variable no está, y `//` lanza `ZeroDivisionError`. Es la situación de la sección 12.3. En TypeScript, con una unión discriminada para el árbol y otra para el resultado, los errores sí están en el tipo:

```typescript
type Expr =
  | { tag: "num"; value: number }
  | { tag: "var"; name: string }
  | { tag: "add"; left: Expr; right: Expr }
  | { tag: "div"; left: Expr; right: Expr };

type Result = { ok: true; value: number } | { ok: false; error: string };

function evaluate(env: Map<string, number>, e: Expr): Result {
  switch (e.tag) {
    case "num":
      return { ok: true, value: e.value };
    case "var": {
      const value = env.get(e.name);
      return value === undefined
        ? { ok: false, error: `la variable «${e.name}» no está definida` }
        : { ok: true, value };
    }
    case "add": {
      const x = evaluate(env, e.left);
      if (!x.ok) return x;
      const y = evaluate(env, e.right);
      if (!y.ok) return y;
      return { ok: true, value: x.value + y.value };
    }
    case "div": {
      const x = evaluate(env, e.left);
      if (!x.ok) return x;
      const y = evaluate(env, e.right);
      if (!y.ok) return y;
      return y.value === 0
        ? { ok: false, error: "división entre cero" }
        : { ok: true, value: Math.floor(x.value / y.value) };
    }
    default: {
      const impossible: never = e;
      return impossible;
    }
  }
}
```

Esta versión es la de Lean con la propagación escrita a mano: cada `if (!x.ok) return x;` es un `←`. (Con un divisor negativo, `//` y `Math.floor` no redondean como Lean: `7 / -2` es `-3` en Lean y `-4` en Python y TypeScript; véase la sección 7.7. Para esta comparación da igual.) Los tres lenguajes representan el árbol igual de bien. La diferencia está en lo que garantizan sobre la función: ni Python ni TypeScript comprueban que `evaluate` termine, y en ninguno de los dos se puede enunciar, y menos demostrar, que dos funciones sobre árboles dan siempre el mismo resultado.

## 13.4 Analizador léxico

### Tokens

Pasamos al otro extremo de la cadena: el texto. El analizador léxico convierte `"12 + x1"` en tres piezas: el número 12, el signo de sumar y el nombre `x1`. Hace con los caracteres lo que hacemos al leer cuando agrupamos letras en palabras, y deja fuera lo que no significa nada, que aquí son los espacios.

```lean
inductive Token where
  | num (value : Nat)
  | ident (name : String)
  | plus
  | minus
  | star
  | slash
  | lparen
  | rparen
  | equals
deriving Repr, BEq

def Token.text : Token → String
  | .num value => toString value
  | .ident name => name
  | .plus => "+"
  | .minus => "-"
  | .star => "*"
  | .slash => "/"
  | .lparen => "("
  | .rparen => ")"
  | .equals => "="
```

Un token es un número, un *identificador* (el nombre de una variable) o uno de siete signos. El número es un `Nat`, porque el léxico solo ve cifras; el signo menos es un token aparte. El signo igual servirá para las asignaciones como `x = 3 + 4`. `Token.text` devuelve el texto de un token, y la usaremos en los mensajes de error.

### Los errores de análisis

El léxico y el sintáctico comparten un tipo de errores, distinto del de la evaluación:

```lean
inductive ParseError where
  | unexpectedChar (c : Char) (column : Nat)
  | unexpectedToken (token : Token)
  | unexpectedEnd
  | missingParen
  | trailing (token : Token)
deriving Repr, BEq, Inhabited

def ParseError.message : ParseError → String
  | .unexpectedChar c column => s!"carácter «{c}» no válido en la columna {column}"
  | .unexpectedToken token => s!"esperaba un número, una variable o «(», y encuentro «{token.text}»"
  | .unexpectedEnd => "la expresión está incompleta"
  | .missingParen => "falta un paréntesis de cierre"
  | .trailing token => s!"sobra «{token.text}» y lo que le sigue"

instance : ToString ParseError where
  toString := ParseError.message
```

Solo el primero es del léxico: un carácter que no pertenece al lenguaje, con la columna donde está. Los otros cuatro son del sintáctico, y los veremos producirse en la sección siguiente. El `Inhabited` de la cláusula `deriving` también es para entonces.

### Un autómata de un carácter por paso

Un signo es un token por sí solo. Una función lo reconoce, con patrones sobre literales de carácter:

```lean
def symbol? : Char → Option Token
  | '+' => some .plus
  | '-' => some .minus
  | '*' => some .star
  | '/' => some .slash
  | '(' => some .lparen
  | ')' => some .rparen
  | '=' => some .equals
  | _ => none
```

Los números y los nombres son otra cosa, porque ocupan varios caracteres. Al ver el `1` de `12` no se puede emitir todavía ningún token: hay que seguir leyendo. La manera más directa de escribirlo sería «si ves una cifra, toma todas las que sigan y continúa con el resto». Pero «el resto» sería entonces lo que devuelva otra función, no la cola de la lista, y la recursión dejaría de ser estructural.

Hay otra manera, que consume exactamente un carácter por llamada. El analizador recuerda qué tiene a medias:

```lean
inductive Pending where
  | nothing
  | number (value : Nat)
  | word (reversed : List Char)

def Pending.flush : Pending → List Token
  | .nothing => []
  | .number value => [.num value]
  | .word reversed => [.ident (String.ofList reversed.reverse)]

def digitValue (c : Char) : Nat := c.toNat - '0'.toNat
```

`Pending` es el estado del analizador entre un carácter y el siguiente: nada, un número del que lleva leído cierto valor, o una palabra de la que lleva leídas ciertas letras. Las letras se guardan en orden inverso, porque añadir por delante a una lista es inmediato. `Pending.flush` da por terminado lo que hubiera a medias y lo convierte en una lista de cero o un tokens. `digitValue` es el valor de una cifra, como en el ejercicio 12.5.

Con eso, lo que hay que hacer ante cada carácter cabe en una función sin recursión:

```lean
def lexStep (pending : Pending) (c : Char) : Option (List Token × Pending) :=
  if c.isDigit then
    match pending with
    | .nothing => some ([], .number (digitValue c))
    | .number value => some ([], .number (10 * value + digitValue c))
    | .word reversed => some ([], .word (c :: reversed))
  else if c.isAlpha then
    match pending with
    | .word reversed => some ([], .word (c :: reversed))
    | _ => some (pending.flush, .word [c])
  else if c.isWhitespace then
    some (pending.flush, .nothing)
  else
    match symbol? c with
    | some token => some (pending.flush ++ [token], .nothing)
    | none => none
```

`lexStep` recibe el estado y un carácter, y devuelve los tokens que quedan terminados con ese carácter y el estado siguiente, o `none` si el carácter no es de los nuestros. `Char.isAlpha` reconoce las letras del alfabeto inglés, sin tildes ni eñes, y `Char.isWhitespace`, los espacios, tabuladores y saltos de línea. Hay cuatro clases de carácter:

- Una cifra alarga el número a medias, o empieza uno. Si lo que hay a medias es una palabra, la alarga: `x1` es un nombre.
- Una letra alarga la palabra a medias, o empieza una, y en ese caso termina lo que hubiera antes.
- Un espacio termina lo que hubiera y no añade nada.
- Un signo termina lo que hubiera y añade su token.

Es un autómata con tres clases de estado, dos de ellas con un dato acumulado (el valor leído o las letras leídas). El analizador completo es la función que lo hace avanzar por la lista:

```lean
def tokenizeFrom (column : Nat) (pending : Pending) : List Char → Except ParseError (List Token)
  | [] => .ok pending.flush
  | c :: rest =>
    match lexStep pending c with
    | none => .error (.unexpectedChar c column)
    | some (finished, next) => do
      let tokens ← tokenizeFrom (column + 1) next rest
      return finished ++ tokens

def tokenize (text : String) : Except ParseError (List Token) :=
  tokenizeFrom 1 .nothing text.toList
```

`tokenizeFrom` lleva dos acumuladores, la columna y el estado, y hace recursión estructural sobre la lista de caracteres: cada llamada recibe la cola, `rest`. Al llegar al final, termina lo que quedara a medias. `tokenize` la arranca en la columna 1 y sin nada pendiente.

```lean
#eval tokenize "12 + x1"
-- Except.ok [Evaluator.Token.num 12, Evaluator.Token.plus, Evaluator.Token.ident "x1"]
#eval (tokenize "total=(a+b)/ 2").map (fun tokens => tokens.map Token.text)
-- Except.ok ["total", "=", "(", "a", "+", "b", ")", "/", "2"]
#eval (tokenize "2x").map (fun tokens => tokens.map Token.text)
-- Except.ok ["2", "x"]
#eval tokenize "precio = 3 $"
-- Except.error (Evaluator.ParseError.unexpectedChar '$' 12)
```

El segundo ejemplo usa `Except.map`, que aplica una función al resultado si lo hay, para mostrar los tokens por su texto. Fíjate en el tercero: `2x` son dos tokens, un número y un nombre. Al léxico no le parece mal. Su trabajo es trocear, y decidir si los trozos forman una expresión es asunto del sintáctico.

## 13.5 Analizador sintáctico

### Una gramática con tres niveles

De `1 + x * 3` salen cinco tokens en fila. El analizador sintáctico tiene que construir el árbol, y para eso necesita saber lo que la fila no dice: que el producto se hace antes que la suma, y que `10 - 4 - 3` es `(10 - 4) - 3` y no `10 - (4 - 3)`. Lo primero se llama *precedencia* y lo segundo, *asociatividad*, que en las cuatro operaciones es por la izquierda.

Las dos cosas se pueden escribir como una *gramática*, una descripción de la forma de los textos válidos:

```text
expr   →  term   (("+" | "-") term)*
term   →  factor (("*" | "/") factor)*
factor →  NÚMERO | VARIABLE | "(" expr ")"
```

Cada línea define una clase de fragmento. Se lee así: una expresión es un término seguido de cero o más repeticiones (eso significa el asterisco) de un signo `+` o `-` y otro término. Un término es lo mismo un nivel más abajo: factores separados por `*` o `/`. Y un factor es un número, una variable o una expresión entera entre paréntesis.

La precedencia está en los niveles. Como una suma se compone de términos y los términos son productos, los productos quedan formados antes de que la suma los vea: en `1 + x * 3`, el segundo término es `x * 3` entero. Los paréntesis vuelven a empezar por arriba, y por eso dentro de ellos cabe cualquier expresión.

### Una función por regla

La técnica que usaremos se llama *análisis descendente recursivo* (recursive descent), y consiste en escribir una función por cada regla de la gramática. Las tres tienen el mismo tipo:

```text
List Token → Except ParseError (Expr × List Token)
```

Una función de análisis recibe los tokens que quedan por leer. Lee del principio los que forman su fragmento y devuelve dos cosas: el árbol de ese fragmento y los tokens que no ha usado, para que siga otra. O falla, con un `ParseError`.

Las reglas se llaman unas a otras, y `factor` vuelve a llamar a `expr`: es una recursión mutua, que se declara dentro de `mutual … end` como en la sección 9.1.

En el código verás una forma nueva, `let (first, rest) ← parseTerm tokens`. Abrevia dos pasos conocidos: `let pair ← parseTerm tokens`, donde la flecha da el paso (sección 12.5), seguido de `let (first, rest) := pair`, donde el patrón desmonta el par (sección 10.2).

```lean
mutual
  partial def parseExpr (tokens : List Token) : Except ParseError (Expr × List Token) := do
    let (first, rest) ← parseTerm tokens
    parseExprRest first rest

  partial def parseExprRest (left : Expr) : List Token → Except ParseError (Expr × List Token)
    | .plus :: rest => do
      let (right, rest) ← parseTerm rest
      parseExprRest (.add left right) rest
    | .minus :: rest => do
      let (right, rest) ← parseTerm rest
      parseExprRest (.sub left right) rest
    | tokens => .ok (left, tokens)

  partial def parseTerm (tokens : List Token) : Except ParseError (Expr × List Token) := do
    let (first, rest) ← parseFactor tokens
    parseTermRest first rest

  partial def parseTermRest (left : Expr) : List Token → Except ParseError (Expr × List Token)
    | .star :: rest => do
      let (right, rest) ← parseFactor rest
      parseTermRest (.mul left right) rest
    | .slash :: rest => do
      let (right, rest) ← parseFactor rest
      parseTermRest (.div left right) rest
    | tokens => .ok (left, tokens)

  partial def parseFactor : List Token → Except ParseError (Expr × List Token)
    | .num value :: rest => .ok (.num value, rest)
    | .ident name :: rest => .ok (.var name, rest)
    | .lparen :: rest => do
      let (inner, rest) ← parseExpr rest
      match rest with
      | .rparen :: rest => return (inner, rest)
      | _ => throw .missingParen
    | token :: _ => .error (.unexpectedToken token)
    | [] => .error .unexpectedEnd
end
```

Son cinco funciones porque la repetición de cada regla, la parte con asterisco, tiene la suya. Léelas de abajo arriba.

`parseFactor` mira el primer token. Un número o un nombre son ya un árbol, una hoja, y el resto de los tokens se devuelve intacto. (En `.num value :: rest => .ok (.num value, rest)`, el `.num` del patrón es `Token.num`, con un `Nat`, y el del resultado es `Expr.num`, que espera un `Int`: Lean inserta ahí la coerción de `Nat` a `Int` de la sección 11.4.) Un paréntesis de apertura obliga a analizar una expresión completa y a comprobar que detrás viene el de cierre. Cualquier otro token, o ninguno, es un error.

`parseTerm` lee un factor y pasa el relevo a `parseTermRest`, que es un bucle con acumulador como los de la sección 9.2. El acumulador, `left`, es el árbol construido hasta ahora. Mientras el token siguiente sea `*` o `/`, lee otro factor y lo combina con el acumulador, que queda como hijo izquierdo del árbol nuevo. Cuando viene otra cosa, devuelve lo acumulado sin tocar los tokens. Que el acumulador vaya a la izquierda es lo que hace la asociatividad por la izquierda. `parseExpr` y `parseExprRest` son idénticas, un nivel más arriba.

Los nombres se tapan sin reparo: cada `rest` nuevo oculta al anterior, que ya no hace falta, como en la sección 7.4.

Una expresión completa debe gastar todos los tokens. Dos funciones más, que ya no son recursivas, lo exigen y juntan las dos etapas:

```lean
def parseAll (tokens : List Token) : Except ParseError Expr := do
  let (e, rest) ← parseExpr tokens
  match rest with
  | [] => return e
  | token :: _ => throw (.trailing token)

def parse (text : String) : Except ParseError Expr := do
  let tokens ← tokenize text
  parseAll tokens

#eval parse "1 + x * 3"
-- Except.ok (Evaluator.Expr.add
--   (Evaluator.Expr.num 1)
--   (Evaluator.Expr.mul (Evaluator.Expr.var "x") (Evaluator.Expr.num 3)))
```

Es el árbol `sample` de la sección 13.2, obtenido ahora a partir del texto. Para ver más ejemplos sin tanto ruido, una función que muestra el árbol con `render`, o el mensaje del error:

```lean
def showParse (text : String) : String :=
  match parse text with
  | .ok e => e.render
  | .error err => s!"error: {err}"

#eval showParse "1 + x * 3"        -- "(1 + (x * 3))"
#eval showParse "(1 + x) * 3"      -- "((1 + x) * 3)"
#eval showParse "10 - 4 - 3"       -- "((10 - 4) - 3)"
#eval showParse "a / b / c * d"    -- "(((a / b) / c) * d)"
#eval showParse "((7))"            -- "7"
```

Las precedencias y la asociatividad salen como queríamos, y los paréntesis del texto que no cambian el árbol desaparecen. Ahora los errores:

```lean
#eval showParse "1 +"        -- "error: la expresión está incompleta"
#eval showParse "(1 + 2"     -- "error: falta un paréntesis de cierre"
#eval showParse "1 + * 2"    -- "error: esperaba un número, una variable o «(», y encuentro «*»"
#eval showParse "2x"         -- "error: sobra «x» y lo que le sigue"
#eval showParse "2 # 3"      -- "error: carácter «#» no válido en la columna 3"
#eval showParse "-3"         -- "error: esperaba un número, una variable o «(», y encuentro «-»"
```

El último es una limitación deliberada: en nuestra gramática el signo menos siempre va entre dos operandos, y `-3` no es una expresión. Añadir el menos de un solo operando es el ejercicio 13.7.

### Por qué `partial`, y qué cuesta

Las cinco funciones llevan `partial`. Si se lo quitas, Lean las rechaza con un mensaje que empieza así y sigue con una larga tabla de intentos:

```text
Cap13.lean:243:6: error: fail to show termination for
  Evaluator.parseExpr
  Evaluator.parseExprRest
  Evaluator.parseTerm
  Evaluator.parseTermRest
  Evaluator.parseFactor
with errors
failed to infer structural recursion:
```

El analizador termina siempre: `parseExpr`, `parseTerm` y `parseFactor`, cuando acaban bien, han consumido al menos un token, y cada vuelta de los bucles `…Rest` consume además su operador; así que cada vuelta y cada bajada a un paréntesis trabaja con una lista más corta. Pero la recursión no es estructural. Mira `parseExprRest (.add left right) rest`: ese `rest` no es la cola de la lista que la función recibió. Es lo que devolvió `parseTerm`, y que sea más corto que la entrada es una propiedad de `parseTerm` que habría que demostrar. Lean no la adivina, `termination_by` nos pediría esa demostración, y para escribirla hacen falta las tácticas de la Parte IV.

Había una alternativa sin demostraciones, el combustible de la sección 9.5, que ensucia cada función con un caso, «se acabó el combustible», que no puede darse. Hemos preferido `partial` y decirlo abiertamente. Es el momento de recordar lo que cuesta:

```lean
#print parseExpr
-- opaque Evaluator.parseExpr : List Token → Except ParseError (Expr × List Token)
```

Para la lógica de Lean, `parseExpr` es una función cualquiera de ese tipo, sin cuerpo. Se ejecuta con normalidad, pero no se puede demostrar nada sobre ella: ni que termina, ni que `parse "1 + 2"` es el árbol que acabamos de ver. Lo mismo vale para `parseAll` y `parse` en cuanto llegan a llamarla: son definiciones corrientes, pero todo lo que dependa de `parseExpr` queda fuera del alcance de una demostración. En el capítulo 24 esto tendrá una consecuencia precisa: los teoremas hablarán de árboles, de `Expr`, y no de textos. Que el árbol corresponda a lo que el usuario escribió quedará fuera de lo verificado, confiado a ejemplos como los de arriba. Es una frontera razonable, porque los errores de un analizador se ven enseguida, pero es una frontera, y conviene saber dónde está.

> **Advertencia (`partial` exige un tipo habitado).** Sin `Inhabited` en la cláusula `deriving` de `ParseError`, Lean rechaza el bloque `mutual`:
>
> ```text
> Cap13.lean:242:0: error: failed to compile 'partial' definition `Evaluator.parseExpr`, could not prove that the type
>   List Token → Except ParseError (Expr × List Token)
> is nonempty.
> ```
>
> Es la condición de la sección 9.5: para registrar «existe una función de este tipo» sin mirar su cuerpo, Lean necesita un habitante del tipo. Para `Except ParseError …` lo fabrica a partir de un `ParseError` cualquiera, y de ahí que este deba tener su instancia de `Inhabited`.

> **Advertencia (la recursión por la izquierda).** La gramática se podría haber escrito `expr → expr "+" term`, que describe los mismos textos. Traducida tal cual, `parseExpr` empezaría llamando a `parseExpr` con los mismos tokens, y no terminaría nunca. Con `partial`, Lean lo aceptaría sin una queja: la terminación vuelve a ser cosa tuya. Y la variante `expr → term "+" expr`, que sí termina, asocia por la derecha: `10 - 4 - 3` daría 9.

### Órdenes

La calculadora admite dos clases de línea: una expresión, cuyo valor hay que mostrar, y una asignación, que además lo guarda en una variable.

```lean
inductive Command where
  | assign (name : String) (value : Expr)
  | compute (e : Expr)
deriving Repr

def parseCommand : List Token → Except ParseError Command
  | .ident name :: .equals :: rest => do
    let value ← parseAll rest
    return .assign name value
  | tokens => do
    let e ← parseAll tokens
    return .compute e

def parseLine (line : String) : Except ParseError Command := do
  let tokens ← tokenize line
  parseCommand tokens

#eval parseLine "x = 3 + 4"
-- Except.ok (Evaluator.Command.assign "x" (Evaluator.Expr.add (Evaluator.Expr.num 3) (Evaluator.Expr.num 4)))
#eval parseLine "x + 1 = 3"
-- Except.error (Evaluator.ParseError.trailing (Evaluator.Token.equals))
```

Una asignación se reconoce por sus dos primeros tokens, un nombre y un signo igual, con un patrón sobre la lista. Todo lo demás se intenta leer como una expresión.

## 13.6 Simplificador y máquina de pila

Con `Expr` como centro, añadir una transformación es escribir otra función estructural. Esta sección añade dos, y va en `Calculadora/Machine.lean`.

### `simplify`: lo que se puede calcular antes

La expresión `2 * 3 + x` no se puede evaluar sin conocer `x`, pero una parte de ella sí: `2 * 3` es 6 en cualquier entorno. Sustituirla da `6 + x`, una expresión más pequeña que vale lo mismo. Esa transformación se llama *plegado de constantes* (constant folding), y es una de las optimizaciones más antiguas de los compiladores. La acompañaremos de dos identidades: sumar cero y multiplicar por uno no hacen nada.

El trabajo se reparte entre cuatro funciones auxiliares, una por operación. Cada una recibe dos operandos *ya simplificados* y construye el mejor árbol que sabe:

```lean
def mkAdd (a b : Expr) : Expr :=
  match a, b with
  | .num x, .num y => .num (x + y)
  | .num x, e => if x = 0 then e else .add (.num x) e
  | e, .num y => if y = 0 then e else .add e (.num y)
  | _, _ => .add a b

def mkSub (a b : Expr) : Expr :=
  match a, b with
  | .num x, .num y => .num (x - y)
  | _, _ => .sub a b

def mkMul (a b : Expr) : Expr :=
  match a, b with
  | .num x, .num y => .num (x * y)
  | .num x, e => if x = 1 then e else .mul (.num x) e
  | e, .num y => if y = 1 then e else .mul e (.num y)
  | _, _ => .mul a b

def mkDiv (a b : Expr) : Expr :=
  match a, b with
  | .num x, .num y => if y = 0 then .div (.num x) (.num y) else .num (x / y)
  | _, _ => .div a b
```

`mkAdd` es una versión de `Expr.add` que piensa antes de construir, lo que se suele llamar un *constructor inteligente* (smart constructor). Si los dos operandos son números, los suma ya. Si uno es el número cero, devuelve el otro. En los demás casos construye la suma. Las otras tres siguen el mismo esquema, y ninguna es recursiva. La recursión está en la función que las usa:

```lean
def simplify : Expr → Expr
  | .num value => .num value
  | .var name => .var name
  | .add left right => mkAdd (simplify left) (simplify right)
  | .sub left right => mkSub (simplify left) (simplify right)
  | .mul left right => mkMul (simplify left) (simplify right)
  | .div left right => mkDiv (simplify left) (simplify right)
```

`simplify` simplifica primero los hijos y después combina los resultados, de las hojas hacia la raíz. Para verla trabajar, una función de pruebas que analiza un texto y muestra su árbol simplificado. Usa `parse`, así que en tu proyecto su sitio es `Pruebas.lean`, y no el módulo `Machine`, que no importa al analizador:

```lean
def showSimplified (text : String) : String :=
  match parse text with
  | .ok e => (simplify e).render
  | .error err => s!"error: {err}"

#eval showSimplified "2 * 3 + x"                -- "(6 + x)"
#eval showSimplified "x + (5 - 5)"              -- "x"
#eval showSimplified "1 * (x + 0) * (4 / 2)"    -- "(x * 2)"
```

En el segundo ejemplo desaparece la suma porque, cuando `mkAdd` la mira, `5 - 5` ya es el número 0.

### Lo que no simplifica, y por qué

```lean
#eval showSimplified "x * (7 / (3 - 3))"    -- "(x * (7 / 0))"
#eval showSimplified "x * 0"                -- "(x * 0)"
#eval showSimplified "x - x"                -- "(x - x)"
```

La primera línea muestra un cuidado de `mkDiv`: si el divisor es el número cero, deja la división como está. No hay ningún número por el que sustituir `7 / 0`. Evaluarla da un error, y el árbol simplificado tiene que dar ese mismo error.

Las otras dos sorprenden más. Cualquiera sabe que `x * 0` es cero y que `x - x` también. ¿Por qué no aprovecharlo?

> **Advertencia (una simplificación «evidente» que es falsa).** Sustituir `e * 0` por `0` cambia el significado de algunas expresiones. En la aritmética de la escuela, toda expresión tiene un valor. En la nuestra, evaluar puede fallar, y `e * 0` falla cuando falla `e`:
>
> ```lean
> #eval eval Env.empty (.mul (.var "x") (.num 0))
> -- Except.error (Evaluator.EvalError.unboundVar "x")
> #eval eval Env.empty (.num 0)
> -- Except.ok 0
> ```
>
> Un simplificador con esa regla convertiría un programa que falla en uno que responde cero. Lo mismo pasa con `e - e`, con `0 / e` y con `e / e`. Las reglas de `simplify` son las que sobreviven a esta objeción: `e + 0` falla exactamente cuando falla `e`, y con el mismo error.

¿Cómo sabemos que las reglas elegidas son todas seguras, y que no se nos ha escapado otro caso como este? Hemos razonado caso por caso, y lo comprobaremos con ejemplos. La respuesta de verdad es un teorema: para todo entorno y toda expresión, evaluar la expresión simplificada da lo mismo que evaluar la original. Será el primero del capítulo 24, y la advertencia de arriba es un aperitivo: con la regla `e * 0`, la demostración se atascaría justo en el caso en que `e` falla.

### Una máquina de pila

El segundo camino hacia el resultado pasa por una máquina imaginaria, de las más simples que existen. Su única memoria es una *pila* (stack) de enteros, y su programa, una lista de instrucciones que se ejecutan en orden:

```lean
inductive Instr where
  | push (value : Int)
  | load (name : String)
  | add
  | sub
  | mul
  | div
deriving Repr, BEq
```

`push` apila un número y `load`, el valor de una variable. Las otras cuatro retiran los dos valores de la cima de la pila y apilan el resultado de operarlos. Es el funcionamiento de las calculadoras de *notación postfija*, en las que se teclea `1 5 3 * +` para calcular `1 + 5 * 3`: primero los operandos y después la operación.

Compilar una expresión es escribirla en esa notación:

```lean
def compile : Expr → List Instr
  | .num value => [.push value]
  | .var name => [.load name]
  | .add left right => compile left ++ compile right ++ [.add]
  | .sub left right => compile left ++ compile right ++ [.sub]
  | .mul left right => compile left ++ compile right ++ [.mul]
  | .div left right => compile left ++ compile right ++ [.div]

def Instr.text : Instr → String
  | .push value => s!"push {value}"
  | .load name => s!"load {name}"
  | .add => "add"
  | .sub => "sub"
  | .mul => "mul"
  | .div => "div"

def showCode (code : List Instr) : String :=
  "; ".intercalate (code.map Instr.text)

#eval showCode (compile sample)
-- "push 1; load x; push 3; mul; add"
```

El código de una operación es el código del operando izquierdo, después el del derecho y por último la instrucción. La idea que lo sostiene es que el código de una expresión, lo ejecute quien lo ejecute, deja su valor en la cima de la pila y no toca lo que había debajo. Por eso se pueden poner uno tras otro: después de los dos primeros trozos, los dos operandos están en la cima, y la instrucción final los combina. (`showCode` es solo para mirar; `String.intercalate` une una lista de cadenas poniendo un separador entre ellas.)

Ahora la máquina. Una función ejecuta una instrucción sobre una pila, y otra recorre el programa:

```lean
def step (env : Env) (instr : Instr) (stack : List Int) : Except EvalError (List Int) :=
  match instr, stack with
  | .push value, stack => .ok (value :: stack)
  | .load name, stack =>
    match env name with
    | some value => .ok (value :: stack)
    | none => .error (.unboundVar name)
  | .add, y :: x :: rest => .ok ((x + y) :: rest)
  | .sub, y :: x :: rest => .ok ((x - y) :: rest)
  | .mul, y :: x :: rest => .ok ((x * y) :: rest)
  | .div, y :: x :: rest => if y = 0 then .error .divByZero else .ok ((x / y) :: rest)
  | _, _ => .error .stackUnderflow

def run (env : Env) : List Instr → List Int → Except EvalError (List Int)
  | [], stack => .ok stack
  | instr :: rest, stack => do
    let next ← step env instr stack
    run env rest next
```

La pila es una lista cuya cabeza es la cima. En las operaciones, el patrón `y :: x :: rest` retira dos valores, y el de arriba, `y`, es el operando *derecho*, porque fue el último en apilarse: para una resta, el orden importa. La última alternativa de `step` recoge lo que queda, que es una operación ante una pila con menos de dos valores. Ese es el error `stackUnderflow` que la sección 13.3 dejó pendiente. `run` hace recursión estructural sobre la lista de instrucciones y se detiene en el primer error.

Fuera de `stackUnderflow`, la máquina falla con los mismos errores que `eval`, y en los mismos casos: `load` con una variable sin valor, `div` con un cero en la cima. Es una decisión de diseño. Si los dos caminos comparten el tipo del resultado, «dan lo mismo» se puede decir con una igualdad.

```lean
#eval run sampleEnv (compile sample) []
-- Except.ok [16]
#eval run sampleEnv (compile sample) [100, 200]
-- Except.ok [16, 100, 200]
#eval run sampleEnv [.push 10, .push 4, .sub] []
-- Except.ok [6]
#eval run sampleEnv [.push 1, .add] []
-- Except.error (Evaluator.EvalError.stackUnderflow)
```

En los dos primeros ejemplos, el código de `sample` añade su valor, 16, a la pila que encuentra, esté vacía o no. El cuarto es una suma con un solo valor en la pila. Podemos escribir ese programa a mano, pero `compile` no lo generará nunca, o eso creemos.

Para usar la máquina como evaluador, se ejecuta el código sobre la pila vacía y se toma el único valor que debe quedar:

```lean
def evalCompiled (env : Env) (e : Expr) : Except EvalError Int := do
  let stack ← run env (compile e) []
  match stack with
  | [result] => return result
  | _ => throw .stackUnderflow

#eval evalCompiled sampleEnv sample
-- Except.ok 16
#eval evalCompiled Env.empty sample
-- Except.error (Evaluator.EvalError.unboundVar "x")

def evaluate (useMachine : Bool) (env : Env) (e : Expr) : Except EvalError Int :=
  if useMachine then evalCompiled env (simplify e) else eval env e
```

`evaluate` elige el camino: directo, con `eval`, o dando el rodeo completo de simplificar, compilar y ejecutar. Es la función que usará el programa.

## 13.7 `main`: el programa completo

### La capa de `IO`

Toda la biblioteca es pura. Falta la capa que habla con el mundo, y será fina. `Main.lean` empieza así:

```lean
import Calculadora
open Evaluator
```

El estado del programa es el entorno: las variables asignadas hasta el momento. Una acción atiende una línea y produce el entorno que queda después de ella:

```lean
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
```

Es el `processLine` de la sección 12.8 con más casos. Los dos tipos de error se consumen con `match`, y cada uno llega al usuario con su mensaje, por la salida de errores. Solo una rama cambia el entorno: la asignación que ha ido bien. Una línea con un error deja las variables como estaban.

El bucle es también el de entonces, una función recursiva con el estado como argumento:

```lean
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
```

A un programa así se le llama *bucle de lectura y evaluación* (read-eval-print loop, REPL): lee una línea, la evalúa, escribe el resultado y vuelve a empezar. Este segundo `partial` no necesita disculpa, como no la necesitaba en el capítulo 12: el bucle dura lo que el usuario quiera. `main` mira sus argumentos. Sin ninguno, la calculadora usa `eval`. Con `--pila`, usa la máquina.

### Construir y ejecutar

Desde la carpeta del proyecto:

```bash
lake build
```

```text
info: Calculadora: no previous manifest, creating one from scratch
info: toolchain not updated; already up-to-date
✔ [2/17] Built Calculadora.Expr (364ms)
✔ [4/17] Built Calculadora.Machine (321ms)
✔ [6/17] Built Calculadora.Expr:c.o (260ms)
✔ [7/17] Built Calculadora.Parser (476ms)
✔ [9/17] Built Calculadora.Machine:c.o (223ms)
✔ [10/17] Built Calculadora (188ms)
✔ [12/17] Built Calculadora:c.o (52ms)
✔ [13/17] Built Main (228ms)
✔ [15/17] Built Calculadora.Parser:c.o (383ms)
✔ [16/17] Built Main:c.o (151ms)
✔ [17/17] Built calculadora:exe (501ms)
Build completed successfully (17 jobs).
```

Lake compila los módulos en un orden compatible con sus `import`, y `Calculadora.Parser` y `Calculadora.Machine`, que no dependen uno de otro, pueden compilarse a la vez. Si lanzas `lake exe calculadora` sin más, el programa espera tus líneas y responde a cada una; termina con Ctrl+D (en Windows, Ctrl+Z e Intro). Para una sesión que se pueda repetir, guarda las líneas en un archivo `sesion.txt`:

```text
x = 3 + 4
x * 2

y = (x - 1) / 2
x / (y - 3)
z + 1
2 * (3 +
7 $ 2
-7 / 2
(0 - 7) / 2
x = x + 1
x
```

```bash
lake exe calculadora < sesion.txt
```

```text
x = 7
14
y = 3
error: división entre cero
error: la variable «z» no está definida
error de sintaxis: la expresión está incompleta
error de sintaxis: carácter «$» no válido en la columna 3
error de sintaxis: esperaba un número, una variable o «(», y encuentro «-»
-4
x = 8
8
```

Hay una respuesta por cada línea que no está en blanco. Los cinco errores no interrumpen nada: la calculadora los explica y sigue, y las variables conservan sus valores. La penúltima orden lee `x` y la reasigna, y el entorno nuevo tapa el valor anterior.

Ahora, la misma sesión por el otro camino:

```bash
lake exe calculadora --pila < sesion.txt
```

La salida es idéntica, carácter por carácter. Cada expresión ha sido simplificada, compilada y ejecutada en la máquina, y el usuario no puede notarlo.

Para ejecutar la copia de este libro, entra en `codigo/cap13-calculadora` y usa las mismas órdenes. El ejecutable de `codigo/Cap13Main.lean` se llama `cap13` y se lanza desde `codigo` con `lake -q exe cap13 < cap13-sesion.txt`; la opción `-q` hace callar a Lake, que de otro modo repetiría antes la salida de todos los `#eval` de `Cap13.lean`.

## 13.8 Qué querríamos demostrar

### Cinco propiedades

Que las dos sesiones coincidan no es casualidad, o eso esperamos. A lo largo del capítulo hemos ido dejando afirmaciones parecidas, sobre *todas* las expresiones. Reunámoslas, enunciadas con cuidado.

1. **`simplify` preserva el significado.** Para todo entorno `env` y toda expresión `e`, `eval env (simplify e)` es igual a `eval env e`: el mismo valor, o el mismo error.
2. **El compilador es correcto.** Para todo entorno `env`, toda expresión `e` y toda pila `stack`: si `eval env e` es `.ok v`, entonces `run env (compile e) stack` es `.ok (v :: stack)`; y si `eval env e` es un error, `run env (compile e) stack` es ese mismo error.
3. **Los dos caminos coinciden.** Para todo `env` y toda `e`, `evalCompiled env e` es igual a `eval env e`. Junto con la propiedad 1, también coinciden `evaluate true env e` y `evaluate false env e`.
4. **`eval` nunca devuelve `stackUnderflow`.** Junto con la propiedad 2, dice que el código que sale de `compile` jamás deja a la máquina sin operandos.
5. **`eval` refina a `evalOrZero`.** Si `eval env e` es `.ok v`, entonces `evalOrZero env e` es `v`.

Fíjate en la forma de la segunda. Habla de una pila cualquiera, no de la pila vacía, aunque el programa solo usa la vacía. Es la idea de la sección 13.6, que el código de una expresión «deja su valor en la cima de la pila y no toca lo que había debajo», dicha con precisión. La tercera, que es la que le importa al usuario, saldrá de ella como caso particular. El capítulo 24 explicará por qué hay que demostrar la versión general para obtener la particular.

### Comprobar no es demostrar

De momento, lo que sabemos hacer con una propiedad es probarla con ejemplos. Preparemos unos cuantos, y una función que compare dos resultados, porque `Except` no trae instancia de `BEq`:

```lean
def sameResult (r s : Except EvalError Int) : Bool :=
  match r, s with
  | .ok a, .ok b => a == b
  | .error first, .error second => first == second
  | _, _ => false

def sampleTexts : List String :=
  ["1 + x * 3", "(x - y) * (x + y)", "x / (y - 2)", "2 * 3 + 0 * z",
   "1 * (x + 0) - 7 / 2", "z / 0", "(1 / 0) * 0", "x - x", "((x))", "10 - 4 - 3"]

def holdsForSamples (property : Expr → Bool) : Bool :=
  sampleTexts.all fun text =>
    match parse text with
    | .ok e => property e
    | .error _ => false
```

`holdsForSamples` recibe una propiedad, como función de `Expr` en `Bool`, y dice si la cumplen las diez expresiones de muestra, entre las que hay divisiones entre cero y una variable sin valor, `z`. (Cuando el último argumento de una función es un `fun`, los paréntesis que lo rodearían se pueden omitir.) Las cinco propiedades, en el entorno `sampleEnv`:

```lean
#eval holdsForSamples fun e => sameResult (eval sampleEnv (simplify e)) (eval sampleEnv e)
-- true
#eval holdsForSamples fun e =>
  match run sampleEnv (compile e) [100, 200], eval sampleEnv e with
  | .ok stack, .ok value => stack == [value, 100, 200]
  | .error first, .error second => first == second
  | _, _ => false
-- true
#eval holdsForSamples fun e => sameResult (evalCompiled sampleEnv e) (eval sampleEnv e)
-- true
#eval holdsForSamples fun e => !sameResult (eval sampleEnv e) (.error .stackUnderflow)
-- true
#eval holdsForSamples fun e =>
  match eval sampleEnv e with
  | .ok value => evalOrZero sampleEnv e == value
  | .error _ => true
-- true
```

Cinco veces `true`. Es tranquilizador, y conviene medir cuánto. Hemos comprobado diez expresiones, en un entorno y, para la segunda propiedad, con una pila. Las propiedades hablan de todas las expresiones, que son infinitas, en todos los entornos y con todas las pilas. Ningún número de ejemplos cubre eso. El simplificador con la regla `e * 0` habría pasado cualquier batería de pruebas en la que nadie hubiera pensado en multiplicar por cero una expresión que falla (ejercicio 13.4).

Los ejemplos tienen otro límite: solo comprueban lo que se ha sabido enunciar. Dos conjeturas más:

```lean
#eval holdsForSamples fun e => simplify (simplify e) == simplify e
-- true
#eval holdsForSamples fun e =>
  match parse e.render with
  | .ok again => again == e
  | .error _ => false
-- true
```

La primera dice que simplificar dos veces no mejora lo que se consigue con una. No sabemos si es verdad siempre; los ejemplos dicen que podría serlo. La segunda dice que escribir un árbol con `render` y volver a analizarlo devuelve el mismo árbol, y es *falsa*, aunque las muestras la cumplan:

```lean
#eval parse (Expr.num (-3)).render
-- Except.error (Evaluator.ParseError.unexpectedToken (Evaluator.Token.minus))
```

Un árbol puede contener el número `-3`, y nuestro analizador no entiende el texto `-3`. La propiedad necesita hipótesis: que el árbol no tenga literales negativos y que cada variable tenga un nombre que el léxico lea como un identificador (una letra seguida de letras o cifras; `Expr.var "2"` se escribe `2` y vuelve como un número). Nadie se habría dado cuenta mirando las muestras, porque todas salen del analizador; y no es un caso teórico, porque el simplificador fabrica literales negativos: `showSimplified "x * (1 - 2)"` da `"(x * -1)"`, que no se puede volver a analizar. Enunciar bien es la mitad del trabajo de verificar, y a veces es la mitad difícil.

### El puente

Las cinco propiedades son proposiciones. La Parte I enseñó a leer una proposición como un tipo y una demostración como un programa de ese tipo, y la Parte II, que ahora termina, ha enseñado a escribir programas en Lean. Juntar las dos cosas es el resto del libro.

Podemos adelantar la forma que tendrá. «Para toda expresión `e`, …» se demostrará con una función que recibe una expresión `e` y devuelve una prueba de lo que se afirma de *esa* `e`. La función hará recursión estructural sobre `e`, con un caso por constructor y una llamada por cada hijo, como `eval`, `simplify` y `compile`: es la lectura de la recursión estructural como inducción de la sección 9.6. Por eso importaba que esas funciones fueran totales, transparentes y estructurales: la demostración seguirá sus pasos.

> **Intuición (lo que falta para demostrar).** Nos faltan tres cosas. Un tipo cuyos habitantes sean las pruebas de «estas dos expresiones son iguales»: es la igualdad, que llegará en el capítulo 18, tras las conectivas del 14 y los cuantificadores del 16 y el 17. Una manera cómoda de construir pruebas largas: las tácticas de la Parte IV. Y la inducción sobre tipos como `Expr`, en el capítulo 22. Con todo ello, el capítulo 23 dará una segunda definición de lo que vale una expresión y probará que `eval` coincide con ella, y el capítulo 24 demostrará las propiedades 1, 2 y 3 sobre el código de este capítulo, sin cambiarle una línea.

Y quedará fuera lo que hemos dejado fuera a sabiendas: el analizador sintáctico, por `partial`, y `main`, por `IO`. Un programa verificado casi nunca lo está entero. Tiene un núcleo sobre el que hay teoremas y una periferia en la que se confía por otros medios, y diseñar bien es en buena parte conseguir que el núcleo contenga lo que importa.

## Ejercicios

Las plantillas están en `codigo/Cap13_Ejercicios.lean` y las soluciones, en [F-soluciones-13.md](F-soluciones-13.md) y en `codigo/Cap13_Soluciones.lean`. El archivo de plantillas importa `Cap13`, así que tienes a mano todas las definiciones del capítulo; ejecútalo con `lake -q lean Cap13_Ejercicios.lean` desde la carpeta `codigo` (sin `-q`, Lake repite antes la salida de los `#eval` de `Cap13.lean`). Cada `sorry` es un hueco, y las órdenes `#eval` de comprobación van comentadas hasta que lo rellenes. El ejercicio 13.8 se hace en el proyecto `Calculadora`.

**Ejercicio 13.1 (★).** Predice la respuesta de Lean a cada una de estas diez órdenes, y compruébalo.

```lean
#eval showParse "2 * 3 + 4"
#eval showParse "2 * (3 + 4)"
#eval showParse "8 / 4 / 2"
#eval showParse "a - b + c"
#eval showParse "2 + + 3"
#eval eval sampleEnv (.sub (.var "y") (.var "x"))
#eval eval sampleEnv (.div (.var "w") (.num 0))
#eval showSimplified "0 + (1 * x + 0)"
#eval showSimplified "(2 + 3) * (x - 0)"
#eval run sampleEnv [.push 2, .load "x", .sub, .push 3] []
```

**Ejercicio 13.2 (★).** Tres funciones estructurales sobre `Expr`: el número de nodos del árbol, la lista de las variables que aparecen (de izquierda a derecha, con repeticiones) y si contiene alguna división.

```lean
def Expr.size : Expr → Nat := sorry

def Expr.vars : Expr → List String := sorry

def Expr.hasDiv : Expr → Bool := sorry

-- #eval sample.size                                        -- 5
-- #eval sample.vars                                        -- ["x"]
-- #eval sample.hasDiv                                      -- false
-- #eval (parse "(x - y) / (x + 1)").map Expr.vars          -- Except.ok ["x", "y", "x"]
-- #eval (parse "(x - y) / (x + 1)").map Expr.hasDiv        -- Except.ok true
```

Después enuncia, como en la sección 13.8, dos propiedades: una que relacione `e.size` con la longitud de `compile e`, y otra que diga cuándo se puede asegurar, mirando solo `e.vars` y `e.hasDiv`, que `eval env e` no falla. Comprueba la primera con `holdsForSamples`.

**Ejercicio 13.3 (★★).** `Expr.render` pone todos los paréntesis. Escribe `Expr.pretty`, que ponga solo los necesarios para que el texto, analizado de nuevo, dé el mismo árbol. La función auxiliar recibe el *nivel* del lugar donde se va a escribir la expresión: 1 si allí cabe cualquier expresión, 2 si tiene que ser un término y 3 si tiene que ser un factor. Una suma escrita donde hace falta un término necesita paréntesis.

```lean
def Expr.prettyAt (level : Nat) : Expr → String := sorry

def Expr.pretty (e : Expr) : String := e.prettyAt 1

-- #eval sample.pretty                                      -- "1 + x * 3"
-- #eval (parse "(1 + x) * 3").map Expr.pretty              -- Except.ok "(1 + x) * 3"
-- #eval (parse "10 - (4 - 3)").map Expr.pretty             -- Except.ok "10 - (4 - 3)"
-- #eval (parse "(10 - 4) - 3").map Expr.pretty             -- Except.ok "10 - 4 - 3"
-- #eval holdsForSamples fun e =>
--   match parse e.pretty with
--   | .ok again => again == e
--   | .error _ => false
-- -- true
```

¿En qué nivel hay que escribir el operando izquierdo de una resta? ¿Y el derecho? Mira la gramática.

**Ejercicio 13.4 (★★).** Más simplificaciones, y una que no debe hacerse. Primero, las seguras: escribe `mkSubMore`, que además de plegar constantes convierta `e - 0` en `e`, y `mkDivMore`, que convierta `e / 1` en `e`. Con ellas, `simplifyMore`.

```lean
def mkSubMore (a b : Expr) : Expr := sorry

def mkDivMore (a b : Expr) : Expr := sorry

def simplifyMore : Expr → Expr := sorry

-- #eval (parse "(x - 0) / 1 + (8 - 3)").map (fun e => (simplifyMore e).render)
-- -- Except.ok "(x + 5)"
-- #eval holdsForSamples fun e => sameResult (eval sampleEnv (simplifyMore e)) (eval sampleEnv e)
-- -- true
```

Después, la insegura. Escribe `mkMulUnsafe`, que convierta en `0` cualquier producto con un operando igual al número cero, y `simplifyUnsafe`, que la use. Comprueba con `holdsForSamples` que la propiedad 1 falla para ella, y encuentra la muestra culpable. Por último, da una expresión y un entorno que muestren que tampoco son seguras `e - e → 0`, `0 / e → 0` ni `e / e → 1`.

```lean
def mkMulUnsafe (a b : Expr) : Expr := sorry

def simplifyUnsafe : Expr → Expr := sorry

-- #eval holdsForSamples fun e => sameResult (eval sampleEnv (simplifyUnsafe e)) (eval sampleEnv e)
-- -- false
```

**Ejercicio 13.5 (★★).** Variables locales. Este tipo es una versión reducida de `Expr` con una forma nueva: `letIn name value body` representa «sea `name` igual a `value` en `body`». Se evalúa `value`, y con su resultado como valor de `name` se evalúa `body`. Fuera de `body`, `name` vale lo que valiera antes.

```lean
inductive LetExpr where
  | num (value : Int)
  | var (name : String)
  | add (left right : LetExpr)
  | mul (left right : LetExpr)
  | letIn (name : String) (value body : LetExpr)
deriving Repr

def evalLet (env : Env) : LetExpr → Except EvalError Int := sorry

-- -- let a = 2 + 3 in a * a
-- #eval evalLet Env.empty (.letIn "a" (.add (.num 2) (.num 3)) (.mul (.var "a") (.var "a")))
-- -- Except.ok 25
-- -- (let a = 1 in a) + a
-- #eval evalLet Env.empty (.add (.letIn "a" (.num 1) (.var "a")) (.var "a"))
-- -- Except.error (Evaluator.EvalError.unboundVar "a")
```

Predice el valor de `let x = 1 in (let x = x + 1 in x * 10) + x` y el de `let a = z in 7` en el entorno vacío. ¿Sería seguro simplificar `let a = e in 7` a `7`?

**Ejercicio 13.6 (★★).** Diez muestras son pocas. Escribe `allExprs`, que devuelva todas las expresiones de profundidad a lo sumo `n` cuyas hojas estén en `leaves`: las de profundidad cero son las hojas, y las de profundidad `n + 1`, las de profundidad `n` más todas las operaciones entre dos de ellas. Puedes usar `Id.run do`, un array `let mut` y dos `for` anidados, como en la sección 12.6: es código de pruebas, y las reglas de la sección 13.1 no le afectan.

```lean
def leaves : List Expr := [.num 0, .num 1, .num 2, .var "x", .var "z"]

def allExprs : Nat → List Expr := sorry

-- #eval (allExprs 0).length    -- 5
-- #eval (allExprs 1).length    -- 105
-- #eval (allExprs 2).length    -- 44205
-- #eval (allExprs 2).all fun e => sameResult (eval sampleEnv (simplify e)) (eval sampleEnv e)
-- -- true
-- #eval (allExprs 2).all fun e => sameResult (evalCompiled sampleEnv e) (eval sampleEnv e)
-- -- true
```

Comprueba también la conjetura `simplify (simplify e) == simplify e` y, si hiciste el ejercicio 13.4, cuenta cuántas de las 44 205 expresiones delatan a `simplifyUnsafe`. ¿Qué sigue sin estar cubierto?

**Ejercicio 13.7 (★★★).** El menos de un solo operando, por todo el recorrido. El tipo `NegExpr` añade a `Expr` el constructor `neg`. Escribe su evaluador, su compilador y su analizador. No hace falta ningún token nuevo, porque `Token.minus` ya existe, ni ninguna instrucción nueva: `-e` se puede compilar como `0 - e`. En la gramática, el menos pertenece a los factores: `factor → "-" factor | NÚMERO | VARIABLE | "(" expr ")"`.

```lean
inductive NegExpr where
  | num (value : Int)
  | var (name : String)
  | neg (operand : NegExpr)
  | add (left right : NegExpr)
  | sub (left right : NegExpr)
  | mul (left right : NegExpr)
  | div (left right : NegExpr)
deriving Repr, BEq

def NegExpr.render : NegExpr → String
  | .num value => toString value
  | .var name => name
  | .neg operand => s!"(-{operand.render})"
  | .add left right => s!"({left.render} + {right.render})"
  | .sub left right => s!"({left.render} - {right.render})"
  | .mul left right => s!"({left.render} * {right.render})"
  | .div left right => s!"({left.render} / {right.render})"

def evalNeg (env : Env) : NegExpr → Except EvalError Int := sorry

def compileNeg : NegExpr → List Instr := sorry

-- Copia aquí el bloque `mutual` de la sección 13.5, cambia los nombres
-- (`parseNegExpr`, `parseNegFactor`…) y el tipo del árbol, y añade el caso nuevo.

def parseNeg (text : String) : Except ParseError NegExpr := sorry

-- def showParseNeg (text : String) : String :=
--   match parseNeg text with
--   | .ok e => e.render
--   | .error err => s!"error: {err}"
--
-- #eval showParseNeg "-x * 2"          -- "((-x) * 2)"
-- #eval showParseNeg "2 - -3"          -- "(2 - (-3))"
-- #eval showParseNeg "- - x"           -- "(-(-x))"
-- #eval showParseNeg "-(1 + 2) / y"    -- "((-(1 + 2)) / y)"
-- #eval (parseNeg "-x * 2 - -3").map (evalNeg sampleEnv)
-- -- Except.ok (Except.ok (-7))
-- #eval (parseNeg "-x * 2 - -3").map (fun e => run sampleEnv (compileNeg e) [])
-- -- Except.ok (Except.ok [-7])
```

Hay una solución mucho más corta: no tocar `Expr`, y hacer que el analizador de la sección 13.5 lea `-e` como `.sub (.num 0) e`. ¿Qué se gana y qué se pierde con ella? Piensa en `render` y en las cinco propiedades de la sección 13.8.

**Ejercicio 13.8 (★★★).** Un operador nuevo, en tu proyecto `Calculadora`: el resto de la división, `%`, con la precedencia de `*` y `/`, y con error de división entre cero cuando el divisor es cero. Empieza añadiendo el constructor `mod` a `Expr` y construye: los mensajes `Missing cases` de Lean te irán diciendo dónde falta una alternativa. Haz una lista de los lugares que has tocado, y señala los que el compilador no te pidió. Con un `sesion.txt` de tres líneas, `17 % 5`, `2 + 17 % 5 * 3` y `1 % (2 - 2)`, el resultado debe ser este, con y sin `--pila`:

```text
2
8
error: división entre cero
```

## Resumen

- Un programa que procesa un lenguaje es una cadena de etapas alrededor de un tipo central, el árbol de sintaxis: el texto se trocea en tokens, los tokens se organizan en un árbol, y el árbol se evalúa, se transforma o se compila.
- El árbol es un tipo inductivo recursivo, `Expr`, y las funciones sobre él tienen todas la misma forma: una alternativa por constructor y una llamada por hijo. El entorno, `Env`, es una función de nombres en valores opcionales.
- `eval` devuelve `Except EvalError Int`. El bloque `do` propaga los errores y fija, sin decirlo, el orden de evaluación: de izquierda a derecha, y gana el primer error.
- El analizador léxico es un autómata que consume un carácter por paso, y su recursión es estructural. El sintáctico es descendente recursivo: una función por regla de la gramática, las precedencias en los niveles y la asociatividad en el acumulador.
- El analizador sintáctico lleva `partial`, porque su recursión no es estructural y demostrar que termina pide tácticas. El precio es que es opaco: nada se podrá demostrar sobre él.
- Con errores de por medio, simplificaciones «evidentes» como `e * 0 → 0` son falsas. `simplify` solo pliega constantes y elimina sumas con cero y productos por uno.
- `compile` traduce una expresión a instrucciones de una máquina de pila, y `run` las ejecuta. La máquina comparte el tipo de errores con `eval` para que sus resultados se puedan comparar con una igualdad.
- Una propiedad comprobada con ejemplos no está demostrada, y una mal enunciada puede pasar todas las pruebas. Las propiedades 1, 2 y 3 se demostrarán en el capítulo 24, y la 5 será un ejercicio suyo; el capítulo 23 comparará `eval` con una definición por reglas. Para eso, `eval`, `simplify`, `compile` y `run` son totales, estructurales y sin `partial`.

## Conceptos introducidos

- Etapas de un procesador de lenguajes; analizador léxico (lexer), token, analizador sintáctico (parser); diseño por tipos; reglas para el código que se va a verificar (sección 13.1)
- Proyecto con varios módulos; archivo raíz de la biblioteca; un espacio de nombres repartido en varios archivos (sección 13.1)
- Árbol de sintaxis abstracta (AST); `Expr`, `sample`, `Expr.render` (sección 13.2)
- Entorno (environment); `Env` como función, `Env.empty`, `Env.set`, `sampleEnv`; `evalOrZero` (sección 13.2)
- `EvalError` (`divByZero`, `unboundVar`, `stackUnderflow`); `eval`; orden de evaluación y primer error (sección 13.3)
- `Token`, `ParseError`; `symbol?`, `Pending`, `lexStep`, `tokenizeFrom`, `tokenize`; el léxico como autómata; `Char.isAlpha`, `Char.isWhitespace`, `Except.map` (sección 13.4)
- Gramática, precedencia y asociatividad; análisis descendente recursivo (recursive descent); `parseExpr`, `parseTerm`, `parseFactor`, `parseAll`, `parse`, `showParse`; `let (a, b) ← …` (sección 13.5)
- `partial` en el analizador: por qué, y qué queda fuera de lo verificable; `deriving Inhabited` para `partial`; recursión por la izquierda (sección 13.5)
- `Command`, `parseCommand`, `parseLine` (sección 13.5)
- Plegado de constantes (constant folding); constructor inteligente (smart constructor); `mkAdd`, `mkSub`, `mkMul`, `mkDiv`, `simplify`; simplificaciones que no preservan los errores (sección 13.6)
- Máquina de pila (stack machine); notación postfija; `Instr`, `compile`, `step`, `run`, `evalCompiled`, `evaluate`; `String.intercalate` (sección 13.6)
- Bucle de lectura y evaluación (REPL); `processLine`, `loop`, `main` con `--pila`; `lake -q` (sección 13.7)
- Propiedades del evaluador, enunciadas; comprobar frente a demostrar; `sameResult`, `holdsForSamples`; `fun` como último argumento sin paréntesis; núcleo verificado y periferia (sección 13.8)
