# Soluciones del capítulo 1

Soluciones de los ejercicios de [Tipos habitados: la pregunta de Curry-Howard](01-tipos-habitados.md). El código completo está en `codigo/cap01_soluciones.py` y `codigo/cap01_soluciones.ts`.

## Ejercicio 1.1

1. `tuple[bool, None]` tiene **dos** habitantes: `(True, None)` y `(False, None)`. Emparejar con un tipo de un solo habitante no añade posibilidades.
2. `tuple[bool, Never]` tiene **cero**. Para formar un par hace falta una segunda componente de tipo `Never`, y no existe ninguna. Un par con una componente imposible es imposible.
3. `Callable[[bool], bool]` tiene **cuatro**. Una función de este tipo queda determinada por lo que devuelve para `True` y para `False`, y hay dos opciones para cada uno: la identidad, la negación, la constante `True` y la constante `False`.
4. `Callable[[Never], bool]` tiene **uno**. Una función queda determinada por lo que devuelve para cada argumento posible. Aquí no hay ningún argumento posible, así que no hay nada que elegir: todas las funciones de ese tipo tienen la misma tabla de valores, la tabla vacía. Que no se pueda llamar nunca no impide que exista.

El caso 4 es menos rebuscado de lo que parece. En el capítulo 4 veremos que una función cuyo argumento es de un tipo vacío corresponde al principio lógico «de lo falso se sigue cualquier cosa».

## Ejercicio 1.2

```python
def second[A, B](p: tuple[A, B]) -> B:
    return p[1]


def duplicate[A](a: A) -> tuple[A, A]:
    return (a, a)


def assoc[A, B, C](p: tuple[tuple[A, B], C]) -> tuple[A, tuple[B, C]]:
    (a, b), c = p
    return (a, (b, c))
```

```typescript
function second<A, B>(p: [A, B]): B {
  return p[1];
}

function duplicate<A>(a: A): [A, A] {
  return [a, a];
}

function assoc<A, B, C>(p: [[A, B], C]): [A, [B, C]] {
  const [[a, b], c] = p;
  return [a, [b, c]];
}
```

Enunciados:

- `second`: $A \land B \to B$.
- `duplicate`: $A \to A \land A$.
- `assoc`: $(A \land B) \land C \to A \land (B \land C)$, la asociatividad de la conjunción.

## Ejercicio 1.3

1. $A \to A \land A$ **es** una tautología. Si $A$ es verdadera, $A \land A$ también; si $A$ es falsa, la implicación es verdadera por tener el antecedente falso. El programa es `duplicate`.
2. $A \to A \land B$ **no** lo es: con $A$ verdadera y $B$ falsa, el antecedente es verdadero y el consecuente falso. A un programa le faltaría un valor de tipo `B` para la segunda componente: recibe un `A` y nada más.
3. $(A \to B) \to B$ **no** lo es: con $A$ falsa y $B$ falsa, $A \to B$ es verdadera y $B$ es falsa. Un programa tendría una función de `A` en `B`, pero ningún `A` con el que llamarla: una máquina que fabrica `B` a partir de `A` no sirve sin materia prima.
4. $(A \to B) \land (A \to C) \to (A \to B \land C)$ **es** una tautología. El único modo de hacerla falsa sería con $A$ verdadera y $B \land C$ falsa, pero entonces alguna de $A \to B$ o $A \to C$ sería falsa. El programa es `pair_with`, del ejercicio 1.4.

## Ejercicio 1.4

```python
def apply[A, B](f: Callable[[A], B], a: A) -> B:
    return f(a)


def flip[A, B, C](f: Callable[[A, B], C]) -> Callable[[B, A], C]:
    def g(b: B, a: A) -> C:
        return f(a, b)

    return g


def pair_with[A, B, C](f: Callable[[A], B], g: Callable[[A], C]) -> Callable[[A], tuple[B, C]]:
    def h(a: A) -> tuple[B, C]:
        return (f(a), g(a))

    return h
```

```typescript
function apply<A, B>(f: (a: A) => B, a: A): B {
  return f(a);
}

function flip<A, B, C>(f: (a: A, b: B) => C): (b: B, a: A) => C {
  return (b, a) => f(a, b);
}

function pairWith<A, B, C>(f: (a: A) => B, g: (a: A) => C): (a: A) => [B, C] {
  return (a) => [f(a), g(a)];
}
```

El enunciado de `apply` es $(A \to B) \land A \to B$: «si $A$ implica $B$, y se cumple $A$, entonces se cumple $B$». Es el *modus ponens*. La demostración consiste en llamar a la función: aplicar una función a un argumento es usar una implicación. El capítulo 2 lo presenta como regla y el capítulo 4 vuelve sobre esta coincidencia.

## Ejercicio 1.5

```python
def keep[A](p: tuple[A, A]) -> tuple[A, A]:
    return p


def exchange[A](p: tuple[A, A]) -> tuple[A, A]:
    return (p[1], p[0])


def both_left[A](p: tuple[A, A]) -> tuple[A, A]:
    return (p[0], p[0])


def both_right[A](p: tuple[A, A]) -> tuple[A, A]:
    return (p[1], p[1])
```

```typescript
function keep<A>(p: [A, A]): [A, A] {
  return p;
}

function exchange<A>(p: [A, A]): [A, A] {
  return [p[1], p[0]];
}

function bothLeft<A>(p: [A, A]): [A, A] {
  return [p[0], p[0]];
}

function bothRight<A>(p: [A, A]): [A, A] {
  return [p[1], p[1]];
}
```

No hay una quinta porque el resultado tiene dos componentes de tipo `A`, y los únicos valores de tipo `A` disponibles son `p[0]` y `p[1]`: como la función no puede inspeccionar los valores de tipo `A`, no se puede fabricar ni transformar ninguno. Dos opciones para la primera componente por dos para la segunda dan cuatro. El argumento es informal, como el de la unicidad de `swap` en el capítulo.

## Ejercicio 1.6

Escribimos V para verdadero y F para falso, y llamamos $H$ a la hipótesis $(A \to B) \land (B \to C)$.

| $A$ | $B$ | $C$ | $A \to B$ | $B \to C$ | $H$ | $A \to C$ | $H \to (A \to C)$ |
|---|---|---|---|---|---|---|---|
| V | V | V | V | V | V | V | V |
| V | V | F | V | F | F | F | V |
| V | F | V | F | V | F | V | V |
| V | F | F | F | V | F | F | V |
| F | V | V | V | V | V | V | V |
| F | V | F | V | F | F | V | V |
| F | F | V | V | V | V | V | V |
| F | F | F | V | V | V | V | V |

La última columna es V en las ocho filas: es una tautología.

La tabla establece que el enunciado es cierto, pero lo hace por agotamiento de casos, sin dar ninguna razón. El cuerpo de `compose` da la razón: de $A$ se pasa a $B$ con `f`, y de $B$ a $C$ con `g`. En cuanto al tamaño, una tabla con diez proposiciones tiene $2^{10} = 1024$ filas, mientras que un programa que encadenase nueve funciones seguiría ocupando una línea. Esta diferencia entre *comprobar que* algo es verdadero y *tener un argumento de por qué* lo es reaparece en el capítulo 2.

## Ejercicio 1.7

En Python, con `cast`, que se importa de `typing`:

```python
def converse_cast[A, B](f: Callable[[A], B]) -> Callable[[B], A]:
    return cast(Callable[[B], A], f)
```

En TypeScript, con una conversión a través de `any`:

```typescript
function converseCast<A, B>(f: (a: A) => B): (b: B) => A {
  return f as any;
}
```

Las dos pasan el verificador en modo estricto. `cast(T, x)` le dice al verificador que trate `x` como si fuera de tipo `T`, sin comprobar nada. `x as any` hace algo parecido en dos pasos: convierte `x` al tipo `any`, y un valor de tipo `any` se acepta donde se espere cualquier otro tipo. Al ejecutar no hacen nada en absoluto.

Lo que se devuelve es la propia `f`, con otra etiqueta. Si alguien llama al resultado con un valor `b` de tipo `B`, se ejecuta `f(b)`: una función que esperaba un `A` recibe un `B`, y lo que devuelve, que es un `B`, queda etiquetado como `A`. Según lo que haga `f`, el programa fallará en ese momento con un error de ejecución, o seguirá adelante con un valor del tipo equivocado y fallará más tarde, lejos del origen del problema.

Como demostración, esto equivale a: «la conversa es cierta porque he decidido llamar "prueba de $B \to A$" a la prueba de $A \to B$».

## Ejercicio 1.8

```python
def n_times[A](n: int, f: Callable[[A], A], a: A) -> A:
    result = a
    for _ in range(n):
        result = f(result)
    return result


def successor(k: int) -> int:
    return k + 1


print(n_times(0, successor, 0))  # 0
print(n_times(3, successor, 0))  # 3
print(n_times(7, successor, 0))  # 7
```

```typescript
function nTimes<A>(n: number, f: (a: A) => A, a: A): A {
  let result = a;
  for (let i = 0; i < n; i++) {
    result = f(result);
  }
  return result;
}

function successor(k: number): number {
  return k + 1;
}

console.log(nTimes(0, successor, 0)); // 0
console.log(nTimes(3, successor, 0)); // 3
console.log(nTimes(7, successor, 0)); // 7
```

Para cada número natural `n`, fijar el primer argumento da una función «aplicar `n` veces» con la firma `(A -> A, A) -> A`. Dos de ellas con `n` distinto son funciones distintas, porque hay argumentos para los que devuelven resultados diferentes: con `A = int`, `f = successor` y `a = 0`, «aplicar `n` veces» devuelve exactamente `n`. Así, «tres veces» devuelve 3 y «siete veces» devuelve 7. Como hay infinitos números naturales, la firma tiene infinitos habitantes.

Una observación: `n_times` usa un bucle `for` sobre `range(n)`, que siempre termina, de modo que no rompe el pacto de la sección 1.5.

## Ejercicio 1.9

**1.** En los dos casos, lo que falta se le pide a `impossibleThrow`:

```typescript
function pairFromNothing<A, B>(a: A): [A, B] {
  return [a, impossibleThrow(a)];
}

function conclusionForFree<A, B>(f: (a: A) => B): B {
  return impossibleThrow(f);
}
```

En la primera, `tsc` deduce que el resultado de `impossibleThrow(a)` debe ser un `B`, porque va en la segunda componente del par. En la segunda, que debe ser el tipo de retorno. Da igual qué se le pase como argumento: `impossibleThrow` no lo mira. Ninguna de las dos funciones devuelve nunca nada, claro: la excepción salta en cuanto se las llama.

**2.**

- $A \to A \land B$ es falso cuando $A$ es verdadera y $B$ es falsa. Elegimos `A = null` y `B = never`. Una implementación honrada, llamada con `null`, devolvería un par de tipo `[null, never]`, y su segunda componente sería un habitante de `never`.
- $(A \to B) \to B$ es falso cuando $A \to B$ es verdadera y $B$ es falsa, y eso solo ocurre con $A$ falsa y $B$ falsa. Elegimos `A = never` y `B = never`. Hay una función honrada de `never` en `never`, la identidad `(x: never) => x`. Una implementación honrada, llamada con ella, devolvería un habitante de `never`.

En los dos casos la elección es la fila que hacía falso el enunciado en el ejercicio 1.3: un tipo habitado donde la letra es verdadera, y uno vacío donde es falsa.

**3.**

```python
def from_never(x: Never) -> str:
    return x
```

```typescript
function fromNever(x: never): string {
  return x;
}
```

El verificador acepta `return x` porque un valor de un tipo vacío sirve en cualquier sitio: no hay ningún valor de tipo `Never` que pudiera resultar no ser una cadena. Y no es una trampa, porque la función cumple lo que promete. Promete una cadena *para cada argumento que reciba*, y no puede recibir ninguno, así que no hay ninguna llamada en la que quede en falta. Es el caso 4 del ejercicio 1.1 visto desde dentro, y es `impossible` con el tipo de entrada vacío: de un `A` cualquiera no sale un `B`, pero de un `A` que no tiene habitantes sale lo que se quiera.

Junta las dos mitades del ejercicio. Con una implementación de $A \to B$ se obtendría un habitante del tipo vacío (apartado 2), y con un habitante del tipo vacío se obtiene un valor de cualquier tipo (apartado 3). Que `impossible` se pueda escribir y que el tipo vacío tenga un habitante son la misma avería.
