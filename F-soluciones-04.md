# Soluciones del capítulo 4

Soluciones de los ejercicios de [La correspondencia](04-la-correspondencia.md). El código completo está en `codigo/cap04_soluciones.py` y `codigo/cap04_soluciones.ts`, que repiten al principio las definiciones de `Left`, `Right`, `Either`, `Not`, `absurd`, `compose` y `contrapositive` del capítulo.

## Ejercicio 4.1

**1.** La derivación de cinco líneas usa las dos hipótesis, las combina con ($\to\text{E}$) y las descarga con dos ($\to\text{I}$): su término es $\lambda f.\, \lambda x.\, f\ x$. La derivación corta justifica $A \to B \vdash A \to B$ con (Hip) y descarga esa única hipótesis: su término es $\lambda f.\, f$, la identidad sobre el tipo $A \to B$. Son dos pruebas distintas del mismo enunciado, y dos programas distintos del mismo tipo, aunque se comportan igual: los dos, aplicados a una función, devuelven una función que hace lo mismo que ella.

**2.** Para $A \lor A \to A$, llamando $s$ a la hipótesis:

| N.º | Juicio | Justificación | Término |
|---|---|---|---|
| 1 | $A \lor A \vdash A \lor A$ | Hip | $s$ |
| 2 | $A \lor A,\ A \vdash A$ | Hip | $x$ |
| 3 | $A \lor A \vdash A$ | $\lor\text{E}$, de 1, 2 y 2 | $\mathsf{case}\ s\ \mathsf{of}\ \mathsf{in}_1\, x \Rightarrow x;\ \mathsf{in}_2\, y \Rightarrow y$ |
| 4 | $\vdash A \lor A \to A$ | $\to\text{I}$, de 3 | $\lambda s.\, \mathsf{case}\ s\ \mathsf{of}\ \mathsf{in}_1\, x \Rightarrow x;\ \mathsf{in}_2\, y \Rightarrow y$ |

La línea 2 se citaba dos veces. En el término aparece dos veces, una por rama, y cada rama da su propio nombre a la hipótesis: $x$ en una, $y$ en la otra.

Para $\lnot (A \land \lnot A)$, llamando $p$ a la hipótesis:

| N.º | Juicio | Justificación | Término |
|---|---|---|---|
| 1 | $A \land \lnot A \vdash A \land \lnot A$ | Hip | $p$ |
| 2 | $A \land \lnot A \vdash A$ | $\land\text{E}_1$, de 1 | $\pi_1\, p$ |
| 3 | $A \land \lnot A \vdash \lnot A$ | $\land\text{E}_2$, de 1 | $\pi_2\, p$ |
| 4 | $A \land \lnot A \vdash \bot$ | $\to\text{E}$, de 3 y 2 | $\pi_2\, p\ (\pi_1\, p)$ |
| 5 | $\vdash \lnot (A \land \lnot A)$ | $\to\text{I}$, de 4 | $\lambda p.\, \pi_2\, p\ (\pi_1\, p)$ |

El término aplica la segunda componente del par, que es una función, a la primera. Su tipo es $A \times (A \to \mathbf{0}) \to \mathbf{0}$.

**3.** Se obtiene, línea por línea, la lista de `uncurry` de la sección 2.6: (Var) pasa a (Hip) en las líneas 1 y 2, las proyecciones a ($\land\text{E}_1$) y ($\land\text{E}_2$) en las líneas 3 y 5, (App) a ($\to\text{E}$) en las líneas 4 y 6, y (Abs) a ($\to\text{I}$) en las líneas 7 y 8.

## Ejercicio 4.2

`and_to_or` corresponde a $A \land B \to A \lor B$, que derivaste en el ejercicio 2.2. Tiene dos pruebas, según el lado que se elija: $\lambda p.\, \mathsf{in}_1\, (\pi_1\, p)$ y $\lambda p.\, \mathsf{in}_2\, (\pi_2\, p)$.

```python
def and_to_or[A, B](p: tuple[A, B]) -> Either[A, B]:
    return Left(p[0])


def and_to_or_right[A, B](p: tuple[A, B]) -> Either[A, B]:
    return Right(p[1])
```

```typescript
function andToOr<A, B>(p: [A, B]): Either<A, B> {
  return { tag: "left", value: p[0] };
}

function andToOrRight<A, B>(p: [A, B]): Either<A, B> {
  return { tag: "right", value: p[1] };
}
```

Un programa que reciba el resultado puede distinguir una de otra mirando la etiqueta. Con la unión sin etiqueta, `A | B`, las dos pruebas seguirían siendo dos funciones distintas, pero el tipo ya no recordaría cuál de ellas se usó.

`non_contradiction` corresponde a $\lnot (A \land \lnot A)$, con el término $\lambda p.\, \pi_2\, p\ (\pi_1\, p)$ del ejercicio 4.1.

```python
def non_contradiction[A](p: tuple[A, Not[A]]) -> Never:
    p[1](p[0])
```

```typescript
function nonContradiction<A>(p: [A, Not<A>]): never {
  return p[1](p[0]);
}
```

En Python, la llamada va sin `return`, por la primera de las rarezas de la advertencia de la sección 4.5. mypy y pyright aceptan que la función «no devuelve» porque su última instrucción es una llamada a una función `-> Never`.

`double_negation_intro` corresponde a $A \to \lnot\lnot A$ (ejercicio 2.5), con el término $\lambda x.\, \lambda n.\, n\ x$: dada una prueba de $A$ y una supuesta refutación de $A$, se aplica la segunda a la primera.

```python
def double_negation_intro[A](a: A) -> Not[Not[A]]:
    return lambda not_a: not_a(a)
```

```typescript
function doubleNegationIntro<A>(a: A): Not<Not<A>> {
  return (notA) => notA(a);
}
```

## Ejercicio 4.3

El término es el del ejercicio 3.6: $\lambda p.\, \mathsf{case}\ \pi_2\, p\ \mathsf{of}\ \mathsf{in}_1\, b \Rightarrow \mathsf{in}_1\, \langle \pi_1\, p, b \rangle;\ \mathsf{in}_2\, c \Rightarrow \mathsf{in}_2\, \langle \pi_1\, p, c \rangle$.

```python
def distribute[A, B, C](p: tuple[A, Either[B, C]]) -> Either[tuple[A, B], tuple[A, C]]:
    s = p[1]
    match s:
        case Left(value=b):
            return Left((p[0], b))
        case Right(value=c):
            return Right((p[0], c))
        case _:
            assert_never(s)


print(distribute((1, Left("uno"))))  # Left(value=(1, 'uno'))
print(distribute((1, Right(True))))  # Right(value=(1, True))
```

```typescript
function distribute<A, B, C>(p: [A, Either<B, C>]): Either<[A, B], [A, C]> {
  const s = p[1];
  switch (s.tag) {
    case "left":
      return { tag: "left", value: [p[0], s.value] };
    case "right":
      return { tag: "right", value: [p[0], s.value] };
    default:
      return absurd(s);
  }
}

console.log(distribute([1, { tag: "left", value: "uno" }])); // { tag: 'left', value: [ 1, 'uno' ] }
console.log(distribute([1, { tag: "right", value: true }])); // { tag: 'right', value: [ 1, true ] }
```

La segunda componente se guarda en una variable, `s`, para que el verificador pueda ir descontando casos sobre ella y dejarla en `Never` en la última rama.

## Ejercicio 4.4

Términos: $\lambda n.\, \langle \lambda a.\, n\ (\mathsf{in}_1\, a), \lambda b.\, n\ (\mathsf{in}_2\, b) \rangle$ para la primera, y $\lambda p.\, \lambda s.\, \mathsf{case}\ s\ \mathsf{of}\ \mathsf{in}_1\, a \Rightarrow \pi_1\, p\ a;\ \mathsf{in}_2\, b \Rightarrow \pi_2\, p\ b$ para la segunda.

```python
def de_morgan[A, B](not_or: Not[Either[A, B]]) -> tuple[Not[A], Not[B]]:
    def not_a(a: A) -> Never:
        not_or(Left(a))

    def not_b(b: B) -> Never:
        not_or(Right(b))

    return (not_a, not_b)


def de_morgan_converse[A, B](p: tuple[Not[A], Not[B]]) -> Not[Either[A, B]]:
    def not_or(s: Either[A, B]) -> Never:
        match s:
            case Left(value=a):
                p[0](a)
            case Right(value=b):
                p[1](b)
            case _:
                assert_never(s)

    return not_or
```

```typescript
function deMorgan<A, B>(notOr: Not<Either<A, B>>): [Not<A>, Not<B>] {
  return [(a) => notOr({ tag: "left", value: a }), (b) => notOr({ tag: "right", value: b })];
}

function deMorganConverse<A, B>(p: [Not<A>, Not<B>]): Not<Either<A, B>> {
  return (s) => {
    switch (s.tag) {
      case "left":
        return p[0](s.value);
      case "right":
        return p[1](s.value);
      default:
        return absurd(s);
    }
  };
}
```

La primera dice: si nadie puede darme un $A \lor B$, nadie puede darme un $A$, porque con él yo fabricaría un $A \lor B$; y lo mismo para $B$. La segunda es un análisis por casos en el que las dos ramas terminan en lo falso.

El enunciado pedía funciones interiores con `def` en Python por una razón práctica. Si en `de_morgan` se escribe `return (lambda a: a, lambda b: not_or(Right(b)))`, que es incorrecto, pyright lo rechaza y mypy 2.3.1 lo acepta: es el mismo descuido de mypy con las `lambda` que comenta la sección 4.6. Con funciones interiores con nombre y tipos anotados, los dos verificadores revisan los cuerpos.

Las otras dos leyes de De Morgan tienen suerte dispar: $\lnot A \lor \lnot B \to \lnot (A \land B)$ es demostrable y programable, y su recíproca no lo es en la lógica de las once reglas. El capítulo 5 lo explica.

## Ejercicio 4.5

**1 y 2.** Primera derivación. Anotando sus seis líneas salen, por orden, los términos $x$, $\mathsf{in}_1\, x$, $\lambda x.\, \mathsf{in}_1\, x$, $z$, $\pi_1\, z$ y, en la línea 6,

$$(\lambda x.\, \mathsf{in}_1\, x)\ (\pi_1\, z)$$

El rodeo de implicación (la línea 3 introduce, la línea 6 elimina) es el redex de función que forma el término entero. Un paso de reducción:

$$(\lambda x.\, \mathsf{in}_1\, x)\ (\pi_1\, z) \leadsto \mathsf{in}_1\, (\pi_1\, z)$$

Segunda derivación. Sus ocho líneas dan $z$, $\pi_1\, z$, $\mathsf{in}_1\, (\pi_1\, z)$, $x$, $\mathsf{in}_2\, x$, $y$, $\mathsf{in}_1\, y$ y, en la línea 8,

$$\mathsf{case}\ (\mathsf{in}_1\, (\pi_1\, z))\ \mathsf{of}\ \mathsf{in}_1\, x \Rightarrow \mathsf{in}_2\, x;\ \mathsf{in}_2\, y \Rightarrow \mathsf{in}_1\, y$$

El rodeo de disyunción (la línea 3 introduce con ($\lor\text{I}_1$), la línea 8 elimina) es un redex de suma: un $\mathsf{case}$ que examina una inyección. Se reduce a la rama izquierda con $x$ sustituida:

$$\mathsf{case}\ (\mathsf{in}_1\, (\pi_1\, z))\ \mathsf{of}\ \mathsf{in}_1\, x \Rightarrow \mathsf{in}_2\, x;\ \mathsf{in}_2\, y \Rightarrow \mathsf{in}_1\, y \leadsto \mathsf{in}_2\, (\pi_1\, z)$$

La rama derecha, $\mathsf{in}_1\, y$, desaparece: es la «rama del caso $B$» que la solución del ejercicio 2.7 descartaba.

**3.** El término $\mathsf{in}_1\, (\pi_1\, z)$ se construye con (Var), ($\text{Proy}_1$) e ($\text{Iny}_1$); borrado, da las tres líneas Hip, $\land\text{E}_1$, $\lor\text{I}_1$ de la primera solución. El término $\mathsf{in}_2\, (\pi_1\, z)$ da Hip, $\land\text{E}_1$, $\lor\text{I}_2$, que es la segunda. El segundo término de partida era, además, `or_swap` desplegado sobre $\mathsf{in}_1\, (\pi_1\, z)$, como observaba aquella solución.

## Ejercicio 4.6

**1.**

```python
def same_side[A](s: Either[A, A], t: Either[A, A]) -> bool:
    match s:
        case Left():
            return isinstance(t, Left)
        case Right():
            return isinstance(t, Right)
        case _:
            assert_never(s)


print(same_side(Left(7), Right(7)))  # False
print(same_side(Right(7), Right(8)))  # True
```

```typescript
function sameSide<A>(s: Either<A, A>, t: Either<A, A>): boolean {
  return s.tag === t.tag;
}

console.log(sameSide({ tag: "left", value: 7 }, { tag: "right", value: 7 })); // false
console.log(sameSide({ tag: "right", value: 7 }, { tag: "right", value: 8 })); // true
```

**2.** `A | A` es el mismo tipo que `A`. Un valor suyo es un valor de `A` y nada más: no lleva ninguna marca del lado del que procede, así que no hay nada que comparar. Los valores `Left(7)` y `Right(7)` son distintos; en la unión sin etiqueta ambos serían `7`.

**3.** Porque la pregunta `isinstance` mira el valor, no la prueba. Con `int | bool`, el valor `True` es a la vez un `bool` y un `int`: quien lo aportó como prueba del lado `int` y quien lo aportó como prueba del lado `bool` entregan lo mismo, y `isinstance(s, int)` responde que sí en los dos casos. El lado solo se recupera cuando los dos tipos no comparten ningún valor. Y dentro de una función genérica ni siquiera eso: con `s: A | B` no se puede escribir `isinstance(s, A)`, porque `A` es un parámetro de tipo y no una clase con la que comparar en ejecución. La regla ($\lor\text{E}$) debe valer para fórmulas cualesquiera, también cuando $A$ y $B$ coinciden, y eso exige la etiqueta.

## Ejercicio 4.7

**1.** Basta la rendija de los arrays:

```typescript
function converseUndefined<A, B>(f: (a: A) => B): (b: B) => A {
  const noFunctions: ((b: B) => A)[] = [];
  return noFunctions[0];
}
```

Un array vacío de funciones de `B` en `A` es legítimo. Su posición 0 no existe, y leerla devuelve `undefined`, que `tsc` acepta con el tipo de los elementos. La función devuelve en realidad `undefined`. Si el resultado se guarda en una variable `g` y se llama, Node responde `TypeError: g is not a function`. (Existe una opción de `tsc` que no forma parte de `--strict`, `noUncheckedIndexedAccess`, que cierra esta rendija haciendo que `noFunctions[0]` tenga un tipo que incluye `undefined`.)

**2.**

- `false_by_any` incumple la tercera exigencia: la evaluación termina en un valor, pero es una cadena, no un valor de tipo `Never`. Al ejecutar no ocurre nada visible; el problema aparece cuando alguien usa ese valor fiándose de su tipo.
- `converse_fake` hereda la mentira de `false_by_cast` (tercera exigencia), y al ejecutarla incumple además la segunda: no termina en un valor, sino en la excepción `AssertionError` de `assert_never`. La versión de TypeScript sí termina en un valor, la cadena, que no es del tipo anunciado.
- `converse_omega` incumple la primera: su evaluación no termina. En la práctica agota la pila y acaba en `RecursionError`.

**3.** Cualquiera de estos sirve; ninguno usa `Any`, `cast` ni comentarios:

- una función que se llama a sí misma sin fin, como `converse_loop` de la sección 1.5, o que lanza una excepción, como `converse_raise`;
- la autoaplicación con un tipo recursivo, `converse_omega`;
- la versión de `excluded_middle` con `lambda`, que mypy acepta por un descuido suyo.

Los dos primeros no los puede detectar ninguna herramienta en general, porque exigiría decidir si un programa termina. La conclusión del compañero solo sería correcta en un lenguaje total.

## Ejercicio 4.8

**1.** El término es $\lambda m.\, \lambda a.\, m\ (\lambda n.\, n\ a)$, de tipo $(((A \to \mathbf{0}) \to \mathbf{0}) \to \mathbf{0}) \to A \to \mathbf{0}$. Dentro, $\lambda n.\, n\ a$ tiene tipo $(A \to \mathbf{0}) \to \mathbf{0}$, que es $\lnot\lnot A$, y es lo que $m$ espera. Corresponde a la derivación del ejercicio 2.8: sus líneas 1 a 4 construyen $\lambda n.\, n\ a$, y la línea 6 es la aplicación de $m$.

**2.**

```python
def triple_negation[A](nnn_a: Not[Not[Not[A]]]) -> Not[A]:
    def not_a(a: A) -> Never:
        def nn_a(n: Not[A]) -> Never:
            n(a)

        nnn_a(nn_a)

    return not_a
```

```typescript
function tripleNegation<A>(nnnA: Not<Not<Not<A>>>): Not<A> {
  return (a) => nnnA((notA) => notA(a));
}
```

**3.** La función interior, la que a partir de `a` produce `(notA) => notA(a)`, es `double_negation_intro`, de tipo $A \to \lnot\lnot A$. Y pasar de una prueba de $A \to \lnot\lnot A$ a una de $\lnot\lnot\lnot A \to \lnot A$ es contraponer: `contrapositive` con $\lnot\lnot A$ en el lugar de $B$.

```typescript
function tripleNegationAgain<A>(nnnA: Not<Not<Not<A>>>): Not<A> {
  return contrapositive(doubleNegationIntro, nnnA);
}
```

```python
def triple_negation_again[A](nnn_a: Not[Not[Not[A]]]) -> Not[A]:
    return contrapositive(double_negation_intro, nnn_a)
```

La triple negación es la contraposición de la introducción de la doble negación. Las pruebas, como los programas, se construyen reutilizando otras.

## Ejercicio 4.9

**1.** Escribimos $\Gamma^\circ$ para el borrado de un contexto: la colección de los tipos de sus declaraciones, leídos como fórmulas.

(Abs). La premisa es $\Gamma,\ x : A \vdash e : B$, y su borrado, $\Gamma^\circ, A \vdash B$. Si este es derivable, la regla ($\to\text{I}$) da $\Gamma^\circ \vdash A \to B$, que es el borrado de la conclusión $\Gamma \vdash \lambda x.\, e : A \to B$.

Si $A$ ya era el tipo de otra variable $y$ de $\Gamma$, entonces $A$ ya figura en $\Gamma^\circ$, y $\Gamma^\circ, A$ es el mismo contexto que $\Gamma^\circ$, porque en el capítulo 2 las repeticiones no cuentan. El paso sigue siendo un uso correcto de ($\to\text{I}$): de $\Gamma^\circ \vdash B$, con $A$ entre las hipótesis, se concluye $\Gamma^\circ \vdash A \to B$. Lo que ocurre es que la hipótesis $A$ no desaparece del contexto de la conclusión, porque sigue haciendo falta para $y$. Las dos variables, $x$ e $y$, han quedado representadas por una sola hipótesis: es la pérdida de información de la que habla la sección 4.1.

(Case). Los borrados de las tres premisas son $\Gamma^\circ \vdash A \lor B$, $\Gamma^\circ, A \vdash C$ y $\Gamma^\circ, B \vdash C$. Si los tres son derivables, ($\lor\text{E}$) da $\Gamma^\circ \vdash C$, que es el borrado de la conclusión.

**2.** Supongamos que $\vdash e : p + (p \to \mathbf{0})$ fuera derivable. Por la parte 1 del teorema, su borrado, $\vdash p \lor \lnot p$, sería derivable en deducción natural. La sección 2.7 demostró que no lo es. Luego no hay tal término.

Del mismo modo, de $\vdash e : (p \to q) + (q \to p)$ se obtendría una derivación de $\vdash (p \to q) \lor (q \to p)$, y el ejercicio 2.9 demostró que no existe.

En ambos casos se trata de tautologías sin programa: el recíproco del corolario de la sección 4.1 es falso.

**3.** No, en ninguno de los dos casos. El teorema habla de los términos bien tipados del cálculo, y ninguno de esos dos programas lo es.

La versión con `lambda` de `excluded_middle` correspondería al término $\mathsf{in}_2\, (\lambda a.\, \mathsf{absurd}\ a)$, y la regla (Absurd) exige que su argumento tenga tipo $\mathbf{0}$; aquí $a$ tiene tipo $A$. No existe derivación de tipado. Que mypy la acepte dice algo de mypy, no del cálculo.

`converse_omega` usa la autoaplicación, que según la sección 3.6 no tiene ningún tipo simple; pasa los verificadores gracias a un tipo recursivo, que el cálculo no tiene.

Los dos ejemplos muestran lo mismo desde lados distintos: lo que aceptan los verificadores de Python y TypeScript es más de lo que acepta el sistema para el que vale el teorema. Por eso, para esos lenguajes, la correspondencia es una analogía.

## Ejercicio 4.10

**1.**

```python
def k_combinator[A, B](a: A) -> Callable[[B], A]:
    return lambda b: a


def s_combinator[A, B, C](
    f: Callable[[A], Callable[[B], C]],
) -> Callable[[Callable[[A], B]], Callable[[A], C]]:
    return lambda g: lambda a: f(a)(g(a))
```

```typescript
function kCombinator<A, B>(a: A): (b: B) => A {
  return (b) => a;
}

function sCombinator<A, B, C>(
  f: (a: A) => (b: B) => C,
): (g: (a: A) => B) => (a: A) => C {
  return (g) => (a) => f(a)(g(a));
}
```

pyright acepta `k_combinator` con un aviso, el de la sección 1.4: «`TypeVar "B" appears only once in generic function signature`». Tiene razón en lo que observa. El segundo argumento no se usa, y para el programa daría igual que fuera de tipo `object`. Lo dejamos como `B` porque el enunciado lógico tiene dos letras.

**2.** $\mathsf{K}$ tiene tipo $A \to B \to A$: si se cumple $A$, se sigue cumpliendo cuando además se supone $B$. Es el debilitamiento de la sección 2.3 escrito como fórmula, y es el apartado 1 del ejercicio 2.2.

$\mathsf{S}$ tiene tipo $(A \to B \to C) \to (A \to B) \to A \to C$: si de $A$ y $B$ se sigue $C$, y de $A$ se sigue $B$, entonces de $A$ se sigue $C$. Es un modus ponens en el que todo depende de una hipótesis $A$: $f\ x$ prueba $B \to C$, $g\ x$ prueba $B$, y se aplica uno a otro.

**3.**

$$\mathsf{S}\ \mathsf{K}\ \mathsf{K} \leadsto \lambda x.\, \mathsf{K}\ x\ (\mathsf{K}\ x) \leadsto \lambda x.\, (\lambda y.\, x)\ (\mathsf{K}\ x) \leadsto \lambda x.\, x$$

(El primer paso son dos: $\mathsf{S}$ recibe sus dos argumentos.) Es la identidad, y demuestra $A \to A$. Para que esté bien tipado, el resultado de $\mathsf{S}$ debe ser $A \to A$, así que su $C$ es $A$. El segundo argumento, de tipo $A \to B$, es un $\mathsf{K}$, cuyo tipo tiene la forma $A \to (D \to A)$: luego $B$ es $D \to A$, para la $D$ que se quiera. Con $D = A$:

- el primer $\mathsf{K}$ tiene tipo $A \to (A \to A) \to A$;
- el segundo, $A \to A \to A$;
- y $\mathsf{S}$, $(A \to (A \to A) \to A) \to (A \to A \to A) \to A \to A$.

Los verificadores de Python y TypeScript no adivinan esas instancias, pero las comprueban si se les dan:

```python
def skk[A](a: A) -> A:
    k1: Callable[[A], Callable[[Callable[[A], A]], A]] = k_combinator
    k2: Callable[[A], Callable[[A], A]] = k_combinator
    return s_combinator(k1)(k2)(a)


print(skk(7))  # 7
```

```typescript
function skk<A>(a: A): A {
  const k1: (a: A) => (b: (a: A) => A) => A = kCombinator;
  const k2: (a: A) => (b: A) => A = kCombinator;
  return sCombinator(k1)(k2)(a);
}

console.log(skk(7)); // 7
```

**4.** Una constante con un tipo dado es, al borrar, una fórmula que se acepta sin derivarla: un *axioma*. Como $A$, $B$ y $C$ pueden ser cualesquiera, son dos *esquemas* de axioma. Y la aplicación es la regla ($\to\text{E}$), el modus ponens. El sistema tiene, pues, dos axiomas y una sola regla, sin contextos y sin hipótesis que descargar. Es el estilo de David Hilbert, anterior a la deducción natural. La derivación de $A \to A$ que el término $\mathsf{S}\ \mathsf{K}\ \mathsf{K}$ lleva escrita es esta:

| N.º | Fórmula | Justificación |
|---|---|---|
| 1 | $(A \to (A \to A) \to A) \to (A \to A \to A) \to A \to A$ | axioma $\mathsf{S}$ |
| 2 | $A \to (A \to A) \to A$ | axioma $\mathsf{K}$ |
| 3 | $(A \to A \to A) \to A \to A$ | modus ponens, de 1 y 2 |
| 4 | $A \to A \to A$ | axioma $\mathsf{K}$ |
| 5 | $A \to A$ | modus ponens, de 3 y 4 |

Cinco líneas para lo que con las once reglas son dos, (Hip) y ($\to\text{I}$). Ese es el precio de no tener hipótesis, y la razón de que demostrar en un sistema así se parezca tan poco a razonar; la deducción natural de Gentzen nació para parecerse más. A cambio, los dos axiomas bastan: toda fórmula escrita solo con $\to$ que sea demostrable con las once reglas lo es también con ellos y el modus ponens (no lo demostramos).

El cálculo de las dos constantes se llama *lógica combinatoria* (combinatory logic); lo ideó Moses Schönfinkel en 1924 y lo desarrolló Curry. Lo que Curry vio en 1934 es este apartado: los tipos de $\mathsf{K}$ y $\mathsf{S}$ son los axiomas de Hilbert, y aplicar es el modus ponens. Howard vio en 1969 lo mismo para el par de sistemas de este libro. La correspondencia no es, entonces, una propiedad de la deducción natural: cada sistema de demostración tiene su lenguaje, y la sección 5.5 da un tercer ejemplo.
