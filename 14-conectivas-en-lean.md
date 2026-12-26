# Capítulo 14. La Parte I, en Lean: conectivas y términos de prueba

> **Dónde estamos.** Empieza la Parte III, *Lean como lógica* (capítulos 14 a 18). Del mapa de la [introducción](00-introduccion.md), es la segunda condición: tipos que hablan de valores. Los enunciados pasan a ser tipos de Lean, primero los de la lógica proposicional de la Parte I y después los que llevan «para todo», «existe» e igualdad, que Python y TypeScript no podían ni escribir. Las demostraciones se escriben todavía como programas corrientes, término a término. Al terminarla sabrás enunciar una propiedad de un programa y entender qué es una prueba suya.

## Objetivos de aprendizaje

Al terminar este capítulo sabrás:

- enunciar en Lean cualquier fórmula de la lógica proposicional, con variables `A B C : Prop`, y explicar qué relación hay entre `theorem` y `def`;
- demostrar, escribiendo el término de prueba, los ejemplos con nombre de la Parte I: `modus_ponens`, `compose`, `swap`, `or_swap`, `absurd`, `contrapositive`, `curry` y `uncurry`, y los resultados constructivos del capítulo 5;
- leer la definición de cada conectiva (`And`, `Or`, `True`, `False`, `Not`, `Iff`) como una estructura o un tipo inductivo del capítulo 8, y decir qué constructor o qué función corresponde a cada regla de introducción y de eliminación;
- interpretar los mensajes con que Lean rechaza una prueba incompleta, una prueba circular y el intento de demostrar el tercero excluido;
- usar `have`, `show` y `fun ⟨a, b⟩ => …` para escribir términos de prueba legibles, y `#reduce` para eliminar un rodeo.

## Prerrequisitos

Del registro de conceptos, este capítulo usa:

- del [capítulo 2](02-deduccion-natural.md): las once reglas (2.5), las derivaciones con nombre (2.6) y la noción de rodeo (2.7);
- del [capítulo 4](04-la-correspondencia.md): los términos de prueba (4.1), la reducción de `swap` (4.3), los ejemplos en Python y TypeScript (4.4 y 4.5), las pruebas de lo falso (4.6) y la vista previa (4.8);
- del [capítulo 5](05-intuicionista-y-clasica.md): los resultados constructivos de la sección 5.3 y los oráculos de la 5.4;
- del [capítulo 7](07-expresiones-y-funciones.md): `def`, `fun`, `#check`, `#print`, `∘`, `namespace`, `section`, `variable` y `sorry`;
- del [capítulo 8](08-datos.md): `structure`, el constructor anónimo `⟨…⟩`, `inductive`, `match` y su exhaustividad, `nomatch` y la lectura lógica de los datos (8.7);
- del [capítulo 9](09-recursion-y-totalidad.md): las definiciones por ecuaciones (9.1) y la totalidad (9.3);
- del [capítulo 10](10-polimorfismo.md): los argumentos implícitos y la arroba (10.1), `Prod` y `Sum` (10.2), y los ejemplos de la sección 10.7.

No usa nada de los capítulos 11 a 13. El código está en `codigo/Cap14.lean`, comprobado con la toolchain `leanprover/lean4:v4.36.0`.

## Motivación: el mismo término, sin pacto

La sección 10.7 terminó con una función y con una queja. La función era esta:

```lean
namespace CurryHoward

def swap {α β : Type} : α × β → β × α :=
  fun p => ⟨p.2, p.1⟩

end CurryHoward
```

La queja, que a aquella tabla le faltaba «que los tipos sean proposiciones de verdad». `CurryHoward.swap` es un programa que intercambia las componentes de un par, y su tipo *se puede leer* como $A \land B \to B \land A$. Pero la lectura la ponemos nosotros. `α` y `β` son tipos de datos, `×` es el producto de tipos de datos, y nada en el texto habla de proposiciones.

Mucho antes, la sección 4.8 había mostrado un `swap` distinto, sin explicar casi nada: empezaba por la palabra `theorem`, sus variables eran de un tal `Prop` y su tipo usaba el símbolo `∧`. El cuerpo era el mismo, letra por letra.

Entre uno y otro hay dos cambios, `Type` por `Prop` y `×` por `∧`, y de ellos salen las preguntas de este capítulo:

> ¿Qué es `Prop`, y qué son en Lean `∧`, `∨`, `¬` y las demás conectivas? ¿Qué cambia al escribir `theorem` donde antes escribíamos `def`? Y de las trampas que en Python «demostraban» lo falso, ¿cuáles sobreviven?

Las respuestas, por adelantado. `Prop` es el tipo cuyos habitantes son las proposiciones. Las conectivas, salvo la implicación, que es el tipo función de siempre, no son parte del lenguaje: están definidas en la biblioteca con `structure`, `inductive` y `def`, y cada regla del capítulo 2 es un nombre de hipótesis, un `fun`, un constructor, una proyección, un `match` o una aplicación que ya sabes escribir. `theorem` es `def` con otro nombre. Y de las trampas no sobrevive ninguna que no deje rastro.

Este capítulo no contiene ideas nuevas. Lo que aparece en él lo derivaste en el capítulo 2, lo escribiste como término en el 3 y lo programaste en el 4, y la sintaxis es la de la Parte II. Lo que cambia es que ahora todo eso es una sola cosa.

## 14.1 Proposiciones son tipos; `theorem` es `def`

### De `Type` a `Prop`

Este es el teorema que corresponde a la función de la motivación:

```lean
namespace CH

theorem swap {A B : Prop} : A ∧ B → B ∧ A :=
  fun p => ⟨p.2, p.1⟩

end CH
```

El espacio de nombres `CH` (por Curry-Howard) envuelve todos los teoremas del capítulo, porque varios de los nombres de la Parte I, como `absurd`, ya están ocupados en la biblioteca de Lean; la sección 14.5 enseña qué pasa si se omite. Para no repetirlo, **los bloques de las secciones 14.2 a 14.10 que contienen `theorem` o `example` se entienden escritos entre `namespace CH` y `end CH`**, y así están en `codigo/Cap14.lean`.

Empecemos por lo nuevo de la primera línea, `Prop`. En el bloque que sigue, `variable (A B : Prop)` (sección 7.8) pone `A` y `B` al alcance de las órdenes de la sección, también de un `#check`: es la manera de decir «sean `A` y `B` dos proposiciones cualesquiera» sin escribir una definición.

```lean
#check Prop    -- Prop : Type

section
variable (A B : Prop)

#check A ∧ B            -- A ∧ B : Prop
#check A ∧ B → B ∧ A    -- A ∧ B → B ∧ A : Prop
#check Nat × String     -- Nat × String : Type
end
```

> **Nuevo concepto (`Prop`, versión mínima).** `Prop` es el tipo cuyos habitantes son las *proposiciones* (propositions). Declarar `(A : Prop)` es decir «sea `A` una proposición cualquiera»: es la letra $A$ de las fórmulas del capítulo 2. Y cada proposición es, a su vez, un tipo: sus habitantes son sus pruebas. Escribir `a : A` es decir «`a` es una prueba de `A`».

Hay, pues, tres pisos, y son los mismos que con los datos:

| | Término | Su tipo | El tipo de su tipo |
|---|---|---|---|
| Datos | `(3, "tres")` | `Nat × String` | `Type` |
| Pruebas | `fun p => ⟨p.2, p.1⟩` | `A ∧ B → B ∧ A` | `Prop` |

La sección 7.2 dijo que `Type` es el tipo de los tipos de datos. `Prop` es su compañero: el tipo de los tipos que son enunciados. La sección 4.7 los llamó «dos grandes familias» y adelantó que de una proposición solo importa si tiene algún habitante, no cuál. Qué distingue de verdad a `Prop` de `Type`, y por qué Lean los separa, es el tema del capítulo 15, que necesita los ejemplos de este.

El símbolo `∧` se escribe `\and` en el editor, y `A ∧ B` es una proposición cuando `A` y `B` lo son. La sección 14.3 lo define. Hasta entonces basta la analogía con `×`: `⟨a, b⟩` construye una prueba de `A ∧ B` con una prueba de cada parte, y `p.1` y `p.2` las recuperan; la sección 14.3 dará sus nombres completos y dirá por qué la sintaxis es la misma. La flecha es la de siempre, el tipo función, y por eso `A ∧ B → B ∧ A` es a la vez «el tipo de las funciones que convierten pruebas de `A ∧ B` en pruebas de `B ∧ A`» y «la proposición $A \land B \to B \land A$». En Lean las dos frases no se corresponden: son la misma.

### `theorem`

> **Definición (Teorema).** Un *teorema* es una definición cuyo tipo es una proposición. La orden `theorem nombre parámetros : enunciado := prueba` tiene la misma forma que `def`: el enunciado ocupa el lugar del tipo, y la prueba, el del cuerpo. Lean la acepta si el cuerpo tiene ese tipo.

No hay nada más. Para comprobar una demostración, Lean hace lo que lleva haciendo desde el capítulo 7 con cada `def`: verificar que una expresión tiene el tipo anunciado. Es lo que la sección 4.7 describió en prosa: «comprobar una demostración es comprobar un tipo».

Las órdenes de siempre funcionan con los teoremas:

```lean
#check CH.swap
-- CH.swap {A B : Prop} : A ∧ B → B ∧ A

#print CH.swap
-- theorem CH.swap : ∀ {A B : Prop}, A ∧ B → B ∧ A :=
-- fun {A B} p => ⟨p.right, p.left⟩
```

La respuesta de `#print` contiene dos cosas que no hemos escrito nosotros. La primera es `∀ {A B : Prop},`. Es la manera en que Lean muestra los argumentos `{A B : Prop}` cuando lo que viene detrás es una proposición; con tipos de datos escribía `{α β : Type} →`, como en la respuesta a `#check @CurryHoward.swap` de la sección 10.7. Léelo «para cualesquiera proposiciones `A` y `B`». Es el «para todo» que, según aquella sección, es un argumento de la función, y el capítulo 16 lo explica. En este capítulo lo verás en las respuestas de Lean; nosotros no lo escribiremos. La segunda es `fun {A B} p`: los argumentos implícitos son argumentos, también del `fun`. Y `p.right` es el nombre completo de `p.2`, como veremos.

¿En qué se distinguen entonces `theorem` y `def`? En dos detalles. El primero, que Lean exige que cada orden se use para lo suyo. `theorem five : Nat := 5` se rechaza:

```text
Pruebas.lean:1:0: error: type of theorem `five` is not a proposition
  Nat
```

Y si escribes `def` delante de nuestro `swap`, Lean lo acepta, pero avisa, con un mensaje que empieza así:

```text
Pruebas.lean:1:0: warning: Definition `swap` is a proposition; use `theorem` instead of `def`
```

El segundo detalle es que de un `def` interesa el cuerpo, porque es lo que se ejecuta, y de un `theorem` solo interesa que el cuerpo exista. Una vez comprobada la prueba, Lean la archiva y trata el teorema como un hecho con nombre: no lo ejecuta, y al calcular no sustituye el nombre por la prueba. Lo veremos con nuestros ojos en la sección 14.9.

En Lean los nombres de los teoremas se escriben con guiones bajos, y por eso los de la Parte I vuelven aquí sin cambios.

### `example`

Muchas veces se quiere comprobar una prueba sin ponerle nombre:

```lean
example (A B : Prop) (a : A) (b : B) : B ∧ A :=
  CH.swap ⟨a, b⟩
```

`example` es un `theorem` (o un `def`) sin nombre: Lean comprueba el cuerpo contra el tipo y lo olvida. Lo usaremos para los ensayos y las variantes.

Lee la cabecera con atención, porque es la forma que tendrán todas. `(A B : Prop)` declara dos proposiciones. `(a : A) (b : B)` declara una prueba de cada una: son las *hipótesis*. Después de los dos puntos va lo que se quiere demostrar. La prueba aplica el teorema `swap` a `⟨a, b⟩`, la prueba de `A ∧ B` hecha con `a` y `b`. Es el problema de la sección 2.7, obtener $B \land A$ de las hipótesis $A$ y $B$ usando `swap`, y volveremos a él.

> **Intuición (una cabecera es un juicio).** La cabecera de un teorema es un juicio de tipado del capítulo 3 escrito en otro orden. Los parámetros son el contexto $\Gamma$; el tipo que sigue a los dos puntos, la conclusión; el cuerpo, el término. El ejemplo anterior es el juicio $a : A,\ b : B \vdash \mathsf{swap}\ \langle a, b \rangle : B \land A$. Usar una hipótesis, la regla (Hip), es escribir su nombre.

### El mismo teorema que en la vista previa

La caja de la sección 4.8 tenía los parámetros entre paréntesis y estaba fuera de todo espacio de nombres:

```lean
namespace Preview

theorem swap (A B : Prop) : A ∧ B → B ∧ A :=
  fun p => ⟨p.2, p.1⟩

end Preview

example (A B : Prop) (h : A ∧ B) : B ∧ A := Preview.swap A B h
example (A B : Prop) (h : A ∧ B) : B ∧ A := CH.swap h
```

Es el mismo teorema, con el mismo enunciado y la misma prueba. Solo cambia quién escribe las proposiciones al usarlo: con paréntesis hay que darlas; con llaves las deduce Lean, mirando el tipo de `h`. Seguiremos la costumbre de la biblioteca, que pone entre llaves las proposiciones que se deducen de las hipótesis o de la conclusión.

## 14.2 Implicación: `modus_ponens`, `compose`

### La flecha no necesita definición

La implicación es la única conectiva que no está definida en la biblioteca, porque viene con el lenguaje: `A → B` es el tipo función. Si `A` y `B` son proposiciones, una prueba de `A → B` es una función que convierte cada prueba de `A` en una prueba de `B`. Es, palabra por palabra, la fila de la implicación en la tabla BHK de la sección 2.1, que entonces hablaba de «un método» sin poder precisar más.

Las dos reglas son las dos cosas que se pueden hacer con una función. Usarla es aplicarla, y esa es la eliminación:

```lean
theorem modus_ponens {A B : Prop} (f : A → B) (a : A) : B :=
  f a
```

El término de prueba es `f a`, el $f\ x$ del capítulo 3: la regla ($\to\text{E}$) es la aplicación. Construir una función es escribir un `fun`, y esa es la introducción. Se ve mejor en esta otra manera de enunciar lo mismo, con las hipótesis a la derecha de los dos puntos:

```lean
example (A B : Prop) : (A → B) → A → B :=
  fun f a => f a
```

Ahora el término es $\lambda f.\, \lambda x.\, f\ x$ entero. Cada `fun` es una regla ($\to\text{I}$): «supongamos una prueba `f` de `A → B`; supongamos una prueba `a` de `A`». Las dos formas demuestran el mismo enunciado, porque una definición con parámetros abrevia un `fun` (sección 7.3). Poner una hipótesis a la izquierda de los dos puntos es haberla supuesto ya.

### `compose`

La transitividad de la implicación, $(A \to B) \to (B \to C) \to (A \to C)$:

```lean
theorem compose {A B C : Prop} (f : A → B) (g : B → C) : A → C :=
  fun a => g (f a)
```

El cuerpo es el de la función `compose` de la sección 10.1, y el término, $\lambda f.\, \lambda g.\, \lambda x.\, g\ (f\ x)$. Un teorema se usa como cualquier función. Para encadenar tres implicaciones basta con componer dos veces:

```lean
example (A B C D : Prop) (f : A → B) (g : B → C) (h : C → D) : A → D :=
  compose (compose f g) h
```

En la lógica eso es usar un lema, y la sección 4.3 lo anunció: «aplicar un lema a un caso concreto es llamar a una función».

### En el núcleo

En este libro, «el núcleo» es también la biblioteca que viene con la toolchain, sin Mathlib. No hay que confundirlo con el programa comprobador de la sección 4.7, al que el capítulo 15 llamará por su nombre inglés, *kernel*.

El modus ponens no tiene nombre en la biblioteca, porque no lo necesita: es la aplicación. La transitividad de la implicación tampoco tiene un teorema propio. Tiene algo mejor:

```lean
#check Function.comp
-- Function.comp.{u, v, w} {α : Sort u} {β : Sort v} {δ : Sort w} (f : β → δ) (g : α → β) : α → δ

example (A B C : Prop) (f : A → B) (g : B → C) : A → C := g ∘ f
```

`Function.comp` es la composición de funciones, la que el operador `∘` de la sección 7.5 abrevia, con los argumentos en el orden contrario al de nuestro `compose`. La respuesta de `#check` trae dos novedades, `.{u, v, w}` y `Sort u`, que pertenecen al capítulo 15. Para leerla basta con esto: `Sort u` significa «`Prop` o cualquiera de los `Type`», de modo que `α`, `β` y `δ` pueden ser tipos de datos o proposiciones, indistintamente. La biblioteca no tiene una composición para los programas y una transitividad para las pruebas. Tiene una sola función, y sirve para las dos cosas.

## 14.3 Conjunción: `swap`; `And` es una estructura

### La definición

`A ∧ B` es una notación. Lo que hay debajo se llama `And A B`, y `#print` enseña su definición:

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

Compárala con lo que `#print` respondía para las estructuras de la sección 8.1. `And` es una estructura con dos parámetros, `a` y `b`, que son proposiciones, y dos campos: `left`, que es una prueba de `a`, y `right`, una prueba de `b`. Su constructor no se llama `mk`, sino `intro`, por «introducción». Lo único que no habíamos visto es el `: Prop` de la primera línea, que dice en cuál de las dos familias vive el tipo nuevo. Hasta ahora lo omitíamos y nuestras estructuras iban a `Type`.

La sección 8.7 prometió que la conjunción de Lean estaría definida «exactamente así». Para convencerte de que no hay nada escondido, declara la tuya:

```lean
structure MyAnd (A B : Prop) : Prop where
  left : A
  right : B

theorem my_swap {A B : Prop} : MyAnd A B → MyAnd B A :=
  fun p => ⟨p.right, p.left⟩
```

`MyAnd` es tan buena conjunción como `And`. Solo le faltan la notación `∧` y los teoremas que la biblioteca ya ha demostrado sobre la suya.

### Las tres reglas

Una estructura trae consigo un constructor y una proyección por campo. Son las tres reglas de la conjunción:

| Regla | En Lean | Forma breve |
|---|---|---|
| ($\land\text{I}$): de $A$ y $B$, $A \land B$ | `And.intro a b` | `⟨a, b⟩` |
| ($\land\text{E}_1$): de $A \land B$, $A$ | `And.left p`, `p.left` | `p.1` |
| ($\land\text{E}_2$): de $A \land B$, $B$ | `And.right p`, `p.right` | `p.2` |

```lean
example (A B : Prop) (a : A) (b : B) : A ∧ B := And.intro a b
example (A B : Prop) (a : A) (b : B) : A ∧ B := ⟨a, b⟩
example (A B : Prop) (p : A ∧ B) : A := p.left
example (A B : Prop) (p : A ∧ B) : B := p.2
```

Todo es sintaxis del capítulo 8. `⟨a, b⟩` es el constructor anónimo: como el tipo esperado es `A ∧ B`, significa `And.intro a b`. `p.left` es la notación de punto, `And.left p`. Y `.1` y `.2` nombran los campos por su posición, igual que con los pares de la sección 10.2.

Ya se puede releer `CH.swap`, la segunda línea de la vista previa: `fun p => ⟨p.2, p.1⟩` es una ($\to\text{I}$), dos eliminaciones y una ($\land\text{I}$), las cinco líneas de la derivación de la sección 2.6. También se puede desmontar la hipótesis con un patrón, como cualquier estructura (sección 8.4):

```lean
example (A B : Prop) : A ∧ B → B ∧ A :=
  fun p =>
    match p with
    | ⟨a, b⟩ => ⟨b, a⟩
```

`∧` asocia a la derecha, de modo que `A ∧ B ∧ C` es `A ∧ (B ∧ C)`. El constructor anónimo se aplana de la misma manera, y las proyecciones se encadenan:

```lean
example (A B C : Prop) (a : A) (b : B) (c : C) : A ∧ B ∧ C := ⟨a, b, c⟩
example (A B C : Prop) (p : A ∧ B ∧ C) : B := p.2.1
```

`⟨a, b, c⟩` abrevia `⟨a, ⟨b, c⟩⟩`, y `p.2.1` es la primera mitad de la segunda mitad.

> **Advertencia (dos errores frecuentes con `∧`).** El primero es equivocar el orden. Si en `swap` escribes `fun p => ⟨p.1, p.2⟩`, Lean responde:
>
> ```text
> Pruebas.lean:2:12: error: Application type mismatch: The argument
>   p.left
> has type
>   A
> but is expected to have type
>   B
> in the application
>   And.intro p.left
> ```
>
> Para introducir `B ∧ A` hace falta primero una prueba de `B`, y `p.left` lo es de `A`. El mensaje nombra `And.intro` porque eso es `⟨…⟩`.
>
> El segundo es escribir el par con paréntesis, por costumbre del capítulo 10: `(b, a)` en lugar de `⟨b, a⟩`. Los paréntesis construyen un `Prod`, que es un tipo de datos, y Lean protesta porque esperaba una proposición. Da dos mensajes, y el primero es este:
>
> ```text
> Pruebas.lean:1:48: error: Type mismatch
>   (?m.3, ?m.4)
> has type
>   ?m.1 × ?m.2
> of sort `Type (max ?u.7 ?u.6)` but is expected to have type
>   B ∧ A
> of sort `Prop`
> ```
>
> Las líneas `of sort` dicen en qué familia vive cada tipo: el par, en un `Type` (los detalles de `max ?u…` son del capítulo 15); lo esperado, en `Prop`. `Prod` y `And` tienen la misma forma, pero son tipos distintos, uno para datos y otro para pruebas. El constructor anónimo `⟨…⟩` vale para los dos.

### En el núcleo

```lean
#check And.symm    -- And.symm {a b : Prop} : a ∧ b → b ∧ a
```

Es nuestro `swap`. Desde ahora, cuando te haga falta, puedes usar `And.symm` o, sobre una hipótesis `p`, `p.symm`.

## 14.4 Disyunción: `or_swap`; `Or` es un tipo inductivo

### La definición

`A ∨ B`, que se escribe con `\or`, es notación para `Or A B`:

```lean
#print Or
-- inductive Or : Prop → Prop → Prop
-- number of parameters: 2
-- constructors:
-- Or.inl : ∀ {a b : Prop}, a → a ∨ b
-- Or.inr : ∀ {a b : Prop}, b → a ∨ b
```

`Or` es un tipo inductivo con dos parámetros y dos constructores. Lee la primera línea como leías `MyList : Type → Type` en la sección 10.2: `Or` recibe dos proposiciones y devuelve una proposición. Los constructores llevan el `∀ {a b : Prop},` que ya conocemos: `Or.inl` recibe una prueba de `a` y entrega una de `a ∨ b`; `Or.inr`, lo mismo con `b`. Son las reglas ($\lor\text{I}_1$) y ($\lor\text{I}_2$), y también las inyecciones $\mathsf{in}_1$ e $\mathsf{in}_2$ del capítulo 3. `Or` es el tipo `Sum` de la sección 10.2, trasladado a `Prop`, con los mismos nombres de constructor.

### `or_swap` y el análisis por casos

La eliminación de un tipo inductivo es `match`:

```lean
theorem or_swap {A B : Prop} : A ∨ B → B ∨ A :=
  fun s =>
    match s with
    | Or.inl a => Or.inr a
    | Or.inr b => Or.inl b
```

Es el término $\lambda s.\, \mathsf{case}\ s\ \mathsf{of}\ \mathsf{in}_1\, x \Rightarrow \mathsf{in}_2\, x;\ \mathsf{in}_2\, y \Rightarrow \mathsf{in}_1\, y$. El `match` es la regla ($\lor\text{E}$): examina la prueba de `A ∨ B`, y en cada alternativa dispone de una hipótesis nueva, `a` o `b`, con la que debe llegar a la misma conclusión.

Compáralo con las versiones de la sección 4.5. Allí hacía falta una tercera rama, `case _: assert_never(s)` o `default: return absurd(s)`, para que el verificador comprobara que no quedaban casos. Aquí no hay tercera rama, porque no hace falta pedirlo: Lean exige que todo `match` sea exhaustivo (sección 8.4). Si se omite la segunda alternativa, la respuesta es la que daría con cualquier tipo de datos:

```text
Pruebas.lean:3:4: error: Missing cases:
(Or.inr _)
```

Lean rechaza un razonamiento por casos incompleto por el mismo mecanismo con que rechaza una función a la que le falta una alternativa.

Las formas abreviadas del `match` sirven igual. Por ecuaciones (sección 9.1) y con los constructores escritos con punto:

```lean
example (A B : Prop) : A ∨ B → B ∨ A
  | .inl a => .inr a
  | .inr b => .inl b
```

### `Or.elim`

La biblioteca ofrece además el análisis por casos como una función:

```lean
#check Or.elim
-- Or.elim {a b c : Prop} (h : a ∨ b) (left : a → c) (right : b → c) : c

example (A B : Prop) (s : A ∨ B) : B ∨ A :=
  Or.elim s (fun a => Or.inr a) (fun b => Or.inl b)

example (A B : Prop) (s : A ∨ B) : B ∨ A :=
  s.elim Or.inr Or.inl
```

Pon el tipo de `Or.elim` junto a la regla:

$$\frac{\Gamma \vdash A \lor B \qquad \Gamma, A \vdash C \qquad \Gamma, B \vdash C}{\Gamma \vdash C}\ (\lor\text{E})$$

Tres argumentos, tres premisas. Las hipótesis que las ramas añaden al contexto son los parámetros de las dos funciones. `Or.elim` es la función `case_of` que escribimos en Python en la sección 3.5. El último ejemplo es el más corto posible: las ramas son los propios constructores, que ya son funciones del tipo adecuado.

### La etiqueta va incorporada

La sección 4.5 dedicó un buen rato a explicar por qué la unión `A | B` de Python y TypeScript no es la disyunción: le falta la etiqueta que dice qué lado se ha probado. En Lean el problema no puede presentarse, porque no existe una unión sin etiqueta. Una prueba de `A` no es una prueba de `A ∨ B`:

```lean
example (A B : Prop) (a : A) : A ∨ B := a
```

```text
Pruebas.lean:1:40: error: Type mismatch
  a
has type
  A
but is expected to have type
  A ∨ B
```

Hay que decir el lado: `Or.inl a`. El constructor anónimo tampoco sirve aquí, porque `⟨a⟩` no sabría cuál de los dos constructores elegir; Lean lo rechaza, explicando que el tipo esperado «has more than one constructor».

> **Para profundizar (la etiqueta sirve para razonar, no para calcular).** Un `match` sobre una prueba de `A ∨ B` puede concluir cualquier *proposición*, pero no puede producir un *dato*. Una función que intentara devolver `true` en la rama `Or.inl` y `false` en la otra se rechaza, con un mensaje largo que contiene esta frase:
>
> ```text
> recursor `Or.casesOn` can only eliminate into `Prop`
> ```
>
> Es una consecuencia de que en `Prop` no importe qué prueba se tiene, y el capítulo 15 la explica. En este capítulo todas las conclusiones son proposiciones, y no nos afecta.

### En el núcleo

```lean
#check Or.symm    -- Or.symm {a b : Prop} : a ∨ b → b ∨ a
```

## 14.5 `True`, `False` y `absurd`

### Verdadero

```lean
#print True
-- inductive True : Prop
-- number of parameters: 0
-- constructors:
-- True.intro : True
```

Un tipo inductivo con un constructor sin argumentos. Es `Unit`, en `Prop`: la proposición que tiene una prueba y no pide nada para darla.

```lean
example : True := True.intro
example : True := trivial

#check trivial    -- trivial : True
```

`True.intro` es la regla ($\top\text{I}$). La biblioteca le da además el nombre `trivial`, el mismo con que la sección 4.4 llamó al valor `None`. Como entonces, no hay regla de eliminación: de una prueba de `True` no se saca nada.

### Falso

```lean
#print False
-- inductive False : Prop
-- number of parameters: 0
-- constructors:
```

Un tipo inductivo sin constructores, como el `Impossible` de la sección 8.7. No hay regla de introducción, y por tanto no hay manera de escribir una prueba de `False` partiendo de nada. La eliminación es la función que la biblioteca llama `False.elim`:

```lean
#check False.elim
-- False.elim.{u} {C : Sort u} (h : False) : C
```

De una prueba `h` de `False` se obtiene un habitante de `C`, sea `C` lo que sea; recuerda que `Sort u` abarca las proposiciones y los tipos de datos. Es la regla ($\bot\text{E}$), ex falso quodlibet. Con ella, el cuarto ejemplo de la Parte I:

```lean
theorem absurd {A : Prop} : False → A :=
  fun h => False.elim h
```

El término es $\lambda x.\, \mathsf{absurd}\ x$. En la sección 4.5, mypy no dejaba darle a `absurd` su firma general, y hubo que conformarse con una que devolvía `Never`. Lean la acepta sin objeciones: `absurd` recibe un imposible y devuelve una prueba de la proposición que haga falta.

`False.elim` no hace falta como regla aparte. La sección 8.7 ya enseñó de dónde sale: un `match` sobre un tipo sin constructores no tiene alternativas, y se escribe `nomatch`.

```lean
example (A : Prop) : False → A :=
  fun h => nomatch h
```

El análisis cubre todos los casos porque no hay ninguno. En Python y TypeScript, `absurd` descansaba en una regla de subtipos incorporada al verificador; aquí, en la exhaustividad del `match`.

### Por qué `namespace CH`

Si escribes `theorem absurd` fuera de un espacio de nombres, Lean no te deja:

```text
Pruebas.lean:1:8: error: `absurd` has already been declared
```

La biblioteca tiene su propio `absurd`, que no es el nuestro: recibe dos argumentos, y lo presentaremos en la sección siguiente, cuando tengamos la negación. Dentro de `namespace CH`, el nombre `absurd` a secas se refiere a `CH.absurd`, el de la Parte I, y así lo usaremos en lo que queda de capítulo.

### Sin trampas

La sección 4.6 reunió un catálogo de «demostraciones» de lo falso que mypy, pyright y tsc aceptaban sin un aviso. La primera era una función que se llamaba a sí misma: «lo falso se cumple porque lo falso se cumple». En Lean:

```lean
theorem bad : False := bad
```

```text
Pruebas.lean:1:8: error: fail to show termination for
  bad
with errors
failed to infer structural recursion:
no parameters suitable for structural recursion

well-founded recursion cannot be used, `bad` does not take any (non-fixed) arguments
```

Un teorema es una definición, y una definición recursiva tiene que terminar (capítulo 9). Lean busca un argumento que disminuya en cada llamada, estructuralmente o por una medida, y `bad` no tiene ninguno. Una prueba circular se rechaza por la misma razón que un bucle infinito, porque es un bucle infinito.

El resto del catálogo, fila por fila:

| Trampa de la sección 4.6 | En Lean |
|---|---|
| recursión sin fin | rechazada: toda recursión debe terminar (el mensaje anterior) |
| excepciones (`raise`, `throw`) | no hay excepciones que escapen al tipo: `throw` (sección 12.5) solo construye un valor de `Except` o una acción `IO`, y el pánico de `a[i]!` (sección 10.5) devuelve un valor de relleno, que exige `Inhabited`; `False` no lo tiene |
| tipo comodín (`Any`, `any`) | no existe |
| conversión forzada (`cast`, `as`) | no hay conversión sin justificación |
| valores nulos | no existen; lo que puede faltar lleva tipo `Option` (sección 10.2) |
| análisis por casos incompleto (sección 4.5) | rechazado: `Missing cases` |
| silenciar al verificador (`# type: ignore`) | existe `sorry`, pero deja un aviso (sección 14.8) |
| autoaplicación con un tipo recursivo (`SelfFn`) | rechazada al declarar el tipo: Lean no admite un tipo que aparezca a la izquierda de una flecha en los argumentos de su propio constructor (mensaje `non positive occurrence`; sección 8.5, «Para profundizar») |
| errores del verificador (mypy con una `lambda`, sección 4.6) | lo que se cree es solo el comprobador pequeño de la sección 4.7 |

Tampoco sirve `partial def`, la vía de escape de la sección 9.5: Lean solo la concede si encuentra por su cuenta un habitante del tipo de la función, y un tipo como `Nat → False` no tiene ninguno. El pacto de caballeros de la Parte I se ha vuelto innecesario.

## 14.6 Negación: `contrapositive`

### La definición

`¬A`, que se escribe con `\not`, es notación para `Not A`:

```lean
#print Not
-- @[implicit_reducible] def Not : Prop → Prop :=
-- fun a => a → False
```

`Not` no es una estructura ni un tipo inductivo. Es una función, definida con `def`, que recibe una proposición `a` y devuelve la proposición `a → False`. Que una función devuelva un tipo no debería sorprender a estas alturas: en Lean los tipos son expresiones (sección 10.1). La anotación entre corchetes de la primera línea regula cuándo Lean sustituye `Not a` por su definición sin que se lo pidan; no tendremos que pensar en ella.

En el capítulo 2, $\lnot A$ era una abreviatura de $A \to \bot$, y en Python, un alias. Aquí es una definición que Lean despliega cuando hace falta, de modo que una prueba de `¬A` se construye y se usa como la función que es:

```lean
example (A : Prop) (notA : ¬A) (a : A) : False := notA a

example : ¬False := fun h => h
```

En el primer ejemplo, `notA` se aplica a `a`: es un modus ponens con `A → False`. En el segundo, para demostrar `¬False` hay que dar una función de `False` en `False`, y sirve la identidad.

> **Advertencia (el orden en `notA a`).** La refutación es la función, y la prueba, el argumento. Al revés, `a notA`, Lean responde:
>
> ```text
> Pruebas.lean:1:50: error: Function expected at
>   a
> but this term has type
>   A
>
> Note: Expected a function because this term is being applied to the argument
>   notA
> ```
>
> `a` es una prueba de una proposición cualquiera `A`, y no hay motivo para que sea una función.

### `contrapositive`

En la sección 2.6, la contraposición era la derivación de `compose` con $\bot$ en el lugar de $C$, y en la 4.5 el código lo confirmó. En Lean, también:

```lean
theorem contrapositive {A B : Prop} (f : A → B) (notB : ¬B) : ¬A :=
  compose f notB
```

Lean ve `notB : ¬B` como una función de `B` en `False`, toma `False` como la `C` de `compose` y obtiene una función de `A` en `False`, que es `¬A`. Con `compose` desplegado, el término es `fun a => notB (f a)`: de una prueba de `A` se obtiene una de `B` con `f`, y de esta, lo falso.

### El `absurd` del núcleo

Ahora sí. Fuera de nuestro espacio de nombres, `absurd` es esto:

```lean
#check absurd
-- absurd.{v} {a : Prop} {b : Sort v} (h₁ : a) (h₂ : ¬a) : b

#check CH.absurd
-- CH.absurd {A : Prop} : False → A
```

El `absurd` de la biblioteca recibe una prueba de `a` y una refutación de `a`, y entrega lo que se le pida. Hace de una vez los dos pasos que nosotros damos por separado: aplicar la refutación a la prueba para obtener `False`, y eliminar ese `False`. Con nuestros nombres, `absurd h₁ h₂` de la biblioteca es `CH.absurd (h₂ h₁)`.

> **Advertencia (dos funciones llamadas `absurd`).** El `absurd` de la Parte I, que en Lean se llama `False.elim`, tiene un argumento: una prueba de `False`. El `absurd` de la biblioteca de Lean tiene dos: una prueba y su refutación. En este capítulo, dentro de `namespace CH`, `absurd` es siempre el primero. En el resto del libro, y en cualquier código Lean que leas, es el segundo.

### Un ejemplo completo: el silogismo disyuntivo

La sección 4.5 cerró con $A \lor B \to \lnot A \to B$, y dio su derivación en una tabla de siete líneas. El término de la última línea era $\mathsf{case}\ s\ \mathsf{of}\ \mathsf{in}_1\, a \Rightarrow \mathsf{absurd}\ (n\ a);\ \mathsf{in}_2\, b \Rightarrow b$. En Lean se copia:

```lean
theorem disjunctive_syllogism {A B : Prop} (s : A ∨ B) (notA : ¬A) : B :=
  match s with
  | Or.inl a => absurd (notA a)
  | Or.inr b => b
```

Cada línea de aquella tabla está en el texto. La 4 es `notA a`, que obtiene lo falso de un `A` y su refutación; la 5, `absurd (…)`, que lo convierte en el `B` que hacía falta; la 6, la segunda alternativa; la 7, el `match`. En TypeScript `absurd` aparecía dos veces, la segunda en `default`, porque no quedaban casos. Aquí aparece una, la que pertenece a la demostración.

### Lo constructivo del capítulo 5

Las dos primeras pruebas de la sección 5.3 se transcriben igual. De $A$ a $\lnot\lnot A$, con el término $\lambda a.\, \lambda n.\, n\ a$:

```lean
theorem double_negation_intro {A : Prop} (a : A) : ¬¬A :=
  fun notA => notA a
```

`¬¬A` es `¬A → False`, luego su prueba es una función que recibe una refutación de `A`; se la damos a comer a `a`. Y la triple negación, que era una contraposición:

```lean
theorem triple_negation {A : Prop} (nnnA : ¬¬¬A) : ¬A :=
  contrapositive double_negation_intro nnnA
```

En Python hizo falta una función interior con `def` para que mypy revisara el cuerpo. Aquí pasamos `double_negation_intro` como argumento, sin más, y Lean deduce que su `A` es la nuestra. `contrapositive` se usa con `¬¬A` en el lugar de su `B`: el primer argumento debe ser entonces una función `A → ¬¬A`, que es `double_negation_intro` sin aplicar, y el segundo, una prueba de `¬(¬¬A)`, que es `nnnA`.

### En el núcleo

```lean
#check mt
-- mt {a b : Prop} (h₁ : a → b) (h₂ : ¬b) : ¬a

#check Or.resolve_left
-- Or.resolve_left {a b : Prop} (h : a ∨ b) (na : ¬a) : b

#check not_not_intro
-- not_not_intro {p : Prop} (h : p) : ¬¬p
```

`mt` viene de *modus tollens*, el nombre tradicional de la contraposición usada como regla. `Or.resolve_left` es el silogismo disyuntivo. La triple negación está en la biblioteca como una equivalencia, y para leerla falta la última conectiva.

## 14.7 `↔`: `curry` y `uncurry`

### La definición

`A ↔ B`, que se escribe con `\iff`, es notación para `Iff A B`:

```lean
#print Iff
-- structure Iff (a b : Prop) : Prop
-- number of parameters: 2
-- fields:
--   Iff.mp : a → b
--   Iff.mpr : b → a
-- constructor:
--   Iff.intro {a b : Prop} (mp : a → b) (mpr : b → a) : a ↔ b
```

Otra estructura con dos campos, y los dos son implicaciones: `mp`, la de ida, y `mpr`, la de vuelta. Los nombres abrevian *modus ponens* y *modus ponens reverse*, porque para eso se usan.

Aquí hay una pequeña diferencia con el capítulo 2, donde $A \leftrightarrow B$ era una abreviatura de $(A \to B) \land (B \to A)$. En Lean `Iff` no está definido como un `And`: es una estructura propia, con la misma forma y con nombres de campo más expresivos. Todo lo que sabes de la conjunción vale para ella: se construye con `Iff.intro` o con `⟨…, …⟩`, y se usa con sus proyecciones, que también responden a `.1` y `.2`.

```lean
example (A B : Prop) (f : A → B) (g : B → A) : A ↔ B := Iff.intro f g
example (A B : Prop) (f : A → B) (g : B → A) : A ↔ B := ⟨f, g⟩
example (A B : Prop) (h : A ↔ B) (a : A) : B := h.mp a
example (A B : Prop) (h : A ↔ B) (b : B) : A := h.mpr b
```

`h.mp` es una función de `A` en `B`, y `h.mp a` la aplica. Las dos estructuras son equivalentes en el sentido que tú mismo demostrarás en el ejercicio 14.5.

### `curry` y `uncurry`

Los dos sentidos de la fila 9 de la tabla de la sección 4.2:

```lean
theorem curry {A B C : Prop} : (A ∧ B → C) → (A → B → C) :=
  fun f a b => f ⟨a, b⟩

theorem uncurry {A B C : Prop} : (A → B → C) → (A ∧ B → C) :=
  fun g p => g p.1 p.2
```

Son los términos $\lambda f.\, \lambda x.\, \lambda y.\, f\ \langle x, y \rangle$ y $\lambda f.\, \lambda p.\, f\ (\pi_1\, p)\ (\pi_2\, p)$ de la sección 3.5, y `curry` tiene el cuerpo de `CurryHoward.curry`, de la sección 10.7, con `⟨a, b⟩` donde allí decía `(a, b)`. Juntos forman la equivalencia que la sección 2.6 obtuvo con un ($\land\text{I}$) final:

```lean
theorem curry_iff {A B C : Prop} : (A ∧ B → C) ↔ (A → B → C) :=
  Iff.intro curry uncurry
```

Con `↔` se pueden reunir también resultados de las secciones anteriores. La conmutatividad de la conjunción es una equivalencia cuyas dos mitades son el mismo teorema, y la triple negación tiene su recíproco en `double_negation_intro`, aplicada a `¬A`:

```lean
theorem and_swap_iff {A B : Prop} : A ∧ B ↔ B ∧ A :=
  ⟨swap, swap⟩

theorem triple_negation_iff {A : Prop} : ¬¬¬A ↔ ¬A :=
  ⟨triple_negation, double_negation_intro⟩
```

En cada uso, Lean deduce las proposiciones implícitas a partir del tipo que espera: el primer `swap` se usa con `A` y `B`, y el segundo, con `B` y `A`.

### Precedencias

Con las cinco conectivas a la vista, conviene fijar cómo se leen sin paréntesis. De la que liga más a la que liga menos:

| Conectiva | Asocia | Ejemplo | Se lee |
|---|---|---|---|
| `¬` | | `¬A ∧ B` | `(¬A) ∧ B` |
| `∧` | a la derecha | `A ∧ B ∨ C` | `(A ∧ B) ∨ C` |
| `∨` | a la derecha | `A ∨ B → C` | `(A ∨ B) → C` |
| `→` | a la derecha | `A → B ↔ C` | `(A → B) ↔ C` |
| `↔` | | | |

Son las convenciones del capítulo 2, que ya decía que $\to$ asocia a la derecha y liga menos que $\land$ y $\lor$. Lean añade que `∧` liga más que `∨`, y que `↔` liga menos que todas. Al mostrar un enunciado, Lean quita todos los paréntesis que estas reglas permiten, y el resultado puede despistar:

```lean
#check @CH.curry_iff
-- @CH.curry_iff : ∀ {A B C : Prop}, A ∧ B → C ↔ A → B → C
```

Es nuestro enunciado, `(A ∧ B → C) ↔ (A → B → C)`. En este libro escribiremos los paréntesis siempre que ayuden a leer, aunque no hagan falta.

### En el núcleo

```lean
#check and_imp
-- and_imp {a b c : Prop} : a ∧ b → c ↔ a → b → c

#check And.comm
-- And.comm {a b : Prop} : a ∧ b ↔ b ∧ a

#check not_not_not
-- not_not_not {a : Prop} : ¬¬¬a ↔ ¬a
```

## 14.8 `excluded_middle`: el intento fallido

### Los dos caminos, otra vez

Queda el último nombre de la lista. La sección 4.5 intentó programar $A \lor \lnot A$ y fracasó, y la sección 5.1 explicó por qué tenía que fracasar. Repitamos el intento. El enunciado no tiene hipótesis, así que la prueba debe empezar por un constructor de `Or`. Con `Or.inl` habría que dar a continuación una prueba de `A`, y no tenemos ninguna. Con `Or.inr` hay que dar una prueba de `¬A`, es decir, una función de `A` en `False`, y dentro de ella solo disponemos de su argumento:

```lean
theorem excluded_middle {A : Prop} : A ∨ ¬A :=
  Or.inr (fun a => absurd a)
```

```text
Pruebas.lean:6:26: error: Application type mismatch: The argument
  a
has type
  A
but is expected to have type
  False
in the application
  absurd a
```

(La línea 6 es la del `Or.inr` en un archivo que contiene antes el `namespace CH` y la definición de `absurd`.) Es el error de mypy y de tsc en la sección 4.5, casi con las mismas palabras: allí, `Argument 1 to "absurd" has incompatible type "A"; expected "Never"`. Para obtener un imposible hay que partir de un imposible, y `a` es una prueba de una proposición de la que no sabemos nada.

La diferencia con la Parte I está en lo que vale la frase «los dos caminos están cerrados». En Python había más caminos, los de la sección 4.6, y la conclusión dependía de un pacto. Aquí no. Las construcciones que este capítulo ha presentado son las once reglas del capítulo 2, y la sección 2.7 demostró que con ellas $p \lor \lnot p$ no tiene derivación: con lo que sabemos escribir, no hay prueba. Lean tiene más construcciones que estas, y las iremos viendo; ninguna cambia la situación mientras no se añadan axiomas, aunque eso no lo demostraremos. Tampoco hay modo de que la prueba examine la proposición `A` para decidir qué lado tomar: como dijo la sección 10.7 de los tipos, una definición genérica no puede preguntar qué le ha tocado.

### `sorry`, la trampa que deja rastro

Hay una manera de conseguir que Lean admita el enunciado: no demostrarlo.

```lean
theorem excluded_middle {A : Prop} : A ∨ ¬A :=
  sorry
```

```text
Pruebas.lean:1:8: warning: declaration uses `sorry`
```

`sorry` es el hueco de la sección 7.9: un término que Lean acepta con cualquier tipo, también con una proposición. Con él «se demuestra» lo que sea, `False` incluido. Es el heredero de `# type: ignore`, con una diferencia que lo cambia todo: no pasa inadvertido. Lean emite el aviso al compilar, y además deja anotado que el teorema descansa sobre un hueco, de modo que se puede averiguar más tarde, para él y para cualquier otro teorema que lo use. La sección 19.9 enseña a hacer esa consulta.

Esto precisa una frase de la sección 4.8, que decía que si la segunda línea de `swap` no fuera una demostración, «Lean no lo daría por bueno». Con `sorry` Lean termina de compilar, pero no da nada por bueno: marca el teorema. En este libro, `sorry` aparece solo en las plantillas de los ejercicios.

### Lo que hará Lean con lo clásico

La sección 5.6 anunció que la biblioteca de Lean tiene el tercero excluido como teorema. Existe:

```lean
#check Classical.em
-- Classical.em (p : Prop) : p ∨ ¬p
```

No lo usaremos en ninguna demostración (el capítulo 15 lo empleará una vez, en un experimento). Su demostración no es un término hecho con las construcciones de este capítulo: descansa sobre axiomas, uno de los cuales, `Classical.choice`, es la versión oficial de un oráculo como los del capítulo 5, y el [capítulo 25](25-logica-clasica.md) los presenta. Hasta entonces, todo lo que demostremos será con las reglas de introducción y de eliminación.

### Lo que sí se puede demostrar

El resultado central del capítulo 5, que el tercero excluido no se puede refutar, tenía el término $\lambda k.\, k\ (\mathsf{in}_2\, (\lambda a.\, k\ (\mathsf{in}_1\, a)))$. En Lean se escribe tal cual:

```lean
theorem not_not_excluded_middle {A : Prop} : ¬¬(A ∨ ¬A) :=
  fun k => k (Or.inr (fun a => k (Or.inl a)))
```

La hipótesis `k : ¬(A ∨ ¬A)` se usa dos veces, como entonces. Compáralo con el intento fallido: la función `fun a => …` está en el mismo sitio, y ahora sí puede producir un `False`, porque tiene a `k`.

Las conversiones de la sección 5.4 recibían un principio clásico como argumento, el *oráculo*, y construían otro. En Lean el oráculo es una hipótesis más de la cabecera. Del tercero excluido a la doble negación:

```lean
theorem dne_from_em {A : Prop} (em : A ∨ ¬A) (nnA : ¬¬A) : A :=
  match em with
  | Or.inl a => a
  | Or.inr notA => absurd (nnA notA)
```

Es la tabla de siete líneas de la sección 5.4 y, salvo los nombres, el silogismo disyuntivo. El teorema no afirma que el tercero excluido valga: dice qué puede hacer quien tenga una prueba de `A ∨ ¬A` para una `A` concreta.

De la doble negación al tercero excluido, usando el teorema anterior:

```lean
theorem em_from_dne {A : Prop} (dne : ¬¬(A ∨ ¬A) → A ∨ ¬A) : A ∨ ¬A :=
  dne not_not_excluded_middle
```

Fíjate, como en la sección 5.4, en que el oráculo que se pide es la doble negación *para la proposición `A ∨ ¬A`*, no para `A`. Las dos que pasan por la ley de Peirce:

```lean
theorem peirce_from_em {A B : Prop} (em : A ∨ ¬A) (f : (A → B) → A) : A :=
  match em with
  | Or.inl a => a
  | Or.inr notA => f (fun a => absurd (notA a))

theorem dne_from_peirce {A : Prop} (peirce : (¬A → A) → A) (nnA : ¬¬A) : A :=
  peirce (fun notA => absurd (nnA notA))
```

En `peirce_from_em`, `absurd (notA a)` se usa como prueba de `B`; en `dne_from_peirce`, la ley de Peirce se pide con `False` en el lugar de `B`, y por eso su tipo se puede escribir `(¬A → A) → A`.

¿Son constructivas estas demostraciones? Sí, y en este capítulo todavía se puede comprobar leyendo: cada prueba es un término escrito a mano con constructores, proyecciones, `match`, `fun` y aplicaciones, que son las once reglas, y ninguna menciona `Classical.em`, un axioma ni `sorry`. No siempre será tan fácil. Cuando las pruebas las construyan herramientas automáticas, habrá que preguntárselo a Lean, con la orden que presenta la sección 19.9 y que el capítulo 21 aplica a las tácticas automáticas.

### En el núcleo

```lean
#check not_not_em
-- not_not_em (a : Prop) : ¬¬(a ∨ ¬a)
```

## 14.9 Normalización, otra vez: `#reduce` sobre una prueba con rodeo

### El rodeo, con datos

El tercer lema de la correspondencia era *normalizar una prueba es evaluar un programa*. La sección 4.3 lo mostró con el ejemplo de la sección 2.7: obtener $B \land A$ de $A$ y $B$ aplicando `swap` al par, lo que deja una introducción seguida de su eliminación. La cadena era

$$(\lambda p.\, \langle \pi_2\, p, \pi_1\, p \rangle)\ \langle x, y \rangle \leadsto \langle \pi_2\, \langle x, y \rangle, \pi_1\, \langle x, y \rangle \rangle \leadsto \langle y, \pi_1\, \langle x, y \rangle \rangle \leadsto \langle y, x \rangle$$

Lean tiene una orden para hacer este cálculo.

> **Nuevo concepto (`#reduce`).** La orden `#reduce e` aplica a la expresión `e` las reglas de cálculo del lenguaje hasta que no queda ninguna por aplicar, y muestra el resultado: su *forma normal*. A diferencia de `#eval`, no compila ni ejecuta nada. Trabaja con el término, como hicimos a mano en el capítulo 3, y por eso puede reducir dentro de una función y admite expresiones con variables. Esto vale tal cual para los datos; con las pruebas `#reduce` hace menos, y lo veremos enseguida.

Empecemos por la versión con datos, la de la motivación:

```lean
section
variable (α β : Type) (x : α) (y : β)

#reduce CurryHoward.swap (x, y)    -- (y, x)
end
```

`x` e `y` son variables, de las que no se sabe nada; `#eval` no tendría qué ejecutar. `#reduce` sustituye `CurryHoward.swap` por su definición, da el paso de función y los dos de proyección, y entrega `(y, x)`: la cadena entera.

### El rodeo, con pruebas

Ahora, lo mismo en `Prop`: `x` e `y` son hipótesis, y el término es el del `example` de la sección 14.1.

```lean
section
variable (A B : Prop) (x : A) (y : B)

#reduce CH.swap ⟨x, y⟩
-- CH.swap ⟨x, y⟩
end
```

No ha hecho nada, y es deliberado. Por omisión, `#reduce` no toca las pruebas. Hay una opción para pedírselo:

```lean
section
variable (A B : Prop) (x : A) (y : B)

#reduce (proofs := true) CH.swap ⟨x, y⟩
-- CH.swap ⟨x, y⟩

#reduce (proofs := true) (fun (p : A ∧ B) => (⟨p.2, p.1⟩ : B ∧ A)) ⟨x, y⟩
-- ⟨⟨x, y⟩.right, ⟨x, y⟩.left⟩
end
```

La primera respuesta sigue igual. `CH.swap` es un teorema, y Lean no sustituye un teorema por su prueba: es lo que la sección 14.1 quería decir con que la archiva. En la segunda hemos escrito el cuerpo de `swap` en lugar de su nombre, con una adscripción para que `⟨…⟩` sepa qué construye. Ahí sí hay cálculo: `#reduce` da el paso de función, el primero de la cadena, y sustituye `p` por `⟨x, y⟩`. Es exactamente la eliminación del rodeo de implicación de la sección 2.7, la que convertía la derivación de nueve líneas en la de seis. Los dos rodeos de conjunción que aparecen entonces, `⟨x, y⟩.right` y `⟨x, y⟩.left`, se quedan sin reducir: en la versión 4.36.0, `#reduce` no simplifica las proyecciones de una prueba.

Con la disyunción sí llega hasta el final. Este término introduce `A ∨ B` por la izquierda y lo elimina de inmediato con el `match` de `or_swap`:

```lean
section
variable (A B : Prop) (x : A)

#reduce (proofs := true)
  (match (Or.inl x : A ∨ B) with
   | Or.inl a => (Or.inr a : B ∨ A)
   | Or.inr b => Or.inl b)
-- Or.inr x
end
```

El `match` sobre un constructor se sustituye por su alternativa (la regla de cálculo de la sección 8.3), y queda la prueba directa.

### Qué conclusión sacar

Los resultados son desiguales, y conviene decir con cuidado qué enseñan.

Por un lado, las pruebas de Lean son términos del mismo lenguaje que los programas, y las reglas de cálculo que eliminan un rodeo son las que evalúan una llamada. `CurryHoward.swap` y `CH.swap` tienen el mismo cuerpo, y el paso que `#reduce` da en uno es el que da en el otro.

Por otro, Lean no está hecho para normalizar pruebas, y se nota. Con los datos, calcular es el objetivo, y `#reduce` y `#eval` llegan al final. Con las pruebas, a Lean le basta comprobar que el término tiene el tipo que se dice, y para eso no necesita simplificarlo. `CH.swap ⟨x, y⟩` y `⟨y, x⟩` son dos pruebas de `B ∧ A`, una con rodeo y otra sin él, y Lean acepta cualquiera de las dos sin compararlas:

```lean
example (A B : Prop) (x : A) (y : B) : B ∧ A := CH.swap ⟨x, y⟩
example (A B : Prop) (x : A) (y : B) : B ∧ A := ⟨y, x⟩
```

En `Prop`, la normalización es una propiedad de fondo, la que sostiene resultados como la consistencia (sección 2.7), más que una operación que se vaya a ejecutar. El capítulo 15 da la razón: para Lean, dos pruebas de la misma proposición son iguales sin necesidad de mirarlas. Donde el cálculo sí trabaja a diario durante la comprobación de tipos es con los datos que aparecen dentro de los enunciados, y eso llegará en los capítulos 16 y 18.

## 14.10 `have` y `show` en modo término; `fun ⟨a, b⟩ => …`

Los términos de prueba de este capítulo caben en una o dos líneas. Los de los capítulos siguientes, no siempre, y un término largo, con paréntesis anidados, se lee mal. Lean ofrece tres ayudas que no añaden ninguna regla lógica: solo sirven para escribir el mismo término de forma más clara.

### `have`: dar nombre a un paso intermedio

Esta prueba encadena tres implicaciones:

```lean
example (A B C D : Prop) (f : A → B) (g : B → C) (h : C → D) (a : A) : D :=
  h (g (f a))
```

Se lee de dentro afuera, al revés de como se piensa. Con `have` se escribe en el orden del razonamiento:

```lean
example (A B C D : Prop) (f : A → B) (g : B → C) (h : C → D) (a : A) : D :=
  have b : B := f a
  have c : C := g b
  h c
```

> **Nuevo concepto (`have`).** `have nombre : P := prueba`, seguido en la línea siguiente de una expresión, demuestra la proposición `P`, le da nombre a esa prueba y permite usarla en la expresión que sigue. Es el `let` de la sección 7.4, para pruebas. El tipo se puede omitir si Lean lo deduce, pero casi siempre conviene escribirlo: es lo que hace legible el paso.

«Tenemos `B`, por `f a`. Tenemos `C`, por `g b`. Luego `D`, por `h c`.» Lógicamente, `have b : B := f a` seguido de un cuerpo es lo mismo que `(fun b => cuerpo) (f a)`: un rodeo puesto a propósito, como los lemas en una demostración de matemáticas. Al sustituir cada nombre por su prueba se recupera el término de una línea.

### `show`: decir qué se está demostrando

```lean
example (A : Prop) : ¬(A ∧ ¬A) :=
  show A ∧ ¬A → False from
    fun p => p.2 p.1

example (A : Prop) : ¬(A ∧ ¬A) :=
  fun p => show False from p.2 p.1
```

`show P from e` es la expresión `e`, acompañada de la declaración de que demuestra `P`; es pariente de la adscripción `(e : P)` de la sección 7.7. Lean comprueba que `P` es lo que se esperaba en ese punto, o algo que coincide con ello al desplegar definiciones. Tiene dos usos. Uno es de cortesía con el lector, como en el segundo ejemplo, que avisa de que `p.2 p.1` es una prueba de `False`. El otro es mostrar un enunciado en otra forma: en el primer ejemplo, `show` reescribe `¬(A ∧ ¬A)` como la implicación que es.

El enunciado, por cierto, es el principio de no contradicción, cuya derivación dio la sección 2.5: de `p : A ∧ ¬A` se obtienen la refutación `p.2` y la prueba `p.1`, y se aplica una a otra.

### `fun ⟨a, b⟩ => …`: un patrón en el parámetro

Cuando el argumento de una función es una conjunción, lo habitual es desmontarlo enseguida. El patrón se puede escribir en el propio `fun`:

```lean
example (A B : Prop) : A ∧ B → B ∧ A :=
  fun ⟨a, b⟩ => ⟨b, a⟩
```

Abrevia `fun p => match p with | ⟨a, b⟩ => ⟨b, a⟩`, la versión de la sección 14.3. Vale para cualquier estructura, también para `Iff` y para los pares de datos. No vale para `Or`, que tiene dos constructores y necesita dos alternativas.

### Un ejemplo con las tres

La distributividad de la conjunción sobre la disyunción, del ejercicio 4.3:

```lean
theorem distribute {A B C : Prop} : A ∧ (B ∨ C) → (A ∧ B) ∨ (A ∧ C) :=
  fun ⟨a, s⟩ =>
    match s with
    | Or.inl b =>
      have ab : A ∧ B := ⟨a, b⟩
      Or.inl ab
    | Or.inr c =>
      show (A ∧ B) ∨ (A ∧ C) from Or.inr ⟨a, c⟩
```

El patrón del `fun` separa la hipótesis en `a : A` y `s : B ∨ C`, y el `match` distingue los dos casos de `s`. En el primero, un `have` construye la conjunción antes de inyectarla; en el segundo, un `show` recuerda cuál es la conclusión. Sin esas ayudas, las alternativas serían `Or.inl ⟨a, b⟩` y `Or.inr ⟨a, c⟩`. Úsalas cuando el término deje de leerse solo.

### `_`: preguntar a Lean qué falta

Las tres ayudas anteriores sirven para escribir mejor un término que ya se conoce. Cuando no se conoce, hay una cuarta, de otra clase: escribir lo que se sepa y poner un guion bajo en cada lugar que falte. En una expresión, `_` significa «deduce tú lo que va aquí».

```lean
example (A B : Prop) : A ∧ B → B ∧ A :=
  fun p => ⟨_, _⟩
```

```text
Pruebas.lean:2:15: error: don't know how to synthesize placeholder for argument `right`
context:
A B : Prop
p : A ∧ B
⊢ A
Pruebas.lean:2:12: error: don't know how to synthesize placeholder for argument `left`
context:
A B : Prop
p : A ∧ B
⊢ B
```

Lean no puede deducir una prueba, así que da un error por cada guion. Pero cada error dice justo lo que hacía falta saber: tras `context:`, lo que hay disponible en ese lugar, y tras `⊢`, el tipo de lo que falta. (Salen en orden inverso al de lectura.) Son los dos huecos del paso 2 de la tabla de la sección 4.1, cada uno con su contexto: en uno falta una prueba de `B`, en el otro una de `A`, y en los dos se dispone de `p`.

La diferencia con `sorry` (sección 14.8) es que `sorry` tapa el hueco y el archivo compila, mientras que `_` lo enseña y no compila. Escribir una prueba rellenando huecos, mirando lo que Lean dice de cada uno, es la manera de trabajar que el capítulo 19 convertirá en la habitual.

### La tabla del capítulo

Todo lo anterior cabe en una tabla, que es la de construir y usar de la sección 8.7 con los nombres definitivos:

| Conectiva | Definición en Lean | Introducción | Eliminación |
|---|---|---|---|
| `A → B` | el tipo función | `fun a => …` | la aplicación, `f a` |
| `A ∧ B` | `structure And` | `And.intro a b`, `⟨a, b⟩` | `p.left`, `p.right`; `p.1`, `p.2`; un patrón `⟨a, b⟩` |
| `A ∨ B` | `inductive Or` | `Or.inl a`, `Or.inr b` | `match`, `Or.elim` |
| `True` | `inductive True` | `True.intro`, `trivial` | no tiene |
| `False` | `inductive False` | no tiene | `False.elim h`, `nomatch h` |
| `¬A` | `def Not`: es `A → False` | `fun a => …` | la aplicación, `notA a` |
| `A ↔ B` | `structure Iff` | `Iff.intro f g`, `⟨f, g⟩` | `h.mp`, `h.mpr` |

La Parte I necesitó dos capítulos para presentar dos sistemas, y un tercero para demostrar que eran el mismo. En Lean no hay nada que demostrar: la columna de la lógica y la de los programas son una sola columna.

## Ejercicios

Las plantillas están en `codigo/Cap14_Ejercicios.lean`, y las soluciones, en [F-soluciones-14.md](F-soluciones-14.md) y en `codigo/Cap14_Soluciones.lean`. Desde este capítulo las plantillas dan el enunciado completo y dejan `sorry` en el lugar de la prueba: se trata de sustituir cada `sorry` por un término. Mientras quede alguno, `lake lean Cap14_Ejercicios.lean`, ejecutado desde la carpeta `codigo`, mostrará un aviso `declaration uses sorry` por cada teorema sin terminar. Todo va dentro de `namespace CH`, y las plantillas repiten los teoremas del capítulo que hacen falta. No uses `Classical.em` ni los teoremas de la biblioteca: solo constructores, proyecciones, `match`, `fun` y lo que tú mismo hayas demostrado.

**Ejercicio 14.1 (★).** Para entrar en calor. El primero admite dos pruebas distintas: da las dos. El segundo es la derivación de la sección 2.4, y el tercero, el principio de no contradicción, escrito esta vez con un patrón en el `fun`.

```lean
theorem and_to_or {A B : Prop} : A ∧ B → A ∨ B :=
  sorry

theorem or_idem {A : Prop} : A ∨ A → A :=
  sorry

theorem non_contradiction {A : Prop} : ¬(A ∧ ¬A) :=
  sorry

theorem and_assoc_right {A B C : Prop} : (A ∧ B) ∧ C → A ∧ (B ∧ C) :=
  sorry
```

**Ejercicio 14.2 (★).** Tres enunciados en los que solo aparece la implicación. Demuéstralos. Los dos primeros tienen el mismo cuerpo que dos funciones del ejercicio 10.1: ¿cuáles? En el tercero, la hipótesis `a` se usa dos veces.

```lean
theorem const {A B : Prop} : A → B → A :=
  sorry

theorem flip_args {A B C : Prop} : (A → B → C) → (B → A → C) :=
  sorry

theorem share {A B C : Prop} : (A → B → C) → (A → B) → A → C :=
  sorry
```

**Ejercicio 14.3 (★★).** La distributividad en los dos sentidos. Demuestra el recíproco de `distribute` y reúne los dos en una equivalencia. Después busca con `#check` el teorema `and_or_left` de la biblioteca y compara su enunciado con el tuyo.

```lean
theorem distribute_converse {A B C : Prop} : (A ∧ B) ∨ (A ∧ C) → A ∧ (B ∨ C) :=
  sorry

theorem distribute_iff {A B C : Prop} : A ∧ (B ∨ C) ↔ (A ∧ B) ∨ (A ∧ C) :=
  sorry
```

**Ejercicio 14.4 (★★).** Las leyes de De Morgan que sí son demostrables (ejercicio 4.4). La primera es una equivalencia; la segunda, solo una implicación. En Python necesitaste funciones interiores con `def`; aquí bastan los `fun`.

```lean
theorem de_morgan {A B : Prop} : ¬(A ∨ B) ↔ ¬A ∧ ¬B :=
  sorry

theorem de_morgan_weak {A B : Prop} : ¬A ∨ ¬B → ¬(A ∧ B) :=
  sorry
```

**Ejercicio 14.5 (★★).** Sobre `↔`.

1. Demuestra que la equivalencia es reflexiva, simétrica y transitiva.
2. Demuestra que la estructura `Iff` equivale a la conjunción de dos implicaciones, que era su definición en el capítulo 2.
3. ¿Qué términos de prueba tienen `iff_refl` e `iff_trans`, vistos como programas? Relaciónalos con dos funciones de la sección 10.1.

```lean
theorem iff_refl {A : Prop} : A ↔ A :=
  sorry

theorem iff_symm {A B : Prop} : (A ↔ B) → (B ↔ A) :=
  sorry

theorem iff_trans {A B C : Prop} : (A ↔ B) → (B ↔ C) → (A ↔ C) :=
  sorry

theorem iff_as_and {A B : Prop} : (A ↔ B) ↔ (A → B) ∧ (B → A) :=
  sorry
```

**Ejercicio 14.6 (★★).** Una conectiva propia. `Not` enseña que una conectiva se puede definir con `def`, como una función que devuelve una proposición. Esta es la disyunción exclusiva, «una de las dos, pero no ambas»:

```lean
def ExclusiveOr (A B : Prop) : Prop :=
  (A ∧ ¬B) ∨ (B ∧ ¬A)

theorem xor_swap {A B : Prop} : ExclusiveOr A B → ExclusiveOr B A :=
  sorry

theorem xor_to_or {A B : Prop} : ExclusiveOr A B → A ∨ B :=
  sorry

theorem xor_not_iff {A B : Prop} : ExclusiveOr A B → ¬(A ↔ B) :=
  sorry
```

Lean despliega `ExclusiveOr A B` cuando le hace falta, igual que despliega `¬A`: puedes hacer `match` sobre una prueba suya como si fuera el `Or` que es.

**Ejercicio 14.7 (★★).** Dos hechos constructivos sobre la doble negación (ejercicio 5.3). La pista de entonces sigue valiendo: para el primero, `contrapositive` dos veces; para el segundo, el patrón de `not_not_excluded_middle`, con la hipótesis `k` usada dos veces.

```lean
theorem not_not_map {A B : Prop} (f : A → B) (nnA : ¬¬A) : ¬¬B :=
  sorry

theorem not_not_dne {A : Prop} : ¬¬(¬¬A → A) :=
  sorry
```

**Ejercicio 14.8 (★★★).** Oráculos. Completa el cuadro de equivalencias de la sección 5.4 con las conversiones de los ejercicios 5.4, 5.5 y 5.6. En todas, el principio clásico es una hipótesis.

```lean
theorem em_from_peirce {A : Prop}
    (peirce : ((A ∨ ¬A → False) → A ∨ ¬A) → A ∨ ¬A) : A ∨ ¬A :=
  sorry

theorem peirce_from_dne {A B : Prop} (dne : ¬¬A → A) (f : (A → B) → A) : A :=
  sorry

theorem de_morgan_classical {A B : Prop} (em : A ∨ ¬A) (notAnd : ¬(A ∧ B)) : ¬A ∨ ¬B :=
  sorry

theorem implies_to_or {A B : Prop} (em : A ∨ ¬A) (f : A → B) : ¬A ∨ B :=
  sorry

theorem contrapositive_converse {A B : Prop} (dne : ¬¬B → B) (f : ¬B → ¬A) (a : A) : B :=
  sorry
```

**Ejercicio 14.9 (★★★).** ¿Cuáles se pueden demostrar? De estos seis enunciados, cuatro tienen una prueba con las reglas de este capítulo y dos no la tienen.

1. Demuestra los cuatro que se pueden demostrar.
2. Para cada uno de los otros dos, describe en qué punto se atasca el intento y cita el resultado del capítulo 5 que asegura que no hay prueba.
3. ¿Qué teoremas del ejercicio 14.8 son esos dos enunciados, con un oráculo añadido como hipótesis?

```lean
theorem q1 {A B : Prop} : (¬A ∨ B) → (A → B) :=
  sorry

theorem q2 {A B : Prop} : (A → B) → (¬A ∨ B) :=
  sorry

theorem q3 {A B : Prop} : ¬¬(A ∧ B) → ¬¬A ∧ ¬¬B :=
  sorry

theorem q4 {A B : Prop} : (¬B → ¬A) → (A → B) :=
  sorry

theorem q5 {A B : Prop} : (¬B → ¬A) → (A → ¬¬B) :=
  sorry

theorem q6 {A B : Prop} : ¬(A → B) → ¬B :=
  sorry
```

## Resumen

- `Prop` es el tipo cuyos habitantes son las proposiciones, y cada proposición es un tipo cuyos habitantes son sus pruebas. `a : A`, con `A : Prop`, se lee «`a` es una prueba de `A`». Qué lo distingue de `Type` es asunto del capítulo 15.
- Un teorema es una definición cuyo tipo es una proposición. `theorem` tiene la forma de `def`, y Lean comprueba una prueba como comprueba cualquier definición: verificando su tipo. `example` es un teorema sin nombre. Los parámetros de la cabecera son las hipótesis.
- La implicación es el tipo función: se introduce con `fun` y se elimina aplicando. `And` e `Iff` son estructuras; `Or`, `True` y `False`, tipos inductivos con dos, uno y cero constructores; `Not A` es, por definición, `A → False`. Cada regla del capítulo 2 es un nombre de hipótesis, un `fun`, un constructor, una proyección, un `match` o una aplicación.
- Los ejemplos con nombre de la Parte I se escriben en Lean con el mismo término que tenían en el capítulo 3, y casi todos tienen un equivalente en la biblioteca: `And.symm`, `Or.symm`, `False.elim`, `mt`, `and_imp`, `Function.comp`. El `absurd` de la biblioteca no es el de la Parte I: recibe una prueba y su refutación.
- No hay trampas sin rastro: la recursión circular se rechaza por no terminar, el `match` incompleto por `Missing cases`, no existen `Any` ni las conversiones forzadas, y `sorry` deja un aviso. El análisis por casos es exhaustivo sin rama final, y `Or` lleva la etiqueta incorporada.
- `excluded_middle` no se puede completar, con el mismo error que en Python. Sí se demuestran `not_not_excluded_middle` y las conversiones entre principios clásicos, con el principio como hipótesis. `Classical.em` existe en la biblioteca y descansa sobre axiomas (capítulo 25).
- `#reduce` normaliza un término. Con datos elimina el rodeo de `swap` por completo; con pruebas hay que pedírselo con `(proofs := true)`, no despliega los teoremas y no simplifica las proyecciones. Las reglas de cálculo son las mismas, pero a Lean le basta con comprobar el tipo de una prueba.
- `have` da nombre a un paso intermedio, `show … from` declara qué se demuestra, y `fun ⟨a, b⟩ => …` desmonta una conjunción en el parámetro. No añaden reglas: hacen legible el término.

## Conceptos introducidos

- `Prop`, en versión mínima: el tipo cuyos habitantes son las proposiciones; `a : A` es una prueba de `A` (sección 14.1)
- `theorem`: definición cuyo tipo es una proposición; `example`; hipótesis como parámetros; la cabecera como juicio (sección 14.1)
- `∀ {A B : Prop},` en las respuestas de Lean, solo leído (sección 14.1)
- `namespace CH`; proposiciones implícitas o explícitas; el teorema de la vista previa de 4.8 (sección 14.1)
- `→` entre proposiciones: `fun` y aplicación; `modus_ponens`, `compose`; `Function.comp`; `Sort u`, solo leído (sección 14.2)
- `∧`, `And`, `And.intro`, `.left`/`.right`, `.1`/`.2`, `⟨a, b⟩`; `: Prop` en una declaración `structure`; `swap`; `And.symm` (sección 14.3)
- `∨`, `Or`, `Or.inl`, `Or.inr`, `match` como ($\lor\text{E}$), `Or.elim`; `or_swap`; `Or.symm` (sección 14.4)
- `True`, `True.intro`, `trivial`; `False`, `False.elim`, `nomatch`; `CH.absurd`; rechazo de la prueba circular; el catálogo de 4.6 en Lean (sección 14.5)
- `¬`, `Not` como definición que se despliega a `A → False`; `contrapositive`; el `absurd` del núcleo; `disjunctive_syllogism`, `double_negation_intro`, `triple_negation`; `mt`, `Or.resolve_left`, `not_not_intro` (sección 14.6)
- `↔`, `Iff`, `Iff.intro`, `.mp`/`.mpr`; `curry`, `uncurry`, `curry_iff`; precedencias; `and_imp`, `And.comm`, `not_not_not` (sección 14.7)
- El intento fallido `excluded_middle`; `sorry` en una prueba; `Classical.em`, solo nombrado; `not_not_excluded_middle`, `dne_from_em`, `em_from_dne`, `peirce_from_em`, `dne_from_peirce`; `not_not_em` (sección 14.8)
- `#reduce` y la opción `(proofs := true)` (sección 14.9)
- `have` y `show … from` en modo término; `fun ⟨a, b⟩ => …`; `distribute` (sección 14.10)
