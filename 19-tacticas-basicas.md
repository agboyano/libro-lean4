# Capítulo 19. Del término a la táctica

> **Dónde estamos.** Empieza la Parte IV, *Tácticas* (capítulos 19 a 21). No añade nada a la lógica: las tres condiciones del mapa de la [introducción](00-introduccion.md) ya están cubiertas. Añade comodidad. Una táctica es un programa que escribe por ti el término de prueba, y el kernel comprueba ese término como cualquier otro. Al terminarla sabrás demostrar paso a paso, reescribir con igualdades y dejar a la automatización lo rutinario, sabiendo qué término hay debajo.

## Objetivos de aprendizaje

Al terminar este capítulo sabrás:

- leer un estado de prueba, con sus metas y sus hipótesis, y seguir en el Infoview cómo lo transforma cada táctica;
- demostrar con `intro`, `exact`, `apply`, `assumption`, `constructor`, `cases`, `obtain`, `rcases`, `left`, `right`, `exfalso`, `contradiction` y `exists` los enunciados que en la Parte III escribiste como términos;
- decir, para cada una de esas tácticas, qué término construye;
- ver el término que ha producido un guion de tácticas con `#print` y con `show_term`, y explicar por qué un error en una táctica no puede dar por bueno un teorema falso;
- mezclar términos y tácticas en una misma prueba, y dejar huecos con `sorry` sabiendo qué rastro dejan.

## Prerrequisitos

Del registro de conceptos, este capítulo usa:

- del [capítulo 2](02-deduccion-natural.md): los juicios $\Gamma \vdash A$ y la lectura de una derivación de abajo arriba;
- del [capítulo 6](06-instalacion-y-entorno.md): el Infoview (6.3);
- del [capítulo 7](07-expresiones-y-funciones.md): el carácter `·` y cómo se teclea (7.5; aquí tendrá otro uso) y `sorry` (7.9);
- del [capítulo 14](14-conectivas-en-lean.md): las conectivas y sus términos, los ejemplos con nombre de `namespace CH`, `distribute`, `disjunctive_syllogism`, `not_not_excluded_middle`, y el `absurd` del núcleo;
- del [capítulo 15](15-universos.md): la irrelevancia de pruebas (15.4), el kernel y el elaborador (15.8);
- del [capítulo 16](16-funciones-dependientes.md): `∀`, predicados, `add_zero_all`, `all_imp`;
- del [capítulo 17](17-pares-dependientes.md): `∃`, `square_49`, `ex_and`, `ex_not`, `not_ex_iff`, y la restricción de eliminación (17.5);
- del [capítulo 18](18-igualdad.md): `Eq.refl`, `motive`, y `rfl` como término.

El código está en `codigo/Cap19.lean`, comprobado con la toolchain `leanprover/lean4:v4.36.0`; el archivo no importa nada. Este es el primer capítulo en el que conviene de verdad tener el editor abierto: las tácticas se entienden viendo cambiar el Infoview.

## Motivación: una prueba que no se deja escribir de un tirón

Este término es del capítulo 14. Demuestra que el tercero excluido no es refutable:

```lean
example {A : Prop} : ¬¬(A ∨ ¬A) :=
  fun k => k (Or.inr (fun a => k (Or.inl a)))
```

Léelo y pregúntate cómo se escribe algo así. Nadie lo teclea de izquierda a derecha. Se empieza por fuera, `fun k => …`, se mira qué falta, se decide usar `k`, se mira qué pide `k`, se elige un lado de la disyunción, y así hasta que no queda nada. El término final no conserva ese proceso: es el resultado, con los paréntesis ya cerrados. Para escribirlo hay que llevar en la cabeza, en cada momento, qué hipótesis hay disponibles y qué falta por probar.

Esa contabilidad es mecánica, y Lean la sabe llevar:

> ¿Se puede construir una prueba paso a paso, diciendo en cada momento solo el movimiento siguiente, y que sea Lean quien lleve la cuenta de lo que hay y lo que falta?

Sí. Los movimientos se llaman *tácticas*. Lo que este capítulo quiere dejar claro, antes que el catálogo, es qué son: órdenes que construyen, pieza a pieza, un término como los de la Parte III. Con tácticas no cambia la lógica ni lo que cuenta como prueba, y tampoco quién la comprueba; lo que cambia es la manera de escribirla. Por eso cada táctica se presentará al lado del término que ya conoces.

## 19.1 El estado de prueba: metas e hipótesis

### `by`

Empecemos por el primer ejemplo del libro, `swap`. Como término era `fun p => ⟨p.2, p.1⟩`. Con tácticas:

```lean
namespace CH

theorem swap {A B : Prop} : A ∧ B → B ∧ A := by
  intro p
  constructor
  · exact p.2
  · exact p.1

end CH
```

La palabra `by` ocupa el lugar donde iría el término. Le dice a Lean: «el término no te lo doy; te doy instrucciones para construirlo». Lo que sigue a `by`, sangrado, es una lista de tácticas, una por línea, que se ejecutan en orden. A esa lista la llamaremos *guion*.

Escribe el teorema en el editor y pon el cursor al final de la línea del `by`, antes de la primera táctica. El Infoview muestra esto (debajo de un encabezado `1 goal`):

```text
A B : Prop
⊢ A ∧ B → B ∧ A
```

Es un *estado de prueba*. Se lee como los juicios $\Gamma \vdash A$ del capítulo 2, y el símbolo `⊢` es el mismo. Encima están las *hipótesis*: las variables y las pruebas de las que se dispone, cada una con su nombre y su tipo. Debajo, tras el `⊢`, la *meta* (goal): la proposición de la que falta dar una prueba.

> **Definición (Estado de prueba, meta, táctica).** Un *estado de prueba* es una lista de *metas*. Cada meta consta de un contexto de hipótesis y de una proposición por demostrar (en general, un tipo del que falta un habitante; aquí serán casi siempre proposiciones), y representa un hueco en el término que se está construyendo: un lugar donde falta un término de ese tipo, que puede usar esas hipótesis. Una *táctica* (tactic) es una orden que rellena parcialmente el hueco de una meta y la sustituye por cero o más metas nuevas, que son los huecos que quedan. La prueba termina cuando no queda ninguna meta.

Ahora baja el cursor línea a línea.

Tras `intro p`:

```text
A B : Prop
p : A ∧ B
⊢ B ∧ A
```

La meta era una implicación. `intro p` ha pasado su antecedente a las hipótesis, con el nombre `p`, y ha dejado como meta el consecuente. Es la regla $(\to\text{I})$ leída de abajo arriba: para probar $A \to B$, supón $A$ y prueba $B$. En el término, `intro p` ha escrito `fun p => ☐`, y la meta nueva es el hueco `☐`. (El cuadrado no es sintaxis de Lean: lo usaremos en el texto para señalar el lugar del término que una meta deja por rellenar.)

Tras `constructor`:

```text
case left
A B : Prop
p : A ∧ B
⊢ B

case right
A B : Prop
p : A ∧ B
⊢ A
```

Ahora hay dos metas. La meta era una conjunción, y `constructor` ha aplicado su constructor, `And.intro`, que necesita dos pruebas: en el término ha escrito `⟨☐, ☐⟩`, y cada hueco es una meta. Las dos comparten las hipótesis. Lean las etiqueta con el nombre del campo que rellenan, `left` y `right`.

Las dos líneas siguientes empiezan por un punto centrado, `·` (se teclea `\.`). El punto *focaliza*: lo que va detrás se ocupa de la primera meta pendiente, y solo de ella. Con el cursor detrás del primer punto se ve una sola meta:

```text
case left
A B : Prop
p : A ∧ B
⊢ B
```

`exact p.2` la cierra: `exact e` dice «el término que falta es exactamente `e`», y Lean comprueba que `e` tiene el tipo de la meta. El segundo punto hace lo mismo con la otra. No queda ninguna meta, y el Infoview lo dice: `No goals`.

Lo que acabas de ver es la tabla de la sección 4.1, fila por fila: `intro p` es su paso 1, `constructor` el 2, y los dos `exact`, el 3 y el 4. El estado de prueba es la lista de los huecos de aquella tabla, cada uno con su contexto, y es lo mismo que Lean respondía en la sección 14.10 a un `_` puesto en mitad de un término. Las tácticas no traen una manera nueva de demostrar. Son órdenes para la que ya había.

El término que ha quedado al rellenar todos los huecos es el de siempre:

```lean
#print CH.swap
```

```text
theorem CH.swap : ∀ {A B : Prop}, A ∧ B → B ∧ A :=
fun {A B} p => ⟨p.right, p.left⟩
```

### Si quedan metas

Un guion que se acaba antes de tiempo deja huecos, y Lean los enumera:

```lean
example {A B : Prop} : A ∧ B → B ∧ A := by
  intro p
  constructor
  exact p.2
```

```text
Pruebas.lean:1:40: error: unsolved goals
case right
A B : Prop
p : A ∧ B
⊢ A
```

«Unsolved goals» es el error más frecuente de este capítulo, y el más útil: el mensaje es el estado de prueba en el punto donde te quedaste. En este ejemplo, además, no hay puntos de foco: `exact p.2` ha actuado sobre la primera meta, que es lo que hace casi toda táctica por omisión. Los puntos no son obligatorios, pero los usaremos siempre que haya más de una meta. Hacen visible la estructura de la prueba, y Lean protesta si la parte focalizada no cierra su meta, de modo que el error aparece donde está el problema y no veinte líneas más abajo.

> **Advertencia (el sangrado cuenta).** Las tácticas de un mismo bloque deben empezar en la misma columna, y las que siguen a un `·`, alineadas con la primera de ese punto. Si una táctica empieza en la primera columna, Lean da la prueba por terminada en la línea anterior y toma esa línea por una orden nueva: el error es un «unsolved goals» en la cabecera seguido de un `unexpected identifier; expected command`.

### Hipótesis delante de los dos puntos

En `swap`, la hipótesis `A ∧ B` estaba a la derecha de los dos puntos, y hubo que introducirla. Si se declara a la izquierda, como parámetro, ya está en el contexto cuando empieza el guion. La sección 14.1 lo dijo de los términos: la cabecera de un teorema es un juicio, y sus parámetros son el contexto. Con tácticas se ve en el Infoview, y elegir una forma u otra es cuestión de comodidad.

## 19.2 `intro`, `exact`, `apply`, `assumption`

### `intro` y `exact`

Ya las has visto. `intro` admite varios nombres de una vez, y un guion bajo para la hipótesis que no se va a usar:

```lean
example (A B : Prop) : A → B → A := by
  intro a
  intro b
  exact a

example (A B : Prop) : A → B → A := by
  intro a _
  exact a
```

En el primero, tras `intro a` la meta es `B → A`, y tras `intro b`, `A`:

```text
A B : Prop
a : A
b : B
⊢ A
```

`exact a` cierra la meta con la hipótesis `a`. El argumento de `exact` puede ser cualquier término, no solo un nombre: todo lo que aprendiste en la Parte III se puede escribir detrás de un `exact`.

### `apply`: razonar hacia atrás

```lean
namespace CH

theorem modus_ponens {A B : Prop} (f : A → B) (a : A) : B := by
  apply f
  exact a
```

El estado inicial tiene ya las dos hipótesis, y la meta es `B`:

```text
A B : Prop
f : A → B
a : A
⊢ B
```

`apply f` dice: «para llegar a `B`, voy a usar `f`». Como `f : A → B` concluye `B`, que es la meta, Lean acepta y pregunta por lo que `f` necesita:

```text
A B : Prop
f : A → B
a : A
⊢ A
```

La meta ha pasado de `B` a `A`. En el término, `apply f` ha escrito `f ☐`. Es la regla $(\to\text{E})$ leída de abajo arriba: para probar $B$ con una prueba de $A \to B$, basta probar $A$.

> **Nuevo concepto (Razonamiento hacia atrás).** `apply h` busca que la *conclusión* de `h` coincida con la meta, y la sustituye por las *premisas* de `h`, una meta por cada una. La prueba avanza desde lo que se quiere hacia lo que se tiene. Es el sentido en que se construye una derivación en el papel, de la raíz a las hojas, y el contrario al de la evaluación del término. El sentido opuesto, que parte de las hipótesis y les añade consecuencias, es el razonamiento hacia delante, y su táctica llegará en la sección 20.4.

Con `compose` se encadenan dos pasos hacia atrás:

```lean
theorem compose {A B C : Prop} (f : A → B) (g : B → C) : A → C := by
  intro a
  apply g
  apply f
  exact a

end CH
```

Tras `intro a` la meta es `C`; tras `apply g`, `B`; tras `apply f`, `A`, que es la hipótesis `a`. El término construido es `fun a => g (f a)`, y fíjate en el orden: las tácticas han escrito primero `g` y después `f`, de fuera hacia dentro. Nada impide dar el término de una vez cuando se ve entero:

```lean
example {A B C : Prop} (f : A → B) (g : B → C) : A → C := by
  intro a
  exact g (f a)
```

`exact h` y `apply h` coinciden cuando `h` no necesita nada más. La diferencia es que `exact` exige cerrar la meta, y `apply` puede dejar premisas pendientes.

Si la conclusión de lo que se aplica no es la meta, `apply` falla, y el mensaje dice qué ha intentado casar con qué:

```lean
example (A B : Prop) (f : A → B) (b : B) : A := by
  apply f
```

```text
Pruebas.lean:2:2: error: Tactic `apply` failed: could not unify the conclusion of `f`
  B
with the goal
  A

Note: The full type of `f` is
  A → B

A B : Prop
f : A → B
b : B
⊢ A
```

Es el error de quien usa una implicación al revés: `f` sirve para obtener `B`, no para obtener `A`. («Unify», unificar, es encontrar valores para las incógnitas que hagan coincidir dos expresiones; aquí no había incógnitas y las expresiones eran distintas.)

### `assumption`

Cuando la meta es literalmente una de las hipótesis, no hace falta nombrarla:

```lean
example {A B C : Prop} (f : A → B) (g : B → C) : A → C := by
  intro a
  apply g
  apply f
  assumption
```

`assumption` recorre el contexto buscando una hipótesis cuyo tipo sea la meta, y la usa. Es la regla (Hip) del capítulo 2. Si no la hay:

```lean
example (A B : Prop) (a : A) : B := by
  assumption
```

```text
Pruebas.lean:2:2: error: Tactic `assumption` failed

A B : Prop
a : A
⊢ B
```

`assumption` no razona: no aplica implicaciones ni desmonta conjunciones. Solo mira.

| Término | Táctica | Efecto sobre la meta |
|---|---|---|
| `fun a => ☐` | `intro a` | de `A → B` a `B`, con `a : A` entre las hipótesis |
| `e` | `exact e` | la cierra, si `e` tiene su tipo |
| `f ☐` | `apply f` | de `B` a `A`, si `f : A → B` |
| una variable del contexto | `assumption` | la cierra, si alguna hipótesis tiene su tipo |

## 19.3 `constructor`, `·`; `And` e `Iff`

### Construir una conjunción

`constructor` sirve cuando la meta es un tipo inductivo: aplica su constructor y deja una meta por cada argumento que falte. Para `And`:

```lean
example (A B : Prop) (a : A) (b : B) : A ∧ B := by
  constructor
  · exact a
  · exact b
```

Es $(\land\text{I})$ hacia atrás. Las etiquetas `left` y `right` que viste en el Infoview permiten también elegir las metas por su nombre y en el orden que se quiera, con `case`:

```lean
example (A B : Prop) (a : A) (b : B) : A ∧ B := by
  constructor
  case right => exact b
  case left => exact a
```

Cuando todas las metas que deja una táctica se cierran igual, el combinador `<;>` evita repetirse. `t1 <;> t2` ejecuta `t1` y después `t2` sobre *cada una* de las metas que `t1` haya producido:

```lean
example (A B : Prop) (a : A) (b : B) : A ∧ B := by
  constructor <;> assumption
```

`constructor` no es una táctica especial de la conjunción. Es `apply` con el constructor del tipo de la meta, y puede escribirse así:

```lean
example (A B : Prop) (a : A) (b : B) : A ∧ B := by
  apply And.intro
  · exact a
  · exact b
```

`And.intro : a → b → a ∧ b` tiene dos premisas, y `apply` deja dos metas.

### `Iff`

`↔` es una estructura con dos campos, `mp` y `mpr` (sección 14.7). `constructor` deja una meta por cada implicación:

```lean
namespace CH

theorem curry_iff {A B C : Prop} : (A ∧ B → C) ↔ (A → B → C) := by
  constructor
  · intro f a b
    apply f
    constructor
    · exact a
    · exact b
  · intro g p
    apply g
    · exact p.1
    · exact p.2

end CH
```

Tras el primer `constructor`:

```text
case mp
A B C : Prop
⊢ (A ∧ B → C) → A → B → C

case mpr
A B C : Prop
⊢ (A → B → C) → A ∧ B → C
```

Cada punto abre una prueba completa de una implicación, con sus propias hipótesis: lo que se introduce dentro de un punto no existe en el otro. En la primera mitad, tras `intro f a b` y `apply f`, la meta es `A ∧ B`, y un segundo `constructor`, con sus dos puntos anidados, la resuelve. En la segunda, `apply g` con `g : A → B → C` deja dos metas, una por premisa:

```text
case mpr.a
A B C : Prop
g : A → B → C
p : A ∧ B
⊢ A

case mpr.a
A B C : Prop
g : A → B → C
p : A ∧ B
⊢ B
```

Las dos metas llevan la misma etiqueta, `mpr.a`. `apply` nombra cada meta por el parámetro de `g` que rellena, y los de una flecha `A → B → C` no tienen nombre propio: Lean pone `a` a los dos. Aquí `case` no serviría para elegir, y por eso se usan puntos.

La proposición `True` tiene un constructor sin argumentos, y `constructor` la cierra sin dejar metas. La táctica `trivial` hace lo mismo y prueba además otras cosas inmediatas:

```lean
example : True := by
  constructor

example : True := by
  trivial
```

## 19.4 `cases … with`, `rcases`, `obtain`; `left`, `right`

### Elegir un lado

Una disyunción tiene dos constructores, y `constructor` no sabría cuál escoger (tomaría el primero, `Or.inl`, y en esta versión avisa de que el otro también servía). Hay que decirlo:

```lean
example (A B : Prop) (a : A) : A ∨ B := by
  left
  exact a

example (A B : Prop) (b : B) : A ∨ B := by
  right
  exact b
```

`left` es `apply Or.inl`, y cambia la meta `A ∨ B` por `A`; `right` es `apply Or.inr`. Son $(\lor\text{I}_1)$ y $(\lor\text{I}_2)$. No tienen que ver con las etiquetas `left` y `right` que `constructor` pone a las metas de una conjunción (sección 19.3): aquellas son los nombres de los campos de `And`; estas son tácticas, y eligen un constructor de `Or`.

Son también las primeras tácticas del capítulo con las que hay algo que elegir, y por tanto algo en que equivocarse. La sección 19.7 vuelve sobre ello.

### Usar una disyunción: `cases`

Hasta aquí las hipótesis se han usado enteras: con `exact`, con `assumption` o con `apply`, que es $(\to\text{E})$. Para *desmontar* una hipótesis cuyo tipo es inductivo, como una disyunción o una conjunción, hace falta otra táctica, `cases`, que es el `match` de las pruebas.

```lean
namespace CH

theorem or_swap {A B : Prop} : A ∨ B → B ∨ A := by
  intro s
  cases s with
  | inl a =>
    right
    exact a
  | inr b =>
    left
    exact b

end CH
```

Antes del `cases`, el estado es:

```text
A B : Prop
s : A ∨ B
⊢ B ∨ A
```

`cases s with` abre una alternativa por cada constructor del tipo de `s`. La sintaxis se parece a la de `match`, con una diferencia: detrás de la barra va el nombre del constructor *sin* el tipo delante, `inl` y no `Or.inl`, seguido de los nombres que se quieren dar a sus argumentos. Dentro de la primera alternativa:

```text
case inl
A B : Prop
a : A
⊢ B ∨ A
```

La hipótesis `s` ha desaparecido, y en su lugar está lo que contenía: una prueba `a : A`. La meta es la misma. En la otra alternativa hay `b : B`. Es $(\lor\text{E})$: si de $A$ se sigue la meta y de $B$ también, de $A \lor B$ se sigue.

Como `match`, `cases` exige todas las alternativas:

```lean
example {A B : Prop} : A ∨ B → B ∨ A := by
  intro s
  cases s with
  | inl a =>
    right
    exact a
```

```text
Pruebas.lean:3:2: error: Alternative `inr` has not been provided
```

`cases` sirve para cualquier tipo inductivo. Con una conjunción hay una sola alternativa, la del constructor `And.intro`, con dos argumentos:

```lean
example {A B : Prop} : A ∧ B → B ∧ A := by
  intro p
  cases p with
  | intro a b =>
    constructor
    · exact b
    · exact a
```

```text
case intro
A B : Prop
a : A
b : B
⊢ B ∧ A
```

En lugar de usar `p.1` y `p.2`, se ha desmontado `p` en sus dos componentes.

> **Advertencia (`cases` sin `with`: nombres inaccesibles).** Se puede escribir `cases s` a secas, y tratar las metas resultantes con puntos:
>
> ```lean
> example {A B : Prop} : A ∨ B → B ∨ A := by
>   intro s
>   cases s
>   · right
>     assumption
>   · left
>     assumption
> ```
>
> Lean elige entonces los nombres de las hipótesis nuevas, y los marca con una cruz:
>
> ```text
> case inl
> A B : Prop
> h✝ : A
> ⊢ B ∨ A
>
> case inr
> A B : Prop
> h✝ : B
> ⊢ B ∨ A
> ```
>
> Un nombre con cruz, como `h✝`, es *inaccesible*: está en el contexto, y `assumption` lo encuentra, pero no puedes escribirlo. Si tecleas `exact h✝` o `exact h`, Lean no lo reconoce. Es deliberado: un guion que dependiera de nombres elegidos por Lean se rompería al cambiar de versión. Si vas a mencionar una hipótesis, dale tú el nombre.

### `obtain` y `rcases`: patrones

Escribir `cases p with | intro a b => …` para desmontar una conjunción es pesado. `obtain` hace lo mismo con la sintaxis del constructor anónimo:

```lean
example {A B : Prop} : A ∧ B → B ∧ A := by
  intro p
  obtain ⟨a, b⟩ := p
  constructor
  · exact b
  · exact a
```

Tras el `obtain`, las hipótesis son `a : A` y `b : B`, y no hay cambio de sangrado: como solo hay una alternativa, la prueba sigue en línea recta. Es el `let ⟨a, b⟩ := p` de la sección 17.1.

El patrón de `obtain` admite también alternativas, separadas por una barra, para los tipos con varios constructores. Entonces sí quedan varias metas:

```lean
example {A B : Prop} : A ∨ B → B ∨ A := by
  intro s
  obtain a | b := s
  · right
    exact a
  · left
    exact b
```

Y los patrones se anidan. `rcases` es la misma táctica con otra sintaxis, `rcases h with patrón`; la «r» es de *recursivo*, porque el patrón puede desmontar varios niveles de una vez:

```lean
example (A B C : Prop) (h : (A ∧ B) ∨ C) : B ∨ C := by
  rcases h with ⟨_, b⟩ | c
  · left
    exact b
  · right
    exact c
```

El patrón `⟨_, b⟩ | c` dice: `h` es una disyunción; si viene por la izquierda, es un par cuya segunda componente llamaré `b` (la primera no me interesa); si viene por la derecha, la llamaré `c`. Quedan dos metas, con `b : B` en una y `c : C` en la otra. Los paréntesis agrupan: para una hipótesis `(A ∨ B) ∨ C` el patrón es `(a | b) | c`; sin ellos, `a | b | c` se lee como `a | (b | c)`.

Por último, el patrón puede ir directamente en el `intro`, como en `fun ⟨a, b⟩ => …` (sección 14.10):

```lean
example {A B : Prop} : A ∧ B → B ∧ A := by
  intro ⟨a, b⟩
  constructor
  · exact b
  · exact a
```

### Ejemplo: `distribute`

La sección 14.10 demostró la distributividad con `have` y `show` para que el término se pudiera leer. Con tácticas, la estructura está en el guion:

```lean
namespace CH

theorem distribute {A B C : Prop} : A ∧ (B ∨ C) → (A ∧ B) ∨ (A ∧ C) := by
  intro ⟨a, s⟩
  cases s with
  | inl b =>
    left
    constructor
    · exact a
    · exact b
  | inr c =>
    right
    constructor
    · exact a
    · exact c

end CH
```

Tras la primera línea, el estado es:

```text
A B C : Prop
a : A
s : B ∨ C
⊢ A ∧ B ∨ A ∧ C
```

No se sabe aún qué lado de la meta elegir: depende de `s`. Por eso el `cases` va antes que el `left` o el `right`. En la alternativa `inl`, con `b : B` en la mano, se elige la izquierda, y la meta pasa a ser `A ∧ B`. El orden de los pasos es una decisión de la prueba, y un error típico es elegir lado demasiado pronto.

| Término | Táctica |
|---|---|
| `⟨☐, ☐⟩`, `And.intro ☐ ☐`, `Iff.intro ☐ ☐` | `constructor` |
| `Or.inl ☐`, `Or.inr ☐` | `left`, `right` |
| `match s with \| Or.inl a => ☐ \| Or.inr b => ☐` | `cases s with \| inl a => … \| inr b => …` |
| `let ⟨a, b⟩ := p; ☐` | `obtain ⟨a, b⟩ := p` |
| `fun ⟨a, b⟩ => ☐` | `intro ⟨a, b⟩` |

## 19.5 `exfalso`, `contradiction`; negación

### La negación es una implicación

`¬A` es `A → False` (sección 14.6), y las tácticas la tratan como tal. Para *probar* una negación, `intro`:

```lean
namespace CH

theorem contrapositive {A B : Prop} (f : A → B) (notB : ¬B) : ¬A := by
  intro a
  apply notB
  apply f
  exact a
```

La meta inicial es `¬A`. Tras `intro a`:

```text
A B : Prop
f : A → B
notB : ¬B
a : A
⊢ False
```

Se ha supuesto `A` y hay que llegar a una contradicción. Para *usar* una negación, `apply`: como `notB : B → False` concluye `False`, que es la meta, `apply notB` la cambia por `B`. El resto es `compose`, como ya observó el capítulo 14.

### Cuando hay una contradicción a la vista

```lean
theorem absurd {A : Prop} : False → A := by
  intro h
  contradiction

end CH
```

`contradiction` cierra cualquier meta si entre las hipótesis hay algo imposible de forma evidente; entre otras cosas, una prueba de `False`, o una proposición junto con su negación. Es *ex falso quodlibet*. Como `False` no tiene constructores, un `cases` sobre él también cierra la meta: abre cero alternativas.

```lean
example {A : Prop} : False → A := by
  intro h
  cases h
```

El segundo caso, una hipótesis y su negación:

```lean
example {A B : Prop} (a : A) (notA : ¬A) : B := by
  exfalso
  apply notA
  exact a

example {A B : Prop} (a : A) (notA : ¬A) : B := by
  contradiction
```

La primera versión lo hace a mano. `exfalso` cambia la meta, sea la que sea, por `False`:

```text
A B : Prop
a : A
notA : ¬A
⊢ False
```

Es `apply False.elim`: «voy a probar esto demostrando que la situación es imposible». A partir de ahí, `apply notA` y `exact a`. La segunda versión deja que `contradiction` encuentre la pareja.

Con esto, el silogismo disyuntivo de la sección 14.6:

```lean
namespace CH

theorem disjunctive_syllogism {A B : Prop} (s : A ∨ B) (notA : ¬A) : B := by
  cases s with
  | inl a => contradiction
  | inr b => exact b
```

Cuando una alternativa se resuelve con una sola táctica, puede ir en la misma línea que la flecha.

### La prueba de la motivación

```lean
theorem not_not_excluded_middle {A : Prop} : ¬¬(A ∨ ¬A) := by
  intro k
  apply k
  right
  intro a
  apply k
  left
  exact a

end CH
```

Síguela en el Infoview. Tras `intro k`, hay `k : ¬(A ∨ ¬A)` y la meta es `False`. Solo `k` concluye `False`, así que `apply k`, y la meta es `A ∨ ¬A`:

```text
A : Prop
k : ¬(A ∨ ¬A)
⊢ A ∨ ¬A
```

No tenemos ninguna prueba de `A`, así que la izquierda está cerrada. `right`, y la meta es `¬A`; `intro a`:

```text
A : Prop
k : ¬(A ∨ ¬A)
a : A
⊢ False
```

Otra vez `False`, pero el contexto ha cambiado: ahora hay un `a : A`. Segundo `apply k`, y esta vez `left` sí es posible. Cada línea del guion responde a una pregunta que el estado planteaba, y esa es la diferencia con escribir el término: aquí nunca hubo que tener la prueba entera en la cabeza.

| Término | Táctica |
|---|---|
| `fun a => ☐` con meta `¬A` | `intro a` |
| `notA ☐` con meta `False` | `apply notA` |
| `False.elim ☐` | `exfalso` |
| `False.elim (notA a)`, `False.elim h` (o equivalentes; véase 19.8) | `contradiction` |

## 19.6 `∀` y `∃` con tácticas

### `∀`: `intro` y `apply`

Un `∀` es un tipo función (sección 16.4), y no necesita tácticas nuevas. Para probarlo, `intro`; para usarlo, `apply` o la aplicación a un argumento.

```lean
theorem add_zero_all : ∀ n : Nat, n + 0 = n := by
  intro n
  exact rfl
```

```text
n : Nat
⊢ n + 0 = n
```

`intro n` introduce un número cualquiera, como antes introducía una hipótesis: es $(\forall\text{I})$, y para Lean es la misma operación, escribir un `fun`. La meta que queda se cierra con el término `rfl` de siempre.

```lean
theorem all_imp {α : Type} {p q : α → Prop} :
    (∀ x, p x → q x) → (∀ x, p x) → ∀ x, q x := by
  intro hpq hp x
  apply hpq
  apply hp
```

Tras los tres `intro`:

```text
α : Type
p q : α → Prop
hpq : ∀ (x : α), p x → q x
hp : ∀ (x : α), p x
x : α
⊢ q x
```

`apply hpq` merece atención. La conclusión de `hpq` es `q x` para un `x` *por determinar*; la meta es `q x` para nuestro `x`. Lean casa una con otra, deduce que hay que instanciar `hpq` en `x`, y deja como meta su premisa, `p x`. No hemos escrito el argumento: `apply` lo ha averiguado unificando, como hace el elaborador con los argumentos implícitos. El término equivalente los lleva todos:

```lean
example {α : Type} {p q : α → Prop} :
    (∀ x, p x → q x) → (∀ x, p x) → ∀ x, q x := by
  intro hpq hp x
  exact hpq x (hp x)
```

### `∃`: `exists` y `obtain`

Para probar un existencial hay que dar el testigo:

```lean
theorem square_49 : ∃ n : Nat, n * n = 49 := by
  exists 7
```

`exists 7` aplica `Exists.intro` con el testigo `7`, y la meta pasa a ser `7 * 7 = 49`. Además, `exists` intenta cerrar lo que queda con `trivial`, y aquí lo consigue: por eso el guion tiene una línea. Paso a paso sería:

```lean
example : ∃ n : Nat, n * n = 49 := by
  apply Exists.intro 7
  exact rfl
```

Para usar un existencial, `obtain` con el patrón `⟨w, hw⟩`, que es el `match h with | ⟨w, hw⟩ => …` de la sección 17.3:

```lean
theorem ex_and {α : Type} {p q : α → Prop} :
    (∃ x, p x ∧ q x) → (∃ x, p x) ∧ (∃ x, q x) := by
  intro h
  obtain ⟨w, hp, hq⟩ := h
  constructor
  · exists w
  · exists w
```

Tras el `obtain`:

```text
α : Type
p q : α → Prop
w : α
hp : p w
hq : q w
⊢ (∃ x, p x) ∧ ∃ x, q x
```

El patrón ha desmontado dos niveles: el existencial, en un testigo `w` y una prueba, y esa prueba, que era una conjunción, en `hp` y `hq`. En cada mitad, `exists w` da el testigo y deja la meta `p w` (o `q w`). Quien la cierra es el `trivial` que `exists` prueba al final, porque `trivial` también busca la meta entre las hipótesis, como `assumption`. A mano sería `exact ⟨w, hp⟩`. Si añades un `exact hp` detrás de `exists w`, el error es `No goals to be solved`; y cuando `trivial` no basta, la meta queda abierta y hay que seguir.

Las dos cosas juntas, con el patrón en el `intro`:

```lean
theorem ex_not {α : Type} {p : α → Prop} : (∃ x, ¬p x) → ¬∀ x, p x := by
  intro ⟨w, hw⟩ hall
  apply hw
  apply hall

theorem not_ex_iff {α : Type} {p : α → Prop} : ¬(∃ x, p x) ↔ ∀ x, ¬p x := by
  constructor
  · intro h x hx
    apply h
    exists x
  · intro h ⟨w, hw⟩
    exact h w hw
```

En `ex_not`, el segundo `intro` introduce la hipótesis de la negación, `hall : ∀ x, p x`, y la meta es `False`. `apply hw` la cambia por `p w`, y `apply hall` la cierra instanciando en `w`.

En la primera mitad de `not_ex_iff`, `intro h x hx` introduce tres cosas distintas: la hipótesis `h : ¬∃ x, p x`, la variable `x` del `∀` y, como `¬p x` es `p x → False`, la prueba `hx : p x`. La meta queda en `False`, `apply h` la cambia por `∃ x, p x` y `exists x` la cierra con `hx`. En la segunda mitad, la meta `¬∃ x, p x` es una implicación, y el patrón `⟨w, hw⟩` desmonta su antecedente; `h w : ¬p w` aplicada a `hw` da `False`.

> **Advertencia (las tácticas no esquivan la restricción de eliminación).** `obtain` sobre un `∃` es un `match`, y está sujeto a lo que dijo la sección 17.5: solo vale si la meta es una proposición. Se pueden usar tácticas para definir datos, y entonces el intento de sacar el testigo falla igual que fallaba el término:
>
> ```lean
> def witness (h : ∃ n : Nat, n * n = 49) : Nat := by
>   obtain ⟨w, _⟩ := h
>   exact w
> ```
>
> ```text
> Pruebas.lean:2:9: error(nested.lean.propRecLargeElim): Tactic `cases` failed with a nested error:
> Tactic `induction` failed: recursor `Exists.casesOn` can only eliminate into `Prop`
>
> h : ∃ n, n * n = 49
> ⊢ Nat
> ```
>
> Es el mensaje del capítulo 17, que ya nombraba dos tácticas: `cases`, que ahora conoces, e `induction`, que es del capítulo 22. El estado que lo acompaña muestra el problema: la meta es `Nat`, un tipo de datos.

| Término | Táctica |
|---|---|
| `fun x => ☐` con meta `∀ x, p x` | `intro x` |
| `h x ☐` | `apply h` (el argumento `x` se deduce) |
| `⟨w, ☐⟩` con meta `∃ x, p x` | `exists w` |
| `match h with \| ⟨w, hw⟩ => ☐` | `obtain ⟨w, hw⟩ := h` |

## 19.7 Los ocho ejemplos, con tácticas

Los ejemplos con nombre que recorren el libro desde el capítulo 1 (ocho, si `curry` y `uncurry` cuentan como uno) han ido apareciendo por el camino. Reunidos, con los dos que faltaban:

```lean
namespace CH

theorem curry {A B C : Prop} : (A ∧ B → C) → (A → B → C) := by
  intro f a b
  apply f
  constructor
  · exact a
  · exact b

theorem uncurry {A B C : Prop} : (A → B → C) → (A ∧ B → C) := by
  intro g ⟨a, b⟩
  apply g
  · exact a
  · exact b

end CH
```

| Ejemplo | Enunciado | Guion | Sección |
|---|---|---|---|
| `modus_ponens` | `(A → B) → A → B` | `apply f`, `exact a` | 19.2 |
| `swap` | `A ∧ B → B ∧ A` | `intro p`, `constructor`, dos `exact` | 19.1 |
| `or_swap` | `A ∨ B → B ∨ A` | `intro s`, `cases s`, `right`/`left` | 19.4 |
| `absurd` | `False → A` | `intro h`, `contradiction` | 19.5 |
| `curry`, `uncurry` | `(A ∧ B → C) ↔ (A → B → C)` | `intro`, `apply`, `constructor` | 19.3, 19.7 |
| `compose` | `(A → B) → (B → C) → A → C` | `intro a`, `apply g`, `apply f`, `exact a` | 19.2 |
| `contrapositive` | `(A → B) → ¬B → ¬A` | `intro a`, `apply notB`, `apply f`, `exact a` | 19.5 |
| `excluded_middle` | `A ∨ ¬A` | no hay | abajo |

El octavo sigue sin prueba, y con tácticas se ve dónde se atasca mejor que con términos. La meta es `A ∨ ¬A`, sin hipótesis. Solo hay dos tácticas con alguna esperanza. Con `left`:

```text
A : Prop
⊢ A
```

Hay que probar `A`, una proposición arbitraria, sin saber nada. No hay movimiento posible. Con `right` y el `intro` que pide la negación:

```lean
theorem excluded_middle {A : Prop} : A ∨ ¬A := by
  right
  intro a
```

```text
Pruebas.lean:1:47: error: unsolved goals
A : Prop
a : A
⊢ False
```

Hay que probar `False` con una sola hipótesis, `a : A`, que no contradice nada. Tampoco hay movimiento. Las tácticas no añaden poder lógico: buscan un término, y la sección 14.8 explicó por qué, sin axiomas, no lo hay: con las once reglas está demostrado (sección 2.7); para el resto de Lean, afirmado sin demostración. Lo que añaden es que el callejón sin salida se ve en la pantalla.

En ese intento ha habido que probar dos caminos, y no por torpeza: `left` y `right` son *decisiones*, en el sentido de la sección 2.6. La distinción entre pasos reversibles y decisiones pasa tal cual a las tácticas:

| Reversibles | Decisiones |
|---|---|
| `intro` | `left`, `right`: qué lado |
| `constructor`, ante `∧` o `↔` | `apply h`: qué hipótesis, y queda por probar su premisa |
| `cases` y `obtain` sobre una hipótesis | `exfalso`: se abandona la meta |
| `exact`, `assumption` y `contradiction`, cuando cierran la meta | `exists w`: qué testigo |

Una táctica de la primera columna nunca cambia una meta que tenía prueba por otra que no la tiene. Las de la segunda pueden hacerlo. De ahí sale un orden de trabajo: primero todos los pasos reversibles, hasta que el contexto tenga cuanto podía tener, y solo entonces las decisiones. Y de ahí sale también dónde mirar cuando un guion se atasca: en la última decisión, no en la última línea.

La tabla vale para las conectivas y los cuantificadores. Con `induction`, en el capítulo 22, el momento de hacer `intro` sí importará, por otro motivo: cambia la hipótesis de inducción.

## 19.8 Qué construye una táctica: `show_term`, `#print`

### Ver el término

A lo largo del capítulo se ha dicho de cada táctica qué pieza de término escribe. Se puede comprobar. `#print` muestra el término de un teorema ya demostrado, y `show_term`, puesto delante de un bloque de tácticas, muestra el que ese bloque construye:

```lean
example {A B : Prop} : A ∧ B → B ∧ A := by
  show_term
    intro p
    constructor
    · exact p.2
    · exact p.1
```

```text
Try this:
  [apply] exact fun p => ⟨p.right, p.left⟩
```

Lean propone sustituir las cuatro líneas por un `exact` con el término entero. (En el editor, la sugerencia se puede aplicar con un clic.) Y los teoremas del capítulo, con `#print`:

```lean
#print CH.compose
```

```text
theorem CH.compose : ∀ {A B C : Prop}, (A → B) → (B → C) → A → C :=
fun {A B C} f g a => g (f a)
```

```lean
#print CH.not_not_excluded_middle
```

```text
theorem CH.not_not_excluded_middle : ∀ {A : Prop}, ¬¬(A ∨ ¬A) :=
fun {A} k => k (Or.inr fun a => k (Or.inl a))
```

El segundo es, salvo paréntesis y el `{A}` inicial, el término de la motivación. Las siete tácticas lo han escrito de fuera hacia dentro: `intro k` puso `fun k =>`, `apply k` puso `k (…)`, `right` puso `Or.inr`, y así hasta el `a` final.

```lean
#print CH.curry_iff
```

```text
theorem CH.curry_iff : ∀ {A B C : Prop}, A ∧ B → C ↔ A → B → C :=
fun {A B C} => { mp := fun f a b => f ⟨a, b⟩, mpr := fun g p => g p.left p.right }
```

> **Nuevo concepto (Las tácticas son metaprogramas).** Una táctica es un programa que se ejecuta mientras Lean procesa el archivo, y cuyo resultado es un fragmento de término. Se dice que es un *metaprograma* porque no forma parte de la prueba: la escribe. Un bloque `by` es una llamada a esos programas, y lo que el teorema guarda es el término que devuelven. Al terminar el bloque, ese término se entrega al kernel, que lo comprueba como comprobaría uno escrito a mano.

### El término no siempre es bonito

Las tácticas de eliminación dejan ver mejor la maquinaria:

```lean
#print CH.or_swap
```

```text
theorem CH.or_swap : ∀ {A B : Prop}, A ∨ B → B ∨ A :=
fun {A B} s => Or.casesOn (motive := fun t => s = t → B ∨ A) s (fun a h => Or.inr a) (fun b h => Or.inl b) (Eq.refl s)
```

No es el `match` que escribimos en el capítulo 14. `cases` ha llamado directamente a `Or.casesOn`, que es el nombre interno del análisis por casos sobre `Or` (sección 15.6), y lo ha hecho de una forma general que sirve también en situaciones más complicadas que esta: el `motive` (sección 18.4) arrastra una igualdad `s = t` que aquí nadie usa, y que se salda al final con `Eq.refl s`. Se reconocen las dos alternativas, `fun a h => Or.inr a` y `fun b h => Or.inl b`.

Es más largo y más feo que el término a mano, y no importa. Por la irrelevancia de pruebas (sección 15.4), dos pruebas de la misma proposición son iguales por definición, las haya escrito quien las haya escrito:

```lean
theorem swap_term {A B : Prop} : A ∧ B → B ∧ A :=
  fun p => ⟨p.2, p.1⟩

example {A B : Prop} : @CH.swap A B = @swap_term A B := rfl
```

Lo que se usa de un teorema es su enunciado. Del término solo importa que exista y que el kernel lo haya aceptado.

Un último ejemplo, para no llevarse una idea equivocada de lo que hace una táctica «sencilla»:

```lean
#print CH.absurd
```

```text
theorem CH.absurd : ∀ {A : Prop}, False → A :=
fun {A} h => absurd h (of_decide_eq_false (Eq.refl (decide False)))
```

`contradiction` no ha escrito `False.elim h`. Ha encontrado otro camino: usa el `absurd` del núcleo con `h : False` y una prueba de `¬False` que obtiene de un procedimiento de decisión (`decide`, que es del [capítulo 21](21-automatizacion.md)). Una táctica es libre de construir el término como quiera; `contradiction` prueba varias estrategias y se queda con la primera que funciona.

### El kernel como juez

Aquí está la razón de fondo por la que el diseño es seguro, y conviene decirla con precisión. Las tácticas son programas grandes: buscan, unifican, prueban estrategias. Las de los capítulos siguientes son mucho mayores. Programas así tienen errores. ¿No podría un error de una táctica dar por demostrado un teorema falso?

No, porque ninguna táctica tiene autoridad para decidir que algo está demostrado. Su única salida es un término, y ese término lo vuelve a comprobar el kernel (sección 15.8), que no sabe nada de tácticas: recibe un nombre, un tipo y un término, y verifica que el término tiene el tipo. Una táctica defectuosa puede fallar cuando no debería, tardar demasiado o producir un término que el kernel rechace, y entonces verás un error. No puede conseguir que el kernel acepte un término que no tiene el tipo del enunciado.

> **Proposición (De qué depende la corrección de un teorema).** La validez de un teorema de Lean depende del kernel, de los axiomas que su término use y de que el enunciado diga lo que crees. No depende de ninguna táctica ni del Infoview, y del elaborador solo en un punto: es él quien traduce el enunciado que escribiste al tipo que el kernel ve. Para la prueba, todo eso es ayuda para *encontrar* el término.

Es una afirmación sobre el diseño, y es el sentido en que se dice que el kernel es el centro de la «base de confianza» del sistema (el capítulo 24 dirá qué más entra en ella). Si alguien te entrega un teorema, no necesitas fiarte de cómo lo demostró.

## 19.9 Mezclar términos y tácticas; `sorry` y `sorryAx`

### Términos dentro de tácticas, tácticas dentro de términos

No hay que elegir entre un estilo y otro. Dentro de un guion, `exact` acepta cualquier término, y una prueba suele ser más legible si las partes fáciles se dan así:

```lean
example {A B : Prop} : A ∧ B → B ∧ A := by
  intro ⟨a, b⟩
  exact ⟨b, a⟩
```

Y al revés: `by` es un término, y puede aparecer donde se espere uno, también en medio de otro. Lean abre ahí una meta con el tipo que el lugar exige:

```lean
example (A B : Prop) (a : A) (b : B) : A ∧ B :=
  ⟨a, by assumption⟩

example {A B C : Prop} (f : A → B) (g : B → C) : A → C :=
  fun a => g (by apply f; exact a)
```

En el segundo, el `by` ocupa el lugar del argumento de `g`, de tipo `B`. El punto y coma separa dos tácticas escritas en la misma línea.

La regla práctica: término cuando sabes cuál es y es corto; tácticas cuando necesitas ver el estado para decidir. Los términos son estables y se leen sin el editor, pero hay que tener la prueba en la cabeza. Las tácticas dejan pensar por pasos, y el resultado, sin el Infoview al lado, se lee peor: en un guion las metas intermedias no están escritas. El capítulo 20 traerá herramientas (`have`, `show`, `calc`) para dejarlas a la vista.

### `sorry`, la táctica

`sorry` se puede usar como táctica: cierra la meta en la que esté, sea cual sea. Sirve para lo mismo que en la Parte II, dejar un hueco y seguir, y con tácticas es aún más útil, porque permite trazar el esqueleto de una prueba y rellenar las ramas una a una.

```lean
theorem pending {A B : Prop} (a : A) (f : A → B) : B ∧ A := by
  constructor
  · sorry
  · exact a
```

Lean acepta el teorema y avisa, como siempre: ``declaration uses `sorry` ``. La rama pendiente tenía este estado, y era fácil (`apply f`, `exact a`):

```text
case left
A B : Prop
a : A
f : A → B
⊢ B
```

¿Qué término construye `sorry`? No hay ninguno que construir: cierra cualquier meta, incluida `False`. Lo que hace es recurrir a un *axioma*, es decir, a una constante que Lean acepta sin término que la respalde (sección 15.8):

```lean
#check @sorryAx
-- sorryAx : (α : Sort u_1) → Bool → α
```

`sorryAx α b` fabrica un habitante de cualquier tipo `α` (el `Bool` es un detalle interno: distingue los `sorry` escritos a mano de los que pone Lean tras un error). Es, sin disimulo, la trampa del capítulo 4: una función que devuelve lo que se le pida. Si se pudiera usar sin dejar rastro, Lean sería tan inconsistente como Python. El rastro es doble. Uno es el aviso al compilar. El otro queda registrado en el teorema, y se consulta con una orden que el capítulo 14 anunció para el 21 y de la que adelantamos aquí lo imprescindible:

```lean
#print axioms pending
-- 'pending' depends on axioms: [sorryAx]

#print axioms CH.swap
-- 'CH.swap' does not depend on any axioms
```

`#print axioms` lista los axiomas de los que depende un teorema, contando los que usen los teoremas en que se apoya. Si en la lista aparece `sorryAx`, en algún lugar de la cadena hay un hueco, y el teorema no está demostrado. El [capítulo 21](21-automatizacion.md) vuelve sobre esta orden, porque algunas tácticas automáticas usan axiomas legítimos sin avisar, y el [capítulo 25](25-logica-clasica.md) la estudia a fondo.

> **Advertencia (un teorema con `sorry` contamina a los que lo usan).** El aviso ``declaration uses `sorry` `` aparece solo en la declaración que contiene el `sorry`. Un teorema que *use* a `pending` compila sin ningún aviso, y sin embargo no está demostrado. `#print axioms` es la manera de saberlo.

## Ejercicios

Las plantillas están en `codigo/Cap19_Ejercicios.lean`, y las soluciones, en [F-soluciones-19.md](F-soluciones-19.md) y en `codigo/Cap19_Soluciones.lean`. Sustituye cada `sorry` por un guion de tácticas (`by …`). Usa solo las tácticas de este capítulo; `exact` puede llevar un nombre o una aplicación, pero procura no resolver un ejercicio entero con un solo `exact` y el término del capítulo 14: el objetivo es practicar los pasos.

**Ejercicio 19.1 (★).** Leer estados. Sin ejecutar nada, escribe el estado de prueba (hipótesis y meta, o metas) después de cada línea de este guion. Después compruébalo en el Infoview.

```lean
example (A B C : Prop) : (A → B) ∧ (A → C) → A → B ∧ C := by
  intro h
  intro a
  constructor
  · apply h.1
    exact a
  · apply h.2
    exact a
```

**Ejercicio 19.2 (★).** Implicación y conjunción.

```lean
example (A B C : Prop) : (A → B → C) → (A → B) → A → C := sorry

example (A B C : Prop) : A ∧ (B ∧ C) → (A ∧ B) ∧ C := sorry

example (A B : Prop) : A ∧ B ↔ B ∧ A := sorry
```

**Ejercicio 19.3 (★).** Disyunción.

```lean
example (A B C : Prop) : (A ∨ B) ∨ C → A ∨ (B ∨ C) := sorry

example (A B C : Prop) : (A → C) → (B → C) → A ∨ B → C := sorry

example (A B C : Prop) : (A ∧ B) ∨ (A ∧ C) → A ∧ (B ∨ C) := sorry
```

**Ejercicio 19.4 (★★).** Negación. El tercero es una de las leyes de De Morgan; el cuarto, `dne_from_em` de la sección 14.8.

```lean
example (A : Prop) : A → ¬¬A := sorry

example (A : Prop) : ¬(A ∧ ¬A) := sorry

example (A B : Prop) : ¬(A ∨ B) ↔ ¬A ∧ ¬B := sorry

example (A : Prop) (em : A ∨ ¬A) (nnA : ¬¬A) : A := sorry
```

**Ejercicio 19.5 (★★).** Cuantificadores.

```lean
example : ∃ n : Nat, n + n = 10 := sorry

example {α : Type} {p q : α → Prop} :
    (∀ x, p x ∧ q x) → (∀ x, p x) ∧ (∀ x, q x) := sorry

example {α : Type} {p q : α → Prop} :
    (∃ x, p x ∨ q x) → (∃ x, p x) ∨ (∃ x, q x) := sorry

example {α : Type} {r : α → α → Prop} :
    (∃ x, ∀ y, r x y) → ∀ y, ∃ x, r x y := sorry
```

**Ejercicio 19.6 (★★).** Reparar. Cada uno de estos tres guiones falla. Ejecútalos, lee el mensaje, explica el error en una frase y corrígelo cambiando lo mínimo. En la plantilla están comentados.

```lean
example (A B : Prop) (a : A) (b : B) : A ∧ B := by
  constructor
  · exact b
  · exact a
```

```lean
example (A B C : Prop) (f : A → B) (g : B → C) (a : A) : C := by
  apply f
  apply g
  exact a
```

```lean
example (A B : Prop) : A ∧ (A → B) → B ∨ A := by
  intro ⟨a, f⟩
  left
  exact a
```

**Ejercicio 19.7 (★★).** De la táctica al término. Para cada guion, *predice* el término que construye. Compruébalo con `show_term` o `#print`. En el tercero la predicción fallará: ¿qué ha construido Lean, y por qué da igual?

```lean
theorem t1 (A B : Prop) : A → B → A ∧ B := by
  intro a b
  constructor
  · exact a
  · exact b

theorem t2 (A B C : Prop) (f : A → B) (g : A → C) : A → B ∧ C := by
  intro a
  constructor
  · apply f
    exact a
  · apply g
    exact a

theorem t3 (A B : Prop) : A ∧ B → A := by
  intro p
  obtain ⟨a, _⟩ := p
  exact a
```

**Ejercicio 19.8 (★★★).** Sin axiomas, con tácticas. Los dos resultados constructivos del capítulo 5 que más cuestan como términos. En el primero hay que usar la hipótesis `h` dos veces, como `k` en `not_not_excluded_middle`. En el segundo, la ley de Peirce como hipótesis da el tercero excluido: tendrás que elegir bien en qué proposición instanciarla. Cuando termines, comprueba con `#print axioms` que no dependen de ninguno.

```lean
theorem not_not_dne (A : Prop) : ¬¬(¬¬A → A) := sorry

theorem em_from_peirce (peirce : ∀ P Q : Prop, ((P → Q) → P) → P) (A : Prop) :
    A ∨ ¬A := sorry
```

## Resumen

- Tras `by`, en lugar del término, se da un guion de órdenes que lo construyen. Lean mantiene el estado de prueba, una lista de metas, cada una con sus hipótesis y la proposición que falta por probar (`⊢`). La prueba acaba cuando no quedan metas.
- Cada táctica corresponde a una pieza de término: `intro` es `fun`; `exact e` es el término `e`; `apply f` es `f ☐`; `constructor` es el constructor del tipo de la meta; `left` y `right` son `Or.inl` y `Or.inr`; `cases`, `obtain` y `rcases` son `match`; `exfalso` es `False.elim`; `exists w` es `⟨w, ☐⟩`.
- `apply` razona hacia atrás: cambia la meta por las premisas de lo que se aplica. Con un `∀`, deduce los argumentos unificando.
- `·` focaliza una meta; `case nombre =>` la elige por su etiqueta; `t1 <;> t2` aplica `t2` a todas las metas que deja `t1`.
- `¬A` se trata como `A → False`: `intro` para probarla, `apply` para usarla. `contradiction` cierra la meta cuando las hipótesis son evidentemente incompatibles.
- `intro`, `constructor` ante `∧` o `↔`, y `cases` u `obtain` sobre una hipótesis son pasos reversibles; `left`, `right`, `apply`, `exfalso` y `exists` son decisiones. Primero los reversibles.
- Las tácticas no añaden poder lógico: `A ∨ ¬A` sigue sin prueba, y el estado muestra dónde se atasca cada intento. Tampoco esquivan la restricción de eliminación.
- Una táctica es un metaprograma que produce un término. `#print` y `show_term` lo muestran. Puede ser distinto del que escribirías, y no importa: por la irrelevancia de pruebas, todas las pruebas de un enunciado son iguales.
- El kernel comprueba el término final. Un error en una táctica puede hacer que una prueba falle, pero no que se acepte un teorema falso.
- Términos y tácticas se mezclan: `exact` lleva términos, y `by` puede ir dentro de un término.
- `sorry` cierra cualquier meta apoyándose en el axioma `sorryAx`. Deja un aviso en su declaración y un rastro que `#print axioms` muestra en todos los teoremas que dependan de ella.

## Conceptos introducidos

- Táctica, guion, `by`; estado de prueba, meta (goal), hipótesis, `⊢`; `No goals`; error `unsolved goals`; sangrado de un bloque de tácticas (sección 19.1)
- `intro` (uno o varios nombres, `_`); `exact`; `apply`, razonamiento hacia atrás, «unificar»; `assumption`; `modus_ponens` y `compose` con tácticas (sección 19.2)
- `constructor`; `·` como foco; `case nombre =>`; `<;>`; etiquetas de las metas (`left`, `right`, `mp`, `mpr`); `trivial` (táctica); `curry_iff` con tácticas (sección 19.3)
- `left`, `right`; `cases … with | constructor args => …`; `cases` sin `with` y nombres inaccesibles (`h✝`); `obtain patrón := h`; `rcases h with patrón`; patrones `⟨a, b⟩`, `a | b`, anidados; `intro ⟨a, b⟩`; `or_swap` y `distribute` con tácticas (sección 19.4)
- Negación con `intro` y `apply`; `exfalso`; `contradiction`; `cases` sobre `False`; `contrapositive`, `absurd`, `disjunctive_syllogism`, `not_not_excluded_middle` con tácticas (sección 19.5)
- `∀` con `intro` y `apply` (instanciación por unificación); `exists`; `obtain ⟨w, hw⟩ := h` sobre `∃`; `add_zero_all`, `all_imp`, `square_49`, `ex_and`, `ex_not`, `not_ex_iff` con tácticas; la restricción de eliminación también rige con tácticas (sección 19.6)
- Los ocho ejemplos con tácticas; `curry`, `uncurry`; el intento fallido de `excluded_middle` visto en el estado; tácticas reversibles y tácticas que son decisiones (sección 19.7)
- `show_term`; `#print` sobre teoremas hechos con tácticas; metaprograma; `Or.casesOn` en el término de `cases`; el kernel como juez (sección 19.8)
- Términos dentro de tácticas y `by` dentro de términos; `;` entre tácticas; `sorry` como táctica; `sorryAx`; axioma (recordado); `#print axioms` (versión mínima: lista de axiomas de los que depende un teorema) (sección 19.9)
