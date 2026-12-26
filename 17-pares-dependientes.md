# Capítulo 17. Pares dependientes, subtipos y `∃`

## Objetivos de aprendizaje

Al terminar este capítulo sabrás:

- construir y usar pares dependientes, `(x : α) × β x`, enunciar sus reglas de formación, introducción y eliminación, y reconocerlos en una estructura cuyos campos mencionan a los anteriores;
- definir tipos de datos que llevan una prueba consigo con `{ x : α // p x }`, usar `.val` y `.property`, y leer `Fin n` como ejemplo de la biblioteca;
- enunciar proposiciones con `∃`, demostrarlas con `⟨w, h⟩` y usarlas con `match`, con `let ⟨w, h⟩ := …` y con `Exists.elim`;
- decidir, ante «un valor y algo sobre él», cuál de las tres variantes necesitas, y decir en qué universo vive cada una;
- explicar por qué de una prueba de `∃ x, p x` no se puede extraer el testigo para calcular, leer el mensaje de error correspondiente, y enunciar la excepción que permite a `False`, a `And` y a la igualdad producir datos;
- distinguir `Nonempty α` de `Inhabited α`, y combinar `∀`, `∃` y `¬` en pruebas escritas como términos.

## Prerrequisitos

Del registro de conceptos, este capítulo usa:

- del [capítulo 2](02-deduccion-natural.md): la forma de la regla ($\lor\text{E}$);
- del [capítulo 4](04-la-correspondencia.md): la fila 12 de la tabla, la lectura BHK de $\exists$ y su ejemplo informal (4.2);
- del [capítulo 5](05-intuicionista-y-clasica.md): la demostración que afirma que algo existe sin decir qué;
- de los capítulos [8](08-datos.md) y [10](10-polimorfismo.md): `structure`, `inductive`, `⟨…⟩`, `match`; `Prod`, `.1`/`.2` y `let (a, b) := …`;
- del [capítulo 11](11-clases-de-tipos.md): `Inhabited`, `OfNat` y la flecha `↑` de las coerciones (11.4);
- del [capítulo 14](14-conectivas-en-lean.md): las conectivas y sus términos, el `absurd` del núcleo, `fun ⟨a, b⟩ => …`;
- del [capítulo 15](15-universos.md): universos, irrelevancia de pruebas, impredicatividad, `Checked` (15.4), el borrado de pruebas y la primera versión de la restricción de eliminación, con `fromFalse` y `fromAnd` (15.6);
- del [capítulo 16](16-funciones-dependientes.md): familias de tipos, `Vec α n`, el tipo función dependiente y sus reglas, predicados, `∀`, y `rfl` con sus límites.

No usa nada de los capítulos 12 y 13. El código está en `codigo/Cap17.lean`, comprobado con la toolchain `leanprover/lean4:v4.36.0`; el archivo no importa nada. Las igualdades que aparecen son solo las que `rfl` demuestra, y los testigos de los ejemplos están elegidos con ese límite.

## Motivación: tres deudas

El libro tiene tres cuentas pendientes que parecen no tener que ver entre sí.

**Un resultado cuya longitud no se sabe de antemano.** El capítulo 16 puso las longitudes en los tipos: `Vec.map` recibe un `Vec α n` y devuelve un `Vec β n`. Intenta ahora escribir la firma de `filter` para vectores:

```lean
#eval [3, 8, 1, 9].filter (· > 2)    -- [3, 8, 9]
```

¿Cuántos elementos tiene el resultado? Depende de los datos: aquí tres, y en general cualquier número entre cero y cuatro. La firma `Vec α n → Vec α ?` no tiene con qué rellenar el hueco. La función debería devolver *dos* cosas: una longitud `m`, calculada al ejecutar, y un vector de esa longitud. El tipo de la segunda depende del valor de la primera.

**Un dato con una prueba que hable de él.** La sección 15.4 definió `Checked P`, un número acompañado de una prueba de la proposición `P`, y dejó una promesa: «el capítulo 17 hará que la proposición hable del propio número». Queremos el tipo de «los números positivos» o de «los índices válidos de este array»: un número y la prueba de que *ese* número cumple algo. Otra vez, el tipo de la segunda componente depende del valor de la primera.

**La fila 12.** La sección 4.2 dijo que una prueba de $\exists n \in \mathbb{N}.\ n \cdot n = 49$ es un par, el testigo 7 y una prueba de $7 \cdot 7 = 49$, y que con el testigo 6 haría falta una prueba de $6 \cdot 6 = 49$, que no existe. Una vez más, el tipo de la segunda componente depende del valor de la primera. Aquella fila de la tabla se quedó sin código.

Las tres son la misma construcción, el *par dependiente*, y la pregunta del capítulo es qué las distingue:

> Si un par dependiente sirve para devolver un vector con su longitud, para guardar un número con su certificado y para demostrar que algo existe, ¿son las tres cosas el mismo tipo? Y si no lo son, ¿qué se puede hacer con una que no se pueda hacer con otra?

La respuesta corta: son tres tipos, y difieren en el universo. Los dos primeros viven en `Type`, y de ellos se sacan las dos componentes. El tercero, `∃`, vive en `Prop`, y de él no se puede sacar el testigo para calcular. La sección 15.6 anunció esa restricción; aquí veremos su mensaje de error, su razón y sus excepciones.

## 17.1 Un par cuyo segundo tipo depende del primero: `Sigma`

### El tipo

Este capítulo vuelve a usar los vectores del capítulo 16. Su archivo no se importa, así que repetimos la declaración, dentro de un espacio de nombres, `Dep`, que cerraremos al final de la sección 17.2:

```lean
namespace Dep

inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (head : α) (tail : Vec α n) : Vec α (n + 1)

def Vec.toList {α : Type} {n : Nat} : Vec α n → List α
  | .nil => []
  | .cons x v => x :: v.toList
```

Ahora, el tipo que pedía la primera deuda: «una longitud, junto con un vector de caracteres de esa longitud».

```lean
def packed : (n : Nat) × Vec Char n :=
  ⟨2, .cons 'a' (.cons 'b' .nil)⟩

#check packed.1    -- packed.fst : Nat
#check packed.2    -- packed.snd : Vec Char packed.fst

#eval packed.1           -- 2
#eval packed.2.toList    -- ['a', 'b']
```

El tipo `(n : Nat) × Vec Char n` se lee: «un natural, llámalo `n`, y con él un `Vec Char n`». Es la escritura del producto `Nat × String` de la sección 10.2, con la novedad que ya conoces de las funciones: la primera componente lleva nombre, y el tipo de la segunda lo usa. Es notación para una estructura de la biblioteca, `Sigma`, que leeremos tras el ejemplo: `⟨2, …⟩` aplica su constructor, `Sigma.mk`, y `.1` y `.2` son sus campos `fst` y `snd`, los nombres con que contesta Lean. El valor se construye con `⟨…, …⟩` y se desmonta con `.1` y `.2`, como un par corriente.

Fíjate en la respuesta del segundo `#check`. El tipo de `packed.2` no es `Vec Char 2`, sino `Vec Char packed.fst`: el tipo de la segunda proyección *menciona* a la primera. Lean sabe, calculando, que `packed.fst` es `2`, y por eso acepta `packed.2.toList`.

Las dos componentes tienen que cuadrar, y lo comprueba el verificador de tipos:

```lean
example : (n : Nat) × Vec Char n :=
  ⟨3, .cons 'a' (.cons 'b' .nil)⟩
```

```text
Pruebas.lean:8:27: error: Application type mismatch: The argument
  Vec.nil
has type
  Vec ?m.10 0
but is expected to have type
  Vec Char 1
in the application
  Vec.cons 'b' Vec.nil
```

(Los números de línea de los mensajes son los de un archivo `Pruebas.lean` que contiene antes las definiciones necesarias; aquí, las seis primeras líneas del bloque que declara `Vec`.) Tras el `3`, Lean espera un `Vec Char 3`, y el vector que encuentra se acaba un elemento antes. Un par que anuncia tres elementos y trae dos no es un valor de este tipo.

> **Definición (Par dependiente, tipo Σ).** Si `α` es un tipo y `β : α → Type` es una familia de tipos indexada por `α`, el *tipo de los pares dependientes* (dependent pair type) `(x : α) × β x` es el de los pares `⟨a, b⟩` formados por un `a : α` y un `b : β a`. En los libros de teoría de tipos se escribe $\Sigma x : \alpha.\ \beta\ x$, y se llama también *tipo Σ* (sigma type) o *suma dependiente*.

En la biblioteca es una estructura con dos campos:

```lean
#print Sigma
-- structure Sigma.{u, v} {α : Type u} (β : α → Type v) : Type (max u v)
-- number of parameters: 2
-- fields:
--   Sigma.fst : α
--   Sigma.snd : β self.fst
-- constructor:
--   Sigma.mk.{u, v} {α : Type u} {β : α → Type v} (fst : α) (snd : β fst) : Sigma β
```

Los campos de `Prod` (sección 10.2) eran `fst : α` y `snd : β`. Aquí `β` es una familia, y el tipo del segundo campo es `β self.fst`: «`β` aplicada al primer campo de este mismo valor». El constructor `Sigma.mk` recibe `fst` y después un `snd` de tipo `β fst`.

`Sigma` recibe la familia entera como argumento. Las otras escrituras son notación para eso mismo:

```lean
example : ((n : Nat) × Vec Char n) = Sigma (Vec Char) := rfl
example : ((n : Nat) × Vec Char n) = (Σ n : Nat, Vec Char n) := rfl

example : (n : Nat) × Vec Char n := Sigma.mk 2 (.cons 'a' (.cons 'b' .nil))
```

La forma `Σ n : Nat, Vec Char n` imita a la de los libros (el símbolo se teclea `\Sigma`). Usaremos la otra, que se parece a `(n : Nat) → Vec Char n` a propósito.

### Las reglas

El tipo función dependiente tenía tres reglas (sección 16.2). El par dependiente tiene cuatro, porque se elimina de dos maneras. Con la notación de entonces:

$$\frac{\Gamma \vdash A : \mathsf{Type}\ u \qquad \Gamma,\ x : A \vdash B : \mathsf{Type}\ v}{\Gamma \vdash (x : A) \times B : \mathsf{Type}\ (\mathsf{max}\ u\ v)}\ (\Sigma\text{-Form})$$

$$\frac{\Gamma \vdash a : A \qquad \Gamma \vdash b : B[x := a]}{\Gamma \vdash \langle a, b \rangle : (x : A) \times B}\ (\Sigma\text{-Intro})$$

$$\frac{\Gamma \vdash e : (x : A) \times B}{\Gamma \vdash e.1 : A}\ (\Sigma\text{-Elim}_1) \qquad\qquad \frac{\Gamma \vdash e : (x : A) \times B}{\Gamma \vdash e.2 : B[x := e.1]}\ (\Sigma\text{-Elim}_2)$$

Como en el capítulo 16, $B$ es una expresión en la que puede aparecer $x$; es lo que en Lean escribimos `β x`.

**Formación.** Es la de ($\Pi$-Form) con `Type` donde allí ponía `Sort`, y con otro universo en la conclusión: el máximo de los dos niveles, sin `imax`. Un par contiene sus dos componentes, y una estructura no puede vivir más abajo que sus campos (sección 15.3).

**Introducción.** Para formar el par hay que dar un $a$ y después un $b$ cuyo tipo es $B$ *con $a$ en el lugar de $x$*. En el ejemplo, tras el `2` hay que dar un `Vec Char 2`. Es la sustitución que en ($\Pi$-Elim) ocurría al aplicar la función, y que aquí ocurre al construir el par.

**Eliminación.** La primera proyección es la de siempre. La segunda tiene un tipo que menciona a la primera: $B[x := e.1]$. Es lo que mostraba `#check packed.2`.

Las reglas de cálculo son las de los pares del capítulo 3: $\langle a, b \rangle.1 \leadsto a$ y $\langle a, b \rangle.2 \leadsto b$.

Pon las dos construcciones dependientes una junto a otra:

| | Tipo función dependiente | Par dependiente |
|---|---|---|
| Tipo | `(x : α) → β x` | `(x : α) × β x` |
| Un habitante | para *cada* `a`, entrega un `β a` | *un* `a` concreto, y un `β a` |
| Construir | `fun x => …` | `⟨a, b⟩` |
| Usar | aplicar: `f a : β a` | proyectar: `e.1 : α`, `e.2 : β e.1` |
| Sin dependencia | `α → β` | `α × β` |
| Lectura lógica | $\forall$ | $\exists$ (con los matices de este capítulo) |

### Una función que devuelve la longitud con el vector

Ya se puede escribir `filter`:

```lean
def Vec.filter {α : Type} {n : Nat} (f : α → Bool) : Vec α n → (m : Nat) × Vec α m
  | .nil => ⟨0, .nil⟩
  | .cons x v =>
    let ⟨m, w⟩ := v.filter f
    if f x then ⟨m + 1, .cons x w⟩ else ⟨m, w⟩

def sample : Vec Nat 4 := .cons 3 (.cons 8 (.cons 1 (.cons 9 .nil)))

#eval (sample.filter (· > 2)).1           -- 3
#eval (sample.filter (· > 2)).2.toList    -- [3, 8, 9]
```

La firma dice: «dame un vector de longitud `n`; te devuelvo una longitud `m` y un vector de longitud `m`». En la segunda alternativa, `let ⟨m, w⟩ := v.filter f` desmonta el resultado de la llamada recursiva. Es el `let (a, b) := …` de la sección 10.2, con paréntesis angulares porque el par no es un `Prod`. A partir de esa línea, `m` es un número y `w` es un `Vec α m`: el tipo de `w` menciona a la variable que el mismo patrón acaba de introducir. Las dos ramas del `if` devuelven pares con longitudes distintas, `m + 1` y `m`, y las dos son del tipo anunciado, porque cada una cuadra por separado.

Compara con `Vec.replicate : (n : Nat) → α → Vec α n` (sección 16.2). Allí la longitud la elegía quien llamaba, y por eso era un argumento. Aquí la elige la función mirando los datos, y por eso es la primera componente de un par. La firma promete poco, eso sí: no dice que `m` sea a lo sumo `n`. Para decirlo hará falta acompañar el dato de una prueba, que es el tema de la sección 17.2.

### `Prod` es el caso sin dependencia

Cuando la familia no usa su argumento, el par dependiente no añade nada al par corriente:

```lean
#check Nat × String          -- Nat × String : Type
#check (_ : Nat) × String    -- (_ : Nat) × String : Type
```

Hay una diferencia con el capítulo 16. `α → β` *era* el tipo función dependiente, y `rfl` lo confirmaba. En cambio, `Nat × String` y `(_ : Nat) × String` son dos tipos distintos: la biblioteca declara `Prod` y `Sigma` como dos estructuras separadas. Contienen la misma información, y se pasa de uno a otro sin perder nada:

```lean
def toProd {α β : Type} : (_ : α) × β → α × β :=
  fun ⟨a, b⟩ => (a, b)

def ofProd {α β : Type} : α × β → (_ : α) × β :=
  fun p => ⟨p.1, p.2⟩
```

El ejercicio 17.2 comprueba que las dos conversiones se deshacen una a otra. En la teoría, por tanto, el producto es el caso particular del tipo Σ en que $B$ no menciona a $x$, como decía la sección 4.2; en la biblioteca de Lean son dos declaraciones.

### Lectura computacional: un registro dependiente

Un programador llamaría a esto un *registro dependiente* (dependent record): una estructura en la que el tipo de un campo depende del valor de otro anterior. Y eso se puede escribir directamente, con nombres para los campos:

```lean
structure SizedText where
  size : Nat
  chars : Vec Char size

#check @SizedText.chars
-- SizedText.chars : (self : SizedText) → Vec Char self.size

def ab : SizedText := { size := 2, chars := .cons 'a' (.cons 'b' .nil) }
```

`SizedText` es `(n : Nat) × Vec Char n` con otros nombres. Las estructuras admiten desde el capítulo 8 que un campo mencione a los anteriores; hasta ahora no teníamos ningún tipo que lo aprovechara. La proyección `chars` tiene un tipo función dependiente: devuelve un vector cuya longitud es el campo `size` de la estructura que recibe.

> **Intuición (lo que más se le parece en TypeScript).** En una unión discriminada, `{ tag: "left"; value: A } | { tag: "right"; value: B }`, el tipo de `value` depende del valor de `tag`: es un par dependiente cuya primera componente recorre un conjunto finito de etiquetas. Lo que TypeScript no puede escribir es el caso en que la primera componente es un número calculado al ejecutar, como la `m` de `Vec.filter`. Es una analogía: allí se trata de una regla especial del verificador para los literales, no de tipos que mencionan valores.

## 17.2 Subtipos: dato más prueba; `Fin n`

### De `Checked` a `Subtype`

La estructura de la sección 15.4, otra vez:

```lean
structure Checked (P : Prop) where
  value : Nat
  ok : P
```

`P` es un parámetro: queda fijado antes de que exista ningún `value`, y no puede hablar de él. Para que hable, el parámetro tiene que ser un predicado (sección 16.4), y el segundo campo, el predicado aplicado al primero:

```lean
structure Refined (p : Nat → Prop) where
  value : Nat
  ok : p value

example : Refined (fun n => n + n = 6) := ⟨3, rfl⟩
```

Es un registro dependiente como `SizedText`, con una diferencia: el segundo campo no es un dato, es una prueba. `Refined (fun n => n + n = 6)` es el tipo de los números cuyo doble es 6, cada uno con su certificado. Para el `3`, el certificado es una prueba de `3 + 3 = 6`, y `rfl` lo da. Para el `4` no lo hay:

```lean
example : Refined (fun n => n + n = 6) := ⟨4, rfl⟩
```

```text
Pruebas.lean:5:46: error: Application type mismatch: The argument
  rfl
has type
  ?m.13 = ?m.13
but is expected to have type
  4 + 4 = 6
in the application
  { value := 4, ok := ⋯ }
```

Lean ha calculado qué tiene que demostrar el segundo campo cuando el primero es `4`, y `rfl` no puede con `4 + 4 = 6`. (Los puntos `⋯` son la manera en que Lean muestra una prueba cuando no le interesa enseñarla.)

La biblioteca tiene esta estructura, generalizada a cualquier tipo:

```lean
#print Subtype
-- structure Subtype.{u} {α : Sort u} (p : α → Prop) : Sort (max 1 u)
-- number of parameters: 2
-- fields:
--   Subtype.val : α
--   Subtype.property : p self.val
-- constructor:
--   Subtype.mk.{u} {α : Sort u} {p : α → Prop} (val : α) (property : p val) : Subtype p
```

> **Definición (Subtipo).** Si `p` es un predicado sobre `α`, el *subtipo* (subtype) `{ x : α // p x }` es el tipo de los pares formados por un `x : α` y una prueba de `p x`. Se lee «los `x` de `α` tales que `p x`». Es notación para `Subtype (fun x => p x)`; sus proyecciones se llaman `val` y `property`.

La notación recuerda a la de los conjuntos, $\{x \in \alpha \mid p(x)\}$, con dos barras en lugar de una. El universo `Sort (max 1 u)` de la cabecera dice que el subtipo vive en el universo de `α` cuando `α` es un tipo de datos, y en `Type` cuando `α` es una proposición: nunca en `Prop`. (Por eso no se escribe con `Sigma`, que pide que la familia dé tipos de `Type`; para cualquier `Sort` hay una variante, `PSigma`, que se escribe `(x : α) ×' β x` y no usaremos.)

```lean
def half : { n : Nat // n + n = 6 } := ⟨3, rfl⟩

#eval half.val          -- 3
#eval half              -- 3
#check half.property    -- half.property : half.val + half.val = 6

example : { n : Nat // n + n = 6 } = Subtype (fun n => n + n = 6) := rfl
```

`half.val` es el número. `half.property` es la prueba, y su tipo habla de `half.val`: es la regla ($\Sigma\text{-Elim}_2$), con una proposición en el lugar de $B$. También sirven `.1` y `.2`. El segundo `#eval` muestra solo el `3`: la biblioteca enseña un subtipo mostrando su dato, porque la prueba no tiene nada que enseñar (compáralo con el `{ value := 5, ok := _ }` de `certified`, en la sección 15.6). Al compilar, además, la prueba desaparece.

### Un tipo refinado: los positivos

Para un ejemplo con más uso necesitamos un predicado que no sea una igualdad. Tomaremos `0 < n`. De la relación `<` entre naturales basta saber, como de `≤` en la sección 16.6, que `n < m` es una proposición, y leer los tipos de dos teoremas de la biblioteca:

```lean
#check Nat.zero_lt_succ    -- Nat.zero_lt_succ (n : Nat) : 0 < n.succ
#check Nat.lt_irrefl       -- Nat.lt_irrefl (n : Nat) : ¬n < n
```

El primero dice que cero es menor que el siguiente de cualquier número (`n.succ` es `n + 1`), y el segundo, que ningún número es menor que sí mismo.

```lean
def Pos : Type := { n : Nat // 0 < n }

def three : Pos := ⟨3, Nat.zero_lt_succ 2⟩

def Pos.succ (n : Nat) : Pos := ⟨n + 1, Nat.zero_lt_succ n⟩

def Pos.pred : Pos → Nat
  | ⟨0, h⟩ => absurd h (Nat.lt_irrefl 0)
  | ⟨k + 1, _⟩ => k

#eval three.pred             -- 2
#eval (Pos.succ 9).val       -- 10
#check three.property        -- three.property : 0 < three.val

example (h1 h2 : 0 < 3) : (⟨3, h1⟩ : Pos) = ⟨3, h2⟩ := rfl
```

Vamos por partes. `Pos` es solo un nombre para el subtipo: `def` sirve también para tipos, que son expresiones, y Lean lo despliega cuando lo necesita. Por eso un `Pos` se construye con `⟨…, …⟩` y tiene `.val` y `.property`, que son de `Subtype`, y a la vez admite `three.pred`, que busca `Pos.pred` por el nombre del tipo.

`three` necesita una prueba de `0 < 3`. `Nat.zero_lt_succ 2` prueba `0 < Nat.succ 2`, y `Nat.succ 2` es `3` calculando: la regla de conversión de la sección 16.5 hace el resto.

`Pos.succ` es una función cuyo *resultado* es un subtipo. Su firma promete más que `Nat → Nat`: quien la llama recibe, con el número, la prueba de que es positivo. Es una postcondición escrita en el tipo, y el capítulo 24 la llamará verificación intrínseca.

`Pos.pred` es una función cuyo *argumento* es un subtipo: una precondición escrita en el tipo. Tiene dos alternativas, y la primera es la interesante. Si el número es `0`, la prueba `h` que lo acompaña es una prueba de `0 < 0`. No puede haberla, y lo sabemos demostrar: `Nat.lt_irrefl 0` es una prueba de `¬0 < 0`. Con las dos, el `absurd` del núcleo (sección 14.6) entrega un habitante de cualquier tipo; aquí, el `Nat` que la alternativa tenía que devolver. Ese caso no se ejecutará nunca, y la prueba `h` es lo que nos permite decirlo dentro del programa, sin devolver un valor de relleno ni un `Option`.

El último `example` es el de la sección 15.4: por la irrelevancia de pruebas, un `Pos` queda determinado por su número. Eso justifica el nombre de subtipo: `Pos` se comporta como una parte de `Nat`, «los naturales que son positivos», y no como «los naturales con un adjunto».

> **Intuición (tipos refinados).** Un programador llamaría a esto un *tipo refinado* (refinement type). En Python o TypeScript se imita con una clase cuyo constructor comprueba la condición y lanza una excepción si falla: la comprobación se hace al ejecutar, y el tipo solo *recuerda* que se hizo. En Lean la evidencia es un término que el verificador comprueba al compilar y que después se borra (sección 15.6): al ejecutar, de un `Pos` queda el número y nada más.

### `Fin n`: los números menores que `n`

El subtipo más usado de la biblioteca tiene declaración propia:

```lean
#print Fin
-- structure Fin (n : Nat) : Type
-- number of parameters: 1
-- fields:
--   Fin.val : Nat
--   Fin.isLt : ↑self < n
-- constructor:
--   Fin.mk {n : Nat} (val : Nat) (isLt : val < n) : Fin n
```

`Fin n` es el tipo de los naturales menores que `n`: un número, `val`, y una prueba, `isLt`, de que `val < n`. No está definido como un `Subtype`, pero tiene la forma de `{ k : Nat // k < n }`. La flecha de `↑self < n` es la coerción de la sección 11.4: donde hace falta un `Nat` y hay un `Fin n`, Lean pone su `val`. `Fin 5` tiene exactamente cinco habitantes, del 0 al 4, y `Fin 0`, ninguno.

Para construir un valor hay que dar la prueba. Con los teoremas que conocemos salen algunas:

```lean
#check Nat.lt_add_one    -- Nat.lt_add_one (n : Nat) : n < n + 1

def firstOfFive : Fin 5 := ⟨0, Nat.zero_lt_succ 4⟩
def lastOfFive : Fin 5 := ⟨4, Nat.lt_add_one 4⟩
def third : Fin 5 := 3

#eval lastOfFive        -- 4
#eval third.val         -- 3
#check third.isLt       -- third.isLt : ↑third < 5
```

Para `2 < 5` no tenemos todavía un teorema a mano. Es una proposición de las que Lean sabe decidir calculando (sección 15.7), y el capítulo 21 enseñará a pedirle esa prueba; hasta entonces usaremos la forma de `third`. Un literal numérico sirve como `Fin 5` porque la biblioteca tiene la instancia de `OfNat` correspondiente (sección 11.4), y es ella quien aporta la prueba.

> **Advertencia (los literales de `Fin n` dan la vuelta).** La instancia no rechaza los literales demasiado grandes: los reduce.
>
> ```lean
> #eval (7 : Fin 5)    -- 2
> ```
>
> `(7 : Fin 5)` es el resto de dividir 7 entre 5. La aritmética de `Fin n` es modular, como la de los enteros sin signo de C. Si quieres que un índice fuera de rango sea un error de tipos, constrúyelo con `⟨k, h⟩`.

### Un acceso que no puede fallar

`Fin n` es justo el tipo de los índices válidos de un `Vec α n`:

```lean
#check @Nat.lt_of_succ_lt_succ
-- @Nat.lt_of_succ_lt_succ : ∀ {n m : Nat}, n.succ < m.succ → n < m

def Vec.get {α : Type} {n : Nat} : Vec α n → Fin n → α
  | .cons x _, ⟨0, _⟩ => x
  | .cons _ v, ⟨k + 1, h⟩ => v.get ⟨k, Nat.lt_of_succ_lt_succ h⟩

def abc : Vec Char 3 := .cons 'a' (.cons 'b' (.cons 'c' .nil))

#eval abc.get 1                         -- 'b'
#eval abc.get ⟨2, Nat.lt_add_one 2⟩     -- 'c'

end Dep
```

La firma dice: «dame un vector de longitud `n` y un índice menor que `n`; te devuelvo un elemento». No devuelve un `Option`, como `a[i]?`, ni entra en pánico y sigue con un valor de relleno, como `a[i]!` (sección 10.5).

En la segunda alternativa, el vector es `cons _ v`, con `v` de alguna longitud `m`, y el índice es `k + 1` con una prueba `h` de `k + 1 < m + 1`. Para la llamada recursiva hace falta un `Fin m`, o sea, el número `k` y una prueba de `k < m`. El teorema `Nat.lt_of_succ_lt_succ`, aplicado a `h`, la da. La prueba viaja por la recursión, transformándose, igual que viajan los datos.

Falta el caso del vector vacío, y Lean no lo reclama. Un índice para `nil` sería un `Fin 0`, que traería una prueba de `k < 0`. Lean descarta él solo esa combinación, como descartaba `nil` en `Vec.head` (sección 16.1). Aquí lo imposible no es el índice, como allí, sino la prueba: Lean sabe refutar por su cuenta un `k < 0`, y por lo mismo habría aceptado `Pos.pred` sin su primera alternativa. La escribimos para ver el mecanismo, que hace falta cuando Lean no encuentra la refutación él solo. La última línea cierra el espacio de nombres `Dep`: los vectores no vuelven a hacer falta.

## 17.3 `∃`: `Exists.intro`, `⟨w, h⟩` y eliminación con `match`

### La fila 12, por fin con código

El ejemplo que la sección 4.2 dio sin código:

```lean
theorem square_49 : ∃ n : Nat, n * n = 49 :=
  ⟨7, rfl⟩
```

`∃ n : Nat, n * n = 49` se lee «existe un `n` de tipo `Nat` tal que `n * n = 49`»; el símbolo se teclea `\exists`. Es notación para un tipo de la biblioteca, `Exists`, cuya definición leeremos enseguida; `⟨7, rfl⟩` aplica su constructor, `Exists.intro`, al testigo y a la prueba. La prueba es un par: el testigo, `7`, y una prueba de `7 * 7 = 49`, que `rfl` da calculando. Con el testigo equivocado, lo que la sección 4.2 contaba en prosa lo dice ahora el verificador:

```lean
example : ∃ n : Nat, n * n = 49 :=
  ⟨6, rfl⟩
```

```text
Pruebas.lean:2:6: error: Application type mismatch: The argument
  rfl
has type
  ?m.14 = ?m.14
but is expected to have type
  6 * 6 = 49
in the application
  Exists.intro 6 rfl
```

Dado el `6`, la segunda componente tiene que ser una prueba de `6 * 6 = 49`. El tipo de la segunda componente depende del valor de la primera.

Hasta aquí, todo es como en `Subtype`. La definición revela las diferencias:

```lean
#print Exists
-- inductive Exists.{u} : {α : Sort u} → (α → Prop) → Prop
-- number of parameters: 2
-- constructors:
-- Exists.intro : ∀ {α : Sort u} {p : α → Prop} (w : α), p w → Exists p
```

Tres cosas que leer. La primera, el final de la cabecera: `Exists p` es un habitante de `Prop`, una proposición, y no un tipo de datos. La segunda, el constructor: `Exists.intro` recibe un testigo `w : α` y una prueba de `p w`, los mismos dos argumentos que `Subtype.mk`. La tercera, la primera palabra: es un `inductive`, no una `structure`. No tiene proyecciones para el testigo, y enseguida veremos que no es un descuido.

> **Nuevo concepto (`∃`).** Si `p` es un predicado sobre `α`, `∃ x : α, p x` es la proposición «existe un `x` de tipo `α` que cumple `p x`». Es notación para `Exists (fun x => p x)`, un tipo inductivo de `Prop` con un solo constructor, `Exists.intro w h`, que recibe un *testigo* (witness) `w : α` y una prueba `h : p w`. Con el constructor anónimo se escribe `⟨w, h⟩`.

A diferencia de `∀`, que era notación para un tipo primitivo de la teoría, `∃` está definido en la biblioteca, como `∧` y `∨`.

```lean
example : ∃ n : Nat, n * n = 49 := Exists.intro 7 rfl

example : (∃ n : Nat, n * n = 49) = Exists (fun n : Nat => n * n = 49) := rfl
```

Demostrar un `∃` es exhibir. Unos cuantos más, con testigos de todas clases:

```lean
example : ∃ n : Nat, n + 2 = 5 := ⟨3, rfl⟩

example : ∃ xs : List Nat, xs.length = 3 := ⟨[1, 2, 3], rfl⟩

example : ∃ b : Bool, (b && true) = false := ⟨false, rfl⟩

example : ∃ f : Nat → Nat, f 3 = 9 := ⟨fun n => n * n, rfl⟩
```

El testigo puede ser una lista, un booleano o una función. En el último, «existe una función que lleva el 3 al 9», hemos dado la que eleva al cuadrado; habría servido cualquier otra que cumpla lo pedido.

Varios cuantificadores seguidos se escriben juntos, y el constructor anónimo se aplana, como hacía con las conjunciones en la sección 14.3:

```lean
#check ∃ x y : Nat, x + y = 5    -- ∃ x y, x + y = 5 : Prop

example : ∃ x y : Nat, x + y = 5 := ⟨2, 3, rfl⟩
```

`∃ x y : Nat, x + y = 5` abrevia `∃ x : Nat, ∃ y : Nat, x + y = 5`, y `⟨2, 3, rfl⟩` abrevia `⟨2, ⟨3, rfl⟩⟩`: un testigo para `x`, y una prueba de `∃ y, 2 + y = 5`, que es otro par. El alcance de un `∃` es el del `∀`: todo lo que tiene a su derecha.

### Las reglas

En deducción natural, el cuantificador existencial tiene una regla de introducción y una de eliminación:

$$\frac{\Gamma \vdash P(t)}{\Gamma \vdash \exists x.\ P(x)}\ (\exists\text{I}) \qquad\qquad \frac{\Gamma \vdash \exists x.\ P(x) \qquad \Gamma,\ P(y) \vdash C \qquad y \text{ no aparece en } \Gamma \text{ ni en } C}{\Gamma \vdash C}\ (\exists\text{E})$$

($\exists\text{I}$) es la que acabamos de usar: si $P$ vale para un $t$ concreto, existe un $x$ que cumple $P$. En Lean es `⟨t, h⟩`.

($\exists\text{E}$) es la manera de *usar* un «existe», y es como se razona en cualquier demostración: «sabemos que existe un $x$ con $P(x)$; llamémoslo $y$…». Si de suponer $P(y)$ sale una conclusión $C$ que no habla de $y$, entonces $C$ vale. La condición impide suponer de $y$ nada más, y también que el nombre se escape en la conclusión.

Compárala con ($\lor\text{E}$) de la sección 2.4. Tienen la misma forma: una premisa principal, y una derivación de $C$ por cada manera en que esa premisa pudo construirse. `Or` tiene dos constructores, y la regla, dos ramas. `Exists` tiene uno, y la regla, una rama, en la que están disponibles los dos argumentos del constructor: el testigo y su prueba.

### Usar un `∃`: `match`

En Lean, eso es un `match` con una alternativa:

```lean
theorem ex_weaken {α : Type} {p q : α → Prop} (h : ∃ x, p x ∧ q x) : ∃ x, p x :=
  match h with
  | ⟨w, hw⟩ => ⟨w, hw.1⟩
```

«Si existe un `x` que cumple `p` y `q`, existe un `x` que cumple `p`». El `match` desmonta la prueba `h`: dentro de la alternativa, `w` es un elemento de `α` y `hw` es una prueba de `p w ∧ q w`. De `w` no se sabe nada más. Con esas dos piezas se construye el resultado: el mismo testigo, y la primera mitad de la prueba.

La condición de ($\exists\text{E}$) no hay que vigilarla, como no había que vigilar la de ($\forall\text{I}$): `w` es una variable de la alternativa y fuera de ella no existe, y el tipo que el `match` debe producir, `∃ x, p x`, estaba fijado antes de que `w` tuviera nombre.

Hay tres escrituras más del mismo término, y las cuatro se usan:

```lean
example {α : Type} {p q : α → Prop} (h : ∃ x, p x ∧ q x) : ∃ x, p x :=
  let ⟨w, hw⟩ := h
  ⟨w, hw.1⟩

example {α : Type} {p q : α → Prop} : (∃ x, p x ∧ q x) → ∃ x, p x :=
  fun ⟨w, hw⟩ => ⟨w, hw.1⟩
```

La primera es el `let` con patrón que usamos en `Vec.filter`, y se lee bien: «sean `w` y `hw` el testigo y la prueba de `h`». La segunda pone el patrón en el parámetro del `fun` (sección 14.10). La tercera es una función de la biblioteca:

```lean
#check @Exists.elim
-- @Exists.elim : ∀ {α : Sort u_1} {p : α → Prop} {b : Prop}, (∃ x, p x) → (∀ (a : α), p a → b) → b

example {α : Type} {p q : α → Prop} (h : ∃ x, p x ∧ q x) : ∃ x, p x :=
  Exists.elim h (fun w hw => ⟨w, hw.1⟩)
```

`Exists.elim` es la regla ($\exists\text{E}$) escrita como tipo, igual que `Or.elim` lo era de ($\lor\text{E}$). Recibe la prueba del existencial y una función que, para *cualquier* `a` con su prueba de `p a`, da una prueba de `b`. Retén un detalle del tipo, `{b : Prop}`: la conclusión tiene que ser una proposición.

> **Advertencia (`∃` no tiene proyecciones).** De un `Sigma` y de un `Subtype` se sacan las componentes con `.1` y `.2`. De un `∃` cuyo testigo es un dato, no:
>
> ```lean
> example {α : Type} {p : α → Prop} (h : ∃ x, p x) : α := h.1
> ```
>
> ```text
> Pruebas.lean:1:56: error(lean.projNonPropFromProp): Invalid projection: Cannot project a value of non-propositional type
>   α
> from the expression
>   h
> which has propositional type
>   ∃ x, p x
> ```
>
> «No se puede proyectar un valor de un tipo que no es una proposición, `α`, a partir de una expresión cuyo tipo sí lo es». Por eso `Exists` es un `inductive`: si intentas declararlo como una estructura de `Prop`, Lean se niega a generar la proyección del testigo.
>
> ```lean
> structure MyExists (p : Nat → Prop) : Prop where
>   w : Nat
>   h : p w
> ```
>
> ```text
> Pruebas.lean:2:2: error: failed to generate projection `MyExists.w` for the 'Prop'-valued type `MyExists`, field must be a proof, but it has type
>   Nat
> ```
>
> Un `∃` se usa siempre con un `match` o con una de sus variantes, y la sección 17.5 explica qué puede concluir ese `match`.

## 17.4 Tres variantes, tres universos

### La tabla

Tenemos tres tipos con la misma forma, «un valor y algo que depende de él». Preguntemos a Lean dónde vive cada uno:

```lean
section
universe u v
variable (α : Type u) (β : α → Type v) (p : α → Prop)

#check (x : α) × β x      -- (x : α) × β x : Type (max u v)
#check { x : α // p x }   -- { x // p x } : Type u
#check ∃ x : α, p x       -- ∃ x, p x : Prop
end
```

(Al mostrar un subtipo o un existencial, Lean omite el tipo de la variable.) El par dependiente sigue la regla del máximo. El subtipo vive donde vive su dato, porque la prueba no ocupa. El existencial vive en `Prop`, sea cual sea el universo de `α`.

| | `(x : α) × β x` | `{ x : α // p x }` | `∃ x : α, p x` |
|---|---|---|---|
| Nombre en la biblioteca | `Sigma` | `Subtype` | `Exists` |
| Primera componente | un dato | un dato | un testigo |
| Segunda componente | un dato, de tipo `β x` | una prueba de `p x` | una prueba de `p x` |
| Universo | `Type (max u v)` | `Type u` | `Prop` |
| Declarado como | `structure` | `structure` | `inductive` |
| Se construye con | `⟨a, b⟩` | `⟨a, h⟩` | `⟨w, h⟩` |
| Se usa con | `.1`, `.2`, `match` | `.val`, `.property`, `match` | `match`, solo para concluir proposiciones |
| Dos valores son iguales si… | coinciden las dos componentes | coinciden los datos | siempre (irrelevancia) |
| Tras compilar queda | las dos componentes | el dato | nada |
| Versión sin dependencia | `α × β` | un dato y una prueba suelta, como `Checked P` | `A ∧ B` |
| Un programador lo llamaría | registro dependiente | tipo refinado | — |
| Sirve para | devolver datos cuyo tipo depende de otro dato | datos con invariante; pre y postcondiciones | enunciar y demostrar |

La fila «versión sin dependencia» cierra un paralelismo de la sección 4.2: el par dependiente generaliza al producto, y el existencial, a la conjunción. Si `A` y `B` son proposiciones, «existe una prueba de `A` tal que `B`» equivale a `A ∧ B` (ejercicio 17.5).

Entre las tres variantes hay un orden: cada una olvida algo de la anterior. De un subtipo se obtiene un existencial sin más que reempaquetar:

```lean
theorem exists_of_sub {α : Type} {p : α → Prop} (s : { x : α // p x }) : ∃ x, p x :=
  ⟨s.val, s.property⟩
```

El camino contrario, de `∃ x, p x` a `{ x : α // p x }`, es el que no existe. Es el asunto de la sección 17.5.

### Por qué `∃` vive en `Prop`

Si `Subtype` ya empareja un valor con una prueba, ¿para qué hace falta otro tipo? Hay tres razones, y las tres vienen del capítulo 15.

**Un enunciado tiene que poder combinarse con otros.** Las conectivas reciben proposiciones. «No existe un `n` cuyo cuadrado sea 50» necesita negar un existencial, y un subtipo no se puede negar:

```lean
#check ¬{ n : Nat // n * n = 49 }
```

```text
Pruebas.lean:1:8: error: Application type mismatch: The argument
  { n // n * n = 49 }
has type
  Type
of sort `Type 1` but is expected to have type
  Prop
of sort `Type` in the application
  ¬{ n // n * n = 49 }
```

`¬` espera una proposición y ha recibido un tipo de datos. Con `∃` no hay problema:

```lean
#check ¬∃ n : Nat, n * n = 50    -- ¬∃ n, n * n = 50 : Prop
```

**La impredicatividad.** Un existencial sigue en `Prop` por grande que sea el tipo que recorre; un par o un subtipo suben de universo con él (sección 15.5):

```lean
#check (α : Type) × List α                          -- (α : Type) × List α : Type 1
#check { xs : List Type // xs.length = 2 }          -- { xs // xs.length = 2 } : Type 1
#check ∃ xs : List Type, xs.length = 2              -- ∃ xs, xs.length = 2 : Prop
```

«Existe un tipo tal que…», «existe una proposición tal que…» son enunciados tan corrientes como cualquier otro, y pueden aparecer dentro de un `∧` o de un `∀`.

**La irrelevancia y el borrado.** De una proposición importa si tiene prueba, no cuál (sección 15.4). Para un existencial eso significa que importa *que haya* testigo, no cuál sea. Es lo que se quiere de un enunciado: «49 es un cuadrado perfecto» es el mismo hecho se demuestre con el 7 o de otra manera. Y al compilar no queda nada: ni la prueba ni el testigo. Hay además un motivo que viene del capítulo 5. Aquella demostración de que existen dos irracionales $a$ y $b$ con $a^b$ racional establecía que algo existe sin ser capaz de señalarlo. Cuando el capítulo 25 añada a Lean la lógica clásica, habrá pruebas de `∃` así. Un tipo de `Type` solo podría alojarlas a costa de tener habitantes con los que no se puede calcular (el capítulo 25 lo hará, y les pondrá una etiqueta).

La intuición de la sección 15.5 terminaba con una letra pequeña: todo esto exige que de una prueba no se pueda extraer información. Para `∃`, esa información es el testigo.

## 17.5 La restricción de eliminación: el mensaje de error y su porqué

### El intento

La función más natural que uno querría escribir sobre un existencial es la que devuelve el testigo:

```lean
def witness {p : Nat → Prop} (h : ∃ n : Nat, p n) : Nat :=
  match h with
  | ⟨w, _⟩ => w
```

```text
Pruebas.lean:2:2: error(nested.lean.propRecLargeElim): Tactic `cases` failed with a nested error:
Tactic `induction` failed: recursor `Exists.casesOn` can only eliminate into `Prop`
```

Es el mensaje de `side`, de la sección 15.6, con `Exists.casesOn` donde entonces ponía `Or.casesOn`, y sigue como aquel durante una docena de líneas de detalles internos. `Exists.casesOn` es el nombre interno del análisis por casos sobre `Exists`, y su conclusión debe ser una proposición. `Nat` es un tipo de datos.

Ninguna de las otras escrituras lo esquiva. Con `let ⟨w, _⟩ := h` y con `fun ⟨w, _⟩ => w` el mensaje es el mismo, porque las dos se traducen a un `match`. Con `h.1`, es el de la advertencia de la sección 17.3. Y con `Exists.elim` el obstáculo está a la vista en su tipo:

```lean
def witness {p : Nat → Prop} (h : ∃ n : Nat, p n) : Nat :=
  Exists.elim h (fun w _ => w)
```

```text
Pruebas.lean:2:2: error: Type mismatch
  Exists.elim h fun w x => ?m.7
has type
  ?m.4
of sort `Prop` but is expected to have type
  Nat
of sort `Type`
```

`Exists.elim` concluye un `b : Prop`, y se le pide un `Nat`.

### La razón

La sección 15.6 dio el argumento para `Or`. Para `∃` es el mismo, y ahora se puede completar. Tomemos una proposición con muchos testigos posibles, «existe un `n` tal que `n + 0 = n`», y dos pruebas suyas, una con el 3 y otra con el 5:

```lean
example : (⟨3, rfl⟩ : ∃ n : Nat, n + 0 = n) = ⟨5, rfl⟩ := rfl
```

Lean lo acepta. Son dos pruebas de la misma proposición, y la irrelevancia las hace iguales por definición, aunque se construyeran con testigos distintos. Supón ahora que `witness` existiera:

- `witness ⟨3, rfl⟩` sería `3`, por la única alternativa del `match`;
- `witness ⟨5, rfl⟩` sería `5`, por la misma;
- pero las dos pruebas son iguales, y una función da el mismo resultado sobre argumentos iguales. Luego `3` sería igual a `5`.

Con `3 = 5` se demuestra lo falso. Una función que extrae el testigo y la irrelevancia de pruebas no pueden convivir, y Lean, como en la sección 15.6, se queda con la irrelevancia.

Compáralo con el subtipo, donde el testigo es un dato y sí distingue:

```lean
example : (⟨3, rfl⟩ : { n : Nat // n + 0 = n }) = ⟨5, rfl⟩ := rfl
```

```text
Pruebas.lean:1:62: error: Type mismatch
  rfl
has type
  ?m.25 = ?m.25
but is expected to have type
  ⟨3, ⋯⟩ = ⟨5, ⋯⟩
```

Con los mismos dos componentes y el mismo `⟨…⟩`, en `Type` son dos valores distintos, y en `Prop`, uno solo.

> **Definición (Restricción de eliminación).** El análisis por casos sobre un habitante de un tipo inductivo de `Prop` solo puede concluir una proposición, salvo en los casos que describe la sección 17.6. En particular, de una prueba de `∃ x, p x` no se puede obtener el testigo como dato: ni con `match`, ni con `let`, ni con `Exists.elim`, ni con una proyección.

La restricción está escrita en el tipo de `Exists.casesOn`, que es en esencia el de `Exists.elim` que ya has leído, con su `{b : Prop}`. El [capítulo 22](22-induccion.md) mostrará que cada tipo inductivo trae consigo una función de eliminación así, y volverá sobre esta.

Desde el lado del compilador se ve lo mismo: en el programa compilado no hay prueba, y por tanto no hay testigo que devolver. Si la prueba vino de un razonamiento clásico, puede que nadie haya sabido nunca cuál era.

### Lo que sí se puede

El testigo no está perdido para la lógica. Mientras lo que se construye sea una proposición, el `match` lo entrega y se usa con toda libertad: `ex_weaken` lo hizo, y los teoremas de la sección 17.7 lo harán. Lo que no se puede es sacarlo *hacia `Type`*, para que un programa calcule con él. (Una función que devuelve datos puede recibir una prueba de `∃`; lo que no puede es abrirla para decidir qué dato devuelve: solo puede hacerlo allí donde esté construyendo una prueba.)

Si el testigo hace falta como dato, hay que pedirlo como dato. Es la consecuencia práctica, y se decide al escribir la firma de una función:

| Si quien llama necesita… | la función devuelve… |
|---|---|
| saber que existe un `x` con `p x` | una prueba de `∃ x, p x` (es un `theorem`) |
| el `x`, y la garantía de que cumple `p x` | un `{ x : α // p x }` (es un `def`) |
| el `x` y otro dato cuyo tipo depende de `x` | un `(x : α) × β x` (es un `def`) |

Del segundo al primero se baja siempre, con `exists_of_sub`. Subir no se puede:

```lean
def sub_of_exists {α : Type} {p : α → Prop} (h : ∃ x, p x) : { x : α // p x } :=
  match h with
  | ⟨w, hw⟩ => ⟨w, hw⟩
```

Lean lo rechaza con el mismo mensaje que a `witness`, aunque el `match` se limite a copiar las dos piezas. Pasar de «sé que existe» a «tengo uno» no es gratis: es la diferencia entre las demostraciones del capítulo 5 que entregaban el testigo y las que no.

## 17.6 Eliminación de singleton; `Nonempty` frente a `Inhabited`

### Las excepciones

La sección 15.6 dejó dos funciones que Lean acepta y que parecen violar la restricción:

```lean
def fromFalse (h : False) : Nat := nomatch h

def fromAnd (A B : Prop) (p : A ∧ B) : Nat :=
  match p with
  | ⟨_, _⟩ => 5
```

Las dos hacen un análisis por casos sobre una prueba y devuelven un `Nat`. Aquel día se dijo que eran inofensivas porque «no hay dos caminos entre los que distinguir». Con `∃` delante se ve que la frase estaba incompleta: `Exists` también tiene un solo constructor, y `witness` se rechaza. La diferencia está en lo que el constructor guarda: `And.intro`, dos pruebas; `Exists.intro`, un dato.

La regla se puede averiguar experimentando con tipos inductivos propios declarados en `Prop`, con `: Prop` en la cabecera:

```lean
inductive Wrap (A : Prop) : Prop where
  | mk (a : A) : Wrap A

def fromWrap (A : Prop) (h : Wrap A) : Nat :=
  match h with
  | .mk _ => 1

inductive Boxed : Prop where
  | mk (n : Nat) : Boxed
```

`Wrap A` tiene un constructor que guarda una prueba, y Lean acepta `fromWrap`. `Boxed` tiene un constructor que guarda un número. Con él no se puede:

```lean
def fromBoxed (h : Boxed) : Nat :=
  match h with
  | .mk n => n
```

```text
Pruebas.lean:5:2: error(nested.lean.propRecLargeElim): Tactic `cases` failed with a nested error:
Tactic `induction` failed: recursor `Boxed.casesOn` can only eliminate into `Prop`
```

> **Definición (Eliminación de singleton).** Un tipo inductivo de `Prop` puede eliminarse hacia cualquier universo, es decir, un `match` sobre una de sus pruebas puede producir datos, cuando cumple dos condiciones: tiene a lo sumo un constructor, y todos los argumentos de ese constructor son pruebas. En los demás casos solo puede eliminarse hacia `Prop`. La excepción se llama *eliminación de singleton* (singleton elimination), o de subsingleton.

(La regla que aplica Lean es algo más amplia: admite también argumentos que sean datos si ya figuran en el tipo que el constructor construye. No nos hará falta. La regla se comprueba una vez, al declarar el tipo: `∃ _ : A, B` no se elimina hacia `Type` aunque `A` sea una proposición.)

| Proposición | Constructores | ¿Guarda algún dato? | ¿Su `match` puede producir datos? |
|---|---|---|---|
| `False` | ninguno | — | sí |
| `True` | uno | no | sí |
| `A ∧ B` | uno | no: dos pruebas | sí |
| `A ↔ B` | uno | no: dos pruebas | sí |
| `a = b` | uno | no | sí |
| `A ∨ B` | dos | — | no |
| `∃ x, p x` | uno | sí: el testigo | no |
| `Nonempty α` | uno | sí: un habitante | no |

La igualdad está en la tabla por adelantado. El [capítulo 18](18-igualdad.md) mostrará que `a = b` es un tipo inductivo con un único constructor, que no guarda nada, y que por eso una prueba de `n = m` puede usarse para convertir un `Vec α n` en un `Vec α m`. `Nonempty` es de la segunda mitad de esta sección.

¿Por qué es inofensiva la excepción? El argumento contra `witness` necesitaba dos pruebas que la irrelevancia declara iguales y de las que el `match` sacara resultados distintos. Eso exige que la prueba esconda algo entre lo que elegir: cuál de dos constructores se usó, en `Or`; qué dato se guardó, en `∃` y en `Boxed`. Un tipo que cumple las dos condiciones no esconde nada: tiene una sola forma posible, y su constructor solo guarda pruebas. El `match` no aprende nada al mirar. Una vez dadas por iguales las pruebas que guarda su constructor, a estas proposiciones les queda un habitante a lo sumo solo por la forma de su declaración; de ahí el nombre, porque un *singleton* es un conjunto con un solo elemento.

¿Y para qué sirve? Ya la has usado. En `Pos.pred`, la alternativa imposible devolvía `absurd h (Nat.lt_irrefl 0)` donde hacía falta un `Nat`: un dato obtenido de una prueba de `False`. Sin la excepción, las pruebas que acompañan a los datos no servirían para descartar casos en los programas. Con `And`, una función puede recibir una precondición doble y desmontarla antes de calcular. Y la igualdad permitirá cambiar el tipo de un dato.

### `Nonempty` frente a `Inhabited`

Queda en la tabla una proposición que no hemos presentado. La sección 11.4 introdujo `Inhabited α`, la clase con un campo `default : α`, y dijo que una instancia suya «es un habitante de `α`, guardado donde Lean pueda encontrarlo». Es un dato, y se evalúa. La biblioteca tiene además su gemela en `Prop`:

```lean
#print Nonempty
-- inductive Nonempty.{u} : Sort u → Prop
-- number of parameters: 1
-- constructors:
-- Nonempty.intro : ∀ {α : Sort u} (val : α), Nonempty α

#check Inhabited Nat    -- Inhabited Nat : Type
#check Nonempty Nat     -- Nonempty Nat : Prop

#eval (default : Nat)    -- 0
```

> **Definición (`Nonempty`).** `Nonempty α` es la proposición «`α` tiene algún habitante». Se demuestra con `Nonempty.intro a`, o `⟨a⟩`, para cualquier `a : α`. Es un existencial sin predicado: `Nonempty α` equivale a `∃ _ : α, True` (ejercicio 17.5).

Los dos constructores, `Inhabited.mk` y `Nonempty.intro`, reciben lo mismo: un habitante. La diferencia es el universo, y con él todo lo que este capítulo ha contado:

```lean
example : Nonempty Nat := ⟨5⟩

example : (⟨0⟩ : Nonempty Nat) = ⟨1⟩ := rfl

theorem nonempty_of_inhabited {α : Type} [Inhabited α] : Nonempty α :=
  ⟨default⟩
```

Una prueba de `Nonempty Nat` construida con el 0 y otra construida con el 1 son la misma. `Inhabited Nat` contiene un número concreto; `Nonempty Nat` dice solo que hay números. Del dato a la proposición se pasa siempre: es `nonempty_of_inhabited`, que la biblioteca registra como instancia. En sentido contrario está la restricción de eliminación:

```lean
def pick {α : Type} (h : Nonempty α) : α :=
  match h with
  | ⟨a⟩ => a
```

```text
Pruebas.lean:2:2: error(nested.lean.propRecLargeElim): Tactic `cases` failed with a nested error:
Tactic `induction` failed: recursor `Nonempty.casesOn` can only eliminate into `Prop`
```

| | `Inhabited α` | `Nonempty α` |
|---|---|---|
| Universo | `Type` (el de `α`) | `Prop` |
| Qué es | un habitante elegido | el hecho de que hay alguno |
| Se obtiene de él | el habitante, con `default` | proposiciones, con `match` |
| Lo usan | `a[i]!`, `firstOr`, los programas | los enunciados y las pruebas |
| Su pariente en este capítulo | `{ x : α // p x }` | `∃ x : α, p x` |

`Nonempty` es lo que basta cuando solo importa que el tipo no esté vacío. Las definiciones `partial` de la sección 9.5 son un caso: Lean necesita saber que el tipo del resultado tiene algún habitante, y no le hace falta ninguno en particular.

> **Advertencia (el camino inverso existe, y es un axioma).** Si buscas en la biblioteca encontrarás una función con el tipo de `pick`:
>
> ```lean
> #check @Classical.choice
> -- @Classical.choice : {α : Sort u_1} → Nonempty α → α
> ```
>
> No contradice lo anterior. `Classical.choice` no está *definida*, porque no se puede: es un *axioma*, una constante que Lean acepta sin término que la respalde (sección 15.8). Es el axioma de elección, y con él llega a Lean la lógica clásica. No tiene regla de cálculo: nada permite deducir que `Classical.choice ⟨0⟩` sea `0`, y por eso no choca con la irrelevancia. Tampoco tiene código: lo que se define con él no se puede ejecutar. `Classical.ofNonempty` es la misma función con el argumento entre corchetes. El [capítulo 25](25-logica-clasica.md) lo estudia; hasta entonces no lo usaremos.

## 17.7 ∀ y ∃ juntos: ejemplos como términos

Con `fun` y la aplicación para `∀`, y con `⟨w, h⟩` y el patrón `⟨w, h⟩` para `∃`, se escribe la lógica de predicados entera. Todas las pruebas de esta sección van hacia `Prop`, y en todas el `match` entrega su testigo sin protestar.

```lean
section
variable {α : Type} {p q : α → Prop} {r : α → α → Prop}

theorem ex_and : (∃ x, p x ∧ q x) → (∃ x, p x) ∧ (∃ x, q x) :=
  fun ⟨w, hp, hq⟩ => ⟨⟨w, hp⟩, ⟨w, hq⟩⟩

theorem not_ex_iff : ¬(∃ x, p x) ↔ ∀ x, ¬p x :=
  Iff.intro
    (fun h x hx => h ⟨x, hx⟩)
    (fun h ⟨w, hw⟩ => h w hw)

theorem ex_not : (∃ x, ¬p x) → ¬∀ x, p x :=
  fun ⟨w, hw⟩ h => hw (h w)

theorem ex_all_swap : (∃ x, ∀ y, r x y) → ∀ y, ∃ x, r x y :=
  fun ⟨w, h⟩ y => ⟨w, h y⟩

end
```

**`ex_and`.** El patrón `⟨w, hp, hq⟩` desmonta de una vez el existencial y la conjunción: un testigo y dos pruebas. El resultado es un par de existenciales, y los dos reciben el mismo testigo. El recíproco no vale: hay números pares y hay números impares, y ninguno es las dos cosas. Si intentas el término, tendrás dos testigos y ninguna manera de hacerlos coincidir. Compara con `all_and` (sección 16.4), que era una equivalencia. `∀` se reparte sobre `∧`, y `∃`, sobre `∨` (ejercicio 17.5).

**`not_ex_iff`.** «Ninguno cumple `p`» se dice de dos maneras equivalentes. En la ida, `h` refuta el existencial: dados un `x` y una prueba `hx`, se forma el par y se le entrega a `h`. En la vuelta, `h` refuta cada caso: el existencial se desmonta y se aplica `h` a sus dos piezas. Las dos funciones son la currificación y su inversa (sección 14.7) en versión dependiente: una función que recibe un par es lo mismo que una que recibe sus dos componentes. El ejercicio 17.5 lo enuncia en general.

**`ex_not`.** Un contraejemplo refuta un enunciado universal. La prueba toma el contraejemplo `w` con su `hw : ¬p w`, toma la hipótesis `h : ∀ x, p x`, la instancia en `w` y obtiene la contradicción.

**`ex_all_swap`.** Si hay un `x` que sirve para todos los `y`, entonces para cada `y` hay un `x`: el mismo. El recíproco es falso. Para cada número hay uno mayor, y no hay un número mayor que todos. El orden de los cuantificadores importa, y los términos lo reflejan: en `∃ x, ∀ y`, el testigo se elige antes de conocer `y`; en `∀ y, ∃ x`, la prueba es una función que recibe `y` y puede elegir el testigo según él:

```lean
example : ∀ n : Nat, ∃ m : Nat, m = n + 1 :=
  fun n => ⟨n + 1, rfl⟩
```

### El recíproco que falta

De las cuatro combinaciones de un cuantificador con una negación, hemos demostrado tres. `not_ex_iff` da dos sentidos, `ex_not` da el tercero, y falta el cuarto:

$$\lnot \forall x.\ P(x) \ \to\ \exists x.\ \lnot P(x)$$

«Si no todos cumplen $P$, hay uno que no lo cumple». En lógica clásica es una ley de uso diario. Intenta escribir el término y verás el problema: tienes una función que refuta `∀ x, p x`, y debes entregar un par cuya primera componente es un `x` concreto. Nada en la hipótesis lo señala. Saber que una afirmación general falla no es tener el contraejemplo.

Es la situación del capítulo 5: una demostración que sabe que algo existe y no puede decir qué. Este enunciado **no es demostrable constructivamente**. No lo probaremos aquí; es un principio clásico de la familia de la eliminación de la doble negación, y el ejercicio 17.7 lo deriva de ella, tomándola como hipótesis al estilo de la sección 14.8. En la biblioteca está, como equivalencia, con el nombre `Classical.not_forall`, y descansa sobre los axiomas que presenta el capítulo 25.

Los tres sentidos constructivos sí están en el núcleo, sin axiomas:

```lean
#check @not_exists
-- @not_exists : ∀ {α : Sort u_1} {p : α → Prop}, (¬∃ x, p x) ↔ ∀ (x : α), ¬p x

#check @not_forall_of_exists_not
-- @not_forall_of_exists_not : ∀ {α : Sort u_1} {p : α → Prop}, (∃ x, ¬p x) → ¬∀ (x : α), p x

#check @Exists.imp
-- @Exists.imp : ∀ {α : Sort u_1} {p q : α → Prop}, (∀ (a : α), p a → q a) → (∃ a, p a) → ∃ a, q a
```

Son `not_ex_iff` y `ex_not`; el tercero es `ex_imp`, del ejercicio 17.5.

### La tabla, completa

La fila 12 de la tabla de la sección 4.2 ya tiene su código, y con ella queda completa la correspondencia que abrió el libro:

| En la lógica | En los programas | En Lean | Introducción | Eliminación |
|---|---|---|---|---|
| $\forall x \in D.\ P(x)$ | tipo función dependiente, $\Pi$ | `∀ x : α, p x`, que es `(x : α) → p x` | `fun x => …` | la aplicación, `h a` |
| $\exists x \in D.\ P(x)$ | par dependiente, $\Sigma$ | `∃ x : α, p x`, que es `Exists p` | `⟨w, h⟩` | `match h with \| ⟨w, hw⟩ => …`, hacia `Prop` |

Su ejemplo es `square_49`. La fila tiene un matiz que la sección 4.2 no podía contar: el par dependiente de los programas, `Sigma`, y el de la lógica, `Exists`, son en Lean dos tipos, con la misma regla de construcción y distinto universo. En `Type`, el par se abre con proyecciones y sus componentes sirven para calcular. En `Prop`, solo se abre para demostrar otra proposición. Es el precio de que las pruebas sean irrelevantes, y lo que permite borrarlas.

## Ejercicios

Las plantillas están en `codigo/Cap17_Ejercicios.lean`, y las soluciones, en [F-soluciones-17.md](F-soluciones-17.md) y en `codigo/Cap17_Soluciones.lean`. Las plantillas repiten las definiciones del capítulo que hacen falta (`Vec`, `Vec.toList`, `Vec.get`, `Pos`, `toProd`, `ofProd` y la relación `Twice` de la sección 16.4), dentro de `namespace Dep` las que usan vectores. Sustituye cada `sorry` por un término, con `rfl` como única prueba de una igualdad y sin los teoremas `not_exists`, `Exists.imp` y similares de la biblioteca.

**Ejercicio 17.1 (★).** Lectura de tipos. Predice la respuesta de Lean a cada línea. ¿Cuáles son proposiciones? ¿Cuál es un `Prod` disfrazado? ¿Cuáles suben a `Type 1`, y cuál no sube aunque recorre todos los tipos?

```lean
#check (n : Nat) × Vec Bool n
#check { n : Nat // n = 0 }
#check ∃ n : Nat, n = 0
#check (α : Type) × (α → α)
#check ∃ α : Type, ∀ x : α, x = x
#check { xs : List Nat // xs.length = 2 }
#check Nonempty (Nat → Nat)
#check (_ : Bool) × Fin 2
```

**Ejercicio 17.2 (★).** Pares dependientes.

1. Define `Vec.ofList`, que convierte una lista en un vector empaquetado con su longitud, y `packedToList`, que hace el camino contrario.
2. Demuestra que `toProd` y `ofProd` (sección 17.1) se deshacen una a otra. Las dos pruebas son `fun _ => rfl`. ¿Por qué te sorprende la primera? (La regla que la explica llega en el capítulo 18.)

```lean
def Vec.ofList {α : Type} : List α → (n : Nat) × Vec α n :=
  sorry

def packedToList {α : Type} (s : (n : Nat) × Vec α n) : List α :=
  sorry
```

```lean
example {α β : Type} : ∀ p : α × β, toProd (ofProd p) = p :=
  sorry

example {α β : Type} : ∀ s : (_ : α) × β, ofProd (toProd s) = s :=
  sorry
```

Para `Vec.ofList` tendrás que cambiar `:= sorry` por alternativas con patrones, como en `Vec.filter`.

**Ejercicio 17.3 (★).** Primeros `∃`. En cada uno hay que encontrar el testigo; la prueba es siempre `rfl`.

```lean
example : ∃ n : Nat, n + n = 10 := sorry

example : ∃ n : Nat, 2 * n = n + 3 := sorry

example : ∃ xs : List Nat, xs.reverse = [1, 2, 3] := sorry

example : ∃ x y : Nat, x * y = 12 ∧ x + y = 7 := sorry

example : ∃ f : Nat → Nat, f 0 = 1 ∧ f 1 = 0 := sorry

example : ∀ n : Nat, ∃ m : Nat, m = n + n := sorry

theorem twice_ex : ∀ n : Nat, ∃ m : Nat, Twice n m :=
  sorry
```

**Ejercicio 17.4 (★★).** Subtipos y `Fin`.

1. Define `first`, la cabeza de una lista no vacía, sin `Option`. Usa `absurd` y `Nat.lt_irrefl`, como en `Pos.pred`.
2. Define `lastIndex`, el mayor índice de `Fin (n + 1)`, y las conversiones `toSub` y `ofSub` entre `Fin n` y el subtipo con su misma forma.
3. Define `Vec.head` y `Vec.last` para vectores no vacíos usando `Vec.get`.

```lean
def first {α : Type} : { xs : List α // 0 < xs.length } → α :=
  sorry
```

```lean
def lastIndex (n : Nat) : Fin (n + 1) :=
  sorry

def toSub {n : Nat} (i : Fin n) : { k : Nat // k < n } :=
  sorry

def ofSub {n : Nat} (s : { k : Nat // k < n }) : Fin n :=
  sorry

def Vec.head {α : Type} {n : Nat} (v : Vec α (n + 1)) : α :=
  sorry

def Vec.last {α : Type} {n : Nat} (v : Vec α (n + 1)) : α :=
  sorry
```

**Ejercicio 17.5 (★★).** `∃` y las conectivas.

1. Demuestra `ex_imp` y `ex_or`.
2. `ex_curry` es la currificación de la sección 14.7 en versión dependiente. Compara tu prueba con la de `not_ex_iff`.
3. `ex_const` y `nonempty_iff` muestran los dos casos degenerados del existencial: cuando el «testigo» es una prueba, y cuando no hay nada que decir del testigo.

```lean
section
variable {α : Type} {p q : α → Prop} {A B : Prop}

theorem ex_imp : (∀ x, p x → q x) → (∃ x, p x) → ∃ x, q x :=
  sorry

theorem ex_or : (∃ x, p x ∨ q x) ↔ (∃ x, p x) ∨ (∃ x, q x) :=
  sorry

theorem ex_curry : ((∃ x, p x) → B) ↔ (∀ x, p x → B) :=
  sorry

theorem ex_const : (∃ _ : A, B) ↔ A ∧ B :=
  sorry

theorem nonempty_iff : Nonempty α ↔ ∃ _ : α, True :=
  sorry

end
```

**Ejercicio 17.6 (★★).** Eliminación.

1. De estas cinco definiciones, Lean acepta `e1`, `e2`, `e4` y `e5`, y rechaza `e3`. Explica por qué se rechaza y por qué las otras no chocan con la restricción.
2. Para la rechazada, escribe dos expresiones que serían iguales por la irrelevancia de pruebas y cuyos resultados serían distintos, y comprueba con `rfl` que son iguales.
3. Aplica la regla de la eliminación de singleton a `Two`, `Both` y `Tagged`: predice para cuál de los tres se puede escribir una función con un `match` que devuelva un `Nat` o un `Bool`, y compruébalo.

```lean
def e1 (_ : ∃ n : Nat, n = 0) : Nat := 0

theorem e2 (h : ∃ n : Nat, n + 1 = 3) : ∃ m : Nat, m + 1 = 3 ∨ m = 0 :=
  match h with
  | ⟨w, hw⟩ => ⟨w, Or.inl hw⟩

def e4 (A : Prop) (h : A ↔ A) : Nat :=
  match h with
  | ⟨_, _⟩ => 0

def e5 (s : { n : Nat // n = 0 }) : Nat := s.val
```

```lean
def e3 (h : Nonempty Bool) : Bool :=
  match h with
  | ⟨b⟩ => b
```

```lean
inductive Two (A : Prop) : Prop where
  | left (a : A) : Two A
  | right (a : A) : Two A

inductive Both (A B : Prop) : Prop where
  | mk (a : A) (b : B) : Both A B

inductive Tagged (A : Prop) : Prop where
  | mk (tag : Bool) (a : A) : Tagged A
```

**Ejercicio 17.7 (★★, el último apartado ★★★).** Cuantificadores y negación.

1. Demuestra `not_all_not` y `all_to_ex`. ¿Por qué `all_to_ex` lleva un elemento `a` en la cabecera? Recuerda la verdad por vacuidad de la sección 16.4.
2. Demuestra `not_not_ex`.
3. Demuestra el recíproco que faltaba en la sección 17.7, tomando la eliminación de la doble negación como hipótesis. Tendrás que usar `dne` dos veces, con dos proposiciones distintas.

```lean
section
variable {α : Type} {p : α → Prop}

theorem not_all_not : (∃ x, p x) → ¬∀ x, ¬p x :=
  sorry

theorem all_to_ex (a : α) : (∀ x, p x) → ∃ x, p x :=
  sorry

theorem not_not_ex : ¬¬(∃ x, p x) ↔ ¬∀ x, ¬p x :=
  sorry

theorem not_all_ex_not (dne : ∀ A : Prop, ¬¬A → A) : ¬(∀ x, p x) → ∃ x, ¬p x :=
  sorry

end
```

**Ejercicio 17.8 (★★★).** Elegir. Sea `r` una relación entre `α` y `β`.

1. Define `choice_sub`: si una función entrega, para cada `x`, un `y` relacionado con él *como dato*, entonces hay una función `f` con `r x (f x)` para todo `x`. Es un programa.
2. Demuestra `ex_fun`: si existe tal función, cada `x` tiene algún `y`.
3. El recíproco de `ex_fun` dice: si para cada `x` *existe* un `y`, existe una función que los elige. Intenta empezar su prueba con `pickY`, de la plantilla. ¿Qué responde Lean, y por qué `choice_sub` no tropieza con lo mismo? ¿Qué nombre tiene este principio en matemáticas?

```lean
def choice_sub {α β : Type} {r : α → β → Prop} :
    ((x : α) → { y : β // r x y }) → { f : α → β // ∀ x, r x (f x) } :=
  sorry

theorem ex_fun {α β : Type} {r : α → β → Prop} :
    (∃ f : α → β, ∀ x, r x (f x)) → ∀ x, ∃ y, r x y :=
  sorry
```

```lean
def pickY {α β : Type} {r : α → β → Prop} (h : ∀ x, ∃ y, r x y) : α → β :=
  fun x => match h x with | ⟨y, _⟩ => y
```

## Resumen

- Un par dependiente `(x : α) × β x` (`Sigma`) es un par en el que el tipo de la segunda componente depende del valor de la primera. Se construye con `⟨a, b⟩` y se usa con `.1` y `.2`; el tipo de `e.2` es `β e.1`. Sirve para devolver un dato junto con otro cuyo tipo depende de él, como un vector con su longitud.
- Un subtipo `{ x : α // p x }` (`Subtype`) es un dato con una prueba sobre él: `.val` y `.property`. Dos valores con el mismo dato son iguales, y al compilar solo queda el dato. Es un tipo refinado: sirve para escribir precondiciones y postcondiciones en los tipos. `Fin n` son los naturales menores que `n`.
- `∃ x : α, p x` (`Exists`) es una proposición. Se demuestra dando un testigo y una prueba, `⟨w, h⟩`, y se usa con `match h with | ⟨w, hw⟩ => …`, con `let ⟨w, hw⟩ := h` o con `Exists.elim`. No tiene proyecciones.
- Las tres variantes tienen la misma forma y distinto universo: `Type (max u v)`, `Type u` y `Prop`. `∃` vive en `Prop` para poder combinarse con las conectivas, para no subir de universo y para que sus pruebas sean irrelevantes y se borren.
- Restricción de eliminación: de una prueba de `∃ x, p x` no se puede extraer el testigo como dato. Si se pudiera, dos pruebas con testigos 3 y 5, iguales por la irrelevancia, darían `3 = 5`. Quien necesite el testigo para calcular debe pedir un subtipo o un par dependiente.
- Eliminación de singleton: una proposición con a lo sumo un constructor cuyos argumentos son todos pruebas sí puede producir datos. Es el caso de `False`, `True`, `And`, `Iff` y la igualdad, y no el de `Or`, `Exists` ni `Nonempty`.
- `Inhabited α` es un habitante guardado, un dato; `Nonempty α` es la proposición de que hay alguno. El camino del segundo al primero, `Classical.choice`, es un axioma (capítulo 25).
- `¬∃ x, p x` equivale a `∀ x, ¬p x`, y `∃ x, ¬p x` implica `¬∀ x, p x`, sin axiomas. El recíproco de la última no es constructivo: saber que no todos cumplen `p` no da un contraejemplo.

## Conceptos introducidos

- Par dependiente, tipo Σ; `Sigma`, `(x : α) × β x`, `Σ x : α, β x`, `Sigma.mk`; reglas ($\Sigma$-Form), ($\Sigma$-Intro), ($\Sigma\text{-Elim}_1$), ($\Sigma\text{-Elim}_2$); `let ⟨a, b⟩ := …`; `Vec.filter`; `Prod` como caso sin dependencia; registro dependiente, `SizedText` (sección 17.1)
- Subtipo; `Subtype`, `{ x : α // p x }`, `.val`, `.property`; tipo refinado; `Pos`, `Pos.succ`, `Pos.pred`; precondición y postcondición en el tipo (sección 17.2)
- `Fin n`, `Fin.val`, `Fin.isLt`; literales de `Fin n`; `Vec.get`; `Nat.zero_lt_succ`, `Nat.lt_irrefl`, `Nat.lt_add_one`, `Nat.lt_of_succ_lt_succ` (sección 17.2)
- `∃ x : α, p x`; `Exists`, `Exists.intro`, testigo, `⟨w, h⟩`; reglas ($\exists\text{I}$) y ($\exists\text{E}$); eliminación con `match`, `let ⟨w, h⟩ := …`, `fun ⟨w, h⟩ => …` y `Exists.elim`; `∃` no tiene proyecciones; `square_49`, `ex_weaken` (sección 17.3)
- Tabla de las tres variantes y sus universos; `exists_of_sub`; por qué `∃` vive en `Prop` (sección 17.4)
- Restricción de eliminación, versión completa; el argumento de los dos testigos; qué devolver según lo que necesite quien llama (sección 17.5)
- Eliminación de singleton; `Wrap`, `Boxed`; qué proposiciones pueden producir datos (sección 17.6)
- `Nonempty`, `Nonempty.intro`; `Nonempty` frente a `Inhabited`; `Classical.choice` y `Classical.ofNonempty`, solo nombrados como axioma (sección 17.6)
- `ex_and`, `not_ex_iff`, `ex_not`, `ex_all_swap`; el recíproco no constructivo $\lnot\forall \to \exists\lnot$; `not_exists`, `not_forall_of_exists_not`, `Exists.imp`; `Classical.not_forall`, solo nombrado; la fila 12 de la tabla de 4.2, completa (sección 17.7)
