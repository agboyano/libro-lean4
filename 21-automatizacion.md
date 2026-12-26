# Capítulo 21. Automatización y procedimientos de decisión

## Objetivos de aprendizaje

Al terminar este capítulo sabrás:

- cerrar con `rfl` las metas que son ciertas por cálculo;
- explicar qué es `Decidable`, cómo funciona el `if` sobre una proposición, y demostrar con `decide` enunciados concretos;
- pasar de `Bool` a `Prop` y de `Prop` a `Bool`, y decir cuándo `==` y `=` coinciden;
- simplificar metas e hipótesis con `simp`, controlar los lemas que usa y leer sus fallos;
- resolver con `omega` igualdades y desigualdades lineales sobre `Nat` e `Int`, y reconocer lo que queda fuera de su alcance;
- usar `grind` como último recurso general, y leer su diagnóstico cuando no puede;
- averiguar con `#print axioms` qué axiomas introduce cada una de estas tácticas;
- saldar dos deudas antiguas: el acceso `a[i]` con prueba de que el índice es válido, y la terminación con `decreasing_by`.

## Prerrequisitos

Del registro de conceptos, este capítulo usa:

- del [capítulo 5](05-intuicionista-y-clasica.md): la idea informal de proposición decidible (5.2);
- del [capítulo 7](07-expresiones-y-funciones.md): `if … then … else` sobre una comparación y la nota sobre decidibilidad (7.4);
- del [capítulo 9](09-recursion-y-totalidad.md): la recursión bien fundada, `termination_by` y el error de `gcdMod` (9.4);
- del [capítulo 10](10-polimorfismo.md): `Array`, `a[i]?`, `a[i]!` y el error de `a[i]` (10.5);
- del [capítulo 11](11-clases-de-tipos.md): las clases de tipos, la búsqueda de instancias, `#synth`, `BEq` y `deriving`;
- del [capítulo 15](15-universos.md): `Bool` frente a `Prop`, primer contacto (15.7), y el kernel (15.8);
- del [capítulo 18](18-igualdad.md): la igualdad definicional, `rfl`, `=` frente a `==` (18.7), y el ejemplo `bits 5 = 3` (18.3);
- del [capítulo 19](19-tacticas-basicas.md): las tácticas básicas, `#print` sobre pruebas con tácticas y `#print axioms`;
- del [capítulo 20](20-reescritura-y-calculo.md): `rw`, `calc`, `have`, `unfold`, las convenciones de nombres, y `square_add`.

El código está en `codigo/Cap21.lean`, comprobado con la toolchain `leanprover/lean4:v4.36.0`; el archivo no importa nada.

## Motivación: pruebas que no merece la pena escribir

En el capítulo 20 demostraste el cuadrado de una suma en cinco pasos de `calc`. Fue un buen ejercicio, y fue demasiado: la identidad se la sabe un estudiante de secundaria, y en una verificación real aparecen decenas como ella en cada función. Peor aún, hay enunciados más sencillos que todavía no sabes demostrar. Este, por ejemplo:

```lean
example : 2 < 3 := by decide
```

No se ha visto cómo está definido `<`: en la sección 17.2 hubo que tomar prestado un lema, `Nat.lt_add_one`, para un caso así. Sin embargo, Lean lleva desde el capítulo 7 contestando a preguntas como esta cada vez que ejecuta un `if`. Algo dentro de Lean *sabe* que `2 < 3`. La táctica `decide` convierte ese saber en una prueba.

Otras tres, sobre enunciados que ya conoces:

```lean
example (a b c : Nat) (h1 : a ≤ b) (h2 : b ≤ c) : a ≤ c + 1 := by omega

example (xs ys : List Nat) : (xs.reverse ++ ys.reverse).reverse = ys ++ xs := by simp

example (a b : Nat) : (a + b) * (a + b) = a * a + 2 * (a * b) + b * b := by grind
```

Una palabra cada una. Ni lemas, ni pasos intermedios.

Este capítulo presenta esas tácticas. Con cada una haremos las mismas tres preguntas. **Qué resuelve**: cuál es exactamente la clase de metas para la que sirve. **Cuándo falla**, y cómo se lee el fallo. Y **qué hay dentro**: qué término produce y en qué se apoya. La tercera pregunta no es curiosidad. Estas tácticas ahorran el trabajo, no la responsabilidad, y la última parte del capítulo enseña que algunas de ellas dejan en tus teoremas algo que una prueba a mano no dejaría.

## 21.1 `rfl`, la táctica

Hasta ahora, para cerrar una meta cierta por cálculo, has escrito `exact rfl`. Hay una táctica con el mismo nombre que ahorra la primera palabra:

```lean
example : 2 + 2 = 4 := by rfl

example (n : Nat) : n + 0 = n := by rfl
```

Resuelve lo mismo que el término `rfl`: las igualdades cuyos dos lados son definicionalmente iguales (sección 18.3). Sirve, por ejemplo, para acabar lo que el `rfl` barato de `rw` dejaba a medias en la sección 20.2:

```lean
example (a b : Nat) (h : a = b) : a + 0 = b := by
  rw [h]
  rfl
```

Su ventaja sobre `exact rfl` está en el mensaje de error, que dice lo que pasa en vez de hablar de tipos que no coinciden:

```lean
example (n : Nat) : 0 + n = n := by rfl
```

```text
Pruebas.lean:1:36: error: Tactic `rfl` failed: The left-hand side
  0 + n
is not definitionally equal to the right-hand side
  n

n : Nat
⊢ 0 + n = n
```

Es el ejemplo de la sección 16.5: `0 + n = n` es verdad, pero no por cálculo, porque la suma hace recursión en el segundo argumento y `n` es una variable.

La táctica vale también para otras relaciones reflexivas. En el núcleo, además de la igualdad, para `↔`:

```lean
example (A : Prop) : A ↔ A := by rfl
```

**Qué resuelve:** igualdades (y equivalencias) que se cumplen calculando. **Cuándo falla:** cuando hace falta un razonamiento, por pequeño que sea; y también con funciones definidas por recursión bien fundada, que Lean, por decisión de diseño, no despliega al comparar (era el caso de `bits 5 = 3` en la sección 18.3). **Qué hay dentro:** `Eq.refl`, y nada más.

## 21.2 `Decidable`

### La pregunta pendiente desde el capítulo 7

```lean
def pred? (n : Nat) : Option Nat :=
  if n = 0 then none else some (n - 1)
```

Hemos escrito cientos de funciones como esta. La condición, `n = 0`, es una proposición: un tipo, cuyos habitantes son pruebas. Pero un `if` tiene que elegir una rama *al ejecutarse*, y de un tipo no se puede preguntar en tiempo de ejecución «¿tienes habitantes?». La sección 7.4 lo dejó en una nota: Lean necesita un procedimiento que decida la proposición. La 11.4 añadió que ese procedimiento es una instancia de una clase. Ahora podemos mirarla. Primero, el tipo del `if`:

```lean
#check @ite
-- @ite : {α : Sort u_1} → (c : Prop) → [h : Decidable c] → α → α → α
```

`if c then a else b` es notación para `ite c a b` (*if-then-else*). Recibe la condición `c : Prop`, los dos valores, y, entre corchetes, un argumento de instancia: un valor de tipo `Decidable c`, que Lean busca solo.

```lean
#print Decidable
-- class Decidable (p : Prop) : Type
-- number of parameters: 1
-- fields:
--   Decidable.decide : Bool
--   Decidable.reflects_decide : (decide p).Reflects p
-- constructor:
--   Decidable.intro {p : Prop} (decide : Bool) (reflects_decide : decide.Reflects p) : Decidable p
```

Una instancia de `Decidable p` tiene dos campos. El primero, `decide`, es un `Bool`: la respuesta. El segundo es una prueba de que la respuesta es correcta, y su tipo se entiende con esta definición:

```lean
#print Bool.Reflects
-- @[reducible] def Bool.Reflects : Bool → Prop → Prop :=
-- fun x x_1 =>
--   match x, x_1 with
--   | false, p => ¬p
--   | true, p => p
```

`b.Reflects p` es la proposición `p` cuando `b` es `true`, y `¬p` cuando `b` es `false`. Es un tipo que depende de un valor, como los del capítulo 16.

> **Definición (`Decidable`).** Una instancia de `Decidable p` es un booleano acompañado de una prueba: si el booleano es `true`, una prueba de `p`; si es `false`, una prueba de `¬p`. Una proposición es *decidible* cuando tiene una instancia.

Compara con el capítulo 5. Allí, una proposición decidible era aquella para la que un programa total determina cuál se cumple, ella o su negación, y entrega la prueba; el ejemplo era `decide_even`. Esto es aquello, escrito en Lean: el programa es el que calcula la instancia, y `Decidable p` es su tipo de retorno. Fíjate en que `Decidable p` vive en `Type`, no en `Prop`: es un dato, y distintas instancias pueden ser programas distintos. Lo que contiene es más que una prueba de `p ∨ ¬p`, de la que no se podría sacar un `Bool` (es la restricción de eliminación de la sección 15.6, completada en la 17.5): es la respuesta ya calculada.

La biblioteca ofrece dos funciones para construir instancias sin tocar los campos:

```lean
#check @isTrue     -- @isTrue : {p : Prop} → p → Decidable p
#check @isFalse    -- @isFalse : {p : Prop} → ¬p → Decidable p
```

`isTrue h` es la instancia que responde «sí» y aporta la prueba `h`; `isFalse h`, la que responde «no».

### Las instancias se componen

La función que extrae la respuesta se llama `decide`:

```lean
#check @decide     -- decide : (p : Prop) → [self : Decidable p] → Bool

#eval decide (2 < 3)                    -- true
#eval decide (7 * 7 = 49 ∧ 2 = 3)       -- false
```

¿De dónde salen las instancias? Con `#synth`, de la sección 11.2, se le puede preguntar a Lean:

```lean
#synth Decidable (2 < 3)                -- Nat.decLt 2 3
#synth Decidable (2 = 3)                -- instDecidableEqNat 2 3
#synth Decidable (7 * 7 = 49 ∧ 2 = 3)   -- instDecidableAnd
```

Para los naturales hay procedimientos escritos a mano en la biblioteca, que comparan los números:

```lean
#check Nat.decEq    -- Nat.decEq (n m : Nat) : Decidable (n = m)
#check Nat.decLt    -- Nat.decLt (n m : Nat) : Decidable (n < m)
```

Para las conectivas hay instancias con premisas, como las de la sección 11.5: si se sabe decidir `p` y se sabe decidir `q`, se sabe decidir `p ∧ q`.

```lean
#check @instDecidableAnd
-- @instDecidableAnd : {p q : Prop} → [dp : Decidable p] → [dq : Decidable q] → Decidable (p ∧ q)
#check @instDecidableNot
-- @instDecidableNot : {p : Prop} → [dp : Decidable p] → Decidable ¬p
```

Y la respuesta se calcula como esperarías:

```lean
#print instDecidableAnd
-- @[instance_reducible] def instDecidableAnd : {p q : Prop} →
--   [dp : Decidable p] → [dq : Decidable q] → Decidable (p ∧ q) :=
-- fun {p q} [Decidable p] [Decidable q] => { decide := decide p && decide q, reflects_decide := ⋯ }
```

El booleano de `p ∧ q` es `decide p && decide q`. (Los puntos `⋯` ocultan la prueba de que es correcto.) Aquí está, exacta, la relación entre `∧` y `&&` que el capítulo 15 dejó abierta: `&&` es lo que calcula el procedimiento de decisión de `∧`. Hay instancias análogas para `∨`, `→`, `↔`, `True` y `False`. Así, cualquier combinación proposicional de comparaciones entre números es decidible, y Lean monta su procedimiento por búsqueda de instancias.

Para una proposición propia, la instancia se escribe a mano:

```lean
def IsZero (n : Nat) : Prop := n = 0

instance (n : Nat) : Decidable (IsZero n) :=
  match n with
  | 0 => isTrue rfl
  | _ + 1 => isFalse (fun h => nomatch h)

#eval decide (IsZero 0)    -- true
#eval decide (IsZero 5)    -- false

#eval if IsZero 5 then "cero" else "no cero"    -- "no cero"
```

En cada alternativa hay que dar la respuesta *y* justificarla: para `0`, la prueba de `0 = 0`; para un sucesor, la de que `n + 1 = 0` es imposible (el `nomatch` de la sección 18.7). Desde ese momento, `IsZero n` puede ser la condición de un `if`.

### `decide`, la táctica

Si `decide p` se evalúa a `true`, la instancia contiene una prueba de `p`. La táctica `decide` la saca:

```lean
theorem two_lt_three : 2 < 3 := by decide

#print two_lt_three
-- theorem two_lt_three : 2 < 3 :=
-- of_decide_eq_true (id (Eq.refl true))

#check @of_decide_eq_true
-- @of_decide_eq_true : ∀ {p : Prop} [inst : Decidable p], decide p = true → p
```

El término es `of_decide_eq_true` aplicado a una prueba de `decide (2 < 3) = true`. Y esa prueba es `Eq.refl true`: un `rfl`. Para aceptarla, el kernel tiene que comprobar que `decide (2 < 3)` y `true` son definicionalmente iguales, es decir, tiene que *ejecutar* el procedimiento de decisión. La prueba es el cálculo. Sin la táctica:

```lean
example : 2 < 3 := of_decide_eq_true rfl
```

Su pariente `of_decide_eq_false` ya había aparecido en la sección 19.8, dentro del término que generaba `contradiction`.

> **Nuevo concepto (prueba por reflexión).** Demostrar `p` evaluando un programa que decide `p` y cuya corrección está demostrada de una vez por todas. La prueba no contiene los pasos del razonamiento: contiene `rfl`, y el kernel repite el cálculo al comprobarla.

Sirve para las proposiciones *cerradas* (sin variables libres; las que liga un `∀` acotado no cuentan) y decidibles, con los límites de la sección siguiente:

```lean
example : 7 * 7 = 49 ∧ 2 ≠ 3 := by decide

example : "abc" ≠ "abd" := by decide

example : [1, 2, 3].reverse = [3, 2, 1] := by decide

example : ¬ IsZero 5 := by decide
```

Y también, lo que sorprende más, para cuantificadores acotados:

```lean
theorem small_squares : ∀ n, n < 20 → n * n < 400 := by decide

#synth Decidable (∀ n, n < 20 → n * n < 400)
-- Nat.decidableBallLT 20 fun n a => n * n < 400
```

Hay una instancia para «todo `n` menor que una cota cumple una propiedad decidible». Su procedimiento prueba con los veinte casos.

### Cuándo falla `decide`

De cuatro maneras, y cada mensaje es distinto.

**La proposición es falsa.**

```lean
example : 2 + 2 = 5 := by decide
```

```text
Pruebas.lean:1:26: error: Tactic `decide` proved that the proposition
  2 + 2 = 5
is false
```

**Hay variables.**

```lean
example (n : Nat) : n + 0 = n := by decide
```

```text
Pruebas.lean:1:36: error: Expected type must not contain free variables
  n + 0 = n
```

(El mensaje continúa con una sugerencia.) `decide` evalúa, y con una `n` sin valor no hay nada que evaluar. Esta meta, además, salía por `rfl`: no confundas «cierto por cálculo simbólico» con «decidible evaluando».

**No hay instancia.**

```lean
example : ∀ n : Nat, n + 0 = n := by decide
```

```text
Pruebas.lean:1:37: error: failed to synthesize
  Decidable (∀ (n : Nat), n + 0 = n)
```

Sin cota, un «para todo» sobre los naturales tiene infinitos casos. No hay procedimiento general que los recorra, y por tanto no hay instancia. La proposición es cierta y fácil de demostrar; lo que no se puede es decidirla *por evaluación*.

**Lean no despliega la definición.** Recuerda `bits`, de la sección 18.3:

```lean
def bits (n : Nat) : Nat :=
  if n = 0 then 0 else 1 + bits (n / 2)
termination_by n
```

```lean
example : bits 5 = 3 := by decide
```

```text
Pruebas.lean:5:27: error: Tactic `decide` failed to reduce
  @decide (bits 5 = 3) (instDecidableEqNat (bits 5) 3)
to `true` or `false`.

After unfolding the instances `instDecidableEqNat` and `Nat.decEq`, reduction got stuck at
  (bits 5).beq 3
```

La instancia existe, pero para evaluarla hay que calcular `bits 5`, y `bits` está definida por recursión bien fundada, que Lean no despliega al reducir. Es el mismo obstáculo que tenía `rfl`, y por la misma razón: `decide` es un `rfl` por dentro. Volveremos a este ejemplo al final del capítulo.

Hay una quinta limitación: el tamaño. `decide` no ejecuta código compilado, reduce términos, y eso es lento y tiene un tope de profundidad. Veinte casos no son nada; con doscientos, el patrón de `small_squares` (`∀ n, n < 200 → n * n < 40000`) ya falla con `maximum recursion depth has been reached` (en v4.36.0).

**Qué resuelve:** proposiciones cerradas con instancia de `Decidable`. **Qué hay dentro:** `of_decide_eq_true rfl`.

### `DecidableEq` y `deriving`

Decidir igualdades es tan frecuente que tiene nombre propio:

```lean
#print DecidableEq
-- @[reducible] def DecidableEq.{u} : Sort u → Sort (max 1 u) :=
-- fun α => (a b : α) → Decidable (a = b)

#synth DecidableEq Nat    -- instDecidableEqNat
```

`DecidableEq α` es una función que, para cada par de valores de `α`, da una instancia de `Decidable (a = b)`. Para un tipo propio, Lean la genera con `deriving`, como hacía con `Repr` y `BEq`:

```lean
inductive Color where
  | red | green | blue
  deriving DecidableEq, Repr

example : Color.red ≠ Color.blue := by decide

#eval if Color.red = Color.blue then "iguales" else "distintos"    -- "distintos"
```

Con esto se paga una deuda de la sección 11.4. Allí, una inserción ordenada genérica con `[LE α]` y `if x ≤ y` fallaba con `failed to synthesize … Decidable (x ≤ y)`: tener `≤` como relación no basta para un `if`. Lo que faltaba era pedir, además, que la relación fuera decidible:

```lean
def insertLE {α : Type} [LE α] [DecidableLE α] (x : α) : List α → List α
  | [] => [x]
  | y :: ys => if x ≤ y then x :: y :: ys else y :: insertLE x ys

#eval insertLE 3 [1, 2, 4, 5]    -- [1, 2, 3, 4, 5]
```

`DecidableLE α` es a `≤` lo que `DecidableEq α` es a `=`.

### `if h : c then … else …`

El `if` corriente elige una rama y olvida por qué. Pero la instancia de `Decidable c` contiene una prueba (de `c` o de `¬c`), y esa prueba puede hacer falta dentro de la rama. Hay una forma del `if` que la entrega:

```lean
#check @dite
-- @dite : {α : Sort u_1} → (c : Prop) → [h : Decidable c] → (c → α) → (¬c → α) → α
```

`if h : c then a else b` es notación para `dite` (*dependent if-then-else*). Las dos ramas son funciones: la primera recibe `h : c`, y la segunda, `h : ¬c`.

> **Definición (`if` dependiente).** En `if h : c then a else b`, la rama `a` puede usar `h : c`, y la rama `b`, `h : ¬c`. Requiere, como el `if` corriente, que `c` sea decidible.

Con él se demuestra algo que parecía imposible:

```lean
theorem em_dec (p : Prop) [Decidable p] : p ∨ ¬p :=
  if h : p then Or.inl h else Or.inr h

#print axioms em_dec
-- 'em_dec' does not depend on any axioms
```

El tercero excluido, sin axiomas, para toda proposición *decidible*. No contradice la sección 14.8: allí `A` era una proposición cualquiera, y aquí hay una hipótesis más, la instancia, que es precisamente quien sabe cuál de los dos lados se cumple.

```lean
example (n : Nat) : n = 0 ∨ n ≠ 0 := em_dec (n = 0)
```

Sin la instancia, no hay nada que hacer:

```lean
example (p : Prop) : p ∨ ¬p := em_dec p
```

```text
Pruebas.lean:4:31: error(lean.synthInstanceFailed): failed to synthesize instance of type class
  Decidable p
```

Esta es la frontera entre la lógica constructiva y la clásica, vista desde dentro de Lean: el tercero excluido vale, constructivamente, para las proposiciones que se pueden decidir. La biblioteca tiene estos resultados con los nombres `Decidable.em` y `Decidable.byContradiction`. El capítulo 25 cruza la frontera.

## 21.3 `Bool` y `Prop`

La sección 15.7 separó los dos mundos: con `Bool` se calcula, con `Prop` se enuncia y se demuestra. También dijo que se comunican, «a veces sin avisar». Ya se puede decir cómo.

**De `Prop` a `Bool`: `decide`.** Donde Lean espera un `Bool` y encuentra una proposición decidible, inserta `decide`:

```lean
def isSmall (n : Nat) : Bool := n < 10

#print isSmall
-- def isSmall : Nat → Bool :=
-- fun n => decide (n < 10)
```

Es lo que hacía `#eval 2 < 3` cuando contestaba `true`. Si la proposición no es decidible, la conversión no existe, y el error es el `failed to synthesize Decidable …` que ya has visto varias veces.

**De `Bool` a `Prop`: `= true`.** En el otro sentido no hace falta ninguna clase. Donde Lean espera una proposición y encuentra un booleano `b`, pone `b = true`:

```lean
#check (true : Prop)    -- true = true : Prop

example (n : Nat) (h : isSmall n) : isSmall n = true := h
```

La hipótesis `h : isSmall n` *es* `isSmall n = true`, escrita de forma abreviada.

Las dos conversiones son inversas en el sentido que importa: `decide p = true` equivale a `p`. Es el contenido de `of_decide_eq_true` y de su recíproco:

```lean
#check @decide_eq_true_iff
-- @decide_eq_true_iff : ∀ {p : Prop} [inst : Decidable p], decide p = true ↔ p
```

**`==` y `=`.** La sección 18.7 explicó que `==` es una función a `Bool` que cada tipo define como quiere, y que `=` es una proposición, la misma para todos. Y dejó pendiente el puente. Tiene dos tramos.

El primero: para los tipos con igualdad decidible, hay un `==` canónico, que es `decide (a = b)`.

```lean
#check @instBEqOfDecidableEq
-- @instBEqOfDecidableEq : {α : Type u_1} → [DecidableEq α] → BEq α

#eval Color.red == Color.blue    -- false
```

No pedimos `BEq` para `Color`, y `==` funciona: Lean lo ha obtenido de `DecidableEq`. Ese `==` coincide con `=` por construcción.

El segundo: para un `==` cualquiera, la clase `LawfulBEq` certifica que coincide con `=`, y sus teoremas permiten pasar de uno a otro:

```lean
#check @eq_of_beq
-- @eq_of_beq : ∀ {α : Type u_1} {inst : BEq α} [self : LawfulBEq α] {a b : α}, (a == b) = true → a = b
#check @beq_iff_eq
-- @beq_iff_eq : ∀ {α : Type u_1} [inst : BEq α] [LawfulBEq α] {a b : α}, (a == b) = true ↔ a = b

example (a b : Nat) (h : (a == b) = true) : a = b := eq_of_beq h
```

`Nat` tiene esa instancia. Un `Coupon` como el de la sección 18.7, cuyo `==` contestaba siempre `true`, no la tiene ni puede tenerla:

```lean
structure Coupon where
  code : String

instance : BEq Coupon := ⟨fun _ _ => true⟩
```

```lean
#synth LawfulBEq Coupon
```

```text
Pruebas.lean:6:0: error: failed to synthesize
  LawfulBEq Coupon
```

La tabla del capítulo 15 se completa con tres filas:

| | `Bool` | `Prop` |
|---|---|---|
| Paso al otro mundo | `b` se lee como `b = true`; siempre | `decide p`; solo si `p` es decidible |
| Igualdad | `a == b`, de una instancia de `BEq` | `a = b`, definida una vez |
| Cuándo coinciden | con `LawfulBEq`, o si `==` viene de `DecidableEq` | |

**¿Cuál usar?** En un programa, para una condición que solo va a ejecutarse, cualquiera de las dos sirve. En cuanto vayas a *demostrar* algo sobre el programa, las proposiciones son más cómodas: las hipótesis son `n = 0` en lugar de `(n == 0) = true`, y los lemas de la biblioteca hablan de `=`. La sección 21.8 enseña un caso en que la diferencia decide si una definición compila.

Queda cerrar el experimento de la sección 15.7. El tercero excluido booleano se demostraba con un `match` y dos `rfl`; con tácticas, y de dos maneras:

```lean
example (b : Bool) : (b || !b) = true := by
  cases b <;> rfl

example : ∀ b : Bool, (b || !b) = true := by decide
```

La segunda funciona porque `Bool` es finito: un «para todo» sobre dos valores se decide probando los dos. Una tabla de verdad es eso, un procedimiento de decisión.

## 21.4 `simp`

### Reescribir hasta que no quede nada

Vuelve a mirar las pruebas del capítulo 20. En casi todas, la mayor parte del trabajo era quitar cosas: un `+ 0`, un `++ []`, una doble inversión. Cada una pedía buscar el lema, recordar su nombre y ponerlo en un `rw`. `simp` hace eso sin que se lo pidas.

```lean
example (xs : List Nat) : (xs ++ []).length + 0 = xs.length := by
  simp

example (xs ys : List Nat) : (xs.reverse ++ ys.reverse).reverse = ys ++ xs := by
  simp
```

> **Definición (`simp`).** La biblioteca marca ciertos teoremas con el atributo `@[simp]`: igualdades (y equivalencias) cuyo lado derecho es más simple que el izquierdo. El conjunto de todos ellos es el *conjunto de simplificación*. La táctica `simp` reescribe la meta con esos lemas, de izquierda a derecha, en cualquier subexpresión y tantas veces como pueda. Si la meta se convierte en algo evidente (`a = a`, `True`), la cierra.

`simp` es `rw` con tres diferencias: no hay que decirle qué lemas usar, los aplica repetidamente y en todas partes, y no falla porque uno de ellos no encaje. `List.append_nil`, `Nat.add_zero`, `List.reverse_append` y `List.reverse_reverse` están en el conjunto; los lemas que no simplifican, como la conmutatividad, no.

Para saber qué ha usado, `simp?`:

```lean
example (xs : List Nat) : (xs ++ []).length + 0 = xs.length := by
  simp?
-- Try this:
--   [apply] simp only [List.append_nil, Nat.add_zero]
```

La respuesta es otra forma de la táctica. `simp only [lemas]` simplifica con los lemas de la lista y con ninguno más:

```lean
example (xs : List Nat) : (xs ++ []).length + 0 = xs.length := by
  simp only [List.append_nil, Nat.add_zero]
```

¿Para qué cambiar una palabra por una línea? Porque el conjunto de simplificación cambia de una versión de Lean a otra: un `simp` que hoy cierra una meta puede dejarla mañana a medias. `simp only` dice exactamente lo que hace, es más rápido, y no se rompe cuando la biblioteca crece. En código que vaya a durar, la costumbre es usar `simp` para encontrar la prueba y `simp?` para fijarla.

### Qué hay dentro

```lean
theorem simp_term (xs : List Nat) : (xs ++ []).length + 0 = xs.length := by
  simp

#print simp_term
-- theorem simp_term : ∀ (xs : List Nat), (xs ++ []).length + 0 = xs.length :=
-- fun xs =>
--   of_eq_true
--     (Eq.trans
--       (congrFun' (congrArg Eq (congrFun' (congrArg HAdd.hAdd (congrArg List.length (List.append_nil xs))) 0)) xs.length)
--       (eq_self xs.length))
```

No es bonito, pero se deja leer. En el centro está `List.append_nil xs`, la igualdad `xs ++ [] = xs`, envuelta en `congrArg` y sus variantes para llevarla al lugar de la meta donde aparece: es lo que hacía `rw`. `Eq.trans` encadena los pasos. Lo que se demuestra así es que la meta entera, como proposición, *es igual a* `True` (`eq_self` dice que `(a = a) = True`), y `of_eq_true` concluye. No aparece `Nat.add_zero`, aunque `simp?` lo listaba: `n + 0 = n` es cierto por cálculo, y un lema de esa clase se aplica sin dejar rastro en el término, porque el kernel no necesita que se lo justifiquen.

Todo son piezas del capítulo 18. `simp` no sabe nada que tú no sepas: lo hace más deprisa.

### Darle más lemas

Entre corchetes se añaden lemas al conjunto, solo para esa llamada. Pueden ser de tres clases.

*Definiciones*, para que las despliegue. Sin ayuda, `simp` no mira dentro de las funciones:

```lean
def double (n : Nat) : Nat := n + n
```

```lean
example (n : Nat) : double n = 2 * n := by
  simp
```

```text
Pruebas.lean:4:2: error: `simp` made no progress
```

Ningún lema del conjunto habla de `double`, y `simp` se niega a no hacer nada. Con el nombre de la función y el lema que relaciona `n + n` con `2 * n`:

```lean
example (n : Nat) : double n = 2 * n := by
  simp [double, Nat.two_mul]
```

*Hipótesis*:

```lean
example (a b : Nat) (h : a = b) (h2 : b + 0 = 5) : a = 5 := by
  simp [h]
  exact h2
```

Tras `simp [h]`:

```text
a b : Nat
h : a = b
h2 : b + 0 = 5
⊢ b = 5
```

`simp` ha usado `h` para cambiar `a` por `b`, y se ha parado: la meta no es evidente, y las hipótesis que no se le dan no las mira.

*Teoremas* de la biblioteca o propios que no estén marcados.

### Simplificar hipótesis

Como `rw`, `simp` acepta `at`:

```lean
example (n : Nat) (h : n + 0 = 3) : n = 3 := by
  simp at h
  exact h
```

```text
n : Nat
h : n = 3
⊢ n = 3
```

Sirve para poner una hipótesis en forma normal antes de usarla. Aquí tienes el puente de la sección anterior cruzado sin nombrar ningún lema:

```lean
example (a b : Nat) (h : (a == b) = true) : a = b := by
  simp at h
  exact h
```

`simp at h` convierte `(a == b) = true` en `a = b`: el lema `beq_iff_eq` está en el conjunto. Esta es una de las cosas que `simp` hace bien y que a mano son tediosas, traducir de `Bool` a `Prop`.

### Marcar lemas propios

Un teorema tuyo entra en el conjunto con el atributo `@[simp]`:

```lean
@[simp] theorem double_eq (n : Nat) : double n = 2 * n := by
  simp [double, Nat.two_mul]

example (n : Nat) : double (n + 0) = 2 * n := by
  simp
```

Ahora `simp` sabe qué hacer con `double`. La decisión de marcar un lema no es inocente: a partir de ese punto, todo `simp` del archivo lo usará. La regla es marcar solo igualdades cuyo lado derecho sea de verdad más simple, y nunca dos que se deshagan mutuamente, porque `simp` las aplicaría por turnos sin acabar.

### Lo que `simp` no hace

```lean
example (xs ys : List Nat) : (xs ++ ys).reverse.length = xs.length + ys.length := by
  simp
```

```text
Pruebas.lean:1:82: error: unsolved goals
xs ys : List Nat
⊢ ys.length + xs.length = xs.length + ys.length
```

`simp` ha hecho su parte: ha eliminado la inversión y ha repartido la longitud. Lo que queda es cierto por conmutatividad, y la conmutatividad no está en el conjunto: `a + b = b + a` no simplifica nada, y aplicada como una regla de reescritura corriente se aplicaría a su propio resultado indefinidamente (enseguida verás qué hace `simp` cuando se la das). Hay tres salidas. Terminar a mano:

```lean
example (xs ys : List Nat) : (xs ++ ys).reverse.length = xs.length + ys.length := by
  simp
  rw [Nat.add_comm]
```

Dársela a `simp`, que con los lemas de esta forma tiene cuidado y solo los aplica para ordenar los términos:

```lean
example (xs ys : List Nat) : (xs ++ ys).reverse.length = xs.length + ys.length := by
  simp [Nat.add_comm]
```

O, la mejor, acabar con la táctica de la sección siguiente.

El error de este ejemplo es el típico de `simp`: no «ha fallado», sino `unsolved goals` con una meta que no es la tuya. Hay que leerla. Casi siempre dice qué falta.

Un caso extremo, del capítulo 20:

```lean
example (a b c : Nat) : a + b + c = a + c + b := by
  simp
```

```text
Pruebas.lean:2:2: error: `simp` made no progress
```

No hay nada que simplificar: los dos lados ya están en su forma más simple, y difieren en el orden. Reordenar sumas no es simplificar.

`simp` también trabaja con proposiciones. Conoce las leyes de `∧`, `∨`, `¬`, `True` y `False`, y sabe usar hipótesis:

```lean
example (p q : Prop) (hp : p) (hq : q) : p ∧ (q ∨ False) := by
  simp [hp, hq]
```

**Qué resuelve:** metas que se convierten en evidentes eliminando lo superfluo, con los lemas marcados. **Cuándo falla:** cuando falta un lema (no conoce tu definición), o cuando lo que queda necesita un razonamiento que no es reescribir (ordenar, comparar, usar una hipótesis que no se le ha dado). **Qué hay dentro:** cadenas de `congrArg` y `Eq.trans` con los lemas usados, y `of_eq_true`.

> **Advertencia.** Evita `simp` en medio de una prueba, seguido de más tácticas que dependan de la forma exacta en que deja la meta. Si el conjunto de simplificación cambia, la meta intermedia cambia y lo que viene detrás se rompe. En medio, `simp only [...]`; `simp` a secas, para cerrar.

## 21.5 `omega`

Las desigualdades del capítulo 20 costaron trabajo: había que encontrar `Nat.add_le_add_right`, encadenar con `calc`, y cada lema servía para una operación. Para la aritmética *lineal* hay un procedimiento que lo hace todo.

```lean
example (a b c : Nat) : a + b + c = a + c + b := by omega

example (a b : Nat) (h : a ≤ b) : a + a ≤ b + b := by omega

example (a b c : Nat) (h1 : a < b) (h2 : b = c) : a ≤ c + 1 := by omega

example (n : Nat) (h : 0 < n) : n ≠ 0 := by omega

example (a b : Nat) (h1 : a ≤ b) (h2 : b ≤ a) : a = b := by omega
```

A diferencia de `simp [h]`, no hay que decirle qué hipótesis usar: `omega` recoge del contexto todas las que hablan de números.

> **Definición (`omega`).** `omega` decide metas formadas por igualdades y desigualdades (`=`, `≠`, `<`, `≤`) entre expresiones *lineales* sobre `Nat` e `Int`: sumas de variables y constantes, y productos por una constante. Usa las hipótesis del contexto que tengan esa forma. Admite también la división y el resto por una constante, y la resta de naturales. Entiende `¬`, `∧` y `∨` entre esos hechos, en la meta y en las hipótesis. Si la meta es `False`, busca una contradicción entre las hipótesis.

«Lineal» quiere decir que las variables no se multiplican entre sí. `2 * (a + b)` es lineal; `a * b` no.

```lean
example (a b : Nat) : 2 * (a + b) = 2 * a + 2 * b := by omega

example (x y : Int) (h : 2 * x + 1 = 2 * y) : False := by omega

example (n : Nat) (h : n % 2 = 1) : (n + 1) % 2 = 0 := by omega
```

El segundo ejemplo dice que un número no puede ser par e impar a la vez: `omega` razona sobre enteros, no sobre números reales, y sabe que `2x + 1 = 2y` no tiene solución. La palabra *decide* de la definición tiene fundamento: para esta clase de problemas existen algoritmos que siempre terminan y siempre aciertan (el resultado es de Presburger, de 1929). `omega` implementa una versión simplificada de uno de ellos, el «test omega» de Pugh (1991), y en la práctica se comporta como un procedimiento de decisión: si la meta es de la clase y es cierta, lo normal es que la pruebe.

### Cuándo falla, y cómo lo dice

**La meta es falsa.** La resta de naturales es truncada (sección 7.7), y eso produce enunciados que parecen ciertos y no lo son:

```lean
example (a b : Nat) : a - b + b = a := by
  omega
```

```text
Pruebas.lean:2:2: error: omega could not prove the goal:
a possible counterexample may satisfy the constraints
  d ≥ 0
  c ≥ 0
  c - d ≥ 1
where
 c := ↑b
 d := ↑a
```

`omega` no se limita a fallar: describe un contraejemplo. Las restricciones dicen que `c - d ≥ 1` con `c` igual a `b` y `d` igual a `a`; es decir, cuando `b > a`. (La flecha `↑` indica que `omega` ha pasado los naturales a enteros para trabajar.) En efecto:

```lean
#eval (2 - 5 + 5 : Nat)    -- 5
```

`2 - 5` es `0`, y `0 + 5` no es `2`. Con la hipótesis que falta, sale:

```lean
example (a b : Nat) (h : b ≤ a) : a - b + b = a := by omega
```

Este uso de `omega` vale por sí solo: cuando no estés seguro de un enunciado aritmético, pregúntale. El contraejemplo te dirá qué hipótesis has olvidado.

**La meta no es lineal.**

```lean
example (a b : Nat) : a * b = b * a := by
  omega
```

```text
Pruebas.lean:2:2: error: omega could not prove the goal:
a possible counterexample may satisfy the constraints
  d ≥ 0
  c ≥ 0
  c - d ≥ 1
where
 c := ↑b * ↑a
 d := ↑a * ↑b
```

El mensaje tiene la misma forma, pero mira el `where`: `c` es `b * a` y `d` es `a * b`. `omega` no entiende los productos de variables. Los trata como cajas cerradas, dos incógnitas distintas `c` y `d` sin relación entre sí, y entonces, claro, «`c = d`» no se puede probar. El «posible contraejemplo» no lo es: es la manera de decir que la meta está fuera de la clase. Cuando en el `where` aparezcan expresiones que no son variables tuyas, ahí está el problema.

**Hay términos que no son aritmética.**

```lean
example (xs ys : List Nat) : (xs ++ ys).length = ys.length + xs.length := by
  omega
```

```text
Pruebas.lean:2:2: error: omega could not prove the goal:
a possible counterexample may satisfy the constraints
  c ≥ 0
  b ≥ 0
  a ≥ 0
  a + b - c ≥ 1
where
 a := ↑ys.length
 b := ↑xs.length
 c := ↑(xs ++ ys).length
```

Otra vez cajas cerradas (términos *opacos* para `omega`: no mira dentro): `(xs ++ ys).length` es para `omega` un número `c` cualquiera. No sabe de listas. Pero alguien sí:

```lean
example (xs ys : List Nat) : (xs ++ ys).length = ys.length + xs.length := by
  rw [List.length_append]
  omega
```

Tras el `rw`, la meta es `xs.length + ys.length = ys.length + xs.length`: dos cajas, `xs.length` y `ys.length`, y una igualdad lineal entre ellas. Esta combinación es la más útil del capítulo. `simp` (o `rw`) traduce el problema a aritmética, y `omega` la resuelve:

```lean
example (xs ys : List Nat) : (xs ++ ys).reverse.length = xs.length + ys.length := by
  simp
  omega
```

Es el ejemplo que `simp` dejaba a medias.

**Qué resuelve:** aritmética lineal sobre `Nat` e `Int`, con las hipótesis del contexto. **Cuándo falla:** si la meta es falsa (y describe un contraejemplo), si no es lineal o contiene términos opacos (y el `where` los delata) y, muy rara vez, con una meta lineal y cierta sobre enteros, porque no implementa el algoritmo completo: su propia documentación dice que todavía no es un procedimiento de decisión completo. **Qué hay dentro:** un término largo, construido a partir de lemas de aritmética entera; la sección 21.7 mira de qué depende.

## 21.6 `grind`

`simp` reescribe. `omega` hace aritmética lineal. Muchas metas necesitan un poco de cada cosa, y además algo que ninguna de las dos hace: combinar igualdades entre sí.

```lean
example (f : Nat → Nat) (a b : Nat) (h1 : a = b) (h2 : f b = 0) : f a = 0 := by
  grind

example (f : Nat → Nat) (a b c : Nat) (h1 : f a = b) (h2 : f b = c) (h3 : a = b) :
    c = b := by
  grind
```

El segundo pide un pequeño razonamiento: como `a = b`, `f a = f b`; luego `b = c`. A mano serían dos `rw` en el orden correcto. `grind` lo encuentra.

> **Nuevo concepto (`grind`).** `grind` es una táctica de automatización general. Supone que la meta es falsa y busca una contradicción, manteniendo a la vez varios motores que comparten lo que descubren: uno que agrupa los términos que se sabe que son iguales y propaga esas igualdades a través de las funciones (*cierre de congruencia*), uno que divide en casos las disyunciones y los `if`, uno de aritmética lineal, uno de identidades algebraicas, y uno que busca en la biblioteca lemas aplicables a los términos presentes.

La lógica proposicional entra en su terreno:

```lean
example (p q r : Prop) : (p ∨ q) ∧ (p → r) ∧ (q → r) → r := by
  grind
```

Y el álgebra que `omega` no alcanzaba:

```lean
example (a b : Nat) : a * b = b * a := by
  grind

theorem square_add (a b : Nat) :
    (a + b) * (a + b) = a * a + 2 * (a * b) + b * b := by
  grind
```

Las cinco líneas de `calc` del capítulo 20, en una palabra. También sabe de listas, porque muchos lemas de la biblioteca están anotados para que `grind` los use, y de hipótesis con `∀`:

```lean
example (xs ys : List Nat) : (xs ++ ys).reverse.length = xs.length + ys.length := by
  grind

example (f : Nat → Nat) (hf : ∀ x, f x = x + 1) : f (f 0) = 2 := by
  grind
```

### Cuándo falla

`grind` no trabaja sobre una clase bien delimitada, como `omega`: es una búsqueda con límites. Puede no encontrar la prueba de algo cierto. Cuando falla, enseña en qué estado se ha quedado:

```lean
example (a b : Nat) (h : a * a = b) : b = a * a + 1 := by
  grind
```

```text
Pruebas.lean:2:2: error: `grind` failed
case grind
a b : Nat
h : a * a = b
h_1 : ¬b = a * a + 1
⊢ False
[grind] Goal diagnostics
  [facts] Asserted facts
    [prop] a * a = b
    [prop] ¬b = a * a + 1
  [eqc] False propositions
    [prop] b = a * a + 1
  [eqc] Equivalence classes
    [eqc] {b, a * a}
```

(El diagnóstico continúa.) Se lee de arriba abajo. Primero, el estado: `grind` ha negado la meta, la ha añadido como hipótesis `h_1`, y busca `False`. Después, lo que sabe: los hechos que ha asumido, las proposiciones que tiene por falsas, y las clases de equivalencia, es decir, los grupos de términos que ha identificado; aquí, `{b, a * a}`. Con esa información no hay contradicción, y con razón: el enunciado es falso. Cuando el enunciado sea cierto y `grind` falle, lo que hay que buscar en el diagnóstico es el hecho que tú conoces y que no está en la lista.

**Qué resuelve:** metas que salen combinando igualdades, casos, aritmética y lemas conocidos, sin ideas nuevas. **Cuándo falla:** cuando hace falta una idea (un lema intermedio, una inducción), o se agotan sus límites. **Qué hay dentro:** un término grande, y, como dice el propio estado de arriba, una prueba por reducción al absurdo. Eso tiene una consecuencia.

## 21.7 Qué hay dentro: `#print axioms`

La sección 19.9 presentó `#print axioms` para seguir el rastro de `sorry`, y la 20.7 mostró que reescribir con un lema de la biblioteca hereda sus axiomas. Toca hacer la pregunta a las tácticas de este capítulo.

> **Definición (axioma).** Un axioma es un nombre con un tipo que Lean acepta sin término que lo defina: un enunciado que se da por bueno. `#print axioms t` lista los axiomas de los que depende `t`, directa o indirectamente.

Además de `sorryAx`, que no cuenta porque señala una prueba sin terminar, Lean tiene tres axiomas. Sus nombres son `propext`, `Quot.sound` y `Classical.choice`. El capítulo 25 explica qué dice cada uno; por ahora basta una frase. `propext` dice que dos proposiciones equivalentes son iguales. `Quot.sound` es una propiedad de los tipos cociente. `Classical.choice` es el que trae la lógica clásica: de él, con ayuda de los otros dos, se deduce el tercero excluido para cualquier proposición.

Los dos primeros no alteran el carácter constructivo de una prueba en el sentido del capítulo 5. El tercero, sí.

Empecemos por `decide`:

```lean
#print axioms two_lt_three
-- 'two_lt_three' does not depend on any axioms
#print axioms small_squares
-- 'small_squares' does not depend on any axioms
```

Ninguno. Una prueba por evaluación es un cálculo.

`simp`:

```lean
#print axioms simp_term
-- 'simp_term' depends on axioms: [propext]
```

`propext`, porque `simp` trabaja convirtiendo la meta en `True`, y para pasar de «la meta equivale a `True`» a «la meta *es igual a* `True`» hace falta ese axioma.

`omega`:

```lean
theorem omega_ex (a b c : Nat) (h1 : a ≤ b) (h2 : b ≤ c) : a ≤ c + 1 := by omega

#print axioms omega_ex
-- 'omega_ex' depends on axioms: [propext, Quot.sound]
```

Dos axiomas para una desigualdad que en el capítulo 20 demostramos con `Nat.le_trans` y `Nat.le_succ`.

`grind`:

```lean
theorem grind_ex (f : Nat → Nat) (a b : Nat) (h1 : a = b) (h2 : f b = 0) : f a = 0 := by
  grind

#print axioms grind_ex
-- 'grind_ex' depends on axioms: [propext, Classical.choice, Quot.sound]
```

Los tres, incluido `Classical.choice`, para una igualdad trivial. Compárala con la prueba a mano del mismo enunciado:

```lean
theorem by_hand (f : Nat → Nat) (a b : Nat) (h1 : a = b) (h2 : f b = 0) : f a = 0 := by
  rw [h1]
  exact h2

#print axioms by_hand
-- 'by_hand' does not depend on any axioms
```

El enunciado es el mismo, y es constructivo a todas luces. La diferencia está en el camino: `grind` razona por reducción al absurdo, y esa manera de razonar, para una proposición cualquiera, es clásica. El `square_add` de la sección anterior depende de los mismos tres.

> **Advertencia.** Que un enunciado sea constructivo no dice nada de su prueba. En v4.36.0, toda prueba hecha con `grind` que hemos examinado depende de `Classical.choice`; las de `omega`, de `propext` y `Quot.sound`; las de `simp`, a menudo de `propext`. La única forma de saber de qué depende un teorema es preguntarlo con `#print axioms`.

¿Importa? Depende de para qué quieras la prueba. Si lo que te interesa es que el teorema sea verdadero, no: los tres axiomas son los de la matemática corriente, y Lean con ellos es tan fiable como sin ellos. Si te interesa lo que este libro ha perseguido desde el capítulo 1, que una prueba sea un programa que construye lo que afirma, sí: una prueba que pasa por `Classical.choice` ya no garantiza eso. Para proposiciones como las de arriba, sin `∃` ni `∨` que extraer, la pérdida es de principio y no práctica. El capítulo 25 estudia cuándo es práctica.

Hay un caso más serio. La automatización puede probar enunciados que constructivamente *no tienen prueba*:

```lean
theorem dne_simp (p : Prop) : ¬¬p → p := by simp

#print axioms dne_simp
-- 'dne_simp' depends on axioms: [propext, Classical.choice, Quot.sound]

theorem em_grind (p : Prop) : p ∨ ¬p := by grind

#print axioms em_grind
-- 'em_grind' depends on axioms: [propext, Classical.choice, Quot.sound]
```

La eliminación de la doble negación y el tercero excluido, las dos leyes que los capítulos 5, 14 y 19 intentaron demostrar sin éxito, salen con una palabra. No hay truco ni error: `simp` y `grind` tienen a su disposición lemas clásicos, y los usan sin avisar. Quien no mire los axiomas puede creer que ha demostrado constructivamente algo que no admite tal demostración.

`decide`, en cambio, se mantiene dentro:

```lean
example (p : Prop) : p ∨ ¬p := by
  decide
```

```text
Pruebas.lean:2:2: error: Expected type must not contain free variables
  p ∨ ¬p
```

Resumen de lo observado en este capítulo, con v4.36.0:

| Táctica | Axiomas en los ejemplos del capítulo |
|---|---|
| `rfl`, `decide` | ninguno |
| `rw` | los de los lemas con que se reescribe |
| `simp` | `propext`; los tres si usa un lema clásico |
| `omega` | `propext`, `Quot.sound` |
| `grind` | `propext`, `Classical.choice`, `Quot.sound` |

La tabla describe lo que hemos visto, no una garantía: cambia con la versión y con la meta. La orden, no la tabla, es la que responde.

## 21.8 Deudas saldadas: `a[i]` y `decreasing_by`

Dos promesas de la Parte II dependían de saber demostrar pequeñas desigualdades. Ya sabemos.

### `a[i]`, con prueba

La sección 10.5 presentó tres formas de leer un array. `a[i]?` devuelve un `Option`; `a[i]!` comprueba al ejecutar y puede fallar; `a[i]` no comprueba nada al ejecutar, porque exige que *antes*, al compilar, esté demostrado que el índice es válido. Con un array y un índice concretos Lean lo demostraba solo:

```lean
def scores : Array Nat := #[7, 9, 4]

#eval scores[1]    -- 9
```

Con un índice variable, no:

```lean
def nth (a : Array Nat) (i : Nat) : Nat :=
  a[i]
```

```text
Pruebas.lean:2:2: error: failed to prove index is valid, possible solutions:
  - Use `have`-expressions to prove the index is valid
  - Use `a[i]!` notation instead, runtime check is performed, and 'Panic' error message is produced if index is not valid
  - Use `a[i]?` notation instead, result is an `Option` type
  - Use `a[i]'h` notation instead, where `h` is a proof that index is valid
a : Array Nat
i : Nat
⊢ i < a.size
```

En el capítulo 10 este mensaje era un jeroglífico. Ahora es un estado de prueba como los demás: hay una meta, `i < a.size`, que nadie puede probar porque es falsa en general. Al escribir `a[i]`, Lean lanza una táctica que intenta demostrar que el índice es válido con lo que haya en el contexto: las hipótesis y algo de aritmética. Si lo consigue, no te enteras. Si no, te enseña la meta.

La solución no es demostrar lo indemostrable, sino conseguir la hipótesis. Hay dos maneras.

**Pedirla.** La prueba pasa a ser un argumento más de la función:

```lean
def nth (a : Array Nat) (i : Nat) (h : i < a.size) : Nat :=
  a[i]

#eval nth scores 1 (by decide)    -- 9
```

En el cuerpo de `nth` la prueba `h` no aparece, y sin embargo se usa. La forma completa del acceso es `a[i]'h`, que entrega la prueba en mano. Como `h` está en el contexto, se puede omitir: `a[i]` a secas lanza una táctica automática, que la encuentra. Así lo escribiremos siempre que se pueda.

Con `h` en el contexto, la táctica automática cierra la meta. La obligación se traslada a quien llama, que para un array y un índice concretos la cumple con `by decide`. Es la idea del capítulo 16 llevada a los programas: un argumento cuyo tipo depende de los anteriores, y que no es un dato sino una garantía. No cuesta nada al ejecutar: las pruebas se borran al compilar.

**Comprobarla.** Si no se quiere cargar a quien llama, se pregunta en tiempo de ejecución, con el `if` dependiente:

```lean
def nthOr (a : Array Nat) (i : Nat) (fallback : Nat) : Nat :=
  if h : i < a.size then a[i] else fallback

#eval nthOr scores 1 0    -- 9
#eval nthOr scores 7 0    -- 0
```

En la primera rama está disponible `h : i < a.size`, justo lo que `a[i]` necesita. La diferencia con `a[i]!` es que aquí decides tú qué pasa cuando el índice no vale, y el tipo lo refleja.

La táctica automática sabe algo de aritmética:

```lean
def last (a : Array Nat) (h : 0 < a.size) : Nat :=
  a[a.size - 1]
```

De `0 < a.size` se sigue `a.size - 1 < a.size`, y Lean lo deduce solo. Cuando no llegue, la notación `a[i]'h` permite entregar la prueba en mano, por ejemplo `a[i]'(by omega)`.

El patrón más habitual es el recorrido con índice de la sección 10.5, ahora sin `!`:

```lean
def sumFrom (a : Array Nat) (i : Nat) : Nat :=
  if h : i < a.size then a[i] + sumFrom a (i + 1) else 0
termination_by a.size - i

#eval sumFrom scores 0    -- 20
```

La condición del `if` hace dos trabajos: justifica el acceso `a[i]` y, de paso, la terminación, porque de `i < a.size` se sigue que `a.size - (i + 1) < a.size - i`. Ningún acceso puede salirse del array, y no hay ninguna comprobación redundante al ejecutar.

### `decreasing_by`

La segunda deuda es de la sección 9.4. El algoritmo de Euclides con el resto:

```lean
def gcdMod (a b : Nat) : Nat :=
  if b = 0 then a else gcdMod b (a % b)
termination_by b
```

```text
Pruebas.lean:2:23: error: failed to prove termination, possible solutions:
  - Use `have`-expressions to prove the remaining goals
  - Use `termination_by` to specify a different well-founded relation
  - Use `decreasing_by` to specify your own tactic for discharging this kind of goal
a b : Nat
h✝ : ¬b = 0
⊢ a % b < b
```

También esto es ya un estado de prueba. La medida es `b`; en la llamada recursiva, el segundo argumento es `a % b`; hay que probar que `a % b < b`, sabiendo que estamos en la rama del `else`, donde `¬b = 0`. La hipótesis lleva la cruz de los nombres inaccesibles de la sección 19.4. La táctica automática de Lean no lo consigue, y `omega` tampoco, porque el resto por una *variable* no es lineal. Pero hay un lema:

```lean
#check @Nat.mod_lt
-- Nat.mod_lt : ∀ (x : Nat) {y : Nat}, 0 < y → x % y < y
```

El resto es menor que el divisor, si el divisor es positivo. La cláusula `decreasing_by` abre un bloque de tácticas para demostrar la meta de terminación a mano:

```lean
def gcdMod (a b : Nat) : Nat :=
  if b = 0 then a else gcdMod b (a % b)
termination_by b
decreasing_by
  apply Nat.mod_lt
  omega

#eval gcdMod 12 18    -- 6
```

El bloque empieza en el estado del mensaje:

```text
a b : Nat
h✝ : ¬b = 0
⊢ a % b < b
```

`apply Nat.mod_lt` reduce la meta a la premisa del lema:

```text
a b : Nat
h✝ : ¬b = 0
⊢ 0 < b
```

Y esto sí es aritmética lineal: de `¬b = 0` se sigue `0 < b`. `omega` encuentra la hipótesis aunque no tenga nombre.

> **Definición (`decreasing_by`).** Tras `termination_by`, la cláusula `decreasing_by` seguida de un bloque de tácticas sustituye al intento automático de Lean de probar que la medida decrece en cada llamada recursiva. Si hay varias llamadas, hay una meta por cada una.

El trabajo se reparte así: tú encuentras la idea (que el resto es menor que el divisor) y la automatización hace la contabilidad.

### Por qué `=` y no `==` en la condición

Queda un cabo suelto de la sección 9.4, que advirtió, con `bitsBool`, de que con `==` Lean no prueba la terminación, y no pudo explicar por qué. Aquí pasa lo mismo si la condición se escribe con `==`:

```lean
def gcdBeq (a b : Nat) : Nat :=
  if b == 0 then a else gcdBeq b (a % b)
termination_by b
decreasing_by
  apply Nat.mod_lt
  omega
```

```text
Pruebas.lean:6:2: error: omega could not prove the goal:
No usable constraints found. You may need to unfold definitions so `omega` can see linear arithmetic facts about `Nat` and `Int`, which may also involve multiplication, division, and modular remainder by constants.
```

Es la prueba que sirvió para `gcdMod`, y ahora falla en su último paso. La meta es la misma, `0 < b`; la hipótesis, no. Ya no es `¬b = 0`, sino `¬(b == 0) = true`: dice que un cálculo booleano no ha dado `true`. Es equivalente a `¬b = 0`, pero `omega` no lo entiende, y por eso no encuentra «restricciones que pueda usar». Habría que traducirlo antes, como hizo `simp at h` en la sección 21.4, y aquí la hipótesis ni siquiera tiene nombre (un `simp_all` delante de `omega` lo arregla). Con `=`, la hipótesis llega ya como proposición. Es la regla práctica de la sección 21.3: en una condición sobre la que luego habrá que razonar, `=`.

### `bits 5 = 3`, por fin

El último pendiente es el ejemplo que ni `rfl` ni `decide` podían con él, porque `bits` está definida por recursión bien fundada. `simp` sí puede:

```lean
example : bits 5 = 3 := by
  simp [bits]
```

`simp [bits]` no evalúa la función: reescribe con su ecuación, `bits n = if n = 0 then 0 else 1 + bits (n / 2)`, una y otra vez, simplificando cada `if` y cada cuenta sobre la marcha. Es un cálculo hecho con pruebas de igualdad en lugar de desplegando la definición. Más lento, pero no depende de cómo esté definida la función.

## 21.9 Cuál usar: tabla de decisión

| La meta es… | Prueba con | Si falla |
|---|---|---|
| una igualdad cierta calculando, con o sin variables | `rfl` | ¿hay recursión bien fundada? `simp [f]` |
| una proposición sin variables, decidible | `decide` | lee cuál de los cuatro fallos es |
| una igualdad con cosas que sobran (`+ 0`, `++ []`, inversiones dobles, definiciones propias) | `simp`, `simp [f, h]` | mira la meta que deja; quizá sea para `omega` |
| aritmética lineal en `Nat` o `Int`, con hipótesis | `omega` | mira el `where`: ¿productos?, ¿términos opacos? `simp` antes |
| longitudes, índices: listas y aritmética mezcladas | `simp` y después `omega` | `grind` |
| igualdades que se combinan, casos, álgebra no lineal | `grind` | busca el lema intermedio y dáselo con `have` |
| ninguna de las anteriores | hazla a mano: `rw`, `calc`, `have`… | |

Tres consejos para acompañar la tabla.

**De lo específico a lo general.** `rfl` y `decide` son predecibles, y rápidas en casos pequeños; `omega` tiene una clase clara, y dentro de ella casi nunca falla; `simp` depende de un conjunto de lemas que cambia; `grind` es una búsqueda. Cuanto más avanzada la enumeración, más poder y menos control: más tiempo de compilación, mensajes más difíciles y más riesgo de que la prueba se rompa con una versión nueva.

**La automatización no sustituye a la estructura.** Una prueba de veinte líneas no se cambia por un `grind`. Se organiza con `have` y `calc`, como en el capítulo 20, y la automatización cierra cada paso. El esqueleto lo pones tú, y es lo que el lector necesita; la contabilidad la pone la máquina. Si una táctica automática falla en una meta grande, no insistas: parte la meta.

**Mira los axiomas cuando importe.** Para un programa verificado, casi nunca importa. Para una afirmación sobre constructividad, siempre.

Lo que ninguna de estas tácticas hace es inducción. Todas razonan sobre una meta con un número fijo de pasos; `∀ n, 2 * sumTo n = n * (n + 1)` (ejercicio 21.6) necesita un argumento que recorra los naturales, y ninguna lo encuentra sola. En el capítulo 20 lo hacíamos con una función recursiva. El capítulo 22 le da su táctica.

## Ejercicios

Las plantillas están en `codigo/Cap21_Ejercicios.lean`, y las soluciones, en [F-soluciones-21.md](F-soluciones-21.md).

**Ejercicio 21.1 (★).** Para cada una de estas seis metas, predice cuáles de las cuatro tácticas `rfl`, `decide`, `simp` y `omega` la cierran, y por qué las demás no. Haz una tabla de seis filas y cuatro columnas antes de comprobarlo.

```lean
example : 2 ^ 10 = 1024 := sorry

example (n : Nat) : 0 + n = n := sorry

example (a b : Nat) : a + b = b + a := sorry

example (xs : List Nat) : xs ++ [] = xs := sorry

example : ∀ n, n < 5 → n * n < 25 := sorry

example (a b : Nat) (h : a < b) : ¬ (b ≤ a) := sorry
```

**Ejercicio 21.2 (★).** Demuestra con `decide`:

```lean
example : 17 * 3 = 51 ∧ 51 ≠ 50 := sorry

example : "lean".length = 4 := sorry

example : ∀ n, n < 10 → n * n ≠ 50 := sorry
```

Estas dos metas son ciertas y `decide` no las prueba. Predice el mensaje de cada una (son distintos), compruébalo, y demuéstralas de otra manera.

```lean
example (n : Nat) : n = n := sorry

example : ∀ n : Nat, n * 0 = 0 := sorry
```

**Ejercicio 21.3 (★★).** Define una instancia de `Decidable` para esta proposición, usando un `if` dependiente, `isTrue` e `isFalse`:

```lean
def IsEven (n : Nat) : Prop := n % 2 = 0
```

Comprueba que funciona: evalúa `decide (IsEven 10)`, demuestra `IsEven 10` y `¬ IsEven 7` con `decide`, y filtra los pares de `List.range 10` con `List.filter`. ¿Qué relación tiene tu instancia con la función `decide_even` del capítulo 5?

**Ejercicio 21.4 (★★).** Tres usos de `simp`.

a) Averigua con `simp?` qué lemas cierran esta meta, y sustituye el `simp` por el `simp only` correspondiente:

```lean
example (xs : List Nat) : (xs.reverse.reverse ++ []).length = xs.length := sorry
```

b) Con esta definición, `simp` solo no avanza. Consigue la prueba dándole lo que necesite y terminando con otra táctica:

```lean
def triple (n : Nat) : Nat := n + n + n

example (n : Nat) : triple n = 3 * n := sorry
```

c) Simplifica la hipótesis para poder usarla:

```lean
example (xs ys : List Nat) (h : xs ++ [] = ys) (h2 : ys.length = 3) : xs.length = 3 := sorry
```

**Ejercicio 21.5 (★★).** De estas cinco metas, `omega` cierra tres. Predice cuáles. Para las otras dos, explica con el mensaje de error por qué quedan fuera de su alcance, y demuéstralas de otro modo (para una de ellas necesitarás buscar un lema sobre el producto y el orden con las convenciones de la sección 20.6).

```lean
example (a b c : Nat) (h : a + b ≤ c) : a ≤ c := sorry

example (n : Nat) : n / 2 ≤ n := sorry

example (a b : Nat) (h : a - b = 0) : a ≤ b := sorry

example (a b : Nat) (h : a ≤ b) : a * a ≤ b * b := sorry

example (xs : List Nat) : (0 :: xs).length > 0 := sorry
```

**Ejercicio 21.6 (★★).** El precio de la comodidad.

a) Demuestra `p ∧ q → q ∧ p` de cuatro maneras: con un término, con las tácticas del capítulo 19, con `simp` (tras introducir la hipótesis y dársela) y con `grind`. Ponles nombre y pregunta por los axiomas de cada una. ¿Cuáles puedes llamar constructivas?

```lean
theorem swap_term (p q : Prop) : p ∧ q → q ∧ p := sorry

theorem swap_tactic (p q : Prop) : p ∧ q → q ∧ p := sorry

theorem swap_simp (p q : Prop) : p ∧ q → q ∧ p := sorry

theorem swap_grind (p q : Prop) : p ∧ q → q ∧ p := sorry
```

b) Rehaz la fórmula de Gauss del ejercicio 20.8 dejando la aritmética a la automatización: en el caso `n + 1`, guarda la llamada recursiva con `have`, despliega `sumTo` con `rw`, y cierra con una táctica. ¿Sirve `omega`? ¿Por qué?

```lean
def sumTo : Nat → Nat
  | 0 => 0
  | n + 1 => sumTo n + (n + 1)

theorem gauss : ∀ n : Nat, 2 * sumTo n = n * (n + 1) := sorry
```

**Ejercicio 21.7 (★★).** Accesos verificados, sin `!` ni `?`.

a) Escribe `firstPlusLast`, que suma el primer y el último elemento de un array no vacío. La prueba de que no es vacío es un argumento.

b) Escribe `isSortedFrom a i`, que dice si el array está ordenado de menor a mayor desde la posición `i`, comparando cada elemento con el siguiente. Usa un `if` dependiente para que los dos accesos sean válidos y la terminación salga sola.

```lean
def firstPlusLast (a : Array Nat) (h : 0 < a.size) : Nat := sorry

def isSortedFrom (a : Array Nat) (i : Nat) : Bool := sorry
```

**Ejercicio 21.8 (★★★).** Esta función calcula las cifras de `n` en base `b`, de la menos significativa a la más. Lean no consigue probar que termina (está comentada en la plantilla).

```lean
def toBase (b n : Nat) : List Nat :=
  if b ≤ 1 ∨ n = 0 then [] else n % b :: toBase b (n / b)
termination_by n
```

Lee la meta que queda, busca en el núcleo un lema que diga que dividir por un número mayor que 1 hace más pequeño a un número positivo, y completa la definición con `decreasing_by`. Después explica qué pasaría si la condición fuera solo `n = 0`: ¿qué meta quedaría, y por qué no tendría prueba?

## Resumen

- `rfl` cierra las metas ciertas por cálculo. `decide` cierra las proposiciones cerradas y decidibles evaluando su procedimiento de decisión: la prueba es `of_decide_eq_true rfl`, y el kernel repite el cálculo.
- `Decidable p` es una clase cuyas instancias contienen un `Bool` y la prueba de que ese `Bool` dice la verdad sobre `p`. El `if` sobre una proposición busca esa instancia. Las instancias se componen: de las comparaciones entre números a las conectivas y a los cuantificadores acotados. `DecidableEq` es el caso de la igualdad, y se obtiene con `deriving`.
- `if h : c then … else …` entrega en cada rama la prueba de `c` o de `¬c`. Con él, el tercero excluido se demuestra sin axiomas para las proposiciones decidibles.
- De `Prop` a `Bool` se pasa con `decide` (si hay instancia); de `Bool` a `Prop`, con `= true` (siempre). `==` coincide con `=` cuando viene de `DecidableEq` o cuando hay `LawfulBEq`.
- `simp` reescribe con los lemas marcados `@[simp]` hasta que no puede más. Se le añaden lemas, definiciones e hipótesis entre corchetes; `simp at h` simplifica una hipótesis; `simp?` dice qué ha usado, y `simp only [...]` lo fija.
- `omega` resuelve la aritmética lineal sobre `Nat` e `Int` con las hipótesis del contexto. Si la meta es falsa da un contraejemplo; si no es lineal o tiene términos opacos, el `where` del mensaje los muestra. `simp` seguido de `omega` resuelve la mayoría de las metas sobre longitudes e índices.
- `grind` combina cierre de congruencia, casos, aritmética, álgebra y lemas de la biblioteca. Es una búsqueda, no un procedimiento de decisión; cuando falla, muestra lo que sabía.
- Las tácticas automáticas pueden introducir axiomas: en v4.36.0, `simp` suele traer `propext`; `omega`, `propext` y `Quot.sound`; `grind`, además, `Classical.choice`. `simp` y `grind` prueban incluso `¬¬p → p` y `p ∨ ¬p`. Solo `#print axioms` dice de qué depende una prueba.
- `a[i]` genera una meta `i < a.size` que Lean intenta probar con el contexto; la hipótesis se consigue pidiéndola como argumento o con un `if` dependiente. `decreasing_by` abre un bloque de tácticas para probar que la medida de una recursión decrece.
- La automatización cierra pasos; la estructura de la prueba sigue siendo cosa tuya.

## Conceptos introducidos

- `rfl` como táctica; su mensaje de error; `rfl` para `↔` (sección 21.1)
- `ite`; la clase `Decidable` (campos `decide` y `reflects_decide`), `Bool.Reflects`, `isTrue`, `isFalse`; proposición decidible (definición formal); la función `decide`; `Nat.decEq`, `Nat.decLt`, `instDecidableAnd`, `instDecidableNot`; instancia propia (`IsZero`); la táctica `decide`, `of_decide_eq_true`, prueba por reflexión; cuantificadores acotados (`small_squares`); los cuatro fallos de `decide`; `DecidableEq`, `deriving DecidableEq`; `DecidableLE`, `insertLE`; `dite`, `if h : c then … else …`; `em_dec`, `Decidable.em`, `Decidable.byContradiction` (sección 21.2)
- Coerción de `Prop` a `Bool` con `decide` y de `Bool` a `Prop` con `= true`; `decide_eq_true_iff`; `instBEqOfDecidableEq`; `LawfulBEq`, `eq_of_beq`, `beq_iff_eq`; cuándo usar `=` y cuándo `==` (sección 21.3)
- `simp`; conjunto de simplificación; `@[simp]`; `simp?`; `simp only [...]`; `simp [lemas, definiciones, hipótesis]`; `simp at h`; errores `simp made no progress` y `unsolved goals`; por qué la conmutatividad no está en el conjunto; término generado (`of_eq_true`, `eq_self`); `double_eq` (sección 21.4)
- `omega`; aritmética lineal; contraejemplos y el `where` de sus mensajes; términos opacos; la combinación `simp` + `omega` (sección 21.5)
- `grind`; cierre de congruencia; diagnóstico de `grind`; `square_add` en una línea (sección 21.6)
- Axioma (definición mínima); `propext`, `Quot.sound`, `Classical.choice` (nombrados, con una frase cada uno); axiomas que introduce cada táctica; `dne_simp`, `em_grind`: la automatización prueba enunciados clásicos (sección 21.7)
- `a[i]` con prueba: hipótesis como argumento (`nth`), `if h : i < a.size` (`nthOr`, `sumFrom`), `a[i]'h`; `decreasing_by` (`gcdMod`); `Nat.mod_lt`; `=` frente a `==` en la condición de una recursión; `simp [f]` para funciones por recursión bien fundada (`bits 5 = 3`) (sección 21.8)
- Tabla de decisión entre tácticas (sección 21.9)
