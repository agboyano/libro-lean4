# Soluciones del capítulo 3

Soluciones de los ejercicios de [El cálculo lambda simplemente tipado](03-calculo-lambda.md). El código completo está en `codigo/cap03_soluciones.py` y `codigo/cap03_soluciones.ts`.

Al reducir un término con varios redex puedes haber elegido otro orden que el de estas soluciones. Por la confluencia, la forma normal debe coincidir.

## Ejercicio 3.1

**1.** En $\lambda x.\, x\ y$, la $x$ del cuerpo está ligada por la única $\lambda$; la $y$ es libre.

En $\lambda x.\, \lambda y.\, x\ (\lambda x.\, x\ y)$ no hay apariciones libres: el término es cerrado. La primera $x$ del cuerpo está ligada por la $\lambda x$ exterior. La segunda, por la $\lambda x$ interior, que es la más cercana que la contiene. La $y$ está ligada por $\lambda y$: se encuentra dentro de su cuerpo, y la $\lambda x$ interior no liga otra variable que $x$.

En $(\lambda x.\, x)\ x$, la $x$ del cuerpo de la abstracción está ligada y la última $x$ es libre. Una misma variable puede aparecer de las dos maneras.

**2.**

- $\lambda x.\, \lambda y.\, x\ y$ y $\lambda y.\, \lambda x.\, y\ x$: **sí**. Renombrando en ambos la variable exterior a $a$ y la interior a $b$ se obtiene $\lambda a.\, \lambda b.\, a\ b$ en los dos casos.
- $\lambda x.\, x\ z$ y $\lambda y.\, y\ z$: **sí**. Solo cambia el nombre de la variable ligada.
- $\lambda x.\, x\ z$ y $\lambda z.\, z\ z$: **no**. En el primero $z$ es libre; en el segundo está ligada. Para renombrar $x$ se ha usado un nombre que ya estaba en uso.
- $\lambda x.\, \lambda y.\, y$ y $\lambda x.\, \lambda x.\, x$: **sí**. En el segundo, la $x$ del cuerpo pertenece a la $\lambda$ interior; renombrando esa $\lambda$ de $x$ a $y$ se obtiene el primero.

## Ejercicio 3.2

1. $(\lambda y.\, x\ y)[x := z]$ es $\lambda y.\, z\ y$. La variable $y$ no es libre en $z$, así que no hay nada que renombrar.
2. $(\lambda x.\, x\ y)[x := z]$ es $\lambda x.\, x\ y$, sin cambios. No hay apariciones libres de $x$: la única está ligada.
3. $(\lambda y.\, x\ y)[x := y]$ es $\lambda w.\, y\ w$. Aquí $y$ sí es libre en lo que se sustituye, de modo que primero se renombra la variable ligada, $\lambda w.\, x\ w$, y después se reemplaza $x$. La respuesta $\lambda y.\, y\ y$ es el error de captura.
4. $(x\ (\lambda x.\, x)\ x)[x := \lambda z.\, z]$ es $(\lambda z.\, z)\ (\lambda x.\, x)\ (\lambda z.\, z)$. Se reemplazan la primera y la última $x$, que son libres; la de en medio está ligada.

## Ejercicio 3.3

**1.**

$$(\lambda x.\, \lambda y.\, y)\ a\ b \leadsto (\lambda y.\, y)\ b \leadsto b$$

En el primer paso el cuerpo, $\lambda y.\, y$, no contiene $x$: el argumento $a$ se pierde.

**2.**

$$(\lambda f.\, \lambda x.\, f\ (f\ x))\ (\lambda z.\, z)\ a \leadsto (\lambda x.\, (\lambda z.\, z)\ ((\lambda z.\, z)\ x))\ a \leadsto (\lambda z.\, z)\ ((\lambda z.\, z)\ a) \leadsto (\lambda z.\, z)\ a \leadsto a$$

Aplicar dos veces la identidad a $a$ da $a$. Tras el primer paso hay tres redex entre los que elegir; aquí se ha reducido siempre el más exterior.

**3.**

$$(\lambda x.\, x\ x)\ (\lambda y.\, y) \leadsto (\lambda y.\, y)\ (\lambda y.\, y) \leadsto \lambda y.\, y$$

Tiene forma normal, aunque contiene la autoaplicación. Lo que no termina es $\Omega$, no cualquier término en el que aparezca $\lambda x.\, x\ x$. Este término, de todos modos, no está bien tipado, por la proposición de la sección 3.6.

**4.**

$$(\lambda x.\, \lambda y.\, x)\ y \leadsto \lambda w.\, y$$

El resultado es $(\lambda y.\, x)[x := y]$, el ejemplo de captura de la sección 3.2. Hay que renombrar la variable ligada; $\lambda y.\, y$ sería incorrecto.

## Ejercicio 3.4

**1.**

$$\dfrac{\dfrac{\dfrac{}{x : A,\ y : B \vdash x : A}\ (\text{Var})}{x : A \vdash \lambda y.\, x : B \to A}\ (\text{Abs})}{\vdash \lambda x.\, \lambda y.\, x : A \to B \to A}\ (\text{Abs})$$

**2.** Sea $\Gamma$ el contexto $f : A \to B,\ g : B \to C,\ x : A$.

| N.º | Juicio | Justificación |
|---|---|---|
| 1 | $\Gamma \vdash f : A \to B$ | Var |
| 2 | $\Gamma \vdash x : A$ | Var |
| 3 | $\Gamma \vdash f\ x : B$ | App, de 1 y 2 |
| 4 | $\Gamma \vdash g : B \to C$ | Var |
| 5 | $\Gamma \vdash g\ (f\ x) : C$ | App, de 4 y 3 |
| 6 | $f : A \to B,\ g : B \to C \vdash \lambda x.\, g\ (f\ x) : A \to C$ | Abs, de 5 |
| 7 | $f : A \to B \vdash \lambda g.\, \lambda x.\, g\ (f\ x) : (B \to C) \to (A \to C)$ | Abs, de 6 |
| 8 | $\vdash \lambda f.\, \lambda g.\, \lambda x.\, g\ (f\ x) : (A \to B) \to (B \to C) \to (A \to C)$ | Abs, de 7 |

**3.** Para `curry`, sea $\Gamma$ el contexto $f : A \times B \to C,\ x : A,\ y : B$.

| N.º | Juicio | Justificación |
|---|---|---|
| 1 | $\Gamma \vdash f : A \times B \to C$ | Var |
| 2 | $\Gamma \vdash x : A$ | Var |
| 3 | $\Gamma \vdash y : B$ | Var |
| 4 | $\Gamma \vdash \langle x, y \rangle : A \times B$ | Par, de 2 y 3 |
| 5 | $\Gamma \vdash f\ \langle x, y \rangle : C$ | App, de 1 y 4 |
| 6 | $f : A \times B \to C,\ x : A \vdash \lambda y.\, f\ \langle x, y \rangle : B \to C$ | Abs, de 5 |
| 7 | $f : A \times B \to C \vdash \lambda x.\, \lambda y.\, f\ \langle x, y \rangle : A \to B \to C$ | Abs, de 6 |
| 8 | $\vdash \lambda f.\, \lambda x.\, \lambda y.\, f\ \langle x, y \rangle : (A \times B \to C) \to (A \to B \to C)$ | Abs, de 7 |

Para `uncurry`, sea $\Gamma$ el contexto $f : A \to B \to C,\ p : A \times B$.

| N.º | Juicio | Justificación |
|---|---|---|
| 1 | $\Gamma \vdash f : A \to B \to C$ | Var |
| 2 | $\Gamma \vdash p : A \times B$ | Var |
| 3 | $\Gamma \vdash \pi_1\, p : A$ | $\text{Proy}_1$, de 2 |
| 4 | $\Gamma \vdash f\ (\pi_1\, p) : B \to C$ | App, de 1 y 3 |
| 5 | $\Gamma \vdash \pi_2\, p : B$ | $\text{Proy}_2$, de 2 |
| 6 | $\Gamma \vdash f\ (\pi_1\, p)\ (\pi_2\, p) : C$ | App, de 4 y 5 |
| 7 | $f : A \to B \to C \vdash \lambda p.\, f\ (\pi_1\, p)\ (\pi_2\, p) : A \times B \to C$ | Abs, de 6 |
| 8 | $\vdash \lambda f.\, \lambda p.\, f\ (\pi_1\, p)\ (\pi_2\, p) : (A \to B \to C) \to (A \times B \to C)$ | Abs, de 7 |

**Comparación.** Pon cada lista junto a la de la sección 2.6 que lleva el mismo nombre. Tienen las mismas ocho líneas, en el mismo orden, y cada línea cita las mismas líneas anteriores. Si en un juicio de estas listas tapas los términos y los nombres de las variables y lees $\times$ como $\land$, queda el juicio de la línea correspondiente del capítulo 2. Las justificaciones cambian de nombre de manera sistemática: Var donde ponía Hip, Abs donde ponía $\to\text{I}$, App donde ponía $\to\text{E}$, Par donde ponía $\land\text{I}$, y las proyecciones donde ponía $\land\text{E}_1$ y $\land\text{E}_2$. Dicho al revés: el término es una manera compacta de escribir la lista entera, porque el término dicta la derivación. Por qué ocurre esto, y si ocurre siempre, es el tema del capítulo 4.

## Ejercicio 3.5

```python
def flip_curried[A, B, C](f: Callable[[A], Callable[[B], C]]) -> Callable[[B], Callable[[A], C]]:
    return lambda y: lambda x: f(x)(y)


def apply_to[A, B](x: A) -> Callable[[Callable[[A], B]], B]:
    return lambda f: f(x)


def share[A, B, C](f: Callable[[A], Callable[[B], C]]) -> Callable[[Callable[[A], B]], Callable[[A], C]]:
    return lambda g: lambda x: f(x)(g(x))
```

```typescript
function flipCurried<A, B, C>(f: (x: A) => (y: B) => C): (y: B) => (x: A) => C {
  return (y) => (x) => f(x)(y);
}

function applyTo<A, B>(x: A): (f: (x: A) => B) => B {
  return (f) => f(x);
}

function share<A, B, C>(f: (x: A) => (y: B) => C): (g: (x: A) => B) => (x: A) => C {
  return (g) => (x) => f(x)(g(x));
}
```

La primera $\lambda$ del término es el parámetro de la función con nombre, y las demás, las `lambda` o las flechas del cuerpo. Cada aplicación $e_1\ e_2$ se convierte en una llamada `e1(e2)`, y $f\ x\ y$, en `f(x)(y)`. Una prueba:

```python
def repeat(s: str) -> Callable[[int], str]:
    return lambda n: s * n


def length(s: str) -> int:
    return len(s)


print(flip_curried(repeat)(3)("ab"))  # ababab
print(apply_to("hola")(length))  # 4
print(share(repeat)(length)("ab"))  # abab
```

```typescript
const repeat = (s: string) => (n: number): string => s.repeat(n);
const length = (s: string): number => s.length;

console.log(flipCurried(repeat)(3)("ab")); // ababab
console.log(applyTo("hola")(length)); // 4
console.log(share(repeat)(length)("ab")); // abab
```

`share` pasa el mismo argumento a dos funciones: `share(repeat)(length)("ab")` es `repeat("ab")(length("ab"))`, es decir, la cadena repetida tantas veces como letras tiene.

## Ejercicio 3.6

**1.**

| N.º | Juicio | Justificación |
|---|---|---|
| 1 | $s : A + B \vdash s : A + B$ | Var |
| 2 | $s : A + B,\ x : A \vdash x : A$ | Var |
| 3 | $s : A + B,\ x : A \vdash \mathsf{in}_2\, x : B + A$ | $\text{Iny}_2$, de 2 |
| 4 | $s : A + B,\ y : B \vdash y : B$ | Var |
| 5 | $s : A + B,\ y : B \vdash \mathsf{in}_1\, y : B + A$ | $\text{Iny}_1$, de 4 |
| 6 | $s : A + B \vdash \mathsf{case}\ s\ \mathsf{of}\ \mathsf{in}_1\, x \Rightarrow \mathsf{in}_2\, x;\ \mathsf{in}_2\, y \Rightarrow \mathsf{in}_1\, y : B + A$ | Case, de 1, 3 y 5 |
| 7 | $\vdash t : A + B \to B + A$ | Abs, de 6 |

En la línea 3, $x$ es un $A$, que es el lado *derecho* de $B + A$; por eso la inyección es $\mathsf{in}_2$. El término $t$ es `or_swap`, y la lista tiene las mismas siete líneas que la de la sección 2.6.

**2.**

$$t\ (\mathsf{in}_1\, a) \leadsto \mathsf{case}\ (\mathsf{in}_1\, a)\ \mathsf{of}\ \mathsf{in}_1\, x \Rightarrow \mathsf{in}_2\, x;\ \mathsf{in}_2\, y \Rightarrow \mathsf{in}_1\, y \leadsto \mathsf{in}_2\, a$$

Un paso de función y uno de suma. La rama derecha se descarta sin haberla mirado.

**3.** Un término posible, al que llamaremos $d$:

$$\lambda p.\, \mathsf{case}\ \pi_2\, p\ \mathsf{of}\ \mathsf{in}_1\, x \Rightarrow \mathsf{in}_1\, \langle \pi_1\, p, x \rangle;\ \mathsf{in}_2\, y \Rightarrow \mathsf{in}_2\, \langle \pi_1\, p, y \rangle$$

Examina la segunda componente del par; en cada rama empareja la primera componente con lo que ha encontrado y conserva la etiqueta. Su reducción sobre $\langle a, \mathsf{in}_2\, c \rangle$, donde para abreviar $q$ es ese par:

| Paso | Término | Regla usada para llegar a él |
|---|---|---|
| 0 | $d\ q$ | |
| 1 | $\mathsf{case}\ \pi_2\, q\ \mathsf{of}\ \mathsf{in}_1\, x \Rightarrow \mathsf{in}_1\, \langle \pi_1\, q, x \rangle;\ \mathsf{in}_2\, y \Rightarrow \mathsf{in}_2\, \langle \pi_1\, q, y \rangle$ | función |
| 2 | $\mathsf{case}\ (\mathsf{in}_2\, c)\ \mathsf{of}\ \mathsf{in}_1\, x \Rightarrow \mathsf{in}_1\, \langle \pi_1\, q, x \rangle;\ \mathsf{in}_2\, y \Rightarrow \mathsf{in}_2\, \langle \pi_1\, q, y \rangle$ | segunda proyección |
| 3 | $\mathsf{in}_2\, \langle \pi_1\, q, c \rangle$ | suma, rama $\mathsf{in}_2$ |
| 4 | $\mathsf{in}_2\, \langle a, c \rangle$ | primera proyección |

El resultado está en forma normal y tiene tipo $(A \times B) + (A \times C)$ si $a : A$ y $c : C$.

## Ejercicio 3.7

1. **Bien tipado.** $\lambda f.\, f\ (\lambda x.\, x)$ tiene tipo $((A \to A) \to B) \to B$: $f$ debe aceptar como argumento la identidad, que tiene tipo $A \to A$.
2. **Bien tipado.** $(\lambda x.\, x)\ (\lambda x.\, x)$ tiene tipo $A \to A$. Las dos identidades reciben tipos distintos: la de la derecha, $A \to A$; la de la izquierda, $(A \to A) \to (A \to A)$. No hay contradicción con $\lambda x.\, x\ x$, porque aquí son dos términos distintos, cada uno con su derivación, y no una misma variable con dos tipos.
3. **Bien tipado.** $\lambda p.\, (\pi_1\, p)\ (\pi_2\, p)$ tiene tipo $(A \to B) \times A \to B$: recibe un par formado por una función y un argumento para ella.
4. **No.** El único tipo de $\langle\rangle$ es $\mathbf{1}$, porque (Unit) es la única regla que se le aplica, y (App) exige que el término de la izquierda tenga un tipo función.
5. **No.** $\mathsf{in}_1\, x$ solo puede tener un tipo suma, por ($\text{Iny}_1$), y ($\text{Proy}_1$) exige un tipo producto.
6. **Bien tipado.** $\lambda f.\, \lambda x.\, \mathsf{absurd}\ (f\ x)$ tiene tipo $(A \to \mathbf{0}) \to A \to B$, para cualesquiera $A$ y $B$.

## Ejercicio 3.8

**1.**

```typescript
type SelfFn<B> = (x: SelfFn<B>) => B;

function selfApplyRec<B>(x: SelfFn<B>): B {
  return x(x);
}

function omegaInt(): number {
  return selfApplyRec<number>(selfApplyRec);
}
```

```python
type SelfFn[B] = Callable[[SelfFn[B]], B]


def self_apply_rec[B](x: SelfFn[B]) -> B:
    return x(x)


def omega_int() -> int:
    return self_apply_rec(self_apply_rec)
```

Los tres verificadores las aceptan. En `x(x)`, la `x` de la izquierda se usa como función de `SelfFn[B]` en `B`, y la de la derecha, como argumento de tipo `SelfFn[B]`: son el mismo tipo, por definición. En `omega_int`, la función `self_apply_rec`, con `B` igual a `int`, tiene tipo `Callable[[SelfFn[int]], int]`, que es `SelfFn[int]`, y por eso puede pasarse a sí misma como argumento. En TypeScript se ha indicado `<number>` para que no haya que deducirlo.

**2.** La llamada no termina; agota la pila, como `self_apply(self_apply)` en la sección 3.3 (`RecursionError` en Python, `RangeError` en Node). En cuanto al tipo de retorno, vale cualquiera, porque `self_apply_rec` es genérica en `B`:

```python
def omega_fn() -> Callable[[bool], str]:
    return self_apply_rec(self_apply_rec)
```

```typescript
function omegaFn(): (b: boolean) => string {
  return selfApplyRec<(b: boolean) => string>(selfApplyRec);
}

function omegaNever(): never {
  return selfApplyRec<never>(selfApplyRec);
}
```

Con esta técnica se «implementa» cualquier firma, también la de `converse` y, en TypeScript, una que devuelve `never`. (En Python, mypy y pyright rechazan la versión con `Never` por un motivo superficial: no admiten la instrucción `return` en una función anotada con `-> Never`.) Es la trampa `converse_loop` de la sección 1.5, con una diferencia: aquí ninguna función se llama a sí misma por su nombre. La recursión está en el tipo.

**3.** El último. La demostración llega a que el tipo de $x$ debe ser a la vez $C$ y $C \to B$, y concluye que es imposible porque $C \to B$ tiene más símbolos que $C$. Eso vale para los tipos simples, que son expresiones finitas construidas desde los tipos base. `SelfFn[B]` se ha definido precisamente como un tipo igual a `SelfFn[B]` $\to$ `B`: si se despliega la definición una y otra vez, es una expresión infinita. Los tipos simples no admiten definiciones así.

## Ejercicio 3.9

**1.** Sea $e$ cerrado, en forma normal y con $\vdash e : A$ derivable, y supongamos que no es un término de construcción. No puede ser una variable: (Var) exige que esté declarada en el contexto, y el contexto está vacío. Luego es un término de uso: una aplicación $e_1\ e_2$, una proyección $\pi_1\, e_1$ o $\pi_2\, e_1$, un $\mathsf{case}$ que examina $e_1$, o $\mathsf{absurd}\ e_1$. En los cuatro casos nos fijamos en $e_1$:

- $e_1$ es cerrado, porque en ninguna de las cuatro formas queda bajo una ligadura, y está en forma normal, porque es parte de un término que lo está;
- $e_1$ está bien tipado en el contexto vacío, porque la premisa correspondiente de (App), ($\text{Proy}_1$), ($\text{Proy}_2$), (Case) o (Absurd) tiene el mismo contexto que la conclusión; y su tipo es, respectivamente, un tipo función, un producto, una suma o $\mathbf{0}$.

¿Puede $e_1$ ser un término de construcción? Cada forma de construcción tiene una sola regla de tipado, que fija la forma de su tipo: una abstracción solo tiene tipos función, un par solo tipos producto, una inyección solo tipos suma y $\langle\rangle$ solo $\mathbf{1}$. Si $e_1$ tiene tipo función y es de construcción, es una abstracción, y entonces $e$ es una abstracción aplicada a un argumento: un redex. Si tiene tipo producto, es un par, y $e$ es la proyección de un par: un redex. Si tiene tipo suma, es una inyección, y $e$ es un $\mathsf{case}$ sobre una inyección: un redex. Las tres cosas contradicen que $e$ esté en forma normal. Y si tiene tipo $\mathbf{0}$, no puede ser de construcción, porque ninguna construcción tiene ese tipo.

Por tanto $e_1$ tampoco es un término de construcción, y está en la misma situación que $e$: cerrado, normal, bien tipado y de uso. El razonamiento se repite con el subtérmino sobre el que actúa $e_1$, y con el siguiente, sin fin. Pero un término es finito y no contiene una cadena infinita de subtérminos cada vez más pequeños. Contradicción: $e$ es un término de construcción.

La segunda parte del enunciado sale de lo ya dicho: como cada forma de construcción solo tiene tipos de una forma, $e$ es una abstracción si $A$ es un tipo función, un par si es un producto, etcétera; y $A$ no puede ser $\mathbf{0}$ ni un tipo base, porque ninguna construcción tiene esos tipos. ∎

**2.** Con $\Gamma$ igual a $x : \mathbf{0}$, el juicio $x : \mathbf{0} \vdash x : \mathbf{0}$ se deriva con (Var), y $x$ está en forma normal. Otro ejemplo: $f : A \to \mathbf{0},\ a : A \vdash f\ a : \mathbf{0}$. No hay contradicción, porque la proposición habla de términos cerrados, y estos tienen variables libres. Un contexto puede declarar hipótesis imposibles de satisfacer; lo que no existe es un programa completo que produzca un valor de tipo $\mathbf{0}$.

**3.** Supongamos que hubiera un término cerrado $t$ con $\vdash t : (\mathbf{0} \to \mathbf{1}) \to (\mathbf{1} \to \mathbf{0})$. El término $\lambda x.\, \langle\rangle$ tiene tipo $\mathbf{0} \to \mathbf{1}$, por (Unit) y (Abs), y $\langle\rangle$ tiene tipo $\mathbf{1}$. Con dos usos de (App), el término cerrado $t\ (\lambda x.\, \langle\rangle)\ \langle\rangle$ tendría tipo $\mathbf{0}$, y sería un habitante del tipo vacío. No los hay; luego $t$ no existe.

Al revés sí hay habitante: $\lambda f.\, \lambda x.\, \langle\rangle$ tiene tipo $(\mathbf{1} \to \mathbf{0}) \to (\mathbf{0} \to \mathbf{1})$.

Esto justifica, por fin, lo que el capítulo 1 solo pudo argumentar: no hay un término que tenga tipo $(A \to B) \to (B \to A)$ para todos los tipos $A$ y $B$ a la vez, porque tendría en particular el tipo de arriba. La firma de `converse` no tiene implementación sin trampas.
