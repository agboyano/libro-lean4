# Capítulo 1. Tipos habitados: la pregunta de Curry-Howard

> **Dónde estamos.** Empieza la Parte I, *Programas que son pruebas* (capítulos 1 a 5). Del mapa de la [introducción](00-introduccion.md), aquí se explica la idea de fondo, que un tipo puede leerse como un enunciado y un programa como su demostración, y se ve por qué Python y TypeScript incumplen las tres condiciones. No hay Lean todavía. Al terminarla sabrás qué es exactamente una demostración, qué es un programa «sin trampas» y por qué son la misma cosa.

## Objetivos de aprendizaje

Al terminar este capítulo sabrás:

- decir cuándo un tipo está habitado y cuándo está vacío, y contar los habitantes de tipos sencillos;
- escribir funciones genéricas en Python (sintaxis de la versión 3.12) y en TypeScript, y comprobarlas con mypy, pyright y tsc;
- leer la firma de una función genérica como un enunciado de lógica proposicional, y su implementación como un argumento a favor de ese enunciado;
- distinguir, entre varias firmas, las que tienen un habitante, las que tienen muchos y las que no tienen ninguno, y relacionarlo con las tablas de verdad;
- mostrar que una firma no tiene implementación con el argumento del tipo vacío, y explicar por qué $A \to B$ es la firma que un lenguaje no debe dejar implementar;
- señalar al menos dos maneras en que Python y TypeScript permiten «implementar» una firma que no debería tener implementación.

## Prerrequisitos

Este es el primer capítulo, así que solo usa lo que el [prefacio](00-prefacio.md) da por sabido:

- Python y TypeScript a nivel de usuario, incluidas las anotaciones de tipos sencillas (`x: int`, `s: string`);
- lógica proposicional: las conectivas «y» ($\land$), «implica» ($\to$) y las tablas de verdad;
- la noción matemática de función.

## Motivación: una función que casi se escribe sola

Imagina que alguien te pasa esta función de Python a medio escribir y te pide que la termines:

```python
def swap_int_str(p: tuple[int, str]) -> tuple[str, int]:
    return ("hola", 42)
```

Recibe un par formado por un entero y una cadena, y debe devolver un par formado por una cadena y un entero. Quien la empezó ha devuelto un valor cualquiera para que el verificador de tipos no proteste. La anotación `tuple[int, str]` es el tipo de las tuplas de dos componentes, la primera `int` y la segunda `str`.

El nombre sugiere que hay que intercambiar las componentes, pero el tipo no obliga a ello. `("hola", 42)` es una implementación correcta en lo que a tipos se refiere, y también lo son `(p[1], 0)`, `(p[1] + "!", p[0] * 2)` e infinitas más. El tipo dice muy poco sobre lo que hace la función.

Ahora mira esta otra versión, en la que los tipos concretos `int` y `str` se han sustituido por dos tipos cualesquiera, `A` y `B`:

```python
def swap[A, B](p: tuple[A, B]) -> tuple[B, A]:
    a, b = p
    return (b, a)
```

Los corchetes `[A, B]` que siguen al nombre declaran dos *parámetros de tipo*: la función vale para cualquier elección de `A` y de `B`. Enseguida veremos la sintaxis con detalle. Lo importante ahora es esto: intenta escribir un cuerpo distinto para `swap`.

No puedes devolver `("hola", 42)`, porque `A` y `B` podrían no ser `str` e `int`. No puedes fabricar un valor de tipo `B` de la nada, porque no sabes qué tipo es `B`: ni cuáles son sus valores, ni qué operaciones admite. El único valor de tipo `B` que tienes a mano es la segunda componente de `p`, y el único de tipo `A` es la primera. Para devolver un par `(B, A)` solo queda una opción: poner la segunda delante y la primera detrás.

Al hacer la función más general, el tipo ha pasado de no decir casi nada a determinar la implementación.

Lleva ahora la generalidad al extremo. Te piden una función con la firma `def impossible[A, B](a: A) -> B`: recibe un valor de un tipo cualquiera `A` y devuelve un valor de otro tipo cualquiera `B`. Intenta escribir el cuerpo. Tienes un `a`, que es un `A`, y te piden un `B`. Devolver `a` no sirve, porque `B` puede ser otro tipo. Devolver `0` o `"hola"` tampoco, porque `B` puede no ser ni `int` ni `str`. No hay nada que devolver.

Las dos firmas son igual de generales y corren suertes opuestas: `swap` admite una sola implementación, e `impossible`, ninguna. Esta segunda firma, $A \to B$, va a acompañarnos todo el capítulo, porque la manera en que un lenguaje la trata dice si sus tipos sirven para algo más que para programar. De momento plantea, con `swap`, dos preguntas que van a ocuparnos durante toda la Parte I:

1. Hay tipos para los que existe una implementación y tipos para los que no. ¿Qué distingue a unos de otros?
2. Cuando una función genérica como `swap` pasa el verificador de tipos, ¿qué hemos establecido exactamente, aparte de que «los tipos cuadran»?

La respuesta corta a la segunda pregunta es sorprendente: hemos demostrado un teorema de lógica. La respuesta larga es este libro.

## 1.1 Funciones genéricas y cómo comprobarlas

Antes de seguir conviene fijar la sintaxis y las herramientas, porque las usaremos en los cinco primeros capítulos.

### Parámetros de tipo en Python

La *firma* (signature) de una función es su primera línea sin el cuerpo: el nombre, los tipos de los argumentos y el tipo del resultado. Una *función genérica* (generic function) es una función cuya firma menciona tipos que no están fijados, sino que quien la llama puede elegir. Esos tipos sin fijar se llaman *parámetros de tipo* (type parameters) o *variables de tipo* (type variables). Desde Python 3.12 se declaran entre corchetes detrás del nombre de la función:

```python
def swap[A, B](p: tuple[A, B]) -> tuple[B, A]:
    a, b = p
    return (b, a)


print(swap((1, "uno")))  # ('uno', 1)
print(swap((True, 2.5)))  # (2.5, True)
```

En la primera llamada, `A` es `int` y `B` es `str`; en la segunda, `A` es `bool` y `B` es `float`. No hay que indicarlo: el verificador lo deduce de los argumentos.

Si has leído código Python anterior a la versión 3.12, habrás visto otra forma de escribir lo mismo, con `A = TypeVar("A")` declarado aparte, antes de la función. Significa lo mismo. En este libro usamos siempre la sintaxis de corchetes, que es más breve y deja claro a qué función pertenece cada parámetro.

### Parámetros de tipo en TypeScript

En TypeScript los parámetros de tipo van entre ángulos, y el tipo de las tuplas de dos componentes se escribe `[A, B]`:

```typescript
function swap<A, B>(p: [A, B]): [B, A] {
  const [a, b] = p;
  return [b, a];
}

console.log(swap([1, "uno"])); // [ 'uno', 1 ]
console.log(swap([true, 2.5])); // [ 2.5, true ]
```

Y esta es la versión con tipos concretos, la que casi no decía nada:

```typescript
function swapNumStr(p: [number, string]): [string, number] {
  return ["hola", 42];
}
```

### Los verificadores de tipos

Python no comprueba las anotaciones de tipos al ejecutar: son, para el intérprete, poco más que comentarios. Quien las comprueba es una herramienta aparte, un *verificador de tipos* (type checker), que analiza el código sin ejecutarlo. Usaremos dos, mypy y pyright, porque no siempre coinciden y es instructivo ver cuándo discrepan. TypeScript trae el suyo incorporado en el compilador, `tsc`.

Si guardas los ejemplos en `cap01.py` y `cap01.ts`, se comprueban así:

```bash
mypy --strict cap01.py
pyright cap01.py
tsc --strict --noEmit --target es2022 cap01.ts
```

La opción `--strict` de mypy y de `tsc` activa las comprobaciones más exigentes; sin ella, mypy deja pasar código sin anotar, y `tsc` anterior a la versión 6 también (desde la 6 el modo estricto es el valor por omisión, pero la opción no estorba). pyright se usa aquí con su configuración por omisión, que para los ejemplos anotados de este libro basta. En TypeScript, pon al principio del archivo la línea `export {};`: convierte el archivo en un módulo, de modo que sus nombres no choquen con los de otros archivos ni con los que el navegador define de antemano (sin ella, la función `length` de la sección 1.3 daría «Duplicate identifier»). Los archivos de `codigo/` ya la llevan. `--noEmit` le dice a `tsc` que solo compruebe, sin generar JavaScript. Los ejemplos de este capítulo se han comprobado con Python 3.13, mypy 2.3.1, pyright 1.1.414 y TypeScript 6.0.2; valen igualmente Python 3.12 y TypeScript 5.

Para ver que el verificador hace su trabajo, intentemos una implementación incorrecta de `swap`, que devuelve el par sin intercambiar:

```python
def swap_wrong[A, B](p: tuple[A, B]) -> tuple[B, A]:
    return p
```

mypy la rechaza:

```text
error: Incompatible return value type (got "tuple[A, B]", expected "tuple[B, A]")  [return-value]
```

Y lo mismo hace `tsc` con la versión equivalente:

```typescript
function swapWrong<A, B>(p: [A, B]): [B, A] {
  return p;
}
```

```text
error TS2322: Type '[A, B]' is not assignable to type '[B, A]'.
```

> **Advertencia (un parámetro de tipo no es «cualquier cosa»).** Un parámetro de tipo `A` no significa «cualquier cosa vale aquí». Significa «un tipo que no conozco, pero que es el mismo en todos los sitios donde aparece `A`». Por eso `swap_wrong` no pasa el verificador: para el verificador, `A` y `B` son dos tipos desconocidos y posiblemente distintos, y un valor de uno no sirve donde se espera el otro. El mensaje de `tsc` lo dice con todas las letras en casos como este: «`'B' could be instantiated with an arbitrary type which could be unrelated to 'A'`».

## 1.2 Tipos habitados y tipos vacíos

La primera pregunta de la motivación hablaba de tipos «para los que existe una implementación». Vamos a darle un nombre a esa idea, empezando por tipos más sencillos que los de las funciones.

Un tipo clasifica valores. Podemos preguntarnos, para cada tipo, cuántos valores tiene:

```python
flag: bool = True  # bool tiene dos habitantes: True y False
nothing: None = None  # None tiene exactamente un habitante
pair: tuple[bool, bool] = (True, False)  # cuatro habitantes
```

```typescript
const flag: boolean = true; // boolean tiene dos habitantes: true y false
const nothing: null = null; // null tiene exactamente un habitante
const pair: [boolean, boolean] = [true, false]; // cuatro habitantes
```

El tipo `bool` tiene dos valores. El tipo `None` de Python (y el tipo `null` de TypeScript) tiene uno solo. El tipo de los pares de booleanos tiene cuatro: `(True, True)`, `(True, False)`, `(False, True)` y `(False, False)`. Otros tipos, como `int` o `str`, tienen tantos que no merece la pena contarlos.

> **Definición (Habitante, tipo habitado).** Un *habitante* (inhabitant) de un tipo es un valor de ese tipo. Un tipo está *habitado* (inhabited) si tiene al menos un habitante.

Para lo que sigue, casi nunca importará cuántos habitantes tiene un tipo. Importará si tiene alguno o no tiene ninguno.

¿Puede un tipo no tener ninguno? Sí, y los dos lenguajes traen uno de fábrica. En Python se llama `Never` y se importa del módulo `typing`; en TypeScript se llama `never`.

> **Definición (Tipo vacío).** Un *tipo vacío* (empty type) es un tipo sin habitantes.

Que `Never` no tiene habitantes se nota en que el verificador rechaza cualquier valor que intentes darle a una variable de ese tipo. Este código es incorrecto:

```python
x: Never = 0
```

```text
error: Incompatible types in assignment (expression has type "int", variable has type "Never")  [assignment]
```

Y su equivalente en TypeScript:

```typescript
const x: never = 0;
```

```text
error TS2322: Type '0' is not assignable to type 'never'.
```

Da igual qué pongas a la derecha del `=`: ningún valor sirve.

Un tipo sin valores parece inútil, pero tiene un uso perfectamente razonable: anotar funciones que no devuelven nunca.

```python
def never_returns() -> Never:
    while True:
        pass
```

```typescript
function neverReturns(): never {
  while (true) {}
}
```

La anotación `-> Never` es una promesa: «esta función no llegará a devolver ningún valor». Es coherente, porque si devolviera algo, ese algo sería un habitante de `Never`, y no los hay. Quédate con este detalle, porque en la sección 1.5 volverá de una forma menos inocente.

> **Intuición.** Piensa en un tipo como en una caja con una etiqueta. Un tipo habitado es una caja en la que hay al menos un objeto. Un tipo vacío es una caja con etiqueta pero sin nada dentro: puedes hablar de ella, puedes pedir «una función que reciba algo de esa caja», pero nadie podrá entregarte nunca un objeto sacado de ahí.

### Los tipos de función también se habitan

Los tipos de función son tipos como los demás, y sus habitantes son funciones. En Python, el tipo de las funciones que reciben un `A` y devuelven un `B` se escribe `Callable[[A], B]`, con `Callable` importado de `collections.abc`; la lista interior contiene los tipos de los argumentos. En TypeScript se escribe `(a: A) => B`. En matemáticas, y en el resto de este libro cuando hablemos en general, se escribe $A \to B$.

Así, preguntar «¿se puede implementar una función con esta firma?» es lo mismo que preguntar «¿está habitado este tipo de función?». La función `swap` es un habitante del tipo $A \times B \to B \times A$, donde $A \times B$ es la notación matemática habitual para el tipo de los pares.

Hay un matiz que marca toda la diferencia. `swap_int_str` habita el tipo `tuple[int, str] -> tuple[str, int]`, que es un tipo concreto. En cambio `swap` es genérica: una única definición que funciona para todos los tipos `A` y `B` a la vez, sin saber nada de ellos. Cuando en este capítulo digamos que una firma genérica «está habitada», querremos decir eso: que existe una única función que sirve para cualquier elección de los parámetros de tipo.

## 1.3 Leer una firma como un enunciado

Vamos con la segunda pregunta: ¿qué hemos establecido cuando una función genérica pasa el verificador?

Vuelve a mirar la firma de `swap`, pero no la leas como programador. Léela así: donde ponga `tuple[A, B]`, di «$A$ y $B$»; donde esté la flecha de la función, di «implica».

$$A \land B \to B \land A$$

«Si se cumplen $A$ y $B$, entonces se cumplen $B$ y $A$». (Como es costumbre, $\land$ liga más que $\to$: la fórmula se lee $(A \land B) \to (B \land A)$.) Es una ley de la lógica proposicional, la conmutatividad de la conjunción, y es una *tautología*: su tabla de verdad da verdadero en todas las filas.

Ahora mira el cuerpo de la función y léelo también de otra manera:

```python
def swap[A, B](p: tuple[A, B]) -> tuple[B, A]:
    a, b = p
    return (b, a)
```

«Supongamos que tengo una justificación `p` de que se cumplen $A$ y $B$. De ella saco dos cosas: una justificación `a` de $A$ y una justificación `b` de $B$. Con ellas, en el otro orden, formo una justificación de que se cumplen $B$ y $A$.» Eso es, palabra por palabra, la demostración que escribirías en un examen de lógica. El programa *es* el argumento.

Probemos con otras dos firmas. La primera extrae la primera componente de un par:

```python
def first[A, B](p: tuple[A, B]) -> A:
    return p[0]
```

```typescript
function first<A, B>(p: [A, B]): A {
  return p[0];
}
```

Leída como enunciado: $A \land B \to A$. «Si se cumplen $A$ y $B$, se cumple $A$». Otra tautología.

La segunda devuelve lo que recibe:

```python
def identity[A](a: A) -> A:
    return a
```

```typescript
function identity<A>(a: A): A {
  return a;
}
```

Leída como enunciado: $A \to A$. «Si $A$, entonces $A$». La tautología más modesta de todas, con el programa más modesto de todos.

### Un ejemplo mayor: `compose`

El ejemplo anterior era casi trivial. Veamos uno donde el enunciado tiene algo más de contenido. La *composición* de dos funciones es la función que aplica primero una y después la otra:

```python
def compose[A, B, C](f: Callable[[A], B], g: Callable[[B], C]) -> Callable[[A], C]:
    def h(a: A) -> C:
        return g(f(a))

    return h
```

```typescript
function compose<A, B, C>(f: (a: A) => B, g: (b: B) => C): (a: A) => C {
  return (a) => g(f(a));
}
```

`compose` recibe dos funciones, `f` de `A` en `B` y `g` de `B` en `C`, y devuelve una función nueva de `A` en `C`. En Python la función devuelta se define dentro con `def`; en TypeScript, con una función flecha.

Se usa así:

```python
def length(s: str) -> int:
    return len(s)


def is_even(n: int) -> bool:
    return n % 2 == 0


has_even_length = compose(length, is_even)
print(has_even_length("hola"))  # True
print(has_even_length("adiós"))  # False
```

```typescript
function length(s: string): number {
  return s.length;
}

function isEven(n: number): boolean {
  return n % 2 === 0;
}

const hasEvenLength = compose(length, isEven);
console.log(hasEvenLength("hola")); // true
console.log(hasEvenLength("adiós")); // false
```

Ahora la lectura lógica. Una función con dos argumentos necesita los dos para producir su resultado, así que sus argumentos se leen unidos por «y»:

$$(A \to B) \land (B \to C) \to (A \to C)$$

«Si $A$ implica $B$, y $B$ implica $C$, entonces $A$ implica $C$». Es la transitividad de la implicación, la regla que usas cada vez que encadenas dos razonamientos.

Y el cuerpo vuelve a ser la demostración: «Supongamos que tengo una justificación `a` de $A$. Como $A$ implica $B$ (eso es `f`), obtengo una justificación de $B$: `f(a)`. Como $B$ implica $C$ (eso es `g`), obtengo una justificación de $C$: `g(f(a))`.»

Fíjate en qué papel juega aquí una función: `f`, de tipo $A \to B$, es algo que convierte cualquier justificación de $A$ en una justificación de $B$. Eso es precisamente lo que uno espera de una demostración de «$A$ implica $B$».

### El diccionario, por ahora

Reunamos lo que hemos usado:

| En el programa | En la lógica |
|---|---|
| un parámetro de tipo `A` | una proposición cualquiera $A$ |
| el tipo de los pares, `tuple[A, B]` o `[A, B]` | la conjunción $A \land B$ |
| el tipo de las funciones, `Callable[[A], B]` o `(a: A) => B` | la implicación $A \to B$ |
| una función de varios argumentos, `f(x: A, y: B) -> C` | la implicación $A \land B \to C$ |
| una firma genérica | un enunciado |
| una implementación que pasa el verificador | una demostración del enunciado |
| el tipo está habitado | el enunciado tiene demostración |

> **Nuevo concepto (Firma como enunciado).** La firma de una función genérica se puede leer como un enunciado lógico, y cada implementación de esa firma, como un argumento que lo justifica. Los valores de un tipo desempeñan el papel de justificaciones, o *evidencia*, de la proposición correspondiente.

Es importante ser honrados sobre el estado de esta idea. De momento es una **analogía**: hemos observado un parecido en cuatro ejemplos, con un diccionario al que le faltan filas (¿y la disyunción?, ¿y la negación?, ¿y lo falso?) y sin haber dicho con precisión ni qué es una demostración ni qué programas están permitidos. Los capítulos 2 y 3 dan esas dos definiciones, y el [capítulo 4](04-la-correspondencia.md) muestra que, una vez dadas, el parecido es una coincidencia exacta, regla por regla. Ese resultado es la correspondencia de Curry-Howard.

## 1.4 Tres firmas: un habitante, muchos, ninguno

Si las firmas son enunciados, cabe esperar que haya firmas «verdaderas» y firmas «falsas». Veámoslo con tres casos.

### Varios habitantes

Empecemos por una firma que admite más de una implementación:

```python
# Varios habitantes: A y A implica A.
def pick_left[A](x: A, y: A) -> A:
    return x


def pick_right[A](x: A, y: A) -> A:
    return y
```

```typescript
// Varios habitantes: A y A implica A.
function pickLeft<A>(x: A, y: A): A {
  return x;
}

function pickRight<A>(x: A, y: A): A {
  return y;
}
```

El enunciado es $A \land A \to A$, y las dos funciones son dos argumentos distintos a su favor: «$A$ se cumple porque es lo primero que me has dado» y «$A$ se cumple porque es lo segundo que me has dado». Una proposición puede tener varias demostraciones, igual que un tipo puede tener varios habitantes.

Hay firmas con infinitos habitantes. Esta recibe una función de `A` en `A` y un valor de `A`:

```python
# Infinitos habitantes: (A -> A) y A implica A.
def zero_times[A](f: Callable[[A], A], a: A) -> A:
    return a


def once[A](f: Callable[[A], A], a: A) -> A:
    return f(a)


def twice[A](f: Callable[[A], A], a: A) -> A:
    return f(f(a))
```

```typescript
// Infinitos habitantes: (A -> A) y A implica A.
function zeroTimes<A>(f: (a: A) => A, a: A): A {
  return a;
}

function once<A>(f: (a: A) => A, a: A): A {
  return f(a);
}

function twice<A>(f: (a: A) => A, a: A): A {
  return f(f(a));
}
```

Se puede aplicar `f` ninguna vez, una, dos, tres… Cada número de veces da una función distinta, y todas tienen la misma firma. El enunciado, $(A \to A) \land A \to A$, es una tautología bastante sosa; lo interesante es que tenga tantas demostraciones diferentes. El ejercicio 1.8 vuelve sobre ello.

### Ningún habitante

Vuelve a la firma de la motivación, la más sencilla de las que no se pueden implementar:

$$A \to B$$

«Si $A$, entonces $B$», para dos proposiciones cualesquiera: de cualquier cosa se seguiría cualquier otra. No es una tautología: cuando $A$ es verdadera y $B$ es falsa, $A \to B$ es falsa.

En TypeScript, el único cuerpo que a uno se le ocurre es devolver lo recibido, y es incorrecto:

```typescript
function impossible<A, B>(a: A): B {
  return a;
}
```

```text
error TS2322: Type 'A' is not assignable to type 'B'.
  'B' could be instantiated with an arbitrary type which could be unrelated to 'A'.
```

En Python no se llega ni a eso. mypy rechaza *la firma* `def impossible[A, B](a: A) -> B`, antes de mirar el cuerpo: «`A function returning TypeVar should receive at least one argument containing the same TypeVar`». Sospecha de toda función que promete devolver un tipo del que no ha recibido nada. pyright avisa, sin llegar a dar error, de algo parecido: «`TypeVar "B" appears only once in generic function signature`» (y lo mismo para `A`): una variable de tipo que aparece una sola vez no relaciona nada con nada.

La intuición dice que no hay de dónde sacar un `B`: no nos dan ninguno, y de `B` no sabemos nada. Pero una intuición no es un argumento, y aquí hay uno que no deja escapatoria. Una función genérica es una sola definición que vale para *todas* las elecciones de `A` y de `B` (sección 1.2). Elijamos la peor: para `B`, el tipo vacío `never`; para `A`, un tipo habitado, como `null`. Si `impossible` existiera y devolviera un resultado para cualquier argumento, la llamada `impossible<null, never>(null)`, en la que los ángulos fijan a mano los dos parámetros de tipo, devolvería un valor de tipo `never`. No hay ninguno. Luego `impossible` no existe.

Fíjate en qué tipos hemos elegido: uno habitado para $A$ y uno vacío para $B$. Es la fila de la tabla de verdad que hacía falso el enunciado, $A$ verdadera y $B$ falsa, leída con tipos.

> **Nuevo concepto (El argumento del tipo vacío).** Para mostrar que una firma genérica no tiene ninguna implementación que devuelva siempre un resultado, basta encontrar una elección de sus parámetros de tipo con la que esa implementación entregaría un habitante de un tipo vacío. La fila de la tabla de verdad que hace falso el enunciado dice qué elegir: un tipo habitado para cada letra verdadera y un tipo vacío para cada letra falsa.

Probémoslo con una firma de aspecto más inocente:

$$(A \to B) \to (B \to A)$$

«Si $A$ implica $B$, entonces $B$ implica $A$». Como enunciado lógico, es un error de razonamiento con nombre propio, la *falacia de la conversa*: de «si llueve, la calle está mojada» no se sigue «si la calle está mojada, llueve». No es una tautología: cuando $A$ es falsa y $B$ es verdadera, $A \to B$ es verdadera pero $B \to A$ es falsa.

¿Qué ocurre si intentamos programarla? Tenemos una función `f` de `A` en `B` y debemos devolver una función de `B` en `A`. Dentro de esa función dispondremos de un `b` de tipo `B` y tendremos que devolver un `A`. El siguiente intento es incorrecto:

```python
def converse[A, B](f: Callable[[A], B]) -> Callable[[B], A]:
    def g(b: B) -> A:
        return b

    return g
```

```text
error: Incompatible return value type (got "B", expected "A")  [return-value]
```

Natural: `b` es un `B`, no un `A`. ¿Y usando `f`? Este segundo intento también es incorrecto:

```python
def converse[A, B](f: Callable[[A], B]) -> Callable[[B], A]:
    def g(b: B) -> A:
        return f(b)

    return g
```

```text
error: Incompatible return value type (got "B", expected "A")  [return-value]
error: Argument 1 has incompatible type "B"; expected "A"  [arg-type]
```

Dos errores a la vez: `f` espera un `A` y le damos un `B`, y además devuelve un `B` cuando necesitamos un `A`. La función `f` va en la dirección contraria a la que nos haría falta.

En TypeScript sucede lo mismo. Ambos intentos son incorrectos:

```typescript
function converse<A, B>(f: (a: A) => B): (b: B) => A {
  return (b) => b;
}
```

```text
error TS2322: Type 'B' is not assignable to type 'A'.
  'A' could be instantiated with an arbitrary type which could be unrelated to 'B'.
```

```typescript
function converse<A, B>(f: (a: A) => B): (b: B) => A {
  return (b) => f(b);
}
```

```text
error TS2322: Type 'B' is not assignable to type 'A'.
error TS2345: Argument of type 'B' is not assignable to parameter of type 'A'.
```

No es falta de ingenio. Para devolver un `A` hay que tener un `A`, y aquí no hay de dónde sacarlo: no nos dan ninguno, y la única herramienta disponible, `f`, consume valores de `A` en lugar de producirlos.

El argumento del tipo vacío lo confirma. La fila que hacía falso el enunciado tiene $A$ falsa y $B$ verdadera, así que elegimos `A = Never` y `B = None`. Para esos tipos sí hay una función de `A` en `B`, y no hace ninguna trampa:

```python
def to_none(x: Never) -> None:
    return None
```

`to_none` devuelve `None` para cualquier argumento que reciba. No recibirá ninguno, porque no hay valores de tipo `Never`, pero eso no le quita honradez. Si `converse` existiera, `converse(to_none)` sería una función de `None` en `Never`, y `converse(to_none)(None)`, un valor de tipo `Never`. Tampoco esta firma tiene ninguna implementación como las que hemos escrito hasta ahora: funciones que, para cualquier argumento, devuelven un resultado.

### Qué distingue a unas firmas de otras

Tenemos, pues, firmas habitadas que resultan ser tautologías ($A \land B \to B \land A$, la transitividad) y dos firmas sin habitantes que no lo son ($A \to B$ y la conversa). La relación es general en un sentido, y conviene enunciarla con cuidado.

> **Proposición (enunciada sin demostración).** Tomemos una firma genérica construida solo con parámetros de tipo, pares y funciones. Si existe una función que la implementa y que, para cualquier argumento, termina y devuelve un resultado, sin usar ninguna de las vías de escape de las que hablaremos en la sección 1.5 (y cuya lista completa tendrá que esperar al capítulo 4), entonces el enunciado correspondiente es una tautología.

De momento es una afirmación que te pido que aceptes; el [capítulo 4](04-la-correspondencia.md) la enuncia con precisión y la demuestra, para un lenguaje sin esas vías de escape. Pero los dos ejemplos anteriores enseñan por qué cabe esperarla. Si el enunciado no es una tautología, alguna fila de su tabla de verdad lo hace falso, y esa fila dice con qué tipos una implementación honrada tendría que entregar un habitante de un tipo que no tiene ninguno. De ahí sale un método útil: **si el enunciado no es una tautología, no pierdas el tiempo buscando la implementación**. Basta con encontrar la fila que lo hace falso.

¿Y al revés? ¿Toda tautología tiene un programa que la habita? Sería lo natural, y la respuesta es que no. Hay tautologías perfectamente respetables, con su tabla de verdad llena de «verdadero», para las que no existe ningún programa de este tipo. La más famosa es «$A$ o no $A$». Para verlo necesitamos filas del diccionario que aún no tenemos (la disyunción y la negación), así que queda pendiente para el [capítulo 5](05-intuicionista-y-clasica.md). Lo adelanto aquí porque es la primera pista de algo importante: la lógica que hablan los programas no es exactamente la de las tablas de verdad. Es una lógica algo más exigente, en la que afirmar algo obliga a aportar la evidencia.

> **Para profundizar (genérico, total, paramétrico).** En este capítulo se cruzan tres propiedades que conviene no confundir.
>
> - *Genérico*: el código se escribe una vez y sirve para muchos tipos.
> - *Total*: la función termina y devuelve un resultado para cualquier argumento. La sección 1.5 vuelve sobre la palabra.
> - *Paramétrico*: el código no puede averiguar qué tipos le han tocado, y por eso se comporta igual con todos. La propiedad se llama *parametricidad* (parametricity).
>
> | Propiedad de una función genérica | Qué permite concluir de su firma |
> |---|---|
> | Es total, y el verificador ha comprobado su cuerpo una sola vez, para unos `A` y `B` desconocidos | Que la firma está habitada: el enunciado tiene una demostración |
> | Además es paramétrica | *Cómo* se comporta: `identity` es la única implementación de $A \to A$, y `swap`, la única de la suya |
>
> La lectura lógica solo necesita la primera fila, y el argumento del tipo vacío no usa nada más. La segunda fila es la que respalda lo que dijimos en la motivación, que `swap` admite una sola implementación, y Python y TypeScript no la garantizan, porque permiten preguntar a un valor por su tipo:
>
> ```python
> def pick_by_type[A](x: A, y: A) -> A:
>     if isinstance(x, int):
>         return x
>     return y
> ```
>
> Pasa el verificador, y no es ni `pick_left` ni `pick_right`: con dos enteros devuelve el primero, y con dos cadenas, el segundo. Otros lenguajes se alejan más. Las plantillas (templates) de C++ son genéricas, pero el compilador comprueba por separado, para cada tipo concreto con el que se usan, todo lo que en el cuerpo depende de ese tipo, y el cuerpo puede consultarlo y hacer una cosa distinta en cada caso. Allí no se cumple ninguna de las dos filas, y la firma de una plantilla dice muy poco de lo que hace. En este libro no necesitaremos la parametricidad: a partir de aquí nos importará si un tipo tiene habitantes, no cuántos.

## 1.5 Primera señal de alarma

La proposición anterior llevaba una condición sospechosa: «sin usar ninguna de las vías de escape de las que hablaremos en la sección 1.5». Ha llegado el momento de verlas, porque sin esa condición es falsa.

Dijimos que la conversa no se puede implementar. Sin embargo, mypy, pyright y tsc aceptan sin una sola queja el código siguiente:

```python
def converse_raise[A, B](f: Callable[[A], B]) -> Callable[[B], A]:
    raise RuntimeError("no sé construir la función inversa")
```

```typescript
function converseThrow<A, B>(f: (a: A) => B): (b: B) => A {
  throw new Error("no sé construir la función inversa");
}
```

La función promete devolver un `Callable[[B], A]` y no devuelve nada: lanza una excepción. El verificador lo da por bueno porque una instrucción que lanza una excepción nunca llega a devolver un valor, así que no hay ningún valor devuelto cuyo tipo pudiera estar mal.

Hay una segunda manera, todavía más descarada:

```python
def converse_loop[A, B](f: Callable[[A], B]) -> Callable[[B], A]:
    return converse_loop(f)
```

```typescript
function converseLoop<A, B>(f: (a: A) => B): (b: B) => A {
  return converseLoop(f);
}
```

¿De dónde saco una función de `B` en `A`? Me llamo a mí misma, que según mi propia firma devuelvo justo eso. Los tipos cuadran a la perfección. La función, claro, no termina nunca (en la práctica agota la pila de llamadas), y por tanto tampoco entrega jamás el valor prometido.

Si leemos estos programas con el diccionario de la sección 1.3, las «demostraciones» que resultan son estas:

- `converse_raise`: «La conversa es cierta porque… me niego a continuar».
- `converse_loop`: «La conversa es cierta porque la conversa es cierta». Un razonamiento circular.

Nadie aceptaría esos argumentos, y sin embargo los verificadores aceptan los programas. Peor aún: los dos trucos no dependen en nada de la firma. Con `raise` o con una llamada recursiva a uno mismo se puede «implementar» *cualquier* firma, es decir, «demostrar» cualquier enunciado, verdadero o falso.

### La firma que lo implementa todo

Los dos trucos sirven igual para la firma de la motivación:

```typescript
function impossibleThrow<A, B>(a: A): B {
  throw new Error("no sé fabricar un B");
}
```

Y quien tiene esta función no necesita ningún otro truco. Para «implementar» una firma cualquiera le basta con pasarle lo que tenga a mano y dejar que el verificador elija el tipo del resultado:

```typescript
function converseFromImpossible<A, B>(f: (a: A) => B): (b: B) => A {
  return impossibleThrow(f);
}
```

`tsc` lo acepta: como resultado de `impossibleThrow` toma el tipo que hace falta devolver, y lo mismo haría con cualquier otro. También con el vacío: la llamada `impossibleThrow<null, never>(null)`, la que en la sección 1.4 mostraba que `impossible` no podía existir, pasa el verificador con el tipo `never`.

> **Nuevo concepto (La firma que no debe tener habitantes).** $A \to B$ es la piedra de toque de un lenguaje que quiera leerse como una lógica. Si esa firma tiene una implementación, todas la tienen, y que un programa pase el verificador deja de decir nada sobre su tipo. Un lenguaje solo sirve para demostrar si en él `impossible` no se puede escribir.

Python y TypeScript no pasan la prueba. Compara ahora con `never_returns`, de la sección 1.2. Aquella función tampoco devolvía nunca, pero lo declaraba en su tipo: `-> Never`. Las de esta sección hacen lo mismo y lo ocultan tras un tipo de retorno que parece prometer un valor. Los dos lenguajes permiten que cualquier función, sea cual sea su tipo, se comporte como si su tipo de retorno fuera vacío.

Hay más agujeros, que examinaremos uno por uno en el [capítulo 4](04-la-correspondencia.md): el tipo `Any` de Python y `any` de TypeScript, que desactivan la comprobación; las conversiones forzadas de tipo; los valores `None`, `null` y `undefined` colándose donde no se esperan; y los comentarios que mandan callar al verificador. El ejercicio 1.7 te invita a encontrar alguno por tu cuenta.

> **Advertencia (qué garantiza un verificador de tipos).** En Python y TypeScript, que una función pase el verificador con la firma `X -> Y` garantiza esto: *si* la función devuelve un valor, y nadie ha usado ninguna de las vías de escape, ese valor es de tipo `Y`. No garantiza que la función devuelva algo. Para programar suele bastar. Para demostrar teoremas no basta en absoluto: una lógica en la que todo se puede demostrar no sirve para nada.

¿Significa esto que la idea de «programas como demostraciones» es un juego de palabras? No. Significa que para tomársela en serio hace falta un lenguaje más estricto, en el que:

- toda función termine, para cualquier argumento;
- toda función devuelva un resultado en todos los casos, sin excepciones ni casos olvidados;
- no haya manera de desactivar el verificador.

Un lenguaje así se llama *total*, y definiremos el término con precisión más adelante. En un lenguaje total, que un programa tenga un tipo sí garantiza que ese tipo está habitado, `impossible` no se puede escribir, y la lectura lógica deja de ser una analogía. Lean es un lenguaje de ese tipo en todo lo que cuenta como demostración (las pocas salidas que ofrece para programar, que veremos en la Parte II, quedan marcadas y no sirven para demostrar nada), y buena parte de sus decisiones de diseño, que irás conociendo a partir de la Parte II, existen exactamente para cerrar los agujeros de esta sección.

Mientras tanto, durante la Parte I seguiremos usando Python y TypeScript bajo un pacto de caballeros: **no hacer trampas**. Nada de excepciones, nada de recursión que no termine, nada de vías de escape. Con ese pacto, lo que diremos será correcto; y cuando haga falta romperlo para enseñar algo, lo avisaremos.

## 1.6 Qué viene ahora

Hemos encontrado una analogía prometedora y dos problemas. El primero: no hemos dicho qué es exactamente una demostración. Hemos apelado a las tablas de verdad, pero una tabla de verdad dice *que* algo es verdadero, no *por qué*; no es un argumento que se pueda comparar con un programa. El segundo: no hemos dicho qué es exactamente un programa «sin trampas».

El resto de la Parte I resuelve ambos:

- El [capítulo 2](02-deduccion-natural.md) define con precisión qué es una demostración en lógica proposicional, mediante un sistema de reglas llamado deducción natural. No aparece ni una línea de código.
- El [capítulo 3](03-calculo-lambda.md) define con precisión un lenguaje de programación minúsculo en el que no caben trampas: el cálculo lambda con tipos simples.
- El [capítulo 4](04-la-correspondencia.md) pone los dos sistemas uno junto al otro y muestra que son el mismo. Ahí completaremos el diccionario, volveremos sobre las trampas y veremos el primer fragmento de Lean.
- El [capítulo 5](05-intuicionista-y-clasica.md) explica el cabo suelto de la sección 1.4: por qué hay tautologías sin programa, y qué lógica es entonces la que corresponde a los programas.

### Un poco de historia

La idea que has visto en este capítulo no nació de la programación, sino de la lógica, y tardó décadas en tomar forma. A principios del siglo XX, el matemático L. E. J. Brouwer defendió que demostrar una afirmación matemática es *construir* algo, y sus continuadores Arend Heyting y Andréi Kolmogórov precisaron qué hay que construir para cada conectiva lógica; es lo que hoy se llama interpretación BHK, por sus iniciales, y la veremos en el capítulo 2. En los años treinta, Gerhard Gentzen formuló la deducción natural, y Alonzo Church, el cálculo lambda. Haskell Curry observó en 1934, y con más detalle en 1958, que los tipos de ciertas funciones elementales coincidían con axiomas de la lógica. William Howard completó el cuadro en 1969, en unas notas que circularon en fotocopias durante once años antes de publicarse: las demostraciones de Gentzen y los programas de Church eran la misma cosa, y simplificar una demostración era ejecutar un programa. De los apellidos de los dos últimos viene el nombre de la correspondencia.

## Ejercicios

Las plantillas de los ejercicios de programación están en `codigo/cap01_ejercicios.py` y `codigo/cap01_ejercicios.ts`, y las soluciones, en [F-soluciones-01.md](F-soluciones-01.md). En las plantillas, los cuerpos por hacer contienen `raise NotImplementedError` o `throw new Error("por hacer")`: es la trampa de la sección 1.5, usada aquí a la vista de todos para que el archivo pase el verificador mientras lo completas. Tu trabajo es sustituirla por una implementación honrada.

**Ejercicio 1.1 (★).** ¿Cuántos habitantes tiene cada uno de estos tipos? Enuméralos cuando sean pocos.

1. `tuple[bool, None]`
2. `tuple[bool, Never]`
3. `Callable[[bool], bool]`, contando solo funciones que siempre devuelven un resultado y considerando iguales dos funciones que devuelven lo mismo para cada argumento
4. `Callable[[Never], bool]`, con el mismo criterio (piensa antes de responder: ¿cuántas tablas de valores distintas puede tener una función sin ningún argumento posible?)

**Ejercicio 1.2 (★).** Implementa en Python y en TypeScript, sin trampas, las tres funciones siguientes, y escribe el enunciado lógico que corresponde a cada firma.

```python
def second[A, B](p: tuple[A, B]) -> B:
    raise NotImplementedError


def duplicate[A](a: A) -> tuple[A, A]:
    raise NotImplementedError


def assoc[A, B, C](p: tuple[tuple[A, B], C]) -> tuple[A, tuple[B, C]]:
    raise NotImplementedError
```

**Ejercicio 1.3 (★).** Para cada enunciado, decide con una tabla de verdad si es una tautología. Si no lo es, indica una fila que lo haga falso y explica con tus palabras qué le faltaría a un programa para implementar la firma correspondiente.

1. $A \to A \land A$
2. $A \to A \land B$
3. $(A \to B) \to B$
4. $(A \to B) \land (A \to C) \to (A \to B \land C)$

**Ejercicio 1.4 (★★).** Implementa en Python y en TypeScript, sin trampas. `Callable[[A, B], C]` es el tipo de las funciones de dos argumentos, de tipos `A` y `B`, que devuelven un `C`; en TypeScript, `(a: A, b: B) => C`.

```python
def apply[A, B](f: Callable[[A], B], a: A) -> B:
    raise NotImplementedError


def flip[A, B, C](f: Callable[[A, B], C]) -> Callable[[B, A], C]:
    raise NotImplementedError


def pair_with[A, B, C](f: Callable[[A], B], g: Callable[[A], C]) -> Callable[[A], tuple[B, C]]:
    raise NotImplementedError
```

Escribe el enunciado lógico de `apply`. Es una regla de razonamiento muy conocida: ¿cuál?

**Ejercicio 1.5 (★★).** La firma `tuple[A, A] -> tuple[A, A]` tiene exactamente cuatro implementaciones sin trampas que se comportan de manera distinta, si además se exige que la función no inspeccione los valores que recibe (nada de `if p[0]`, `==`, `isinstance` o `typeof`): solo puede copiarlos y recolocarlos. Escríbelas. ¿Por qué no hay una quinta?

**Ejercicio 1.6 (★★).** Comprueba con una tabla de verdad de ocho filas que el enunciado de `compose`, $(A \to B) \land (B \to C) \to (A \to C)$, es una tautología. Después compara las dos justificaciones que tienes ahora del mismo enunciado, la tabla y el cuerpo de `compose`: ¿cuál de las dos explica *por qué* es cierto? ¿Cuál crece más deprisa si el enunciado tuviera diez proposiciones en vez de tres?

**Ejercicio 1.7 (★★★).** Encuentra una manera de que una función con la firma de `converse` pase el verificador, en Python o en TypeScript, que no sea ni lanzar una excepción ni entrar en un bucle o en una recursión sin fin. Describe qué ocurre si después se llama a la función y se usa el resultado. Pista: busca en cada lenguaje la forma de decirle al verificador «fíate de mí, este valor es del tipo que yo diga».

**Ejercicio 1.8 (★★★).** Escribe una función `n_times` que reciba un entero `n`, una función `f` de `A` en `A` y un valor `a`, y aplique `f` a `a` exactamente `n` veces. Con ella, argumenta que la firma `(A -> A, A) -> A` de la sección 1.4 tiene infinitos habitantes distintos: ¿qué `f` y qué `a` puedes elegir para distinguir «aplicar tres veces» de «aplicar siete veces»?

```python
def n_times[A](n: int, f: Callable[[A], A], a: A) -> A:
    raise NotImplementedError
```

**Ejercicio 1.9 (★★★).** La firma $A \to B$, por los dos lados. La plantilla de TypeScript incluye `impossibleThrow`, la «implementación» tramposa de la sección 1.5.

1. Usando `impossibleThrow` como única trampa, sin ningún `throw` ni recursión tuyos, «implementa» estas dos firmas:

   ```typescript
   function pairFromNothing<A, B>(a: A): [A, B] {
     throw new Error("por hacer");
   }

   function conclusionForFree<A, B>(f: (a: A) => B): B {
     throw new Error("por hacer");
   }
   ```

2. Sus enunciados son los apartados 2 y 3 del ejercicio 1.3, y ninguno es una tautología. Aplica a cada firma el argumento del tipo vacío: elige para `A` y para `B` uno de los tipos `null` y `never`, de modo que una implementación honrada tuviera que entregar un habitante de `never`. Compara tu elección con la fila que hacía falso el enunciado.
3. En sentido contrario: escribe, sin trampas, una función `fromNever` que reciba un `never` y devuelva un `string` (en Python, `from_never`, de `Never` en `str`). ¿Por qué la acepta el verificador? ¿Por qué no es una trampa, si promete una cadena y no fabrica ninguna?

## Resumen

- Un habitante de un tipo es un valor de ese tipo. Un tipo está habitado si tiene al menos uno, y es vacío si no tiene ninguno. `Never` en Python y `never` en TypeScript son tipos vacíos.
- Los tipos de función también se habitan: preguntar si una firma se puede implementar es preguntar si su tipo está habitado.
- Una función genérica es una única definición que sirve para todos los valores de sus parámetros de tipo. Cuanto más general es la firma, menos libertad deja a la implementación.
- La firma de una función genérica se puede leer como un enunciado de lógica proposicional (pares como «y», funciones como «implica») y su cuerpo, como una demostración. `swap` demuestra la conmutatividad de la conjunción; `compose`, la transitividad de la implicación.
- Con funciones que siempre terminan y devuelven un resultado, si una firma está habitada, su enunciado es una tautología. Por eso $A \to B$ y la conversa, $(A \to B) \to (B \to A)$, no se pueden implementar.
- El argumento del tipo vacío lo muestra caso a caso: se eligen los parámetros de tipo, habitados o vacíos según la fila que hace falso el enunciado, de modo que la implementación tendría que entregar un habitante de un tipo vacío.
- El recíproco es falso: hay tautologías sin programa. Es la primera pista de que la lógica de los programas no es la de las tablas de verdad.
- Python y TypeScript permiten «implementar» cualquier firma lanzando una excepción o no terminando. Vistos como lógicas, demuestran cualquier cosa. Tomarse en serio la idea exige un lenguaje total, y Lean lo es.
- $A \to B$ es la piedra de toque: quien puede implementarla puede implementar cualquier firma. Un lenguaje solo sirve para demostrar si en él `impossible` no se puede escribir.
- Que una firma esté habitada depende de la totalidad. Que además determine el comportamiento de la función, como en `swap`, depende de otra propiedad, la parametricidad, que este libro no necesita.
- Por ahora todo esto es una analogía. Los capítulos 2 a 4 la convierten en un resultado preciso: la correspondencia de Curry-Howard.

## Conceptos introducidos

- Habitante; tipo habitado (inhabited type); tipo vacío (empty type); `Never` y `never` (sección 1.2)
- Función genérica (generic function); parámetro de tipo o variable de tipo (type parameter, type variable); sintaxis `def f[A, B]` y `function f<A, B>` (sección 1.1)
- Verificador de tipos (type checker): mypy, pyright, tsc; modo estricto (sección 1.1)
- Tipos de tupla `tuple[A, B]` y `[A, B]`; tipos de función `Callable[[A], B]` y `(a: A) => B`; notaciones $A \times B$ y $A \to B$ (secciones 1.1 y 1.2)
- Firma como enunciado; evidencia; diccionario provisional: par ↔ conjunción, función ↔ implicación (sección 1.3)
- `swap`, `first`, `identity`, `compose` (secciones 1.1 y 1.3)
- `impossible`, de firma $A \to B$, y la falacia de la conversa, `converse`, como ejemplos de firmas sin habitantes (motivación y sección 1.4)
- El argumento del tipo vacío; relación con la fila de la tabla de verdad que hace falso el enunciado (sección 1.4)
- Relación entre firmas habitadas y tautologías, en un solo sentido (sección 1.4)
- Genérico, total y paramétrico; parametricidad (parametricity), solo como «Para profundizar» (sección 1.4)
- Trampas: `raise`/`throw` y recursión sin fin como «demostraciones» de cualquier enunciado; el pacto de no hacer trampas (sección 1.5)
- $A \to B$ como piedra de toque: si `impossible` se puede escribir, toda firma está habitada (sección 1.5)
- Lenguaje total, de forma informal (sección 1.5)
