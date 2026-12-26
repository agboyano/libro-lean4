# Capítulo 25. Lógica clásica en Lean

## Objetivos de aprendizaje

Al terminar este capítulo sabrás:

- declarar un axioma con `axiom`, explicar qué arriesga quien lo hace, y enunciar los tres axiomas de la biblioteca de Lean: `propext`, `Quot.sound` y `Classical.choice`;
- usar `propext` y `funext` para demostrar igualdades entre proposiciones y entre funciones, y explicar por qué no son principios clásicos;
- explicar qué hace `Classical.choice`, por qué salta la restricción de eliminación, y cómo se obtiene de él el tercero excluido (teorema de Diaconescu);
- demostrar con `Classical.em`, `Classical.byContradiction` y `by_cases` enunciados que no tienen prueba constructiva;
- distinguir entre saber que `p ∨ ¬p` (`Classical.em`) y poder decidirlo (`Decidable`), y predecir cuándo una prueba con `by_cases` depende de axiomas;
- reconocer cuándo una definición debe marcarse `noncomputable` y qué se pierde al hacerlo;
- auditar un desarrollo con `#print axioms` e interpretar cada cosa que puede aparecer en la lista;
- decidir, ante un problema concreto, si importa que la prueba sea constructiva.

## Prerrequisitos

Del registro de conceptos, este capítulo usa:

- del [capítulo 5](05-intuicionista-y-clasica.md): la diferencia entre lógica intuicionista y clásica, la lectura BHK de la disyunción, y los tres principios equivalentes (tercero excluido, doble negación, ley de Peirce);
- del [capítulo 14](14-conectivas-en-lean.md): el intento fallido de `excluded_middle` y las pruebas con el principio clásico como hipótesis (sección 14.8);
- del [capítulo 15](15-universos.md): `Prop`, la irrelevancia de pruebas y el kernel;
- del [capítulo 17](17-pares-dependientes.md): `∃`, la restricción de eliminación (17.5), `Nonempty` e `Inhabited` (17.6), y el enunciado `¬(∀ x, p x) → ∃ x, ¬p x`, que quedó sin demostrar (17.7);
- del [capítulo 18](18-igualdad.md): la igualdad, `rfl` y la igualdad definicional;
- del [capítulo 21](21-automatizacion.md): `Decidable`, `decide`, `Decidable.em`, `simp`, `omega`, `grind` y `#print axioms`;
- del [capítulo 23](23-predicados-inductivos.md): `by_cases` para proposiciones decidibles;
- del [capítulo 24](24-verificacion.md): la base de confianza (sección 24.7).

El código está en `codigo/Cap25.lean`, comprobado con la toolchain `leanprover/lean4:v4.36.0`. El archivo no importa nada, y todo él está dentro de `namespace Ch25`, para que nuestros nombres no choquen con los de la biblioteca.

## Motivación: la puerta que dejamos cerrada

Veinte capítulos atrás, el capítulo 5 empezó con una demostración que cualquier matemático daría por buena y que ningún programador sabría ejecutar: existen dos irracionales $a$ y $b$ con $a^b$ racional, porque $\sqrt{2}^{\sqrt{2}}$ «o es racional o no lo es». El capítulo terminó con una promesa sobre Lean: constructivo por defecto, lo clásico como axioma, y un registro de quién usa qué.

Desde entonces hemos tropezado con esa frontera varias veces. En la sección 14.8, `excluded_middle` no se pudo escribir. En la 17.7, `¬(∀ x, p x) → ∃ x, ¬p x` se quedó sin prueba. En la 21.7 vimos que `grind` usa un axioma llamado `Classical.choice` para probar igualdades triviales, y que `simp` demuestra `¬¬p → p` sin pestañear. Y en los tres últimos capítulos, muchos `#print axioms` han devuelto una lista con nombres que no hemos explicado.

Toca abrir la puerta. Este capítulo presenta los axiomas de Lean, uno por uno, y dice qué afirma cada uno, de dónde sale el tercero excluido, cómo se usa, y qué se paga. El precio no es la verdad de lo demostrado: la lógica clásica es la de la matemática corriente, y nadie duda de ella. El precio es el que anunció el capítulo 5. Una prueba clásica de «existe» no entrega el testigo, y una definición clásica no se puede ejecutar. Lean lleva la cuenta de las dos cosas, y aprender a leer esa cuenta es el objetivo práctico del capítulo.

## 25.1 Lo que no pudimos demostrar en el capítulo 14

El teorema existe en la biblioteca desde el primer día:

```lean
#check Classical.em
-- Classical.em (p : Prop) : p ∨ ¬p
```

Para cualquier proposición `p`, una prueba de `p ∨ ¬p`. Con ella, lo que en la sección 14.8 solo pudimos demostrar suponiendo el principio como hipótesis se demuestra sin suponer nada. La eliminación de la doble negación:

```lean
theorem dne (p : Prop) : ¬¬p → p :=
  fun h => (Classical.em p).elim (fun hp => hp) (fun hnp => absurd hnp h)
```

Análisis por casos sobre `Classical.em p`. Si `p` vale, es lo que se pide. Si vale `¬p`, contradice la hipótesis `h : ¬¬p`. Es la derivación de la sección 5.4, con `Classical.em` en el papel de la regla (TE).

¿De dónde sale? Sabemos que no puede ser un término hecho solo con funciones, pares y análisis por casos: el capítulo 5 explicó que un término así tendría que decidir cualquier pregunta. Preguntemos:

```lean
#print axioms dne
-- 'Ch25.dne' depends on axioms: [propext, Classical.choice, Quot.sound]
```

Tres axiomas. `Classical.em` no es uno de ellos: es un teorema, demostrado a partir de los tres. Las tres secciones siguientes explican qué es un axioma, qué dice cada uno de estos, y cómo se llega de ellos al tercero excluido.

## 25.2 Axiomas en Lean: `axiom`, y los tres del núcleo

### La orden `axiom`

Hasta ahora, toda constante que hemos declarado con `def` o con `theorem` ha tenido un término detrás: una definición, o una prueba. La orden `axiom` declara una constante sin término.

```lean
axiom myEm : ∀ p : Prop, p ∨ ¬p
```

A partir de esta línea existe `myEm`, con ese tipo, y el kernel lo acepta sin pedir nada a cambio. Es el oráculo del capítulo 5, hecho oficial. Se usa como cualquier otra constante:

```lean
theorem dne_of_myEm (p : Prop) : ¬¬p → p :=
  fun h => (myEm p).elim (fun hp => hp) (fun hnp => absurd hnp h)

#print axioms dne_of_myEm
-- 'Ch25.dne_of_myEm' depends on axioms: [myEm]
```

Y queda registrado. `#print axioms` recorre todo aquello de lo que depende el teorema y lista los axiomas que encuentra.

> **Definición (`axiom`).** `axiom c : T` declara una constante `c` de tipo `T` sin dar un término. El kernel la admite sin comprobación. Todo teorema que use `c`, directamente o a través de otros, depende de ella, y `#print axioms` lo muestra.

Nada impide declarar un axioma falso:

```lean
axiom bad : False

theorem one_eq_two : 1 = 2 := bad.elim

#print axioms one_eq_two
-- 'Ch25.one_eq_two' depends on axioms: [bad]
```

Con `bad` en el entorno, todo es demostrable. Lean no avisa, porque no tiene cómo saber que un axioma es contradictorio: `False` es un caso evidente, pero un axioma de aspecto razonable puede serlo de manera mucho menos visible. Lo único que hace es dejar constancia. Por eso un axioma propio es la línea más peligrosa que se puede escribir en un desarrollo, y por eso la lista de `#print axioms` de un teorema que quieras dar por bueno no debería contener ninguno. La regla práctica: no declares axiomas. Si necesitas suponer algo, ponlo como hipótesis del teorema, como hicimos en la sección 14.8; así la suposición viaja en el enunciado, a la vista.

### Los tres de la biblioteca

Lean, sin bibliotecas añadidas, declara tres axiomas:

```lean
#print propext
-- axiom propext : ∀ {a b : Prop}, (a ↔ b) → a = b
#check @Quot.sound
-- @Quot.sound : ∀ {α : Sort u_1} {r : α → α → Prop} {a b : α}, r a b → Quot.mk r a = Quot.mk r b
#print Classical.choice
-- axiom Classical.choice.{u} : {α : Sort u} → Nonempty α → α
```

| Axioma | Qué afirma, en una frase | Sección |
|---|---|---|
| `propext` | dos proposiciones equivalentes son iguales | 25.3 |
| `Quot.sound` | en un tipo cociente, los elementos relacionados son iguales | 25.3 |
| `Classical.choice` | de un tipo no vacío se puede tomar un elemento | 25.4 |

Mathlib, la biblioteca matemática del capítulo 26, no añade ninguno más: toda la matemática formalizada en ella descansa sobre estos tres.

Conviene separar los axiomas de lo que no lo es. Los tipos inductivos, sus recursores, las funciones y los universos son *reglas* de la teoría: lo que el kernel sabe hacer (sección 15.8). Un axioma es un añadido a esas reglas, una constante más. Por eso una prueba hecha solo con constructores, `fun`, aplicaciones y `rfl` responde `does not depend on any axioms` (con la salvedad del capítulo 23: un `match` o un `cases` sobre índices numéricos puede traer `propext`).

Hay un cuarto nombre declarado con `axiom`, `sorryAx`, que es lo que deja un `sorry`. No es un axioma en el sentido de este capítulo, sino la marca de una prueba sin terminar; la sección 25.8 vuelve sobre ella.

## 25.3 `propext` y `funext`

Los dos primeros axiomas no tienen que ver con la lógica clásica. Tratan de la igualdad: dicen cuándo dos cosas que se comportan igual *son* iguales.

### Extensionalidad de proposiciones

`a ↔ b` dice que `a` y `b` son equivalentes: cada una implica la otra. `a = b` dice que son la misma proposición. Sin axiomas, lo segundo es mucho más fuerte que lo primero: `p ∧ q` y `q ∧ p` son equivalentes, pero no son iguales por definición, y sin axiomas no hay manera de demostrar que sean iguales. `propext` borra la diferencia.

```lean
theorem and_comm_eq (p q : Prop) : (p ∧ q) = (q ∧ p) :=
  propext ⟨fun ⟨hp, hq⟩ => ⟨hq, hp⟩, fun ⟨hq, hp⟩ => ⟨hp, hq⟩⟩

#print axioms and_comm_eq
-- 'Ch25.and_comm_eq' depends on axioms: [propext]
```

¿Para qué sirve una igualdad entre proposiciones? Para reescribir. Con `h : a = b`, `rw [h]` sustituye `a` por `b` en cualquier lugar de la meta, por dentro de otras fórmulas:

```lean
example (p q : Prop) (h : (q ∧ p) → False) : (p ∧ q) → False := by
  rw [and_comm_eq]
  exact h
```

Es lo que hace `simp` continuamente: sus lemas son equivalencias, y para aplicarlas en mitad de una fórmula las convierte en igualdades con `propext`. De ahí el `[propext]` que aparece tras casi cualquier `simp` desde la sección 21.7.

> **Definición (`propext`).** *Extensionalidad de proposiciones*: `propext : (a ↔ b) → a = b`. Dos proposiciones con las mismas condiciones de verdad son iguales. Es un axioma.

### Extensionalidad de funciones

La pregunta análoga para funciones: si `f x = g x` para todo `x`, ¿es `f = g`? A veces la respuesta es un cálculo:

```lean
example : (fun n : Nat => n + 0) = (fun n => n) := rfl
```

`n + 0` se reduce a `n`, así que las dos funciones son definicionalmente iguales. Pero al otro lado no:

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

`0 + n = n` es cierto para todo `n`, pero es un teorema que se demuestra por recursión sobre `n` (sección 18.6), no un cálculo, y el kernel no ve que los dos cuerpos coincidan. Hace falta un principio que pase de «iguales en cada punto» a «iguales»:

```lean
#check @funext
-- @funext : ∀ {α : Sort u_1} {β : α → Sort u_2} {f g : (x : α) → β x}, (∀ (x : α), f x = g x) → f = g
```

```lean
theorem zero_add_fun : (fun n : Nat => 0 + n) = (fun n => n) :=
  funext fun n => Nat.zero_add n
```

> **Definición (`funext`).** *Extensionalidad de funciones*: si `f x = g x` para todo `x`, entonces `f = g`. Dos funciones que dan los mismos resultados son iguales, se calculen como se calculen.

En Lean, `funext` no es un axioma. Es un teorema:

```lean
#print axioms zero_add_fun
-- 'Ch25.zero_add_fun' depends on axioms: [Quot.sound]
#print axioms funext
-- 'funext' depends on axioms: [Quot.sound]
```

Se demuestra a partir del segundo axioma de la lista, que habla de otra cosa.

### Cocientes, en dos párrafos

Un *tipo cociente* se obtiene de un tipo `α` y una relación `r` sobre él, declarando iguales los elementos relacionados. Es la construcción con la que las matemáticas definen las fracciones (pares de enteros, con $\frac{1}{2}$ y $\frac{2}{4}$ identificados) o los enteros módulo $n$. Lean la trae incorporada:

```lean
#print Quot
-- Quotient primitive Quot.{u} : {α : Sort u} → (α → α → Prop) → Sort u
#check @Quot.mk
-- @Quot.mk : {α : Sort u_1} → (r : α → α → Prop) → α → Quot r
#check @Quot.lift
-- @Quot.lift : {α : Sort u_1} →
--   {r : α → α → Prop} → {β : Sort u_2} → (f : α → β) → (∀ (a b : α), r a b → f a = f b) → Quot r → β
```

`Quot r` es el tipo cociente. `Quot.mk r a` es el elemento de `Quot r` que representa a `a` (su *clase*). `Quot.lift` define una función sobre el cociente a partir de una función `f` sobre `α`, y exige una prueba de que `f` no distingue elementos relacionados. Estas tres piezas, y una cuarta que no usaremos (`Quot.ind`, el principio de inducción), son primitivas del kernel, con su regla de cálculo, y no son axiomas. El axioma es `Quot.sound`: si `r a b`, entonces `Quot.mk r a = Quot.mk r b`. Es la frase «los relacionados son iguales», que es lo que hace que el cociente sea un cociente.

No usaremos cocientes en este libro. Aparecen aquí porque `Quot.sound` es la respuesta a «¿de qué depende `funext`?», y porque Mathlib los usa en todas partes: un multiconjunto, por ejemplo, es una lista salvo permutación, el cociente de `List α` por una relación como la `Perm` del capítulo 24.

> **Para profundizar.** La prueba de `funext` a partir de los cocientes es breve y sorprendente. Se toma la relación «`f` y `g` coinciden en todos los puntos» sobre el tipo de las funciones y se forma el cociente. Si `f` y `g` coinciden en todo punto, `Quot.sound` dice que sus clases son iguales. Por otra parte, «aplicar a `x`» es una operación que respeta la relación, así que con `Quot.lift` se define sobre las clases; con ella se reconstruye, a partir de una clase, una función. Aplicada a las clases de `f` y de `g`, que son iguales, da el mismo resultado; y ese resultado es, por la regla de cálculo de `Quot.lift` y un paso η, `f` en un caso y `g` en el otro.

### ¿Son clásicos?

La sección 21.7 afirmó que `propext` y `Quot.sound` «no alteran el carácter constructivo de una prueba», y dejó la justificación para aquí. Son tres observaciones.

**No dan el tercero excluido.** De `propext` y `Quot.sound` solos no se deduce `p ∨ ¬p`. Esto es un hecho sobre la teoría y no un teorema que se pueda escribir dentro de Lean; se demuestra desde fuera de ella, construyendo *modelos*: interpretaciones de la teoría en las que valen todas sus reglas y falla el tercero excluido. Lo que sí puedes comprobar es que en todo el libro, hasta este capítulo, ninguna prueba con solo esos dos axiomas ha establecido un principio clásico.

**No fabrican datos.** Los dos concluyen una igualdad, que es una proposición. Ninguno entrega un testigo, ni elige una rama de una disyunción, ni decide nada. Lo que dicen es que ciertas cosas que ningún programa puede distinguir (dos proposiciones equivalentes, dos funciones con los mismos resultados) no las distingue tampoco la igualdad. Un intuicionista puede aceptarlos sin renunciar a nada de lo que el capítulo 5 puso en juego: la propiedad de la disyunción y la del testigo siguen valiendo.

**Lo que sí cuestan.** En Lean son constantes sin regla de cálculo. Si, al evaluar un término, el kernel se encuentra con que debe transportar un dato a lo largo de una igualdad obtenida con `propext`, se detiene: no hay nada que desplegar. Ocurre rara vez, y solo afecta al cálculo dentro del kernel (`rfl`, `decide`), nunca al programa compilado, que borra las pruebas. Hay teorías de tipos más recientes en las que estos dos principios son teoremas con contenido computacional; en Lean se optó por la sencillez del kernel.

Así que la lista `[propext, Quot.sound]` que deja `omega` no convierte una prueba en clásica. La línea que este capítulo vigila es la del tercer axioma.

## 25.4 `Classical.choice` y el teorema de Diaconescu

### De saber que hay a tener uno

En la sección 17.6 aparecieron dos maneras de decir que un tipo tiene elementos. `Inhabited α` guarda uno: es un dato. `Nonempty α` es la proposición de que hay alguno:

```lean
#print Nonempty
-- inductive Nonempty.{u} : Sort u → Prop
-- number of parameters: 1
-- constructors:
-- Nonempty.intro : ∀ {α : Sort u} (val : α), Nonempty α
```

De un elemento se obtiene una prueba de `Nonempty α` con `Nonempty.intro`. El camino de vuelta está cerrado por la restricción de eliminación (sección 17.5): `Nonempty α` vive en `Prop`, y de una prueba no se puede extraer un dato. El tercer axioma abre ese camino por decreto:

```text
axiom Classical.choice.{u} : {α : Sort u} → Nonempty α → α
```

Dada una prueba de que `α` no es vacío, `Classical.choice` devuelve un elemento de `α`. No dice cuál. No puede decirlo: la prueba de `Nonempty α` pudo construirse con cualquier elemento, y por irrelevancia de pruebas todas son la misma.

> **Definición (`Classical.choice`).** El axioma de elección de Lean: `Classical.choice : Nonempty α → α`. Convierte la proposición «`α` tiene algún elemento» en un elemento de `α`. Es la única constante de Lean que produce un dato a partir de una prueba sin una regla que diga cómo.

La forma en que más se usa es con un existencial:

```lean
#check @Classical.choose
-- @Classical.choose : {α : Sort u_1} → {p : α → Prop} → (∃ x, p x) → α
#check @Classical.choose_spec
-- @Classical.choose_spec : ∀ {α : Sort u_1} {p : α → Prop} (h : ∃ x, p x), p (Classical.choose h)
```

`Classical.choose h` es «un `x` de los que `h` dice que existen», y `Classical.choose_spec h` es la prueba de que cumple `p`. Recuerda lo que pasaba al intentarlo con `match`:

```lean
theorem exists_root : ∃ n : Nat, n * n = 49 := ⟨7, rfl⟩
```

```lean
def root : Nat :=
  match exists_root with
  | ⟨n, _⟩ => n
```

```text
Pruebas.lean:4:2: error(nested.lean.propRecLargeElim): Tactic `cases` failed with a nested error:
Tactic `induction` failed: recursor `Exists.casesOn` can only eliminate into `Prop`
```

(El mensaje sigue con el `motive` y una lista de los casos que el `match` sabe resolver, como en la sección 17.5.) Con el axioma, sí:

```lean
noncomputable def root : Nat := Classical.choose exists_root

theorem root_spec : root * root = 49 := Classical.choose_spec exists_root

#print axioms root_spec
-- 'Ch25.root_spec' depends on axioms: [Classical.choice]
```

`Classical.choose` no es un axioma nuevo: sale de `Classical.choice`. El paso, a mano, es aplicar el axioma al subtipo de la sección 17.4:

```lean
noncomputable def rootSub : { n : Nat // n * n = 49 } :=
  Classical.choice (match exists_root with
    | ⟨n, h⟩ => ⟨⟨n, h⟩⟩)
```

Este `match` sí se admite, porque lo que concluye es `Nonempty { n : Nat // n * n = 49 }`, que es una proposición. `Classical.choose h` y `Classical.choose_spec h` son el `.val` y el `.property` de un valor obtenido así.

`root` es un natural cuyo cuadrado es 49. La palabra `noncomputable` delante de `def` es obligatoria y se explica en la sección 25.7; por ahora, léela como lo que dice. Tenemos un número del que sabemos una propiedad y que no podemos evaluar. Es exactamente el estado en que nos dejó la demostración de $\sqrt{2}^{\sqrt{2}}$.

### Elegir implica el tercero excluido

Lo que `Classical.choice` afirma parece inocente, y no parece tener que ver con `p ∨ ¬p`. Sin embargo:

> **Teorema (Diaconescu, 1975).** De `Classical.choice`, `propext` y `funext` se deduce `p ∨ ¬p` para toda proposición `p`.

Es así como `Classical.em` está demostrado en la biblioteca. La prueba completa, adaptada, está en `Cap25.lean` con el nombre `em_diaconescu`; son unas treinta líneas y no las recorreremos. La idea cabe en cuatro pasos, y merece la pena porque muestra para qué sirve cada axioma.

Sea `p` una proposición cualquiera. Queremos `p ∨ ¬p`.

1. **Dos predicados que dependen de `p`.** Sobre las proposiciones `x`, se definen `U x := (x = True ∨ p)` y `V x := (x = False ∨ p)`. Los dos se cumplen para algún `x`: `U True` y `V False` valen por su primer disyunto, con `rfl`. Hay, pues, pruebas de `∃ x, U x` y de `∃ x, V x`.

2. **Elegir.** Con `Classical.choose` se obtienen `u` y `v`, con `U u` y `V v`. Es decir: `u = True ∨ p`, y `v = False ∨ p`. Son dos disyunciones, y estamos demostrando una proposición, así que podemos analizarlas por casos. Si alguna de las dos da `p`, hemos terminado: `p ∨ ¬p` por la izquierda. Queda el caso `u = True` y `v = False`, en el que `u ≠ v`.

3. **Si `p` valiera, los dos predicados serían el mismo.** Supón `p`. Entonces `U x` y `V x` son ciertos para todo `x`, por su segundo disyunto. Dos proposiciones ciertas son equivalentes, y por `propext`, iguales: `U x = V x` para todo `x`. Por `funext`, `U = V`. Y `Classical.choose` es una función: aplicada a lo mismo devuelve lo mismo. Hay que mirar a qué se aplica: `u` y `v` son `Classical.choose` aplicado a dos pruebas, la de `∃ x, U x` y la de `∃ x, V x`. Cuando `U = V`, las dos prueban la misma proposición y, por la irrelevancia de pruebas (sección 15.4), son iguales. Luego `u = v`.

4. **Conclusión.** En el caso que quedaba, `u ≠ v`. Por el paso 3, `p` implicaría `u = v`. Luego `¬p`, y tenemos `p ∨ ¬p` por la derecha.

El truco está en el paso 3. La elección no sabe nada de `p`. Pero es una función, y una función no puede dar resultados distintos sobre argumentos iguales. Los predicados `U` y `V` están construidos para ser iguales exactamente cuando `p` vale, y la extensionalidad es lo que convierte «se comportan igual» en «son iguales». Al comparar lo que la elección devuelve en uno y otro, se le hace revelar si `p` vale. Los tres ingredientes son necesarios: sin elección, `u` y `v` podrían sacarse de los dos `∃` con `obtain`, porque la meta es una proposición, pero serían dos testigos sueltos y no los valores de una función, y el paso 3 no tendría de dónde concluir `u = v`; sin extensionalidad, `U` y `V` podrían ser distintos aunque `p` valiera, y la elección podría responder cosas distintas.

```lean
#print axioms em_diaconescu
-- 'Ch25.em_diaconescu' depends on axioms: [propext, Classical.choice, Quot.sound]
#print axioms Classical.em
-- 'Classical.em' depends on axioms: [propext, Classical.choice, Quot.sound]
```

Esta es la explicación de una lista que has visto muchas veces. Los tres axiomas aparecen juntos tras cualquier uso del tercero excluido porque este los necesita a los tres (`root_spec`, que elige y no usa `Classical.em`, listaba solo `Classical.choice`): `Classical.choice` para elegir, y `propext` y `Quot.sound` (por `funext`) para la extensionalidad. De los tres, el que señala que la prueba es clásica es `Classical.choice`.

## 25.5 Demostrar por contradicción: `Classical.byContradiction`, `by_cases`

Con `Classical.em` en la mano, las maneras clásicas de razonar están disponibles como teoremas y como tácticas.

### Reducción al absurdo

```lean
#check @Classical.byContradiction
-- @Classical.byContradiction : ∀ {p : Prop}, (¬p → False) → p
```

Para demostrar `p`, supón `¬p` y llega a una contradicción. Conviene distinguirlo de algo que hemos hecho desde el capítulo 14 sin axiomas. Para demostrar `¬p` se supone `p` y se llega a `False`: eso no es reducción al absurdo, es la *definición* de la negación, y es constructivo. Lo clásico es el otro sentido: concluir una afirmación positiva, `p`, de que su negación es imposible. `Classical.byContradiction` es la eliminación de la doble negación con otro nombre.

Con tácticas se usa con `apply`, que deja como meta `¬p → False`:

```lean
theorem contrapositive_conv (p q : Prop) : (¬q → ¬p) → (p → q) := by
  intro h hp
  apply Classical.byContradiction
  intro hnq
  exact h hnq hp
```

Es el recíproco del contrapositivo. El sentido `(p → q) → (¬q → ¬p)` se demostró sin axiomas en la sección 14.6; este no se puede. Hay que obtener `q`, y lo único que se tiene es una hipótesis que habla de `¬q`. Suponiendo `¬q`, la hipótesis da `¬p`, que choca con `hp`.

### Análisis por casos sobre cualquier proposición

La sección 23.8 presentó `by_cases h : p` para una `p` decidible. Funciona con cualquier proposición:

```lean
theorem peirce (p q : Prop) : ((p → q) → p) → p := by
  intro h
  by_cases hp : p
  · exact hp
  · exact h (fun hp' => absurd hp' hp)
```

La ley de Peirce, el tercer principio de la sección 5.4. Si `p` vale, hecho. Si no, `p → q` vale trivialmente, porque de `p` y `¬p` sale cualquier cosa, y la hipótesis da `p`.

```lean
theorem imp_or (p q : Prop) : (p → q) → ¬p ∨ q := by
  intro h
  by_cases hp : p
  · exact .inr (h hp)
  · exact .inl hp
```

La implicación clásica, «`p → q` es `¬p ∨ q`». La disyunción obliga a elegir un lado, y qué lado sea depende de si `p` vale: no hay manera de elegirlo sin saberlo.

> **Definición (`by_cases`, caso general).** `by_cases h : p` divide la meta en dos, una con `h : p` y otra con `h : ¬p`. Si hay una instancia de `Decidable p`, la usa, y el paso es constructivo. Si no la hay, usa la instancia clásica `Classical.propDecidable p` (sección 25.6), construida con `Classical.em`, y la prueba pasa a depender de los tres axiomas. `by_cases h : p` equivale a un `if h : p then … else …` escrito bajo `open Classical in`: abre el espacio de nombres `Classical` por su cuenta, y por eso encuentra una instancia que un `if` escrito a mano no ve (secciones 25.6 y 25.7).

### La deuda del capítulo 17

El enunciado que la sección 17.7 dejó pendiente:

```lean
theorem not_forall_exists {α : Type} (p : α → Prop) (h : ¬ ∀ x, p x) : ∃ x, ¬ p x := by
  apply Classical.byContradiction
  intro hne
  apply h
  intro x
  apply Classical.byContradiction
  intro hnp
  exact hne ⟨x, hnp⟩

#print axioms not_forall_exists
-- 'Ch25.not_forall_exists' depends on axioms: [propext, Classical.choice, Quot.sound]
```

Dos reducciones al absurdo, una dentro de otra. Se supone que no existe ningún `x` que falle (`hne`). Para contradecirlo basta demostrar `∀ x, p x`, que `h` niega. Dado un `x`, se supone que `p x` falla (`hnp`): entonces `x` sería un contraejemplo, y `hne` dice que no los hay.

Mira lo que la prueba *no* hace: en ningún momento exhibe un `x`. Demuestra que la inexistencia de contraejemplos es contradictoria, y de ahí pasa a que existe uno. Es la demostración «que sabe que algo existe y no puede decir qué» de la sección 17.7. En la biblioteca está como `Classical.not_forall`, que es una equivalencia con los argumentos implícitos, `(¬∀ x, p x) ↔ ∃ x, ¬p x`; el sentido que hemos demostrado es `Classical.not_forall.mp`.

## 25.6 `Decidable` frente a `Classical.em`: computar o solo saber

El capítulo 21 obtuvo el tercero excluido sin axiomas, para las proposiciones decidibles: `Decidable.em`. Ahora hay dos teoremas con la misma conclusión, y la diferencia entre ellos es la del capítulo 5.

```lean
theorem zero_or_not_dec (n : Nat) : n = 0 ∨ n ≠ 0 := Decidable.em (n = 0)

theorem zero_or_not_cl (n : Nat) : n = 0 ∨ n ≠ 0 := Classical.em (n = 0)

#print axioms zero_or_not_dec
-- 'Ch25.zero_or_not_dec' does not depend on any axioms
#print axioms zero_or_not_cl
-- 'Ch25.zero_or_not_cl' depends on axioms: [propext, Classical.choice, Quot.sound]
```

El mismo enunciado, dos pruebas. La primera contiene un procedimiento (`Nat.decEq`) que, para un `n` concreto, calcula de qué lado está la disyunción. La segunda invoca un principio general que no mira a `n`: vale por la misma razón por la que valdría para la conjetura de Goldbach.

> **Intuición.** `Decidable p` es *poder averiguar* si `p`. `Classical.em p` es *saber que* `p` o `¬p`, sin poder averiguar cuál. Lo primero implica lo segundo. Lo segundo vale para toda proposición; lo primero, solo para las que tienen un algoritmo.

Con `by_cases`, la diferencia ni siquiera se ve en el texto de la prueba:

```lean
theorem dne_dec (p : Prop) [Decidable p] (h : ¬¬p) : p := by
  by_cases hp : p
  · exact hp
  · exact absurd hp h

theorem dne_cl (p : Prop) (h : ¬¬p) : p := by
  by_cases hp : p
  · exact hp
  · exact absurd hp h

#print axioms dne_dec
-- 'Ch25.dne_dec' does not depend on any axioms
#print axioms dne_cl
-- 'Ch25.dne_cl' depends on axioms: [propext, Classical.choice, Quot.sound]
```

Las dos pruebas son idénticas letra por letra. Lo que cambia es el enunciado: la primera pide una instancia de `Decidable p`, y `by_cases` la usa; la segunda no la tiene, y `by_cases` recurre a los axiomas. Por eso los `by_cases` de los capítulos 23 y 24, sobre igualdades de enteros y comparaciones de naturales, no añadieron nada a las listas.

Donde la diferencia sí se ve es al programar. Un `if` tiene que ejecutarse, y para ejecutarse tiene que decidir:

```lean
def indicator (p : Prop) : Nat := if p then 1 else 0
```

```text
Pruebas.lean:1:34: error(lean.synthInstanceFailed): failed to synthesize instance of type class
  Decidable p

Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
```

Para una `p` arbitraria no hay procedimiento, y Lean rechaza el `if`. Con la instancia como requisito, sí:

```lean
def indicatorDec (p : Prop) [Decidable p] : Nat := if p then 1 else 0

#eval indicatorDec (2 + 2 = 4)    -- 1
```

¿Y no bastaría `Classical.em p`, que dice que una de las dos ramas es la buena? Para demostrar, sí. Para ejecutar, no: saber que hay una rama correcta no es saber cuál. La biblioteca tiene, no obstante, la manera de decirlo:

```lean
#check @Classical.propDecidable
-- Classical.propDecidable : (a : Prop) → Decidable a
```

«Toda proposición es decidible». Está construida con `Classical.em` y `Classical.choice`: de `p ∨ ¬p` se sabe que el tipo `Decidable p` no es vacío, y la elección toma un elemento. Es una instancia de `Decidable` que no contiene ningún procedimiento. Lo que pasa al usarla es el tema de la sección siguiente.

## 25.7 `noncomputable`

La orden `open Classical in` delante de una declaración hace visibles en ella los nombres del espacio `Classical`, y con ellos activa `Classical.propDecidable`: algunas instancias de la biblioteca solo participan en la búsqueda cuando su espacio de nombres está abierto, y esta, además, tiene prioridad baja, de modo que Lean la usa solo si no encuentra otra. (`open … in` es la forma de `open` que vale para una sola declaración.) Con eso el `if` de antes pasa la comprobación de tipos, y falla un paso después:

```lean
open Classical in
def indicator (p : Prop) : Nat := if p then 1 else 0
```

```text
Pruebas.lean:2:4: error(lean.dependsOnNoncomputable): failed to compile definition, consider marking it as 'noncomputable' because it depends on 'propDecidable', which is 'noncomputable'
```

Lean hace dos cosas con cada `def`. El kernel comprueba que el término tiene el tipo declarado, y el compilador genera código para ejecutarlo. Aquí la primera sale bien y la segunda no: la definición usa `Classical.propDecidable`, que usa `Classical.choice`, que no tiene término y por tanto no tiene código. El mensaje dice cómo seguir:

```lean
open Classical in
noncomputable def indicator (p : Prop) : Nat := if p then 1 else 0
```

> **Definición (`noncomputable`).** `noncomputable def` declara una definición para la que no se genera código ejecutable. Existe para la lógica: tiene tipo, se puede desplegar, se pueden demostrar teoremas sobre ella. No se puede ejecutar, ni puede usarla para calcular un dato una definición que sí se compile (dentro de una prueba sí puede: las pruebas se borran). Es obligatoria cuando la definición depende, para producir un dato, de `Classical.choice` o de otra definición `noncomputable`.

`indicator` es una función matemática legítima: vale 1 sobre las proposiciones verdaderas y 0 sobre las falsas. Se puede razonar con ella:

```lean
theorem indicator_true : indicator True = 1 := by simp [indicator]
```

Lo que no se puede es evaluarla:

```lean
#eval indicator (2 + 2 = 4)
```

```text
Pruebas.lean:4:0: error(lean.dependsOnNoncomputable): failed to compile definition, consider marking it as 'noncomputable' because it depends on 'indicator', which is 'noncomputable'
```

Y tampoco calcula el kernel. Aquí está, a la vista, la frase «un axioma no tiene regla de cálculo»:

```lean
example : indicator True = 1 := by decide
```

```text
Pruebas.lean:4:35: error: Tactic `decide` failed to reduce
  @decide (indicator True = 1) (instDecidableEqNat (indicator True) 1)
to `true` or `false`.

After unfolding the instances `instDecidableEqNat`, `Classical.propDecidable`, and `Nat.decEq`, reduction got stuck at
  (indicator True).beq 1
```

`decide` despliega `indicator True`, llega a `Classical.propDecidable True`, de ahí a `Classical.choice`, y se detiene: no hay nada más que desplegar. Incluso para la proposición `True`, de la que cualquiera sabe la respuesta. `simp` lo demuestra porque no calcula: razona, con el lema que dice que un `if` con condición verdadera vale su primera rama. El teorema es cierto y demostrable, pero no es un cálculo.

Con `noncomputable` se pueden definir funciones que ningún programa realiza:

```lean
open Classical in
noncomputable def allZero (f : Nat → Nat) : Bool := if ∀ n, f n = 0 then true else false

theorem allZero_const : allZero (fun _ => 0) = true := by simp [allZero]
```

`allZero f` dice si `f` es constantemente cero. Decidirlo para una función cualquiera exigiría examinar infinitos valores. Como objeto matemático, la función existe y tiene propiedades. Como programa, no puede existir, y Lean lo marca.

### Lo clásico dentro de una prueba no estorba

La marca hace falta cuando el axioma interviene en un *dato*. Si interviene solo en una prueba, la definición se compila con normalidad:

```lean
def half (n : Nat) (h : ¬¬(n % 2 = 0)) : { k : Nat // 2 * k = n } :=
  ⟨n / 2, by
    have h' : n % 2 = 0 := Classical.byContradiction h
    omega⟩

#eval (half 10 (by decide)).val    -- 5

#print axioms half
-- 'Ch25.half' depends on axioms: [propext, Classical.choice, Quot.sound]
```

`half` devuelve la mitad de un número junto con la prueba de que lo es. La prueba usa la reducción al absurdo (innecesariamente, pero sirve de ejemplo), y `half` depende de los tres axiomas. Aun así se ejecuta: el dato es `n / 2`, y la prueba, que vive en `Prop`, se borra al compilar (sección 12.8). Es lo que anunció la sección 5.6: un programa puede apoyarse en un teorema clásico para justificar que es correcto y ejecutarse igual.

La regla, entonces:

| Dónde interviene el axioma | Consecuencia |
|---|---|
| en una prueba (un término cuyo tipo es una proposición) | ninguna al ejecutar; queda en `#print axioms` |
| en un dato (el valor que devuelve una definición) | la definición debe ser `noncomputable` |

Por eso `Classical.choice` es el único de los tres que obliga a escribir `noncomputable`: `propext` y `Quot.sound` concluyen igualdades, que son proposiciones, y nunca producen datos.

## 25.8 Auditar: `#print axioms`; `sorryAx`; lo que añaden las tácticas automáticas

`#print axioms` es la herramienta para saber en qué descansa un teorema. Reunamos lo que puede aparecer en su respuesta.

**Nada.** `does not depend on any axioms`: la prueba es un término hecho con las reglas de la teoría. Es constructiva en el sentido del capítulo 5, y el kernel puede evaluarla.

**`propext`, `Quot.sound`.** Extensionalidad. No hacen clásica la prueba (sección 25.3). Los traen `simp`, `omega`, `funext`, y muchos lemas de la biblioteca.

**`Classical.choice`.** La prueba usa, en algún punto, un razonamiento clásico o una elección. Casi siempre viene con los otros dos.

**`sorryAx`.** Hay un `sorry` en algún lugar de la cadena, y el teorema no está demostrado:

```lean
theorem hole (p : Prop) : p ∨ ¬p := sorry

theorem uses_hole : True ∨ ¬True := hole True

#print axioms uses_hole
-- 'Ch25.uses_hole' depends on axioms: [sorryAx]
```

`uses_hole` no contiene ningún `sorry` en su texto, y su enunciado es verdadero. Pero se apoya en `hole`, que no está demostrado. El aviso ``declaration uses `sorry` `` solo aparece al compilar `hole`; `#print axioms` lo encuentra desde cualquier teorema que dependa de él.

**Un nombre que no conoces.** Un axioma declarado por alguien con `axiom`, como `myEm` o `bad` en la sección 25.2. Hay que ir a leerlo: todo lo demostrado vale lo que valga ese enunciado.

**Un nombre generado.** Hay tácticas que, para ir deprisa, sustituyen la comprobación del kernel por la ejecución de código compilado:

```lean
theorem pow_native : 2 ^ 10 = 1024 := by native_decide

#print axioms pow_native
-- 'Ch25.pow_native' depends on axioms: [pow_native._native.native_decide.ax_1_1]
```

`native_decide` hace lo que `decide`, pero evaluando con el compilador en lugar de con el kernel. Es mucho más rápido, y deja como axioma la afirmación «el programa compilado respondió `true`». Aceptarlo es hacer que la verdad del teorema dependa también del compilador, que en la sección 24.7 solo contaba para el programa ejecutado. No lo usaremos.

### Lo que añade cada táctica

El mismo enunciado, de tres maneras:

```lean
theorem lt_succ_hand (a b : Nat) (h : a < b) : a + 1 ≤ b := h
theorem lt_succ_omega (a b : Nat) (h : a < b) : a + 1 ≤ b := by omega
theorem lt_succ_grind (a b : Nat) (h : a < b) : a + 1 ≤ b := by grind

#print axioms lt_succ_hand
-- 'Ch25.lt_succ_hand' does not depend on any axioms
#print axioms lt_succ_omega
-- 'Ch25.lt_succ_omega' depends on axioms: [propext, Quot.sound]
#print axioms lt_succ_grind
-- 'Ch25.lt_succ_grind' depends on axioms: [propext, Classical.choice, Quot.sound]
```

(La primera funciona porque `a < b` sobre `Nat` está definido como `a + 1 ≤ b`.) El enunciado es constructivo y elemental. Lo que cambia es el camino. Lo observado en este libro, con v4.36.0:

| Herramienta | Axiomas en las pruebas que hemos examinado |
|---|---|
| términos, `rfl`, `exact`, `intro`, `apply`, `constructor`, `induction` | ninguno |
| `decide` | ninguno |
| `cases`, `match` sobre pruebas | ninguno, o `propext` con índices numéricos (capítulo 23) |
| `rw` | los del lema con el que se reescribe |
| `simp` | `propext` casi siempre; los tres si usa un lema clásico |
| `omega` | `propext`, `Quot.sound` |
| `grind` | los tres |
| `by_cases` | ninguno si la proposición es decidible; los tres si no |

La tabla es una observación sobre una versión, no una garantía: la respuesta fiable la da `#print axioms` sobre el teorema concreto.

La fila de `simp` esconde el caso que más conviene recordar. Su conjunto de lemas incluye algunos clásicos, y con ellos demuestra cosas que constructivamente no tienen prueba:

```lean
theorem dne_simp (p : Prop) : ¬¬p → p := by simp

#print axioms dne_simp
-- 'Ch25.dne_simp' depends on axioms: [propext, Classical.choice, Quot.sound]
```

Ninguna palabra del texto de esa prueba sugiere que sea clásica. Solo la lista lo dice.

> **Advertencia.** Nunca afirmes que una prueba es constructiva por su aspecto, ni porque el enunciado lo sea. Una táctica automática puede haber tomado un atajo clásico para llegar a una conclusión que tenía prueba constructiva, y puede haber demostrado un enunciado que no la tiene. Si importa, pregunta con `#print axioms`; si la lista contiene `Classical.choice`, la prueba es clásica, se escribiera como se escribiera.

### Una rutina de auditoría

Ante un desarrollo que haya que dar por bueno, propio o ajeno:

1. Aplica `#print axioms` a los teoremas principales, los que alguien va a citar.
2. Si aparece `sorryAx`, no está terminado.
3. Si aparece un nombre que no sea uno de los tres, búscalo y léelo.
4. Si aparece `Classical.choice`, la prueba es clásica. Decide si importa (sección 25.9).
5. Lee los enunciados (sección 24.7). `#print axioms` no dice si el teorema afirma lo que tú crees.

## 25.9 ¿Cuándo importa ser constructivo?

Este libro ha demostrado casi todo sin el tercero excluido. Mathlib, la biblioteca del capítulo siguiente, lo usa en cada página. Las dos elecciones son razonables, y saber cuál conviene es cuestión de saber qué se quiere obtener.

**Si quieres saber que algo es verdad, no importa.** Un teorema demostrado con los tres axiomas es tan verdadero como uno demostrado sin ellos, en el sentido en que lo es la matemática de cualquier libro de texto. Los tres llevan décadas de escrutinio y se conocen modelos en los que valen. Para la verificación de programas del capítulo 24, lo que cuenta es el enunciado: `compile_correct` garantiza lo mismo con `propext` en la lista que sin él.

**Si quieres ejecutar lo que has definido, importa, y Lean no deja equivocarse.** Un dato que dependa de una elección obliga a escribir `noncomputable`, y lo que la lleva no se ejecuta. No hay manera de usar `Classical.choice` para calcular sin enterarse.

**Si quieres extraer información de una prueba, importa, y aquí hay que estar atento.** Una prueba constructiva de `∃ x, p x` contiene un testigo; una de `p ∨ q`, un lado; una de `Decidable p`, un procedimiento. Una prueba clásica de lo mismo no contiene nada de eso. En Lean la diferencia práctica aparece en dos sitios:

- al evaluar en el kernel: `decide` y `rfl` se detienen en cuanto tropiezan con un axioma, como en `indicator True = 1`;
- al escribir instancias de `Decidable`: una instancia obtenida de `Classical.propDecidable` satisface al comprobador de tipos y no sirve para ejecutar un `if` ni para que `decide` calcule.

**Si quieres entender por qué algo es verdad, suele importar.** Una prueba constructiva de que existe una ordenación es un algoritmo de ordenación. Una prueba clásica de que existe un punto fijo no dice dónde está. La pregunta «¿hay una prueba constructiva?» es muchas veces la pregunta «¿hay un algoritmo?», y es una buena pregunta aunque la respuesta sea que no.

En la práctica, la división del trabajo es la que anunció la sección 5.6. Para *programas* y para los teoremas sobre ellos, lo natural es lo constructivo: los datos son finitos, las propiedades son decidibles, y `Decidable` da lo que hace falta sin axiomas. Para las *matemáticas* del análisis o del álgebra abstracta, lo natural es lo clásico: los números reales no tienen igualdad decidible, y exigir pruebas constructivas multiplicaría el trabajo sin que nadie fuera a ejecutar el resultado. Lean permite las dos cosas en el mismo archivo y dice, teorema a teorema, cuál se ha hecho.

Volvamos, para cerrar, a $\sqrt{2}^{\sqrt{2}}$. En Lean, la demostración del capítulo 5 se puede escribir tal cual, con un `by_cases` sobre «$\sqrt{2}^{\sqrt{2}}$ es racional», y produce una prueba de un enunciado que empieza por `∃`. El enunciado vive en `Prop`; no hay nada que ejecutar, y nada falla. Si alguien quisiera el par de números como dato, tendría que usar `Classical.choose`, escribir `noncomputable`, y quedarse con dos números que existen y que no puede imprimir. La situación incómoda del capítulo 5 no ha desaparecido. Lo que ha cambiado es que el sistema la reconoce, le pone nombre, y la deja escrita donde cualquiera puede verla.

## Ejercicios

Las plantillas están en `codigo/Cap25_Ejercicios.lean`, y las soluciones, en [F-soluciones-25.md](F-soluciones-25.md). Todo va dentro de `namespace Ch25`.

**Ejercicio 25.1 (★).** Demuestra estas dos leyes clásicas, una con `by_cases` y otra con un término que use `Classical.em` y `Or.elim`:

```lean
theorem not_and_or (p q : Prop) : ¬(p ∧ q) → ¬p ∨ ¬q := sorry

theorem or_of_imp (p q : Prop) : (p → q) → ¬p ∨ q := sorry
```

**Ejercicio 25.2 (★★).** De estos cuatro enunciados, tres tienen prueba sin axiomas y uno no. Demuestra los cuatro, sin axiomas cuando sea posible, y confirma tu clasificación con `#print axioms`.

```lean
theorem triple_neg (p : Prop) : ¬¬¬p → ¬p := sorry

theorem contra (p q : Prop) : (p → q) → (¬q → ¬p) := sorry

theorem contra_conv (p q : Prop) : (¬q → ¬p) → (p → q) := sorry

theorem not_not_em (p : Prop) : ¬¬(p ∨ ¬p) := sorry
```

**Ejercicio 25.3 (★★).** Demuestra estas dos igualdades entre funciones. Antes de preguntarlo, predice de qué axiomas dependerá cada una.

```lean
theorem and_true_fun : (fun (p : Prop) => p ∧ True) = (fun p => p) := sorry

theorem double_fun : (fun n : Nat => n + n) = (fun n => 2 * n) := sorry
```

**Ejercicio 25.4 (★★).** Demuestra la versión decidible de la primera ley del ejercicio 25.1, de modo que no dependa de ningún axioma, y úsala para probar el ejemplo sobre naturales.

```lean
theorem not_and_or_dec (p q : Prop) [Decidable p] : ¬(p ∧ q) → ¬p ∨ ¬q := sorry

example (a b : Nat) : ¬(a = 0 ∧ b = 0) → a ≠ 0 ∨ b ≠ 0 := sorry
```

¿Por qué basta con que sea decidible `p`, y no hace falta que lo sea `q`?

**Ejercicio 25.5 (★★★).** La «paradoja del bebedor»: en todo bar no vacío hay una persona tal que, si ella bebe, todos beben.

```lean
theorem drinker {α : Type} [Inhabited α] (p : α → Prop) : ∃ x, p x → ∀ y, p y := sorry
```

Demuéstrala. Necesitarás `by_cases` sobre `∀ y, p y`, y `Classical.not_forall` (o el `not_forall_exists` del capítulo) en una de las ramas. ¿Qué testigo da la prueba en cada rama? ¿Por qué no puede haber una prueba constructiva?

**Ejercicio 25.6 (★★).** A partir de este teorema:

```lean
theorem exists_big : ∃ n : Nat, 1000 < n := ⟨1001, by decide⟩
```

define con `Classical.choose` un número `big`, demuestra `1000 < big` y `0 < big`, y comprueba que no puedes evaluarlo. Después define una versión computable, `bigComputable`, cuyo tipo sea un subtipo que lleve la misma garantía, y evalúala. ¿Qué información tenía el teorema `exists_big` que `Classical.choose` no aprovecha?

**Ejercicio 25.7 (★★).** Sin ejecutar nada, predice la respuesta de `#print axioms` para cada uno de estos teoremas. Después compruébalo, y escribe una prueba del enunciado de `t_grind`, con el nombre `t_hand`, que no dependa de ningún axioma (busca el lema con las convenciones de la sección 20.6).

```lean
theorem t_simp (xs : List Nat) : (xs ++ []).length = xs.length := by simp
theorem t_omega (a b : Nat) (h : a ≤ b) : a < b + 1 := by omega
theorem t_grind (a b : Nat) (h : a ≤ b) : a < b + 1 := by grind
theorem t_decide : 17 * 3 = 51 := by decide
```

**Ejercicio 25.8 (★★★).** Reconstruye `Classical.propDecidable`: define, a partir de `Classical.em` y `Classical.choice`, una función que dé una instancia de `Decidable` para cualquier proposición.

```lean
noncomputable def decideAll (p : Prop) : Decidable p := sorry
```

Pista: `Classical.choice` necesita una prueba de `Nonempty (Decidable p)`. Una prueba de `Nonempty α` se construye con `⟨a⟩` a partir de un `a : α`, y los dos constructores de `Decidable` son `isTrue` e `isFalse` (sección 21.2). ¿Por qué no se puede escribir `decideAll` haciendo `match` directamente sobre `Classical.em p`?

## Resumen

- `axiom c : T` declara una constante sin término. El kernel la acepta, y todo lo que la use queda marcado. Un axioma falso lo demuestra todo; no declares axiomas, pon hipótesis.
- Lean tiene tres axiomas: `propext`, `Quot.sound` y `Classical.choice`. Mathlib no añade ninguno.
- `propext : (a ↔ b) → a = b` hace iguales las proposiciones equivalentes; permite reescribir con equivalencias, y es lo que usa `simp`.
- `funext : (∀ x, f x = g x) → f = g` es un teorema, demostrado con `Quot.sound`, el axioma de los tipos cociente.
- `propext` y `Quot.sound` no son clásicos: no dan el tercero excluido y no producen datos. Su coste es que no tienen regla de cálculo.
- `Classical.choice : Nonempty α → α` saca un elemento de una prueba de existencia, saltando la restricción de eliminación. `Classical.choose` y `Classical.choose_spec` hacen lo mismo con un `∃`.
- Teorema de Diaconescu: de la elección y la extensionalidad se deduce `p ∨ ¬p`. Así se demuestra `Classical.em`, y por eso los tres axiomas aparecen juntos.
- `Classical.byContradiction : (¬p → False) → p` es la reducción al absurdo. Demostrar `¬p` suponiendo `p` no lo es: es la definición de la negación.
- `by_cases h : p` usa la instancia de `Decidable p` si la hay, y la clásica (`Classical.propDecidable`, hecha con `Classical.em`) si no. La misma prueba puede ser constructiva o clásica según el enunciado.
- `Decidable p` es poder averiguar; `Classical.em p`, solo saber. Un `if` necesita lo primero.
- `Classical.propDecidable` hace decidible toda proposición, sin procedimiento. Una definición que dependa de ella, o de `Classical.choice`, para producir un dato debe ser `noncomputable`: no se compila, no se evalúa, y `decide` se detiene en ella.
- Un axioma usado dentro de una prueba no impide ejecutar: las pruebas se borran.
- `#print axioms` puede mostrar: nada; `propext` y `Quot.sound`; `Classical.choice`; `sorryAx` (prueba sin terminar); axiomas propios; axiomas generados por `native_decide`.
- `simp` y `grind` pueden usar principios clásicos sin que el texto de la prueba lo indique. Solo la lista de axiomas lo dice.
- Lo constructivo importa cuando se quiere ejecutar o extraer información; para la verdad de un enunciado, no.

## Conceptos introducidos

- `Classical.em` usado por primera vez; `dne` (sección 25.1)
- `axiom`; axioma propio (`myEm`) y axioma inconsistente (`bad`); los tres axiomas de la biblioteca; axiomas frente a reglas de la teoría (sección 25.2)
- `propext` (extensionalidad de proposiciones), `and_comm_eq`; `funext` (extensionalidad de funciones), `zero_add_fun`; tipo cociente, `Quot`, `Quot.mk`, `Quot.lift`, `Quot.sound`; por qué `propext` y `Quot.sound` no son clásicos (sección 25.3)
- `Classical.choice`; `Nonempty` (repaso); `Classical.choose`, `Classical.choose_spec`; `root`; teorema de Diaconescu (idea de la prueba), `em_diaconescu` (sección 25.4)
- `Classical.byContradiction`; reducción al absurdo frente a prueba de una negación; `by_cases` en el caso general; `contrapositive_conv`, `peirce`, `imp_or`, `not_forall_exists`; `Classical.not_forall` (sección 25.5)
- `Decidable.em` frente a `Classical.em`; `dne_dec` y `dne_cl`; `Classical.propDecidable` (sección 25.6)
- `noncomputable`; `open Classical in`, `open … in`; `indicator`, `allZero`; `decide` detenido por un axioma; axioma en una prueba frente a axioma en un dato, `half` (sección 25.7)
- Auditoría con `#print axioms`: qué puede aparecer; `sorryAx` heredado; `native_decide` y su axioma; tabla de tácticas y axiomas; `dne_simp`; rutina de auditoría (sección 25.8)
- Cuándo importa la constructividad: verdad, ejecución, extracción de información (sección 25.9)
