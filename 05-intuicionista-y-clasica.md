# Capítulo 5. Lógica intuicionista y lógica clásica

## Objetivos de aprendizaje

Al terminar este capítulo sabrás:

- explicar, con argumentos de programador, por qué ningún programa total y genérico puede tener el tipo de $A \lor \lnot A$ ni el de $\lnot\lnot A \to A$;
- distinguir la disyunción intuicionista («sé cuál de las dos») de la clásica («no pueden fallar las dos»), y una demostración constructiva de una que no lo es;
- derivar y programar lo que sí es demostrable: $A \to \lnot\lnot A$, $\lnot\lnot\lnot A \to \lnot A$ y $\lnot\lnot(A \lor \lnot A)$;
- convertir un «oráculo» del tercero excluido en uno de la doble negación o de la ley de Peirce, y viceversa, y deducir de ello que los tres principios son equivalentes;
- decir qué es una proposición decidible, qué relación hay entre la lógica clásica y los operadores de control como call/cc, y qué postura toma Lean ante todo esto.

## Prerrequisitos

Del [capítulo 2](02-deduccion-natural.md): la tabla BHK (2.1); las once reglas y la advertencia sobre la reducción al absurdo (2.5); la corrección respecto de las tablas de verdad (2.6); consistencia y la demostración de que $p \lor \lnot p$ no es derivable (2.7); la propiedad de la disyunción (ejercicio 2.9).

Del [capítulo 4](04-la-correspondencia.md): el teorema de la correspondencia y los términos de prueba (4.1); cuantificadores y testigos, de manera informal (4.2); `Either`, `Not`, `absurd`, `contrapositive`, las rarezas de `Never` en Python y el intento fallido `excluded_middle` (4.5); lenguaje total, consistencia y el descuido de mypy con las `lambda` (4.6); la familia `Prop` (4.7).

El código está en `codigo/cap05.py` y `codigo/cap05.ts`, que repiten al principio las definiciones del capítulo 4 que usan. Como en toda la Parte I, este capítulo no contiene Lean.

## Motivación: una demostración que no dice la respuesta

Un número es *racional* si es un cociente de enteros, e *irracional* si no lo es; $\sqrt{2}$ es el ejemplo clásico de irracional. He aquí un teorema y una demostración que cualquier matemático daría por buena.

> **Teorema.** Existen dos números irracionales $a$ y $b$ tales que $a^b$ es racional.
>
> *Demostración.* Consideremos el número $\sqrt{2}^{\sqrt{2}}$. O es racional o no lo es. Si es racional, basta tomar $a = b = \sqrt{2}$. Si no lo es, tomemos $a = \sqrt{2}^{\sqrt{2}}$ y $b = \sqrt{2}$: entonces $a^b = \sqrt{2}^{\sqrt{2} \cdot \sqrt{2}} = \sqrt{2}^{2} = 2$, que es racional. ∎

Ahora léela como programador. El enunciado empieza por «existen», y la sección 4.2 dijo qué debería ser una prueba de un «existe»: un testigo, junto con la prueba de que cumple lo que se pide. Imagina que te encargan la función correspondiente, la que devuelve el par $(a, b)$. Con la demostración en la mano no puedes escribirla: ofrece dos candidatos, asegura que uno de los dos sirve y no dice cuál. Al terminar de leerla sabes que el par existe y sigues sin tener ninguno.

El paso responsable es la segunda frase: «o es racional o no lo es». Es el tercero excluido, $A \lor \lnot A$, aplicado a la proposición «$\sqrt{2}^{\sqrt{2}}$ es racional». Es el enunciado que el capítulo 2 no pudo derivar y que el capítulo 4 no pudo programar. La demostración hace un análisis por casos sobre él. Si `excluded_middle` existiera, ese análisis se ejecutaría, entraría por una rama y entregaría un par. Como no existe, la demostración se queda en una promesa.

Eso deja tres preguntas, y son las de este capítulo:

> ¿Por qué exactamente no hay programa para el tercero excluido, y es eso un defecto de nuestras once reglas o algo más profundo? ¿Qué se pierde y qué se conserva al razonar sin él? Y si las matemáticas corrientes lo usan a diario, ¿qué hará Lean?

Las respuestas, por adelantado. No hay programa porque tendría que decidir cualquier pregunta, y eso no es computable. Sin el tercero excluido se conserva casi todo, y cada demostración es un programa que entrega lo que promete. Y Lean ofrece las dos cosas: una lógica constructiva en el núcleo, y el tercero excluido como un añadido explícito cuyo uso se puede rastrear.

## 5.1 El intento fallido de `excluded_middle`, analizado

### Lo que pide la firma

Demos nombre al tipo del capítulo anterior, para no escribirlo entero cada vez:

```python
type ExcludedMiddle[A] = Either[A, Not[A]]
```

```typescript
type ExcludedMiddle<A> = Either<A, Not<A>>;
```

Un valor de tipo `ExcludedMiddle[A]` es una prueba de $A \lor \lnot A$ para esa `A` concreta: o bien un `Left` con un habitante de `A`, o bien un `Right` con una función de `A` en el tipo vacío. Lo que la sección 4.5 intentó escribir fue algo más ambicioso, una función genérica y sin argumentos que entregara ese valor para *cualquier* `A`:

```python
def excluded_middle[A]() -> Either[A, Not[A]]:
    def not_a(a: A) -> Never:
        absurd(a)

    return Right(not_a)
```

Allí vimos que los dos caminos, `Left` y `Right`, estaban cerrados, y el teorema de la sección 4.1, con la no derivabilidad de la sección 2.7, ya había establecido que el tipo $p + (p \to \mathbf{0})$ no tiene habitantes en el cálculo. Falta entender el fracaso, y hay un argumento, más de programador que de lógico, que lo deja claro.

### Un programa genérico tendría que responder sin mirar

Una función sin argumentos es una constante. Si `excluded_middle` existiera y fuera total, su evaluación terminaría en un valor, y ese valor llevaría una etiqueta: `Left` o `Right`. La pregunta es de qué puede depender esa etiqueta. No de un argumento, porque no hay ninguno. Tampoco de `A`: los parámetros de tipo son anotaciones para el verificador, y durante la ejecución no existen. El texto del programa es el mismo para todas las `A`, su ejecución es la misma, y por tanto la etiqueta es la misma para todas.

Las dos posibilidades son desastrosas:

- Si la etiqueta es siempre `Left`, el programa entrega un habitante de `A` para toda `A`. En particular para `A = Never`: tendríamos un habitante del tipo vacío.
- Si la etiqueta es siempre `Right`, el programa entrega una función de `A` en `Never` para toda `A`. En particular para `A = int`: aplicándosela a `0` obtendríamos, otra vez, un habitante del tipo vacío.

En un lenguaje total el tipo vacío no tiene habitantes (sección 4.6), así que el programa no puede existir.

> **Intuición.** El argumento descansa en que un programa genérico «no puede mirar» sus parámetros de tipo y se comporta igual para todos: es la parametricidad que la sección 1.4 distinguió de la totalidad. La advertencia de la sección 1.1 ya decía algo parecido: un parámetro `A` es «un tipo que no conozco». Hacer de esa idea un teorema exige herramientas que no tenemos, y por eso lo dejamos como intuición. La demostración de que no hay derivación de $p \lor \lnot p$ es la de la sección 2.7, y no depende de este argumento.

### Y si pudiera mirar, tendría que saberlo todo

Quizá el fallo esté en exigir que el programa sea genérico. Imaginemos un lenguaje más rico, en el que la función recibiera el enunciado de `A` como dato y pudiera examinarlo.

Con tipos dependientes (sección 4.2) las proposiciones pueden hablar de programas: «el programa $P$, con la entrada $x$, termina» sería una proposición como cualquier otra. Un `excluded_middle` total que aceptara ese enunciado devolvería, tras un número finito de pasos, `Left` con una prueba de que $P$ termina o `Right` con una refutación. Mirando la etiqueta sabríamos si $P$ termina: tendríamos un programa que resuelve el problema de la parada, y la sección 4.6 recordó que no existe.

Este segundo argumento también es informal, porque habla de un lenguaje que no hemos definido, pero señala dónde está el obstáculo. A las once reglas no les falta una que se le olvidara a Gentzen. El tercero excluido, leído como programa, es un *oráculo*: un procedimiento que responde a cualquier pregunta de sí o no. Ningún conjunto de reglas ejecutables puede proporcionarlo.

### Las dos lógicas, con nombre

La sección 2.6 dijo que la lógica de las tablas de verdad se llama clásica y que se obtiene añadiendo el tercero excluido. Fijémoslo.

> **Definición (Lógica clásica).** La *lógica proposicional clásica* (classical logic) es el sistema que resulta de añadir a las once reglas de la sección 2.5 una regla más, sin premisas:
>
> $$\frac{}{\Gamma \vdash A \lor \lnot A}\ (\text{TE})$$
>
> Una fórmula es *clásicamente demostrable* si $\vdash A$ es derivable en ese sistema. Cuando haga falta distinguir, diremos que es *intuicionistamente demostrable* si lo es con las once reglas solas.

Todo lo demostrable de forma intuicionista lo es también de forma clásica, puesto que disponer de una regla más no obliga a usarla. El recíproco es falso, y el propio tercero excluido es el ejemplo. Con la regla (TE), el sistema alcanza exactamente a las tablas de verdad:

> **Teorema (Completitud de la lógica clásica; enunciado sin demostración).** Una fórmula es clásicamente demostrable si y solo si es una tautología.

La mitad «solo si» es la proposición de corrección de la sección 2.6, que sigue valiendo porque la regla nueva concluye una tautología. La otra mitad, que toda tautología tenga derivación, es la que se llama *completitud* (completeness) y la que el capítulo 2 no podía ofrecer: con las doce reglas, sí.

Hay, pues, dos lógicas, una dentro de la otra, y la regla (TE) es toda la diferencia. Lo que esa regla no tiene es compañera en la otra columna de la tabla del capítulo 4: sería la regla de tipado de un término sin argumentos que decide.

## 5.2 Lo que significa «o» para un intuicionista

### Dos disyunciones con el mismo símbolo

Vuelve a la fila de la disyunción en la tabla BHK: una prueba de $A \lor B$ es una prueba de $A$ o una prueba de $B$, *junto con la indicación de cuál de las dos es*. La propiedad de la disyunción (ejercicio 2.9) confirmó que las once reglas cumplen ese contrato: si $\vdash A \lor B$ es derivable, lo es $\vdash A$ o lo es $\vdash B$. Y la sección 4.3 lo tradujo a programas: un programa cerrado de tipo suma, al evaluarse, termina en una inyección que dice de qué lado está.

En la lógica clásica el contrato es otro. Allí $A \lor B$ significa que no pueden ser falsas las dos, y afirmarlo no compromete a saber cuál es verdadera. Son dos nociones distintas que comparten símbolo:

| | Quien afirma $A \lor B$ se compromete a… | $A \lor \lnot A$ |
|---|---|---|
| Lectura intuicionista | entregar una prueba de $A$ o una de $B$, diciendo cuál | solo cuando se sepa decidir $A$ |
| Lectura clásica | que no sean falsas las dos | siempre |

La disyunción intuicionista es la más exigente, y por eso una prueba suya vale más: se puede ejecutar un análisis por casos sobre ella. Con esa lectura, el tercero excluido deja de ser una obviedad: afirma que toda pregunta tiene una respuesta que sabemos encontrar.

Un ejemplo. La *conjetura de Goldbach* dice que todo número par mayor que 2 es suma de dos números primos. Nadie ha conseguido demostrarla ni refutarla. Llamémosla $G$. Un matemático clásico afirma hoy $G \lor \lnot G$ sin inmutarse. Un intuicionista lo afirmará el día que alguien demuestre $G$ o demuestre $\lnot G$, y no antes, porque afirmarlo es entregar una de las dos pruebas.

> **Advertencia (lo que el intuicionista no dice).** Rechazar el tercero excluido como regla no es afirmar que sea falso, ni creer que hay proposiciones «ni verdaderas ni falsas», ni proponer un tercer valor de verdad.
>
> - *No demostrable* no es *refutable*. La sección 2.6 ya avisó de que tampoco $\lnot(A \lor \lnot A)$ es demostrable. La sección 5.3 demostrará algo más fuerte: que suponerlo lleva a una contradicción.
> - Para muchas proposiciones concretas, $A \lor \lnot A$ es perfectamente demostrable, como veremos enseguida.
> - Toda demostración intuicionista es también una demostración clásica. Quien razona de forma intuicionista no contradice nunca al matemático clásico: afirma menos cosas, y de cada una sabe más.

### Demostraciones constructivas

El adjetivo que se usa para las demostraciones que cumplen el contrato BHK es *constructivas*.

> **Definición (Demostración constructiva).** Una demostración es *constructiva* (constructive) si no usa el tercero excluido ni ningún otro principio que solo valga clásicamente; en nuestro sistema, si es una derivación con las once reglas. A la lógica intuicionista se la llama también, por eso, *lógica constructiva*.

Una demostración constructiva de una disyunción dice de qué lado está, y una de un «existe» entrega el testigo. La demostración de la motivación no es constructiva, y ya vimos el síntoma: no entregaba el par. El teorema, en cambio, sí tiene demostraciones constructivas. Una de ellas toma $a = \sqrt{2}$ y $b = \log_2 9$, que son irracionales, y calcula $a^b = 2^{\frac{1}{2}\log_2 9} = \sqrt{9} = 3$. Esta sí es un programa: devuelve un par. Un mismo enunciado puede tener demostraciones de las dos clases, y la diferencia entre ellas es justamente la que le importa a quien quiera ejecutarlas.

Por eso una lógica que nació de una disputa entre matemáticos ha acabado siendo la de la informática. Toma un enunciado de los que interesan a un programador: «para toda lista existe otra, ordenada, con los mismos elementos». Una demostración clásica puede establecerlo sin decir cómo se encuentra esa lista. Una constructiva no tiene esa opción. Por lo que significan «para todo» y «existe» (sección 4.2), es un método que recibe una lista y entrega la lista ordenada, junto con la prueba de que lo está: un algoritmo de ordenación, con su certificado. Y se construye como un programa, componiendo piezas. Cada regla del capítulo 2 combina demostraciones más pequeñas, igual que `compose` combina dos funciones. El capítulo 24 lo hará en Lean, con una función que devuelve en un mismo valor la lista ordenada y la prueba.

> **Intuición (una prueba constructiva es un algoritmo).** En la lógica intuicionista, demostrar un enunciado y escribir el programa que lo cumple son la misma actividad. Las reglas de inferencia son las piezas, y se componen como se componen las funciones.

### El tercero excluido que sí se puede probar: proposiciones decidibles

Lo que no existe es el programa genérico. Para una `A` concreta la situación cambia por completo, porque entonces sí hay de dónde sacar la respuesta:

```python
em_int: ExcludedMiddle[int] = Left(0)
em_never: ExcludedMiddle[Never] = Right(absurd)
```

```typescript
const emNumber: ExcludedMiddle<number> = { tag: "left", value: 0 };
const emNever: ExcludedMiddle<never> = { tag: "right", value: absurd };
```

Para `int` elegimos el lado izquierdo, porque tenemos un entero que enseñar. Para `Never`, el derecho, porque `absurd` es una función de `Never` en `Never`. La sección 2.6 ya observó que $\top \lor \lnot\top$ se deriva sin dificultad. En cada caso hemos decidido nosotros, mirando el tipo, que es lo que la función genérica no podía hacer.

Más interesante es el caso intermedio: una *familia* de proposiciones, una por cada valor de un dato. «$n$ es par» es una proposición distinta para cada entero $n$, y hay un procedimiento que resuelve todas:

```python
def decide_even(n: int) -> Either[int, int]:
    half, rest = divmod(n, 2)
    if rest == 0:
        return Left(half)  # n == 2 * half
    return Right(half)  # n == 2 * half + 1
```

```typescript
function decideEven(n: number): Either<number, number> {
  const half = Math.floor(n / 2);
  if (n - 2 * half === 0) {
    return { tag: "left", value: half }; // n === 2 * half
  }
  return { tag: "right", value: half }; // n === 2 * half + 1
}
```

La función `divmod` de Python devuelve el cociente y el resto de la división entera. `decide_even(10)` da `Left(5)`, y `decide_even(7)` da `Right(3)`. La función no se limita a contestar sí o no: en cada lado entrega la evidencia. A la izquierda, el número `half` tal que $n = 2 \cdot \mathit{half}$, que es un testigo de que $n$ es par. A la derecha, el número tal que $n = 2 \cdot \mathit{half} + 1$, del que se sigue que no lo es.

Esto es solo una ilustración: el tipo `Either[int, int]` no dice qué demuestra cada lado; lo dicen los comentarios, y nadie comprueba los comentarios. Para que lo dijera el tipo harían falta los tipos dependientes de la sección 4.2. Pero la forma es la que encontrarás en Lean:

> **Definición (Proposición decidible; informal).** Una proposición, o una familia de proposiciones que depende de unos datos, es *decidible* (decidable) si hay un programa total que, para cada valor de los datos, determina cuál de las dos se cumple, la proposición o su negación, y entrega la prueba correspondiente.

Para una proposición decidible, el tercero excluido es un teorema constructivo, y su demostración es el procedimiento de decisión. Una función que devuelve un booleano, como `n % 2 == 0`, es la sombra de ese procedimiento: conserva la etiqueta y tira la evidencia.

Muchas de las proposiciones que aparecen al programar son decidibles: que dos enteros sean iguales, que uno sea menor que otro, que un elemento esté en una lista finita. Las que hablan de infinitas cosas a la vez, como la conjetura de Goldbach con su «todo número par», en general no lo son, o no se sabe que lo sean. En Lean la noción tiene nombre, `Decidable`, y es lo que hace falta para escribir un `if` cuya condición sea una proposición. La encontrarás de pasada en el capítulo 7 y se estudia en el [capítulo 21](21-automatizacion.md).

## 5.3 Qué sí es demostrable

Sin la regla (TE) se pierden algunas fórmulas, pero quedan muy cerca de ellas otras que sí tienen derivación y programa. Las tres de esta sección hablan de la doble negación, y conviene tener una lectura para ella. Como $\lnot A$ es «$A$ se puede refutar», $\lnot\lnot A$ es «la refutabilidad de $A$ se puede refutar»: *nadie podrá nunca refutar $A$*. Es menos que tener una prueba de $A$.

### De $A$ a $\lnot\lnot A$

Si tienes una prueba de $A$, puedes desbaratar cualquier supuesta refutación: basta con dársela a comer. Lo derivaste en el ejercicio 2.5 y lo programaste en el 4.2; el término de prueba es $\lambda a.\, \lambda n.\, n\ a$.

```python
def double_negation_intro[A](a: A) -> Not[Not[A]]:
    def nn_a(not_a: Not[A]) -> Never:
        not_a(a)

    return nn_a
```

```typescript
function doubleNegationIntro<A>(a: A): Not<Not<A>> {
  return (notA) => notA(a);
}
```

En Python usamos una función interior con `def` y no una `lambda`: la sección 4.6 mostró que mypy no siempre revisa el cuerpo de una `lambda` que se pasa como argumento, y en un capítulo sobre qué programas *no* se pueden escribir no podemos permitirnos un verificador distraído. La función interior devuelve `Never`, de modo que su cuerpo es una llamada suelta, sin `return`.

### El camino de vuelta está cerrado

La dirección contraria, $\lnot\lnot A \to A$, se llama *eliminación de la doble negación*. Intentemos programarla. Tenemos `nn_a`, una función que espera una refutación de `A`. Para llamarla hay que fabricar esa refutación, y dentro de ella solo disponemos de su argumento:

```python
def double_negation_elim[A](nn_a: Not[Not[A]]) -> A:
    def not_a(a: A) -> Never:
        absurd(a)

    return absurd(nn_a(not_a))
```

```text
error: Argument 1 to "absurd" has incompatible type "A"; expected "Never"  [arg-type]
```

```typescript
function doubleNegationElim<A>(nnA: Not<Not<A>>): A {
  return absurd(nnA((a) => absurd(a)));
}
```

```text
error TS2345: Argument of type 'A' is not assignable to parameter of type 'never'.
```

Es el mismo error que en `excluded_middle`, y pyright lo señala en la misma línea que mypy. Fíjate en lo poco que hay para trabajar. El único recurso es `nn_a`, y `nn_a` no devuelve nunca un `A`: devuelve `Never`. Es una función que consume refutaciones, y no contiene ningún `A` que se le pueda extraer. Saber que $A$ no se puede refutar no da una prueba de $A$.

Este es el segundo razonamiento de la advertencia de la sección 2.5, el que allí quedó fuera: «supongo $\lnot A$, llego a una contradicción, luego $A$». La primera parte, con ($\to\text{I}$), demuestra $\lnot\lnot A$. El salto final a $A$ es la eliminación de la doble negación. La *reducción al absurdo* de las clases de matemáticas es este principio, y no es una de las once reglas. Que el intento falle no demuestra que no haya derivación; la sección 5.4 lo demostrará, y sin esfuerzo.

### Tres negaciones son una

Con las negaciones ocurre algo curioso: aunque dos no se pueden quitar, de tres sí se pueden quitar dos. $\lnot\lnot\lnot A \to \lnot A$ era el ejercicio 2.8, y el ejercicio 4.8 observó que su prueba es una contraposición:

```python
def triple_negation[A](nnn_a: Not[Not[Not[A]]]) -> Not[A]:
    return contrapositive(double_negation_intro, nnn_a)
```

```typescript
function tripleNegation<A>(nnnA: Not<Not<Not<A>>>): Not<A> {
  return contrapositive(doubleNegationIntro, nnnA);
}
```

`double_negation_intro` prueba $A \to \lnot\lnot A$; al contraponerla se obtiene $\lnot\lnot\lnot A \to \lnot A$. Léelo como un caso particular de la doble negación: $\lnot\lnot(\lnot A) \to \lnot A$. Para las fórmulas que *empiezan por una negación*, la eliminación de la doble negación sí es demostrable. Tiene sentido: una prueba de $\lnot A$ es un método que no entrega ningún dato, solo lleva de $A$ al absurdo, y por eso no hay nada que el paso por la doble negación pueda haber perdido. La reducción al absurdo es constructiva cuando lo que se quiere demostrar es una negación.

### El resultado central: $\lnot\lnot(A \lor \lnot A)$

El tercero excluido no es demostrable, pero su doble negación sí. Dicho con la lectura de antes: nadie podrá nunca refutar el tercero excluido, para ninguna $A$. Este es el ejemplo trabajado del capítulo, y lo hacemos entero: búsqueda, derivación, término y programa.

**La búsqueda.** Hay que derivar $\lnot(A \lor \lnot A) \to \bot$. Tras un ($\to\text{I}$) tenemos en el contexto la hipótesis $k : \lnot(A \lor \lnot A)$, y hay que llegar a $\bot$. La única manera de obtener $\bot$ es usar $k$, y para eso hay que darle una prueba de $A \lor \lnot A$. Parece que estamos donde empezamos, pero no: ahora tenemos $k$. Probemos el lado derecho, $\lnot A$. Hay que suponer $a : A$ y llegar a $\bot$. Y con $a$ en la mano sí sabemos probar $A \lor \lnot A$, por el lado izquierdo, y dárselo a $k$.

**La derivación**, con los términos anotados como en la sección 4.5. (Desde ahora escribimos directamente la fórmula en el lugar del tipo, $A \lor B$ por $A + B$, $\bot$ por $\mathbf{0}$, $\lnot A$ por $A \to \mathbf{0}$: la tabla de la sección 4.2 dice que son lo mismo.) $\Gamma$ es el contexto $k : \lnot(A \lor \lnot A)$:

| N.º | Juicio de tipado | Regla lógica |
|---|---|---|
| 1 | $\Gamma,\ a : A \vdash k : \lnot(A \lor \lnot A)$ | Hip |
| 2 | $\Gamma,\ a : A \vdash a : A$ | Hip |
| 3 | $\Gamma,\ a : A \vdash \mathsf{in}_1\, a : A \lor \lnot A$ | $\lor\text{I}_1$, de 2 |
| 4 | $\Gamma,\ a : A \vdash k\ (\mathsf{in}_1\, a) : \bot$ | $\to\text{E}$, de 1 y 3 |
| 5 | $\Gamma \vdash \lambda a.\, k\ (\mathsf{in}_1\, a) : \lnot A$ | $\to\text{I}$, de 4 |
| 6 | $\Gamma \vdash \mathsf{in}_2\, (\lambda a.\, k\ (\mathsf{in}_1\, a)) : A \lor \lnot A$ | $\lor\text{I}_2$, de 5 |
| 7 | $\Gamma \vdash k : \lnot(A \lor \lnot A)$ | Hip |
| 8 | $\Gamma \vdash k\ (\mathsf{in}_2\, (\lambda a.\, k\ (\mathsf{in}_1\, a))) : \bot$ | $\to\text{E}$, de 7 y 6 |
| 9 | $\vdash \lambda k.\, k\ (\mathsf{in}_2\, (\lambda a.\, k\ (\mathsf{in}_1\, a))) : \lnot\lnot(A \lor \lnot A)$ | $\to\text{I}$, de 8 |

**El programa.** El tipo $\lnot\lnot(A \lor \lnot A)$ es el de una función que recibe $k$ y devuelve un imposible:

```python
def not_not_excluded_middle[A](k: Not[ExcludedMiddle[A]]) -> Never:
    def not_a(a: A) -> Never:
        k(Left(a))

    k(Right(not_a))
```

```typescript
function notNotExcludedMiddle<A>(k: Not<ExcludedMiddle<A>>): never {
  return k({ tag: "right", value: (a) => k({ tag: "left", value: a }) });
}
```

Pasa mypy, pyright y tsc en modo estricto, sin una sola trampa. Compara `not_a` con la función del mismo nombre en el intento fallido de la sección 5.1. Allí, con un `a` en la mano, no había forma de producir un imposible. Aquí sí, porque tenemos `k`, que convierte en imposible cualquier prueba del tercero excluido, y con `a` esa prueba es `Left(a)`.

**La lectura.** La hipótesis $k$ se usa dos veces, en las líneas 1 y 7, y ahí está el truco. Imagina que $k$ es un adversario que presume de poder refutar cualquier respuesta a «¿$A$ o no $A$?». Le contestamos «no $A$», y como justificación le entregamos `not_a`. Si el adversario usa esa justificación, es que ha encontrado un $a : A$ con el que desmentirnos; entonces `not_a` toma ese mismo $a$, cambia la respuesta a «$A$, y aquí lo tienes», y se la vuelve a presentar. En cualquier caso, el imposible lo fabrica $k$. El programa no decide nunca entre $A$ y $\lnot A$: responde una cosa y la cambia con la información que le dé quien intente refutarlo. Volveremos a ver este comportamiento en la sección 5.5.

> **Proposición.** Para toda fórmula $A$, $\vdash \lnot\lnot(A \lor \lnot A)$ es derivable con las once reglas. En consecuencia, $\vdash \lnot(A \lor \lnot A)$ no es derivable para ninguna $A$.

La consecuencia sale de la consistencia (sección 2.7): si las dos fueran derivables, un ($\to\text{E}$) daría $\vdash \bot$. La lógica intuicionista no puede demostrar el tercero excluido, pero tampoco puede negar ni un solo caso de él.

> **Para profundizar.** Lo que ocurre con el tercero excluido ocurre con todo. El *teorema de Glivenko* (1929) dice que una fórmula proposicional $A$ es clásicamente demostrable si y solo si $\lnot\lnot A$ es intuicionistamente demostrable. La lógica clásica entera vive dentro de la intuicionista, detrás de una doble negación. Por eso es engañoso llamar «más débil» a la lógica intuicionista: expresa todo lo que la clásica demuestra, y además distingue entre $A$ y $\lnot\lnot A$, que para la clásica son lo mismo.

## 5.4 Tercero excluido, doble negación y ley de Peirce

### Tres principios

Ya tenemos dos principios clásicos que las once reglas no dan. Hay un tercero, menos conocido, que tiene interés porque en él solo aparece la implicación:

| Nombre | Fórmula |
|---|---|
| tercero excluido | $A \lor \lnot A$ |
| eliminación de la doble negación | $\lnot\lnot A \to A$ |
| ley de Peirce | $((A \to B) \to A) \to A$ |

La *ley de Peirce* (Peirce's law) debe su nombre al lógico Charles Sanders Peirce. Es una tautología: si $A$ es verdadera, la implicación final lo es; si $A$ es falsa, $A \to B$ es verdadera, luego $(A \to B) \to A$ es falsa, y la implicación completa vuelve a ser verdadera. Como razonamiento dice: «si para demostrar $A$ me basta con suponer que $A$ implica alguna otra cosa, entonces $A$». Cuesta verle el sentido, y no es casualidad: lo tiene como programa, y la sección 5.5 lo enseña.

Les damos nombre a los tipos de los dos nuevos, como hicimos con `ExcludedMiddle`:

```python
type DoubleNegationElim[A] = Callable[[Not[Not[A]]], A]
type Peirce[A, B] = Callable[[Callable[[Callable[[A], B]], A]], A]
```

```typescript
type DoubleNegationElim<A> = (nnA: Not<Not<A>>) => A;
type Peirce<A, B> = (f: (k: (a: A) => B) => A) => A;
```

### Programar con un oráculo

Ninguno de los tres tipos tiene un habitante genérico. Pero nada impide escribir funciones que *reciban* uno como argumento. Una función con un parámetro `em: ExcludedMiddle[A]` no afirma que el tercero excluido valga: dice «si alguien me da una respuesta para esta `A`, yo hago esto con ella». Es, en la lógica, una derivación con $A \lor \lnot A$ en el contexto, como hipótesis. Llamaremos *oráculo* a ese argumento, porque no preguntamos de dónde sale.

Con oráculos se puede medir la fuerza relativa de los principios: si con un oráculo del primero se construye un habitante del segundo, el primero implica el segundo.

**Del tercero excluido a la doble negación.** Supongamos una respuesta `em` para `A` y una prueba `nn_a` de $\lnot\lnot A$. Si la respuesta es «$A$», ya está. Si es «$\lnot A$», tenemos a la vez $\lnot A$ y $\lnot\lnot A$, que se contradicen, y de lo falso sale lo que haga falta. En el contexto $\Gamma$ formado por $s : A \lor \lnot A$ y $n : \lnot\lnot A$:

| N.º | Juicio de tipado | Regla lógica |
|---|---|---|
| 1 | $\Gamma \vdash s : A \lor \lnot A$ | Hip |
| 2 | $\Gamma,\ a : A \vdash a : A$ | Hip |
| 3 | $\Gamma,\ m : \lnot A \vdash n : \lnot\lnot A$ | Hip |
| 4 | $\Gamma,\ m : \lnot A \vdash m : \lnot A$ | Hip |
| 5 | $\Gamma,\ m : \lnot A \vdash n\ m : \bot$ | $\to\text{E}$, de 3 y 4 |
| 6 | $\Gamma,\ m : \lnot A \vdash \mathsf{absurd}\ (n\ m) : A$ | $\bot\text{E}$, de 5 |
| 7 | $\Gamma \vdash \mathsf{case}\ s\ \mathsf{of}\ \mathsf{in}_1\, a \Rightarrow a;\ \mathsf{in}_2\, m \Rightarrow \mathsf{absurd}\ (n\ m) : A$ | $\lor\text{E}$, de 1, 2 y 6 |

```python
def dne_from_em[A](em: ExcludedMiddle[A], nn_a: Not[Not[A]]) -> A:
    match em:
        case Left(value=a):
            return a
        case Right(value=not_a):
            return absurd(nn_a(not_a))
        case _:
            assert_never(em)
```

```typescript
function dneFromEm<A>(em: ExcludedMiddle<A>, nnA: Not<Not<A>>): A {
  switch (em.tag) {
    case "left":
      return em.value;
    case "right":
      return absurd(nnA(em.value));
    default:
      return absurd(em);
  }
}
```

Es casi el silogismo disyuntivo de la sección 4.5. Aquí se ve bien para qué sirve el oráculo: el `match` necesita un valor que examinar, y ese valor es la decisión que nosotros no sabíamos tomar.

**De la doble negación al tercero excluido.** En esta dirección el trabajo ya está hecho. La sección 5.3 construyó un habitante de $\lnot\lnot(A \lor \lnot A)$. Un oráculo de la doble negación le quita las dos negaciones:

```python
def em_from_dne[A](dne: DoubleNegationElim[ExcludedMiddle[A]]) -> ExcludedMiddle[A]:
    return dne(not_not_excluded_middle)
```

```typescript
function emFromDne<A>(dne: DoubleNegationElim<ExcludedMiddle<A>>): ExcludedMiddle<A> {
  return dne(notNotExcludedMiddle);
}
```

Mira el tipo del oráculo: es `DoubleNegationElim[ExcludedMiddle[A]]`, y no `DoubleNegationElim[A]`. Para obtener el tercero excluido de $A$ hace falta la doble negación aplicada a otra fórmula, $A \lor \lnot A$. Volveremos sobre ello.

**Del tercero excluido a la ley de Peirce.** Tenemos `em` y una función `f` que promete un `A` a cambio de una función de `A` en `B`. Si el oráculo dice «$A$», ya tenemos el `A`. Si dice «$\lnot A$», podemos fabricar la función que `f` pide, porque de un `A` y su refutación sale cualquier cosa, también un `B`:

```python
def peirce_from_em[A, B](em: ExcludedMiddle[A], f: Callable[[Callable[[A], B]], A]) -> A:
    match em:
        case Left(value=a):
            return a
        case Right(value=not_a):

            def g(a: A) -> B:
                return absurd(not_a(a))

            return f(g)
        case _:
            assert_never(em)
```

```typescript
function peirceFromEm<A, B>(em: ExcludedMiddle<A>, f: (k: (a: A) => B) => A): A {
  switch (em.tag) {
    case "left":
      return em.value;
    case "right": {
      const notA = em.value;
      return f((a) => absurd(notA(a)));
    }
    default:
      return absurd(em);
  }
}
```

**De la ley de Peirce a la doble negación.** Tomamos la ley de Peirce con $\bot$ en el lugar de $B$; queda $(\lnot A \to A) \to A$. Para usarla hay que dar una función de $\lnot A$ en $A$, y con $\lnot\lnot A$ en la mano es fácil: una refutación de $A$ choca con $\lnot\lnot A$.

```python
def dne_from_peirce[A](peirce: Peirce[A, Never], nn_a: Not[Not[A]]) -> A:
    def f(not_a: Not[A]) -> A:
        return absurd(nn_a(not_a))

    return peirce(f)
```

```typescript
function dneFromPeirce<A>(peirce: Peirce<A, never>, nnA: Not<Not<A>>): A {
  return peirce((notA) => absurd(nnA(notA)));
}
```

### El resultado

Las funciones cierran un ciclo: del tercero excluido se obtiene Peirce, de Peirce la doble negación, y de la doble negación el tercero excluido. Cada una transcribe una derivación con una hipótesis de más; hemos escrito la tabla de una, y el ejercicio 5.4 pide otra.

> **Teorema (Equivalencia de los principios clásicos).** Añadir a las once reglas, como esquema válido para todas las fórmulas, cualquiera de estos tres principios da el mismo sistema, la lógica clásica: el tercero excluido, la eliminación de la doble negación o la ley de Peirce.

De aquí sale, por fin, lo que la sección 5.3 dejó pendiente:

> **Corolario.** Ni $\lnot\lnot p \to p$ ni $((p \to q) \to p) \to p$, con $p$ y $q$ letras proposicionales, son demostrables con las once reglas.

*Demostración.* Si $\vdash \lnot\lnot p \to p$ tuviera una derivación, sustituyendo en toda ella la letra $p$ por la fórmula $p \lor \lnot p$ se obtendría otra derivación correcta, porque las reglas no miran dentro de las letras. Sería una derivación de $\vdash \lnot\lnot(p \lor \lnot p) \to (p \lor \lnot p)$. Con la proposición de la sección 5.3 y un ($\to\text{E}$), tendríamos $\vdash p \lor \lnot p$, que no es derivable (sección 2.7). Es el razonamiento de `em_from_dne`. Para la ley de Peirce, `dne_from_peirce` reduce el caso al anterior, sustituyendo $q$ por $\bot$. ∎

En programas: no existe ningún habitante total y genérico de `DoubleNegationElim[A]` ni de `Peirce[A, B]`. Si existiera, `em_from_dne` (precedida de `dne_from_peirce` en el caso de Peirce) lo convertiría en el `excluded_middle` imposible.

> **Advertencia (equivalentes como principios, no fórmula a fórmula).** El teorema compara *esquemas*: quien admite uno para todas las fórmulas obtiene los otros para todas las fórmulas. No dice que, para una $A$ fija, las tres fórmulas se impliquen entre sí. `dne_from_em` sí funciona fórmula a fórmula: de $A \lor \lnot A$ se sigue $\lnot\lnot A \to A$ con la misma $A$. El recíproco no: `em_from_dne` necesitó la doble negación de *otra* fórmula. De hecho, $\lnot\lnot A \to A$ es demostrable para toda $A$ que empiece por una negación (sección 5.3), y $A \lor \lnot A$ no lo es ni siquiera para esas.

La dirección que sí funciona fórmula a fórmula tiene una consecuencia práctica, que reaparecerá en Lean: **si una proposición es decidible, se puede demostrar por reducción al absurdo sin salir de la lógica constructiva.** Basta con pasarle a `dne_from_em` el procedimiento de decisión en lugar de un oráculo.

Hay más principios que solo valen clásicamente, todos demostrables con un oráculo: una ley de De Morgan que el ejercicio 4.4 no pedía, $\lnot(A \land B) \to \lnot A \lor \lnot B$ (su recíproca sí es demostrable); la implicación como disyunción, $(A \to B) \to \lnot A \lor B$; y el recíproco de la contraposición, $(\lnot B \to \lnot A) \to (A \to B)$. Son los ejercicios 5.5 y 5.6.

## 5.5 Lo clásico como efecto de control: call/cc

Durante veinte años se pensó que la correspondencia de Curry-Howard terminaba en la lógica intuicionista, y que la clásica no tenía contenido computacional. En 1990, Timothy Griffin descubrió que sí lo tiene, y que los programadores llevaban tiempo usándolo. Esta sección lo cuenta de manera informal; nada de lo que sigue en el libro depende de ella.

### Continuaciones

En cualquier punto de la ejecución de un programa hay algo que queda por hacer con el valor que se está calculando: asignarlo, pasárselo a otra función, imprimirlo, seguir hasta el final. A ese «resto del cálculo», visto como una función que recibe el valor y hace todo lo demás, se le llama *continuación* (continuation). Normalmente es invisible: está repartida entre la pila de llamadas y el punto del código por el que se va.

Algunos lenguajes dejan al programador capturarla. El operador más conocido se llama *call/cc*, abreviatura de *call with current continuation*, y viene del lenguaje Scheme. `call_cc(f)` llama a la función `f` pasándole como argumento la continuación actual, `k`, convertida en una función corriente. Dentro de `f` pueden ocurrir dos cosas:

- `f` termina normalmente y devuelve un valor `a`. Entonces `call_cc(f)` vale `a`.
- `f` llama a `k(a)` en algún momento. Entonces se abandona lo que `f` estuviera haciendo y `call_cc(f)` vale `a`, como si `f` hubiera devuelto `a` en ese instante.

Los operadores que alteran así el orden normal de ejecución se llaman *operadores de control* (control operators). Las excepciones son parientes modestos de call/cc.

¿Qué tipo tiene? Si `call_cc(f)` debe valer un `A`, la continuación `k` espera un `A`. Y como `k` no vuelve nunca al sitio desde el que se la llama, su tipo de retorno puede ser cualquiera, llamémoslo `B`. Luego `f` recibe una función de `A` en `B` y devuelve un `A`, y el operador completo tiene el tipo

$$((A \to B) \to A) \to A.$$

Es la ley de Peirce. La frase que no se entendía en la sección 5.4, «si me basta suponer que $A$ implica otra cosa para obtener $A$, entonces $A$», es la descripción de un salto: `f` trabaja con una puerta de salida en la mano, y tanto si la usa como si no, sale un `A`.

### Una simulación con excepciones

Python y TypeScript no tienen call/cc, pero una parte de su comportamiento se puede imitar con excepciones:

```python
def call_cc[A, B](f: Callable[[Callable[[A], B]], A]) -> A:
    class Escape(Exception):
        def __init__(self, value: A) -> None:
            self.value = value

    def k(a: A) -> B:
        raise Escape(a)

    try:
        return f(k)
    except Escape as escape:
        return escape.value
```

```typescript
function callCC<A, B>(f: (k: (a: A) => B) => A): A {
  class Escape {
    constructor(readonly value: A) {}
  }
  const k = (a: A): B => {
    throw new Escape(a);
  };
  try {
    return f(k);
  } catch (escape) {
    if (escape instanceof Escape) {
      return escape.value;
    }
    throw escape;
  }
}
```

La clase `Escape` se define dentro de la función para que cada llamada a `call_cc` tenga la suya y no capture los saltos de otra. La continuación `k` guarda el valor en una excepción y la lanza; el `try` que rodea a `f(k)` la recoge. En TypeScript, `readonly value: A` en el constructor declara el campo y lo asigna a la vez.

> **Advertencia (esto es una ilustración).** `call_cc` usa `raise` y `throw`, que el pacto de la Parte I prohíbe, y con razón: la sección 4.6 demostró lo falso con ellos. Lo aceptamos aquí porque la excepción se lanza y se recoge dentro de la misma llamada, de modo que `call_cc(f)` acaba entregando un valor. Pero es una simulación parcial: `k` solo funciona mientras `f` se está ejecutando. Si `f` guarda `k` y alguien la llama más tarde, la excepción no encuentra quien la recoja (ejercicio 5.7). El call/cc de verdad no tiene esa limitación. Todo lo que hagamos con esta función es una analogía para entender una idea, no un resultado.

El uso más corriente de una continuación es salir antes de tiempo:

```python
def first_negative(xs: list[int]) -> int | None:
    def search(k: Callable[[int | None], None]) -> int | None:
        for x in xs:
            if x < 0:
                k(x)
        return None

    return call_cc(search)
```

```typescript
function firstNegative(xs: number[]): number | null {
  return callCC<number | null, void>((k) => {
    for (const x of xs) {
      if (x < 0) {
        k(x);
      }
    }
    return null;
  });
}
```

`first_negative([3, -1, 4, -5])` devuelve `-1`: al encontrarlo, `k(-1)` abandona el bucle. Si no hay negativos, `search` termina por su cuenta y devuelve `None`.

### El tercero excluido, ejecutado

Si call/cc habita la ley de Peirce, por el teorema de la sección 5.4 debe poder dar el tercero excluido. Lo construimos directamente, de una forma que la simulación soporta: una función que recibe «el resto del programa», `body`, que quiere usar una respuesta a «¿$A$ o no $A$?», y se la proporciona.

```python
def with_excluded_middle[A, C](body: Callable[[ExcludedMiddle[A]], C]) -> C:
    def f(k: Not[C]) -> C:
        def not_a(a: A) -> Never:
            k(body(Left(a)))

        return body(Right(not_a))

    return call_cc(f)
```

```typescript
function withExcludedMiddle<A, C>(body: (em: ExcludedMiddle<A>) => C): C {
  return callCC<C, never>((k) =>
    body({ tag: "right", value: (a) => k(body({ tag: "left", value: a })) }),
  );
}
```

Para ver qué hace, un `body` que examina la respuesta y, si le dicen que no hay enteros, protesta con uno:

```python
def report(em: ExcludedMiddle[int]) -> str:
    match em:
        case Left(value=n):
            return f"hay un entero: {n}"
        case Right(value=not_int):
            print("me dicen que no hay enteros; pruebo con el 42")
            return absurd(not_int(42))
        case _:
            assert_never(em)
```

```typescript
function report(em: ExcludedMiddle<number>): string {
  switch (em.tag) {
    case "left":
      return `hay un número: ${em.value}`;
    case "right":
      console.log("me dicen que no hay números; pruebo con el 42");
      return absurd(em.value(42));
    default:
      return absurd(em);
  }
}
```

Al ejecutar `print(with_excluded_middle(report))` sale esto:

```text
me dicen que no hay enteros; pruebo con el 42
hay un entero: 42
```

`with_excluded_middle` empieza apostando por la derecha: le dice a `report` que no hay enteros y le entrega una supuesta refutación, `not_int`. `report` la pone a prueba con el 42. Una refutación honrada tendría que producir en ese momento un imposible. Esta salta hacia atrás, vuelve a ejecutar `report` desde el principio, ahora con la respuesta `Left(42)`, y entrega ese resultado como resultado de todo. `report` se ha ejecutado dos veces, y la segunda ha recibido una respuesta fabricada con la información que ella misma dio en la primera.

Compara ahora `with_excluded_middle` con `not_not_excluded_middle` de la sección 5.3. Tienen la misma forma: se entrega `Right(not_a)`, y `not_a` vuelve a presentar `Left(a)` al mismo destinatario. El «adversario» $k$ de aquella lectura era la continuación, y el cambio de respuesta era un salto. La demostración constructiva de $\lnot\lnot(A \lor \lnot A)$ es el programa clásico del tercero excluido escrito de modo que el resto del cálculo se pasa como argumento, en lugar de capturarlo con un operador.

### Lo que se gana y lo que se pierde

> **Para profundizar.** El resultado formal, que no demostramos, es de Griffin (1990): si al cálculo lambda simplemente tipado se le añade un operador de control con las reglas de reducción adecuadas, los tipos habitados pasan a ser los teoremas de la lógica clásica. El operador que estudió Griffin tiene el tipo $\lnot\lnot A \to A$, y call/cc, el de la ley de Peirce.

La extensión no vuelve inconsistente al sistema: la lógica clásica no demuestra $\bot$, puesto que solo demuestra tautologías. Lo que se pierde es otra cosa, y `report` lo ha dejado ver. Con operadores de control, un valor `Right(not_a)` ya no garantiza que $A$ sea refutable: puede ser una apuesta, respaldada por un salto. La propiedad de la disyunción deja de valer. Un programa clásico de tipo $A \lor \lnot A$ existe, pero no es el oráculo de la sección 5.1: no contesta a la pregunta, solo se las arregla para no ser desmentido.

## 5.6 Qué hará Lean

Un lenguaje que quiera servir para las matemáticas no puede prohibir el tercero excluido, porque buena parte de las matemáticas publicadas lo usa. Uno que quiera que sus demostraciones sean programas no puede darlo por supuesto. Lean lo resuelve con tres decisiones, que aquí describimos en prosa; el desarrollo, con código, es el [capítulo 25](25-logica-clasica.md).

**Constructivo por defecto.** Las reglas que comprueba el núcleo de Lean son reglas de introducción y de eliminación como las del capítulo 2, ampliadas con los cuantificadores y los tipos de datos. No hay entre ellas ninguna regla (TE). Una demostración escrita solo con esas reglas es constructiva, y es un programa en el sentido fuerte: se puede evaluar, y si prueba una disyunción, dice de qué lado está. Todo lo que este capítulo ha derivado con las once reglas se podrá escribir en Lean tal cual.

**Lo clásico, como axioma.** Un *axioma* (axiom) es, en Lean, la declaración de que cierto tipo tiene un habitante, sin dar el término: una constante con nombre y sin definición, que el núcleo acepta porque se le ordena. Es la versión oficial de nuestros oráculos. La biblioteca estándar de Lean declara un número muy pequeño de axiomas, y a partir de ellos *demuestra* el tercero excluido, que queda disponible como un teorema llamado `Classical.em`. De él salen la doble negación y la reducción al absurdo, por los caminos de la sección 5.4. El capítulo 25 presenta esos axiomas y explica cómo de uno de ellos, un principio de elección, se llega con ayuda de los otros al tercero excluido.

Usar un axioma no rompe nada, por la separación que anunció la sección 4.7. El tercero excluido es una proposición, vive en `Prop`, y de las pruebas de una proposición solo importa que existan; al compilar se descartan. Un programa puede apoyarse en un teorema clásico para justificar que es correcto y ejecutarse igual, porque esa justificación no forma parte del código que se ejecuta. Lo que no puede hacer es *calcular* a partir de `Classical.em`: no hay término que evaluar, y no existe el salto hacia atrás de la sección 5.5. Si una definición necesita elegir un dato mediante un principio clásico, Lean exige declararla como no computable y no genera código para ella.

**Decidir es otra cosa que saber.** Para ejecutar un `if`, Lean necesita averiguar por qué rama ir, y para eso no le sirve saber que «la condición se cumple o no se cumple»: necesita el procedimiento de decisión de la sección 5.2. Por eso una condición de un `if` debe ser una proposición decidible, y Lean lo comprueba. Las dos nociones conviven: `Classical.em` dice que $A \lor \lnot A$ vale para toda $A$; `Decidable` dice que para *esta* $A$ hay además un programa que lo resuelve. La primera permite razonar por casos en una demostración; solo la segunda permite bifurcar un programa.

A todo esto se añade que los axiomas dejan rastro. Lean puede listar de qué axiomas depende un teorema, y con ello se sabe con exactitud si una demostración ha recurrido a un principio clásico. En la Parte I hemos tenido que averiguarlo leyendo; en Lean se le pregunta al sistema (capítulos 19 y 21).

¿Y este libro? Hasta el capítulo 24, el libro procura demostrar sin el tercero excluido, y el capítulo 21 enseña a comprobarlo, porque algunas herramientas automáticas introducen axiomas por su cuenta. No es por purismo: es que así cada demostración se puede leer como el programa que es, y esa lectura es el hilo del libro. El capítulo 25 abre la puerta a lo clásico, y a partir de él, con la biblioteca matemática Mathlib, se usa con naturalidad.

> **Intuición.** No hay que elegir bando. La lógica clásica demuestra más teoremas con menos trabajo; la constructiva entrega más información con cada teorema: el lado de la disyunción, el testigo, el programa. Lean deja usar las dos y lleva la cuenta de cuál se ha usado.

## 5.7 Nota histórica y lecturas

### Las personas

El capítulo 1 resumió la historia de la correspondencia en un párrafo. Ya conoces lo suficiente para completarlo.

El desacuerdo sobre el tercero excluido es más antiguo que los ordenadores. L. E. J. Brouwer sostuvo desde 1908 que no era legítimo aplicarlo a conjuntos infinitos, donde no cabe comprobar los casos uno a uno, y llamó *intuicionismo* a su filosofía de las matemáticas. Brouwer desconfiaba de la formalización; fue su alumno Arend Heyting quien, en 1930, dio las reglas de la lógica intuicionista. Andréi Kolmogórov propuso en 1932 leer cada fórmula como un problema y cada demostración como su solución, que es la tabla BHK de la sección 2.1. El propio Kolmogórov había mostrado en 1925 que la lógica clásica se puede traducir dentro de la intuicionista insertando dobles negaciones. Valeri Glivenko lo precisó en 1929 para la lógica proposicional, con el teorema que citamos en la sección 5.3, y Kurt Gödel y Gerhard Gentzen lo extendieron a la aritmética, cada uno por su lado, en 1933.

Gentzen publicó la deducción natural en 1935, en dos versiones: una intuicionista y otra clásica, que solo se diferenciaba de la primera por tener el tercero excluido. Es la presentación que hemos seguido. Alonzo Church dio la versión con tipos simples de su cálculo lambda en 1940, y Dag Prawitz demostró la normalización de la deducción natural en 1965. Que las dos líneas eran la misma lo vieron Haskell Curry y William Howard, como contó el capítulo 1. Curry lo vio en otro par de sistemas, los axiomas de Hilbert y la lógica combinatoria (ejercicio 4.10); Howard, en los dos de este libro.

La lógica clásica entró en la correspondencia con el artículo de Timothy Griffin de 1990 sobre los operadores de control, del que trata la sección 5.5. Y la correspondencia pasó de ser una observación a ser un método de trabajo cuando se diseñaron lenguajes a partir de ella: la teoría de tipos de Per Martin-Löf, en los años setenta, y el cálculo de construcciones de Thierry Coquand y Gérard Huet, en los ochenta, del que desciende la lógica de Lean.

### Lecturas recomendadas

Dos textos, de dificultad muy distinta, para quien quiera seguir:

- Philip Wadler, «Propositions as Types», *Communications of the ACM*, 58(12):75–84, 2015. Es un artículo de divulgación, de diez páginas, escrito para programadores. Recorre la historia que acabamos de resumir y presenta la deducción natural y el cálculo lambda lado a lado. Con lo que sabes tras estos cinco capítulos se lee sin tropiezos, y es la mejor lectura complementaria de la Parte I.
- Morten Heine Sørensen y Paweł Urzyczyn, *Lectures on the Curry-Howard Isomorphism*, Elsevier, 2006 (volumen 149 de la colección *Studies in Logic and the Foundations of Mathematics*). Es un libro de texto de posgrado. Contiene las demostraciones que aquí hemos enunciado sin probar (normalización, normalización fuerte, completitud, el teorema de Glivenko), un capítulo sobre la lógica clásica y los operadores de control, y la extensión de la correspondencia a los cuantificadores y a los tipos dependientes. Es exigente, y sirve como obra de consulta.

Y, para practicar, un juego:

- Juan Manuel Serrano, *The Curry–Howard Game*, en `https://jserranohidalgo.github.io/curry-howard-game/` (versión 0.4.0, consultada en diciembre de 2026). Se da una fórmula y hay que demostrarla rellenando huecos, como en la tabla de la sección 4.1, o establecer que no tiene demostración. Su primer juego usa las once reglas del capítulo 2, está en español, y un interruptor cambia en cualquier momento entre la derivación y el programa sin alterar la partida. Dos avisos. Dibuja las derivaciones sin contextos, con las hipótesis descargadas entre corchetes, que es la tipografía del «Para profundizar» de la sección 2.5. Y una refutación, en el juego, consiste en agotar los movimientos posibles. Que eso baste para concluir que no hay demostración no es evidente: descansa en resultados como el teorema de normalización de la sección 2.7.

### Fin de la Parte I

La Parte I ha separado dos preguntas que suelen mezclarse, y con ellas se ordena todo lo visto. Una es *qué se puede enunciar*. La otra, *qué cuenta como demostración*.

| | Demostrar es construir (lógica intuicionista) | Se admite además el tercero excluido (lógica clásica) |
|---|---|---|
| **Solo proposiciones**: $\land$, $\lor$, $\to$, $\bot$ | Las once reglas del capítulo 2 y el cálculo lambda del capítulo 3. Cada demostración es un programa total | Demuestra exactamente las tautologías. Sus demostraciones ya no dicen siempre de qué lado está una disyunción |
| **También «para todo» y «existe»**, sobre valores | Hacen falta tipos dependientes (sección 4.2). Lean razona así por defecto | Lo mismo, con un axioma más. En Lean, `Classical.em` (sección 5.6) |

Python y TypeScript se quedan en la fila de arriba, y ni siquiera allí son de fiar, porque no son totales. Lean trabaja en la de abajo: en la columna izquierda mientras no se le pida otra cosa, y en la derecha cuando se le pide.

Bajar de fila es lo que permite hablar de programas: «esta función ordena cualquier lista» empieza por «para toda lista», y exige tipos que mencionen valores. Quedarse en la columna izquierda es lo que permite ejecutar las demostraciones, y exige prescindir del tercero excluido, o al menos saber cuándo se ha usado.

Con este capítulo termina la parte del libro que se hace con lápiz, papel y dos lenguajes prestados. Has visto qué es una demostración formal y qué es un programa tipado, que los dos son el mismo objeto, y qué lógica resulta de tomarse esa identidad en serio. También has visto por qué Python y TypeScript solo pueden ilustrar la idea: no son totales, sus tipos no pueden hablar de valores y sus verificadores no están hechos para que uno se fíe de ellos. Lean cumple las tres condiciones, pero antes de demostrar con él hay que aprender a programar en él, y eso es la Parte II. Empieza por la instalación ([capítulo 6](06-instalacion-y-entorno.md)) y recorre Lean como lenguaje funcional: funciones, tipos de datos, recursión, polimorfismo, efectos y un pequeño proyecto. La lógica no desaparece: las construcciones irán acompañadas de su lectura como reglas de demostración, y cuando en el [capítulo 14](14-conectivas-en-lean.md) vuelvan `swap`, `compose` y los demás, ahora como teoremas, descubrirás que ya sabías escribirlos.

## Ejercicios

Las plantillas de los ejercicios de programación están en `codigo/cap05_ejercicios.py` y `codigo/cap05_ejercicios.ts`, con la convención de siempre: se trata de sustituir cada `raise NotImplementedError` o `throw new Error("por hacer")` por una implementación sin trampas. En Python, escribe las funciones interiores con `def` anotados. Las soluciones están en [F-soluciones-05.md](F-soluciones-05.md).

**Ejercicio 5.1 (★).** Clasifica cada fórmula en una de estas tres clases: (a) demostrable con las once reglas; (b) no demostrable con las once reglas, pero sí clásicamente; (c) no demostrable ni siquiera clásicamente. Las letras $p$ y $q$ son letras proposicionales distintas. Justifica cada respuesta en una línea, citando el resultado del libro en que te apoyas.

1. $p \to \lnot\lnot p$
2. $\lnot\lnot p \to p$
3. $\lnot\lnot\lnot p \to \lnot p$
4. $\lnot(p \lor \lnot p)$
5. $\lnot\lnot(p \lor \lnot p)$
6. $((p \to q) \to p) \to p$
7. $\lnot\lnot\lnot\lnot p \to \lnot\lnot p$
8. $(p \to q) \to (q \to p)$

**Ejercicio 5.2 (★).** El tercero excluido y la doble negación, para proposiciones concretas. Implementa las tres funciones y di, para cada una, qué fórmula demuestra y por qué aquí sí se puede elegir un lado.

```python
def em_unit() -> ExcludedMiddle[None]:
    raise NotImplementedError


def em_contradiction[A]() -> ExcludedMiddle[tuple[A, Not[A]]]:
    raise NotImplementedError


def dne_never(nn: Not[Not[Never]]) -> Never:
    raise NotImplementedError
```

**Ejercicio 5.3 (★★).** Dos hechos constructivos sobre la doble negación.

1. Implementa `not_not_map`, que demuestra $(A \to B) \to \lnot\lnot A \to \lnot\lnot B$. Pista: `contrapositive`, y contraponer otra vez a mano.
2. Implementa `not_not_dne`, que demuestra $\lnot\lnot(\lnot\lnot A \to A)$: tampoco la eliminación de la doble negación se puede refutar. Pista: sigue el patrón de `not_not_excluded_middle`; la hipótesis `k` se usa dos veces.

```python
def not_not_map[A, B](f: Callable[[A], B], nn_a: Not[Not[A]]) -> Not[Not[B]]:
    raise NotImplementedError


def not_not_dne[A](k: Not[DoubleNegationElim[A]]) -> Never:
    raise NotImplementedError
```

**Ejercicio 5.4 (★★).** Completa el cuadro de equivalencias de la sección 5.4 con las dos conversiones directas que faltan.

1. Implementa `em_from_peirce` y `peirce_from_dne`.
2. Escribe la derivación anotada con términos, en forma de lista, que corresponde a `em_from_peirce`. Toma como contexto la hipótesis $c : ((A \lor \lnot A \to \bot) \to A \lor \lnot A) \to A \lor \lnot A$.
3. ¿Cuáles de las seis conversiones usan `absurd`? ¿Qué pasa con `em_from_peirce` si se pone una fórmula cualquiera $B$ en el lugar de $\bot$?

```python
def em_from_peirce[A](peirce: Peirce[ExcludedMiddle[A], Never]) -> ExcludedMiddle[A]:
    raise NotImplementedError


def peirce_from_dne[A, B](dne: DoubleNegationElim[A], f: Callable[[Callable[[A], B]], A]) -> A:
    raise NotImplementedError
```

**Ejercicio 5.5 (★★).** Dos tautologías que necesitan un oráculo.

1. Implementa `de_morgan_classical`, que demuestra $\lnot(A \land B) \to \lnot A \lor \lnot B$ con un oráculo del tercero excluido para $A$, e `implies_to_or`, que demuestra $(A \to B) \to \lnot A \lor B$ con el mismo oráculo.
2. Explica, con la lectura BHK, por qué ninguna de las dos se puede programar sin el oráculo: ¿qué tendría que decidir la función, y con qué información?
3. La implicación recíproca de la segunda, $\lnot A \lor B \to (A \to B)$, ¿necesita oráculo? Escribe su término de prueba.

```python
def de_morgan_classical[A, B](em: ExcludedMiddle[A], not_and: Not[tuple[A, B]]) -> Either[Not[A], Not[B]]:
    raise NotImplementedError


def implies_to_or[A, B](em: ExcludedMiddle[A], f: Callable[[A], B]) -> Either[Not[A], B]:
    raise NotImplementedError
```

**Ejercicio 5.6 (★★★).** El recíproco de la contraposición, $(\lnot B \to \lnot A) \to (A \to B)$, es otro principio clásico. Demuestra que, como esquema, equivale a la eliminación de la doble negación.

1. Implementa `contrapositive_converse`, que lo obtiene de un oráculo de la doble negación para $B$.
2. Implementa `dne_from_contrapositive_converse`, que obtiene la doble negación para $B$ de un oráculo del recíproco de la contraposición. ¿Para qué fórmula, en el lugar de $A$, hay que pedir el oráculo? La solución cabe en una línea y usa una función de la sección 5.3.
3. Deduce que $(\lnot q \to \lnot p) \to (p \to q)$ no es demostrable con las once reglas.

```python
type ContrapositiveConverse[A, B] = Callable[[Callable[[Not[B]], Not[A]]], Callable[[A], B]]


def contrapositive_converse[A, B](dne: DoubleNegationElim[B], f: Callable[[Not[B]], Not[A]], a: A) -> B:
    raise NotImplementedError


def dne_from_contrapositive_converse[B](cc: ContrapositiveConverse[Not[Not[B]], B]) -> DoubleNegationElim[B]:
    raise NotImplementedError
```

**Ejercicio 5.7 (★★).** Sobre la simulación de call/cc. Aquí no hay nada que implementar.

1. Predice, sin ejecutarlo, qué imprime este programa, y en qué orden. Después compruébalo.
2. La función `keep` devuelve la respuesta que recibe, sin examinarla. ¿Qué valor es `kept`? ¿Qué ocurre si después alguien hace un análisis por casos sobre `kept` y, en la rama derecha, llama a la refutación con el 42? Explica por qué, y qué haría en ese mismo punto un call/cc de verdad.
3. ¿Qué dice el apartado anterior sobre la propiedad de la disyunción en un lenguaje con operadores de control?

```python
def guess(em: ExcludedMiddle[str]) -> int:
    match em:
        case Left(value=s):
            print("izquierda:", s)
            return len(s)
        case Right(value=not_str):
            print("derecha")
            return absurd(not_str("hola"))
        case _:
            assert_never(em)


print(with_excluded_middle(guess))


def keep(em: ExcludedMiddle[int]) -> ExcludedMiddle[int]:
    return em


kept = with_excluded_middle(keep)
```

**Ejercicio 5.8 (★★★).** De lápiz y papel. El *tercero excluido débil* es $\lnot A \lor \lnot\lnot A$.

1. Comprueba que es una tautología y que se sigue del tercero excluido (¿aplicado a qué fórmula?).
2. Demuestra que $\lnot p \lor \lnot\lnot p$, con $p$ una letra proposicional, no es demostrable con las once reglas. Usa la propiedad de la disyunción del ejercicio 2.9.
3. Demuestra, en cambio, que $\lnot\lnot(\lnot p \lor \lnot\lnot p)$ sí lo es, sin escribir ninguna derivación nueva.

## Resumen

- El tercero excluido no tiene programa total y genérico: tendría que dar la misma etiqueta para toda `A`, y cualquiera de las dos habita el tipo vacío para alguna `A`. Leído como programa, $A \lor \lnot A$ es un oráculo que decide cualquier pregunta.
- La lógica clásica es la de las once reglas más la regla (TE), y demuestra exactamente las tautologías. La intuicionista, o constructiva, es la de las once reglas solas.
- La disyunción intuicionista promete decir cuál de las dos; la clásica, solo que no fallan ambas. Una demostración constructiva entrega lo que afirma: el lado de un «o», el testigo de un «existe».
- No demostrable no es falso. Para las proposiciones decidibles, las que tienen un procedimiento de decisión, el tercero excluido se demuestra constructivamente.
- Sí son demostrables $A \to \lnot\lnot A$, $\lnot\lnot\lnot A \to \lnot A$ y $\lnot\lnot(A \lor \lnot A)$. El programa de esta última responde «no $A$» y cambia de respuesta si le traen un $A$.
- Tercero excluido, eliminación de la doble negación y ley de Peirce son equivalentes como esquemas: un oráculo de uno se convierte en uno de los otros. Por eso ninguno es demostrable con las once reglas. La reducción al absurdo es la eliminación de la doble negación; es constructiva para negaciones y para proposiciones decidibles.
- La ley de Peirce es el tipo de call/cc. Con operadores de control, un lenguaje tipado da la lógica clásica (Griffin, 1990): sigue siendo consistente, pero una prueba de «o» deja de decidir. La simulación con excepciones es solo una ilustración.
- Lean es constructivo en su núcleo y ofrece el tercero excluido como teorema que depende de axiomas, sin contenido computacional. Decidir (`Decidable`) es distinto de saber (`Classical.em`), y Lean puede listar los axiomas que usa cada teorema.

## Conceptos introducidos

- Alias `ExcludedMiddle`; argumento de uniformidad; el tercero excluido como oráculo (sección 5.1)
- Lógica clásica (classical logic): las once reglas más (TE); clásicamente e intuicionistamente demostrable; completitud, enunciada (sección 5.1)
- Disyunción intuicionista frente a clásica; demostración constructiva (constructive); lógica constructiva (sección 5.2)
- Proposición decidible (decidable), informal; `decide_even` (sección 5.2)
- Eliminación de la doble negación, $\lnot\lnot A \to A$; reducción al absurdo; el intento fallido `double_negation_elim`; `double_negation_intro`, `triple_negation` (sección 5.3)
- $\lnot\lnot(A \lor \lnot A)$: derivación, término y programa `not_not_excluded_middle`; teorema de Glivenko, enunciado (sección 5.3)
- Ley de Peirce (Peirce's law); alias `DoubleNegationElim` y `Peirce`; oráculo como hipótesis (sección 5.4)
- `dne_from_em`, `em_from_dne`, `peirce_from_em`, `dne_from_peirce`; equivalencia de los tres principios como esquemas; no derivabilidad de la doble negación y de Peirce (sección 5.4)
- Continuación (continuation); operador de control (control operator); call/cc y su tipo; `call_cc` simulado con excepciones; `with_excluded_middle`; resultado de Griffin, enunciado (sección 5.5)
- Postura de Lean, en prosa: núcleo constructivo; axioma (axiom); `Classical.em`, solo nombrado; definiciones no computables; `Decidable` frente a lo clásico (sección 5.6)
- Nota histórica y lecturas: Wadler; Sørensen y Urzyczyn (sección 5.7)
