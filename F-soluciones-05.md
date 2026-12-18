# Soluciones del capítulo 5

Soluciones de los ejercicios de [Lógica intuicionista y lógica clásica](05-intuicionista-y-clasica.md). El código completo está en `codigo/cap05_soluciones.py` y `codigo/cap05_soluciones.ts`, que repiten al principio las definiciones de los capítulos 4 y 5 que usan (`Either`, `Not`, `absurd`, `contrapositive`, los alias `ExcludedMiddle`, `DoubleNegationElim` y `Peirce`, `double_negation_intro`, `call_cc` y `with_excluded_middle`).

## Ejercicio 5.1

1. $p \to \lnot\lnot p$: clase (a). Es el ejercicio 2.5; el programa es `double_negation_intro` (sección 5.3).
2. $\lnot\lnot p \to p$: clase (b). Es una tautología, luego clásicamente demostrable por el teorema de completitud (5.1); no lo es con las once reglas por el corolario de la sección 5.4.
3. $\lnot\lnot\lnot p \to \lnot p$: clase (a). Ejercicio 2.8; `triple_negation` (5.3).
4. $\lnot(p \lor \lnot p)$: clase (c). Su tabla da falso en todas las filas, así que no es una tautología, y la lógica clásica solo demuestra tautologías. (Además, su negación es demostrable, por la proposición de 5.3.)
5. $\lnot\lnot(p \lor \lnot p)$: clase (a). Es la proposición de la sección 5.3.
6. $((p \to q) \to p) \to p$: clase (b). Tautología (sección 5.4); no demostrable con las once reglas por el corolario de 5.4.
7. $\lnot\lnot\lnot\lnot p \to \lnot\lnot p$: clase (a). Es el apartado 3 con $\lnot p$ en el lugar de $p$; las derivaciones son esquemas.
8. $(p \to q) \to (q \to p)$: clase (c). Es la conversa del capítulo 1: falsa cuando $p$ es falsa y $q$ verdadera.

## Ejercicio 5.2

```python
def em_unit() -> ExcludedMiddle[None]:
    return Left(None)


def em_contradiction[A]() -> ExcludedMiddle[tuple[A, Not[A]]]:
    def refute(p: tuple[A, Not[A]]) -> Never:
        p[1](p[0])

    return Right(refute)


def dne_never(nn: Not[Not[Never]]) -> Never:
    nn(absurd)
```

```typescript
function emUnit(): ExcludedMiddle<null> {
  return { tag: "left", value: null };
}

function emContradiction<A>(): ExcludedMiddle<[A, Not<A>]> {
  return { tag: "right", value: (p) => p[1](p[0]) };
}

function dneNever(nn: Not<Not<never>>): never {
  return nn(absurd);
}
```

- `em_unit` demuestra $\top \lor \lnot\top$, por la izquierda: de $\top$ tenemos siempre una prueba.
- `em_contradiction` demuestra $(A \land \lnot A) \lor \lnot(A \land \lnot A)$, por la derecha: el principio de no contradicción (sección 2.5) refuta $A \land \lnot A$ para cualquier $A$. Es genérica en `A` y aun así decide, porque la proposición tiene una forma de la que se sabe, sin mirar `A`, qué lado se cumple.
- `dne_never` demuestra $\lnot\lnot\bot \to \bot$: la eliminación de la doble negación para $\bot$. Una refutación de $\bot$ la tenemos siempre (`absurd`, que prueba $\bot \to \bot$), y con ella `nn` produce el imposible. Es coherente con la sección 5.3: $\lnot\lnot\bot \to \bot$ es lo mismo que $\lnot\lnot\lnot\bot$, una negación.

En los tres casos se puede elegir porque la proposición es concreta, o tiene una forma concreta, y sabemos decidirla nosotros.

## Ejercicio 5.3

```python
def not_not_map[A, B](f: Callable[[A], B], nn_a: Not[Not[A]]) -> Not[Not[B]]:
    def nn_b(not_b: Not[B]) -> Never:
        nn_a(contrapositive(f, not_b))

    return nn_b


def not_not_dne[A](k: Not[DoubleNegationElim[A]]) -> Never:
    def dne(nn_a: Not[Not[A]]) -> A:
        def not_a(a: A) -> Never:
            def constant(_: Not[Not[A]]) -> A:
                return a

            k(constant)

        return absurd(nn_a(not_a))

    k(dne)
```

```typescript
function notNotMap<A, B>(f: (a: A) => B, nnA: Not<Not<A>>): Not<Not<B>> {
  return (notB) => nnA(contrapositive(f, notB));
}

function notNotDne<A>(k: Not<DoubleNegationElim<A>>): never {
  return k((nnA) => absurd(nnA((a) => k((_) => a))));
}
```

**1.** `contrapositive(f, not_b)` convierte la refutación de $B$ en una de $A$, y `nn_a` la consume. Es contraponer dos veces: de $A \to B$ se pasa a $\lnot B \to \lnot A$, y de ahí a $\lnot\lnot A \to \lnot\lnot B$. Término: $\lambda f.\, \lambda n.\, \lambda m.\, n\ (\lambda a.\, m\ (f\ a))$.

**2.** El patrón es el de `not_not_excluded_middle`. Al adversario `k`, que dice refutar cualquier eliminación de la doble negación, le entregamos una, `dne`. Esta recibe `nn_a` y necesita una refutación de `A` para dársela. La refutación `not_a`, si llega a recibir un `a`, vuelve a llamar a `k`, ahora con una eliminación de la doble negación que ya no tiene dificultad: la función constante que devuelve ese `a`. Término: $\lambda k.\, k\ (\lambda n.\, \mathsf{absurd}\ (n\ (\lambda a.\, k\ (\lambda z.\, a))))$.

Tampoco la doble negación se puede refutar, como predice el teorema de Glivenko: $\lnot\lnot A \to A$ es una tautología, luego su doble negación es intuicionistamente demostrable.

## Ejercicio 5.4

**1.**

```python
def em_from_peirce[A](peirce: Peirce[ExcludedMiddle[A], Never]) -> ExcludedMiddle[A]:
    def f(k: Not[ExcludedMiddle[A]]) -> ExcludedMiddle[A]:
        def not_a(a: A) -> Never:
            k(Left(a))

        return Right(not_a)

    return peirce(f)


def peirce_from_dne[A, B](dne: DoubleNegationElim[A], f: Callable[[Callable[[A], B]], A]) -> A:
    def nn_a(not_a: Not[A]) -> Never:
        def g(a: A) -> B:
            return absurd(not_a(a))

        not_a(f(g))

    return dne(nn_a)
```

```typescript
function emFromPeirce<A>(peirce: Peirce<ExcludedMiddle<A>, never>): ExcludedMiddle<A> {
  return peirce((k) => ({ tag: "right", value: (a) => k({ tag: "left", value: a }) }));
}

function peirceFromDne<A, B>(dne: DoubleNegationElim<A>, f: (k: (a: A) => B) => A): A {
  return dne((notA) => notA(f((a) => absurd(notA(a)))));
}
```

En `peirce_from_dne`, para usar el oráculo hay que probar $\lnot\lnot A$: se supone una refutación `not_a`; con ella se fabrica la función `g` que `f` pide (de un `A` y su refutación sale un `B`), `f(g)` entrega un `A`, y `not_a` lo refuta.

**2.** Abreviamos $E$ para $A \lor \lnot A$. El contexto $\Gamma$ es $c : ((E \to \bot) \to E) \to E$.

| N.º | Juicio de tipado | Regla lógica |
|---|---|---|
| 1 | $\Gamma,\ k : \lnot E,\ a : A \vdash k : \lnot E$ | Hip |
| 2 | $\Gamma,\ k : \lnot E,\ a : A \vdash a : A$ | Hip |
| 3 | $\Gamma,\ k : \lnot E,\ a : A \vdash \mathsf{in}_1\, a : E$ | $\lor\text{I}_1$, de 2 |
| 4 | $\Gamma,\ k : \lnot E,\ a : A \vdash k\ (\mathsf{in}_1\, a) : \bot$ | $\to\text{E}$, de 1 y 3 |
| 5 | $\Gamma,\ k : \lnot E \vdash \lambda a.\, k\ (\mathsf{in}_1\, a) : \lnot A$ | $\to\text{I}$, de 4 |
| 6 | $\Gamma,\ k : \lnot E \vdash \mathsf{in}_2\, (\lambda a.\, k\ (\mathsf{in}_1\, a)) : E$ | $\lor\text{I}_2$, de 5 |
| 7 | $\Gamma \vdash \lambda k.\, \mathsf{in}_2\, (\lambda a.\, k\ (\mathsf{in}_1\, a)) : \lnot E \to E$ | $\to\text{I}$, de 6 |
| 8 | $\Gamma \vdash c : ((E \to \bot) \to E) \to E$ | Hip |
| 9 | $\Gamma \vdash c\ (\lambda k.\, \mathsf{in}_2\, (\lambda a.\, k\ (\mathsf{in}_1\, a))) : E$ | $\to\text{E}$, de 8 y 7 |

Las líneas 1 a 6 son las mismas que en la derivación de $\lnot\lnot(A \lor \lnot A)$ de la sección 5.3. Allí la línea siguiente le daba el resultado a $k$ para obtener $\bot$; aquí se devuelve directamente, y es la ley de Peirce la que se encarga del resto.

**3.** Usan `absurd` cuatro: `dne_from_em`, `peirce_from_em`, `dne_from_peirce` y `peirce_from_dne`. No lo usan, es decir, no usan la regla ($\bot\text{E}$), `em_from_dne` y `em_from_peirce`. Y, a diferencia de `em_from_dne`, cuyo oráculo lleva $\bot$ en el enunciado, en `em_from_peirce` $\bot$ no desempeña ningún papel especial: con cualquier fórmula $B$ en su lugar, el mismo término demuestra $A \lor (A \to B)$ a partir de la ley de Peirce.

## Ejercicio 5.5

**1.**

```python
def de_morgan_classical[A, B](em: ExcludedMiddle[A], not_and: Not[tuple[A, B]]) -> Either[Not[A], Not[B]]:
    match em:
        case Left(value=a):

            def not_b(b: B) -> Never:
                not_and((a, b))

            return Right(not_b)
        case Right(value=not_a):
            return Left(not_a)
        case _:
            assert_never(em)


def implies_to_or[A, B](em: ExcludedMiddle[A], f: Callable[[A], B]) -> Either[Not[A], B]:
    match em:
        case Left(value=a):
            return Right(f(a))
        case Right(value=not_a):
            return Left(not_a)
        case _:
            assert_never(em)
```

```typescript
function deMorganClassical<A, B>(em: ExcludedMiddle<A>, notAnd: Not<[A, B]>): Either<Not<A>, Not<B>> {
  switch (em.tag) {
    case "left": {
      const a = em.value;
      return { tag: "right", value: (b) => notAnd([a, b]) };
    }
    case "right":
      return { tag: "left", value: em.value };
    default:
      return absurd(em);
  }
}

function impliesToOr<A, B>(em: ExcludedMiddle<A>, f: (a: A) => B): Either<Not<A>, B> {
  switch (em.tag) {
    case "left":
      return { tag: "right", value: f(em.value) };
    case "right":
      return { tag: "left", value: em.value };
    default:
      return absurd(em);
  }
}
```

**2.** En los dos casos el resultado es una disyunción, y una prueba suya debe empezar por una etiqueta.

- En la ley de De Morgan, la función recibe solo `not_and`, que sabe refutar un par. Para decidir entre «falla $A$» y «falla $B$» tendría que saber cuál de las dos falla, y `not_and` no lo dice: solo reacciona cuando le traen las dos pruebas juntas. Saber que no pueden darse ambas no indica cuál es la que no se da.
- En la segunda, la función recibe `f`. Para contestar «$B$» necesitaría un `B`, y `f` solo lo da a cambio de un `A`, que no tenemos. Para contestar «$\lnot A$» necesitaría una refutación de `A`, y `f` no la proporciona. Tendría que saber si $A$ se cumple, que es justo lo que el oráculo aporta.

**3.** No necesita oráculo. Término: $\lambda s.\, \lambda a.\, \mathsf{case}\ s\ \mathsf{of}\ \mathsf{in}_1\, n \Rightarrow \mathsf{absurd}\ (n\ a);\ \mathsf{in}_2\, b \Rightarrow b$. Tiene la misma forma que el silogismo disyuntivo de la sección 4.5, con los papeles cambiados: allí la disyunción traía la prueba y el otro argumento la refutación; aquí, al revés. En la lógica intuicionista, «$\lnot A$ o $B$» es más fuerte que «$A$ implica $B$».

## Ejercicio 5.6

```python
type ContrapositiveConverse[A, B] = Callable[[Callable[[Not[B]], Not[A]]], Callable[[A], B]]


def contrapositive_converse[A, B](dne: DoubleNegationElim[B], f: Callable[[Not[B]], Not[A]], a: A) -> B:
    def nn_b(not_b: Not[B]) -> Never:
        f(not_b)(a)

    return dne(nn_b)


def dne_from_contrapositive_converse[B](cc: ContrapositiveConverse[Not[Not[B]], B]) -> DoubleNegationElim[B]:
    return cc(double_negation_intro)
```

```typescript
type ContrapositiveConverse<A, B> = (f: (notB: Not<B>) => Not<A>) => (a: A) => B;

function contrapositiveConverse<A, B>(dne: DoubleNegationElim<B>, f: (notB: Not<B>) => Not<A>, a: A): B {
  return dne((notB) => f(notB)(a));
}

function dneFromContrapositiveConverse<B>(cc: ContrapositiveConverse<Not<Not<B>>, B>): DoubleNegationElim<B> {
  return cc(doubleNegationIntro);
}
```

**1.** Es una reducción al absurdo: para obtener $B$ con el oráculo se prueba $\lnot\lnot B$. Suponiendo una refutación de $B$, `f` la convierte en una refutación de $A$, que choca con el `a` que tenemos.

**2.** Hay que pedir el oráculo con $\lnot\lnot B$ en el lugar de $A$. Queda $(\lnot B \to \lnot\lnot\lnot B) \to (\lnot\lnot B \to B)$. El antecedente es $X \to \lnot\lnot X$ con $X = \lnot B$, que `double_negation_intro` demuestra, y lo que resulta es la eliminación de la doble negación para $B$.

**3.** Si $\vdash (\lnot q \to \lnot p) \to (p \to q)$ fuera derivable, sustituyendo en la derivación $p$ por $\lnot\lnot q$ se obtendría una derivación de $\vdash (\lnot q \to \lnot\lnot\lnot q) \to (\lnot\lnot q \to q)$. Como $\vdash \lnot q \to \lnot\lnot\lnot q$ es derivable (ejercicio 2.5, con $\lnot q$ en el lugar de $A$), un ($\to\text{E}$) daría $\vdash \lnot\lnot q \to q$, en contra del corolario de la sección 5.4.

## Ejercicio 5.7

**1.** Imprime tres líneas:

```text
derecha
izquierda: hola
4
```

`with_excluded_middle` llama primero a `guess` con `Right(not_str)`: se imprime `derecha` y se llama a `not_str("hola")`. Esa llamada no vuelve: ejecuta `guess(Left("hola"))`, que imprime `izquierda: hola` y devuelve 4, y entrega ese 4 a la continuación, que lo convierte en el resultado de `with_excluded_middle`.

**2.** `keep` devuelve su argumento sin tocarlo, así que la primera ejecución termina normalmente y `kept` es `Right(not_a)`: una «prueba» de que no hay enteros. Si después se llama a esa refutación con el 42, la función `not_a` ejecuta `keep(Left(42))` y le pasa el resultado a `k`, que lanza la excepción `Escape`. Pero el `try` que debía recogerla pertenecía a la llamada a `call_cc`, que terminó hace tiempo. La excepción no encuentra quien la recoja y el programa se detiene:

```text
call_cc.<locals>.Escape: Left(value=42)
```

En TypeScript ocurre lo mismo, y Node informa de una excepción no capturada, `Escape { value: { tag: 'left', value: 42 } }`.

Un call/cc de verdad guardaría la continuación completa, y llamarla haría que el programa volviera al punto en que `with_excluded_middle(keep)` devolvió su resultado, ahora con el valor `Left(42)`: la asignación a `kept` se repetiría con ese valor, y la ejecución seguiría desde allí por segunda vez, esta vez por la rama izquierda. La simulación con excepciones solo puede saltar hacia fuera de una llamada que sigue activa; no puede volver a entrar en una que ya terminó.

**3.** `kept` es un valor de tipo `ExcludedMiddle[int]` con la etiqueta `Right`, y sin embargo `int` está habitado. La etiqueta no dice la verdad: es una apuesta que el programa cambiará si alguien la pone a prueba. En un lenguaje con operadores de control, tener un valor de tipo $A \lor B$ con la etiqueta de un lado no garantiza que ese lado tenga una prueba. Es la pérdida de la propiedad de la disyunción de la que habla la sección 5.5.

## Ejercicio 5.8

**1.** En cada fila de la tabla, $\lnot A$ y $\lnot\lnot A$ tienen valores opuestos, así que una de las dos es verdadera. La fórmula es el tercero excluido aplicado a $\lnot A$: $\lnot A \lor \lnot(\lnot A)$.

**2.** Supongamos que $\vdash \lnot p \lor \lnot\lnot p$ fuera derivable. Por la propiedad de la disyunción, lo sería $\vdash \lnot p$ o lo sería $\vdash \lnot\lnot p$. Por la proposición de corrección (sección 2.6), $\lnot p$ o $\lnot\lnot p$ sería una tautología. Pero $\lnot p$ es falsa cuando $p$ es verdadera, y $\lnot\lnot p$, que tiene la misma tabla que $p$, es falsa cuando $p$ es falsa. Luego no es derivable.

De paso queda justificada la última frase de la advertencia de la sección 5.4: el tercero excluido no es demostrable ni siquiera para las fórmulas que empiezan por una negación, aunque para ellas sí lo sea la eliminación de la doble negación.

**3.** Es la proposición de la sección 5.3, $\vdash \lnot\lnot(A \lor \lnot A)$, con $\lnot p$ en el lugar de $A$. Las derivaciones son esquemas, y no hay nada nuevo que escribir.
