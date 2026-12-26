# Capítulo 18. La igualdad

## Objetivos de aprendizaje

Al terminar este capítulo sabrás:

- leer la definición de `Eq` como tipo inductivo con un solo constructor, y explicar por qué `rfl` demuestra `2 + 2 = 4` aunque su tipo diga `a = a`;
- distinguir la igualdad por definición, que el kernel comprueba calculando, de la igualdad proposicional, que se demuestra, y nombrar los cálculos que forman la primera (δ, β, ι, η, ζ e irrelevancia de pruebas);
- usar una igualdad con `match`, con `Eq.subst` y con `▸`, tanto para transportar pruebas como para cambiar el tipo de un dato;
- derivar la simetría, la transitividad y la congruencia a partir de la sustitución, y usar `Eq.symm`, `Eq.trans`, `congrArg` y `calc`;
- demostrar con una función recursiva una igualdad que `rfl` no alcanza, como `0 + n = n`;
- demostrar que dos cosas son distintas (`≠`), y explicar en qué se diferencian `=` y `==`.

## Prerrequisitos

Del registro de conceptos, este capítulo usa:

- del [capítulo 3](03-calculo-lambda.md): la β-reducción;
- de los capítulos [7](07-expresiones-y-funciones.md) y [9](09-recursion-y-totalidad.md): `(· + 1)`, la notación de punto, la definición por ecuaciones con los patrones `0` y `n + 1`, la recursión estructural, `termination_by` y la función `bits` (9.4), y la intuición «recursión estructural ↔ inducción» (9.6);
- del [capítulo 11](11-clases-de-tipos.md): la clase `BEq` y el operador `==`;
- del [capítulo 14](14-conectivas-en-lean.md): las conectivas y sus términos, `trivial`, `nomatch`, `¬` como función hacia `False`;
- del [capítulo 15](15-universos.md): `=` y `rfl` en su versión mínima, «igual por definición», la irrelevancia de pruebas (15.4), `Bool` frente a `Prop` (15.7), el kernel (15.8);
- del [capítulo 16](16-funciones-dependientes.md): familias inductivas, parámetros e índices, `Vec α n`, `∀`, predicados, `rfl` con variables, la regla (Conv) y el fracaso de `0 + n = n` (16.5), `@` (16.6);
- del [capítulo 17](17-pares-dependientes.md): la restricción de eliminación (17.5) y la eliminación de singleton (17.6).

No usa nada de los capítulos 12 y 13. El código está en `codigo/Cap18.lean`, comprobado con la toolchain `leanprover/lean4:v4.36.0`; el archivo no importa nada. Sigue sin haber tácticas: todas las pruebas del capítulo son términos.

## Motivación: una palabra que llevamos tres capítulos usando a medias

Desde la sección 15.4 escribimos `a = b` y lo demostramos con `rfl`. Aquella presentación era deliberadamente mínima, «un instrumento de medida», y ha dejado tres cuentas sin pagar.

**Una igualdad verdadera que no sabemos demostrar.** La sección 16.5 mostró que `fun _ => rfl` demuestra `∀ n : Nat, n + 0 = n` y no demuestra `∀ n : Nat, 0 + n = n`. El enunciado es cierto. No tenemos ninguna otra manera de probar una igualdad.

**Un vector que no cambia de tipo.** En la misma sección, Lean se negó a aceptar un `Vec α n` donde se esperaba un `Vec α (0 + n)`. Los dos tipos tienen los mismos habitantes, y no hay forma de decírselo.

**Una igualdad que no sabemos usar.** Hasta ahora las igualdades han aparecido solo como conclusiones. Si una hipótesis dice `h : a = b`, ¿qué se hace con ella? Con una prueba de `A ∧ B` se toman proyecciones; con una de `A ∨ B`, un `match`. Con `h` no hemos hecho nunca nada.

Las tres cuentas se saldan respondiendo a una pregunta que el libro ha hecho de cada conectiva y todavía no de esta:

> ¿Qué *es* una prueba de `a = b`? ¿De qué tipo es habitante, cómo se construye y qué se puede hacer con ella?

La respuesta tiene la forma de siempre. La igualdad es un tipo inductivo, con una regla de introducción, que es su constructor, y una regla de eliminación, que es su `match`. El constructor solo sabe decir «`a` es igual a `a`». Lo demás lo ponen dos mecanismos distintos, y distinguirlos es el contenido del capítulo: el cálculo que hace el kernel al comparar tipos, y las pruebas que escribimos nosotros cuando el cálculo no llega.

## 18.1 ¿Qué es una prueba de `a = b`?

### La igualdad es un tipo

Empecemos por lo que ya sabemos y no hemos mirado despacio. `a = b` es una proposición, y las proposiciones son tipos:

```lean
#check 2 + 2 = 4    -- 2 + 2 = 4 : Prop
#check 2 + 2 = 5    -- 2 + 2 = 5 : Prop
```

Las dos líneas se aceptan. `2 + 2 = 5` es una proposición tan legítima como la otra: es un tipo bien formado, solo que sin habitantes. Enunciar no es demostrar, igual que escribir la firma de una función no es implementarla.

El signo `=` es notación. Detrás hay una función que fabrica proposiciones, llamada `Eq`:

```lean
#check @Eq        -- @Eq : {α : Sort u_1} → α → α → Prop
#check Eq 2 3     -- 2 = 3 : Prop
```

`Eq` recibe un tipo `α`, implícito, y dos valores de ese tipo, y devuelve una proposición. Lean muestra `Eq 2 3` como `2 = 3`. En el vocabulario de la sección 16.4, `Eq` es una *relación* sobre `α`: una función `α → α → Prop`. El `Sort u_1` dice que `α` puede ser cualquier cosa: un tipo de datos, y entonces comparamos números o listas; un universo, y comparamos tipos; o una proposición, y comparamos pruebas, como hizo la sección 15.4.

Los dos lados deben tener el mismo tipo. `2 = "dos"` no es una proposición falsa: es un error de tipos, y no llega a ser un enunciado.

### Qué debería contar como prueba

Antes de mirar cómo lo resuelve Lean, hagámonos la pregunta al estilo del capítulo 2. Para cada conectiva hubo que decidir dos cosas: qué evidencia la establece y qué se puede concluir de ella.

¿Qué evidencia directa hay de que dos cosas son iguales? Solo una que no necesite nada más: toda cosa es igual a sí misma. Es la *reflexividad*, y será la regla de introducción:

$$\frac{\Gamma \vdash a : A}{\Gamma \vdash \mathsf{refl}\ a : a = a}\ ({=}\text{I})$$

¿Y qué se concluye de $a = b$? Que todo lo que se sepa de $a$ vale para $b$. Si $P$ es un predicado sobre $A$:

$$\frac{\Gamma \vdash h : a = b \qquad \Gamma \vdash e : P\ a}{\Gamma \vdash \mathsf{subst}\ h\ e : P\ b}\ ({=}\text{E})$$

Es el principio de *sustitución de iguales por iguales*, el que usas en cada línea de una cuenta de álgebra. Leibniz lo enunció como criterio: dos cosas son iguales cuando no hay propiedad que las distinga.

Parecen pocas reglas. Faltan a la vista la simetría (si $a = b$ entonces $b = a$) y la transitividad, y la regla de introducción ni siquiera menciona dos cosas distintas. Veremos que las dos reglas bastan: la simetría y la transitividad se derivan de la sustitución (sección 18.5), y el paso de «`a = a`» a «`2 + 2 = 4`» lo da el cálculo (secciones 18.2 y 18.3).

## 18.2 `Eq` y `rfl`

### La definición

```lean
#print Eq
```

```text
inductive Eq.{u_1} : {α : Sort u_1} → α → α → Prop
number of parameters: 2
constructors:
Eq.refl : ∀ {α : Sort u_1} (a : α), a = a
```

`Eq` es un tipo inductivo, como `Or` o `Exists`, con un constructor, `Eq.refl`, que es la regla $({=}\text{I})$: recibe un `a` y entrega una prueba de `a = a`. No hay más constructores. La igualdad de Lean no es una primitiva del lenguaje ni una operación que el kernel traiga programada: es una declaración de la biblioteca que podrías haber escrito tú. Aquí está, con otro nombre:

```lean
universe u

inductive MyEq {α : Sort u} (a : α) : α → Prop where
  | refl : MyEq a a

#check @MyEq.refl    -- @MyEq.refl : ∀ {α : Sort u_1} {a : α}, MyEq a a

example : MyEq 4 4 := MyEq.refl
```

La forma de la cabecera es la de las familias inductivas de la sección 16.1. Antes de los dos puntos están los parámetros, `α` y `a`, fijos en toda la declaración (por eso `#print Eq` dice «number of parameters: 2»). Después de los dos puntos queda un argumento más, `α → Prop`: es un *índice*, y cada constructor elige el suyo. Compáralo con los vectores:

| Familia | Constructor | Índice que elige |
|---|---|---|
| `Vec α : Nat → Type` | `nil : Vec α 0` | `0` |
| `Vec α : Nat → Type` | `cons … : Vec α (n + 1)` | `n + 1` |
| `MyEq a : α → Prop` | `refl : MyEq a a` | `a` |

Fijado `a`, la familia `MyEq a` asigna a cada `b` la proposición «`a` es igual a `b`». El único constructor habita la proposición del índice `a`, y ninguna otra. Con `Vec` ocurría lo mismo: `nil` habita `Vec α 0` y no `Vec α 3`. La igualdad es la familia de proposiciones en la que solo el propio `a` tiene prueba.

> **Definición (Igualdad).** `Eq a b`, escrito `a = b`, es la familia inductiva de proposiciones con parámetros `α` y `a : α`, índice `b : α` y un único constructor, `Eq.refl a : a = a`. Una prueba de `a = b` es un habitante de ese tipo.

### `rfl`

```lean
#check Eq.refl 4    -- Eq.refl 4 : 4 = 4

example : 4 = 4 := Eq.refl 4
```

`rfl` es el mismo constructor con el argumento implícito, para no tener que escribirlo (en `MyEq.refl` el `a` ya quedó implícito, así que `MyEq.refl` se parece más a `rfl` que a `Eq.refl`):

```lean
#print rfl
```

```text
def rfl.{u} : ∀ {α : Sort u} {a : α}, a = a :=
fun {α} {a} => Eq.refl a
```

Ahora se entiende el mensaje que llevamos viendo desde la sección 15.4 cada vez que `rfl` falla, «`rfl` has type `?m = ?m`»: el tipo de `rfl` es `a = a`, con un `a` que Lean tiene que averiguar.

### De `4 = 4` a `2 + 2 = 4`

Aquí hay algo que explicar. Si el único constructor da pruebas de `a = a`, ¿cómo es que esto se acepta?

```lean
example : 2 + 2 = 4 := Eq.refl 4
```

`Eq.refl 4` tiene tipo `4 = 4`, y se pedía un habitante de `2 + 2 = 4`. Son dos tipos escritos de manera distinta. Lo que los une es la regla de conversión de la sección 16.5:

$$\frac{\Gamma \vdash e : A \qquad A \equiv B}{\Gamma \vdash e : B}\ (\text{Conv})$$

El kernel calcula `2 + 2`, obtiene `4`, y concluye que los tipos `2 + 2 = 4` y `4 = 4` son iguales por definición. Entonces lo que habita uno habita el otro. Con un tipo que no se deja convertir, no hay nada que hacer:

```lean
example : 2 + 2 = 5 := rfl
```

```text
Pruebas.lean:1:23: error: Type mismatch
  rfl
has type
  ?m.16 = ?m.16
but is expected to have type
  2 + 2 = 5
```

De modo que en una prueba por `rfl` trabajan dos piezas, y conviene no confundirlas:

- el constructor `Eq.refl`, que no hace nada: solo afirma `a = a`;
- la regla (Conv), que hace todo el trabajo: decide que el tipo pedido es, calculando, de la forma `a = a`.

La pregunta «¿qué demuestra `rfl`?» se convierte así en «¿qué cálculos hace el kernel al comparar dos expresiones?». Es la sección siguiente.

## 18.3 Igualdad definicional: lo que el kernel calcula

### Los cálculos, uno a uno

Las secciones 15.4 y 16.5 hablaron de «iguales por definición» y de «calcular lo necesario» sin desglosarlo. El kernel conoce una lista corta de pasos de cálculo; estos son los principales. Cada uno tiene, por tradición, una letra griega. Cada ejemplo pone un paso en primer plano, aunque en los de δ e ι trabaja además otro: tras desplegar `double` hay un β, y antes del ι de `length`, un δ. Todos se cierran con `rfl`.

**δ (delta): desplegar una definición.** Un nombre se sustituye por el cuerpo de su definición.

```lean
def double (n : Nat) : Nat := n + n

-- δ: desplegar una definición
example (n : Nat) : double n = n + n := rfl
```

**β (beta): aplicar una función.** Es la β-reducción del capítulo 3, $(\lambda x.\, e_1)\ e_2 \leadsto e_1[x := e_2]$.

```lean
-- β: aplicar una función a su argumento
example (f : Nat → Nat) (a : Nat) : (fun x => f (f x)) a = f (f a) := rfl
```

**ι (iota): decidir un análisis por casos.** Cuando un `match`, o una función definida por ecuaciones, recibe un valor que empieza por un constructor, se elige la alternativa correspondiente. Es el paso que hace avanzar a las funciones recursivas.

```lean
-- ι: un análisis por casos ante un constructor
example (α : Type) (x : α) (xs : List α) : (x :: xs).length = xs.length + 1 := rfl

example (b c : Nat) : (match true with | true => b | false => c) = b := rfl
```

En el primero, `length` ve una lista que empieza por `::` y aplica su segunda ecuación, sin saber nada de `x` ni de `xs`.

**η (eta): una función es su envoltorio.** `fun x => f x` y `f` son iguales por definición. Para las estructuras hay una regla hermana: un valor es igual a lo que se obtiene reconstruyéndolo a partir de sus campos.

```lean
-- η: una función es igual a su envoltorio
example (f : Nat → Nat) : (fun x => f x) = f := rfl

-- η de estructuras: un valor es igual a la reconstrucción de sus campos
example (α β : Type) (p : α × β) : (p.1, p.2) = p := rfl

example (u : Unit) : u = () := rfl
```

La η se distingue de las demás en que no «ejecuta» nada: de `p` no sabemos qué par es, y aun así el kernel acepta que es el par de sus dos componentes. La solución del ejercicio 17.2 se apoyaba en esta regla. El último ejemplo es el caso extremo: una estructura sin campos tiene un solo valor.

**ζ (zeta): un `let` es su cuerpo.** El nombre local se sustituye por su valor.

```lean
-- ζ: un `let` es igual a su cuerpo con el valor sustituido
example (n : Nat) : (let x := n + 1; x + x) = (n + 1) + (n + 1) := rfl
```

**Irrelevancia de pruebas.** La regla de la sección 15.4: dos pruebas de la misma proposición son iguales por definición. Vale también para las pruebas de igualdades.

```lean
-- irrelevancia de pruebas
example (a b : Nat) (h1 h2 : a = b) : h1 = h2 := rfl
```

En la práctica los pasos se encadenan sin que los veas:

```lean
-- todas juntas
example : double (2 + 1) = 6 := rfl
```

Aquí hay un δ para desplegar `double`, un β para aplicar su cuerpo, más despliegues para llegar a la definición de la suma, y, en principio, un ι por cada `succ` que la suma desmonta (con números concretos el kernel usa un atajo: suma en binario).

> **Definición (Igualdad definicional).** Dos expresiones son *iguales por definición* (definitionally equal), o *convertibles*, cuando el kernel las identifica usando los pasos δ, β, ι, η, ζ y la irrelevancia de pruebas (y atajos equivalentes, como la aritmética de literales), aplicados en cualquier lugar de las expresiones y en cualquier sentido. Se escribe $a \equiv b$. No es una proposición de Lean: es un juicio que el verificador hace por su cuenta, y no deja ningún término.

| Paso | Qué identifica | Ejemplo |
|---|---|---|
| δ | un nombre y su definición | `double n` ≡ `n + n` |
| β | una función aplicada y su cuerpo con el argumento | `(fun x => x + 1) 2` ≡ `2 + 1` |
| ι | un `match` ante un constructor y la alternativa elegida | `(x :: xs).length` ≡ `xs.length + 1` |
| η | `fun x => f x` y `f`; un valor de una estructura y sus campos reunidos | `(p.1, p.2)` ≡ `p` |
| ζ | un `let` y su cuerpo con el valor | `let x := 2; x + x` ≡ `2 + 2` |
| irrelevancia | dos pruebas de la misma proposición | `h1` ≡ `h2` |

Para ver hasta dónde llega el cálculo sobre una expresión con variables sirve `#reduce`, de la sección 14.9:

```lean
#reduce fun n : Nat => n + 2
-- fun n => n.succ.succ
#reduce fun xs : List Nat => [1, 2] ++ xs
-- fun xs => 1 :: 2 :: xs
```

`n + 2` se reduce a dos `succ` sobre `n` y ahí se detiene, porque de `n` no se sabe más. Ese resto que no se puede seguir calculando es la forma normal del capítulo 3.

### Dos igualdades

Con esto hay que distinguir dos nociones, y el capítulo entero depende de no mezclarlas.

> **Nuevo concepto (Igualdad definicional e igualdad proposicional).** La *igualdad definicional*, $a \equiv b$, es la que el kernel comprueba calculando. No se enuncia ni se demuestra dentro de Lean: se cumple o no. La *igualdad proposicional* es la proposición `a = b`, un tipo, que puede aparecer en hipótesis, negarse, cuantificarse, y de la que se dan pruebas. La primera implica la segunda: si $a \equiv b$, entonces `rfl` prueba `a = b` (salvo que el elaborador renuncie a desplegar una definición; véase la advertencia de más abajo). La segunda no implica la primera: hay igualdades demostrables que no son definicionales.

El ejemplo canónico de lo último lo conoces. `n + 0` y `n` son iguales por definición. `0 + n` y `n` no lo son, y sin embargo `0 + n = n` es demostrable (sección 18.6). Otro, con funciones:

```lean
example : (fun n : Nat => n + 0) = (fun n => n) := rfl
```

```lean
example : (fun n : Nat => 0 + n) = (fun n => n) := rfl
```

```text
Pruebas.lean:1:51: error: Type mismatch
  rfl
has type
  ?m.11 = ?m.11
but is expected to have type
  (fun n => 0 + n) = fun n => n
```

¿Por qué mantener dos nociones, y no dejar que el kernel reconozca todas las igualdades verdaderas? Porque la igualdad definicional es la que usa la regla (Conv), es decir, la comprobación de tipos. Tiene que ser un procedimiento mecánico, que termine y que no necesite ideas. Decidir si dos expresiones aritméticas con variables son siempre iguales exige, en general, una demostración, y encontrar demostraciones no es un cálculo. La frontera está puesta donde acaba lo que se resuelve reduciendo.

La frontera depende además de cómo estén *escritas* las definiciones. Si la suma de los naturales hiciera recursión en su primer argumento, `0 + n` se calcularía y `n + 0` no. La igualdad proposicional no depende de eso: `0 + n = n` es verdad se defina la suma como se defina.

> **Advertencia (`rfl` no es `#eval`).** Que `#eval` calcule un resultado no garantiza que `rfl` lo demuestre. `#eval` compila y ejecuta; `rfl` pide al verificador que reduzca términos, y hay definiciones que no se dejan reducir. Dos casos con los que tropezarás. Primero, las funciones definidas con `termination_by`, como `bits` de la sección 9.4: Lean las marca como *irreducibles*: el elaborador, que comprueba el `rfl` antes de entregarlo al kernel, no las despliega, aunque el kernel sabría hacerlo. Es una decisión de diseño.
>
> ```lean
> def bits (n : Nat) : Nat :=
>   if n = 0 then 0 else 1 + bits (n / 2)
> termination_by n
>
> #eval bits 5    -- 3
> ```
>
> ```lean
> example : bits 5 = 3 := rfl
> ```
>
> ```text
> Pruebas.lean:5:24: error: Type mismatch
>   rfl
> has type
>   ?m.7 = ?m.7
> but is expected to have type
>   bits 5 = 3
> ```
>
> Segundo, `Float`: sus operaciones las ejecuta el procesador, y para el kernel son cajas cerradas sin definición que desplegar.
>
> ```lean
> #eval (0.1 + 0.2 : Float)    -- 0.300000
> ```
>
> ```lean
> example : (0.1 + 0.2 : Float) = 0.3 := rfl
> ```
>
> ```text
> Pruebas.lean:1:39: error: Type mismatch
>   rfl
> has type
>   ?m.13 = ?m.13
> but is expected to have type
>   0.1 + 0.2 = 0.3
> ```
>
> (Este último enunciado, además, es falso en la aritmética de coma flotante, aunque `#eval` redondee al mostrarlo.) En los dos casos el mensaje es el mismo que con una igualdad falsa: Lean solo dice que no ha conseguido ver los dos lados como la misma expresión. Las funciones con recursión estructural, que son todas las que usaremos en las pruebas, sí se reducen.

## 18.4 Sustituir iguales por iguales: `Eq.subst` y `▸`

### La eliminación, con `match`

Pasemos a la segunda cuenta pendiente: usar una hipótesis `h : a = b`. `Eq` es un tipo inductivo, y un tipo inductivo se usa con `match`. Tiene un solo constructor, así que el `match` tendrá una sola alternativa:

```lean
theorem subst_by_match {α : Type} {p : α → Prop} {a b : α}
    (h : a = b) (ha : p a) : p b :=
  match h with
  | rfl => ha
```

Es la regla $({=}\text{E})$ de la sección 18.1, demostrada. El patrón `rfl` es el constructor `Eq.refl`, que Lean admite escrito así. Lo que ocurre dentro de la alternativa merece leerse despacio. Fuera del `match`, hay que entregar una prueba de `p b`, y solo tenemos `ha : p a`. Dentro, Lean sabe que `h` es `Eq.refl`, y `Eq.refl` solo construye pruebas cuyo índice coincide con el parámetro: para que `h : a = b` sea un `Eq.refl`, `b` tiene que *ser* `a`. Lean sustituye `b` por `a` en todo lo que hay a la vista, lo que había que probar, `p b`, pasa a ser `p a`, y `ha` sirve.

Es el mismo mecanismo que en la sección 16.1 permitía a `Vec.head` omitir el caso `nil`: al analizar un valor de una familia indexada, cada alternativa aprende algo sobre el índice. Con `Vec α (n + 1)` aprendía que el constructor no podía ser `nil`. Con `a = b` aprende que `b` es `a`.

No hace falta escribir este `match` cada vez. La biblioteca trae el resultado:

```lean
#check @Eq.subst
-- @Eq.subst : ∀ {α : Sort u_1} {motive : α → Prop} {a b : α}, a = b → motive a → motive b
```

El predicado se llama aquí `motive`: es el nombre que Lean da al predicado o a la familia de tipos sobre la que actúa una eliminación, y lo verás en mensajes de error.

```lean
example (p : Nat → Prop) (a b : Nat) (h : a = b) (ha : p a) : p b :=
  Eq.subst h ha
```

### El `motive` no siempre se deduce

En el ejemplo anterior, el predicado `p` estaba a la vista y Lean lo encontró solo. Con un enunciado concreto no suele tener esa suerte:

```lean
example (a b : Nat) (h : a = b) (ha : a + 1 = 5) : b + 1 = 5 :=
  Eq.subst h ha
```

```text
Pruebas.lean:2:13: error: Application type mismatch: The argument
  ha
has type
  a + 1 = 5
but is expected to have type
  b + 1 = ?m.22
in the application
  Eq.subst ?m.24 ha
Pruebas.lean:2:11: error: Application type mismatch: The argument
  h
has type
  a = b
but is expected to have type
  ?m.22 = 5
in the application
  Eq.subst h
```

Para aplicar `Eq.subst`, Lean tiene que adivinar un `motive` tal que `motive b` sea `b + 1 = 5`. Hay varios candidatos. El que queremos es `fun x => x + 1 = 5`, que señala a `b` como la pieza sustituida. Pero `fun x => b + 1 = x` también da `b + 1 = 5` al aplicarlo a `5`, y es el que Lean ha probado, a juzgar por el mensaje: espera que `h` sea una igualdad con `5` a la derecha. El problema de encontrar una función a partir de un resultado no tiene solución única, y Lean no busca entre todas.

Se arregla diciéndole cuál es:

```lean
example (a b : Nat) (h : a = b) (ha : a + 1 = 5) : b + 1 = 5 :=
  Eq.subst (motive := fun x => x + 1 = 5) h ha
```

La escritura `(motive := …)` es la de la sección 10.1, que da un argumento *por su nombre*. Allí la usamos con un argumento implícito; sirve igual con los explícitos, sin tener que escribir `@` y rellenar los demás con guiones bajos, y con cualquier función. Leído así, el término dice exactamente qué pasa: en el predicado «`x + 1 = 5`», que se cumple para `a` por `ha`, se cambia `a` por `b`.

### `▸`: que lo busque Lean

Escribir el `motive` a mano es instructivo y pesado. Para el uso diario hay una notación que lo calcula:

```lean
example (a b : Nat) (h : a = b) (ha : a + 1 = 5) : b + 1 = 5 :=
  h ▸ ha
```

El triángulo se teclea `\t`. `h ▸ e` se lee «`e`, reescrito con `h`». Si `h : a = b` y `e` prueba algo sobre `a`, entonces `h ▸ e` prueba lo mismo sobre `b`. Para calcular el predicado, Lean parte del tipo que se espera: busca en él las apariciones de `b`, las cambia por `a`, y comprueba que lo que resulta es el tipo de `e`. Si en el tipo esperado no aparece `b`, prueba con la igualdad al revés (y, si tampoco así encaja, prueba a reescribir el tipo de `e`):

```lean
example (p : Nat → Prop) (a b : Nat) (h : a = b) (hb : p b) : p a :=
  h ▸ hb
```

Un uso frecuente es reescribir con una hipótesis hasta que lo que queda se cierre calculando:

```lean
example (n : Nat) (h : n = 3) : n + 1 = 4 :=
  h ▸ rfl

example (xs : List Nat) (h : xs = []) : xs.length = 0 :=
  h ▸ rfl
```

En el primero, `n + 1 = 4` no sale por `rfl`: con `n` variable no hay nada que calcular. Reescrito con `h`, el enunciado es `3 + 1 = 4`, y ese sí. Aquí Lean usa `h` al revés: el enunciado menciona `n` y no `3`. Y `rfl`, que no trae tipo propio, recibe como tipo el enunciado ya reescrito.

> **Nuevo concepto (Reescritura con `▸`).** Si `h : a = b`, el término `h ▸ e` tiene el tipo de `e` con `a` cambiado por `b` (o, si el tipo esperado no menciona `b`, con `b` cambiado por `a`). Qué apariciones cambian lo deduce Lean del tipo que se espera. Es $({=}\text{E})$ con el predicado calculado por Lean. No es una operación primitiva: el elaborador la traduce a una sustitución como la de `Eq.subst`.

### Cambiar el tipo de un dato

Todo lo anterior transportaba *pruebas*: el `motive` de `Eq.subst` devuelve proposiciones. Pero la igualdad está en la tabla de la sección 17.6 entre las proposiciones cuyo `match` puede producir datos, y `▸` aprovecha esa posibilidad. Recuperemos los vectores, como en el capítulo 17, dentro de un espacio de nombres:

```lean
namespace Dep

inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (head : α) (tail : Vec α n) : Vec α (n + 1)

def Vec.toList {α : Type} {n : Nat} : Vec α n → List α
  | .nil => []
  | .cons x v => x :: v.toList

example {α : Type} {n m : Nat} (h : n = m) (v : Vec α n) : Vec α m :=
  match h with
  | rfl => v

def Vec.cast {α : Type} {n m : Nat} (h : n = m) (v : Vec α n) : Vec α m :=
  h ▸ v
```

El `example` es la forma explícita: un `match` sobre la prueba, cuyo único caso es `rfl`, y en él `m` es `n` y `v` sirve tal cual. `Eq.subst` aquí no vale, porque su `motive` solo admite proposiciones. Con `▸` se escribe `h ▸ v`, y eso es `Vec.cast`, que recibe una prueba de que dos longitudes son iguales y convierte un vector de la primera en un vector de la segunda. Es una función de `Type`: un programa que recibe una prueba y devuelve un dato. El «predicado» sobre el que actúa la sustitución es aquí la familia `fun k => Vec α k`, que no da proposiciones sino tipos.

```lean
def abc : Vec Char 3 := .cons 'a' (.cons 'b' (.cons 'c' .nil))

example : Vec Char (1 + 2) := abc

example (k : Nat) (h : 3 = k) : Vec Char k := Vec.cast h abc

#eval (Vec.cast rfl abc).toList    -- ['a', 'b', 'c']

example : Vec.cast rfl abc = abc := rfl

end Dep
```

El segundo ejemplo no necesita conversión: `1 + 2` y `3` son iguales por definición, y (Conv) se encarga. El tercero sí: `k` es una variable, y que valga `3` lo dice una hipótesis, no un cálculo. Ahí la prueba tiene que intervenir en el término.

¿Por qué puede una prueba, aquí, producir un dato, si la sección 17.5 lo prohibía para `∃`? Por la eliminación de singleton. `Eq` tiene un solo constructor, y ese constructor no guarda nada: `a` es un parámetro del tipo, fijado por el enunciado, y no un campo (en `MyEq`, `refl` no declara ningún argumento propio: el `{a}` que muestra `#check` es el parámetro). Cumple las dos condiciones de la sección 17.6. Un `match` sobre una prueba de `n = m` no puede aprender nada que no esté ya en el enunciado, y no hay dos pruebas entre las que distinguir.

Tampoco hay nada que hacer al ejecutar. `Vec.cast` no recorre el vector ni lo copia: la prueba `h` se borra al compilar (sección 15.6), y lo que queda es la función identidad. El último ejemplo lo dice en el lenguaje del kernel: convertir con `rfl` es, por definición, no hacer nada.

> **Intuición (una igualdad es un permiso de conversión).** Leída como programa, una prueba de `a = b` es un permiso para usar, donde se esperaba algo que menciona `b`, algo que menciona `a`. El permiso por defecto, `rfl`, es el que concede el kernel cuando ve que no hay nada que convertir. Los demás hay que construirlos. Se parece a un `cast` de Python o a un `as` de TypeScript, con una diferencia que lo cambia todo: aquellos no piden justificación (sección 4.6) y este exige una prueba. La comparación es una analogía.

## 18.5 `Eq.symm`, `Eq.trans`, `congrArg`

### Tres teoremas a partir de la sustitución

La sección 18.1 prometió que la simetría y la transitividad no hacían falta como reglas. Aquí están, como teoremas. En los tres, el trabajo consiste en elegir el predicado.

**Simetría.** Tenemos `h : a = b` y queremos `b = a`. El predicado es «ser igual a `a` por la izquierda», `fun x => x = a`. Para `a` se cumple por reflexividad; la sustitución lo lleva a `b`:

```lean
theorem eq_symm {α : Type} {a b : α} (h : a = b) : b = a :=
  Eq.subst (motive := fun x => x = a) h rfl
```

**Transitividad.** Tenemos `h1 : a = b` y `h2 : b = c`. El predicado es «`a` es igual a esto», `fun x => a = x`. Para `b` se cumple por `h1`; la sustitución con `h2` lo lleva a `c`:

```lean
theorem eq_trans {α : Type} {a b c : α} (h1 : a = b) (h2 : b = c) : a = c :=
  Eq.subst (motive := fun x => a = x) h2 h1
```

**Congruencia.** Si `a = b`, entonces `f a = f b` para cualquier función `f`: aplicar lo mismo a cosas iguales da cosas iguales. El predicado es `fun x => f a = f x`, que para `a` es una reflexividad:

```lean
theorem eq_congr {α β : Type} {a b : α} (f : α → β) (h : a = b) : f a = f b :=
  Eq.subst (motive := fun x => f a = f x) h rfl
```

Con `▸`, que elige el predicado por nosotros, las tres pruebas caben en una línea:

```lean
example {α : Type} {a b : α} (h : a = b) : b = a := h ▸ rfl

example {α : Type} {a b c : α} (h1 : a = b) (h2 : b = c) : a = c := h2 ▸ h1

example {α β : Type} {a b : α} (f : α → β) (h : a = b) : f a = f b := h ▸ rfl
```

Mira la segunda como programa: `h2 ▸ h1` toma la prueba `h1` de `a = b` y le cambia el tipo, de `a = b` a `a = c`. La transitividad es una conversión de pruebas de igualdad con otra prueba de igualdad.

> **Proposición (La igualdad es una relación de equivalencia y una congruencia).** De $({=}\text{I})$ y $({=}\text{E})$ se derivan la simetría, la transitividad y la congruencia respecto de cualquier función. Con la reflexividad, las dos primeras dicen que `=` es una relación de equivalencia.

### Los nombres de la biblioteca

```lean
#check @Eq.symm
-- @Eq.symm : ∀ {α : Sort u_1} {a b : α}, a = b → b = a
#check @Eq.trans
-- @Eq.trans : ∀ {α : Sort u_1} {a b c : α}, a = b → b = c → a = c
#check @congrArg
-- @congrArg : ∀ {α : Sort u_1} {β : Sort u_2} {a₁ a₂ : α} (f : α → β), a₁ = a₂ → f a₁ = f a₂
#check @congrFun
-- @congrFun : ∀ {α : Sort u_1} {β : α → Sort u_2} {f g : (x : α) → β x}, f = g → ∀ (a : α), f a = g a
```

`Eq.symm` y `Eq.trans` están en el espacio de nombres de `Eq`, así que admiten la notación de punto: si `h : a = b`, entonces `h.symm : b = a`, y `h1.trans h2` encadena dos igualdades. `congrArg` («congruencia en el argumento») es nuestro `eq_congr`. `congrFun` es el caso en que lo igual son las funciones y no los argumentos; su tipo está escrito para funciones dependientes, y con `f g : α → β` dice `f = g → ∀ a, f a = g a`.

```lean
example (a b c : Nat) (h1 : a = b) (h2 : c = b) : a = c :=
  h1.trans h2.symm

example (a b : Nat) (h : a = b) : a * a + 1 = b * b + 1 :=
  congrArg (fun x => x * x + 1) h

example (f g : Nat → Nat) (h : f = g) : f 0 = g 0 :=
  congrFun h 0
```

En el segundo, el primer argumento de `congrArg` hace el papel del `motive`: es la función que dice en qué lugares de la expresión está lo que cambia. Con `(· + 1)`, la abreviatura de la sección 7.5 para `fun x => x + 1`, se escribe «sumar uno a los dos lados»; lo usaremos en la sección siguiente.

La lectura de las cuatro como programas completa la tabla del libro:

| Lógica | Programa |
|---|---|
| reflexividad, `rfl` | el constructor; la conversión que no hace nada |
| sustitución, `h ▸ e` | convertir `e` de un tipo a otro |
| simetría, `h.symm` | la conversión inversa |
| transitividad, `h1.trans h2` | componer dos conversiones |
| congruencia, `congrArg f h` | convertir dentro de un contexto `f` |

## 18.6 Donde `rfl` no llega: `0 + n = n` como función recursiva

### La prueba

Volvamos a la primera cuenta. La sección 16.5 explicó por qué `fun n => rfl` no demuestra `∀ n : Nat, 0 + n = n`: la suma hace recursión en su segundo argumento, y ante `0 + n` con `n` variable no hay ecuación que aplicar. También dijo qué haría falta: «una función que mire a su argumento».

Un `∀` es un tipo función (sección 16.4), y una función sobre `Nat` puede definirse por ecuaciones, con los patrones `0` y `n + 1`, y llamarse a sí misma sobre `n` (sección 9.1). Nada impide hacerlo cuando lo que la función devuelve son pruebas:

```lean
theorem zero_add : ∀ n : Nat, 0 + n = n
  | 0 => rfl
  | n + 1 => congrArg (· + 1) (zero_add n)
```

Hay que leer cada alternativa preguntando qué tipo debe tener su resultado, porque cambia de una a otra, como en `next_three` de la sección 16.5.

En la primera, `n` es `0`, y hay que dar una prueba de `0 + 0 = 0`. Es un cálculo: `rfl`.

En la segunda, el argumento es `n + 1`, y hay que dar una prueba de `0 + (n + 1) = n + 1`. Ahora el segundo sumando empieza por un constructor, y la suma puede dar un paso: por su segunda ecuación, `0 + (n + 1)` es, por definición, `(0 + n) + 1`. Lo que hay que probar es entonces

```text
(0 + n) + 1 = n + 1
```

y la suma se vuelve a atascar en `0 + n`. Pero esa es justo la expresión de la que habla el enunciado para `n`. La llamada recursiva `zero_add n` es una prueba de `0 + n = n`, y `congrArg (· + 1)` suma uno a sus dos lados: da una prueba de `(0 + n) + 1 = n + 1`. Es lo que se pedía, y el kernel lo acepta por (Conv).

Para ver que es un programa, ejecútalo a mano. `zero_add 2` se despliega así:

```text
zero_add 2
  = congrArg (· + 1) (zero_add 1)
  = congrArg (· + 1) (congrArg (· + 1) (zero_add 0))
  = congrArg (· + 1) (congrArg (· + 1) rfl)
```

Parte de una prueba de `0 + 0 = 0` y suma uno a los dos lados dos veces. Para cada número, la función construye una prueba distinta, tanto más larga cuanto mayor es el número. Eso es lo que `fun n => rfl` no podía hacer: un solo término sin recursión no puede contener una cuenta cuya longitud depende de `n`.

```lean
#check zero_add 5    -- zero_add 5 : 0 + 5 = 5
```

### Por qué es una prueba y no una trampa

Una prueba que se usa a sí misma suena a razonamiento circular, y la sección 14.5 mostró que Lean rechaza `theorem bad : False := bad`. La diferencia entre aquello y `zero_add` es la de siempre con la recursión (sección 9.6): la llamada se hace sobre un argumento estructuralmente menor, `n` en lugar de `n + 1`, y por tanto termina. Si la llamada no decrece, Lean la rechaza con el mismo error que a cualquier función:

```lean
theorem circular : ∀ n : Nat, 0 + n = n
  | n => circular n
```

```text
Pruebas.lean:1:8: error: fail to show termination for
  circular
with errors
failed to infer structural recursion:
Not considering parameter n of circular:
  it is unchanged in the recursive calls
no parameters suitable for structural recursion

well-founded recursion cannot be used, `circular` does not take any (non-fixed) arguments
```

La comprobación de terminación es lo que separa «para probarlo con `n + 1` uso que vale para `n`» de «para probarlo uso que vale».

> **Nuevo concepto (Prueba recursiva).** Un teorema de la forma `∀ n : Nat, p n` puede demostrarse con una función definida por recursión estructural sobre `n`: una alternativa prueba `p 0`, y otra prueba `p (n + 1)` usando la llamada recursiva, que es una prueba de `p n`. Es lo que las matemáticas llaman *demostración por inducción*: la primera alternativa es el caso base, la segunda es el paso inductivo y la llamada recursiva es la hipótesis de inducción. Aquí la analogía de la sección 9.6 deja de serlo: la demostración por inducción *es* esa función.

El [capítulo 22](22-induccion.md) parte de este ejemplo. Allí veremos el principio general del que sale esta forma de definir, y la manera cómoda de escribirlo. Lo que este capítulo aporta es el hecho desnudo: no hizo falta ningún mecanismo nuevo. Con funciones dependientes, recursión estructural e igualdad ya se puede demostrar por inducción.

Una segunda prueba recursiva, que usaremos enseguida. La ecuación de la suma mueve el `+ 1` del segundo sumando; este teorema dice que también se puede mover el del primero:

```lean
theorem succ_add : ∀ n m : Nat, (n + 1) + m = (n + m) + 1
  | _, 0 => rfl
  | n, m + 1 => congrArg (· + 1) (succ_add n m)
```

La recursión es sobre `m`, el segundo sumando, porque es el que la suma examina. En la segunda alternativa, los dos lados dan un paso de cálculo: `(n + 1) + (m + 1)` es `((n + 1) + m) + 1`, y `(n + (m + 1)) + 1` es `((n + m) + 1) + 1`. Quitando el `+ 1` exterior de ambos queda el enunciado para `m`.

### La deuda del vector

Con `zero_add` se salda la segunda cuenta:

```lean
namespace Dep

example (α : Type) (n : Nat) (v : Vec α (0 + n)) : Vec α n :=
  zero_add n ▸ v

example (α : Type) (n : Nat) (v : Vec α n) : Vec α (0 + n) :=
  (zero_add n).symm ▸ v
```

Un `Vec α (0 + n)` y un `Vec α n` siguen siendo tipos distintos para el kernel. Lo que ha cambiado es que tenemos una prueba de que los índices son iguales, y con ella `▸` convierte de uno a otro.

> **Advertencia (el sentido de la igualdad en `▸`).** En el segundo ejemplo hemos escrito `(zero_add n).symm`, aunque `▸` sabe probar en los dos sentidos. Sin el `.symm`, falla:
>
> ```lean
> example (α : Type) (n : Nat) (v : Vec α n) : Vec α (0 + n) :=
>   zero_add n ▸ v
> ```
>
> ```text
> Pruebas.lean:10:15: error: Type mismatch
>   v
> has type
>   Vec α n
> but is expected to have type
>   Vec α (0 + (0 + n))
> ```
>
> El mensaje delata lo ocurrido. La igualdad es `0 + n = n`, y su lado derecho es `n`. Lean ha tomado el tipo esperado, `Vec α (0 + n)`, ha encontrado en él una `n`, y la ha cambiado por `0 + n`, como hace siempre. Pero esa `n` era parte del `0 + n` que queríamos tratar como un bloque, y el cambio ha producido `0 + (0 + n)`. Como `n` sí aparecía, Lean no ha llegado a probar el otro sentido. Cuando un lado de la igualdad está contenido en el otro, la búsqueda automática se confunde. La receta: da la igualdad en el sentido en que la usas, con el lado que tiene tu dato a la izquierda y el que quieres obtener a la derecha, y recurre a `.symm` si hace falta. Si aun así falla, queda `Eq.subst` con el `motive` escrito, o `Vec.cast`, cuyo tipo no deja lugar a dudas.

```lean
end Dep
```

La biblioteca tiene estos dos teoremas, con los nombres que usarás desde el capítulo 20:

```lean
#check Nat.zero_add    -- Nat.zero_add (n : Nat) : 0 + n = n
#check Nat.succ_add    -- Nat.succ_add (n m : Nat) : n.succ + m = (n + m).succ
```

## 18.7 `=` frente a `==`; `≠`

### Demostrar que dos cosas son distintas

`a ≠ b` se teclea `\ne` y es la negación de la igualdad:

```lean
#check 2 ≠ 3    -- 2 ≠ 3 : Prop

#print Ne
```

```text
@[reducible] def Ne.{u} : {α : Sort u} → α → α → Prop :=
fun {α} a b => ¬a = b
```

(La primera línea de la respuesta, `@[reducible]`, es una indicación para Lean de que despliegue esta definición sin reparos; puedes pasarla por alto.) Y como `¬P` es `P → False` (sección 14.6):

```lean
example : (2 ≠ 3) = (2 = 3 → False) := rfl
```

Una prueba de `a ≠ b` es, por tanto, una función que recibe una prueba de `a = b` y devuelve una prueba de `False`. ¿De dónde sale un `False` a partir de una igualdad imposible, como `0 = 1`? De la sustitución, eligiendo un predicado que *distinga* los dos lados: uno que valga `True` en `0` y `False` en `1`. Si `0 = 1`, lo que se cumple en `0` se cumple en `1`.

```lean
def AtZero : Nat → Prop
  | 0 => True
  | _ + 1 => False

theorem zero_ne_one : 0 ≠ 1 :=
  fun h => Eq.subst (motive := AtZero) h trivial
```

`AtZero` es un predicado definido por casos: una función que devuelve proposiciones, como las familias de la sección 16.1 devolvían tipos. `AtZero 0` es, calculando, `True`, y `trivial` lo prueba. La sustitución con `h : 0 = 1` lo convierte en una prueba de `AtZero 1`, que calculando es `False`. Es $({=}\text{E})$ usada al pie de la letra, y enseña algo sobre la igualdad: dos valores son distintos cuando hay una propiedad que los separa.

El mismo predicado sirve para todos los sucesores:

```lean
theorem succ_ne_zero (n : Nat) : n + 1 ≠ 0 :=
  fun h => Eq.subst (motive := AtZero) h.symm trivial
```

Aquí `h : n + 1 = 0` va en el sentido contrario al que necesitamos, de modo que se le da la vuelta.

Para valores concretos que difieren en algún constructor no hace falta inventar el predicado. Lean sabe hacerlo, y basta un `nomatch` (sección 14.5), que declara que la hipótesis no tiene ningún caso posible:

```lean
example : 2 ≠ 3 := fun h => nomatch h

example : true ≠ false := fun h => nomatch h
```

`nomatch` funciona aquí por lo dicho en la sección 18.4: para que `h : 2 = 3` fuese `Eq.refl`, `3` tendría que ser `2`, y Lean comprueba, desmontando constructores, que no lo es.

La otra mitad del asunto es que un mismo constructor aplicado a cosas distintas da cosas distintas. Dicho en positivo: los constructores son inyectivos. Sale de la congruencia, aplicando a los dos lados una función que deshaga el constructor:

```lean
def pred : Nat → Nat
  | 0 => 0
  | n + 1 => n

theorem succ_inj {n m : Nat} (h : n + 1 = m + 1) : n = m :=
  congrArg pred h
```

`congrArg pred h` prueba `pred (n + 1) = pred (m + 1)`, y los dos lados se calculan: es `n = m`. Y, para cerrar, `≠` es simétrica:

```lean
theorem ne_symm {α : Type} {a b : α} (h : a ≠ b) : b ≠ a :=
  fun hba => h hba.symm
```

> **Proposición (Los constructores no se confunden).** En un tipo inductivo de datos, valores hechos con constructores distintos son distintos, y cada constructor es inyectivo. No son axiomas: se demuestran, como arriba, con la sustitución y la congruencia.

### `==` no es `=`

Queda una confusión por deshacer, que viene de los lenguajes en los que solo existe una de las dos cosas.

```lean
#check 2 == 3    -- 2 == 3 : Bool
#check 2 = 3     -- 2 = 3 : Prop
```

`2 == 3` es una expresión de tipo `Bool`: una llamada a función que, al ejecutarse, devuelve `true` o `false`. Es el método `beq` de la clase `BEq` (sección 11.4), y cada tipo lo implementa como quiere. `2 = 3` es una proposición: un tipo, del que puede haber pruebas o no. No se ejecuta, se demuestra. Es la distinción de la sección 15.7 entre `Bool` y `Prop`, aplicada a la igualdad.

| | `a == b` | `a = b` |
|---|---|---|
| Qué es | una llamada a `BEq.beq` | el tipo `Eq a b` |
| Tipo | `Bool` | `Prop` |
| Quién lo define | cada instancia de `BEq` | una sola declaración, para todos los tipos |
| Disponible para | los tipos con instancia | todos los tipos |
| Se usa para | calcular: `if`, `filter`… | enunciar y demostrar |
| Garantías | ninguna, salvo que la instancia las dé | reflexiva, simétrica, transitiva, sustitución |

La fila de las garantías es la importante. Nada obliga a una instancia de `BEq` a parecerse a la igualdad:

```lean
structure Coupon where
  code : Nat

instance : BEq Coupon where
  beq _ _ := true

#eval Coupon.mk 1 == Coupon.mk 2    -- true

example : Coupon.mk 1 ≠ Coupon.mk 2 :=
  fun h => zero_ne_one (succ_inj (congrArg Coupon.code h))
```

Para `==`, todos los cupones son iguales; para `=`, estos dos no lo son, y hay prueba. (La prueba: si los cupones fuesen iguales, sus códigos también, `1 = 2`; por la inyectividad, `0 = 1`, que ya refutamos.)

El desajuste se da también en la biblioteca, en sentido contrario. El resultado de dividir cero entre cero en coma flotante es `NaN` («no es un número»), y la norma IEEE 754 ordena que `NaN` no sea `==` a nada, ni a sí mismo:

```lean
#eval (0.0 / 0.0 : Float)                   -- NaN
#eval (0.0 / 0.0 : Float) == 0.0 / 0.0      -- false

example : (0.0 / 0.0 : Float) = 0.0 / 0.0 := rfl
```

Con `=` no hay excepción posible: todo es igual a sí mismo, porque `rfl` existe para cualquier valor de cualquier tipo.

Y hay tipos con `=` y sin `==`. Dos funciones pueden ser iguales, y a veces se demuestra en una línea; pero no hay programa que compare dos funciones arbitrarias probándolas con todos los argumentos, y por eso no hay instancia:

```lean
example : (fun n : Nat => n + 0) = (fun n => n) := rfl
```

```lean
#eval (fun n : Nat => n + 0) == (fun n => n)
```

```text
Pruebas.lean:1:6: error(lean.synthInstanceFailed): failed to synthesize instance of type class
  BEq (Nat → Nat)

Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
```

> **Intuición (lo que más se le parece en Python).** En Python, `a == b` llama a `__eq__`, que cada clase redefine a su gusto, y `float("nan") == float("nan")` es `False`: es el `==` de Lean. La proposición `a = b` no se parece a `==` ni a `is`, que compara direcciones de memoria. No es una operación que se ejecute, sino un enunciado, como «estas dos funciones devuelven siempre lo mismo» escrito en un comentario; la diferencia es que en Lean el comentario se comprueba. Es una analogía.

### El puente

Para los tipos cuya instancia de `BEq` está bien hecha, las dos nociones dicen lo mismo, y se puede pasar de una a otra. «`a == b` da `true`» es a su vez una proposición, la igualdad `(a == b) = true` entre dos booleanos:

```lean
example : (2 == 2) = true := rfl

#check @eq_of_beq
-- @eq_of_beq : ∀ {α : Type u_1} {inst : BEq α} [self : LawfulBEq α] {a b : α}, (a == b) = true → a = b

example (a b : Nat) (h : (a == b) = true) : a = b := eq_of_beq h
```

`LawfulBEq α` es una clase que certifica que el `==` de `α` coincide con `=`: sus instancias contienen las pruebas. `Nat` la tiene; `Coupon` y `Float` no pueden tenerla. Esta es la mitad «de `Bool` a `Prop`» de un mecanismo que usas sin verlo desde la sección 7.4, cada vez que escribes `if n < m then …` o `if n = 0 then …` con una proposición donde un lenguaje corriente pondría un booleano. El mecanismo completo, con el camino de vuelta, es la decidibilidad, y es asunto del [capítulo 21](21-automatizacion.md). Mientras tanto, la regla práctica: en los enunciados, `=`; en el código que calcula, `==` o un `if` sobre `=`, y que no te sorprenda que un teorema hable de una y un programa use la otra.

## 18.8 `calc` en modo término

### Cadenas de igualdades

Una cuenta suele tener varios pasos, y con `Eq.trans` se anidan de mala manera:

```lean
example (a b c d : Nat) (h1 : a = b) (h2 : b = c) (h3 : c = d) : a = d :=
  (h1.trans h2).trans h3
```

El término es correcto y no dice lo que pasa: los valores intermedios, `b` y `c`, no aparecen. En el papel escribiríamos $a = b = c = d$, con la justificación de cada paso al margen. Lean tiene una notación para eso:

```lean
example (a b c d : Nat) (h1 : a = b) (h2 : b = c) (h3 : c = d) : a = d :=
  calc a = b := h1
    _ = c := h2
    _ = d := h3
```

Un bloque `calc` es una lista de pasos. Cada paso tiene la forma `enunciado := prueba`. En el primero se escribe la igualdad entera. En los siguientes, el guion bajo de la izquierda significa «el lado derecho del paso anterior»: la segunda línea dice `b = c`, y la tercera, `c = d`. Los pasos que empiezan por `_` deben ir alineados entre sí; el primero puede ir en la línea de `calc` o en la siguiente. El resultado del bloque es la igualdad entre el primer lado izquierdo y el último lado derecho, aquí `a = d`.

> **Nuevo concepto (`calc`).** `calc` encadena pasos `aᵢ = aᵢ₊₁`, cada uno con su prueba, y los une por transitividad. Es un término como cualquier otro: puede ir donde se espere una prueba, y equivale al encadenamiento de `Eq.trans` que escribirías a mano. No demuestra nada por sí mismo; su valor es que el enunciado de cada paso queda escrito, y Lean comprueba cada prueba contra el suyo.

Esa comprobación paso a paso localiza los errores. Si una justificación no prueba exactamente lo que dice su línea, el mensaje señala esa línea:

```lean
example (a b c : Nat) (h1 : a = b) (h2 : c = b) : a = c :=
  calc a = b := h1
    _ = c := h2
```

```text
Pruebas.lean:3:13: error: Type mismatch
  h2
has type
  c = b
but is expected to have type
  b = c
```

La hipótesis estaba al revés; el paso correcto es `_ = c := h2.symm`.

### Ejemplo mayor: la suma es conmutativa

Juntemos todo el capítulo en un teorema de verdad. La conmutatividad de la suma es el ejemplo clásico de igualdad que es evidente y que ningún cálculo da: en `n + m = m + n` hay dos variables, y la suma solo puede avanzar examinando una.

```lean
theorem add_comm : ∀ n m : Nat, n + m = m + n
  | n, 0 => (zero_add n).symm
  | n, m + 1 =>
    calc n + (m + 1)
        = (n + m) + 1 := rfl
      _ = (m + n) + 1 := congrArg (· + 1) (add_comm n m)
      _ = (m + 1) + n := (succ_add m n).symm
```

Es una prueba recursiva sobre `m`, con dos alternativas.

En la primera hay que probar `n + 0 = 0 + n`. El lado izquierdo es `n` por definición, así que lo pedido es `n = 0 + n`: el teorema `zero_add n`, leído al revés.

En la segunda hay que probar `n + (m + 1) = (m + 1) + n`, y el `calc` lo hace en tres pasos, cada uno con una herramienta distinta del capítulo:

1. `n + (m + 1) = (n + m) + 1` es la ecuación de la suma: igualdad por definición, `rfl`. (En este primer paso el enunciado ocupa dos líneas; es solo cuestión de sangrado.)
2. `(n + m) + 1 = (m + n) + 1` es la llamada recursiva, `add_comm n m : n + m = m + n`, con un `+ 1` añadido a los dos lados por congruencia.
3. `(m + n) + 1 = (m + 1) + n` es `succ_add m n` al revés.

El primer paso podría omitirse, porque el kernel no distingue `n + (m + 1)` de `(n + m) + 1`. Está ahí para quien lee. Esa es la relación general entre las dos igualdades en una prueba: los pasos definicionales no necesitan justificación y pueden escribirse o no; los proposicionales necesitan una prueba cada uno.

Sin `calc`, la segunda alternativa es este término:

```lean
example : ∀ n m : Nat, n + m = m + n
  | n, 0 => (zero_add n).symm
  | n, m + 1 => (congrArg (· + 1) (add_comm n m)).trans (succ_add m n).symm
```

Las dos versiones son el mismo programa. La biblioteca lo tiene, claro:

```lean
#check Nat.add_comm    -- Nat.add_comm (n m : Nat) : n + m = m + n
```

Y una prueba recursiva con dos lemas auxiliares es ya un dato con el que se puede calcular, porque las pruebas de igualdad convierten tipos:

```lean
namespace Dep

#eval (Vec.cast (add_comm 1 2) abc).toList    -- ['a', 'b', 'c']
```

`add_comm 1 2` prueba `1 + 2 = 2 + 1`, y `Vec.cast` la usa para ver un `Vec Char (1 + 2)` como un `Vec Char (2 + 1)`. Al ejecutar no se recorre ninguna prueba: se borró al compilar.

`calc` no es exclusivo de la igualdad: admite cualquier relación para la que Lean conozca una transitividad, como `≤` o `↔`, y permite mezclarlas. El [capítulo 20](20-reescritura-y-calculo.md) lo retoma con tácticas, donde cada paso podrá justificarse con menos esfuerzo.

### Tres fronteras

El capítulo ha delimitado la igualdad de Lean por dentro. Quedan tres bordes que conviene conocer por su nombre, aunque no los crucemos todavía.

**Igualdad entre tipos distintos.** `a = b` exige que `a` y `b` tengan el mismo tipo, y para el kernel «el mismo» significa igual por definición. Un vector de longitud `n` y otro de longitud `0 + n` no se pueden ni comparar:

```lean
example (α : Type) (n : Nat) (v : Vec α n) (w : Vec α (0 + n)) : Prop :=
  v = w
```

```text
Pruebas.lean:10:6: error: Type mismatch
  w
has type
  Vec α (0 + n)
but is expected to have type
  Vec α n
```

```lean
end Dep
```

La salida habitual es convertir uno de los dos, `v = zero_add n ▸ w`. Existe también una igualdad *heterogénea*, `HEq`, que admite lados de tipos distintos; es incómoda de usar, y este libro no la necesita.

**Igualdad entre funciones.** `(fun n => 0 + n) = (fun n => n)` no salió por `rfl`. Tampoco sale por las reglas de este capítulo: sabemos probar `0 + n = n` para cada `n`, que es una igualdad entre números, y de ahí a una igualdad entre las dos funciones hay un salto.

```lean
#check @funext
-- @funext : ∀ {α : Sort u_1} {β : α → Sort u_2} {f g : (x : α) → β x}, (∀ (x : α), f x = g x) → f = g
```

`funext` («extensionalidad de funciones») da ese salto: dos funciones que coinciden en todos los argumentos son iguales. En Lean es un teorema, pero no se deduce solo de `Eq.refl` y la sustitución: descansa sobre uno de los axiomas del sistema.

**Igualdad entre proposiciones.** ¿Cuándo son iguales dos proposiciones? Por definición, cuando son el mismo tipo. Que sean equivalentes no basta para `rfl`.

```lean
#check @propext
-- @propext : ∀ {a b : Prop}, (a ↔ b) → a = b
```

`propext` («extensionalidad de proposiciones») declara iguales las proposiciones equivalentes. Es un axioma.

Los dos son de uso corriente y no tienen nada de sospechoso, pero son añadidos a la teoría, y el [capítulo 25](25-logica-clasica.md) los presenta junto con los demás. Aquí basta saber dónde está la línea: los teoremas con nombre de este capítulo, de `eq_symm` a `add_comm`, se sostienen con un tipo inductivo de un constructor y el cálculo del kernel, sin ninguno de los dos.

## Ejercicios

Las plantillas están en `codigo/Cap18_Ejercicios.lean`, y las soluciones, en [F-soluciones-18.md](F-soluciones-18.md) y en `codigo/Cap18_Soluciones.lean`. Las plantillas repiten las definiciones del capítulo que hacen falta. Sustituye cada `sorry` por un término. Puedes usar `rfl`, `▸`, `Eq.subst`, `Eq.symm`, `Eq.trans`, `congrArg`, `congrFun`, `calc`, `nomatch` y los teoremas `zero_add`, `succ_add` y `add_comm` del capítulo, y ningún otro teorema de la biblioteca salvo que el enunciado lo indique.

**Ejercicio 18.1 (★).** ¿Qué cálculo? De estas diez igualdades, `rfl` demuestra siete. Clasifícalas *antes* de probar y, para las que salen, di qué pasos (δ, β, ι, η, ζ, irrelevancia) intervienen. En la plantilla, las tres que no salen deben quedar comentadas al terminar.

```lean
def twice (f : Nat → Nat) (n : Nat) : Nat := f (f n)

example : twice (· + 3) 4 = 10 := sorry

example (f : Nat → Nat) : twice f = fun n => f (f n) := sorry

example (n : Nat) : n + 2 = (n + 1) + 1 := sorry

example (n : Nat) : 2 + n = (1 + n) + 1 := sorry

example (xs : List Nat) : ([] ++ xs).length = xs.length := sorry

example (xs : List Nat) : (xs ++ []).length = xs.length := sorry

example (p : Nat × Nat) : (p.1, p.2).1 = p.1 := sorry

example (b : Bool) : (if b then 1 else 1) = 1 := sorry

example (h1 h2 : 2 + 2 = 4) : h1 = h2 := sorry

example (s : Unit → Nat) : (fun u => s u) = s := sorry
```

**Ejercicio 18.2 (★).** Usar una igualdad. Demuestra cada enunciado dos veces: con `▸`, y con `Eq.subst` dando el `motive`.

```lean
example (a b : Nat) (h : a = b) (ha : a * 2 = 10) : b * 2 = 10 := sorry

example (xs ys : List Nat) (h : xs = ys) (hx : xs.length = 3) : ys.length = 3 := sorry

example (p q : Nat → Prop) (a b : Nat) (h : a = b) (hp : p a) (hq : q b) : p b ∧ q a := sorry

example (f : Nat → Nat) (a : Nat) (h : f a = a) : f (f a) = a := sorry
```

**Ejercicio 18.3 (★★).** Teoremas derivados. Demuéstralos sin `Eq.symm`, `Eq.trans`, `congrArg` ni `congrFun`: solo con `rfl` y la sustitución (`▸` o `Eq.subst`).

```lean
theorem eq_trans_left {α : Type} {a b c : α} (h1 : a = c) (h2 : b = c) : a = b :=
  sorry

theorem congr_fun {α β : Type} {f g : α → β} (h : f = g) (a : α) : f a = g a :=
  sorry

theorem congr_two {α β γ : Type} (f : α → β → γ) {a a' : α} {b b' : β}
    (h1 : a = a') (h2 : b = b') : f a b = f a' b' :=
  sorry
```

**Ejercicio 18.4 (★★).** Pruebas recursivas. El ejercicio 16.6 dejó tres igualdades que «necesitan recursión». Ya puedes con ellas, y con una más. Sigue el modelo de `zero_add`. En una de las cuatro, la alternativa recursiva es solo la llamada recursiva, sin `congrArg`: ¿en cuál, y por qué?

```lean
theorem one_add : ∀ n : Nat, 1 + n = n + 1 :=
  sorry

theorem zero_mul : ∀ n : Nat, 0 * n = 0 :=
  sorry

theorem append_nil {α : Type} : ∀ xs : List α, xs ++ [] = xs :=
  sorry

theorem map_id {α : Type} : ∀ xs : List α, xs.map (fun x => x) = xs :=
  sorry
```

Tendrás que cambiar `:= sorry` por alternativas con patrones.

**Ejercicio 18.5 (★★).** Distintos.

1. Demuestra `true_not_false` con un predicado discriminador propio y `Eq.subst`, sin `nomatch`.
2. Demuestra `cons_ne_nil` con `nomatch`.
3. Demuestra `ne_of_apply`: si una función separa dos valores, eran distintos.
4. Demuestra `cons_inj_head`, la inyectividad de `::` en su primer argumento. Necesitarás una función que extraiga la cabeza de una lista; como la lista podría estar vacía, dale un valor de reserva.

```lean
theorem true_not_false : true ≠ false :=
  sorry

theorem cons_ne_nil {α : Type} (x : α) (xs : List α) : x :: xs ≠ [] :=
  sorry

theorem ne_of_apply {α β : Type} (f : α → β) {a b : α} (h : f a ≠ f b) : a ≠ b :=
  sorry

theorem cons_inj_head {α : Type} {x y : α} {xs ys : List α}
    (h : x :: xs = y :: ys) : x = y :=
  sorry
```

**Ejercicio 18.6 (★★).** Cuentas con `calc`.

1. Demuestra `add_assoc` por recursión sobre el tercer argumento.
2. Demuestra `add_left_comm` con un `calc` de tres pasos, usando `add_assoc` y `add_comm`.
3. Demuestra `length_append` por recursión sobre la primera lista. Escribe la alternativa recursiva con `calc`.

```lean
theorem add_assoc : ∀ a b c : Nat, (a + b) + c = a + (b + c) :=
  sorry

theorem add_left_comm (a b c : Nat) : a + (b + c) = b + (a + c) :=
  sorry

theorem length_append {α : Type} :
    ∀ xs ys : List α, (xs ++ ys).length = xs.length + ys.length :=
  sorry
```

**Ejercicio 18.7 (★★).** `==` y `=`.

1. Para el tipo `Light`, con la instancia de `BEq` derivada, demuestra por casos que `==` es reflexiva.
2. Demuestra `beq_refl` para `Nat` por recursión. Antes, comprueba que `fun _ => rfl` no sirve, y explica por qué.
3. Define una instancia de `BEq` para `Parity` que sea reflexiva y simétrica, pero que declare «iguales» dos valores distintos, y demuestra que lo hace: `parity_beq` dice que `==` los da por iguales y `parity_ne` que no lo son.
4. Sin ejecutar nada: ¿qué responde `#eval [0.0 / 0.0].contains (0.0 / 0.0 : Float)`, sabiendo que `contains` compara con `==`? ¿Y es demostrable `(0.0 / 0.0 : Float) ≠ 0.0 / 0.0`?

```lean
inductive Light where
  | red | amber | green
  deriving BEq

theorem light_beq_refl : ∀ l : Light, (l == l) = true :=
  sorry

theorem beq_refl : ∀ n : Nat, (n == n) = true :=
  sorry

inductive Parity where
  | even | odd | alsoEven

instance : BEq Parity where
  beq := sorry

theorem parity_beq : (Parity.even == Parity.alsoEven) = true :=
  sorry

theorem parity_ne : Parity.even ≠ Parity.alsoEven :=
  sorry
```

**Ejercicio 18.8 (★★★).** Concatenar, ahora sí. El ejercicio 16.8 concatenaba un `Vec α n` y un `Vec α m` por recursión sobre el primero, y solo compilaba si el resultado se declaraba `Vec α (m + n)`, con las longitudes en el orden contrario al de los vectores. Con `Vec α (n + m)` daba dos errores, uno por alternativa. Escribe ahora esa versión. En cada alternativa, el tipo que sale de forma natural no es el pedido: di cuál sale, y conviértelo con `Vec.cast` y una igualdad del capítulo. Comprueba el resultado con `#eval`.

```lean
def Vec.append {α : Type} {n m : Nat} : Vec α n → Vec α m → Vec α (n + m) :=
  sorry
```

**Ejercicio 18.9 (★★★).** La igualdad de Leibniz. El ejercicio 16.9 definió `LeibnizEq a b` como «toda propiedad de `a` lo es de `b`». Demuestra que es equivalente a la igualdad de Lean. Después, responde: ¿en qué sentido es `Eq` «más fuerte» que `LeibnizEq`, si son equivalentes? Piensa en `Vec.cast`.

```lean
def LeibnizEq {α : Type} (a b : α) : Prop := ∀ p : α → Prop, p a → p b

theorem leibniz_iff_eq {α : Type} (a b : α) : LeibnizEq a b ↔ a = b :=
  sorry
```

## Resumen

- `a = b` es notación de `Eq a b`, una familia inductiva de proposiciones con un único constructor, `Eq.refl a : a = a`. `rfl` es ese constructor con el argumento implícito.
- `rfl` demuestra `2 + 2 = 4` porque el kernel, por la regla (Conv), identifica ese tipo con `4 = 4`. El constructor no calcula nada: todo el trabajo es de la comparación de tipos.
- Dos expresiones son iguales por definición cuando el kernel las identifica con los pasos δ (desplegar definiciones), β (aplicar funciones), ι (decidir un `match` ante un constructor), η (funciones y estructuras), ζ (`let`) y la irrelevancia de pruebas. Es un juicio del verificador, no una proposición.
- La igualdad proposicional, `a = b`, es un tipo y se demuestra. La definicional la implica, y no al revés: `0 + n = n` es demostrable y no es definicional. Y `rfl` no es `#eval`: hay funciones que se ejecutan y no se reducen.
- Una igualdad `h : a = b` se usa sustituyendo: `match h with | rfl => …`, `Eq.subst` con su `motive`, o `h ▸ e`, que calcula el `motive`. Por la eliminación de singleton, la sustitución vale también para datos: `Vec.cast` convierte un `Vec α n` en un `Vec α m`, y al ejecutar no hace nada.
- La simetría (`Eq.symm`, `h.symm`), la transitividad (`Eq.trans`) y la congruencia (`congrArg`, `congrFun`) son teoremas que se derivan de la sustitución.
- Una igualdad que el cálculo no alcanza se demuestra con una función recursiva: `zero_add` prueba `0 + n = n` con un caso para `0` y otro para `n + 1` que usa la llamada recursiva. Eso es una demostración por inducción.
- `a ≠ b` es `a = b → False`. Se demuestra con un predicado que distinga `a` de `b`, o con `nomatch` cuando los constructores difieren. Los constructores son inyectivos, por congruencia.
- `==` es una función hacia `Bool` que cada instancia de `BEq` define como quiere; `=` es una proposición, la misma para todos los tipos. Pueden discrepar (`NaN`, instancias arbitrarias), y hay tipos, como las funciones, que solo tienen `=`.
- `calc` escribe una cadena de igualdades con una prueba por paso, y equivale a encadenar `Eq.trans`. Con recursión, congruencia y `calc` se demuestra `add_comm`.

## Conceptos introducidos

- `Eq`, `Eq.refl`; la igualdad como familia inductiva con parámetros `α`, `a` e índice `b`; `MyEq`; reglas $({=}\text{I})$ y $({=}\text{E})$; `rfl` como `Eq.refl` con argumento implícito; `rfl` = constructor + (Conv) (secciones 18.1 y 18.2)
- Igualdad definicional (convertibilidad), $\equiv$; pasos δ, β, ι, η (de funciones y de estructuras), ζ, irrelevancia de pruebas; igualdad proposicional; por qué son dos nociones; `rfl` no es `#eval` (`termination_by`, `Float`) (sección 18.3)
- Eliminación de `Eq` con `match h with | rfl => …`; `Eq.subst`, `motive`; argumento por nombre `(motive := …)`; `▸` (se teclea `\t`); `Vec.cast`; la igualdad como caso de eliminación de singleton; una prueba de igualdad no cuesta nada al ejecutar (sección 18.4)
- `eq_symm`, `eq_trans`, `eq_congr` derivados de la sustitución; `Eq.symm`, `.symm`, `Eq.trans`, `.trans`, `congrArg`, `congrFun`; relación de equivalencia, congruencia; tabla lógica/programa de la igualdad (sección 18.5)
- Prueba recursiva; demostración por inducción como función recursiva estructural; `zero_add`, `succ_add`; `Nat.zero_add`, `Nat.succ_add`; el sentido de la igualdad en `▸` (sección 18.6)
- `≠`, `Ne` (se teclea `\ne`); predicado discriminador, `AtZero`; `zero_ne_one`, `succ_ne_zero`; `nomatch` sobre una igualdad imposible; inyectividad de los constructores, `pred`, `succ_inj`; `ne_symm` (sección 18.7)
- `=` frente a `==`: tabla; `Coupon`; `NaN`; funciones sin `BEq`; `(a == b) = true`; `eq_of_beq` y `LawfulBEq`, solo nombrados (sección 18.7)
- `calc` en modo término; `add_comm`; `Nat.add_comm`; `HEq`, `funext` y `propext`, solo nombrados (sección 18.8)
