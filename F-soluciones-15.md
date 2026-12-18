# Soluciones del capítulo 15

Soluciones de los ejercicios de [Universos: `Prop`, `Type` y `Sort`](15-universos.md). El código está en `codigo/Cap15_Soluciones.lean`, comprobado con la toolchain `leanprover/lean4:v4.36.0`. El archivo empieza con `universe u v` y repite la estructura `Checked` del capítulo.

## Ejercicio 15.1

```lean
#check Bool                    -- Bool : Type
#check List Bool               -- List Bool : Type
#check Bool → Type             -- Bool → Type : Type 1
#check List (Type → Type)      -- List (Type → Type) : Type 1
#check Type 3                  -- Type 3 : Type 4
#check Prop → Prop             -- Prop → Prop : Type
#check Nat × Prop              -- Nat × Prop : Type
#check List (List Type)        -- List (List Type) : Type 1
```

La pregunta en cada línea es qué universos se mencionan. `Bool` y `List Bool` son tipos de datos corrientes. `Bool → Type` y `List (Type → Type)` mencionan a `Type`, que vive en `Type 1`, y suben a ese piso; anidar listas no sube más, porque `List α` vive en el universo de `α`. Las dos líneas con `Prop` son la trampa: `Prop` es un habitante de `Type`, igual que `Nat`, de modo que `Prop → Prop` y `Nat × Prop` se quedan en `Type`.

## Ejercicio 15.2

```lean
section
variable (α : Type u) (β : Type v) (P : Prop)

#check α → List β        -- α → List β : Type (max u v)
#check Option (α × β)    -- Option (α × β) : Type (max v u)
#check List (α → Type)   -- List (α → Type) : Type (max 1 u)
#check P → α             -- P → α : Type u
#check α → Prop          -- α → Prop : Type u
#check α → P             -- ∀ (a : α), P : Prop
end
```

El orden en que Lean escribe los argumentos de `max` no significa nada: `max v u` es lo mismo que `max u v`. En la tercera línea, `α → Type` menciona a `α`, de nivel `u`, y a `Type`, que vive en `Type 1`.

Las dos líneas que se parecen son las últimas. `α → Prop` es el tipo de las funciones que a cada `α` le asignan *una proposición*; su resultado es el universo `Prop`, que es un habitante de `Type`, y el tipo entero es un tipo de datos del piso de `α`. `α → P` es el tipo de las funciones que a cada `α` le asignan *una prueba de la proposición `P`*; su resultado es una proposición, y por la impredicatividad el tipo entero es una proposición, que Lean muestra con `∀`. La cuarta línea es el caso contrario: una función que recibe una prueba y entrega un dato es un dato.

## Ejercicio 15.3

**1.**

```lean
structure Tagged (α : Type u) where
  tag : String
  item : α

#check Tagged                  -- Tagged.{u} (α : Type u) : Type u
#check Tagged Nat              -- Tagged Nat : Type
#check Tagged Type             -- Tagged Type : Type 1
#check Tagged (Tagged Prop)    -- Tagged (Tagged Prop) : Type
```

El campo `tag` es un `String`, del piso cero, y no obliga a subir: `Tagged α` vive en el universo de `α`. `Tagged Prop` guarda una proposición, y `Prop` está en `Type`, así que la última línea no pasa del piso cero.

**2.** El mensaje:

```text
Pruebas.lean:2:2: error: Invalid universe level in constructor `TypeTree.leaf`: Parameter `α` has type
  Type
at universe level
  2
which is not less than or equal to the inductive type's resulting universe level
  1
```

El constructor `leaf` guarda un tipo, es decir, un habitante de `Type`, y `Type` vive en `Sort 2`. El tipo inductivo se ha declarado en `Type`, que es `Sort 1`. Las dos maneras de arreglarlo son decir el universo correcto o no decir ninguno y dejar que Lean lo calcule:

```lean
inductive TypeTree : Type 1 where
  | leaf (α : Type)
  | node (left right : TypeTree)

inductive TypeTree2 where
  | leaf (α : Type)
  | node (left right : TypeTree2)

#check TypeTree2    -- TypeTree2 : Type 1
```

**3.**

```lean
example : Type 1 := Nat
```

```text
Pruebas.lean:1:20: error: Type mismatch
  Nat
has type
  Type
of sort `Type 1` but is expected to have type
  Type 1
of sort `Type 2`
```

Se pide un habitante de `Type 1` y se da `Nat`, cuyo tipo es `Type`. No contradice que `Type : Type 1`, porque esa afirmación habla de `Type`, no de sus habitantes: `Type` es un habitante de `Type 1`, y `Nat` es un habitante de `Type`. «Ser habitante de» no es transitivo, como no lo es «pertenecer a» entre conjuntos. En Lean cada tipo vive en un universo y solo en uno.

## Ejercicio 15.4

Se aceptan la primera, la segunda, la cuarta, la sexta y la séptima.

```lean
example (A : Prop) (a : A) : (Or.inl a : A ∨ A) = Or.inr a := rfl

example (A B : Prop) (f g : A → B) : f = g := rfl

example (P : Prop) (h1 h2 : P) : (⟨7, h1⟩ : Checked P) = ⟨7, h2⟩ := rfl

example (A : Prop) (h1 h2 : ¬¬A) : h1 = h2 := rfl

example : (trivial : True) = True.intro := rfl
```

En las cinco, lo que se compara son pruebas de una misma proposición, o datos que solo difieren en una prueba:

- `Or.inl a` y `Or.inr a` son dos pruebas de `A ∨ A`, aunque usen constructores distintos.
- `f` y `g` son dos pruebas de la proposición `A → B`. Vistas como funciones, no sabemos nada de ellas; vistas como pruebas, son iguales. Una implicación entre proposiciones es una proposición.
- Los dos `Checked P` tienen el mismo número, y sus campos `ok` son pruebas de `P`.
- `¬¬A` es una proposición, y `h1` y `h2`, dos pruebas suyas.
- `trivial` y `True.intro` son pruebas de `True`.

Se rechazan las otras dos, porque comparan datos:

```lean
example (b1 b2 : Bool) : b1 = b2 := rfl

example (α : Type) (x : α) : (Sum.inl x : α ⊕ α) = Sum.inr x := rfl
```

```text
Pruebas.lean:1:36: error: Type mismatch
  rfl
has type
  ?m.3 = ?m.3
but is expected to have type
  b1 = b2
```

El mensaje es el del primero; el del segundo es análogo. `Bool` vive en `Type`, y dos booleanos cualesquiera no tienen por qué ser iguales: el enunciado es falso. La segunda es el contraste exacto con la primera de las aceptadas: la misma expresión, con `Sum` en lugar de `Or` y un tipo de datos en lugar de una proposición. En `Type`, de qué lado viene un valor es información.

## Ejercicio 15.5

```lean
#check (A : Prop) → A ∨ ¬A
-- ∀ (A : Prop), A ∨ ¬A : Prop

#check (α : Type) → List α → Nat
-- (α : Type) → List α → Nat : Type 1

#check (A : Prop) → Prop
-- Prop → Prop : Type

#check (n : Nat) → Type
-- Nat → Type : Type 1

#check (A : Prop) → (B : Prop) → (A → B) → B
-- ∀ (A B : Prop), (A → B) → B : Prop

#check (f : Nat → Nat) → f = f
-- ∀ (f : Nat → Nat), f = f : Prop
```

Lo único que hay que mirar es el final de la flecha. Si lo último es una proposición (`A ∨ ¬A`, `B`, `f = f`), el tipo entero es una proposición, recorra lo que recorra. Si es un dato o un universo (`Nat`, `Prop`, `Type`), rige el máximo.

Tres observaciones. La primera línea es el enunciado del tercero excluido para toda proposición: es una proposición bien formada, y que lo sea no dice nada sobre si tiene prueba. La quinta tampoco es demostrable (dice que de `A → B` se sigue `B`), y es igualmente una proposición. Y la tercera es la trampa: cuantifica sobre `Prop`, pero su resultado es `Prop`, que no es una proposición sino un universo. Lean, además, descarta los nombres `A` y `n` que no se usan y deja flechas simples.

## Ejercicio 15.6

**1.**

```lean
def AndEnc (A B : Prop) : Prop := (C : Prop) → (A → B → C) → C

def FalseEnc : Prop := (C : Prop) → C

theorem AndEnc.intro {A B : Prop} (a : A) (b : B) : AndEnc A B :=
  fun _ f => f a b

theorem AndEnc.left {A B : Prop} (p : AndEnc A B) : A :=
  p A (fun a _ => a)

theorem AndEnc.right {A B : Prop} (p : AndEnc A B) : B :=
  p B (fun _ b => b)

theorem and_enc_iff {A B : Prop} : AndEnc A B ↔ A ∧ B :=
  ⟨fun p => ⟨p.left, p.right⟩, fun ⟨a, b⟩ => AndEnc.intro a b⟩

theorem false_enc_iff : FalseEnc ↔ False :=
  ⟨fun h => h False, fun h _ => False.elim h⟩
```

Una prueba de `AndEnc A B` es una función que, para cualquier proposición `C`, convierte una prueba de `A → B → C` en una de `C`. Para construirla (`intro`) se recibe `C`, que no hace falta nombrar, y la función `f`, y se aplica `f` a las dos pruebas. Para usarla hay que elegir `C`. En `left` se elige `A`, y como función se da la que se queda con el primer argumento; en `right`, `B` y la que se queda con el segundo. Son `curry` y las proyecciones de siempre: `AndEnc A B` es la conjunción descrita por su regla de eliminación.

`FalseEnc` dice «toda proposición se cumple». De una prueba `h` se obtiene `False` aplicándola a `False`; el recíproco es ex falso. En las dos direcciones se ve la impredicatividad trabajando: `h False` aplica a la proposición `False` una prueba de un enunciado que recorre todas las proposiciones.

**2.**

```lean
def OrEnc (A B : Prop) : Prop := (C : Prop) → (A → C) → (B → C) → C

theorem OrEnc.inl {A B : Prop} (a : A) : OrEnc A B :=
  fun _ f _ => f a

theorem OrEnc.inr {A B : Prop} (b : B) : OrEnc A B :=
  fun _ _ g => g b

theorem or_enc_iff {A B : Prop} : OrEnc A B ↔ A ∨ B :=
  ⟨fun s => s (A ∨ B) Or.inl Or.inr, fun s _ f g => s.elim f g⟩
```

`OrEnc A B` es el tipo de `Or.elim` sin su primer argumento: «todo lo que se sigue de `A` y también de `B`, se cumple». De izquierda a derecha se elige como `C` la propia `A ∨ B`, y las dos funciones son los constructores. De derecha a izquierda, la prueba es `Or.elim`.

**3.**

```lean
def PairEnc (α β : Type) := (γ : Type) → (α → β → γ) → γ

#check PairEnc Nat String    -- PairEnc Nat String : Type 1
#check Nat × String          -- Nat × String : Type
```

`PairEnc Nat String` cuantifica sobre `Type`, y por la regla del máximo sube a `Type 1`, mientras que `Nat × String` vive en `Type`. La codificación funciona como par (se puede construir y proyectar eligiendo `γ`), pero el resultado no es un tipo del mismo piso que sus componentes, y no se puede usar donde se espera un `Type`. Ni siquiera se puede anidar:

```lean
#check PairEnc (PairEnc Nat String) Bool
```

```text
Pruebas.lean:3:15: error: Application type mismatch: The argument
  PairEnc Nat String
has type
  Type 1
of sort `Type 2` but is expected to have type
  Type
of sort `Type 1` in the application
  PairEnc (PairEnc Nat String)
```

(La línea 3 es la del `#check`, en un archivo que tiene antes la definición; se omite la línea final, con `sorry`.) Con `AndEnc` no pasa: `AndEnc (AndEnc A B) C` es una proposición sin más. Por eso en `Type` los pares se declaran con `structure`, y la definición «por para todo» es un recurso propio de `Prop`.

## Ejercicio 15.7

**1.** Se rechaza `whichSide`, con el mismo mensaje que `side` en la sección 15.6 (se citan sus dos primeras líneas):

```lean
def whichSide (A B : Prop) (s : A ∨ B) : Nat :=
  match s with
  | Or.inl _ => 0
  | Or.inr _ => 1
```

```text
Pruebas.lean:2:2: error(nested.lean.propRecLargeElim): Tactic `cases` failed with a nested error:
Tactic `induction` failed: recursor `Or.casesOn` can only eliminate into `Prop`
```

Las otras tres:

- `fromFalse` hace un análisis por casos sobre `False`, que no tiene constructores. No hay alternativas, y por tanto no hay dos caminos que distinguir: es la excepción que el capítulo mencionó.
- `ignoring` recibe una prueba de `A ∨ B` y no la mira. La restricción prohíbe *analizar* una prueba para producir un dato, no recibirla como argumento. Su resultado es `0` sea cual sea la prueba, como exige la irrelevancia.
- `toProp` analiza la prueba, pero su conclusión es una proposición. Es `or_swap`.

**2.** Tómense `A` y `B` iguales a `True`. `Or.inl trivial` y `Or.inr trivial` son dos pruebas de `True ∨ True`, luego iguales por la irrelevancia de pruebas:

```lean
example : (Or.inl trivial : True ∨ True) = Or.inr trivial := rfl
```

Si `whichSide` existiera, `whichSide True True (Or.inl trivial)` sería `0`, por la primera alternativa, y `whichSide True True (Or.inr trivial)` sería `1`, por la segunda. Pero una función aplicada a argumentos iguales da resultados iguales, así que `0` sería igual a `1`.

## Ejercicio 15.8

**1.**

```lean
#check 3 == 4                    -- 3 == 4 : Bool
#check 3 < 4                     -- 3 < 4 : Prop
#check !true                     -- !true : Bool
#check ¬True                     -- ¬True : Prop
#check true || false             -- true || false : Bool
#check (true || false : Prop)    -- (true || false) = true : Prop
```

`==`, `!` y `||` son funciones que calculan con booleanos. `<` y `¬` forman proposiciones. En la última línea se ha pedido que un `Bool` se lea como proposición, y Lean lo convierte en la igualdad «ese booleano es `true`».

**2.**

```lean
example (b : Bool) : (b && !b) = false :=
  match b with
  | true => rfl
  | false => rfl
```

En la primera alternativa hay que probar `(true && !true) = false`, y en la segunda, `(false && !false) = false`. En las dos, `rfl` calcula el lado izquierdo y obtiene `false`.

**3.** La prueba booleana es una tabla de verdad: recorre los dos valores posibles de `b` y hace la cuenta en cada uno. Depende de que `Bool` tenga exactamente dos habitantes. La prueba de `non_contradiction` no recorre nada. No pregunta si `A` «es verdadera o falsa», cosa que no se puede hacer con una proposición: recibe una prueba de `A` y una refutación de `A`, y aplica una a otra. Vale para toda proposición por la forma del enunciado.

Con `#eval` se puede comprobar el booleano en un caso concreto: `#eval true && !true` responde `false`. Para el enunciado sobre proposiciones no hay nada que evaluar: `¬(A ∧ ¬A)` no es un valor que se calcule, sino un tipo del que se da un habitante.
