# Capítulo 3. El cálculo lambda simplemente tipado

## Objetivos de aprendizaje

Al terminar este capítulo sabrás:

- leer y escribir términos del cálculo lambda, y traducirlos a funciones anónimas de Python y de TypeScript;
- distinguir variables libres y ligadas, reconocer términos α-equivalentes y calcular una sustitución sin capturar variables;
- reducir un término paso a paso hasta su forma normal, o reconocer que no la tiene;
- enunciar las reglas de tipado de funciones, pares, sumas, unit y vacío, y construir o comprobar una derivación de un juicio $\Gamma \vdash e : A$;
- explicar por qué $\Omega$ no tiene tipo, y enunciar la preservación de tipos y la normalización fuerte.

## Prerrequisitos

Del [capítulo 1](01-tipos-habitados.md):

- tipo habitado y tipo vacío (sección 1.2); los tipos $A \times B$ y $A \to B$ y las funciones genéricas (secciones 1.1 y 1.2);
- `swap`, `pick_left`, `pick_right` y `twice` (secciones 1.1 y 1.4);
- las trampas y el pacto de no hacerlas (sección 1.5).

Del [capítulo 2](02-deduccion-natural.md):

- la notación de reglas de inferencia, los juicios con contexto y las derivaciones en árbol y en lista (secciones 2.2 y 2.3);
- las once reglas de la deducción natural y la noción de rodeo (secciones 2.5 y 2.7), solo para comparar: este capítulo no depende de ellas.

## Motivación: el lenguaje más pequeño posible

El capítulo 1 dejó dos deudas. El capítulo 2 pagó la primera: una demostración es una derivación. Queda la segunda, qué es exactamente un programa «sin trampas», y por el camino han aparecido otras dos. La tabla BHK hablaba de «métodos» sin decir qué son, y la sección 2.7 comparó la eliminación de un rodeo con «ejecutar» sin haber definido qué es ejecutar.

Con Python o TypeScript no hay manera de pagarlas. Para afirmar algo sobre *todos* los programas de un lenguaje hay que poder recorrer todas sus construcciones, y las de Python llenan cientos de páginas: clases, excepciones, generadores, asignaciones, módulos. La deducción natural se dejó estudiar porque tenía once reglas. Necesitamos un lenguaje de ese tamaño.

Existe desde los años treinta, antes que los ordenadores. Es el *cálculo lambda* (lambda calculus) de Alonzo Church, y tiene tres construcciones: variables, funciones anónimas y llamadas a función. No tiene números, ni asignación, ni bucles, ni condicionales. Aun así nos va a dar dos sorpresas:

- Sin tipos, esas tres construcciones bastan para programar cualquier cosa que se pueda programar. El precio es conocido: hay programas que no terminan.
- Con el sistema de tipos más sencillo imaginable, todos los programas terminan. Ese segundo lenguaje, el cálculo lambda *simplemente tipado* (simply typed), es el lenguaje sin trampas que buscábamos.

La pregunta del capítulo es, entonces:

> ¿Qué es lo mínimo que hace falta para tener un lenguaje de programación, qué significa exactamente ejecutar un programa suyo, y qué disciplina de tipos garantiza que la ejecución siempre termina?

## 3.1 Funciones anónimas: lo que ya conoces

Una función no necesita nombre. Python y TypeScript permiten escribirla directamente allí donde se usa:

```python
def add_one(x: int) -> int:
    return x + 1


print(add_one(2))  # 3
print((lambda x: x + 1)(2))  # 3
```

```typescript
const addOne = (x: number): number => x + 1;

console.log(addOne(2)); // 3
console.log(((x: number) => x + 1)(2)); // 3
```

La expresión `lambda x: x + 1` es una *función anónima*: la función que a cada `x` le asigna `x + 1`. En TypeScript se escribe con una flecha, `(x) => x + 1`, y se llama función flecha. En ambos lenguajes una función anónima es un valor como cualquier otro: se puede guardar en una variable, pasar como argumento o, como en la última línea, llamar en el acto.

Solo hay tres cosas en juego: el *parámetro* `x`, el *cuerpo* `x + 1` y la *llamada*, que pone el argumento `2` en el lugar del parámetro. El cálculo lambda es lo que queda de un lenguaje cuando se le quita todo menos eso.

### Varios argumentos: currificación

¿No harán falta, al menos, funciones de varios argumentos? No. Una función de dos argumentos se puede sustituir por una función de un argumento que devuelve otra función, que espera el segundo:

```python
add: Callable[[int, int], int] = lambda x, y: x + y
add_curried: Callable[[int], Callable[[int], int]] = lambda x: lambda y: x + y

print(add(2, 3))  # 5
print(add_curried(2)(3))  # 5

add_two = add_curried(2)
print(add_two(10))  # 12
```

```typescript
const add = (x: number, y: number): number => x + y;
const addCurried = (x: number) => (y: number): number => x + y;

console.log(add(2, 3)); // 5
console.log(addCurried(2)(3)); // 5

const addTwo = addCurried(2);
console.log(addTwo(10)); // 12
```

En Python una `lambda` no admite anotaciones de tipos, así que anotamos la variable que la guarda, con `Callable` importado de `collections.abc`. Lee con calma el tipo de `add_curried`: recibe un `int` y devuelve una función de `int` en `int`. En la notación del capítulo 1, $\mathsf{int} \to (\mathsf{int} \to \mathsf{int})$, que por el convenio de la sección 2.2 (la flecha asocia a la derecha) se escribe $\mathsf{int} \to \mathsf{int} \to \mathsf{int}$.

La llamada `add_curried(2)(3)` son dos llamadas seguidas: `add_curried(2)` devuelve una función, y a esa función se le pasa `3`. Nada obliga a hacer la segunda: `add_two` es la función «sumar 2», obtenida al dar solo el primer argumento. A esto se le llama *aplicación parcial* (partial application).

> **Definición (Currificación).** *Currificar* (to curry) una función de varios argumentos es representarla como una función de un solo argumento que devuelve otra función, la cual espera el argumento siguiente, y así hasta el último.

El nombre viene de Haskell Curry, el mismo de la correspondencia, y es el origen de los nombres `curry` y `uncurry` de la sección 2.6; los escribiremos como programas en la sección 3.5.

La misma función puede escribirse con funciones anidadas con nombre, que es lo que hizo `compose` en el capítulo 1:

```python
def add_nested(x: int) -> Callable[[int], int]:
    def inner(y: int) -> int:
        return x + y

    return inner
```

Fíjate en que `inner` usa `x`, que no es parámetro suyo sino de la función que la envuelve. Qué significa exactamente «usar una variable de fuera» es lo primero que hay que precisar.

## 3.2 Sintaxis, ligadura y sustitución

### Términos

> **Definición (Término).** Los *términos* (terms) del cálculo lambda se construyen así:
>
> - una *variable* $x$, $y$, $z$, $f$, $g$… es un término;
> - si $x$ es una variable y $e$ un término, la *abstracción* (abstraction) $\lambda x.\, e$ es un término;
> - si $e_1$ y $e_2$ son términos, la *aplicación* (application) $e_1\ e_2$ es un término.

La letra griega $\lambda$ (lambda) da nombre al cálculo y a la palabra clave de Python. La abstracción $\lambda x.\, e$ es la función anónima de parámetro $x$ y cuerpo $e$. La aplicación $e_1\ e_2$ es la llamada de la función $e_1$ con el argumento $e_2$; se escribe poniendo uno junto a otro, sin paréntesis ni coma. Usaremos $e$, $e_1$, $e_2$, $s$ para términos cualesquiera, como $A$ y $B$ representaban fórmulas cualesquiera en el capítulo 2.

| Cálculo lambda | Python | TypeScript |
|---|---|---|
| $x$ | `x` | `x` |
| $\lambda x.\, e$ | `lambda x: e` | `(x) => e` |
| $e_1\ e_2$ | `e1(e2)` | `e1(e2)` |
| $\lambda x.\, \lambda y.\, x$ | `lambda x: lambda y: x` | `(x) => (y) => x` |
| $f\ a\ b$ | `f(a)(b)` | `f(a)(b)` |

Dos convenios ahorran paréntesis, y son los que sugieren las dos últimas filas:

- La aplicación asocia a la izquierda: $f\ a\ b$ significa $(f\ a)\ b$, la llamada currificada. Para pasarle a $f$ el resultado de otra llamada hay que escribir $f\ (a\ b)$.
- El cuerpo de una abstracción llega tan lejos como puede: $\lambda x.\, f\ x$ significa $\lambda x.\, (f\ x)$, y no $(\lambda x.\, f)\ x$.

En los ejemplos de esta sección y de la siguiente usaremos a veces números y sumas, como en $\lambda x.\, x + 1$, para que los términos hagan algo reconocible. No forman parte del cálculo: son adornos, y desaparecen en la sección 3.4.

### Variables libres y ligadas

En $\lambda x.\, x + y$ las dos variables no desempeñan el mismo papel. La $x$ es el parámetro: su valor llegará cuando se llame a la función. La $y$ viene de fuera, y el término no dice nada de ella.

> **Definición (Variable ligada, variable libre).** En $\lambda x.\, e$, la $\lambda x$ *liga* (binds) las apariciones de $x$ que hay en el cuerpo $e$. Una aparición de una variable es *ligada* (bound) si está dentro del cuerpo de una abstracción que lleva su nombre, y *libre* (free) si no. Las *variables libres* de un término son las que tienen alguna aparición libre. Un término sin variables libres es *cerrado* (closed).

Si hay varias abstracciones con el mismo nombre, cada aparición queda ligada por la más interior que la contiene. En $\lambda x.\, x\ (\lambda x.\, x)$ la primera $x$ del cuerpo pertenece a la $\lambda$ de fuera, y la segunda, a la de dentro. El mismo término puede tener una variable libre y ligada a la vez: en $x\ (\lambda x.\, x)$, la primera aparición es libre y la última, ligada.

Los lenguajes que conoces funcionan igual. Una variable libre es una que se busca en el entorno:

```python
y = 10
add_y: Callable[[int], int] = lambda x: x + y

print(add_y(1))  # 11
```

```typescript
const y = 10;
const addY = (x: number): number => x + y;

console.log(addY(1)); // 11
```

Un programa completo es un término cerrado: todo lo que usa está definido dentro.

### α-equivalencia

El nombre de un parámetro no importa. `lambda x: x + 1` y `lambda n: n + 1` son la misma función.

> **Definición (α-equivalencia).** Dos términos son *α-equivalentes* (α-equivalent; «alfa-equivalentes») si se obtiene uno del otro cambiando el nombre de variables ligadas, es decir, cambiando en alguna abstracción $\lambda x.\, e$ el nombre $x$ por uno nuevo, $y$, a la vez en la $\lambda$ y en las apariciones que liga. El nombre nuevo no debe estar ya en uso dentro de $e$.

Así, $\lambda x.\, x$ y $\lambda y.\, y$ son α-equivalentes, y también $\lambda x.\, \lambda y.\, x$ y $\lambda a.\, \lambda b.\, a$. No lo son $\lambda x.\, x + y$ y $\lambda x.\, x + z$: las variables libres no se pueden renombrar, porque se refieren a algo de fuera. Tampoco $\lambda x.\, \lambda y.\, x$ y $\lambda y.\, \lambda y.\, y$: al cambiar $x$ por $y$ se ha usado un nombre que ya estaba en uso, y la función que devolvía su primer argumento ha pasado a devolver el segundo.

En adelante **consideraremos iguales los términos α-equivalentes**, como se consideran iguales las fracciones $\frac{1}{2}$ y $\frac{2}{4}$. Eso nos da libertad para renombrar las variables ligadas siempre que convenga.

### Sustitución

Llamar a una función es poner el argumento en el lugar del parámetro. Esa operación tiene nombre y notación propios.

> **Definición (Sustitución).** $e[x := s]$ es el término que resulta de reemplazar en $e$ las apariciones *libres* de $x$ por el término $s$. Caso por caso:
>
> - $x[x := s]$ es $s$; y si $y$ es una variable distinta de $x$, $y[x := s]$ es $y$;
> - $(e_1\ e_2)[x := s]$ es $(e_1[x := s])\ (e_2[x := s])$;
> - $(\lambda x.\, e)[x := s]$ es $\lambda x.\, e$, sin cambios: dentro no hay apariciones libres de $x$;
> - $(\lambda y.\, e)[x := s]$, con $y$ distinta de $x$, es $\lambda y.\, (e[x := s])$, **siempre que $y$ no sea una variable libre de $s$**. Si lo es, antes se renombra $y$ en $\lambda y.\, e$ con un nombre que no aparezca ni en $e$ ni en $s$.

Por ejemplo, $(x\ (\lambda z.\, x\ z))[x := f]$ es $f\ (\lambda z.\, f\ z)$, y $(x\ (\lambda x.\, x))[x := f]$ es $f\ (\lambda x.\, x)$: la $x$ ligada no se toca.

La condición en negrita es la parte delicada. Tomemos $\lambda y.\, x$, la función constante que ignora su argumento y devuelve $x$, y sustituyamos $x$ por $y$. Reemplazando sin pensar saldría $\lambda y.\, y$, que es la identidad: la $y$ que metíamos era una variable libre, que se refería a algo de fuera, y al caer dentro de $\lambda y$ ha quedado ligada por una abstracción que no tenía nada que ver con ella. Se dice que la variable ha sido *capturada* (captured). Lo correcto es renombrar antes: $\lambda y.\, x$ es el mismo término que $\lambda w.\, x$, y entonces

$$(\lambda y.\, x)[x := y] \quad\text{es}\quad \lambda w.\, y,$$

que sigue siendo una función constante, como debe.

> **Advertencia (captura de variables).** Sustituir no es «buscar y reemplazar». Antes de meter un término $s$ bajo una $\lambda y$, comprueba si $y$ es libre en $s$; si lo es, renombra la variable ligada. El error no da ningún aviso: el resultado es un término bien escrito que significa otra cosa.

Python y TypeScript no cometen este error, y se puede comprobar. La variable global `y` vale 10; se la pasamos a una función cuyo cuerpo tiene un parámetro que también se llama `y`:

```python
const_fn: Callable[[int], Callable[[int], int]] = lambda x: lambda y: x

print(const_fn(y)(99))  # 10
```

```typescript
const constFn = (x: number) => (y: number): number => x;

console.log(constFn(y)(99)); // 10
```

El resultado es 10, el valor de la `y` de fuera. Con una sustitución ingenua, `const_fn(y)` sería `lambda y: y` y el resultado habría sido 99.

## 3.3 β-reducción y formas normales

### Un paso de cálculo

Ya podemos decir qué es ejecutar.

> **Definición (β-reducción).** Un *redex* (de *reducible expression*) es un término de la forma $(\lambda x.\, e_1)\ e_2$: una abstracción aplicada a un argumento. La regla de *β-reducción* (β-reduction; «beta-reducción») lo transforma en el cuerpo con el argumento en el lugar del parámetro:
>
> $$(\lambda x.\, e_1)\ e_2 \leadsto e_1[x := e_2]$$
>
> Un *paso de reducción*, $e \leadsto e'$, consiste en reemplazar un redex que aparezca en cualquier lugar de $e$ por su resultado. Escribimos $e \twoheadrightarrow e'$ cuando de $e$ se llega a $e'$ en cero o más pasos.

Es la llamada a función, sin nada más. Algunos ejemplos, con el redex que se reduce en cada paso al principio del término:

$$(\lambda x.\, x)\ y \leadsto y$$

$$(\lambda x.\, \lambda y.\, x)\ a\ b \leadsto (\lambda y.\, a)\ b \leadsto a$$

$$(\lambda f.\, \lambda x.\, f\ (f\ x))\ g\ a \leadsto (\lambda x.\, g\ (g\ x))\ a \leadsto g\ (g\ a)$$

En el segundo, recuerda que $(\lambda x.\, \lambda y.\, x)\ a\ b$ es $((\lambda x.\, \lambda y.\, x)\ a)\ b$: primero se da el argumento $a$, y el resultado, la función constante $\lambda y.\, a$, recibe $b$ y lo ignora. El tercero es `twice`, de la sección 1.4, en versión currificada.

> **Definición (Forma normal).** Un término está en *forma normal* (normal form) si no contiene ningún redex. *Normalizar* un término es reducirlo hasta llegar a una forma normal, y esa forma normal, si existe, es el *resultado* del cálculo.

$a$, $g\ (g\ a)$ y $\lambda x.\, x$ están en forma normal. Una variable libre como $g$ se comporta como una función desconocida: $g\ a$ no se puede reducir, porque no sabemos qué hace $g$.

### Cuando hay varios redex

Un término puede contener varios redex, y la definición no dice cuál reducir primero. En $(\lambda x.\, g\ x)\ ((\lambda y.\, y)\ a)$ hay dos: el término entero y el argumento. Empezando por el primero se pasa por $g\ ((\lambda y.\, y)\ a)$; empezando por el segundo, por $(\lambda x.\, g\ x)\ a$. Son términos distintos, y de los dos se llega a $g\ a$. No es una casualidad:

> **Teorema (Confluencia; enunciado sin demostración).** Si $e \twoheadrightarrow e_1$ y $e \twoheadrightarrow e_2$, existe un término $e_3$ tal que $e_1 \twoheadrightarrow e_3$ y $e_2 \twoheadrightarrow e_3$. En consecuencia, un término tiene como mucho una forma normal.

Lo demostraron Church y Rosser en 1936. Dice que el resultado de un programa no depende del orden en que se hagan las cuentas, y por eso tiene sentido hablar de *la* forma normal de un término.

Los lenguajes de verdad no dejan el orden al azar. Python y TypeScript reducen siempre el argumento antes de hacer la llamada, y no reducen nada dentro del cuerpo de una función hasta que alguien la llama. El cálculo lambda no impone ninguna *estrategia*: permite reducir cualquier redex, también dentro de una abstracción. Eso lo hace más flexible de lo que necesita un intérprete, y justo lo flexible que necesitará el capítulo 4.

### Un término que no termina

Que la forma normal sea única no significa que exista. Considera la abstracción $\lambda x.\, x\ x$, que aplica su argumento a sí mismo, y aplícala a sí misma:

$$\Omega \quad\text{es}\quad (\lambda x.\, x\ x)\ (\lambda x.\, x\ x)$$

El término $\Omega$ (omega) es un redex. Su cuerpo es $x\ x$ y su argumento, $\lambda x.\, x\ x$; al sustituir, cada $x$ del cuerpo se convierte en el argumento:

$$(\lambda x.\, x\ x)\ (\lambda x.\, x\ x) \leadsto (\lambda x.\, x\ x)\ (\lambda x.\, x\ x)$$

Un paso de reducción lleva de $\Omega$ a $\Omega$. No hay otro redex que elegir, así que la única secuencia de reducciones posible es infinita: $\Omega$ no tiene forma normal. Es un bucle infinito hecho solo con funciones anónimas, sin `while` y sin que ninguna función se llame a sí misma por su nombre.

Se puede escribir en Python y en TypeScript, a condición de apagar el verificador con `Any` o `any`, que como adelantó la sección 1.5 desactivan la comprobación de tipos (en Python, `Any` se importa de `typing`):

```python
self_apply: Any = lambda x: x(x)
```

```typescript
const selfApply = (x: any) => x(x);
```

La llamada `self_apply(self_apply)` no termina. En la práctica agota la pila: Python se detiene con `RecursionError: maximum recursion depth exceeded` y Node, con `RangeError: Maximum call stack size exceeded`.

Con $\Omega$ a mano, el orden de reducción sí importa en un sentido: no cambia el resultado, pero puede decidir si se llega a él. En $(\lambda x.\, y)\ \Omega$, el redex exterior da $y$ en un paso, porque la función ignora su argumento. Quien se empeñe en reducir primero el argumento, como hacen Python y TypeScript, no acabará nunca.

Hemos encontrado dentro del lenguaje mínimo la segunda trampa de la sección 1.5. Y no es un accidente: con técnicas parecidas a la de $\Omega$ se construyen en el cálculo lambda sin tipos los números, los condicionales y la recursión, y con ellos cualquier función que pueda calcular un ordenador (la equivalencia con las máquinas de Turing la demostró el propio Turing en 1937). Un lenguaje capaz de expresar todos los programas expresa, sin remedio, también los que no terminan. Para tener un lenguaje sin trampas habrá que renunciar a algunos términos, y los tipos son la manera de decidir a cuáles.

## 3.4 Tipos simples y reglas de tipado

### Tipos

¿Qué tiene de raro $\lambda x.\, x\ x$? Que usa $x$ de dos maneras incompatibles: como función, a la izquierda, y como argumento de esa misma función, a la derecha. Un sistema de tipos sirve para prohibir cosas así, y el más sencillo solo necesita distinguir funciones de lo que no lo son.

> **Definición (Tipo simple).** Los *tipos simples* (simple types) se construyen así:
>
> - los *tipos base* $p$, $q$, $r$… son tipos; representan tipos de datos cuyo interior no analizamos;
> - si $A$ y $B$ son tipos, el *tipo función* $A \to B$ es un tipo.

Piensa en los tipos base como en `int` o `str`, o como en los parámetros de tipo de una función genérica. Usaremos $A$, $B$, $C$ para tipos cualesquiera. La flecha asocia a la derecha, como en el capítulo 2: $A \to B \to C$ es $A \to (B \to C)$, el tipo de una función currificada de dos argumentos. Este convenio y el de la aplicación encajan: si $f$ tiene tipo $A \to B \to C$, entonces $f\ a$ tiene tipo $B \to C$ y $f\ a\ b$, tipo $C$.

La sección 3.5 añadirá cuatro formas más de construir tipos.

### Juicios de tipado

El tipo de $f\ x$ depende de los tipos de $f$ y de $x$. Para asignar un tipo a un término con variables libres hay que saber de qué tipo es cada una.

> **Definición (Contexto de tipado, juicio de tipado).** Un *contexto de tipado* es una lista finita de *declaraciones* $x : A$, que asignan un tipo a una variable; las variables declaradas son todas distintas y el orden no importa. Se representa con $\Gamma$. Un *juicio de tipado* (typing judgment) es una expresión
>
> $$\Gamma \vdash e : A$$
>
> que se lee «en el contexto $\Gamma$, el término $e$ tiene tipo $A$».

Por ejemplo, $f : p \to q,\ x : p \vdash f\ x : q$ dice: «si $f$ es una función de $p$ en $q$ y $x$ es un $p$, entonces $f\ x$ es un $q$». Como en el capítulo 2, $\Gamma,\ x : A$ es el contexto $\Gamma$ con una declaración más (de una variable que $\Gamma$ no declaraba todavía), y $x : A \in \Gamma$ significa que la declaración figura en $\Gamma$. Muchos libros reservan letras griegas como $\tau$ para los tipos; aquí usamos las mismas letras que para las fórmulas del capítulo 2, y pronto verás por qué.

Un juicio es una afirmación, y puede ser falsa. Los juicios correctos son los que se derivan con tres reglas, una por cada forma de término.

### Las tres reglas

**Variables.** Una variable tiene el tipo que el contexto le declara:

$$\frac{x : A \in \Gamma}{\Gamma \vdash x : A}\ (\text{Var})$$

Lo que hay sobre la barra no es un juicio que haya que derivar, sino una condición que se comprueba mirando el contexto.

**Abstracciones.** Para dar tipo a una función se supone que su parámetro tiene cierto tipo $A$ y, con esa suposición, se da tipo al cuerpo:

$$\frac{\Gamma,\ x : A \vdash e : B}{\Gamma \vdash \lambda x.\, e : A \to B}\ (\text{Abs})$$

Encima de la barra, $x$ es una variable del contexto. Debajo ha salido del contexto, porque en $\lambda x.\, e$ ya no es libre, y su tipo ha pasado a ser el lado izquierdo de la flecha. Si $\Gamma$ ya declarase una variable llamada $x$, se renombra antes la variable ligada.

**Aplicaciones.** Una función de tipo $A \to B$ se puede aplicar a un argumento de tipo $A$, y el resultado es de tipo $B$:

$$\frac{\Gamma \vdash e_1 : A \to B \qquad \Gamma \vdash e_2 : A}{\Gamma \vdash e_1\ e_2 : B}\ (\text{App})$$

El tipo del argumento debe ser *exactamente* el que la función espera. Es la comprobación que hacen mypy y tsc en cada llamada.

> **Definición (Cálculo lambda simplemente tipado, término bien tipado).** El *cálculo lambda simplemente tipado* es el sistema formado por los términos, los tipos simples y las reglas de tipado. Una *derivación de tipado* es un árbol de usos correctos de esas reglas, como las derivaciones del capítulo 2. Un término $e$ está *bien tipado* si algún juicio $\Gamma \vdash e : A$ es derivable.

El ejemplo más pequeño es la identidad. Para cualquier tipo $A$:

$$\dfrac{\dfrac{}{x : A \vdash x : A}\ (\text{Var})}{\vdash \lambda x.\, x : A \to A}\ (\text{Abs})$$

Y este es el término que aplica una función a un argumento, en versión currificada. Abreviamos el contexto: $\Gamma$ es $f : A \to B,\ x : A$.

$$\dfrac{\dfrac{\dfrac{\dfrac{}{\Gamma \vdash f : A \to B}\ (\text{Var}) \qquad \dfrac{}{\Gamma \vdash x : A}\ (\text{Var})}{\Gamma \vdash f\ x : B}\ (\text{App})}{f : A \to B \vdash \lambda x.\, f\ x : A \to B}\ (\text{Abs})}{\vdash \lambda f.\, \lambda x.\, f\ x : (A \to B) \to A \to B}\ (\text{Abs})$$

Si estos dos árboles te resultan conocidos, vuelve a mirar los de $A \to A$ y `modus_ponens` en la sección 2.3. De momento es una observación; el capítulo 4 se ocupa de ella.

Tres cosas distinguen estas derivaciones de las del capítulo 2. La primera, que **el término dicta la derivación**: hay una regla por cada forma de término, así que para saber qué regla termina la derivación de $\Gamma \vdash e : A$ basta mirar si $e$ es una variable, una abstracción o una aplicación. Por eso un verificador de tipos puede ser un programa sencillo, y por eso no necesita que le des la derivación: le basta el término.

La segunda, que un término puede tener muchos tipos. $\lambda x.\, x$ tiene tipo $p \to p$, y también $(p \to q) \to (p \to q)$, y en general $A \to A$ para cualquier $A$. La derivación de arriba es un esquema, y es lo que en Python se escribe una sola vez con una función genérica, `identity[A]`.

La tercera merece título propio.

### Hipótesis con nombre

En el capítulo 2 un contexto era un conjunto de fórmulas: $A,\ A$ era el mismo contexto que $A$, y no tenía sentido preguntar cuál de las dos $A$ se había usado. Aquí cada declaración lleva el nombre de su variable, y $x : A,\ y : A$ es un contexto con **dos declaraciones distintas**, aunque asignen el mismo tipo. La regla (Var) puede usar una o la otra, y salen dos términos diferentes:

$$\dfrac{\dfrac{\dfrac{}{x : A,\ y : A \vdash x : A}\ (\text{Var})}{x : A \vdash \lambda y.\, x : A \to A}\ (\text{Abs})}{\vdash \lambda x.\, \lambda y.\, x : A \to A \to A}\ (\text{Abs}) \qquad\qquad \dfrac{\dfrac{\dfrac{}{x : A,\ y : A \vdash y : A}\ (\text{Var})}{x : A \vdash \lambda y.\, y : A \to A}\ (\text{Abs})}{\vdash \lambda x.\, \lambda y.\, y : A \to A \to A}\ (\text{Abs})$$

Son `pick_left` y `pick_right` de la sección 1.4, currificadas: dos programas con el mismo tipo y distinto comportamiento, porque $(\lambda x.\, \lambda y.\, x)\ a\ b \twoheadrightarrow a$ y $(\lambda x.\, \lambda y.\, y)\ a\ b \twoheadrightarrow b$.

```python
def pick_left_curried[A](x: A) -> Callable[[A], A]:
    return lambda y: x


def pick_right_curried[A](x: A) -> Callable[[A], A]:
    return lambda y: y


print(pick_left_curried("a")("b"))  # a
print(pick_right_curried("a")("b"))  # b
```

```typescript
const pickLeftCurried = <A>(x: A) => (y: A): A => x;
const pickRightCurried = <A>(x: A) => (y: A): A => y;

console.log(pickLeftCurried("a")("b")); // a
console.log(pickRightCurried("a")("b")); // b
```

En TypeScript, una función flecha genérica declara sus parámetros de tipo delante de los paréntesis: `<A>(x: A) => …`.

Podemos ya precisar el vocabulario del capítulo 1:

> **Definición (Habitante).** Un *habitante* de un tipo $A$ es un término cerrado $e$ tal que $\vdash e : A$ es derivable. Un tipo está *habitado* si tiene algún habitante.

$A \to A \to A$ tiene al menos dos habitantes, y $(A \to A) \to A \to A$, infinitos: $\lambda f.\, \lambda x.\, x$, $\lambda f.\, \lambda x.\, f\ x$, $\lambda f.\, \lambda x.\, f\ (f\ x)$…

### Lo que los tipos rechazan

Intentemos dar tipo a la autoaplicación como lo haríamos con cualquier otra función, con un parámetro `x` que sea una función de `A` en `B`:

```python
def self_apply_typed[A, B](x: Callable[[A], B]) -> B:
    return x(x)
```

```text
error: Argument 1 has incompatible type "Callable[[A], B]"; expected "A"  [arg-type]
```

```typescript
function selfApplyTyped<A, B>(x: (a: A) => B): B {
  return x(x);
}
```

```text
error TS2345: Argument of type '(a: A) => B' is not assignable to parameter of type 'A'.
```

Los dos verificadores se quejan de lo mismo: `x` espera un `A` y recibe un `Callable[[A], B]`. La sección 3.6 demuestra que no es torpeza nuestra al elegir las anotaciones: ningún tipo simple sirve.

> **Advertencia (dos confusiones frecuentes).** La primera: $\lambda x.\, e$ es un término y $A \to B$ es un tipo. La abstracción *tiene* un tipo función, pero no *es* una flecha; no escribas $\lambda x \to e$ ni $x \to e$ en el cálculo, por mucho que se parezcan a `(x) => e`. La segunda: los dos puntos del juicio separan un término de su tipo, y los del contexto, una variable del suyo. En $\Gamma \vdash e : A$ no hay nada que «calcular» a la derecha de los dos puntos: el tipo se comprueba sin ejecutar el término.

## 3.5 Productos, sumas, unit y vacío

Con funciones solas se puede hacer todo, pero el diccionario del capítulo 1 hablaba de pares, y la lógica del capítulo 2 tenía cinco conectivas. Ampliamos el cálculo con cuatro formas nuevas de construir tipos. (Como $\land$ y $\lor$ en el capítulo 2, $\times$ y $+$ ligarán más fuerte que la flecha: $A \times B \to C$ es $(A \times B) \to C$, y $A + B \to B + A$ es $(A + B) \to (B + A)$.) Cada una llega con el mismo equipaje: términos para *construir* valores del tipo, términos para *usarlos*, sus reglas de tipado y, cuando procede, una regla de reducción que dice qué ocurre cuando se usa un valor recién construido.

### Productos

El tipo *producto* (product type) $A \times B$ es el de los pares, como `tuple[A, B]` y `[A, B]`. Tres formas nuevas de término: el *par* $\langle e_1, e_2 \rangle$ y las *proyecciones* $\pi_1\, e$ y $\pi_2\, e$ (la letra es una pi), que extraen la primera y la segunda componente, como `p[0]` y `p[1]`.

$$\frac{\Gamma \vdash e_1 : A \qquad \Gamma \vdash e_2 : B}{\Gamma \vdash \langle e_1, e_2 \rangle : A \times B}\ (\text{Par}) \qquad\qquad \frac{\Gamma \vdash e : A \times B}{\Gamma \vdash \pi_1\, e : A}\ (\text{Proy}_1) \qquad\qquad \frac{\Gamma \vdash e : A \times B}{\Gamma \vdash \pi_2\, e : B}\ (\text{Proy}_2)$$

Proyectar un par devuelve la componente correspondiente:

$$\pi_1\, \langle e_1, e_2 \rangle \leadsto e_1 \qquad\qquad \pi_2\, \langle e_1, e_2 \rangle \leadsto e_2$$

Una proyección se escribe pegada a su argumento y liga más fuerte que la aplicación: $f\ (\pi_1\, p)\ (\pi_2\, p)$ pasa a $f$ las dos componentes de $p$, una tras otra.

### Sumas

El tipo *suma* (sum type) $A + B$ es el de los valores que son *o bien* un $A$ *o bien* un $B$, y que llevan una etiqueta que dice cuál de las dos cosas son. Para construirlos hay dos *inyecciones* (injections), $\mathsf{in}_1\, e$ e $\mathsf{in}_2\, e$, una por cada lado; es frecuente llamarlas inyección izquierda y derecha.

$$\frac{\Gamma \vdash e : A}{\Gamma \vdash \mathsf{in}_1\, e : A + B}\ (\text{Iny}_1) \qquad\qquad \frac{\Gamma \vdash e : B}{\Gamma \vdash \mathsf{in}_2\, e : A + B}\ (\text{Iny}_2)$$

Quien recibe un valor de tipo $A + B$ no sabe de qué lado viene, así que para usarlo debe estar preparado para los dos. El término que lo hace es el *análisis por casos*:

$$\mathsf{case}\ e\ \mathsf{of}\ \mathsf{in}_1\, x \Rightarrow e_1;\ \mathsf{in}_2\, y \Rightarrow e_2$$

Examina $e$. Si es una inyección $\mathsf{in}_1$, llama $x$ a su contenido y continúa con $e_1$; si es $\mathsf{in}_2$, llama $y$ al suyo y continúa con $e_2$. Las partes $e_1$ y $e_2$ son las *ramas*; la segunda llega tan lejos como puede, así que un $\mathsf{case}$ que forme parte de un término mayor se escribe entre paréntesis. La construcción liga variables, igual que $\lambda$: $x$ queda ligada en $e_1$ e $y$ en $e_2$, y todo lo dicho sobre renombrar y sobre la captura vale también aquí.

$$\frac{\Gamma \vdash e : A + B \qquad \Gamma,\ x : A \vdash e_1 : C \qquad \Gamma,\ y : B \vdash e_2 : C}{\Gamma \vdash \mathsf{case}\ e\ \mathsf{of}\ \mathsf{in}_1\, x \Rightarrow e_1;\ \mathsf{in}_2\, y \Rightarrow e_2 : C}\ (\text{Case})$$

Tres premisas: el término que se examina, la rama izquierda con $x : A$ en el contexto y la rama derecha con $y : B$. Las dos ramas deben tener el mismo tipo $C$, que es el del término entero. Cuando lo que se examina es una inyección, ya se sabe qué rama toca:

$$\mathsf{case}\ (\mathsf{in}_1\, e)\ \mathsf{of}\ \mathsf{in}_1\, x \Rightarrow e_1;\ \mathsf{in}_2\, y \Rightarrow e_2 \leadsto e_1[x := e]$$

$$\mathsf{case}\ (\mathsf{in}_2\, e)\ \mathsf{of}\ \mathsf{in}_1\, x \Rightarrow e_1;\ \mathsf{in}_2\, y \Rightarrow e_2 \leadsto e_2[y := e]$$

Ni Python ni TypeScript traen las sumas de fábrica con esta forma, pero se construyen con poco esfuerzo. En TypeScript, con dos formas de objeto que se distinguen por un campo `tag`; en Python, con dos clases:

```typescript
type Either<A, B> = { tag: "left"; value: A } | { tag: "right"; value: B };

function caseOf<A, B, C>(s: Either<A, B>, f: (x: A) => C, g: (y: B) => C): C {
  switch (s.tag) {
    case "left":
      return f(s.value);
    case "right":
      return g(s.value);
  }
}
```

```python
@dataclass(frozen=True)
class Left[A]:
    value: A


@dataclass(frozen=True)
class Right[B]:
    value: B


def case_of[A, B, C](s: Left[A] | Right[B], f: Callable[[A], C], g: Callable[[B], C]) -> C:
    match s:
        case Left(value=x):
            return f(x)
        case Right(value=y):
            return g(y)
```

`Left` y `Right` son clases de datos genéricas (`dataclass` se importa de `dataclasses`), cada una con un único campo; `Left(e)` hace el papel de $\mathsf{in}_1\, e$. La barra `|` entre tipos se lee «o»: el parámetro `s` es un `Left[A]` o un `Right[B]`, y en TypeScript `type` da nombre a un tipo que es un objeto de la primera forma o de la segunda. `frozen=True` solo impide modificar el campo después de crear el valor. La instrucción `match` examina `s`, y el patrón `Left(value=x)` significa «si es un `Left`, llama `x` a su campo `value`». La función `case_of` es el término $\mathsf{case}$ con las dos ramas dadas como funciones:

```python
def successor(n: int) -> int:
    return n + 1


def length(s: str) -> int:
    return len(s)


print(case_of(Left(3), successor, length))  # 4
print(case_of(Right("adiós"), successor, length))  # 5
```

```typescript
const successor = (n: number): number => n + 1;
const length = (s: string): number => s.length;

console.log(caseOf({ tag: "left", value: 3 }, successor, length)); // 4
console.log(caseOf({ tag: "right", value: "adiós" }, successor, length)); // 5
```

El [capítulo 4](04-la-correspondencia.md) vuelve sobre estas definiciones con más calma: por qué hace falta la etiqueta y cómo comprueba el verificador que no se olvida ningún caso.

### Unit y vacío

El tipo *unit* (unit type), $\mathbf{1}$, tiene un único valor, $\langle\rangle$, que puede leerse como «el par de cero componentes». Es el tipo de `None` en Python y de `null` en TypeScript. Construirlo no requiere nada:

$$\frac{}{\Gamma \vdash \langle\rangle : \mathbf{1}}\ (\text{Unit})$$

No hay término para usarlo: de un valor que no contiene información no hay nada que sacar.

El tipo *vacío* (empty type), $\mathbf{0}$, es el que no tiene valores, como `Never` y `never`. **No hay ningún término que lo construya.** Sí hay uno para usarlo:

$$\frac{\Gamma \vdash e : \mathbf{0}}{\Gamma \vdash \mathsf{absurd}\ e : A}\ (\text{Absurd})$$

Si $e$ fuera de tipo vacío, $\mathsf{absurd}\ e$ tendría el tipo $A$ que se quiera. Puede entenderse como un análisis por casos sobre un tipo con cero formas de construcción: cero ramas que escribir, y ninguna restricción sobre el tipo del resultado. No es una trampa, porque a diferencia de `raise` no fabrica nada de la nada: para escribir $\mathsf{absurd}\ e$ hay que tener antes un $e$ de tipo $\mathbf{0}$, y eso solo puede ocurrir en un contexto con hipótesis imposibles de satisfacer, es decir, en código que no se ejecutará nunca. Con él se escribe una función desde el vacío hacia cualquier tipo, $\lambda x.\, \mathsf{absurd}\ x$, de tipo $\mathbf{0} \to A$: corresponde al habitante que el ejercicio 1.1 encontró en `Callable[[Never], bool]` (único con el criterio de aquel ejercicio: dos funciones son la misma si devuelven lo mismo para cada argumento).

Ni $\mathbf{1}$ ni $\mathbf{0}$ tienen regla de reducción: al primero le falta el uso y al segundo, la construcción.

### Las once reglas, reunidas

Además de (Var), cada tipo tiene sus reglas para construir y para usar:

$$\frac{x : A \in \Gamma}{\Gamma \vdash x : A}\ (\text{Var})$$

| Tipo | Construir | Usar |
|---|---|---|
| $\to$ | $\dfrac{\Gamma,\ x : A \vdash e : B}{\Gamma \vdash \lambda x.\, e : A \to B}\ (\text{Abs})$ | $\dfrac{\Gamma \vdash e_1 : A \to B \qquad \Gamma \vdash e_2 : A}{\Gamma \vdash e_1\ e_2 : B}\ (\text{App})$ |
| $\times$ | $\dfrac{\Gamma \vdash e_1 : A \qquad \Gamma \vdash e_2 : B}{\Gamma \vdash \langle e_1, e_2 \rangle : A \times B}\ (\text{Par})$ | $\dfrac{\Gamma \vdash e : A \times B}{\Gamma \vdash \pi_1\, e : A}\ (\text{Proy}_1) \qquad \dfrac{\Gamma \vdash e : A \times B}{\Gamma \vdash \pi_2\, e : B}\ (\text{Proy}_2)$ |
| $+$ | $\dfrac{\Gamma \vdash e : A}{\Gamma \vdash \mathsf{in}_1\, e : A + B}\ (\text{Iny}_1) \qquad \dfrac{\Gamma \vdash e : B}{\Gamma \vdash \mathsf{in}_2\, e : A + B}\ (\text{Iny}_2)$ | (Case), más arriba |
| $\mathbf{1}$ | $\dfrac{}{\Gamma \vdash \langle\rangle : \mathbf{1}}\ (\text{Unit})$ | no tiene |
| $\mathbf{0}$ | no tiene | $\dfrac{\Gamma \vdash e : \mathbf{0}}{\Gamma \vdash \mathsf{absurd}\ e : A}\ (\text{Absurd})$ |

Las reglas de reducción son cinco, y las cinco tienen la misma forma, un término de uso aplicado directamente a uno de construcción del mismo tipo:

| Tipo | Redex | Se reduce a |
|---|---|---|
| $\to$ | $(\lambda x.\, e_1)\ e_2$ | $e_1[x := e_2]$ |
| $\times$ | $\pi_1\, \langle e_1, e_2 \rangle$ | $e_1$ |
| $\times$ | $\pi_2\, \langle e_1, e_2 \rangle$ | $e_2$ |
| $+$ | $\mathsf{case}\ (\mathsf{in}_1\, e)\ \mathsf{of}\ \mathsf{in}_1\, x \Rightarrow e_1;\ \mathsf{in}_2\, y \Rightarrow e_2$ | $e_1[x := e]$ |
| $+$ | $\mathsf{case}\ (\mathsf{in}_2\, e)\ \mathsf{of}\ \mathsf{in}_1\, x \Rightarrow e_1;\ \mathsf{in}_2\, y \Rightarrow e_2$ | $e_2[y := e]$ |

En adelante, *redex* es cualquiera de las cinco formas de la columna central, β-reducción es el nombre común de las cinco reglas y *forma normal* es un término sin ningún redex de ninguna clase. Todo lo dicho en la sección 3.3, incluida la confluencia, vale para el cálculo ampliado. También se mantiene que el término dicta la derivación, porque sigue habiendo una regla por cada forma de término.

Once reglas de tipado, repartidas en una tabla de cinco filas con una columna para construir y otra para usar; y cinco reglas de reducción que deshacen una construcción seguida de un uso. Si la tabla de la sección 2.5 y la definición de rodeo de la sección 2.7 te vienen a la cabeza, es lo que se pretendía. Guarda la observación para el capítulo siguiente.

### Un ejemplo completo: `swap`

El término $\lambda p.\, \langle \pi_2\, p, \pi_1\, p \rangle$ recibe un par y lo devuelve con las componentes cambiadas. Es la función `swap` del capítulo 1. Su derivación de tipado, en lista:

| N.º | Juicio | Justificación |
|---|---|---|
| 1 | $p : A \times B \vdash p : A \times B$ | Var |
| 2 | $p : A \times B \vdash \pi_2\, p : B$ | $\text{Proy}_2$, de 1 |
| 3 | $p : A \times B \vdash \pi_1\, p : A$ | $\text{Proy}_1$, de 1 |
| 4 | $p : A \times B \vdash \langle \pi_2\, p, \pi_1\, p \rangle : B \times A$ | Par, de 2 y 3 |
| 5 | $\vdash \lambda p.\, \langle \pi_2\, p, \pi_1\, p \rangle : A \times B \to B \times A$ | Abs, de 4 |

Ahora lo ejecutamos. En un contexto con $x : A$ e $y : B$, aplicamos `swap` al par $\langle x, y \rangle$:

$$(\lambda p.\, \langle \pi_2\, p, \pi_1\, p \rangle)\ \langle x, y \rangle \leadsto \langle \pi_2\, \langle x, y \rangle, \pi_1\, \langle x, y \rangle \rangle \leadsto \langle y, \pi_1\, \langle x, y \rangle \rangle \leadsto \langle y, x \rangle$$

El primer paso es de función: el par entra en el lugar de $p$, dos veces. Eso crea dos redex de producto que antes no estaban, y los otros dos pasos los resuelven. El resultado, $\langle y, x \rangle$, está en forma normal. Es lo que hace `swap((1, "uno"))` en Python, con el detalle de cada paso a la vista.

### `curry` y `uncurry`

Con pares en el lenguaje hay dos maneras de escribir una función de dos argumentos: que reciba un par, con tipo $A \times B \to C$, o currificada, con tipo $A \to B \to C$. Dos términos convierten una en otra:

$$\lambda f.\, \lambda x.\, \lambda y.\, f\ \langle x, y \rangle \quad\text{tiene tipo}\quad (A \times B \to C) \to (A \to B \to C)$$

$$\lambda f.\, \lambda p.\, f\ (\pi_1\, p)\ (\pi_2\, p) \quad\text{tiene tipo}\quad (A \to B \to C) \to (A \times B \to C)$$

El primero recibe una función $f$ que espera un par y devuelve una que espera los argumentos de uno en uno: cuando los tiene, forma el par y se lo pasa a $f$. El segundo hace lo contrario: recibe una función currificada y devuelve una que desmonta el par. Son `curry` y `uncurry`; el ejercicio 3.4 te pide sus derivaciones, y el capítulo 4, sus versiones en Python y TypeScript.

## 3.6 Lo que garantizan los tipos

Tenemos un lenguaje (los términos), una noción de ejecución (la reducción) y un sistema de tipos (las once reglas). Falta ver qué relación hay entre los dos últimos. Son tres resultados: la preservación de tipos y la normalización fuerte, que enunciamos sin demostrar, y las formas canónicas, cuya demostración es el ejercicio 3.9. Por el camino demostramos que $\Omega$ no tiene tipo.

### Reducir no cambia el tipo

La reducción de funciones descansa en la sustitución, así que lo primero es saber que sustituir respeta los tipos:

> **Proposición (Sustitución).** Si $\Gamma,\ x : A \vdash e : B$ y $\Gamma \vdash s : A$ son derivables, entonces $\Gamma \vdash e[x := s] : B$ es derivable.

La idea es la de cortar y pegar: en la derivación de $e$, cada uso de (Var) sobre $x$ se reemplaza por la derivación de $s$, con las declaraciones de más que haga falta (añadir declaraciones a un contexto no estropea una derivación, igual que en la sección 2.3). No lo demostramos con detalle. Compárala con la proposición del mismo nombre de la sección 2.7.

> **Teorema (Preservación de tipos; enunciado sin demostración).** Si $\Gamma \vdash e : A$ es derivable y $e \leadsto e'$, entonces $\Gamma \vdash e' : A$ es derivable.

En inglés se llama *type preservation* o *subject reduction*. Dice que el tipo de un término es una promesa sobre su resultado que la ejecución no rompe por el camino. En el ejemplo de `swap`, los cuatro términos de la cadena tienen tipo $B \times A$ en el contexto $x : A,\ y : B$.

### Todo término bien tipado termina

> **Teorema (Normalización fuerte; enunciado sin demostración).** Si $e$ está bien tipado, toda secuencia de reducciones que empieza en $e$ es finita.

*Fuerte* (strong normalization) alude a «toda»: no solo existe una manera de llegar a la forma normal, sino que es imposible no llegar, se elija en cada paso el redex que se elija. Con la confluencia, el resultado es que **todo término bien tipado tiene exactamente una forma normal, y cualquier estrategia la encuentra**.

No es un resultado evidente, y la demostración (la técnica habitual se debe a William Tait, 1967) es bastante más difícil que todo lo que hemos hecho. La dificultad está en que reducir no siempre acorta. En el ejemplo de `swap`, el primer paso copió el argumento y dejó dos redex donde había uno; con un argumento mayor que $\langle x, y \rangle$ habría dejado, además, un término más largo que el de partida. Nada en la forma de las reglas impide que un término crezca para siempre; lo impiden los tipos.

Este teorema es el que convierte el cálculo simplemente tipado en el lenguaje sin trampas que pedía la sección 1.5. No tiene excepciones ni forma de desactivar el verificador, porque no hay términos para ello. Y la otra trampa, no terminar, está excluida por un teorema.

También recibe definición exacta, como prometió la sección 2.1, la palabra «método» de la tabla BHK: un método que transforma cosas de tipo $A$ en cosas de tipo $B$ es un término bien tipado de tipo $A \to B$. Que el método funcione con *cualquier* entrada y entregue siempre un resultado ya no es una exigencia informal, sino la consecuencia de los dos teoremas anteriores.

### Ω no tiene tipo

Si $\Omega$ estuviera bien tipado, la normalización fuerte sería falsa, luego no lo está. Pero se puede ver directamente, y el argumento es corto.

> **Proposición.** El término $\lambda x.\, x\ x$ no está bien tipado, y $\Omega$ tampoco.

*Demostración.* Supongamos que $\Gamma \vdash \lambda x.\, x\ x : D$ fuera derivable. El término es una abstracción, así que la derivación termina en (Abs): $D$ es de la forma $A \to B$ y la premisa es $\Gamma,\ x : A \vdash x\ x : B$. Ese término es una aplicación, así que su derivación termina en (App), con premisas $\Gamma,\ x : A \vdash x : C \to B$ y $\Gamma,\ x : A \vdash x : C$ para algún tipo $C$. Las dos salen de (Var), que solo da a $x$ el tipo que el contexto le declara, que es $A$. Luego $A$ es $C \to B$ y, a la vez, $A$ es $C$: el tipo $C$ tendría que ser el mismo que $C \to B$. Es imposible, porque $C \to B$ tiene más símbolos que $C$. En cuanto a $\Omega$, una derivación suya contendría, como premisa de (App), una derivación de $\lambda x.\, x\ x$. ∎

Es lo que decían mypy y tsc en la sección 3.4, ahora para todas las anotaciones posibles. La demostración usa dos propiedades de los tipos simples: son expresiones finitas, y cada variable tiene un solo tipo en el contexto.

> **Advertencia (los tipos de Python y TypeScript no son simples).** Los dos lenguajes admiten tipos definidos en función de sí mismos, como `type SelfFn<B> = (x: SelfFn<B>) => B`. Con un tipo así, la autoaplicación pasa el verificador sin `any` y sin ninguna otra vía de escape, y $\Omega$ vuelve a entrar. El ejercicio 3.8 lo comprueba. La garantía de terminación es del cálculo de este capítulo, no de los lenguajes con los que lo ilustramos.

### Los resultados tienen forma de construcción

Queda por ver qué aspecto tiene el resultado de un programa completo.

> **Proposición (Formas canónicas).** Sea $e$ un término cerrado, en forma normal y con $\vdash e : A$ derivable. Entonces $e$ es un término de construcción: una abstracción si $A$ es un tipo función, un par si es un producto, una inyección si es una suma, y $\langle\rangle$ si es $\mathbf{1}$. En particular, $A$ no es $\mathbf{0}$ ni un tipo base.

El ejercicio 3.9 te guía en la demostración, que sigue paso a paso la de la última proposición de la sección 2.7. Tiene dos consecuencias que usaremos.

**El tipo vacío está vacío.** Si hubiera un término cerrado de tipo $\mathbf{0}$, su forma normal, que existe por la normalización fuerte, sería también cerrada y de tipo $\mathbf{0}$, por la preservación de tipos (y porque reducir no crea variables libres). La proposición dice que no puede haberla. Así que $\mathbf{0}$ no tiene habitantes, y no porque lo hayamos decretado al no darle término de construcción: es un teorema sobre el cálculo entero, que excluye también los caminos indirectos, como obtener un $\mathbf{0}$ llamando a una función o proyectando un par.

**Un programa de tipo suma decide.** Un término cerrado de tipo $A + B$ se reduce a $\mathsf{in}_1\, e$ o a $\mathsf{in}_2\, e$. Ejecutarlo dice de qué lado está.

### El precio

La garantía se paga. En el cálculo simplemente tipado no se puede escribir un bucle que quizá no termine, y por tanto tampoco muchos programas útiles que sí terminan pero no por razones que este sistema de tipos alcance a ver. Es un lenguaje deliberadamente pobre, y nadie programa en él.

Lo que nos importa es que marca los dos extremos. En uno, Python y TypeScript: se puede escribir todo, y por eso sus tipos, leídos como enunciados, no garantizan nada. En el otro, este cálculo: sus tipos garantizan mucho, y se puede escribir poco. Lean está construido para quedarse con lo mejor de los dos, con un sistema de tipos mucho más rico y una forma de recursión que conserva la terminación. Lo veremos a partir de la Parte II.

Antes hay que cerrar la Parte I. Este capítulo ha ido dejando señales: las mismas letras, las mismas once reglas, derivaciones que se superponen, una proposición de sustitución repetida, redex que parecen rodeos. El [capítulo 4](04-la-correspondencia.md) pone las dos columnas una al lado de la otra y dice con precisión en qué consiste el parecido.

## Ejercicios

Las plantillas de los ejercicios de programación están en `codigo/cap03_ejercicios.py` y `codigo/cap03_ejercicios.ts`, con la misma convención que en el capítulo 1: los cuerpos por hacer contienen `raise NotImplementedError` o `throw new Error("por hacer")`. Las soluciones están en [F-soluciones-03.md](F-soluciones-03.md).

**Ejercicio 3.1 (★).** Sobre la ligadura.

1. En cada término, di qué apariciones de variables son libres y, para las ligadas, qué $\lambda$ las liga: $\lambda x.\, x\ y$; $\lambda x.\, \lambda y.\, x\ (\lambda x.\, x\ y)$; $(\lambda x.\, x)\ x$.
2. Di cuáles de estas parejas son α-equivalentes: $\lambda x.\, \lambda y.\, x\ y$ y $\lambda y.\, \lambda x.\, y\ x$; $\lambda x.\, x\ z$ y $\lambda y.\, y\ z$; $\lambda x.\, x\ z$ y $\lambda z.\, z\ z$; $\lambda x.\, \lambda y.\, y$ y $\lambda x.\, \lambda x.\, x$.

**Ejercicio 3.2 (★).** Calcula las sustituciones siguientes.

1. $(\lambda y.\, x\ y)[x := z]$
2. $(\lambda x.\, x\ y)[x := z]$
3. $(\lambda y.\, x\ y)[x := y]$
4. $(x\ (\lambda x.\, x)\ x)[x := \lambda z.\, z]$

**Ejercicio 3.3 (★).** Reduce cada término hasta su forma normal, escribiendo todos los pasos, o explica por qué no la tiene.

1. $(\lambda x.\, \lambda y.\, y)\ a\ b$
2. $(\lambda f.\, \lambda x.\, f\ (f\ x))\ (\lambda z.\, z)\ a$
3. $(\lambda x.\, x\ x)\ (\lambda y.\, y)$
4. $(\lambda x.\, \lambda y.\, x)\ y$

**Ejercicio 3.4 (★★).** Derivaciones de tipado. Hazlas en lista, salvo la primera.

1. Dibuja el árbol de $\vdash \lambda x.\, \lambda y.\, x : A \to B \to A$.
2. Deriva $\vdash \lambda f.\, \lambda g.\, \lambda x.\, g\ (f\ x) : (A \to B) \to (B \to C) \to (A \to C)$.
3. Deriva los tipos que la sección 3.5 da a `curry` y a `uncurry`.

Compara después tus tres listas con las derivaciones de `compose`, `curry` y `uncurry` de la sección 2.6. ¿Qué tienen en común, línea por línea?

**Ejercicio 3.5 (★★).** Traduce cada término a una función genérica currificada, en Python y en TypeScript, cuya firma sea el tipo indicado. Sin trampas.

1. $\lambda f.\, \lambda y.\, \lambda x.\, f\ x\ y$, de tipo $(A \to B \to C) \to B \to A \to C$
2. $\lambda x.\, \lambda f.\, f\ x$, de tipo $A \to (A \to B) \to B$
3. $\lambda f.\, \lambda g.\, \lambda x.\, f\ x\ (g\ x)$, de tipo $(A \to B \to C) \to (A \to B) \to A \to C$

```python
def flip_curried[A, B, C](f: Callable[[A], Callable[[B], C]]) -> Callable[[B], Callable[[A], C]]:
    raise NotImplementedError


def apply_to[A, B](x: A) -> Callable[[Callable[[A], B]], B]:
    raise NotImplementedError


def share[A, B, C](f: Callable[[A], Callable[[B], C]]) -> Callable[[Callable[[A], B]], Callable[[A], C]]:
    raise NotImplementedError
```

**Ejercicio 3.6 (★★).** Sumas y productos.

1. Sea $t$ el término $\lambda s.\, \mathsf{case}\ s\ \mathsf{of}\ \mathsf{in}_1\, x \Rightarrow \mathsf{in}_2\, x;\ \mathsf{in}_2\, y \Rightarrow \mathsf{in}_1\, y$. Deriva $\vdash t : A + B \to B + A$.
2. Reduce $t\ (\mathsf{in}_1\, a)$ hasta su forma normal.
3. Escribe un término de tipo $A \times (B + C) \to (A \times B) + (A \times C)$ y redúcelo, aplicado a $\langle a, \mathsf{in}_2\, c \rangle$, hasta su forma normal.

**Ejercicio 3.7 (★★).** Para cada término, da un tipo que tenga (con el contexto vacío) o explica por qué no está bien tipado.

1. $\lambda f.\, f\ (\lambda x.\, x)$
2. $(\lambda x.\, x)\ (\lambda x.\, x)$
3. $\lambda p.\, (\pi_1\, p)\ (\pi_2\, p)$
4. $\langle\rangle\ \langle\rangle$
5. $\lambda x.\, \pi_1\, (\mathsf{in}_1\, x)$
6. $\lambda f.\, \lambda x.\, \mathsf{absurd}\ (f\ x)$

**Ejercicio 3.8 (★★★).** La advertencia de la sección 3.6 afirma que con un tipo definido en función de sí mismo la autoaplicación pasa el verificador.

```typescript
type SelfFn<B> = (x: SelfFn<B>) => B;
```

```python
type SelfFn[B] = Callable[[SelfFn[B]], B]
```

(En Python, la instrucción `type` da nombre a un tipo, y el nombre puede aparecer en su propia definición.)

1. Escribe con ese tipo, en uno de los dos lenguajes, una función `self_apply_rec` que aplique su argumento a sí mismo, y una función `omega_int`, sin argumentos y con tipo de retorno `int` o `number`, cuyo cuerpo sea $\Omega$. Comprueba que el verificador las acepta sin `Any`, sin conversiones forzadas de tipo y sin excepciones.
2. ¿Qué ocurre al llamar a `omega_int`? Cambia su tipo de retorno por otro cualquiera, por ejemplo el de las funciones de `bool` en `str`: ¿sigue pasando el verificador? Leídas como en el capítulo 1, ¿qué firmas se pueden «implementar» de esta manera?
3. ¿Qué paso de la demostración de que $\lambda x.\, x\ x$ no tiene tipo simple deja de valer para `SelfFn`?

**Ejercicio 3.9 (★★★).** Formas canónicas.

1. Demuestra la proposición de formas canónicas de la sección 3.6. Sugerencia: supón que $e$ es cerrado, normal y bien tipado, pero no es un término de construcción; entonces es un término de uso (aplicación, proyección, $\mathsf{case}$ o $\mathsf{absurd}$). Mira el subtérmino sobre el que actúa y repite el razonamiento.
2. Da un contexto $\Gamma$ y un término $e$ en forma normal tales que $\Gamma \vdash e : \mathbf{0}$ sea derivable. ¿Contradice eso la proposición?
3. Usa que $\mathbf{0}$ no tiene habitantes para justificar que la conversa, $(A \to B) \to (B \to A)$, no tiene ningún habitante cuando $A$ es $\mathbf{0}$ y $B$ es $\mathbf{1}$. ¿Y si se toman al revés, $A$ como $\mathbf{1}$ y $B$ como $\mathbf{0}$?

## Resumen

- El cálculo lambda tiene tres formas de término: variable, abstracción $\lambda x.\, e$ (función anónima) y aplicación $e_1\ e_2$ (llamada). Las funciones de varios argumentos se obtienen por currificación.
- Una $\lambda$ liga su variable en el cuerpo. Los términos que solo difieren en los nombres de las variables ligadas son α-equivalentes y se consideran iguales. La sustitución $e[x := s]$ reemplaza las apariciones libres de $x$ y renombra lo necesario para no capturar variables.
- Ejecutar es reducir. La β-reducción, $(\lambda x.\, e_1)\ e_2 \leadsto e_1[x := e_2]$, es la llamada a función. Un término sin redex está en forma normal; por la confluencia, la forma normal es única si existe.
- $\Omega$, que es $(\lambda x.\, x\ x)\ (\lambda x.\, x\ x)$, se reduce a sí mismo y no tiene forma normal.
- Un juicio de tipado $\Gamma \vdash e : A$ asigna un tipo a un término en un contexto que declara los tipos de sus variables libres. Las reglas (Var), (Abs) y (App) dan tipo a variables, abstracciones y aplicaciones, y el término dicta la derivación.
- Las declaraciones de un contexto llevan nombre: $x : A,\ y : A$ son dos hipótesis distintas, y por eso $\lambda x.\, \lambda y.\, x$ y $\lambda x.\, \lambda y.\, y$ son dos habitantes distintos de $A \to A \to A$.
- Productos, sumas, unit y vacío añaden pares y proyecciones, inyecciones y análisis por casos, $\langle\rangle$ y $\mathsf{absurd}$. En total, once reglas de tipado y cinco de reducción, cada una de estas con la forma «un uso aplicado a una construcción».
- Preservación de tipos: reducir no cambia el tipo. Normalización fuerte: todo término bien tipado termina, se reduzca en el orden que se reduzca.
- $\Omega$ no tiene tipo simple. Un término cerrado, normal y bien tipado es un término de construcción, y por eso el tipo $\mathbf{0}$ no tiene habitantes.

## Conceptos introducidos

- Función anónima; currificación (currying) y aplicación parcial (sección 3.1)
- Cálculo lambda (lambda calculus); término: variable, abstracción $\lambda x.\, e$, aplicación $e_1\ e_2$; convenios de paréntesis (sección 3.2)
- Variable ligada y libre; término cerrado (sección 3.2)
- α-equivalencia (sección 3.2)
- Sustitución $e[x := s]$; captura de variables (sección 3.2)
- Redex; β-reducción; paso de reducción $\leadsto$; reducción en varios pasos $\twoheadrightarrow$ (sección 3.3)
- Forma normal; normalizar; estrategia de reducción (sección 3.3)
- Confluencia, enunciada (sección 3.3)
- $\Omega$, término sin forma normal (sección 3.3)
- Tipo simple; tipo base; tipo función (sección 3.4)
- Contexto de tipado, declaración $x : A$; juicio de tipado $\Gamma \vdash e : A$ (sección 3.4)
- Reglas (Var), (Abs), (App); derivación de tipado; término bien tipado; cálculo lambda simplemente tipado (sección 3.4)
- Hipótesis con nombre: dos declaraciones del mismo tipo son distinguibles (sección 3.4)
- Habitante de un tipo como término cerrado (sección 3.4)
- Producto $A \times B$: par $\langle e_1, e_2 \rangle$, proyecciones $\pi_1$, $\pi_2$; reglas (Par), ($\text{Proy}_1$), ($\text{Proy}_2$) (sección 3.5)
- Suma $A + B$: inyecciones $\mathsf{in}_1$, $\mathsf{in}_2$, análisis por casos $\mathsf{case}$; reglas ($\text{Iny}_1$), ($\text{Iny}_2$), (Case); `Left`, `Right`, `Either`, `case_of` en Python y TypeScript, en versión mínima (sección 3.5)
- Unit $\mathbf{1}$ y $\langle\rangle$, regla (Unit); vacío $\mathbf{0}$ y $\mathsf{absurd}$, regla (Absurd) (sección 3.5)
- Reglas de reducción de pares y sumas; redex y forma normal en el cálculo ampliado (sección 3.5)
- `swap`, `curry` y `uncurry` como términos (sección 3.5)
- Sustitución en derivaciones de tipado; preservación de tipos, enunciada (sección 3.6)
- Normalización fuerte (strong normalization), enunciada (sección 3.6)
- $\Omega$ no está bien tipado; tipos definidos en función de sí mismos, solo como advertencia (sección 3.6)
- Formas canónicas; el tipo $\mathbf{0}$ no tiene habitantes (sección 3.6)
