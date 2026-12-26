# Capítulo 16. Tipos función dependientes y `∀`

## Objetivos de aprendizaje

Al terminar este capítulo sabrás:

- definir una familia de tipos indexada por valores, por recursión o con `inductive`, y programar con `Vec α n` funciones cuya firma habla de longitudes;
- leer y escribir tipos función dependientes, `(x : α) → β x`, enunciar sus reglas de formación, introducción y eliminación, y explicar por qué `α → β` es un caso particular;
- enunciar con `∀`, predicados y relaciones propiedades que hablan de valores, y demostrarlas con `fun` y con la aplicación, combinándolas con las conectivas del capítulo 14;
- predecir cuándo `rfl` demuestra una igualdad que contiene variables;
- leer del todo `∀ {α}`, `{n : Nat}` y `@`, y decidir cuándo conviene que un argumento sea implícito;
- explicar qué tienen en común los genéricos de Python y TypeScript con el `∀` de Lean, y qué les falta.

## Prerrequisitos

Del registro de conceptos, este capítulo usa:

- del [capítulo 3](03-calculo-lambda.md): la sustitución $e[x := s]$ (3.2), la β-reducción (3.3) y las reglas (Abs) y (App) (3.4);
- del [capítulo 4](04-la-correspondencia.md): el borrado de términos (4.1), las filas 11 y 12 de la tabla y el ejemplo informal de $\forall$ (4.2), y la última limitación de Python y TypeScript (4.6);
- de los capítulos [8](08-datos.md) y [9](09-recursion-y-totalidad.md): `inductive`, `match`, `nomatch`, las definiciones por ecuaciones, los patrones `0` y `k + 1` y la recursión estructural;
- del [capítulo 10](10-polimorfismo.md): los tipos como argumentos, los argumentos implícitos y `@` (10.1), el error `don't know how to synthesize implicit argument` (10.2), `List` (10.3), los predicados booleanos (10.4) y la lectura lógica de las llaves (10.7);
- del [capítulo 11](11-clases-de-tipos.md): los argumentos de instancia `[…]`, en una sola frase;
- del [capítulo 14](14-conectivas-en-lean.md): `theorem`, `example`, las conectivas y sus términos, `have` y `show … from`, y los oráculos de la sección 14.8;
- del [capítulo 15](15-universos.md): `Sort u` e `imax`, `=`, `rfl` e «igual por definición» (15.4), las flechas con nombre a las que Lean responde con `∀` (15.5), y el kernel y el elaborador (15.8).

No usa nada de los capítulos 12 y 13. El código está en `codigo/Cap16.lean`, comprobado con la toolchain `leanprover/lean4:v4.36.0`. El archivo no importa nada: repite el teorema `CH.swap` del capítulo 14.

## Motivación: lo que el tipo no sabe decir

Tres funciones de la sección 10.3, con tres respuestas que ya conoces:

```lean
#eval List.replicate 3 'a'          -- ['a', 'a', 'a']
#eval List.zip [1, 2, 3] ["uno"]    -- [(1, "uno")]
#eval ([] : List Nat).head?         -- none
```

Las tres saben algo que su tipo calla. `List.replicate 3 'a'` tiene exactamente tres elementos, pero su tipo es `List Char`, el mismo que el de la lista vacía. `List.zip` empareja dos listas, y cuando una es más corta tira sin avisar lo que sobra de la otra. Y `head?` devuelve un `Option` porque la lista podría estar vacía, aunque quien la llama sepa que no lo está.

En los tres casos, la información que falta es un número, la longitud, y un número es un *valor*. Los tipos de datos que hemos escrito hasta ahora mencionan otros tipos (`List Char` menciona a `Char`), pero ninguno menciona un valor. Solo lo hacían las igualdades de la sección 15.4, como `2 + 2 = 4`, que son proposiciones: el primer aviso de lo que viene. En Python ocurre igual: `tuple[str, str, str]` es el tipo de las ternas de cadenas, y no hay manera de escribir «la tupla de `n` cadenas, donde `n` es el primer argumento».

Hay una segunda deuda, más antigua. La sección 4.2 explicó que una prueba de $\forall n \in \mathbb{N}.\ n + 0 = n$ es una función que recibe un número $n$ y devuelve una prueba de $n + 0 = n$: para el 3, una de $3 + 0 = 3$; para el 5, una de $5 + 0 = 5$. Son tipos distintos, y por eso aquella fila de la tabla se quedó sin código.

Las dos deudas son la misma pregunta:

> ¿Puede el tipo del resultado de una función depender del *valor* de su argumento? Y si puede, ¿qué tiene que ver eso con «para todo»?

Las respuestas, por adelantado. Puede: `Vec.replicate n x` tendrá tipo `Vec α n`, «vector de `n` elementos», y el `n` del tipo será el `n` del argumento. El tipo de esas funciones no es nuevo para ti: es la flecha con nombre de la sección 10.1, `(α : Type) → α → α`, solo que ahora el argumento con nombre puede ser un número. Y el «para todo» de la lógica, el `∀` que Lean lleva dos capítulos escribiendo en sus respuestas, es esa misma flecha cuando el resultado es una proposición. Demostrar un `∀` es escribir un `fun`, y usarlo es aplicar la función.

## 16.1 Familias de tipos: tipos indexados por valores

### Una función que devuelve un tipo

Que una función devuelva un tipo no es novedad: `Not` recibe una proposición y devuelve otra (sección 14.6), y `MyList` es una función de `Type` en `Type` (sección 10.2). Lo que no hemos hecho es partir de un *dato*. Nada lo impide:

```lean
def Tuple (α : Type) : Nat → Type
  | 0 => Unit
  | n + 1 => α × Tuple α n

#check Tuple Nat      -- Tuple Nat : Nat → Type
#check Tuple Nat 3    -- Tuple Nat 3 : Type
```

`Tuple α` es una función recursiva corriente, definida por ecuaciones (sección 9.1). Lo único especial es lo que devuelve: para el `0`, el tipo `Unit`; para `n + 1`, el tipo de los pares formados por un `α` y un `Tuple α n`. Así, `Tuple Nat 3` es un tipo, y Lean sabe cuál calculando:

```lean
def triple : Tuple Nat 3 := (1, 2, 3, ())

#eval triple.2.1    -- 2

example : Tuple Nat 3 = (Nat × Nat × Nat × Unit) := rfl
```

Para aceptar `triple`, Lean despliega `Tuple Nat 3` hasta `Nat × Nat × Nat × Unit` y comprueba que el valor tiene ese tipo. La última línea lo dice con el `rfl` de la sección 15.4: los dos tipos son iguales por definición. Los tipos son expresiones, y las expresiones se calculan.

> **Definición (Familia de tipos, tipo dependiente).** Una *familia de tipos* (type family) indexada por un tipo `α` es una función `β : α → Type` (o, en general, `α → Sort u`): asigna a cada valor `a : α` un tipo `β a`. El valor `a` es el *índice*. Un tipo que menciona un valor, como `Tuple Nat 3`, se llama *tipo dependiente* (dependent type).

`Tuple Nat` es una familia indexada por `Nat`: un tipo por cada longitud. Es lo que Python no sabía escribir.

### Una familia inductiva: `Vec`

`Tuple Nat 3` no es un tipo propio, sino una abreviatura de pares anidados. La manera habitual de definir una familia es otra: declararla entera, de una vez, con `inductive`.

```lean
inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (head : α) (tail : Vec α n) : Vec α (n + 1)
```

Compárala con `MyList` (sección 10.2), que era `inductive MyList (α : Type) where` con los constructores `nil` y `cons (head : α) (tail : MyList α)`. Hay dos diferencias.

La primera está en la cabecera. Detrás de los parámetros hay dos puntos y un tipo, `Nat → Type`. Con eso se declara que `Vec α` no es un tipo, sino una familia: hay que darle además un natural. La respuesta de `#print Or` también tenía algo detrás de los dos puntos, `Prop → Prop → Prop`, pero `#print` escribe ahí todos los argumentos, y la línea `number of parameters: 2` avisa de que en `Or` los dos son parámetros. Si pides `#print Vec`, verás `inductive Vec : Type → Nat → Type` y `number of parameters: 1`: el `Nat` es el índice.

La segunda está en los constructores. Como `Vec α` es una familia, cada constructor tiene que decir a qué miembro de la familia pertenece lo que construye, y lo dice después de sus propios dos puntos. `nil` construye un `Vec α 0`. `cons` recibe un elemento y un vector de longitud `n`, y construye un `Vec α (n + 1)`. El `{n : Nat}` es un argumento implícito de `cons`: Lean lo deducirá del tipo de `tail`. La sección 16.6 vuelve sobre él.

```lean
#check Vec          -- Vec (α : Type) : Nat → Type
#check Vec Nat 3    -- Vec Nat 3 : Type
#check @Vec.nil     -- @Vec.nil : {α : Type} → Vec α 0
#check @Vec.cons    -- @Vec.cons : {α : Type} → {n : Nat} → α → Vec α n → Vec α (n + 1)
```

> **Nuevo concepto (Familia inductiva, parámetros e índices).** Una declaración `inductive T (parámetros) : I → Type where …` define una *familia inductiva* (inductive family): todos los tipos `T … i` a la vez. Lo que va antes de los dos puntos de la cabecera son los *parámetros*: son los mismos en toda la declaración, y por eso cada constructor de `Vec α` habla de vectores de `α`. Lo que va después, en la declaración que escribimos, es el *índice*: cada constructor elige el suyo, y así `nil` solo construye vectores de longitud `0`, y `cons`, de longitud `n + 1`. La distinción se estudia a fondo en el [capítulo 23](23-predicados-inductivos.md); aquí basta con esta.

Construyamos un vector y preguntemos por su tipo:

```lean
#check Vec.cons 1 (Vec.cons 2 Vec.nil)
-- Vec.cons 1 (Vec.cons 2 Vec.nil) : Vec Nat (0 + 1 + 1)

example : Vec Nat 2 := Vec.cons 1 (Vec.cons 2 Vec.nil)
```

La longitud está en el tipo. Lean la escribe `0 + 1 + 1`, que es lo que sale de aplicar dos veces la declaración de `cons` a partir del `0` de `nil`, y no se molesta en hacer la suma. No hace falta: cuando el `example` pide un `Vec Nat 2`, Lean calcula, ve que `0 + 1 + 1` y `2` son el mismo número, y acepta. Si las longitudes no cuadran, no hay cálculo que valga:

```lean
example : Vec Nat 3 := Vec.cons 1 (Vec.cons 2 Vec.nil)
```

```text
Pruebas.lean:5:46: error: Application type mismatch: The argument
  Vec.nil
has type
  Vec ?m.11 0
but is expected to have type
  Vec Nat 1
in the application
  Vec.cons 2 Vec.nil
```

(En este capítulo, los números de línea de los mensajes son los de un archivo `Pruebas.lean` que contiene antes las definiciones necesarias; aquí, la declaración de `Vec` y una línea en blanco.) Para que el total mida 3, lo que sigue al `1` debe medir 2, y lo que sigue al `2`, medir 1. Ahí está `Vec.nil`, que mide 0. Un vector con un elemento de menos es un error de tipos, como lo sería poner una cadena donde va un número.

### Funciones que hablan de longitudes

Volvamos a las tres quejas de la motivación. La cabeza de un vector no vacío:

```lean
def Vec.head {α : Type} {n : Nat} : Vec α (n + 1) → α
  | .cons x _ => x

#eval (Vec.cons 1 (Vec.cons 2 Vec.nil)).head    -- 1
```

El tipo del argumento es `Vec α (n + 1)`: un vector cuya longitud es el siguiente de algún número, o sea, que no está vacío. Por eso el resultado es un `α` y no un `Option α`. Y por eso la definición tiene una sola alternativa y Lean no reclama la de `nil`: `nil` construye un `Vec α 0`, y `0` no es de la forma `n + 1`. El análisis de casos sigue siendo exhaustivo; lo que ocurre es que Lean descarta por su cuenta los constructores cuyo índice no encaja. Pedir la cabeza del vector vacío no devuelve `none` ni falla al ejecutar. No compila:

```lean
#eval (Vec.nil : Vec Nat 0).head
```

```text
Pruebas.lean:8:6: error: Application type mismatch: The argument
  Vec.nil
has type
  Vec Nat 0
but is expected to have type
  Vec ?m.5 (?m.6 + 1)
in the application
  Vec.nil.head
```

Las funciones recursivas se escriben como con las listas, y la firma registra qué le pasa a la longitud:

```lean
def Vec.toList {α : Type} {n : Nat} : Vec α n → List α
  | .nil => []
  | .cons x v => x :: v.toList

def Vec.map {α β : Type} {n : Nat} (f : α → β) : Vec α n → Vec β n
  | .nil => .nil
  | .cons x v => .cons (f x) (v.map f)

def Vec.zip {α β : Type} {n : Nat} : Vec α n → Vec β n → Vec (α × β) n
  | .nil, .nil => .nil
  | .cons x v, .cons y w => .cons (x, y) (v.zip w)

#eval ((Vec.cons 1 (Vec.cons 2 Vec.nil)).map (· * 10)).toList    -- [10, 20]
```

`Vec.toList` olvida la longitud. `Vec.map` la conserva, y lo dice: recibe un `Vec α n` y entrega un `Vec β n`, con la misma `n`. Lean lo comprueba alternativa por alternativa. En la segunda, `n` es `k + 1` para la longitud `k` de `v`; la llamada recursiva da un `Vec β k`, y `cons` le añade uno.

`Vec.zip` arregla la segunda queja. Sus dos argumentos comparten `n`, de modo que solo hay dos combinaciones posibles: los dos vacíos o los dos con cabeza. Las mixtas, que en `List.zip` obligaban a tirar elementos, aquí no existen, y Lean no las pide. Llamarla con longitudes distintas es otro error de tipos (ejercicio 16.2).

> **Intuición (un tipo con índices es un enunciado).** La firma `Vec α n → Vec β n` afirma «`map` no cambia la longitud», y Lean lo ha comprobado al aceptar la definición. Conviene no exagerar: la firma garantiza cuántos elementos hay, no cuáles son. Enunciar y demostrar que un programa hace *lo que debe* es el trabajo del capítulo 24.

## 16.2 Funciones dependientes: `(x : α) → β x`

### El tipo del resultado menciona al argumento

Falta la primera queja, la de `replicate`. Queremos una función que reciba `n` y devuelva un vector de longitud `n`. ¿Qué tipo tiene? No es `Nat → α → Vec α 3`, ni con ningún otro número fijo. El tipo del resultado tiene que nombrar al argumento, y para nombrarlo hay que darle nombre:

```lean
def Vec.replicate {α : Type} : (n : Nat) → α → Vec α n
  | 0, _ => .nil
  | k + 1, x => .cons x (Vec.replicate k x)

#check @Vec.replicate
-- @Vec.replicate : {α : Type} → (n : Nat) → α → Vec α n

#check Vec.replicate 2 'a'    -- Vec.replicate 2 'a' : Vec Char 2
#check Vec.replicate 3 'a'    -- Vec.replicate 3 'a' : Vec Char 3

#eval (Vec.replicate 3 'a').toList    -- ['a', 'a', 'a']
```

`(n : Nat) → α → Vec α n` se lee: «dame un natural, llámalo `n`; te devuelvo una función de `α` en `Vec α n`». Las dos líneas centrales son el fenómeno que da nombre al capítulo: la misma función, aplicada a `2` y a `3`, da resultados de tipos distintos.

En la definición, el patrón decide el tipo que se pide a cada alternativa. En la primera, `n` es `0` y hay que entregar un `Vec α 0`, que es `.nil`. En la segunda, `n` es `k + 1`: la llamada recursiva da un `Vec α k`, y `cons` añade uno. `n` va detrás de los dos puntos para poder analizarlo por ecuaciones; `(n : Nat) (x : α) : Vec α n` declararía la misma función.

> **Definición (Tipo función dependiente).** Si `α` es un tipo y `β` es una familia de tipos indexada por `α`, el *tipo función dependiente* (dependent function type) `(x : α) → β x` es el tipo de las funciones que, aplicadas a un `a : α`, devuelven un valor de tipo `β a`. En los libros de teoría de tipos se escribe $\Pi x : \alpha.\ \beta\ x$, y se llama también *tipo Π* (pi type) o *producto dependiente*.

La escritura no es nueva. La sección 10.1 la presentó como «una flecha cuyo primer argumento lleva nombre» al mostrar `identityOf : (α : Type) → α → α`. Aquel era ya un tipo función dependiente: el argumento era un tipo, y la familia, la que a cada `α` le asigna el tipo `α → α`. Lo que cambia ahora es que el argumento con nombre puede ser un dato cualquiera: un número, un booleano, una lista. Tampoco es nueva en este capítulo: `Vec.cons`, `Vec.head` y `Vec.map` ya eran funciones dependientes, porque su `{n : Nat}` es un argumento con nombre que los tipos siguientes mencionan (`{n : Nat} → α → Vec α n → Vec α (n + 1)`). La diferencia con `Vec.replicate` es solo quién escribe el número: allí lo deduce Lean, y aquí lo das tú (sección 16.6).

### Las tres reglas

En el capítulo 3, el tipo función tenía dos reglas de tipado, (Abs) y (App), y los tipos se formaban con una gramática aparte. Ahora los tipos son expresiones y pueden contener variables, así que también «ser un tipo» es un juicio, y hace falta una regla más, que diga cuándo `(x : α) → β x` está bien formado. Las tres, con la notación de entonces ($\Gamma$ es el contexto, y $\lambda x.\, e$ es `fun x => e`):

$$\frac{\Gamma \vdash A : \mathsf{Sort}\ u \qquad \Gamma,\ x : A \vdash B : \mathsf{Sort}\ v}{\Gamma \vdash (x : A) \to B : \mathsf{Sort}\ (\mathsf{imax}\ u\ v)}\ (\Pi\text{-Form})$$

$$\frac{\Gamma,\ x : A \vdash e : B}{\Gamma \vdash \lambda x.\, e : (x : A) \to B}\ (\Pi\text{-Intro})$$

$$\frac{\Gamma \vdash e_1 : (x : A) \to B \qquad \Gamma \vdash e_2 : A}{\Gamma \vdash e_1\ e_2 : B[x := e_2]}\ (\Pi\text{-Elim})$$

En las tres, $B$ es una expresión en la que puede aparecer la variable $x$; es lo que en Lean escribimos `β x`.

**Formación.** Si $A$ es un tipo y, suponiendo una variable $x$ de tipo $A$, $B$ es un tipo, entonces $(x : A) \to B$ es un tipo. Su universo es el de la sección 15.5: `Sort (imax u v)`, una proposición si $B$ lo es y el máximo de los dos niveles si no.

**Introducción.** Es (Abs) con una sola diferencia: el tipo $B$ del cuerpo puede mencionar a $x$, y entonces la flecha conserva el nombre. Para construir una función dependiente se escribe un `fun`:

```lean
#check fun (n : Nat) => Vec.replicate n 'a'
-- fun n => Vec.replicate n 'a' : (n : Nat) → Vec Char n
```

**Eliminación.** Es (App) con una sola diferencia: el tipo del resultado no es $B$ a secas, sino $B$ con el argumento en el lugar de la variable, $B[x := e_2]$. Es la sustitución de la sección 3.2, hecha ahora dentro de un tipo. El tipo de `@Vec.replicate Char` es `(n : Nat) → Char → Vec Char n`. Al aplicarlo a `3`, la regla manda sustituir `n` por `3` en `Char → Vec Char n`, y queda `Char → Vec Char 3`.

La regla de cálculo no cambia: $(\lambda x.\, e_1)\ e_2 \leadsto e_1[x := e_2]$ es la β-reducción de siempre.

Un detalle del capítulo 3 sí cambia. Allí el orden de las declaraciones de un contexto no importaba. Ahora importa, porque el tipo de una variable puede mencionar a las anteriores: en `{α : Type} {n : Nat} (v : Vec α n)`, la tercera declaración no tiene sentido sin las otras dos.

## 16.3 `→` es un Π que no usa su variable

¿Y la flecha corriente? Pregúntale a Lean por un tipo función dependiente en el que el resultado no depende de nada:

```lean
#check (n : Nat) → Bool    -- Nat → Bool : Type

example : ((n : Nat) → Bool) = (Nat → Bool) := rfl
```

Lean borra el nombre, porque nadie lo usa, y responde con la flecha de siempre. No convierte un tipo en otro: son el mismo, y el `rfl` lo confirma.

> **Definición (La flecha como caso particular).** `α → β` es la manera de escribir el tipo función dependiente `(x : α) → β` cuando `β` no menciona a `x`. Lean tiene un único tipo función.

Mira cómo quedan las reglas en ese caso. Si $B$ no contiene a $x$, la sustitución $B[x := e_2]$ no tiene nada que sustituir y es $B$. Entonces ($\Pi$-Intro) y ($\Pi$-Elim) son, letra por letra, (Abs) y (App):

| | Tipo función dependiente | Caso en que $B$ no menciona a $x$ |
|---|---|---|
| Tipo | $(x : A) \to B$ | $A \to B$ |
| Construir | $\lambda x.\, e$, con $e : B$ | $\lambda x.\, e$, con $e : B$ |
| Usar | $e_1\ e_2 : B[x := e_2]$ | $e_1\ e_2 : B$ |
| Calcular | $(\lambda x.\, e_1)\ e_2 \leadsto e_1[x := e_2]$ | el mismo |

Todo lo que el capítulo 3 dijo del tipo función sigue valiendo.

En las firmas con varios argumentos conviven los dos estilos. En `(n : Nat) → α → Vec α n`, el primer argumento lleva nombre porque el resultado lo usa, y el segundo no lo lleva porque nadie lo menciona. El nombre, por cierto, no forma parte del tipo: `(n : Nat) → Vec Char n` y `(m : Nat) → Vec Char m` son el mismo tipo, igual que $\lambda x.\, x$ y $\lambda y.\, y$ eran el mismo término en la sección 3.2.

La sección 4.2 lo había adelantado: «la implicación es el caso particular». Falta ver qué es el caso general cuando el resultado es una proposición.

## 16.4 Predicados y `∀`; ejemplos como términos

### Predicados y relaciones

Una familia de tipos asigna un tipo a cada valor. Si los tipos asignados son proposiciones, la familia tiene un nombre clásico.

> **Definición (Predicado, relación).** Un *predicado* (predicate) sobre un tipo `α` es una función `p : α → Prop`: asigna a cada `a : α` la proposición `p a`, «`a` cumple `p`». Una *relación* (relation) binaria sobre `α` es una función `r : α → α → Prop`: asigna a cada par de valores la proposición `r a b`, «`a` está relacionado con `b`».

```lean
def IsZero (n : Nat) : Prop := n = 0

def Twice (n m : Nat) : Prop := m = n + n

#check (IsZero)    -- IsZero : Nat → Prop
#check (Twice)     -- Twice : Nat → Nat → Prop
#check IsZero 3    -- IsZero 3 : Prop

example : IsZero 0 := rfl
example : Twice 3 6 := rfl
```

`IsZero 3` es una proposición bien formada, aunque sea falsa. `IsZero 0` es otra, y tiene prueba: desplegando la definición es `0 = 0`, y `rfl` la demuestra (sección 15.4). En `Twice 3 6` hay además una cuenta: `3 + 3` es `6`.

> **Advertencia (dos cosas llamadas «predicado»).** La sección 10.4 llamó predicado a una función `α → Bool`, como las que recibe `List.filter`. Es el uso habitual en programación, y no es el de esta definición. Compara:
>
> ```lean
> def isZero (n : Nat) : Bool := n == 0
>
> #eval isZero 3     -- false
> #check IsZero 3    -- IsZero 3 : Prop
> ```
>
> `isZero 3` es un dato, `false`, que se obtiene calculando. `IsZero 3` es un enunciado, que no se evalúa: se demuestra o no se demuestra. Es la diferencia entre `Bool` y `Prop` de la sección 15.7. Desde aquí, «predicado» a secas significa `α → Prop`, y diremos *predicado booleano* para `α → Bool`. Seguiremos la costumbre de la biblioteca: los predicados y las relaciones, como todo lo que construye un tipo, empiezan por mayúscula.

### `∀` es la flecha con nombre

Junta las dos cosas. Si `p` es un predicado sobre `α`, el tipo `(x : α) → p x` es el de las funciones que reciben un `x` y devuelven una prueba de `p x`. Es la fila de $\forall$ en la tabla BHK de la sección 4.2: «un método que, para cada elemento $x$ de $D$, entrega una prueba de $P(x)$». Tú ya has tecleado tipos así, y Lean te ha contestado siempre de la misma manera:

```lean
#check (n : Nat) → n + 0 = n    -- ∀ (n : Nat), n + 0 = n : Prop
#check ∀ n : Nat, n + 0 = n     -- ∀ (n : Nat), n + 0 = n : Prop

example : (∀ n : Nat, n + 0 = n) = ((n : Nat) → n + 0 = n) := rfl
```

> **Nuevo concepto (`∀`).** `∀ x : α, p x` es otra manera de escribir el tipo función dependiente `(x : α) → p x`. Se lee «para todo `x` de tipo `α`, `p x`», y el símbolo se teclea `\forall`. No es una conectiva definida en la biblioteca, como `∧`, ni una construcción aparte del lenguaje: es notación para la flecha con nombre. Una prueba de `∀ x : α, p x` es una función.

Es el `∀` que has leído desde la sección 14.1 en las respuestas de `#print`. Lean elige cómo mostrar un tipo función según el universo en que vive. Cuando el resultado es una proposición, muestra con `∀` las flechas cuyo argumento es un dato o lleva nombre, y deja `→` para la implicación entre proposiciones. Cuando el resultado es un dato, usa `(x : α) →` si el nombre se usa y `α →` si no. Puedes escribir cualquiera de las dos formas en cualquiera de los dos casos, aunque la costumbre es reservar `∀` para las proposiciones.

Como el tipo es una función dependiente, sus dos reglas ya las conoces:

| Regla lógica | En Lean |
|---|---|
| Introducción: para demostrar `∀ x : α, p x`, se toma un `x` arbitrario y se demuestra `p x` | `fun x => …`, con un cuerpo de tipo `p x` |
| Eliminación: de `h : ∀ x : α, p x` y un valor `a : α`, se obtiene `p a` | la aplicación, `h a` |

Borrando los términos, como en la sección 4.1, ($\Pi$-Intro) y ($\Pi$-Elim) se convierten en las reglas del cuantificador universal de la deducción natural:

$$\frac{\Gamma \vdash P(x) \qquad x \text{ no aparece en } \Gamma}{\Gamma \vdash \forall x.\ P(x)}\ (\forall\text{I}) \qquad\qquad \frac{\Gamma \vdash \forall x.\ P(x)}{\Gamma \vdash P(t)}\ (\forall\text{E})$$

La condición de ($\forall\text{I}$), que de $x$ no se haya supuesto nada, en Lean no hay que vigilarla. Es la manera en que funciona un `fun`: su variable es nueva, y lo único que el cuerpo sabe de ella es su tipo. Y *instanciar* un enunciado universal, pasar de «para todo $x$» a un caso concreto $t$, es aplicar una función a un argumento.

### La fila 11, por fin con código

El ejemplo que la sección 4.2 dio sin código:

```lean
theorem add_zero_all : ∀ n : Nat, n + 0 = n :=
  fun n => show n + 0 = n from rfl

#check add_zero_all 3    -- add_zero_all 3 : 3 + 0 = 3
#check add_zero_all 5    -- add_zero_all 5 : 5 + 0 = 5

example : 3 + 0 = 3 := add_zero_all 3
```

La prueba es una función. Recibe un número `n` y tiene que devolver una prueba de `n + 0 = n`; el `show` (sección 14.10) lo deja escrito, y `rfl` lo cumple, por un motivo que la sección 16.5 examina. Las dos líneas siguientes son las frases de la sección 4.2 hechas programa: «si le das el 3, devuelve una prueba de $3 + 0 = 3$; si le das el 5, una de $5 + 0 = 5$». El resultado de aplicar `add_zero_all` cambia de tipo con el argumento, como el de `Vec.replicate`.

Queda una pregunta por hacer:

```lean
#check add_zero_all     -- add_zero_all (n : Nat) : n + 0 = n
#check @add_zero_all    -- add_zero_all : ∀ (n : Nat), n + 0 = n
```

Sin arroba, Lean muestra el teorema como si lo hubiéramos declarado con un parámetro, `theorem add_zero_all (n : Nat) : n + 0 = n`. Podríamos haberlo hecho: es el mismo teorema, porque un parámetro a la izquierda de los dos puntos abrevia un `fun` en el cuerpo y un `∀`, o una flecha, en el tipo (sección 14.2). Las cabeceras del capítulo 14 escondían, todas, un `∀` o una flecha.

> **Advertencia (el cuerpo que no nombra su variable).** Si escribes la prueba más corta, `fun n => rfl`, Lean la acepta con un aviso:
>
> ```lean
> example : ∀ n : Nat, n + 0 = n := fun n => rfl
> ```
>
> ```text
> Pruebas.lean:1:38: warning: Variable name `n` is not explicitly referenced.
> ```
>
> (El aviso sigue con sugerencias que omitimos.) En el texto del cuerpo, `n` no aparece; donde aparece es en su *tipo*, `n + 0 = n`. Es lo propio de una función dependiente: el argumento puede influir en el tipo del resultado sin figurar en el término. Cuando ocurra, escribe `fun _ => rfl`, con el guion bajo de los patrones.

### Alcance y maneras de escribirlo

Un `∀` abarca todo lo que tiene a su derecha, hasta donde lleguen los paréntesis. Estas dos proposiciones son distintas:

```lean
section
variable (α : Type) (p q : α → Prop) (r : α → α → Prop) (a : α)

#check ∀ x, p x → q a      -- ∀ (x : α), p x → q a : Prop
#check (∀ x, p x) → q a    -- (∀ (x : α), p x) → q a : Prop

#check ∀ x, ∀ y, r x y           -- ∀ (x y : α), r x y : Prop
#check ∀ x y, r x y              -- ∀ (x y : α), r x y : Prop
#check ∀ x, ∀ y, r x y → r y x   -- ∀ (x y : α), r x y → r y x : Prop
end
```

La primera dice «para todo `x`, si `x` cumple `p`, entonces `a` cumple `q`». La segunda, «si todos cumplen `p`, entonces `a` cumple `q`».

El tipo de la variable se puede omitir cuando Lean lo deduce del uso (`∀ x, p x`), y varias variables seguidas se escriben juntas: `∀ x y, r x y` abrevia `∀ x, ∀ y, r x y`, o sea, `(x : α) → (y : α) → r x y`, una función currificada de dos argumentos, y Lean muestra las dos escrituras igual. Con paréntesis se agrupan variables de tipos distintos, y un tipo puede mencionar a las anteriores: `∀ (α : Type) (xs : List α), …`. El patrón `∀ x, p x → q x` es la manera de decir «todo `p` es `q`».

### Ejemplos como términos

Con `fun` y la aplicación, más los términos del capítulo 14, se demuestra ya una buena parte de la lógica de predicados. Empecemos por «si todo `p` es `q` y todos son `p`, todos son `q`»:

```lean
theorem all_imp {α : Type} {p q : α → Prop} :
    (∀ x, p x → q x) → (∀ x, p x) → ∀ x, q x :=
  fun hpq hp x => hpq x (hp x)
```

Léelo como programa. Recibe tres argumentos: la función `hpq`, la función `hp` y un valor `x`, y tiene que devolver una prueba de `q x`. `hp x` es una prueba de `p x`: se ha instanciado «todos son `p`» en `x`. `hpq x` es una prueba de `p x → q x`: la otra hipótesis, instanciada en el mismo `x`. Aplicar una a otra es un modus ponens. De los tres argumentos del `fun`, dos son pruebas y uno es un dato, y Lean no hace diferencia.

El cuantificador universal se reparte sobre la conjunción, en los dos sentidos:

```lean
theorem all_and {α : Type} {p q : α → Prop} :
    (∀ x, p x ∧ q x) ↔ (∀ x, p x) ∧ (∀ x, q x) :=
  Iff.intro
    (fun h => ⟨fun x => (h x).1, fun x => (h x).2⟩)
    (fun ⟨hp, hq⟩ x => ⟨hp x, hq x⟩)
```

En la ida, `h x` es una prueba de `p x ∧ q x`, y se proyecta. En la vuelta, el patrón `⟨hp, hq⟩` (sección 14.10) separa las dos funciones, y para cada `x` se forma el par. Como programa, es convertir una función que devuelve pares en un par de funciones, y viceversa.

Con la disyunción solo vale un sentido:

```lean
theorem all_or {α : Type} {p q : α → Prop} :
    (∀ x, p x) ∨ (∀ x, q x) → ∀ x, p x ∨ q x :=
  fun h x =>
    match h with
    | Or.inl hp => Or.inl (hp x)
    | Or.inr hq => Or.inr (hq x)
```

El recíproco no vale: de que cada número sea cero o no lo sea no se sigue que todos sean cero ni que ninguno lo sea. Si intentas escribir el término verás dónde se atasca: hay que elegir `Or.inl` u `Or.inr` *antes* de recibir ningún `x`.

Dos cuantificadores seguidos se pueden intercambiar, y la prueba tiene el mismo cuerpo que `flip_args`, del ejercicio 14.2:

```lean
example (α : Type) (r : α → α → Prop) : (∀ x y, r x y) → ∀ y x, r x y :=
  fun h y x => h x y
```

Con la negación hay una sorpresa. «Si ninguno cumple `p`, no todos cumplen `p`» suena evidente, y sin embargo Lean pide algo más:

```lean
example (α : Type) (p : α → Prop) (a : α) : (∀ x, ¬p x) → ¬(∀ x, p x) :=
  fun hn h => hn a (h a)
```

`hn a` es una prueba de `¬p a`, o sea, una función de `p a` en `False`; `h a` es una prueba de `p a`. Para enfrentarlas hace falta un `a`, y por eso está en la cabecera. Sin él, el enunciado es falso: si `α` no tiene habitantes, «todos cumplen `p`» y «ninguno cumple `p`» son verdad los dos, porque una función cuyo dominio está vacío no tiene que entregar nada. Es la *verdad por vacuidad* (vacuous truth): la función sin casos de la sección 8.7. El ejercicio 16.7 la demuestra con `nomatch`.

### Un ejemplo completo: relaciones

Una relación simétrica y transitiva es reflexiva sobre todo elemento que esté relacionado con algo.

```lean
theorem refl_of_symm_trans {α : Type} {r : α → α → Prop}
    (symm : ∀ x y, r x y → r y x)
    (trans : ∀ x y z, r x y → r y z → r x z) :
    ∀ x y, r x y → r x x :=
  fun x y h =>
    have hyx : r y x := symm x y h
    trans x y x h hyx
```

Las dos propiedades de la relación son hipótesis, y cada una es una función de varios argumentos: primero los elementos, después las pruebas. La demostración toma `x`, `y` y una prueba `h` de `r x y`. La simetría, instanciada en `x` e `y` y aplicada a `h`, da `r y x`. La transitividad, instanciada en `x`, `y` y `x`, y aplicada a las dos pruebas, da `r x x`. Elegir en qué valores se instancia cada hipótesis es casi todo el trabajo de una prueba con cuantificadores. Tener que escribirlos a mano es incómodo, y la sección 16.6 lo remedia.

### En el núcleo

```lean
#check @forall_imp
-- @forall_imp : ∀ {α : Sort u_1} {p q : α → Prop}, (∀ (a : α), p a → q a) → (∀ (a : α), p a) → ∀ (a : α), q a

#check @forall_and
-- @forall_and : ∀ {α : Sort u_1} {p q : α → Prop}, (∀ (x : α), p x ∧ q x) ↔ (∀ (x : α), p x) ∧ ∀ (x : α), q x
```

Son `all_imp` y `all_and`, con `Sort u_1` donde nosotros pusimos `Type`. Las respuestas empiezan por `∀ {α : Sort u_1} {p q : α → Prop},`: cuantifican sobre tipos y sobre predicados con el mismo símbolo.

## 16.5 Igualdades que se cumplen calculando: `rfl` con variables

### Lo que `rfl` puede con una variable

Los enunciados de este capítulo necesitan proposiciones atómicas, y la única que sabemos demostrar es la igualdad, en la versión mínima de la sección 15.4: `rfl` demuestra `a = b` cuando Lean comprueba, calculando, que los dos lados son la misma expresión. La igualdad se estudia en el capítulo 18. Aquí solo falta ver qué pasa cuando en los lados hay variables: el cálculo llega hasta donde las definiciones lo permiten sin conocer su valor. A veces basta:

```lean
example : ∀ n : Nat, n + 0 = n := fun _ => rfl

example : ∀ b : Bool, (true && b) = b := fun _ => rfl

example : ∀ (α : Type) (xs : List α), [] ++ xs = xs := fun _ _ => rfl

example : ∀ (α : Type) (x : α), (Vec.replicate 3 x).toList = [x, x, x] :=
  fun _ _ => rfl
```

En el último, Lean ejecuta `Vec.replicate` tres pasos y `Vec.toList` otros tantos con un `x` del que no sabe nada, y obtiene `[x, x, x]`. Calcular con variables es lo que hacía `#reduce` en la sección 14.9.

Y a veces no basta:

```lean
example : ∀ n : Nat, 0 + n = n := fun n => rfl
```

```text
Pruebas.lean:1:43: error: Type mismatch
  rfl
has type
  ?m.10 = ?m.10
but is expected to have type
  0 + n = n
```

Es el mensaje de la sección 15.4: `rfl` demuestra igualdades de la forma «algo igual a sí mismo», y Lean no consigue ver `0 + n = n` de esa forma. La razón está en cómo se define la suma de los naturales. Es una función recursiva sobre su *segundo* argumento, con dos ecuaciones: `n + 0` es `n`, y `n + (m + 1)` es `(n + m) + 1`. En `n + 0`, el segundo argumento es un `0` a la vista, y la primera ecuación se aplica sin saber nada de `n`. En `0 + n`, el segundo argumento es la variable. Lean no sabe si es cero o el siguiente de alguien, ninguna ecuación se aplica, y el cálculo se queda donde estaba.

Para cada número concreto, en cambio, no hay ningún problema:

```lean
example : 0 + 3 = 3 := rfl
```

Aquí hay un `3` que desmontar, y la cuenta sale. De modo que cada caso particular de `0 + n = n` es un `rfl`, y el enunciado universal no lo es. No hay contradicción. Una prueba de `∀ n : Nat, 0 + n = n` es *una* función, un término finito que debe servir para todos los números. `fun n => rfl` pretende que el mismo cálculo valga para cualquier `n` sin mirarlo, y el cálculo depende de cuánto valga `n`. Hará falta una función que mire a su argumento: una definición recursiva, que es lo que las matemáticas llaman demostración por inducción (sección 9.6). El enunciado es verdadero, y lo demostraremos en el [capítulo 18](18-igualdad.md), y otra vez en el [capítulo 22](22-induccion.md) con todos los medios. Hasta entonces solo aparecerán igualdades que `rfl` cierre.

Las mismas dos situaciones se dan con cualquier función definida por casos. `&&` examina su primer argumento, y por eso `true && b` se calcula y `b && true` no; `++` recorre su primera lista, y `[] ++ xs` se calcula y `xs ++ []` no. El ejercicio 16.6 te pide predecir diez casos.

### Tipos finitos: una prueba que es una tabla

Cuando la variable es de un tipo con unos pocos valores, hay una salida que no requiere recursión: mirar cuál de ellos es.

```lean
example : ∀ b : Bool, (b && true) = b :=
  fun b =>
    match b with
    | true => rfl
    | false => rfl
```

En cada alternativa, `b` es un valor concreto y `rfl` hace la cuenta: es el `match` de la sección 15.7, con el `∀` ya escrito. Lo mismo, con un tipo propio:

```lean
inductive Light where
  | red | amber | green

def Light.next : Light → Light
  | .red => .green
  | .green => .amber
  | .amber => .red

theorem next_three : ∀ l : Light, l.next.next.next = l
  | .red => rfl
  | .amber => rfl
  | .green => rfl
```

`next_three` está definido por ecuaciones (sección 9.1), como cualquier función sobre `Light`: su tipo es un `∀`, luego es una función, y se puede definir por casos. En la primera alternativa hay que dar una prueba de `Light.red.next.next.next = Light.red`; en la segunda, de la igualdad correspondiente a `amber`. Es un `match` cuyas ramas tienen tipos distintos, cada uno según su patrón. Las tres pruebas se escriben igual, `rfl`, pero son tres cálculos diferentes. Una demostración por casos sobre un tipo finito es una tabla con una fila por valor.

### El cálculo dentro de los tipos

Lo que acabamos de ver con las proposiciones les pasa a todos los tipos dependientes, porque lo que calcula no es `rfl`, sino el verificador de tipos. La regla que lo permite es la última que nos faltaba:

$$\frac{\Gamma \vdash e : A \qquad A \equiv B}{\Gamma \vdash e : B}\ (\text{Conv})$$

$A \equiv B$ significa que los tipos $A$ y $B$ son iguales por definición. La regla, llamada de *conversión*, dice que entonces todo lo que tiene tipo $A$ tiene tipo $B$. En el capítulo 3 no hacía falta, porque los tipos no contenían nada que calcular. Aquí se usa sin parar, y la has visto actuar tres veces: cuando Lean aceptó una tupla como `Tuple Nat 3`, cuando aceptó un `Vec Nat (0 + 1 + 1)` como `Vec Nat 2`, y cada vez que `rfl`, cuyo tipo es `?a = ?a`, se ha aceptado como prueba de `n + 0 = n`.

Tiene el mismo límite que `rfl`:

```lean
example (α : Type) (n : Nat) (v : Vec α n) : Vec α (n + 0) := v
```

Lean lo acepta: `n + 0` da `n`. El caso simétrico, no:

```lean
example (α : Type) (n : Nat) (v : Vec α n) : Vec α (0 + n) := v
```

```text
Pruebas.lean:5:62: error: Type mismatch
  v
has type
  Vec α n
but is expected to have type
  Vec α (0 + n)
```

Un vector de longitud `n` no es, para Lean, un vector de longitud `0 + n`, aunque los dos números sean siempre iguales. Son iguales, pero no *por definición*, y la regla (Conv) solo sabe de lo segundo. Es el precio de dejar que los tipos mencionen valores: comprobar tipos obliga a comparar expresiones, y esa comparación tiene que ser un cálculo, no una búsqueda de demostraciones. Cómo pasar de un tipo a otro cuando la igualdad necesita prueba es asunto del capítulo 18. El ejercicio 16.8 te hace tropezar con este límite al concatenar dos vectores, y esquivarlo eligiendo bien la firma.

Es lo que anunció el final de la sección 14.9: el cálculo trabaja a diario en la comprobación de tipos, con los datos que aparecen dentro de los enunciados.

## 16.6 Implícitos, ahora entendidos del todo

### Las llaves son una marca sobre el mismo tipo

La sección 10.1 definió el argumento implícito como uno que «sigue siendo un argumento de la función; lo único que cambia es quién lo rellena». Ahora se puede decir con precisión. `{x : α} → β x` es el tipo función dependiente `(x : α) → β x` con una marca que indica al elaborador que debe deducir ese argumento en lugar de esperarlo. Con `∀` se escribe igual, `∀ {x : α}, p x`. Para el kernel, que no sabe nada de argumentos implícitos (sección 15.8), la marca no existe:

```lean
example : ({n : Nat} → Vec Nat n) = ((n : Nat) → Vec Nat n) := rfl
```

Lean solo puede deducir un argumento implícito si otra parte de la firma lo menciona. Un implícito que nada menciona se acepta, pero no hay manera de usar la función sin escribirlo con `@` o `(n := …)`. Por eso, en la práctica, los implícitos son de los que llevan nombre.

### Deducir un valor

En el capítulo 10 los argumentos implícitos eran tipos, y Lean los deducía mirando el tipo de los demás argumentos. Con los tipos dependientes hay también *valores* implícitos, y se deducen del mismo modo, porque ahora los tipos contienen valores:

```lean
#check @Vec.cons
-- @Vec.cons : {α : Type} → {n : Nat} → α → Vec α n → Vec α (n + 1)

example : Vec Char 1 := Vec.cons 'a' Vec.nil
example : Vec Char 1 := @Vec.cons Char 0 'a' Vec.nil
```

En `Vec.cons 'a' Vec.nil`, Lean tiene que encontrar `α` y `n`. Del `'a'` saca que `α` es `Char`. Para `n` compara el tipo que espera del último argumento, `Vec Char n`, con el que tiene `Vec.nil`, que es `Vec Char 0`, y concluye que `n` es `0`. La segunda línea es lo que Lean construye, con todo a la vista gracias a la arroba. Los `?m.5` y `?m.11` de los mensajes de error de este capítulo eran esos huecos, sin resolver.

El resultado esperado también sirve de pista. Esta variante de `replicate` tiene la longitud implícita:

```lean
def Vec.fill {α : Type} {n : Nat} (x : α) : Vec α n :=
  Vec.replicate n x

#eval (Vec.fill 'a' : Vec Char 3).toList    -- ['a', 'a', 'a']
```

Nadie le ha dicho a `Vec.fill` que haga tres copias. Lean lo ha deducido de que se pide un `Vec Char 3`. Un número que el programa usa al ejecutarse se ha obtenido de un tipo.

> **Advertencia (cuando no hay de dónde deducir).** Sin la adscripción, la longitud queda indeterminada:
>
> ```lean
> #eval (Vec.fill 'a').toList
> ```
>
> ```text
> Pruebas.lean:16:6: error: don't know how to synthesize implicit argument `n`
>   @Vec.toList Char ?m.5 (Vec.fill 'a')
> context:
> ⊢ Nat
> ```
>
> Es el error de la sección 10.2, ahora con un número: Lean dice que no sabe fabricar el argumento `n`, enseña la expresión con el hueco `?m.5` y, tras el símbolo `⊢`, el tipo de lo que falta, un `Nat`. (Da un segundo mensaje, casi igual, sobre `Vec.fill`.) Se arregla diciendo la longitud: con una adscripción, o con `Vec.fill (n := 3) 'a'`.

### `∀ {A B : Prop}`, leído y escrito

Vuelve a la respuesta de `#print` que abrió el capítulo 14:

```lean
namespace CH

theorem swap {A B : Prop} : A ∧ B → B ∧ A :=
  fun p => ⟨p.2, p.1⟩

theorem swap_all : ∀ {A B : Prop}, A ∧ B → B ∧ A :=
  fun p => ⟨p.2, p.1⟩

end CH

#check @CH.swap        -- @CH.swap : ∀ {A B : Prop}, A ∧ B → B ∧ A
#check @CH.swap_all    -- @CH.swap_all : ∀ {A B : Prop}, A ∧ B → B ∧ A
```

`∀ {A B : Prop}, A ∧ B → B ∧ A` ya no tiene nada sin explicar. Es un tipo función dependiente con dos argumentos, `A` y `B`, que son proposiciones; el resultado los menciona, y por eso llevan nombre; el tipo entero es una proposición, y por eso Lean lo muestra con `∀`; y las llaves indican que al usar el teorema no se escriben. `swap_all` es el mismo teorema con el enunciado escrito así desde el principio. En su prueba no hace falta un `fun {A B} p => …`: cuando el tipo esperado empieza por argumentos implícitos, Lean los introduce solo.

Las hipótesis también pueden llevar llaves, y entonces se usan sin dar el valor:

```lean
example (α : Type) (p q : α → Prop) (h : ∀ x, p x → q x) (a : α) (ha : p a) : q a :=
  h a ha

example (α : Type) (p q : α → Prop) (h : ∀ {x}, p x → q x) (a : α) (ha : p a) : q a :=
  h ha
```

En el segundo, Lean deduce que `x` es `a` del tipo de `ha`. Es lo que hace la biblioteca siempre que puede. Sobre la relación `≤` de los naturales, de la que por ahora solo necesitamos saber que `n ≤ m` es una proposición:

```lean
#check Nat.le_refl       -- Nat.le_refl (n : Nat) : n ≤ n
#check Nat.le_succ       -- Nat.le_succ (n : Nat) : n ≤ n.succ
#check @Nat.le_trans     -- @Nat.le_trans : ∀ {n m k : Nat}, n ≤ m → m ≤ k → n ≤ k

example (n : Nat) : n ≤ n + 2 :=
  Nat.le_trans (Nat.le_succ n) (Nat.le_succ (n + 1))
```

`Nat.le_refl` y `Nat.le_succ` tienen el número explícito, porque no hay hipótesis de la que deducirlo. `Nat.le_trans` tiene los tres implícitos: quedan determinados por las dos pruebas que recibe. Compara su uso con el de `trans x y x h hyx` en la sección 16.4, donde escribimos a mano tres valores que estaban ya en los tipos de `h` y `hyx`. Aquí Lean deduce `n`, `n + 1` y `n + 2`: el término completo es `@Nat.le_trans n (n + 1) (n + 2) (Nat.le_succ n) (Nat.le_succ (n + 1))`. Las pruebas hablan de `n.succ` y de `(n + 1).succ`, que son `n + 1` y `n + 2` por definición (regla (Conv)). Los teoremas de la biblioteca son funciones, y se usan aplicándolos.

La sección 14.1 anunció la costumbre de forma aproximada. Precisada para los argumentos que son datos, es esta: un argumento es implícito cuando lo determinan los argumentos explícitos que vienen después, y explícito en otro caso, aunque la conclusión lo determine (como en `Nat.le_refl`). Los tipos y las proposiciones suelen ir entre llaves aunque solo los fije el resultado (`α` en `Vec.nil`, `b` en `Or.inl`), y `rfl` hace lo mismo con su dato. `Vec.fill` se salta la costumbre a propósito, para enseñar la deducción a partir del tipo esperado. Las propiedades de una relación, tal como las guarda la biblioteca, siguen ese criterio:

```lean
#print Equivalence
-- structure Equivalence.{u} {α : Sort u} (r : α → α → Prop) : Prop
-- number of parameters: 2
-- fields:
--   Equivalence.refl : ∀ (x : α), r x x
--   Equivalence.symm : ∀ {x y : α}, r x y → r y x
--   Equivalence.trans : ∀ {x y z : α}, r x y → r y z → r x z
-- constructor:
--   Equivalence.mk.{u} {α : Sort u} {r : α → α → Prop} (refl : ∀ (x : α), r x x) (symm : ∀ {x y : α}, r x y → r y x)
--     (trans : ∀ {x y z : α}, r x y → r y z → r x z) : Equivalence r
```

`Equivalence r` es la proposición «`r` es una relación de equivalencia»: una estructura en `Prop`, como `And`, cuyos tres campos son enunciados universales. En `refl` la variable es explícita; en `symm` y `trans`, implícitas.

Los corchetes del capítulo 11 son la tercera marca posible sobre la misma flecha: `[inst : C α] → …` es un argumento que Lean rellena buscando en la tabla de instancias en lugar de deducirlo de los demás.

> **Para profundizar (implícitos estrictos, `⦃x⦄`).** En la biblioteca verás a veces una cuarta marca:
>
> ```lean
> #print List.Subset
> -- protected def List.Subset.{u} : {α : Type u} → List α → List α → Prop :=
> -- fun {α} l₁ l₂ => ∀ ⦃a : α⦄, a ∈ l₁ → a ∈ l₂
> ```
>
> (`protected` solo afecta a cómo se abrevia el nombre al abrir el espacio de nombres; no importa aquí.)
>
> `List.Subset l₁ l₂` es una relación entre listas: «todo `a` que está en `l₁` (eso significa `a ∈ l₁`) está en `l₂`». Los corchetes dobles marcan un *implícito estricto* (strict implicit). Un implícito corriente se rellena en cuanto se menciona la función; uno estricto espera a que llegue el primer argumento explícito:
>
> ```lean
> section
> variable (α : Type) (p q : α → Prop)
> variable (h1 : ∀ {x : α}, p x → q x) (h2 : ∀ ⦃x : α⦄, p x → q x)
>
> #check h1    -- h1 : p ?m.1 → q ?m.1
> #check h2    -- h2 : ∀ ⦃x : α⦄, p x → q x
>
> example : ∀ x, p x → q x := h2
> end
> ```
>
> `h1`, nada más nombrarla, ya está instanciada en un hueco `?m.1`, y ha dejado de ser un enunciado universal: con ella, el último `example` no compila. `h2` sigue entera mientras no se le dé una prueba de `p x`. Aplicadas a un argumento, las dos se comportan igual. No las escribiremos en este libro.

## 16.7 Los genéricos de la Parte I, revisitados

### Un solo constructor de tipos

La Parte I leía `def swap[A, B](p: tuple[A, B]) -> tuple[B, A]` como «para cualesquiera `A` y `B`», y la sección 4.2 advertía de que esa cuantificación recorría tipos, es decir, proposiciones, y de que la otra, la que recorre valores, no se podía escribir. En Lean las dos son la misma construcción con dominios distintos. Todo tipo función es un `(x : α) → β x`, y lo que varía es qué son `α` y `β x`:

| El argumento `x` es… | El resultado es… | Ejemplo | Lectura | ¿En Python y TypeScript? |
|---|---|---|---|---|
| un dato, y no se menciona | un dato | `Nat → Bool` | función corriente | sí |
| una prueba, y no se menciona | una prueba | `A ∧ B → B ∧ A` | implicación | sí, como lectura |
| un tipo | un dato | `(α : Type) → α → α` | función genérica | sí: `def f[A]` |
| una proposición | una prueba | `∀ A : Prop, A → A` | «para toda proposición» | sí, como lectura de `def f[A]` |
| un dato | un dato | `(n : Nat) → α → Vec α n` | función dependiente | no |
| un dato | una prueba | `∀ n : Nat, n + 0 = n` | «para todo valor» | no |

Las cuatro primeras filas son lo que cabía en la Parte I. Los genéricos son la tercera y la cuarta: un Π cuyo dominio es un universo, `Type` o `Prop`. Las dos últimas piden que un tipo mencione un valor, y son las que faltaban. La advertencia de la sección 4.2 decía: «con genéricos se puede enunciar "para toda proposición $A$, $A \to A$"; no se puede enunciar "para todo número $n$, $n + 0 = n$"». En Lean:

```lean
theorem imp_self_all : ∀ A : Prop, A → A :=
  fun _ a => a

#check imp_self_all (2 + 2 = 4)    -- imp_self_all (2 + 2 = 4) : 2 + 2 = 4 → 2 + 2 = 4
#check add_zero_all 7              -- add_zero_all 7 : 7 + 0 = 7
```

Los dos enunciados se escriben con el mismo `∀`, los dos se demuestran con un `fun`, y los dos se instancian aplicando: uno a una proposición, el otro a un número. En Python y TypeScript los parámetros de tipo viven en un nivel aparte, que solo existe para el verificador. En Lean, `A` es un argumento como `n`. (TypeScript imita algunos casos de la penúltima fila con tipos literales, pero no para un `n` calculado al ejecutar.)

### Los esquemas se vuelven teoremas

Poder cuantificar sobre proposiciones dentro de un enunciado cierra un asunto que el capítulo 14 dejó a medias. El teorema `em_from_dne` de la sección 14.8 necesitaba una advertencia: el oráculo que recibía era la doble negación *para la proposición `A ∨ ¬A`*, no para `A`. Lo que se quería decir, «si la doble negación vale para toda proposición, el tercero excluido también», no se podía enunciar, porque el «para toda» iba por fuera. Ahora va dentro:

```lean
theorem em_of_dne : (∀ A : Prop, ¬¬A → A) → ∀ A : Prop, A ∨ ¬A :=
  fun dne A => dne (A ∨ ¬A) (fun k => k (Or.inr (fun a => k (Or.inl a))))
```

La hipótesis `dne` es una función que, dada una proposición, entrega su eliminación de la doble negación. La prueba recibe una `A` y aplica `dne` a *otra* proposición, `A ∨ ¬A`: es instanciar el oráculo donde conviene. Lo que queda es el término de `not_not_excluded_middle`. Que una hipótesis pueda cuantificar sobre todas las proposiciones y seguir siendo una proposición es la impredicatividad de la sección 15.5.

El teorema no afirma el tercero excluido: dice que se sigue de la doble negación. El ejercicio 16.9 completa el cuadro con el recíproco y con la ley de Peirce, y reescribe con `∀` las conectivas del ejercicio 15.6.

### Lo que queda de la tabla

La fila 11 de la tabla de la sección 4.2 está completa:

| En la lógica | En los programas | En Lean | Introducción | Eliminación |
|---|---|---|---|---|
| $\forall x \in D.\ P(x)$ | tipo función dependiente, $\Pi$ | `∀ x : α, p x`, que es `(x : α) → p x` | `fun x => …` | la aplicación, `h a` |

Su ejemplo es `add_zero_all`. Falta la fila 12, el cuantificador existencial: un par en el que el tipo de la segunda componente depende del valor de la primera. Es el [capítulo 17](17-pares-dependientes.md).

## Ejercicios

Las plantillas están en `codigo/Cap16_Ejercicios.lean`, y las soluciones, en [F-soluciones-16.md](F-soluciones-16.md) y en `codigo/Cap16_Soluciones.lean`. Las plantillas repiten las definiciones del capítulo que hacen falta. Sustituye cada `sorry` por un término, sin los teoremas `forall_…` de la biblioteca y con `rfl` como única prueba de una igualdad.

**Ejercicio 16.1 (★).** Lectura de tipos. Predice la respuesta de Lean a cada línea. ¿Cuáles son tipos de datos y cuáles proposiciones? ¿Dónde desaparece el nombre de la variable?

```lean
#check (n : Nat) → Vec Bool n
#check (n : Nat) → Vec Bool 3
#check ∀ n : Nat, Vec Bool n
#check (b : Bool) → b = b
#check Nat → Prop
#check ∀ p : Nat → Prop, p 0 → p 0
#check (α : Type) → (n : Nat) → Vec α n → List α
#check ∀ (α : Type) (x : α), [x].length = 1
```

**Ejercicio 16.2 (★).** Programar con longitudes. Define las tres funciones. Después, descomenta la última línea de la plantilla y explica el error.

```lean
def Vec.tail {α : Type} {n : Nat} : Vec α (n + 1) → Vec α n :=
  sorry

def Vec.snoc {α : Type} {n : Nat} : Vec α n → α → Vec α (n + 1) :=
  sorry

def Vec.zipWith {α β γ : Type} {n : Nat} (f : α → β → γ) : Vec α n → Vec β n → Vec γ n :=
  sorry
```

```lean
#eval ((Vec.replicate 3 1).zip (Vec.replicate 2 'a')).toList
```

`snoc` añade un elemento al final, y `zipWith f` combina con `f` los elementos que ocupan la misma posición. Tendrás que cambiar `:= sorry` por alternativas con patrones, como en `Vec.map`.

**Ejercicio 16.3 (★).** Primeros `∀`. En cada uno, piensa antes qué argumentos recibe la función que vas a escribir.

```lean
theorem all_elim {α : Type} {r : α → α → Prop} (h : ∀ x y, r x y) (a : α) : r a a :=
  sorry

theorem all_self {α : Type} {p : α → Prop} : ∀ x, p x → p x :=
  sorry

theorem all_mp {α : Type} {p q : α → Prop} (h : ∀ x, p x → q x) (a : α) (ha : p a) : q a :=
  sorry

theorem twice_all : ∀ n : Nat, Twice n (n + n) :=
  sorry
```

**Ejercicio 16.4 (★★).** Cuantificadores y conectivas. El último lleva un elemento `a` en la cabecera: ¿sería cierto el enunciado sin él?

```lean
theorem all_trans {α : Type} {p q s : α → Prop} :
    (∀ x, p x → q x) → (∀ x, q x → s x) → ∀ x, p x → s x :=
  sorry

theorem all_imp_const {α : Type} {A : Prop} {p : α → Prop} :
    (∀ x, A → p x) ↔ (A → ∀ x, p x) :=
  sorry

theorem all_iff {α : Type} {p q : α → Prop} :
    (∀ x, p x ↔ q x) → ((∀ x, p x) ↔ (∀ x, q x)) :=
  sorry

theorem all_contrapositive {α : Type} {p q : α → Prop} :
    (∀ x, p x → ¬q x) → ∀ x, q x → ¬p x :=
  sorry

theorem not_all_absurd {α : Type} {p : α → Prop} (a : α) : ¬(∀ x, p x ∧ ¬p x) :=
  sorry
```

**Ejercicio 16.5 (★★).** Relaciones. Demuestra que una relación irreflexiva y transitiva nunca va en los dos sentidos, y que una relación reflexiva y *euclídea* (la propiedad `euclid` de la plantilla) es simétrica.

```lean
theorem asymm_of_irrefl_trans {α : Type} {r : α → α → Prop}
    (irrefl : ∀ x, ¬r x x)
    (trans : ∀ x y z, r x y → r y z → r x z) :
    ∀ x y, r x y → ¬r y x :=
  sorry

theorem symm_of_refl_euclid {α : Type} {r : α → α → Prop}
    (refl : ∀ x, r x x)
    (euclid : ∀ x y z, r x y → r x z → r y z) :
    ∀ x y, r x y → r y x :=
  sorry
```

**Ejercicio 16.6 (★★).** ¿Hasta dónde llega el cálculo? De estos diez enunciados, `fun _ => rfl` (con tantos guiones bajos como variables) demuestra cinco. Otros dos se demuestran por casos, con ramas `rfl`; los tres restantes necesitan recursión y no puedes demostrarlos todavía. Clasifícalos *antes* de probar. En la plantilla, esos tres deben quedar comentados al terminar.

```lean
example : ∀ n : Nat, n + 1 = Nat.succ n := sorry

example : ∀ n : Nat, 1 + n = Nat.succ n := sorry

example : ∀ n : Nat, n * 0 = 0 := sorry

example : ∀ n : Nat, 0 * n = 0 := sorry

example : ∀ b : Bool, (false || b) = b := sorry

example : ∀ b : Bool, (b || false) = b := sorry

example : ∀ b : Bool, (!(!b)) = b := sorry

example : ∀ (α : Type) (xs : List α), xs ++ [] = xs := sorry

example : ∀ (α : Type) (x y : α), [x, y].length = 2 := sorry

example : ∀ (α : Type) (n : Nat) (x : α) (v : Vec α n), (Vec.cons x v).head = x := sorry
```

**Ejercicio 16.7 (★★).** Tablas y vacuidad.

1. Define `Light.prev`, la inversa de `Light.next`, y demuestra los dos teoremas.
2. `Impossible` es el tipo sin constructores de la sección 8.7. Demuestra que todos sus habitantes cumplen cualquier predicado, incluido el que nunca se cumple.
3. Explica por qué el teorema `impossible_false` no contradice la consistencia de Lean.

```lean
def Light.prev : Light → Light :=
  sorry

theorem prev_next : ∀ l : Light, l.next.prev = l :=
  sorry

theorem next_prev : ∀ l : Light, l.prev.next = l :=
  sorry
```

```lean
inductive Impossible where

theorem all_impossible (p : Impossible → Prop) : ∀ x, p x :=
  sorry

theorem impossible_false : ∀ _ : Impossible, False :=
  sorry
```

**Ejercicio 16.8 (★★★).** Concatenar vectores.

1. Define `Vec.append` con la firma de la plantilla, por recursión sobre el primer vector. La longitud del resultado es `m + n`, y no `n + m`.
2. Cambia el tipo del resultado por `Vec α (n + m)`. Lean da dos errores, uno por alternativa. Explica cada uno con lo que la sección 16.5 dice de la suma.
3. ¿Qué habría que demostrar para que la segunda firma fuera aceptable? Enúncialo con `∀`.

```lean
def Vec.append {α : Type} {n m : Nat} : Vec α n → Vec α m → Vec α (m + n) :=
  sorry
```

**Ejercicio 16.9 (★★★).** Cuantificar sobre proposiciones y sobre predicados.

1. Demuestra el recíproco de `em_of_dne` y la conversión de la ley de Peirce en la doble negación, las dos con el principio cuantificado dentro del enunciado.
2. `FalseEnc` es la definición del ejercicio 15.6, escrita con `∀`. Demuestra con `rfl` que es literalmente el tipo `(C : Prop) → C` de entonces (`false_enc_def`). `TrueEnc` codifica del mismo modo lo verdadero: demuestra `true_enc_iff`.
3. Leibniz propuso definir la igualdad así: dos cosas son iguales si toda propiedad que tiene una la tiene la otra. `LeibnizEq a b` lo dice con un `∀` sobre predicados. Demuestra que es reflexiva, transitiva y simétrica. Lo último tiene truco, porque la definición solo habla de pasar propiedades de `a` a `b`. Pista: instancia la hipótesis en el predicado `fun x => p x → p a`.

```lean
theorem dne_of_em : (∀ A : Prop, A ∨ ¬A) → ∀ A : Prop, ¬¬A → A :=
  sorry

theorem dne_of_peirce : (∀ A B : Prop, ((A → B) → A) → A) → ∀ A : Prop, ¬¬A → A :=
  sorry

def FalseEnc : Prop := ∀ C : Prop, C

theorem false_enc_def : FalseEnc = ((C : Prop) → C) :=
  sorry

def TrueEnc : Prop := ∀ C : Prop, C → C

theorem true_enc_iff : TrueEnc ↔ True :=
  sorry

def LeibnizEq {α : Type} (a b : α) : Prop := ∀ p : α → Prop, p a → p b

theorem LeibnizEq.refl {α : Type} (a : α) : LeibnizEq a a :=
  sorry

theorem LeibnizEq.trans {α : Type} {a b c : α}
    (h1 : LeibnizEq a b) (h2 : LeibnizEq b c) : LeibnizEq a c :=
  sorry

theorem LeibnizEq.symm {α : Type} {a b : α} (h : LeibnizEq a b) : LeibnizEq b a :=
  sorry
```

## Resumen

- Una familia de tipos indexada por `α` es una función `α → Type`: un tipo por cada valor. Se define por recursión (`Tuple α n`) o con `inductive … : Nat → Type` (`Vec α n`), donde cada constructor declara el índice de lo que construye.
- Con `Vec`, las longitudes están en los tipos: `Vec.head` no necesita `Option`, `Vec.zip` no admite longitudes distintas y la firma de `Vec.map` afirma que la longitud se conserva.
- El tipo función dependiente `(x : α) → β x` es el de las funciones cuyo resultado tiene un tipo que depende del valor del argumento. Se construye con `fun` y se usa aplicando; el tipo de `f a` es `β a`, por sustitución.
- `α → β` es ese mismo tipo cuando el resultado no menciona al argumento.
- Un predicado es una función `α → Prop`, y una relación, `α → α → Prop`. Los predicados booleanos `α → Bool` del capítulo 10 se calculan; estos se demuestran.
- `∀ x : α, p x` es notación para `(x : α) → p x`. Demostrar un `∀` es escribir un `fun`, e instanciarlo es aplicar la función.
- `rfl` demuestra una igualdad con variables cuando el cálculo llega al final sin conocer sus valores: `n + 0 = n` sí, `0 + n = n` no, porque la suma mira su segundo argumento. Sobre un tipo finito se demuestra por casos. La regla de conversión hace ese cálculo dentro de cualquier tipo.
- Las llaves marcan un argumento para que lo deduzca el elaborador, y ahora puede ser un valor: `{n : Nat}`. `∀ {A B : Prop}, …` es un tipo función dependiente con dos argumentos implícitos.
- Los genéricos de Python y TypeScript son el tipo función dependiente con un universo como dominio. Lean permite además que el dominio sea un tipo de datos: de ahí salen las funciones dependientes y el `∀` sobre valores.

## Conceptos introducidos

- Familia de tipos, índice, tipo dependiente; `Tuple α n`, familia definida por recursión (sección 16.1)
- Familia inductiva; `inductive … : Nat → Type`; constructores con tipo de resultado; parámetros e índices, en versión suficiente; `Vec α n`, `Vec.head`, `Vec.toList`, `Vec.map`, `Vec.zip` (sección 16.1)
- Tipo función dependiente `(x : α) → β x`, tipo Π; reglas ($\Pi$-Form), ($\Pi$-Intro), ($\Pi$-Elim); el orden en los contextos; `Vec.replicate` (sección 16.2)
- `α → β` como caso particular del tipo función dependiente (sección 16.3)
- Predicado `α → Prop` y relación `α → α → Prop`; predicado booleano; `IsZero`, `Twice` (sección 16.4)
- `∀ x : α, p x`: notación, alcance, variantes; ($\forall\text{I}$) y ($\forall\text{E}$) como `fun` y aplicación; instanciar; verdad por vacuidad (sección 16.4)
- `add_zero_all`, `all_imp`, `all_and`, `all_or`, `refl_of_symm_trans`; `forall_imp`, `forall_and` (sección 16.4)
- `rfl` con variables; `n + 0 = n` frente a `0 + n = n`; prueba por casos sobre un tipo finito; `Light`, `next_three`; regla de conversión (Conv) (sección 16.5)
- Argumentos implícitos como marca del tipo función dependiente; valores implícitos; `∀ {x}`; `Vec.fill`; `Nat.le_refl`, `Nat.le_succ`, `Nat.le_trans`, `Equivalence`; implícitos estrictos `⦃x⦄`, solo en «Para profundizar» (sección 16.6)
- Los genéricos como tipo función dependiente sobre un universo; `imp_self_all`, `em_of_dne`; la fila 11 de la tabla de 4.2, completa (sección 16.7)
