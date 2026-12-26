# Capítulo 23. Proposiciones definidas inductivamente

## Objetivos de aprendizaje

Al terminar este capítulo sabrás:

- definir un predicado o una relación con `inductive … : … → Prop`, dando sus reglas de prueba como constructores;
- construir derivaciones, como términos y con tácticas, y explicar en qué se diferencia un predicado inductivo de una función que devuelve `Bool`;
- demostrar propiedades de todo lo que cumple un predicado por inducción sobre la derivación;
- usar `cases` sobre una hipótesis inductiva para hacer inversión: deducir de qué regla pudo salir, y descartar las que no encajan;
- distinguir parámetros de índices en una familia inductiva, y reconocer cuándo `induction` necesita que los índices sean variables;
- leer la definición de `≤` sobre `Nat` y la de un cierre reflexivo-transitivo;
- reconocer `∧`, `∨`, `∃`, `False` y `=` como casos particulares de la misma construcción;
- dar la semántica de un lenguaje con una relación inductiva, y demostrar que un intérprete es correcto y completo respecto a ella.

## Prerrequisitos

Del registro de conceptos, este capítulo usa:

- del [capítulo 2](02-deduccion-natural.md): las reglas de inferencia, las derivaciones y el ejemplo de los números pares (sección 2.2);
- del [capítulo 12](12-efectos.md): `Except`, `>>=` y la notación `do`;
- del [capítulo 13](13-mini-proyecto-evaluador.md): los tipos `Expr`, `Env` y `EvalError`, y la función `eval`;
- del [capítulo 14](14-conectivas-en-lean.md): las conectivas como tipos (`And`, `Or`, `False`);
- del [capítulo 16](16-funciones-dependientes.md): las familias inductivas, con sus parámetros e índices (sección 16.1);
- del [capítulo 17](17-pares-dependientes.md): `∃` y la restricción de eliminación;
- del [capítulo 18](18-igualdad.md): `Eq` como familia inductiva (sección 18.2);
- del [capítulo 19](19-tacticas-basicas.md): `apply`, `constructor`, `cases … with`, `obtain`;
- del [capítulo 20](20-reescritura-y-calculo.md): `rw … at`, `have`, `subst`;
- del [capítulo 21](21-automatizacion.md): `decide`, `Decidable`, `simp`, `omega` y `#print axioms`;
- del [capítulo 22](22-induccion.md): los recursores, `induction … with`, `generalizing` y `fun_induction`.

El código está en `codigo/Cap23.lean`, comprobado con la toolchain `leanprover/lean4:v4.36.0`. El archivo empieza con `import Cap13`, porque las dos últimas secciones trabajan sobre el evaluador de ese capítulo.

## Motivación: decir qué significa, no cómo se calcula

Hasta ahora, cada vez que hemos querido hablar de una propiedad de los números o de las listas, la hemos escrito con lo que ya había: una igualdad, una desigualdad, un `∃`. «`n` es par» era `n % 2 = 0`, o `∃ k, n = 2 * k`. Funciona porque los naturales traen mucha maquinaria. Pero piensa en las propiedades que querríamos enunciar sobre el evaluador del capítulo 13:

- «la expresión `e` vale `v` en el entorno `env`»;
- «desde el estado `s`, la máquina llega al estado `t` en algún número de pasos»;
- «la lista `xs` está ordenada».

La primera se puede escribir como `eval env e = .ok v`, y eso es lo que hicimos. Pero esa frase no dice qué *significa* que una expresión valga algo: dice qué responde un programa concreto. Si mañana escribimos un segundo evaluador, más rápido, ¿respecto a qué diremos que es correcto? ¿Respecto al primero? ¿Y quién dice que el primero lo es?

En el capítulo 2, mucho antes de Lean, vimos otra manera de definir. Para decir qué números son pares no dimos un procedimiento: dimos dos reglas, y dijimos que un número es par cuando hay una derivación que termina en él. Para decir qué es demostrable dimos las reglas de la deducción natural. Una definición por reglas no calcula nada. Describe, y lo hace caso por caso, como lo haría un manual: «un número vale lo que dice; una suma vale la suma de lo que valen sus partes».

Este capítulo enseña a escribir esas definiciones en Lean. No hace falta ningún mecanismo nuevo: es `inductive`, el del capítulo 8, con `Prop` donde ponía `Type`. Y al final del capítulo cumpliremos la promesa con la que empezó el capítulo 13: dar una segunda definición de lo que vale una expresión, independiente de `eval`, y demostrar que `eval` coincide con ella.

## 23.1 Un predicado definido por reglas: `IsEven`

Estas eran las dos reglas de la sección 2.2:

$$\frac{}{0 \text{ es par}}\ (\text{Cero}) \qquad\qquad \frac{n \text{ es par}}{n + 2 \text{ es par}}\ (\text{Más dos})$$

Y esta es su transcripción:

```lean
inductive IsEven : Nat → Prop where
  | zero : IsEven 0
  | add_two (n : Nat) (h : IsEven n) : IsEven (n + 2)
```

La cabecera dice que `IsEven` es una familia de proposiciones indexada por los naturales: para cada `n`, `IsEven n` es una proposición.

```lean
#check IsEven
-- IsEven : Nat → Prop
#check IsEven 4
-- IsEven 4 : Prop
```

Es un predicado, en el sentido del capítulo 16: una función de `Nat` en `Prop`. Lo nuevo es cómo está definido. No tiene cuerpo. Tiene constructores, y cada constructor es una regla:

```lean
#check IsEven.zero
-- IsEven.zero : IsEven 0
#check @IsEven.add_two
-- IsEven.add_two : ∀ (n : Nat), IsEven n → IsEven (n + 2)
```

`IsEven.zero` es una prueba de `IsEven 0`: la regla sin premisas. `IsEven.add_two` es una función que, dado un `n` y una prueba de `IsEven n`, devuelve una prueba de `IsEven (n + 2)`: las premisas de la regla son los argumentos del constructor, y la conclusión, su tipo de retorno.

| Regla de inferencia | Declaración `inductive` |
|---|---|
| el juicio «$n$ es par» | el tipo `IsEven n` |
| una regla | un constructor |
| las premisas | los argumentos del constructor |
| la conclusión | el tipo que devuelve el constructor |
| una derivación | un término de tipo `IsEven n` |
| «no hay más reglas que estas» | el recursor, `IsEven.rec` |

> **Definición (predicado inductivo).** Un *predicado inductivo* (inductive predicate) es una familia inductiva con valores en `Prop`: una declaración `inductive P : … → Prop where …`. Sus constructores son las reglas con las que se prueba `P`, y no hay otras: `P a` es demostrable exactamente cuando se puede construir un término de ese tipo con los constructores. Si tiene dos o más argumentos se suele llamar *relación inductiva*.

La última fila de la tabla es la que da fuerza a la definición. Que `inductive` genere un recursor significa que los constructores son la *única* manera de obtener un `IsEven n`. De ahí saldrá que `IsEven 1` es falso: no porque lo hayamos dicho, sino porque ninguna regla lo produce. Lo veremos en la sección 23.3.

El nombre es `IsEven` y no `Even` porque la biblioteca Mathlib, que usaremos en el capítulo 26, ya tiene un `Even`, definido de otra manera.

## 23.2 Construir derivaciones; `IsEven` frente a `isEven`

### Derivaciones

La derivación de «4 es par» de la sección 2.2 tenía tres barras. Como término, tiene tres constructores:

```lean
theorem isEven_four : IsEven 4 :=
  IsEven.add_two 2 (IsEven.add_two 0 IsEven.zero)
```

Léelo de dentro afuera, que es de arriba abajo en la figura: `IsEven.zero` prueba `IsEven 0`; `IsEven.add_two 0` lo convierte en una prueba de `IsEven (0 + 2)`; `IsEven.add_two 2`, en una de `IsEven (2 + 2)`. El tipo declarado es `IsEven 4`, y Lean lo acepta porque `2 + 2` se calcula a `4`.

Con tácticas, la derivación se construye de abajo arriba, que es como se buscan las derivaciones (sección 2.6):

```lean
example : IsEven 4 := by
  apply IsEven.add_two
  apply IsEven.add_two
  exact IsEven.zero
```

`apply IsEven.add_two` compara la conclusión de la regla, `IsEven (?n + 2)` (donde `?n` es el hueco del argumento `n`, como los `?m.5` de los mensajes de error), con la meta `IsEven 4`, deduce que `?n` es `2`, y deja como meta la premisa:

```text
⊢ IsEven 2
```

Tras el segundo `apply`:

```text
⊢ IsEven 0
```

La táctica `constructor` (sección 19.3) busca ella sola un constructor cuya conclusión encaje con la meta:

```lean
example : IsEven 4 := by
  constructor
  constructor
  constructor
```

### La función y el predicado

Hay otra manera de decir «par», que es la que usaría un programador:

```lean
def isEven : Nat → Bool
  | 0 => true
  | 1 => false
  | n + 2 => isEven n

#eval isEven 4    -- true
```

`isEven` es un programa: recibe un número y contesta. `IsEven` es una *especificación*: la descripción de lo que debe cumplirse, escrita sin decir cómo se calcula (el capítulo 24 la estudia con detalle). Dice qué habría que exhibir para estar seguro. (En el ejercicio 21.3 llamamos `IsEven` a otra definición, `n % 2 = 0`; esta es distinta.) Compara cómo se prueba lo mismo con cada una:

```lean
example : isEven 4 = true := rfl
```

Con la función, el kernel calcula. Con el predicado hay que construir la derivación, y `decide` no ayuda:

```lean
example : IsEven 4 := by decide
```

```text
Pruebas.lean:5:25: error: failed to synthesize
  Decidable (IsEven 4)

Hint: Additional diagnostic information may be available using the `set_option diagnostics true` command.
```

Un predicado inductivo no trae procedimiento de decisión. Nadie le ha dicho a Lean cómo averiguar si un número es par; solo qué cuenta como prueba de que lo es.

| | `isEven : Nat → Bool` | `IsEven : Nat → Prop` |
|---|---|---|
| qué es | un programa | una definición por reglas |
| `isEven 4` / `IsEven 4` | un valor, `true` | una proposición |
| cómo se establece | calculando (`rfl`, `decide`) | construyendo una derivación |
| el caso negativo | `isEven 3` es `false` | `IsEven 3` no tiene habitantes |
| de una hipótesis se obtiene | una ecuación | una derivación, sobre la que se puede hacer inducción |
| debe terminar | sí | no hay nada que ejecutar |

La última fila explica por qué el predicado no es un capricho. Una función que Lean vaya a ejecutar y sobre la que queramos razonar tiene que terminar siempre y venir con su algoritmo. Un predicado inductivo, no: puede describir cosas que ningún programa decide, como «la máquina llega de `s` a `t` en algún número de pasos». Y aun cuando la función existe, la definición por reglas suele ser más corta y más fácil de dar por buena. Es más difícil equivocarse al escribir dos reglas que al escribir un programa, y cuando lo que se va a demostrar es que el programa está bien, conviene que la vara de medir sea más sencilla que lo medido.

Lo ideal es tener las dos cosas y un teorema que las una. Lo demostraremos al final de la sección siguiente.

## 23.3 Inducción sobre la derivación; inversión con `cases`

Construir derivaciones es *usar* las reglas. Las dos técnicas de esta sección van en la otra dirección: parten de una hipótesis `h : IsEven n` y aprovechan que `h` solo puede haberse construido con las reglas.

### Inducción sobre la derivación

Todo número par es el doble de otro. La prueba habitual sería por inducción sobre `n`, y sería incómoda, por lo mismo que la de `halve` en la sección 22.7: los naturales van de uno en uno y la paridad de dos en dos. Pero `h : IsEven n` es un dato inductivo, construido con `zero` y `add_two`, y se puede hacer inducción sobre *él*:

```lean
theorem IsEven.exists_double {n : Nat} (h : IsEven n) : ∃ k, n = 2 * k := by
  induction h with
  | zero => exact ⟨0, rfl⟩
  | add_two n h ih =>
    obtain ⟨k, hk⟩ := ih
    exact ⟨k + 1, by omega⟩
```

Un caso por regla. En cada uno, el índice `n` se sustituye por el que aparece en la conclusión de la regla. Caso `zero`:

```text
case zero
n : Nat
⊢ ∃ k, 0 = 2 * k
```

Si `h` se obtuvo con la regla `zero`, es que `n` era `0`. Caso `add_two`:

```text
case add_two
n✝ n : Nat
h : IsEven n
ih : ∃ k, n = 2 * k
⊢ ∃ k, n + 2 = 2 * k
```

Si `h` se obtuvo con `add_two`, es que el número era de la forma `n + 2`, con una derivación más corta de `IsEven n`. Esa derivación es un argumento recursivo del constructor, y por eso hay hipótesis de inducción: la meta, enunciada para `n`. (Tras `induction h`, las variables que eran índices de `h` siguen en el contexto, pero ya nada habla de ellas: aquí es la `n` del enunciado, que se muestra como `n✝` porque la del caso la tapa. Verás lo mismo con `c` en `Le.trans` y con `e` y `v` en la sección 23.8.) El resto es sacar el testigo y dar el siguiente.

> **Definición (inducción sobre la derivación).** Si `h : P a` es una prueba de un predicado inductivo, `induction h with …` produce una meta por cada constructor de `P`. En cada una, los índices se sustituyen por los de la conclusión del constructor, las premisas pasan al contexto, y por cada premisa que sea a su vez una prueba de `P` hay una hipótesis de inducción. También se llama *inducción sobre las reglas* (rule induction).

Es la inducción estructural de la sección 22.6, aplicada a un árbol cuyos nodos son reglas. Lo que cambia es el alcance. Con `induction n` se demuestra algo de todos los naturales. Con `induction h`, solo de los que cumplen `IsEven`, y a cambio la forma de la inducción es justo la de la propiedad. Elegir sobre qué se induce sigue siendo la decisión que importa, y con predicados inductivos hay un candidato más.

El recíproco sí va por inducción sobre el número:

```lean
theorem isEven_double (k : Nat) : IsEven (2 * k) := by
  induction k with
  | zero => exact .zero
  | succ k ih => exact .add_two _ ih
```

```text
case succ
k : Nat
ih : IsEven (2 * k)
⊢ IsEven (2 * (k + 1))
```

`2 * (k + 1)` se calcula a `2 * k + 2`, y `exact` lo comprueba al comparar el tipo de `.add_two _ ih` con la meta.

Otro ejemplo, con dos derivaciones. La suma de dos pares es par:

```lean
theorem IsEven.add {m n : Nat} (hm : IsEven m) (hn : IsEven n) : IsEven (m + n) := by
  induction hn with
  | zero => exact hm
  | add_two n _ ih => exact .add_two _ ih
```

La inducción es sobre `hn`, la derivación del segundo sumando, porque la suma de `Nat` hace recursión en el segundo argumento: es el criterio de la sección 22.4. En el caso `add_two`:

```text
case add_two
m n✝ : Nat
hm : IsEven m
n : Nat
h✝ : IsEven n
ih : IsEven (m + n)
⊢ IsEven (m + (n + 2))
```

`m + (n + 2)` se calcula a `(m + n) + 2`, y la regla `add_two` aplicada a `ih` da la meta.

### Inversión

¿Cómo se demuestra que 1 *no* es par?

```lean
theorem not_isEven_one : ¬ IsEven 1 := by
  intro h
  cases h
```

Tras `intro`, hay una hipótesis `h : IsEven 1` y la meta es `False`. `cases h` pregunta: ¿con qué regla pudo construirse `h`? Con `zero` no, porque su conclusión es `IsEven 0`, y `1` no es `0`. Con `add_two` tampoco, porque su conclusión es `IsEven (n + 2)`, y ningún `n` hace que `n + 2` sea `1`. No queda ningún caso, y la prueba ha terminado. Es el argumento de la sección 2.2, «ninguna combinación de las dos reglas termina ahí», hecho por la máquina.

Cuando alguna regla sí encaja, `cases` entrega sus premisas:

```lean
theorem IsEven.of_add_two {n : Nat} (h : IsEven (n + 2)) : IsEven n := by
  cases h with
  | add_two _ h' => exact h'
```

`h : IsEven (n + 2)` no puede venir de `zero`. Si viene de `add_two`, su premisa era una prueba de `IsEven n`:

```text
case add_two
n : Nat
h' : IsEven n
⊢ IsEven n
```

Solo hay que escribir la alternativa de las reglas que sobreviven. Este uso de `cases` se llama *inversión*: leer una regla de abajo arriba. La regla dice «de `IsEven n` se obtiene `IsEven (n + 2)`». Su inversión dice «si tengo `IsEven (n + 2)`, tuve que tener `IsEven n`», y es cierta porque no hay otra regla que concluya lo mismo.

> **Definición (inversión).** Si `h : P a` es una prueba de un predicado inductivo, `cases h` considera cada constructor de `P` e intenta unificar su conclusión con `P a`. Los constructores que no pueden unificarse se descartan; por cada uno de los demás queda una meta, con las premisas del constructor en el contexto y las variables sustituidas según la unificación. Si no sobrevive ninguno, la meta queda cerrada.

Encadenando inversiones se descarta cualquier impar:

```lean
theorem not_isEven_three : ¬ IsEven 3 := by
  intro h
  cases h with
  | add_two _ h' => cases h'
```

Tras el primer `cases`:

```text
case add_two
h' : IsEven (0 + 1)
⊢ False
```

`3` solo puede ser `1 + 2`, así que había una prueba de `IsEven 1` (Lean lo muestra como `0 + 1`), y esa no sale de ninguna regla.

Es el mismo `cases` del capítulo 19. Allí lo usamos sobre `h : p ∧ q` o `h : p ∨ q`, donde todos los constructores encajaban siempre y solo servía para dividir. Con una familia indexada hace además el trabajo de comparar los índices.

> **Advertencia.** `induction` es más exigente que `cases`: necesita que los índices de la hipótesis sean variables.
>
> ```lean
> example (n : Nat) (h : IsEven (n + 2)) : IsEven n := by
>   induction h with
>   | zero => sorry
>   | add_two n h ih => sorry
> ```
>
> ```text
> Pruebas.lean:6:2: error: Invalid target: Index in target's type is not a variable (consider using the `cases` tactic instead)
>   n + 2
> ```
>
> El índice de `h` es `n + 2`, una expresión, y la táctica no sabría enunciar la hipótesis de inducción. El mensaje da la salida habitual: si basta con una inversión, usa `cases`. Si de verdad hace falta la inducción, enuncia el teorema con una variable en el lugar del índice.
>
> `cases` tampoco lo puede todo. Si el índice es una expresión que no está hecha de constructores y variables, como en `h : IsEven (n + m)` o en `h : IsEven (2 * k + 1)`, no sabe decidir si una regla encaja, y falla con `Dependent elimination failed: Failed to solve equation`. La salida es la misma: demostrar antes un lema con una variable en el lugar del índice.

### La función y el predicado coinciden

Ya podemos unir las dos definiciones de la sección anterior. La prueba usa una capacidad de `rw` que no habíamos visto: acepta también una hipótesis `h : p ↔ q`, y cambia `p` por `q` igual que con una igualdad. Por dentro convierte la equivalencia en igualdad con el axioma `propext`:

```lean
theorem isEven_iff (n : Nat) : IsEven n ↔ isEven n = true := by
  fun_induction isEven n with
  | case1 => simp [IsEven.zero]
  | case2 => simp [not_isEven_one]
  | case3 n ih =>
    rw [← ih]
    exact ⟨IsEven.of_add_two, IsEven.add_two n⟩
```

La inducción sigue la forma de `isEven`, con sus tres ecuaciones. Los dos primeros casos son:

```text
case case1
⊢ IsEven 0 ↔ true = true
```

```text
case case2
⊢ IsEven 1 ↔ false = true
```

En el primero, los dos lados son verdaderos; en el segundo, los dos falsos. `simp` lo resuelve si le damos el hecho que no conoce: que `IsEven 0` tiene prueba, y que `IsEven 1` no. El tercero:

```text
case case3
n : Nat
ih : IsEven n ↔ isEven n = true
⊢ IsEven n.succ.succ ↔ isEven n = true
```

Reescribiendo con `ih` de derecha a izquierda queda `IsEven (n + 2) ↔ IsEven n`, cuyas dos direcciones son la inversión y la regla.

Este teorema es pequeño, pero tiene la forma de todos los resultados de corrección que vienen. A un lado, una especificación por reglas. Al otro, un programa. La dirección `→` dice que el programa acepta todo lo que la especificación permite: es *completo*. La dirección `←`, que solo acepta eso: es *correcto*. A partir de aquí, cada una de las dos definiciones presta sus ventajas a la otra. Para probar `IsEven 1000` basta calcular, y de `isEven n = true` se puede sacar una derivación sobre la que hacer inducción.

## 23.4 Familias indexadas: parámetros e índices

Volvamos a la cabecera de `IsEven` y pidamos el resumen de la declaración:

```lean
#print IsEven
-- inductive IsEven : Nat → Prop
-- number of parameters: 0
-- constructors:
-- IsEven.zero : IsEven 0
-- IsEven.add_two : ∀ (n : Nat), IsEven n → IsEven (n + 2)
```

«number of parameters: 0». El natural del que habla `IsEven` no es un parámetro: `zero` y `add_two` eligen valores distintos para él (`0` y `n + 2`), y es un *índice*. La distinción apareció en la sección 16.1, con los vectores, y en la 18.2, con la igualdad. Aquí es donde se usa de verdad.

> **Definición (parámetro, índice).** En `inductive T (p : A) : I → Sort u where …`:
>
> - `p` es un *parámetro*: se declara antes de los dos puntos, es el mismo en toda la declaración, y todos los constructores devuelven `T p …` con ese mismo `p`;
> - el argumento de tipo `I` es un *índice*: se declara después de los dos puntos, y cada constructor elige el suyo en su tipo de retorno.

En `IsEven`, el constructor `zero` elige el índice `0`, y `add_two`, el índice `n + 2`. Nadie construye un `IsEven 1`. Esa libertad de cada constructor para elegir a qué miembro de la familia pertenece es lo que hace que la familia defina una propiedad: unos índices quedan habitados y otros no.

El recursor lo refleja:

```lean
#check @IsEven.rec
-- @IsEven.rec : ∀ {motive : (a : Nat) → IsEven a → Prop},
--   motive 0 IsEven.zero →
--     (∀ (n : Nat) (h : IsEven n), motive n h → motive (n + 2) ⋯) → ∀ {a : Nat} (t : IsEven a), motive a t
```

Tiene la forma de los de la sección 22.2: un `motive`, un caso por constructor, y la conclusión. La diferencia es que el `motive` depende también del índice. Lo que se demuestra es una propiedad de `a`, para todo `a` que tenga una prueba de `IsEven a`, y en cada caso el índice es el del constructor: `motive 0 …`, `motive (n + 2) …`. El `motive` va a `Prop`, y no a `Sort`: de una derivación de `IsEven` solo se pueden extraer pruebas, como ocurría con `∃`.

La igualdad es el ejemplo más conocido de familia con parámetro e índice. Este es el `MyEq` de la sección 18.2 (aquí solo para `Type`, que basta):

```lean
inductive MyEq {α : Type} (a : α) : α → Prop where
  | refl : MyEq a a
```

`a` es un parámetro. El segundo término es un índice, y el único constructor lo elige igual a `a`. Entonces usamos la igualdad a través de `Eq.subst` y de `▸`. Ahora sabemos qué hay debajo: una inversión.

```lean
theorem MyEq.symm {α : Type} {a b : α} (h : MyEq a b) : MyEq b a := by
  cases h
  exact .refl
```

Antes de `cases`:

```text
α : Type
a b : α
h : MyEq a b
⊢ MyEq b a
```

`cases h` pregunta de qué regla salió `h`. Solo hay una, `refl`, cuya conclusión es `MyEq a a`. Para que encaje con `MyEq a b`, el índice `b` tiene que ser `a`. Lean hace esa sustitución en todo el estado:

```text
case refl
α : Type
a : α
⊢ MyEq a a
```

Ha desaparecido `b`. Sustituir iguales por iguales es, entonces, la inversión de la regla `refl`:

```lean
theorem MyEq.subst {α : Type} {a b : α} (p : α → Prop) (h : MyEq a b) (ha : p a) : p b := by
  cases h
  exact ha
```

¿Cuándo debe ser algo un parámetro, y cuándo un índice? Si todos los constructores usan el mismo valor en esa posición, tanto en su conclusión como en las premisas que mencionan a la propia familia, es un parámetro, y conviene declararlo así: el recursor queda más sencillo, y `induction` no pone condiciones sobre él. Si algún constructor necesita un valor distinto, es un índice. (La cuenta fiable es la línea `number of parameters` de `#print`, que muestra el tipo completo, parámetros incluidos, tras los dos puntos. Y si declaras tras los dos puntos un argumento que todos los constructores dejan fijo, Lean 4.36 lo convierte en parámetro por su cuenta.) En la sección siguiente hay un caso de cada clase en una misma declaración.

## 23.5 Relaciones: `Nat.le`; cierre reflexivo-transitivo

### `≤`, por fin

Desde el capítulo 16 usamos `≤` sin saber cómo estaba definido. Así (`protected` solo afecta a cómo se abrevia el nombre al abrir el espacio de nombres `Nat`; ignóralo):

```lean
#print Nat.le
-- protected inductive Nat.le : Nat → Nat → Prop
-- number of parameters: 1
-- constructors:
-- Nat.le.refl : ∀ {n : Nat}, n.le n
-- Nat.le.step : ∀ {n m : Nat}, n.le m → n.le m.succ
```

Es una relación inductiva con dos reglas. En notación de fracción:

$$\frac{}{n \le n}\ (\text{refl}) \qquad\qquad \frac{n \le m}{n \le m + 1}\ (\text{step})$$

Todo número es menor o igual que sí mismo; y si `n ≤ m`, entonces `n ≤ m + 1`. Una prueba de `2 ≤ 4` es una derivación con dos pasos:

```lean
example : 2 ≤ 4 := Nat.le.step (Nat.le.step Nat.le.refl)
```

`m ≤ n` sobre `Nat` es notación para `Nat.le m n`. Para trabajar sin que la automatización se adelante, la copiamos:

```lean
inductive Le (m : Nat) : Nat → Prop where
  | refl : Le m m
  | step {n : Nat} (h : Le m n) : Le m (n + 1)
```

El número pequeño, `m`, es un parámetro: no cambia en ninguna regla. El grande es un índice: `refl` lo elige igual a `m`, y `step`, igual a `n + 1`. Fijado `m`, la familia `Le m` describe los números a los que se llega desde `m` sumando unos. Una derivación de `Le m n` tiene tantos `step` como la diferencia entre los dos.

```lean
theorem le_two_four : Le 2 4 := .step (.step .refl)

theorem not_le_one_zero : ¬ Le 1 0 := by
  intro h
  cases h
```

La segunda es una inversión sin supervivientes: `refl` exigiría que `0` fuera `1`, y `step`, que `0` fuera un sucesor.

Las propiedades generales salen por inducción. Que `0` es menor o igual que todo, por inducción sobre el número:

```lean
theorem Le.zero (n : Nat) : Le 0 n := by
  induction n with
  | zero => exact .refl
  | succ k ih => exact .step ih
```

Y la transitividad, por inducción sobre una derivación:

```lean
theorem Le.trans {a b c : Nat} (h₁ : Le a b) (h₂ : Le b c) : Le a c := by
  induction h₂ with
  | refl => exact h₁
  | step h ih => exact .step ih
```

¿Sobre cuál de las dos? Sobre `h₂`, y la razón está en la cabecera. En `h₂ : Le b c`, el índice es `c`, y `b` es el parámetro, que no se mueve. Los casos recorren las maneras de llegar de `b` a `c`:

```text
case refl
a b c : Nat
h₁ : Le a b
⊢ Le a b
```

Si `h₂` es `refl`, entonces `c` es `b`, y la meta es `h₁`.

```text
case step
a b c : Nat
h₁ : Le a b
n✝ : Nat
h : Le b n✝
ih : Le a n✝
⊢ Le a (n✝ + 1)
```

Si `h₂` es un `step`, entonces `c` es un `n✝ + 1` con `Le b n✝`. La hipótesis de inducción ya da `Le a n✝`, y un `step` más da la meta. La idea de la prueba: pegar a la derivación `h₁` los `step` de `h₂`.

`n✝` lleva cruz porque `n` es un argumento implícito de `step`. En una alternativa solo se nombran los argumentos explícitos del constructor: `| step h ih`, frente a `| add_two n h ih`, donde `n` era explícito. Los implícitos quedan sin nombre accesible.

Por último, la copia y el original coinciden, con dos inducciones sobre derivaciones:

```lean
theorem le_iff (m n : Nat) : Le m n ↔ m ≤ n := by
  constructor
  · intro h
    induction h with
    | refl => exact Nat.le.refl
    | step _ ih => exact Nat.le.step ih
  · intro h
    induction h with
    | refl => exact .refl
    | step _ ih => exact .step ih
```

En la segunda, `h : m ≤ n` es una prueba de `Nat.le m n`, y la inducción es sobre ella. Los hechos sobre `≤` que usas desde el capítulo 16 (`Nat.le_trans`, `Nat.le_refl`, lo que `omega` da por sabido) son teoremas demostrados así, a partir de dos reglas. Y `<`, pendiente desde la sección 17.2, no tiene reglas propias: `m < n` es, por definición, `m + 1 ≤ n`.

### «En varios pasos»

`Le` describe los números alcanzables desde `m` sumando uno cada vez. La misma construcción vale para cualquier relación: dada una relación `r`, que leeremos «da un paso», se define la relación «llega en cero o más pasos».

```lean
inductive Star {α : Type} (r : α → α → Prop) : α → α → Prop where
  | refl (a : α) : Star r a a
  | step {a b c : α} (h : r a b) (rest : Star r b c) : Star r a c
```

$$\frac{}{a \to^{*} a}\ (\text{refl}) \qquad\qquad \frac{a \to b \qquad b \to^{*} c}{a \to^{*} c}\ (\text{step})$$

Desde `a` se llega a `a` sin moverse. Y si de `a` se pasa a `b` en un paso, y desde `b` se llega a `c`, entonces desde `a` se llega a `c`. Aquí `r` es un parámetro, y los dos extremos son índices: la regla `step` cambia el primero entre su premisa (`Star r b c`) y su conclusión (`Star r a c`).

> **Definición (cierre reflexivo-transitivo).** El *cierre reflexivo-transitivo* de una relación `r` es la menor relación reflexiva y transitiva que contiene a `r`. `Star r a c` lo define inductivamente: hay una cadena `a`, `b₁`, …, `c` de cero o más pasos de `r`.

Un paso es una cadena de longitud uno:

```lean
theorem Star.single {α : Type} {r : α → α → Prop} {a b : α} (h : r a b) : Star r a b :=
  .step h (.refl b)
```

Y dos cadenas consecutivas se pueden unir:

```lean
theorem Star.trans {α : Type} {r : α → α → Prop} {x y z : α}
    (h₁ : Star r x y) (h₂ : Star r y z) : Star r x z := by
  induction h₁ with
  | refl => exact h₂
  | step h rest ih => exact .step h (ih h₂)
```

La inducción es sobre la primera cadena, porque `step` añade los pasos por delante. El caso interesante:

```text
case step
α : Type
r : α → α → Prop
x y z a✝ b✝ c✝ : α
h : r a✝ b✝
rest : Star r b✝ c✝
ih : Star r c✝ z → Star r b✝ z
h₂ : Star r c✝ z
⊢ Star r a✝ z
```

Los nombres `a✝`, `b✝`, `c✝` son los de la regla `step`: la cadena `h₁` empieza con un paso `h` de `a✝` a `b✝` y sigue con `rest` hasta `c✝`. Fíjate en la hipótesis de inducción: es una implicación. `h₂` habla del punto donde termina la primera cadena, que es un índice y cambia de caso en caso, así que `induction` la ha generalizado sin que se lo pidiéramos. `ih h₂` une el resto de la primera cadena con la segunda, y el paso `h` se pone delante. Es la definición de `append` de la sección 22.4, leída como prueba, y no por casualidad: una cadena de pasos es una lista, y unir dos cadenas es concatenarlas.

Un ejemplo concreto de relación de paso:

```lean
inductive Next : Nat → Nat → Prop where
  | intro (n : Nat) : Next n (n + 1)

example : Star Next 2 4 := .step (.intro 2) (.step (.intro 3) (.refl 4))
```

`Next n m` dice que `m` es el siguiente de `n`. Su cierre, «se llega de `m` a `n` sumando unos», debería ser `Le`; el ejercicio 23.6 lo demuestra. `Star` se usa sobre todo con las máquinas: si `r` es «la máquina da un paso», `Star r` es «la máquina llega». Para definirlo no hace falta saber cuántos pasos son, ni siquiera si la máquina se detiene.

## 23.6 Las conectivas, otra vez: todo eran tipos inductivos

Con lo que sabes ahora, vuelve a mirar las declaraciones del capítulo 14:

```lean
#print Or
-- inductive Or : Prop → Prop → Prop
-- number of parameters: 2
-- constructors:
-- Or.inl : ∀ {a b : Prop}, a → a ∨ b
-- Or.inr : ∀ {a b : Prop}, b → a ∨ b
```

`Or` es un predicado inductivo con dos parámetros, ningún índice y dos reglas. Sus constructores son las reglas de introducción $\lor\text{I}_1$ y $\lor\text{I}_2$ del capítulo 2.

```lean
#print And
-- structure And (a b : Prop) : Prop
-- number of parameters: 2
-- fields:
--   And.left : a
--   And.right : b
-- constructor:
--   And.intro {a b : Prop} (left : a) (right : b) : a ∧ b
```

`And` es una estructura, es decir, un tipo inductivo con un solo constructor (sección 14.3): una regla con dos premisas, $\land\text{I}$.

```lean
#print False
-- inductive False : Prop
-- number of parameters: 0
-- constructors:
```

`False` es el predicado sin reglas. No hay manera de construir una prueba, y una inversión sobre `h : False` no deja ningún caso.

```lean
#print True
-- inductive True : Prop
-- number of parameters: 0
-- constructors:
-- True.intro : True
```

```lean
#print Exists
-- inductive Exists.{u} : {α : Sort u} → (α → Prop) → Prop
-- number of parameters: 2
-- constructors:
-- Exists.intro : ∀ {α : Sort u} {p : α → Prop} (w : α), p w → Exists p
```

`Exists` tiene una regla con dos premisas, el testigo y la prueba de que cumple `p`. La cuenta completa:

| Proposición | Parámetros | Índices | Reglas |
|---|---|---|---|
| `a ∧ b` | `a`, `b` | ninguno | una, con dos premisas |
| `a ∨ b` | `a`, `b` | ninguno | dos, con una premisa cada una |
| `True` | ninguno | ninguno | una, sin premisas |
| `False` | ninguno | ninguno | ninguna |
| `∃ x, p x` | `α`, `p` | ninguno | una: un testigo y una prueba |
| `a = b` | `α`, `a` | `b` | una, `refl`, con índice `a` |
| `a ↔ b` | `a`, `b` | ninguno | una, con dos premisas (`a → b` y `b → a`) |
| `IsEven n` | ninguno | `n` | dos |
| `m ≤ n` | `m` | `n` | dos |

Las únicas piezas de la lógica de Lean que no están en la tabla son `→` y `∀`, que son los tipos de funciones, y `¬`, que se define con `→` y `False`. Todo lo demás es `inductive`. No hay una lista de conectivas incorporada al lenguaje: están definidas en la biblioteca, con el mismo mecanismo que acabas de usar para `IsEven`. Podrías haberlas escrito tú:

```lean
inductive MyOr (a b : Prop) : Prop where
  | inl (h : a) : MyOr a b
  | inr (h : b) : MyOr a b

theorem MyOr.symm {a b : Prop} (h : MyOr a b) : MyOr b a := by
  cases h with
  | inl ha => exact .inr ha
  | inr hb => exact .inl hb

inductive MyFalse : Prop where

theorem MyFalse.elim {p : Prop} (h : MyFalse) : p := by
  cases h
```

Y esto cierra la correspondencia del capítulo 4 de una manera que entonces no podíamos decir. Las reglas de introducción de una conectiva son sus constructores. La regla de eliminación no hace falta darla: es el recursor, que Lean genera a partir de los constructores.

```lean
#check @MyOr.rec
-- @MyOr.rec : ∀ {a b : Prop} {motive : MyOr a b → Prop},
--   (∀ (h : a), motive ⋯) → (∀ (h : b), motive ⋯) → ∀ (t : MyOr a b), motive t
```

Con un `motive` constante, `fun _ => c`, esto dice: de `a → c` y `b → c` se obtiene `MyOr a b → c`. Es la regla $\lor\text{E}$, el razonamiento por casos. En el capítulo 2 hubo que enunciar las reglas de eliminación una por una y confiar en que eran las adecuadas. Aquí se deducen de las de introducción: la eliminación de una conectiva es la afirmación de que sus reglas de introducción son las únicas.

## 23.7 Semántica relacional de `Expr`

### El lenguaje

Recordemos el lenguaje del capítulo 13. Las expresiones:

```lean
inductive Expr where
  | num (value : Int)
  | var (name : String)
  | add (left right : Expr)
  | sub (left right : Expr)
  | mul (left right : Expr)
  | div (left right : Expr)
```

Un entorno asigna valores a algunas variables, `Env := String → Option Int`. Y `eval env e` devuelve `.ok v` o un error, que puede ser una variable sin valor o una división entre cero. Todo ello está en el espacio de nombres `Evaluator` de `Cap13.lean`, que este capítulo importa. (El bloque anterior no se repite en `Cap23.lean`: es una cita.)

### Las reglas

¿Qué significa que una expresión $e$ valga $v$ en un entorno $\rho$? Lo escribiremos $\rho \vdash e \Downarrow v$, y lo definimos con una regla por cada forma de expresión:

$$\frac{}{\rho \vdash \mathsf{num}\ n \Downarrow n}\ (\text{Num}) \qquad\qquad \frac{\rho(x) = \mathsf{some}\ v}{\rho \vdash \mathsf{var}\ x \Downarrow v}\ (\text{Var})$$

$$\frac{\rho \vdash a \Downarrow x \qquad \rho \vdash b \Downarrow y}{\rho \vdash \mathsf{add}\ a\ b \Downarrow x + y}\ (\text{Add}) \qquad\qquad \frac{\rho \vdash a \Downarrow x \qquad \rho \vdash b \Downarrow y \qquad y \neq 0}{\rho \vdash \mathsf{div}\ a\ b \Downarrow x / y}\ (\text{Div})$$

Las de la resta y el producto son como la de la suma. Léelas en voz alta: un número vale lo que dice. Una variable vale lo que el entorno le asigne, si le asigna algo. Una suma vale la suma de lo que valgan sus dos partes. Un cociente vale el cociente de lo que valgan sus dos partes, siempre que la segunda no valga cero.

Es lo que escribiría un manual del lenguaje. No hay orden de evaluación, ni `Except`, ni `do`: nada de cómo se calcula. En Lean:

```lean
inductive BigStep (env : Env) : Expr → Int → Prop where
  | num (n : Int) : BigStep env (.num n) n
  | var (name : String) (v : Int) (h : env name = some v) : BigStep env (.var name) v
  | add {a b : Expr} {x y : Int} (ha : BigStep env a x) (hb : BigStep env b y) :
      BigStep env (.add a b) (x + y)
  | sub {a b : Expr} {x y : Int} (ha : BigStep env a x) (hb : BigStep env b y) :
      BigStep env (.sub a b) (x - y)
  | mul {a b : Expr} {x y : Int} (ha : BigStep env a x) (hb : BigStep env b y) :
      BigStep env (.mul a b) (x * y)
  | div {a b : Expr} {x y : Int} (ha : BigStep env a x) (hb : BigStep env b y) (hy : y ≠ 0) :
      BigStep env (.div a b) (x / y)
```

El entorno es un parámetro: ninguna regla lo cambia. La expresión y el valor son índices. Cada constructor es una de las reglas, con sus premisas como argumentos; las subexpresiones y los valores intermedios van entre llaves, porque se deducen de las premisas.

> **Definición (semántica de paso grande).** Una *semántica relacional* define el significado de un lenguaje con una relación inductiva entre programas y resultados. Se llama *de paso grande* (big-step) o *natural* cuando la relación une directamente una expresión con su valor final: `BigStep env e v` se lee «en el entorno `env`, la expresión `e` evalúa a `v`».

El nombre se opone a las semánticas *de paso pequeño*, que describen un solo paso de cálculo cada vez y obtienen el resultado final con un cierre como `Star`. El capítulo 24 usará esa idea con la máquina de pila.

### Derivaciones

La expresión de muestra del capítulo 13 era `sample`, que representa `1 + x * 3`, y `sampleEnv` daba a `x` el valor `5`. Que `sample` vale `16` es una derivación con la forma de la expresión:

```lean
theorem bigStep_sample : BigStep sampleEnv sample 16 :=
  .add (.num 1) (.mul (.var "x" 5 rfl) (.num 3))
```

La regla `var` pide una prueba de `sampleEnv "x" = some 5`, que es un cálculo: `rfl`. El tipo del término es `BigStep sampleEnv sample (1 + 5 * 3)`, y Lean acepta `16` porque el número se calcula. Con tácticas hay que decir qué valores tienen las partes, porque `16` se puede descomponer como suma de muchas maneras (Lean no adivina `?x` y `?y` en `?x + ?y = 16`, y `apply BigStep.add` a secas falla; tampoco `constructor` encuentra regla):

```lean
example : BigStep sampleEnv sample 16 := by
  apply BigStep.add (x := 1) (y := 15)
  · exact .num 1
  · apply BigStep.mul (x := 5) (y := 3)
    · exact .var "x" 5 rfl
    · exact .num 3
```

La sintaxis `(x := 1)` da un argumento por su nombre, como `(motive := …)` en la sección 18.4; aquí, dos argumentos implícitos del constructor.

### Lo que no tiene derivación

¿Y los errores? No hay reglas para ellos. Una expresión que falla es, sencillamente, una expresión que no evalúa a nada, y eso se demuestra por inversión:

```lean
theorem not_bigStep_unbound (v : Int) : ¬ BigStep Env.empty (.var "z") v := by
  intro h
  cases h with
  | var _ _ h => cases h
```

Una derivación para `.var "z"` solo puede terminar con la regla `var`, cuya premisa queda en el contexto:

```text
case var
v : Int
h : Env.empty "z" = some v
⊢ False
```

`Env.empty "z"` se calcula a `none`, y `none = some v` es una igualdad entre constructores distintos. Una igualdad es un predicado inductivo, y `cases h` es una inversión como cualquier otra: `refl` exigiría que `none` y `some v` fueran el mismo término. Ningún caso.

Lo mismo con una división entre el número cero, para cualquier numerador y en cualquier entorno:

```lean
theorem not_bigStep_div_zero (env : Env) (a : Expr) (v : Int) :
    ¬ BigStep env (.div a (.num 0)) v := by
  intro h
  cases h with
  | div ha hb hy =>
    cases hb
    exact hy rfl
```

La primera inversión deja las tres premisas de `div`:

```text
case div
env : Env
a : Expr
x✝ y✝ : Int
hy : y✝ ≠ 0
ha : BigStep env a x✝
hb : BigStep env (Expr.num 0) y✝
⊢ False
```

`hb` dice que `.num 0` evalúa a `y✝`. Su inversión, por la regla `num`, identifica `y✝` con `0`:

```text
case div.num
env : Env
a : Expr
x✝ : Int
ha : BigStep env a x✝
hy : 0 ≠ 0
⊢ False
```

Y `hy : 0 ≠ 0` aplicada a `rfl` da `False`.

## 23.8 `eval` es correcta y completa respecto a la semántica

Tenemos dos descripciones de lo que vale una expresión. `BigStep` es la definición: breve y sin detalles de cálculo. `eval` es el programa: decide un orden, propaga errores, se puede ejecutar. El teorema de esta sección dice que coinciden en todo lo que `BigStep` describe:

```text
BigStep env e v ↔ eval env e = .ok v
```

### Completitud: si hay derivación, `eval` la encuentra

```lean
theorem eval_of_bigStep {env : Env} {e : Expr} {v : Int} (h : BigStep env e v) :
    eval env e = .ok v := by
  induction h with
  | num n => rfl
  | var name v h => rw [eval, h]
  | add ha hb iha ihb =>
    rw [eval, iha, ihb]
    rfl
  | sub ha hb iha ihb =>
    rw [eval, iha, ihb]
    rfl
  | mul ha hb iha ihb =>
    rw [eval, iha, ihb]
    rfl
  | div ha hb hy iha ihb =>
    rw [eval, iha, ihb]
    simp [bind, Except.bind, hy]
    rfl
```

Inducción sobre la derivación, con un caso por regla. Tomemos `add`:

```text
case add
env : Env
e : Expr
v : Int
a✝ b✝ : Expr
x✝ y✝ : Int
ha : BigStep env a✝ x✝
hb : BigStep env b✝ y✝
iha : eval env a✝ = Except.ok x✝
ihb : eval env b✝ = Except.ok y✝
⊢ eval env (a✝.add b✝) = Except.ok (x✝ + y✝)
```

Las dos premisas de la regla son derivaciones, y hay una hipótesis de inducción por cada una: `eval` da el valor correcto en las dos partes. (`a✝.add b✝` es `Expr.add a✝ b✝`; los nombres con cruz son los argumentos implícitos de la regla.) Los tres tiempos del capítulo 22: `rw [eval]` despliega la ecuación de `eval` para la suma, y las hipótesis sustituyen las dos llamadas:

```text
case add
env : Env
e : Expr
v : Int
a✝ b✝ : Expr
x✝ y✝ : Int
ha : BigStep env a✝ x✝
hb : BigStep env b✝ y✝
iha : eval env a✝ = Except.ok x✝
ihb : eval env b✝ = Except.ok y✝
⊢ (do
      let x ← Except.ok x✝
      let y ← Except.ok y✝
      pure (x + y)) =
    Except.ok (x✝ + y✝)
```

Un bloque `do` cuyos pasos son todos `Except.ok` de algo. El `>>=` de `Except`, aplicado a un `.ok`, pasa el valor a lo que sigue (sección 12.3), así que el bloque se calcula a `Except.ok (x✝ + y✝)`: `rfl`.

En el caso `div` hay un `if`:

```text
⊢ (do
      let x ← Except.ok x✝
      let y ← Except.ok y✝
      if y = 0 then throw EvalError.divByZero else pure (x / y)) =
    Except.ok (x✝ / y✝)
```

(Mostramos solo la meta; el contexto es el de antes, más `hy : y✝ ≠ 0`.) Aquí `rfl` no basta, porque para elegir la rama del `if` hay que saber que `y✝` no es cero, y eso no se calcula: está en la hipótesis `hy`, la tercera premisa de la regla. `simp [bind, Except.bind, hy]` despliega el `>>=` y usa `hy` para quedarse con la rama `else`:

```text
⊢ pure (x✝ / y✝) = Except.ok (x✝ / y✝)
```

La premisa `y ≠ 0` de la regla y la comprobación `if y = 0` del programa se encuentran en este punto.

### Corrección: si `eval` da un valor, hay derivación

En la otra dirección no hay derivación sobre la que inducir. La inducción es sobre la expresión, con `generalizing v`, porque el valor de las subexpresiones no es el de la expresión entera. El esquema de cada caso es el mismo: mirar qué devolvió `eval` en las partes, descartar los errores por inversión, y aplicar la regla. Para la división necesitamos una táctica más.

> **Nuevo concepto (`by_cases`).** `by_cases h : p` divide la prueba en dos metas: en la primera hay una hipótesis `h : p`; en la segunda, `h : ¬p`.
>
> ```lean
> example (y : Int) : y = 0 ∨ y ≠ 0 := by
>   by_cases hy : y = 0
>   · exact .inl hy
>   · exact .inr hy
> ```
>
> Aquí `p` es una igualdad entre enteros, que es decidible, y `by_cases` es el análisis por casos de la sección 21.2, el de `if h : p then … else …`. Para proposiciones cualesquiera es otra historia, que contará el capítulo 25.

```lean
theorem bigStep_of_eval {env : Env} {e : Expr} {v : Int} (h : eval env e = .ok v) :
    BigStep env e v := by
  induction e generalizing v with
  | num n =>
    cases h
    exact .num n
  | var name =>
    rw [eval] at h
    cases hv : env name with
    | none =>
      rw [hv] at h
      cases h
    | some w =>
      rw [hv] at h
      cases h
      exact .var name _ hv
  | add a b iha ihb =>
    rw [eval] at h
    cases ha : eval env a with
    | error err =>
      rw [ha] at h
      cases h
    | ok x =>
      cases hb : eval env b with
      | error err =>
        rw [ha, hb] at h
        cases h
      | ok y =>
        rw [ha, hb] at h
        cases h
        exact .add (iha ha) (ihb hb)
  | div a b iha ihb =>
    rw [eval] at h
    cases ha : eval env a with
    | error err =>
      rw [ha] at h
      cases h
    | ok x =>
      cases hb : eval env b with
      | error err =>
        rw [ha, hb] at h
        cases h
      | ok y =>
        rw [ha, hb] at h
        by_cases hy : y = 0
        · subst hy
          cases h
        · simp [bind, Except.bind, hy] at h
          cases h
          exact .div (iha ha) (ihb hb) hy
```

(En `Cap23.lean` la prueba continúa con los casos `sub` y `mul`, idénticos al de `add` salvo por el nombre de la regla.)

**El caso `num`.** La hipótesis es una igualdad que el kernel sabe calcular:

```text
case num
env : Env
n v : Int
h : eval env (Expr.num n) = Except.ok v
⊢ BigStep env (Expr.num n) v
```

`eval env (.num n)` es `Except.ok n`, de modo que `h` dice `Except.ok n = Except.ok v`. `cases h` la invierte: para que `refl` encaje, `v` tiene que ser `n`.

```text
case num.refl
env : Env
n : Int
⊢ BigStep env (Expr.num n) n
```

**El caso `var`.** Tras desplegar, `h` contiene el `match` de `eval`:

```text
case var
env : Env
name : String
v : Int
h :
  (match env name with
    | some value => Except.ok value
    | none => Except.error (EvalError.unboundVar name)) =
    Except.ok v
⊢ BigStep env (Expr.var name) v
```

Hay que saber qué es `env name`. `cases hv : env name with` hace el análisis por casos y, además, guarda en `hv` la ecuación que dice en qué caso estamos. Es una variante de `cases` que no habíamos usado: sirve cuando lo que se analiza no es una variable sino una expresión, y después hará falta recordar cuánto valía. En el caso `none`, tras reescribir `h` con `hv`:

```text
case var.none
env : Env
name : String
v : Int
h :
  (match none with
    | some value => Except.ok value
    | none => Except.error (EvalError.unboundVar name)) =
    Except.ok v
hv : env name = none
⊢ BigStep env (Expr.var name) v
```

`h` dice ahora, una vez calculado el `match`, que un `Except.error` es igual a un `Except.ok`. Constructores distintos: `cases h` cierra la meta. En el caso `some w`, `h` dice `Except.ok w = Except.ok v`, la inversión identifica `v` con `w`, y `hv` es justo la premisa que pide la regla `var`.

**El caso `add`.** El estado inicial muestra las hipótesis de inducción generalizadas:

```text
case add
env : Env
a b : Expr
iha : ∀ {v : Int}, eval env a = Except.ok v → BigStep env a v
ihb : ∀ {v : Int}, eval env b = Except.ok v → BigStep env b v
v : Int
h : eval env (a.add b) = Except.ok v
⊢ BigStep env (a.add b) v
```

Se despliega `eval` en `h` y se pregunta qué dio `eval env a`. Si dio un error:

```text
case add.error
env : Env
a b : Expr
iha : ∀ {v : Int}, eval env a = Except.ok v → BigStep env a v
ihb : ∀ {v : Int}, eval env b = Except.ok v → BigStep env b v
v : Int
err : EvalError
h :
  (do
      let x ← Except.error err
      let y ← eval env b
      pure (x + y)) =
    Except.ok v
ha : eval env a = Except.error err
⊢ BigStep env (a.add b) v
```

Un bloque `do` cuyo primer paso es un error se calcula a ese error, y `h` vuelve a igualar un `error` con un `ok`: imposible. Es el momento en que la prueba usa que `>>=` propaga los errores. Si las dos partes dieron `ok`:

```text
case add.ok.ok
env : Env
a b : Expr
iha : ∀ {v : Int}, eval env a = Except.ok v → BigStep env a v
ihb : ∀ {v : Int}, eval env b = Except.ok v → BigStep env b v
v x : Int
ha : eval env a = Except.ok x
y : Int
h :
  (do
      let x ← Except.ok x
      let y ← Except.ok y
      pure (x + y)) =
    Except.ok v
hb : eval env b = Except.ok y
⊢ BigStep env (a.add b) v
```

`h` se calcula a `Except.ok (x + y) = Except.ok v`, y su inversión sustituye `v`:

```text
case add.ok.ok.refl
env : Env
a b : Expr
iha : ∀ {v : Int}, eval env a = Except.ok v → BigStep env a v
ihb : ∀ {v : Int}, eval env b = Except.ok v → BigStep env b v
x : Int
ha : eval env a = Except.ok x
y : Int
hb : eval env b = Except.ok y
⊢ BigStep env (a.add b) (x + y)
```

La meta es la conclusión de la regla `add`, y sus premisas salen de las hipótesis de inducción: `iha ha : BigStep env a x`, `ihb hb : BigStep env b y`. Por esto había que guardar `ha` y `hb`.

**El caso `div`.** Igual hasta el final, donde `h` contiene el `if`. Con `by_cases hy : y = 0`: si `y` es cero, `subst` lo sustituye, el `if` se calcula a `throw`, y `h` es otra vez imposible. Si no lo es:

```text
case neg
env : Env
a b : Expr
iha : ∀ {v : Int}, eval env a = Except.ok v → BigStep env a v
ihb : ∀ {v : Int}, eval env b = Except.ok v → BigStep env b v
v x : Int
ha : eval env a = Except.ok x
y : Int
hb : eval env b = Except.ok y
hy : ¬y = 0
h : pure (x / y) = Except.ok v
⊢ BigStep env (a.div b) v
```

`simp` ha usado `hy` para simplificar `h`, la inversión identifica `v` con `x / y`, y la regla `div` recibe sus tres premisas. La tercera es `hy`.

### El teorema

```lean
theorem bigStep_iff_eval (env : Env) (e : Expr) (v : Int) :
    BigStep env e v ↔ eval env e = .ok v :=
  ⟨eval_of_bigStep, bigStep_of_eval⟩
```

¿Qué hemos ganado? Tres cosas.

**Una especificación.** Sabemos que `eval` hace lo que dicen seis reglas que caben en media página y que se pueden revisar una a una. Si mañana hay otro evaluador, se medirá contra las reglas.

**Teoremas sobre la semántica, gratis.** Por ejemplo, que es determinista: una expresión no evalúa a dos valores distintos. Con las reglas habría que demostrarlo por inducción (es el ejercicio 23.8). Con el teorema, sale de que `eval` es una función (los `have` van sin tipo: `have` toma entonces el del término):

```lean
theorem bigStep_deterministic {env : Env} {e : Expr} {v w : Int}
    (hv : BigStep env e v) (hw : BigStep env e w) : v = w := by
  have h₁ := eval_of_bigStep hv
  have h₂ := eval_of_bigStep hw
  rw [h₁] at h₂
  cases h₂
  rfl
```

```text
env : Env
e : Expr
v w : Int
hv : BigStep env e v
hw : BigStep env e w
h₁ : eval env e = Except.ok v
h₂ : Except.ok v = Except.ok w
⊢ v = w
```

**Derivaciones, gratis.** En la otra dirección, para probar que una expresión concreta evalúa a un valor ya no hay que construir la derivación a mano. Se calcula:

```lean
example : BigStep sampleEnv sample 16 := by
  rw [bigStep_iff_eval]
  rfl
```

Queda decir con precisión lo que el teorema *no* afirma. `BigStep` solo habla de las evaluaciones que terminan bien. Si `eval env e` es un error, el teorema dice que ningún `v` cumple `BigStep env e v`, y nada más. No dice que el error sea el adecuado: un `eval` que devolviera `divByZero` ante una variable sin valor cumpliría `bigStep_iff_eval` igual. Para excluirlo habría que añadir a la semántica reglas para los errores, con un segundo juicio. Una especificación dice lo que dice, y conviene leerla antes de celebrar el teorema.

Por último, los axiomas:

```lean
#print axioms isEven_four
-- 'isEven_four' does not depend on any axioms
#print axioms IsEven.add
-- 'IsEven.add' does not depend on any axioms
#print axioms not_isEven_one
-- 'not_isEven_one' depends on axioms: [propext]
#print axioms Le.trans
-- 'Le.trans' does not depend on any axioms
#print axioms Evaluator.bigStep_iff_eval
-- 'Evaluator.bigStep_iff_eval' depends on axioms: [propext]
```

Construir derivaciones y hacer inducción sobre ellas no usa axiomas. `propext` aparece en `bigStep_iff_eval` por `simp`, como en el capítulo 21, y también en `not_isEven_one`, donde no hay ningún `simp`: lo introduce `cases` cuando, para comparar índices como `1` y `n + 2`, tiene que quitar un sucesor a cada lado: usa un lema de la biblioteca que depende de `propext`. En `not_le_one_zero` un lado es `0` y basta ver que los constructores son distintos, así que no depende de ninguno. También lo introduce `rw` con una equivalencia, como en `isEven_iff`. Es un detalle de la implementación de la táctica, no del razonamiento. Ninguna de estas pruebas usa `Classical.choice`.

## Ejercicios

Las plantillas están en `codigo/Cap23_Ejercicios.lean`, que importa `Cap23` y tiene por tanto disponibles todas las definiciones y teoremas del capítulo. Las soluciones están en [F-soluciones-23.md](F-soluciones-23.md).

**Ejercicio 23.1 (★).** Demuestra `IsEven 6` dos veces: con un término y con tácticas. Después demuestra `¬ IsEven 5` por inversión. ¿Cuántos `cases` hacen falta, y por qué?

**Ejercicio 23.2 (★★).** Define un predicado inductivo `IsOdd : Nat → Prop` con dos reglas, a imagen de `IsEven`. Demuestra:

```lean
theorem isOdd_three : IsOdd 3 := sorry

theorem not_isOdd_zero : ¬ IsOdd 0 := sorry

theorem IsOdd.of_isEven {n : Nat} (h : IsEven n) : IsOdd (n + 1) := sorry

theorem IsEven.of_isOdd {n : Nat} (h : IsOdd n) : IsEven (n + 1) := sorry
```

**Ejercicio 23.3 (★★).** Demuestra que el siguiente de un par no es par. Decide primero sobre qué haces la inducción.

```lean
theorem IsEven.not_succ {n : Nat} (h : IsEven n) : ¬ IsEven (n + 1) := sorry
```

**Ejercicio 23.4 (★★).** Sobre la relación `Le` del capítulo:

```lean
theorem Le.succ_succ {m n : Nat} (h : Le m n) : Le (m + 1) (n + 1) := sorry

theorem Le.exists_add {m n : Nat} (h : Le m n) : ∃ k, n = m + k := sorry

theorem Le.not_succ_self (n : Nat) : ¬ Le (n + 1) n := sorry
```

Para el tercero, prueba primero con `cases` y observa qué meta queda. Después usa el segundo.

**Ejercicio 23.5 (★).** Define la conjunción como predicado inductivo, `MyAnd (a b : Prop) : Prop`, con una regla, y demuestra `MyAnd a b ↔ a ∧ b`. Demuestra también la transitividad de `MyEq`. Por último, pide el tipo de `MyAnd.rec` y compáralo con el de `MyOr.rec` de la sección 23.6: ¿a qué universo va cada `motive`? ¿Con qué sección del capítulo 17 tiene que ver la diferencia?

```lean
theorem MyEq.trans {α : Type} {a b c : α} (h₁ : MyEq a b) (h₂ : MyEq b c) : MyEq a c := sorry
```

**Ejercicio 23.6 (★★★).** Demuestra que el cierre reflexivo-transitivo de `Next` es `Le`:

```lean
theorem star_of_le {m n : Nat} (h : Le m n) : Star Next m n := sorry

theorem le_of_star {m n : Nat} (h : Star Next m n) : Le m n := sorry
```

Las reglas `step` de las dos relaciones añaden el paso por extremos distintos: la de `Le`, al final; la de `Star`, al principio. Necesitarás `Star.trans` en una dirección y `Le.trans` en la otra.

**Ejercicio 23.7 (★★).** Con la semántica de la sección 23.7 (dentro de `namespace Evaluator`):

1. Construye una derivación de que `(x - y) / 3` evalúa a `1` en `sampleEnv`, donde `x` vale `5` e `y` vale `2`.
2. Demuestra estos dos lemas de inversión:

```lean
theorem BigStep.var_inv {env : Env} {name : String} {v : Int}
    (h : BigStep env (.var name) v) : env name = some v := sorry

theorem BigStep.add_inv {env : Env} {a b : Expr} {v : Int} (h : BigStep env (.add a b) v) :
    ∃ x y, BigStep env a x ∧ BigStep env b y ∧ v = x + y := sorry
```

**Ejercicio 23.8 (★★★).** Demuestra que la semántica es determinista sin usar `eval`: por inducción sobre la primera derivación e inversión de la segunda.

```lean
theorem bigStep_det {env : Env} {e : Expr} {v w : Int}
    (hv : BigStep env e v) (hw : BigStep env e w) : v = w := sorry
```

Intenta primero `induction hv` sin más y mira la hipótesis de inducción del caso `add`. ¿Qué le falta? Cuando termines, compara los axiomas de tu prueba con los de `bigStep_deterministic`.

## Resumen

- Un predicado inductivo es una declaración `inductive P : … → Prop`. Sus constructores son reglas de inferencia: los argumentos son las premisas, y el tipo de retorno, la conclusión. Una prueba de `P a` es una derivación, y no hay más pruebas que las que se construyen con las reglas.
- Una derivación se construye aplicando constructores, como término o con `apply`, `exact` y `constructor`.
- Una función a `Bool` calcula; un predicado inductivo describe. El predicado no necesita ser decidible ni terminar, y suele ser más fácil de dar por bueno. Lo deseable es tener ambos y un teorema `↔` entre ellos.
- `induction h`, con `h : P a`, es la inducción sobre la derivación: un caso por regla, y una hipótesis de inducción por cada premisa que sea una prueba de `P`.
- `cases h` es la inversión: averigua de qué reglas pudo salir `h`, descarta las que no encajan con los índices y entrega las premisas de las demás. Si no encaja ninguna, cierra la meta; así se prueban las negaciones.
- Los parámetros de una familia son fijos; los índices los elige cada constructor. `induction` necesita que los índices sean variables; `cases`, no.
- `≤` sobre `Nat` es una relación inductiva con dos reglas, `refl` y `step`. El cierre reflexivo-transitivo `Star r` define «llegar en cero o más pasos de `r`».
- `∧`, `∨`, `↔`, `True`, `False`, `∃` y `=` son tipos inductivos en `Prop`. Sus reglas de introducción son los constructores, y la de eliminación es el recursor.
- `BigStep env e v` es la semántica de paso grande de `Expr`: seis reglas, sin reglas para los errores.
- `BigStep env e v ↔ eval env e = .ok v`. Una dirección va por inducción sobre la derivación; la otra, por inducción sobre la expresión, analizando los resultados parciales de `eval` e invirtiendo las igualdades imposibles.
- `by_cases h : p` divide en los casos `p` y `¬p`.

## Conceptos introducidos

- Predicado inductivo, relación inductiva; `inductive … : … → Prop`; constructores como reglas de inferencia; `IsEven`, `IsEven.zero`, `IsEven.add_two` (sección 23.1)
- Derivación como término y con tácticas; `isEven : Nat → Bool` frente a `IsEven`; un predicado inductivo no tiene instancia de `Decidable` (sección 23.2)
- Inducción sobre la derivación (`induction h with`); inversión (`cases h`); negaciones por inversión; error `Index in target's type is not a variable`; `IsEven.exists_double`, `isEven_double`, `IsEven.add`, `not_isEven_one`, `IsEven.of_add_two`, `not_isEven_three`, `isEven_iff`; programa correcto y completo respecto a una especificación (sección 23.3)
- Parámetro e índice (definición completa); `IsEven.rec` con `motive` dependiente del índice; `MyEq`, `MyEq.symm`, `MyEq.subst` por inversión (sección 23.4)
- `Nat.le`, `Nat.le.refl`, `Nat.le.step`; `Le`, `Le.zero`, `Le.trans`, `le_iff`; cierre reflexivo-transitivo, `Star`, `Star.single`, `Star.trans`; `Next` (sección 23.5)
- Las conectivas como predicados inductivos; `MyOr`, `MyFalse`; la eliminación como recursor (sección 23.6)
- Semántica relacional, de paso grande (y de paso pequeño, solo nombrada); `BigStep`; `not_bigStep_unbound`, `not_bigStep_div_zero` (sección 23.7)
- `eval_of_bigStep`, `bigStep_of_eval`, `bigStep_iff_eval`, `bigStep_deterministic`; `cases h : e with`; `by_cases` (para proposiciones decidibles); alcance de la especificación (sección 23.8)
