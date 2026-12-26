# Capítulo 15. Universos: `Prop`, `Type` y `Sort`

## Objetivos de aprendizaje

Al terminar este capítulo sabrás:

- decir en qué universo vive un tipo dado (`Nat`, `List Type`, `α → β`, `A ∧ B`, un «para todo»), y comprobarlo con `#check`;
- leer `Sort u`, `Type u`, `.{u}` y `Type u_1` en las respuestas de Lean, y declarar tus propias definiciones polimórficas en universos con `universe u`;
- explicar por qué Lean no admite `Type : Type`;
- enunciar las dos propiedades que distinguen a `Prop` de `Type`, la irrelevancia de pruebas y la impredicatividad, y mostrar cada una con un experimento;
- explicar por qué las pruebas se borran al compilar y por qué un `match` sobre una prueba de `A ∨ B` no puede producir un dato;
- describir qué hace el kernel de Lean y por qué basta fiarse de él.

## Prerrequisitos

Del registro de conceptos, este capítulo usa:

- del [capítulo 4](04-la-correspondencia.md): la consistencia y las «pruebas de lo falso» (4.6), y la descripción en prosa de `Prop` y del núcleo (4.7);
- del [capítulo 5](05-intuicionista-y-clasica.md): la postura de Lean ante lo clásico y la noción mínima de axioma (5.6);
- del [capítulo 7](07-expresiones-y-funciones.md): `#check`, `#eval`, `#print`, `section` y `variable`; que `2 < 3` es una proposición y `2 == 3` un `Bool` (7.4);
- del [capítulo 8](08-datos.md): `structure`, `inductive`, `match`, y el mensaje `(kernel)` del «Para profundizar» de 8.5, que aquí se repite;
- del [capítulo 10](10-polimorfismo.md): los tipos como argumentos, `(α : Type) → α → α`, los argumentos implícitos y `@` (10.1); `Prod`, `Sum`, `Option`, `List`, y la consigna de leer `Type u_1` como `Type` (10.2);
- del [capítulo 14](14-conectivas-en-lean.md): `Prop` en su versión mínima, `theorem`, las conectivas, `CH.swap`, las dos pruebas de `and_to_or` (ejercicio 14.1), el mensaje sobre `Or.casesOn` (14.4) y `#reduce` (14.9).

No usa nada de los capítulos 11 a 13. El código está en `codigo/Cap15.lean`, comprobado con la toolchain `leanprover/lean4:v4.36.0`. El archivo no importa nada: repite el único teorema del capítulo 14 que necesita, `CH.swap`.

## Motivación: una pregunta que nunca hicimos

Desde el capítulo 7 venimos preguntando a Lean por el tipo de las cosas. `5` es un `Nat`. `Nat` es un `Type`, y de `Type` dijimos que era «el tipo de los tipos de datos». El capítulo 14 añadió un compañero: `Prop`, el tipo de las proposiciones.

Hay una pregunta obvia que no hemos hecho:

> Si en Lean toda expresión tiene un tipo, ¿qué tipo tiene `Type`? ¿Y por qué hay dos tipos de tipos, `Type` y `Prop`, si las proposiciones son tipos como los demás?

La primera pregunta parece un juego, pero de su respuesta depende que la lógica de Lean se sostenga: con la más sencilla, `Type : Type`, se podría demostrar lo falso. La segunda es la que el capítulo 14 dejó pendiente. `Prop` no es un `Type` con otro nombre. Tiene dos propiedades que ningún `Type` tiene, y de ellas salen tres hechos que ya has visto sin explicación: que Lean no normalice las pruebas (sección 14.9), que un `match` sobre una disyunción no pueda devolver un `Bool` (sección 14.4), y que las pruebas no cuesten nada en el programa compilado (sección 4.7).

Es un capítulo más conceptual que los anteriores, y por eso cada idea llega con un experimento. Tecléalos: casi todos son un `#check`.

## 15.1 `#check Type`: una torre

Hagamos la pregunta.

```lean
#check 5         -- 5 : Nat
#check Nat       -- Nat : Type
#check Type      -- Type : Type 1
#check Type 1    -- Type 1 : Type 2
#check Type 2    -- Type 2 : Type 3
```

`Type` tiene tipo, y es otro: `Type 1`. Este, a su vez, vive en `Type 2`, y así sin fin. No hay un último piso. El `Type` de siempre es el piso cero, y Lean lo escribe sin número:

```lean
#check Type 0    -- Type : Type 1
```

Hasta ahora nunca habías subido del piso cero, y es normal: en él viven todos los tipos de datos corrientes, como `Nat`, `String`, `List Nat` o `Nat → Bool`. Al piso uno se sube en cuanto un tipo se usa *como dato*. Una lista de tipos es un valor legítimo, porque en Lean los tipos son expresiones (sección 10.1):

```lean
#check [Nat, String]    -- [Nat, String] : List Type
#check List Type        -- List Type : Type 1
#check Nat → Type       -- Nat → Type : Type 1
#check Type → Type      -- Type → Type : Type 1
```

`[Nat, String]` es una lista cuyos elementos son tipos, así que es un `List Type`. Y `List Type` no cabe en `Type`. Lo mismo les pasa a las funciones que devuelven un tipo o lo reciben: la última línea es el tipo de `MyList`, que según la sección 10.2 era `MyList : Type → Type`.

También tus propias estructuras suben de piso si guardan tipos:

```lean
structure Catalog where
  name : String
  types : List Type

#check Catalog    -- Catalog : Type 1

def basics : Catalog := ⟨"básicos", [Nat, String, Bool]⟩

#eval basics.types.length    -- 3
```

Lean ha colocado `Catalog` en `Type 1` sin que se lo pidamos. Por lo demás es una estructura corriente: se construye y se calcula con ella.

> **Definición (Universo).** Un *universo* (universe) es un tipo cuyos habitantes son tipos. `Type`, `Type 1`, `Type 2`… son universos, y `Prop` también. El número que acompaña a `Type` es el *nivel* (level) del universo.

Cada tipo vive en un universo y solo en uno. `Nat` está en `Type`, y no está además en `Type 1`; el ejercicio 15.3 te enseña el mensaje que lo dice.

## 15.2 Por qué no `Type : Type`

### El intento

La torre parece una complicación gratuita. ¿No bastaría con un solo `Type`, que fuera su propio tipo? Lean se niega:

```lean
example : Type := Type
```

```text
Pruebas.lean:1:18: error: Type mismatch
  Type
has type
  Type 1
of sort `Type 2` but is expected to have type
  Type
of sort `Type 1`
```

El mensaje dice que `Type` tiene tipo `Type 1`, y no `Type`, que es lo que se esperaba. Las líneas `of sort` añaden el piso siguiente: `Type 1` vive en `Type 2`, y `Type`, en `Type 1`. Las verás en los errores `Type mismatch` cuando los dos tipos viven en universos distintos.

### La razón

> **Analogía (el conjunto de todos los conjuntos).** En la teoría de conjuntos de finales del siglo XIX se podía formar un conjunto con cualquier propiedad, y en particular «el conjunto de todos los conjuntos», que se contenía a sí mismo. Bertrand Russell observó en 1901 que entonces existe también el conjunto $R$ de los conjuntos que no se contienen a sí mismos, y que $R$ pertenece a $R$ exactamente cuando no pertenece. La teoría era contradictoria. El arreglo consistió en prohibir las colecciones demasiado grandes: la de todos los conjuntos no es un conjunto.

Es una analogía, y conviene decir hasta dónde llega. `Type : Type` sería «el tipo de todos los tipos, que se contiene a sí mismo», y la torre tiene el espíritu de aquel arreglo: la colección de los tipos de un piso no cabe en ese piso. Pero el argumento de Russell no se puede copiar tal cual, porque en una teoría de tipos «`a` tiene tipo `A`» no es una proposición que se pueda negar dentro del lenguaje. El resultado que de verdad se aplica es otro.

> **Teorema (Paradoja de Girard).** Una teoría de tipos con funciones dependientes en la que haya un universo que sea habitante de sí mismo es inconsistente: en ella se puede escribir un término cerrado del tipo vacío.

Lo demostró Jean-Yves Girard en 1972, a propósito de una teoría que Per Martin-Löf había propuesto el año anterior y que tenía, precisamente, `Type : Type`. La construcción es larga y no la reproduciremos; Antonius Hurkens encontró en 1995 una versión que cabe en una página. Lo que importa es la conclusión, y léela con los ojos de la sección 4.6: un término cerrado del tipo vacío es una prueba de `False`. Sería una trampa más en el catálogo de las «pruebas de lo falso», y esta vez sin `raise` ni recursión: un término hecho solo de funciones y aplicaciones, que además no termina nunca de calcular.

Por eso la torre. Con ella ningún universo se contiene a sí mismo, y la construcción de Girard no se puede escribir: en algún punto necesita pasar un tipo demasiado grande donde se espera uno del piso de abajo, y Lean responde con el mensaje anterior.

## 15.3 `Sort u`, `Prop` y `Type u`; `universe u`

### Una sola torre

¿Y dónde está `Prop` en la torre? Debajo de todo. Lean tiene una sola jerarquía, cuyos pisos se llaman `Sort 0`, `Sort 1`, `Sort 2`…, y `Prop` y `Type` son nombres cómodos para sus pisos. Con esta numeración todo `Type` se desplaza uno: el «piso cero» de la sección 15.1 es `Sort 1`. Cuando digamos «piso» sin más, seguiremos contando desde `Type`.

```lean
#check Sort 0    -- Prop : Type
#check Sort 1    -- Type : Type 1
#check Sort 2    -- Type 1 : Type 2
#check Prop      -- Prop : Type
```

Lean responde con el nombre cómodo siempre que puede. `Sort 0` es `Prop`, `Sort 1` es `Type`, y en general:

> **Definición (`Sort`, `Prop`, `Type`).** Los universos de Lean son `Sort 0`, `Sort 1`, `Sort 2`… `Prop` es el nombre de `Sort 0`, y `Type u`, el de `Sort (u + 1)`, donde `u` es por ahora un número cualquiera (0, 1, 2…); el apartado siguiente explica que Lean admite también una letra en ese lugar. Cada universo es un habitante del siguiente: `Sort u : Sort (u + 1)`.

| Con `Sort` | Nombre habitual | Algunos habitantes | Vive en |
|---|---|---|---|
| `Sort 0` | `Prop` | `True`, `A ∧ B`, `2 < 3` | `Type` |
| `Sort 1` | `Type` | `Nat`, `List Nat`, `Nat → Bool`, y también `Prop` | `Type 1` |
| `Sort 2` | `Type 1` | `Type`, `List Type`, `Catalog` | `Type 2` |
| `Sort (u + 1)` | `Type u` | | `Type (u + 1)` |

La tabla de tres pisos de la sección 14.1 era el arranque de esta: `5 : Nat : Type : Type 1`, y `fun p => ⟨p.2, p.1⟩ : A ∧ B → B ∧ A : Prop : Type`. Fíjate en que `Prop` es un habitante de `Type`, como `Nat`. Por eso `List Prop` y `Prop → Prop`, que es el tipo de `Not`, están en `Type` y no más arriba.

Ya se puede leer el error de quien intenta bajar de piso a la fuerza. Esta declaración pide que `Catalog` viva en `Type`:

```lean
structure Catalog : Type where
  name : String
  types : List Type
```

```text
Pruebas.lean:3:2: error: Invalid universe level for field `types`: Field has type
  List Type
at universe level
  2
which is not less than or equal to the structure's resulting universe level
  1
```

Los niveles del mensaje son los de `Sort`: el campo `types` es de tipo `List Type`, que vive en `Sort 2`, y la estructura se ha declarado en `Sort 1`, que es `Type`. Una estructura no puede vivir más abajo que sus campos.

### Definiciones para todos los pisos: `universe u`

Si cada piso es distinto, ¿hace falta una función identidad para `Type`, otra para `Type 1` y otra para `Prop`? Sería el problema que abrió el capítulo 10, la misma función escrita dos veces, un piso más arriba. La solución es la misma: un parámetro.

```lean
universe u v

def idSort {α : Sort u} (x : α) : α := x

#check idSort 5          -- idSort 5 : Nat
#check idSort Nat        -- idSort Nat : Type
#check idSort Type       -- idSort Type : Type 1
#check idSort trivial    -- idSort trivial : True
```

La orden `universe u v` declara dos *variables de universo*: nombres que representan un nivel cualquiera. `{α : Sort u}` dice entonces «`α` es un tipo de cualquier universo». Una sola definición sirve para un número, para un tipo, para `Type` y para una prueba. En cada línea Lean deduce dos cosas, el tipo `α` y el nivel `u`: `α` es `Nat` (`u` es 1), `Type` (`u` es 2), `Type 1` (`u` es 3) y `True` (`u` es 0). En `idSort Nat`, `Nat` no es el argumento de tipo: es el valor `x`, y su tipo, `Type`, es `α`.

> **Nuevo concepto (Polimorfismo de universos).** Una definición es *polimórfica en universos* (universe polymorphic) si su tipo menciona variables de universo. Cada vez que se usa, Lean elige los niveles que hacen falta, igual que deduce los argumentos implícitos. Las variables se declaran con `universe u`, y los niveles se escriben con números, variables, `u + 1` y `max u v`.

Lean enseña los parámetros de universo detrás del nombre, entre llaves y con un punto, y permite darlos a mano con esa misma sintaxis:

```lean
#print idSort
-- def idSort.{u} : {α : Sort u} → α → α :=
-- fun {α} x => x

#check @idSort.{0}    -- @idSort : ∀ {α : Prop}, α → α
#check @idSort.{1}    -- @idSort : {α : Type} → α → α
#check @idSort.{2}    -- @idSort : {α : Type 1} → α → α
```

`idSort.{u}` se lee «`idSort`, con un parámetro de universo `u`». Las tres últimas líneas son tres usos de la misma definición: con `u` igual a 0 es un teorema sobre proposiciones, y Lean lo muestra con el `∀` del capítulo 14; con 1, la `identity` de la sección 10.1.

Los niveles no son valores de tipo `Nat`: no se pueden calcular, ni guardar, ni recibir como un argumento corriente. Solo existen en las declaraciones.

Con esto se aclaran las tres notaciones que quedaron en reserva:

```lean
#check @Option.getD
-- @Option.getD : {α : Type u_1} → Option α → α → α

#check Function.comp
-- Function.comp.{u, v, w} {α : Sort u} {β : Sort v} {δ : Sort w} (f : β → δ) (g : α → β) : α → δ
```

`Type u_1` (sección 10.2) es `Type u` con una variable a la que `#check` ha puesto un nombre automático: `Option.getD` vale para tipos de cualquier piso de `Type`, pero no para proposiciones. `Sort u` (sección 14.2) es más general, e incluye a `Prop`. Por eso `Function.comp` compone funciones y encadena implicaciones, y `False.elim.{u} {C : Sort u}` entrega un dato o una prueba, según se le pida.

> **Advertencia (variables de universo sin declarar).** Si escribes `{α : Type u}` sin haber declarado `u`, Lean 4.36.0 lo acepta y añade la variable él mismo, como hacía con los nombres de tipo sin declarar (sección 10.1). Este libro las declara siempre.

### En qué universo vive un tipo compuesto

Queda saber dónde va a parar un tipo construido a partir de otros. Se le pregunta a Lean:

```lean
section
variable (α : Type u) (β : Type v)

#check α → β       -- α → β : Type (max u v)
#check α × β       -- α × β : Type (max u v)
#check α ⊕ β       -- α ⊕ β : Type (max u v)
#check List α      -- List α : Type u
#check Option α    -- Option α : Type u
end
```

La regla es la que el error de `Catalog` anunciaba: un tipo compuesto vive en el menor universo que da cabida a sus componentes. Una función de `α` en `β`, un par y una suma mencionan los dos tipos, y van al mayor de los dos niveles. Una lista o un opcional de `α` se quedan en el piso de `α`. No es una propiedad misteriosa de `List`: está escrita en su declaración, que ya se puede leer entera.

```lean
#check List    -- List.{u} (α : Type u) : Type u
#check Prod    -- Prod.{u, v} (α : Type u) (β : Type v) : Type (max u v)
```

Tus tipos genéricos pueden hacer lo mismo. Basta con declarar los parámetros con `Type u` en lugar de `Type`, y Lean calcula el resultado:

```lean
structure Pair (α : Type u) (β : Type v) where
  first : α
  second : β

#check Pair             -- Pair.{u, v} (α : Type u) (β : Type v) : Type (max u v)
#check Pair Nat String  -- Pair Nat String : Type
#check Pair Nat Type    -- Pair Nat Type : Type 1
```

En una biblioteca conviene escribir siempre `Type u`, y por eso lo hace la de Lean. En este libro casi nunca hará falta, y seguiremos escribiendo `Type`.

Hasta aquí, `Prop` es solo el piso de abajo. La regla del máximo, sin embargo, tiene una excepción, y la excepción es `Prop`. Antes de verla necesitamos su otra propiedad.

## 15.4 Irrelevancia de pruebas

### Dos pruebas del mismo enunciado

El ejercicio 14.1 pedía dos pruebas de `A ∧ B → A ∨ B`: una tomaba el lado izquierdo, `Or.inl p.1`, y la otra, el derecho, `Or.inr p.2`. La solución decía que Lean aceptaba ambas «sin distinguirlas». Ahora veremos que esa frase es literal. Para enunciarlo hace falta poder decir que dos cosas son iguales.

> **Nuevo concepto (`=` y `rfl`, versión mínima).** Si `a` y `b` son dos expresiones del mismo tipo, `a = b` es una proposición: «`a` y `b` son iguales». El término `rfl` la demuestra cuando Lean comprueba que los dos lados son la misma expresión después de calcular lo necesario: desplegar definiciones, aplicar funciones, evaluar. De dos expresiones que Lean identifica así se dice que son *iguales por definición* (definitionally equal). La sección 16.5 vuelve sobre `rfl`, y el capítulo 18 estudia la igualdad a fondo; aquí la usaremos solo como instrumento de medida.

```lean
example : 2 + 2 = 4 := rfl

#check 2 + 2 = 4    -- 2 + 2 = 4 : Prop
```

Lean calcula `2 + 2`, obtiene `4`, y acepta. Con datos distintos, `rfl` falla. El tipo suma de la sección 10.2 distingue sus dos lados:

```lean
example : (Sum.inl 1 : Nat ⊕ Nat) = Sum.inr 1 := rfl
```

```text
Pruebas.lean:1:49: error: Type mismatch
  rfl
has type
  ?m.11 = ?m.11
but is expected to have type
  Sum.inl 1 = Sum.inr 1
```

El mensaje dice que `rfl` prueba igualdades de la forma «algo igual a sí mismo» (`?m.11` es ese algo, todavía por determinar), y que `Sum.inl 1 = Sum.inr 1` no lo es. Son dos valores distintos, y no hay cálculo que convierta uno en otro: un constructor no se transforma en otro constructor.

Ahora, el mismo experimento en `Prop`, con las dos pruebas del ejercicio 14.1:

```lean
example (A B : Prop) (p : A ∧ B) : (Or.inl p.1 : A ∨ B) = Or.inr p.2 := rfl
```

Lean lo acepta. `Or` es `Sum` trasladado a `Prop`, con los mismos constructores, y sin embargo la prueba por la izquierda y la prueba por la derecha son iguales por definición. No ha habido ningún cálculo que lleve de `Or.inl` a `Or.inr`, porque no existe. Lo que hay es una regla.

> **Definición (Irrelevancia de pruebas).** Si `P` es una proposición y `h1` y `h2` son dos pruebas de `P`, entonces `h1` y `h2` son iguales por definición. Es una regla del verificador de tipos de Lean, no un teorema: para aplicarla no mira las pruebas, solo comprueba que lo son de la misma proposición. Se llama *irrelevancia de pruebas* (proof irrelevance), y se dice que es *definicional* porque la igualdad que da es por definición.

En su forma más desnuda:

```lean
example (P : Prop) (h1 h2 : P) : h1 = h2 := rfl
```

De `h1` y `h2` no sabemos nada, salvo que prueban lo mismo. Con eso basta. El otro ejemplo que el capítulo 14 dejó preparado es el de la sección 14.9, la prueba con rodeo y la prueba directa. Hace falta el teorema `swap` de entonces:

```lean
namespace CH

theorem swap {A B : Prop} : A ∧ B → B ∧ A :=
  fun p => ⟨p.2, p.1⟩

end CH

example (A B : Prop) (x : A) (y : B) : CH.swap ⟨x, y⟩ = ⟨y, x⟩ := rfl
```

Aquel día `#reduce` se negó a desplegar `CH.swap` y dejó el rodeo sin eliminar. Aquí da igual: `rfl` no necesita normalizar ninguno de los dos lados. Los dos son pruebas de `B ∧ A`, luego son iguales. Esa es la explicación que la sección 14.9 prometió. Lean no se molesta en normalizar las pruebas porque nunca necesita compararlas mirándolas.

### Por qué se quiere

La sección 4.7 lo adelantó: de un tipo de datos importa *qué* habitante se tiene, y de una proposición, solo *si* tiene alguno. Hay tres motivos para convertir esa actitud en una regla.

**Es lo que se hace en matemáticas.** Un teorema se usa por su enunciado: nadie escribe «por el teorema de Pitágoras, en la demostración de Euclides».

**Los datos pueden llevar pruebas sin estropearse.** Este es el motivo práctico, y la segunda mitad del libro vive de él. Una estructura puede guardar, junto a un dato, la prueba de que cumple algo:

```lean
structure Checked (P : Prop) where
  value : Nat
  ok : P

example (P : Prop) (h1 h2 : P) : (⟨5, h1⟩ : Checked P) = ⟨5, h2⟩ := rfl
```

`Checked P` es un número acompañado de una prueba de `P`. Vive en `Type`: es un dato. Dos valores con el mismo número son iguales aunque sus pruebas se hayan obtenido por caminos distintos. Sin irrelevancia, «el número 5, certificado» sería muchos valores diferentes, y compararlos obligaría a comparar demostraciones. El capítulo 17 hará que la proposición hable del propio número.

**Las pruebas se pueden tirar.** Si ningún resultado puede depender de qué prueba se tiene, un programa no necesita conservarlas. Lo veremos en la sección 15.6.

La irrelevancia tiene un precio, que es la otra cara del tercer motivo: de una prueba no se puede sacar información. También eso es de la sección 15.6.

> **Intuición.** Piensa en cada proposición como un tipo que tiene, a lo sumo, un habitante: o está vacío o tiene exactamente una prueba, con muchas maneras de escribirla. Es una imagen fiel de cómo se comporta `Prop`.

## 15.5 Impredicatividad de `Prop`

### El experimento

La sección 10.1 presentó la identidad con el tipo como argumento explícito, y dijo que su tipo, `(α : Type) → α → α`, se leía «dame un tipo `α`; te devuelvo una función de `α` en `α`». Aquí está otra vez, con otro nombre y junto a su versión para proposiciones:

```lean
def idType (α : Type) (x : α) : α := x

theorem idProp (A : Prop) (a : A) : A := a

#check (idType)    -- idType : (α : Type) → α → α
#check (idProp)    -- idProp : ∀ (A : Prop), A → A
```

El tipo de `idProp` es `(A : Prop) → A → A`. Lean lo escribe con `∀` porque el resultado es una proposición, como contó la sección 14.1, y hay que leerlo «para toda proposición `A`, `A` implica `A`». Es la misma flecha con nombre de la sección 10.1, y la escribiremos así hasta que el capítulo 16 presente el `∀`.

Preguntemos ahora por el universo de esos dos tipos:

```lean
#check (α : Type) → α → α    -- (α : Type) → α → α : Type 1
#check (A : Prop) → A → A    -- ∀ (A : Prop), A → A : Prop
```

La primera línea sigue la regla del máximo. El tipo `(α : Type) → α → α` menciona a `Type`, que vive en `Type 1`, y sube a `Type 1`: una función que recorre todos los tipos de un piso no cabe en ese piso. La segunda no sube. «Para toda proposición `A`, `A` implica `A`» recorre todo `Prop`, que vive en `Type`, y sin embargo es una proposición, un habitante de `Prop`. Y no solo al cuantificar sobre `Prop`:

```lean
#check (α : Type) → (x : α) → x = x      -- ∀ (α : Type) (x : α), x = x : Prop
#check (α : Type 7) → (x : α) → x = x    -- ∀ (α : Type 7) (x : α), x = x : Prop
```

La segunda flecha da nombre a un valor, `x`, y no a un tipo, porque el resultado `x = x` lo menciona. Es la misma notación; el capítulo 16 la estudia, y aquí solo nos interesa en qué universo cae. «Para todo tipo `α` y todo `x` de tipo `α`, `x` es igual a `x`» es una proposición, recorra `α` el piso que recorra.

> **Definición (Impredicatividad de `Prop`).** Un tipo función cuyo resultado es una proposición es una proposición, sea cual sea el universo del argumento. Dicho de otro modo: un «para todo» sobre cualquier tipo, incluido `Prop` mismo, sigue viviendo en `Prop`. Se dice que `Prop` es *impredicativo* (impredicative). Los universos `Type u` son *predicativos*: cuantificar sobre un universo da un tipo de un universo mayor.

Una definición es impredicativa cuando define un objeto recorriendo una colección de la que el propio objeto forma parte. «Para toda proposición `A`, `A → A`» es una proposición definida recorriendo todas las proposiciones, ella incluida.

### Lo que se puede hacer en `Prop` y no en `Type`

Que esté incluida no es una manera de hablar. Se puede aplicar `idProp` a su propio enunciado, y después a sí mismo:

```lean
#check idProp ((A : Prop) → A → A)
-- idProp (∀ (A : Prop), A → A) : (∀ (A : Prop), A → A) → ∀ (A : Prop), A → A

#check idProp ((A : Prop) → A → A) idProp
-- idProp (∀ (A : Prop), A → A) idProp : ∀ (A : Prop), A → A
```

En la primera línea, la proposición que recibe como `A` es su propio enunciado. En la segunda, además, la prueba que recibe es él mismo. Con `idType` no se puede:

```lean
#check idType ((α : Type) → α → α) idType
```

```text
Pruebas.lean:3:14: error: Application type mismatch: The argument
  (α : Type) → α → α
has type
  Type 1
of sort `Type 2` but is expected to have type
  Type
of sort `Type 1` in the application
  idType ((α : Type) → α → α)
```

(La línea 3 es la del `#check`, en un archivo que tiene antes la definición de `idType`; tras el error, Lean añade una línea con `sorry` en el lugar de lo que no ha podido comprobar.) `idType` espera un tipo del piso cero, y su propio tipo vive en el piso uno. Es el muro que impide la paradoja de Girard, visto de cerca.

### La regla exacta

Queda por ver cómo conviven la regla del máximo y su excepción. Lean las reúne en una sola:

```lean
section
variable (α : Sort u) (β : Sort v)

#check α → β    -- α → β : Sort (imax u v)
end
```

`imax u v` es el «máximo impredicativo»: vale 0 cuando `v` es 0, y `max u v` en los demás casos. Si el resultado es una proposición (`v` es 0), la función es una proposición. Si no, rige el máximo. Lo que vimos con `Type u` y `Type v` en la sección 15.3 es este caso, porque sus niveles de `Sort` son `u + 1` y `v + 1`, que nunca valen 0: `Sort (imax (u + 1) (v + 1))` es `Type (max u v)`. La regla vale igual para las flechas con nombre.

La excepción alcanza también a los tipos inductivos: uno declarado en `Prop` puede guardar en sus constructores datos de cualquier universo sin subir de piso. El capítulo 17 lo aprovechará para el cuantificador existencial; el precio es la restricción de eliminación de la sección 15.6.

Una consecuencia que confunde las primeras veces: cuando el resultado es una proposición y el argumento no lo es, Lean muestra la flecha con `∀` aunque nadie haya puesto nombre al argumento.

```lean
#check Nat → False     -- ∀ (a : Nat), False : Prop
#check True → False    -- True → False : Prop
#check False → Nat     -- False → Nat : Type
```

`Nat → False` es la proposición «para todo número, lo falso», y Lean inventa el nombre `a`. Entre dos proposiciones deja la flecha, que se lee como implicación. La tercera línea es un tipo de datos: su resultado es `Nat`.

### Por qué se quiere, y por qué no es peligrosa

**Sin ella no se podría enunciar casi nada.** Los enunciados interesantes cuantifican: «para todo tipo `α` y toda lista de `α`…», «para toda proposición `A`…». Si cada «para todo» subiera de universo, como en `Type`, esos enunciados no serían proposiciones. Vivirían en `Type 1`, en `Type 2` o más arriba, según lo que recorrieran, y las conectivas del capítulo 14, que reciben proposiciones, no se les podrían aplicar: `∧` no podría unir dos de ellos y `¬` no podría negarlos. Con la impredicatividad, todo enunciado está en el mismo sitio, por mucho que recorra, y `swap`, que vale «para cualesquiera proposiciones `A` y `B`», es un enunciado tan corriente como `True`.

**Permite definir por «para todo».** Una proposición se puede definir cuantificando sobre todas las proposiciones. El ejercicio 15.6 define así la conjunción y lo falso, sin `structure` ni `inductive`.

¿Y por qué aquí no reaparece la paradoja de Girard, que nacía justamente de un universo demasiado generoso consigo mismo? La respuesta completa es un teorema sobre la teoría de Lean que este libro no demuestra. La idea sí cabe en unas líneas, y enlaza las dos propiedades del capítulo:

> **Intuición (por qué `Prop` puede ser impredicativo).** Por la irrelevancia, una proposición es un tipo con un habitante a lo sumo. Una prueba de «para todo `x`, `P x`» consiste en una prueba de cada `P x`, y como de cada una hay una sola posibilidad, del total hay también una sola, por muchos `x` que haya. Cuantificar no hace crecer a una proposición: sigue teniendo un habitante o ninguno. En `Type` ocurre lo contrario. Una función que elige un dato para cada tipo de un universo tiene tantas posibilidades que no cabe en él. La paradoja de Girard necesita tipos grandes que quepan en universos pequeños, y las proposiciones nunca son grandes.

La letra pequeña es la del final de la sección anterior: todo esto exige que de una prueba no se pueda extraer información. Lean tiene que impedirlo.

## 15.6 Dos consecuencias: pruebas que se borran, pruebas que no se pueden mirar

### El borrado

La sección 4.7 dijo que las pruebas «se comprueban, y después se descartan». Se puede ver. Tomemos la estructura `Checked` de la sección 15.4 y certifiquemos un número con una prueba cualquiera:

```lean
def certified : Checked (True ∨ ¬True) := ⟨5, Classical.em True⟩

#eval certified.value    -- 5
#eval certified          -- { value := 5, ok := _ }
```

La primera cosa que mirar es el `_` de la última línea. `#eval` compila la expresión y la ejecuta (sección 14.9). Al mostrar el resultado, Lean pone `_` en el campo `ok`: de una prueba no hay nada que enseñar. Que en el valor compilado ese campo ni siquiera existe lo muestra lo siguiente.

La segunda es de dónde viene la prueba. `Classical.em True` usa el tercero excluido de la biblioteca, que según las secciones 5.6 y 14.8 descansa sobre axiomas: constantes sin definición, para las que no hay código que ejecutar. Si el programa necesitara la prueba para correr, no podría correr. Corre, y devuelve 5. (Es la única vez que lo usaremos antes del capítulo 25, y lo hacemos precisamente porque no se puede ejecutar.)

> **Nuevo concepto (Borrado de pruebas).** Al compilar, Lean elimina las pruebas: los argumentos, campos y resultados cuyo tipo es una proposición no generan código ni ocupan memoria. Se llama *borrado de pruebas* (proof erasure). También se borran los tipos que se pasan como argumentos. Es correcto porque ningún cálculo puede depender de una prueba, y eso lo garantiza la restricción que viene a continuación.

Un programa puede cargar con todas las demostraciones que se quiera sobre sus datos, y el ejecutable será el mismo que si no las llevara. Y puede apoyarse en un teorema clásico para justificar que es correcto, como anunció la sección 5.6, porque esa justificación no llega al código.

### La restricción de eliminación

El «Para profundizar» de la sección 14.4 dejó una deuda. Esta función, que intenta averiguar de qué lado viene una disyunción, se rechaza:

```lean
def side {A B : Prop} (s : A ∨ B) : Bool :=
  match s with
  | Or.inl _ => true
  | Or.inr _ => false
```

```text
Pruebas.lean:2:2: error(nested.lean.propRecLargeElim): Tactic `cases` failed with a nested error:
Tactic `induction` failed: recursor `Or.casesOn` can only eliminate into `Prop`
```

El mensaje sigue durante una docena de líneas con detalles internos, y nombra unas tácticas que no hemos escrito: son las piezas con que Lean traduce el `match`. La frase que importa es la segunda línea, la última de las que hemos copiado. `Or.casesOn` es el nombre interno del análisis por casos sobre `Or`, y «solo puede eliminar hacia `Prop`» quiere decir que la conclusión de ese análisis tiene que ser una proposición. `Bool` es un dato.

Con lo que sabes ahora, la razón se puede dar entera. Supón que Lean aceptara `side`, y aplícala a las dos pruebas de `True ∨ True`:

- `side (Or.inl trivial)` sería `true`, por la primera alternativa;
- `side (Or.inr trivial)` sería `false`, por la segunda;
- pero `Or.inl trivial` y `Or.inr trivial` son dos pruebas de la misma proposición, y por la irrelevancia son iguales. Una función da el mismo resultado sobre argumentos iguales, luego `true` sería igual a `false`.

Tendríamos una prueba de `true = false`, que es tanto como una prueba de lo falso. La irrelevancia de pruebas y un `match` que extrae datos de una prueba no pueden convivir. Lean se queda con la irrelevancia.

> **Definición (Restricción de eliminación, primera versión).** El análisis por casos sobre una prueba solo puede concluir una proposición. De un habitante de un tipo de `Prop` no se pueden extraer datos de un `Type`. El término técnico para «extraer hacia `Type`» es *eliminación grande* (large elimination), y por eso aparece `LargeElim` en el código del error.

La otra consecuencia de la sección dice lo mismo desde el lado del compilador. En el programa compilado la prueba `s` no existe, de modo que no habría nada que examinar.

Hacia `Prop` no hay ningún problema. `or_swap` hace `match` sobre una prueba de `A ∨ B` y entrega otra prueba, que tampoco importa cuál es. Todo el capítulo 14 trabajaba dentro de `Prop`, y por eso no tropezamos con la restricción.

Hay excepciones, y las tenías delante. `False.elim` entrega un habitante de cualquier `Sort u`, datos incluidos, y Lean admite también esta función:

```lean
def fromFalse (h : False) : Nat := nomatch h

def fromAnd (A B : Prop) (p : A ∧ B) : Nat :=
  match p with
  | ⟨_, _⟩ => 5
```

No contradicen lo anterior. Un `match` sobre `False` no tiene alternativas, y uno sobre `And` tiene una sola, cuyos campos son pruebas: en ninguno de los dos casos se aprende nada al mirar, porque no hay dos caminos entre los que distinguir. El argumento de `side` necesitaba dos constructores. La regla precisa se llama *eliminación de singleton*, y el [capítulo 17](17-pares-dependientes.md) la enuncia.

Ese mismo capítulo saca la consecuencia más importante de la restricción. «Existe un `x` tal que…» será una proposición, y su prueba contendrá un testigo. La restricción dice que ese testigo no se puede sacar de la prueba para calcular con él. Quien quiera el dato tendrá que pedirlo en `Type`.

## 15.7 `Prop` frente a `Bool`: primer contacto

Quien llega de otros lenguajes ve `Prop` y piensa en `bool`. La sección 7.4 ya avisó de que no lo es: `2 == 3` es un `Bool`, y `2 < 3`, una proposición. Ahora se puede decir en qué consiste la diferencia.

```lean
#check true             -- Bool.true : Bool
#check True             -- True : Prop
#check Bool             -- Bool : Type
#check true && false    -- true && false : Bool
#check True ∧ False     -- True ∧ False : Prop
#eval true && false     -- false
```

`Bool` es un tipo de datos con dos valores, `true` y `false`, y sus operaciones se calculan. `Prop` es un universo. Sus habitantes no son dos valores: son tipos, infinitos, cada uno con sus pruebas. `True ∧ False` no «vale `false`»: es un tipo perfectamente formado que resulta no tener habitantes. (Lean escribe `Bool.true` porque `true` es un constructor de `Bool`.)

| | `Bool` | `Prop` |
|---|---|---|
| Qué es | un tipo de datos (`Bool : Type`) | un universo (`Prop : Type`) |
| Sus habitantes | dos valores: `true`, `false` | las proposiciones, que son tipos |
| `true` / `True` | un valor | un tipo con una prueba, `trivial` |
| Operaciones | `&&`, `\|\|`, `!`, `==`: funciones que calculan | `∧`, `∨`, `¬`, `=`: forman enunciados |
| Qué se hace con ellos | evaluar, con `#eval` | demostrar, con un término |
| Tercero excluido | se comprueba caso a caso | no tiene prueba sin axiomas (sección 14.8) |

La última fila merece un experimento. En `Bool` el tercero excluido es un cálculo:

```lean
example (b : Bool) : (b || !b) = true :=
  match b with
  | true => rfl
  | false => rfl
```

`Bool` tiene dos constructores, y el `match` los recorre: en cada alternativa `b` es un valor concreto, y `rfl` hace la cuenta. Es la primera vez que las alternativas de un `match` no tienen el mismo tipo: Lean sustituye `b` en el enunciado, así que la primera debe probar `(true || !true) = true` y la segunda, `(false || !false) = true`. Es la tabla de verdad. Con `A ∨ ¬A` no hay nada parecido, porque una proposición `A` no es un dato con dos formas posibles. Las tablas de verdad son la lógica de `Bool`; la de `Prop` es la del capítulo 2.

Los dos mundos se comunican, y Lean lo hace a veces sin avisar:

```lean
#check (true : Prop)    -- true = true : Prop

#eval 2 < 3    -- true
```

De `Bool` a `Prop` se pasa siempre: donde se espera una proposición y hay un booleano `b`, Lean pone la proposición `b = true`. En sentido contrario, `#eval` ha contestado `true` a una proposición. No la ha demostrado al estilo del capítulo 14: ha ejecutado un procedimiento que la decide, el mismo que hace funcionar `if n < m` (sección 7.4). Ese paso solo existe para las proposiciones que tienen tal procedimiento, y no todas lo tienen:

```lean
#eval (fun (n : Nat) => n) = (fun n => n + 0)
```

```text
Pruebas.lean:1:0: error: failed to synthesize
  Decidable ((fun n => n) = fun n => n + 0)
```

(El mensaje acaba con una sugerencia de diagnóstico que omitimos.) «¿Son la misma función?» es una proposición bien formada, pero Lean no tiene un programa que lo averigüe probando con todos los números, y no puede dar un `Bool`. `Decidable` es el nombre de ese mecanismo. El [capítulo 21](21-automatizacion.md) lo explica y cierra la comparación; hasta entonces, la regla práctica es que con `Bool` se calcula y con `Prop` se enuncia y se demuestra.

## 15.8 La teoría de Lean en un párrafo; el kernel

### La teoría

Ya tienes las piezas para leer la descripción técnica de Lean, tal como suele darse:

> Lean se basa en una teoría de tipos dependientes: una variante del *Cálculo de Construcciones Inductivas* (Calculus of Inductive Constructions), con una jerarquía numerable de universos `Sort u`, en la que `Prop = Sort 0` es impredicativo y tiene irrelevancia de pruebas definicional y `Type u = Sort (u + 1)` es predicativo; con tipos función dependientes, tipos inductivos y tipos cociente.

Frase por frase:

- **Universos.** Son este capítulo.
- **Tipos función dependientes.** Son las flechas con nombre, como `(α : Type) → α → α`, en las que el tipo del resultado menciona al argumento. Las has usado desde el capítulo 10 con tipos como argumento; el [capítulo 16](16-funciones-dependientes.md) las generaliza a argumentos que son valores y obtiene de ellas el `∀`.
- **Tipos inductivos.** Son los que declaran `inductive` y `structure`: `Nat`, `List`, `And`, `Or`, `False`. La lógica del capítulo 14 no se añadió a la teoría, se definió dentro de ella. Los capítulos 17, 18 y 23 presentan los que faltan: el cuantificador existencial, la igualdad y las relaciones definidas por reglas. El capítulo 22 muestra la regla de eliminación que cada uno trae consigo.
- **Tipos cociente (quotient types).** Permiten construir un tipo nuevo a partir de otro declarando iguales algunos de sus elementos, como se hace con las fracciones $\frac{1}{2}$ y $\frac{2}{4}$. No los usaremos; el capítulo 25 los nombra al hablar de los axiomas.

El Cálculo de Construcciones es el de Coquand y Huet que cerraba la nota histórica de la sección 5.7. Ampliado con tipos inductivos es la base del asistente Coq (hoy llamado Rocq); la variante de Lean se distingue, entre otras cosas, por la irrelevancia definicional y por los cocientes. A esta teoría se añaden tres axiomas, que el capítulo 25 presenta. Todo lo demás que ofrece Lean se traduce a términos de esta teoría.

### El kernel

La sección 4.7 habló del *núcleo* de Lean, y la sección 8.5 enseñó un mensaje de error que empezaba por `(kernel)`. En este libro «núcleo» nombra también la biblioteca que viene con Lean, así que a este componente lo llamaremos, como hace todo el mundo, por su nombre en inglés.

> **Definición (Kernel).** El *kernel* es el componente de Lean que decide qué definiciones y teoremas se admiten. Recibe cada declaración completa (un nombre, un tipo y un término) y comprueba que el término tiene ese tipo según las reglas de la teoría. Es un verificador de tipos y nada más.

Antes del kernel trabaja otro componente, mucho mayor, el *elaborador* (elaborator). Es el que entiende lo que tú escribes: deduce los argumentos implícitos y los niveles de universo, decide qué significa `⟨…⟩` en cada sitio, traduce los `match`. Su resultado es un término sin nada sobrentendido, y ese es el que recibe el kernel. Puedes ver una aproximación con una opción de impresión:

```lean
set_option pp.explicit true in
#print CH.swap
-- theorem CH.swap : ∀ {A B : Prop}, And A B → And B A :=
-- fun {A B} p => @And.intro B A (@And.right A B p) (@And.left A B p)
```

`set_option … in` cambia una opción de Lean solo para la orden que sigue, y `pp.explicit` pide que se muestren los argumentos implícitos. Nosotros escribimos `fun p => ⟨p.2, p.1⟩`. El kernel ve una función, unas cuantas aplicaciones y los nombres de un constructor y dos proyecciones, cada uno con todos sus argumentos. Comprobar que ese término tiene el tipo `And A B → And B A` es aplicar las reglas de tipado del capítulo 3: la de la abstracción, la de la aplicación, y mirar en la declaración de `And` qué tipo tienen `And.intro`, `And.left` y `And.right`.

Eso es comprobar una demostración. La frase de la sección 4.7, «comprobar una demostración es comprobar un tipo», describe literalmente lo que hace este programa.

¿Qué sabe el kernel? Poco, y es deliberado:

- las reglas de tipado de las funciones y de los universos, incluido `imax`;
- cómo admitir un tipo inductivo y qué reglas de cálculo trae. El error que enseñaba el «Para profundizar» de la sección 8.5, `(kernel) arg #1 of 'Bad.mk' has a non positive occurrence…`, era el kernel rechazando la declaración de un tipo con el que se podría escribir un cálculo que no termina;
- cuándo dos expresiones son iguales por definición: calculando, y con la irrelevancia de pruebas.

¿Qué no sabe? Todo lo demás: ni notaciones, ni argumentos implícitos. Tampoco conoce las *tácticas* de la Parte IV, que son programas que fabrican términos de prueba: cuando una táctica termina, su término pasa por el kernel como cualquier otro. Ni siquiera la comprobación de terminación del capítulo 9 está en él: el elaborador traduce cada definición recursiva a una forma primitiva que el kernel sí entiende, y que veremos en el capítulo 22.

> **Intuición (por qué importa que sea pequeño).** El elaborador y las tácticas suman cientos de miles de líneas, y tienen errores, como todo programa de ese tamaño. No importa. Si uno de ellos fabrica un término incorrecto, el kernel lo rechaza, y lo peor que puede pasar es que Lean no acepte una demostración que era buena. Para que Lean acepte una demostración *mala* tiene que equivocarse el kernel, que es un programa de unos miles de líneas, estable, y cuyas reglas están escritas y estudiadas fuera de él. Hay además verificadores independientes, escritos por otras personas, capaces de volver a comprobar los términos que Lean ha aceptado.

Compara con la sección 4.6, donde un error de mypy con una `lambda` bastó para «demostrar» lo falso: allí el verificador era todo lo que había.

Conviene decir también qué no garantiza. El kernel certifica que el término tiene el tipo, no que el tipo diga lo que tú crees que dice: si enuncias mal un teorema, tendrás una demostración impecable de otra cosa. Y admite lo que se le ordene admitir: un axioma es una declaración sin término, y `sorry` se apoya en uno. Al fiarte de un teorema de Lean te fías de tres cosas: del kernel, de los axiomas que el teorema use, que se pueden listar (capítulos 19 y 25), y de tu lectura del enunciado.

## Ejercicios

Las plantillas están en `codigo/Cap15_Ejercicios.lean`, y las soluciones, en [F-soluciones-15.md](F-soluciones-15.md) y en `codigo/Cap15_Soluciones.lean`. En los ejercicios de predicción, escribe tu respuesta *antes* de ejecutar el `#check`: equivocarse y entender por qué es el ejercicio. Las plantillas empiezan con `universe u v` y repiten las definiciones del capítulo que hacen falta.

**Ejercicio 15.1 (★).** La torre. ¿Qué responde Lean a cada línea?

```lean
#check Bool
#check List Bool
#check Bool → Type
#check List (Type → Type)
#check Type 3
#check Prop → Prop
#check Nat × Prop
#check List (List Type)
```

**Ejercicio 15.2 (★).** Las reglas. ¿En qué universo vive cada tipo? Hay dos líneas que se parecen mucho y tienen respuestas muy distintas: di cuáles y por qué.

```lean
section
variable (α : Type u) (β : Type v) (P : Prop)

#check α → List β
#check Option (α × β)
#check List (α → Type)
#check P → α
#check α → Prop
#check α → P
end
```

**Ejercicio 15.3 (★★).** Tipos propios.

1. Predice las cuatro respuestas.
2. La declaración de `TypeTree` se rechaza. Descoméntala en la plantilla, lee el mensaje y arréglala de dos maneras distintas.
3. Comprueba que `example : Type 1 := Nat` se rechaza y explica el mensaje. ¿Por qué no contradice que `Type : Type 1`?

```lean
structure Tagged (α : Type u) where
  tag : String
  item : α

#check Tagged
#check Tagged Nat
#check Tagged Type
#check Tagged (Tagged Prop)
```

```lean
inductive TypeTree : Type where
  | leaf (α : Type)
  | node (left right : TypeTree)
```

**Ejercicio 15.4 (★★).** Irrelevancia. De estas siete igualdades, Lean acepta `rfl` como prueba de cinco. Decide cuáles antes de probar, y después sustituye cada `sorry` por `rfl`. En la plantilla, las dos que fallan deben quedar comentadas al terminar.

```lean
example (A : Prop) (a : A) : (Or.inl a : A ∨ A) = Or.inr a := sorry

example (A B : Prop) (f g : A → B) : f = g := sorry

example (b1 b2 : Bool) : b1 = b2 := sorry

example (P : Prop) (h1 h2 : P) : (⟨7, h1⟩ : Checked P) = ⟨7, h2⟩ := sorry

example (α : Type) (x : α) : (Sum.inl x : α ⊕ α) = Sum.inr x := sorry

example (A : Prop) (h1 h2 : ¬¬A) : h1 = h2 := sorry

example : (trivial : True) = True.intro := sorry
```

**Ejercicio 15.5 (★★).** ¿Proposición o tipo de datos? Predice el universo de cada tipo. Recuerda que cuando el resultado es una proposición Lean responde con `∀`.

```lean
#check (A : Prop) → A ∨ ¬A
#check (α : Type) → List α → Nat
#check (A : Prop) → Prop
#check (n : Nat) → Type
#check (A : Prop) → (B : Prop) → (A → B) → B
#check (f : Nat → Nat) → f = f
```

**Ejercicio 15.6 (★★★).** Conectivas definidas con un «para todo». Gracias a la impredicatividad, la conjunción y lo falso se pueden definir sin `structure` ni `inductive`: «`A` y `B`» es «todo lo que se sigue de `A` y `B` juntas, se cumple», y «falso» es «todo se cumple».

1. Demuestra los cinco teoremas. En cada prueba tendrás que elegir a qué proposición `C` aplicas la hipótesis.
2. Define tú `OrEnc` con la misma idea, inspirándote en el tipo de `Or.elim`, y demuestra `OrEnc A B ↔ A ∨ B`.
3. `PairEnc` es la misma definición de `AndEnc` con `Type` en lugar de `Prop`. ¿En qué universo vive `PairEnc Nat String`? ¿Qué consecuencia tiene para usarla como sustituto de `Nat × String`?

```lean
def AndEnc (A B : Prop) : Prop := (C : Prop) → (A → B → C) → C

def FalseEnc : Prop := (C : Prop) → C

theorem AndEnc.intro {A B : Prop} (a : A) (b : B) : AndEnc A B :=
  sorry

theorem AndEnc.left {A B : Prop} (p : AndEnc A B) : A :=
  sorry

theorem AndEnc.right {A B : Prop} (p : AndEnc A B) : B :=
  sorry

theorem and_enc_iff {A B : Prop} : AndEnc A B ↔ A ∧ B :=
  sorry

theorem false_enc_iff : FalseEnc ↔ False :=
  sorry

def PairEnc (α β : Type) := (γ : Type) → (α → β → γ) → γ
```

**Ejercicio 15.7 (★★).** Eliminación. De estas cuatro definiciones, Lean acepta tres.

1. Di cuál se rechaza, y por qué las otras tres no chocan con la restricción de eliminación.
2. Supón que Lean aceptara la rechazada. Siguiendo el argumento de la sección 15.6, escribe dos expresiones que serían iguales por la irrelevancia de pruebas y cuyos resultados serían `0` y `1`.

```lean
def fromFalse (h : False) : Nat := nomatch h

def ignoring (A B : Prop) (_ : A ∨ B) : Nat := 0

theorem toProp (A B : Prop) (s : A ∨ B) : B ∨ A :=
  match s with
  | Or.inl a => Or.inr a
  | Or.inr b => Or.inl b
```

```lean
def whichSide (A B : Prop) (s : A ∨ B) : Nat :=
  match s with
  | Or.inl _ => 0
  | Or.inr _ => 1
```

**Ejercicio 15.8 (★★).** `Bool` y `Prop`.

1. Clasifica cada expresión: ¿es un `Bool` o una proposición? Compruébalo.
2. Demuestra el principio de no contradicción para booleanos, por casos.
3. El enunciado análogo para proposiciones es `non_contradiction`, del ejercicio 14.1, cuya prueba era `fun ⟨a, notA⟩ => notA a`. ¿En qué se diferencian las dos pruebas? ¿Cuál de los dos enunciados se podría comprobar con `#eval` para un caso concreto?

```lean
#check 3 == 4
#check 3 < 4
#check !true
#check ¬True
#check true || false
#check (true || false : Prop)
```

```lean
example (b : Bool) : (b && !b) = false :=
  sorry
```

## Resumen

- Todo tipo vive en un universo, y cada universo, en el siguiente: `Nat : Type : Type 1 : Type 2`… Se sube de piso cuando un tipo se usa como dato: `List Type : Type 1`.
- `Type : Type` haría la teoría inconsistente (paradoja de Girard): se podría escribir un término de tipo `False`. El conjunto de todos los conjuntos de Russell es una analogía útil, no el mismo argumento.
- Hay una sola jerarquía, `Sort u`. `Prop` es `Sort 0` y `Type u` es `Sort (u + 1)`. `universe u` declara variables de universo, y una definición que las usa vale en todos los pisos; `.{u}` y `Type u_1` son la manera en que Lean lo muestra.
- Un tipo compuesto vive en el menor universo que da cabida a sus componentes: `α → β` y `α × β`, en `Type (max u v)`; `List α`, en el de `α`.
- Irrelevancia de pruebas: dos pruebas de la misma proposición son iguales por definición, y `rfl` lo comprueba sin mirarlas. Por eso Lean no necesita normalizar pruebas, y por eso los datos pueden llevar pruebas sin que eso afecte a su igualdad.
- Impredicatividad: un «para todo» cuyo resultado es una proposición es una proposición, recorra lo que recorra. En `Type`, cuantificar sobre un universo sube de universo. La regla general es `Sort (imax u v)`.
- Las pruebas se borran al compilar. A cambio, el análisis por casos sobre una prueba solo puede concluir una proposición: si pudiera producir un dato, la irrelevancia daría `true = false`. `False` y `And` son excepciones inofensivas (capítulo 17).
- `Bool` es un tipo de datos con dos valores que se calculan. `Prop` es un universo de tipos que se demuestran. Las tablas de verdad son la lógica de `Bool`.
- Lean es una variante del Cálculo de Construcciones Inductivas: universos, tipos función dependientes, tipos inductivos y cocientes. El kernel es un verificador de tipos pequeño; comprobar una prueba es comprobar que un término tiene un tipo, y todo lo demás (elaborador, tácticas) puede fallar sin comprometer la corrección.

## Conceptos introducidos

- Universo, nivel; la torre `Type : Type 1 : Type 2`…; tipos usados como datos (sección 15.1)
- Por qué no `Type : Type`: paradoja de Girard (enunciada, no demostrada) y analogía de Russell; lectura de `of sort` en los errores (sección 15.2)
- `Sort u`; `Prop = Sort 0`, `Type u = Sort (u + 1)`; `universe u`, polimorfismo de universos, `.{u}`, `idSort.{0}`; `max`; universo de `α → β`, `α × β`, `α ⊕ β`, `List α`, `Option α`; el error `Invalid universe level` (sección 15.3)
- `=` y `rfl`, en versión mínima; igual por definición (sección 15.4)
- Irrelevancia de pruebas definicional; la estructura `Checked` (sección 15.4)
- Impredicatividad de `Prop`; predicatividad de `Type u`; `imax`; `idType`, `idProp`; cómo muestra Lean una flecha hacia una proposición (sección 15.5)
- Borrado de pruebas; restricción de eliminación (primera versión), eliminación grande; eliminación de singleton, solo nombrada (sección 15.6)
- `Bool` frente a `Prop`, primer contacto; `b = true` como proposición de un booleano; `Decidable`, solo nombrado (sección 15.7)
- Cálculo de Construcciones Inductivas; tipos cociente, solo nombrados (sección 15.8)
- Kernel y elaborador; `set_option pp.explicit true in`; qué garantiza y qué no la comprobación del kernel (sección 15.8)
