# Soluciones del capítulo 16

Soluciones de los ejercicios de [Tipos función dependientes y `∀`](16-funciones-dependientes.md). El código está en `codigo/Cap16_Soluciones.lean`, comprobado con la toolchain `leanprover/lean4:v4.36.0`. El archivo empieza con las definiciones del capítulo que las plantillas repiten: `Vec` con `head`, `toList`, `map`, `zip` y `replicate`, la relación `Twice` y el tipo `Light` con `next`. Los mensajes de error que se citan se obtuvieron en un archivo `Pruebas.lean` con ese mismo comienzo, de 33 líneas.

## Ejercicio 16.1

```lean
#check (n : Nat) → Vec Bool n
-- (n : Nat) → Vec Bool n : Type
#check (n : Nat) → Vec Bool 3
-- Nat → Vec Bool 3 : Type
#check ∀ n : Nat, Vec Bool n
-- (n : Nat) → Vec Bool n : Type
#check (b : Bool) → b = b
-- ∀ (b : Bool), b = b : Prop
#check Nat → Prop
-- Nat → Prop : Type
#check ∀ p : Nat → Prop, p 0 → p 0
-- ∀ (p : Nat → Prop), p 0 → p 0 : Prop
#check (α : Type) → (n : Nat) → Vec α n → List α
-- (α : Type) → (n : Nat) → Vec α n → List α : Type 1
#check ∀ (α : Type) (x : α), [x].length = 1
-- ∀ (α : Type) (x : α), [x].length = 1 : Prop
```

Son proposiciones la cuarta, la sexta y la octava: su resultado es una igualdad o una implicación entre proposiciones, y Lean las muestra con `∀` las hayamos escrito como las hayamos escrito. Las demás son tipos de datos, y Lean las muestra con flecha; la tercera la habíamos escrito con `∀`, y da igual. El nombre desaparece en la segunda, porque `Vec Bool 3` no menciona a `n`: es una función corriente. `Nat → Prop` es el tipo de los predicados sobre `Nat`, y vive en `Type`, porque `Prop` es un habitante de `Type` (sección 15.3). La séptima sube a `Type 1` porque cuantifica sobre `Type` y su resultado es un dato.

## Ejercicio 16.2

```lean
def Vec.tail {α : Type} {n : Nat} : Vec α (n + 1) → Vec α n
  | .cons _ v => v

def Vec.snoc {α : Type} {n : Nat} : Vec α n → α → Vec α (n + 1)
  | .nil, y => .cons y .nil
  | .cons x v, y => .cons x (v.snoc y)

def Vec.zipWith {α β γ : Type} {n : Nat} (f : α → β → γ) : Vec α n → Vec β n → Vec γ n
  | .nil, .nil => .nil
  | .cons x v, .cons y w => .cons (f x y) (v.zipWith f w)

#eval ((Vec.replicate 3 'a').snoc 'b').toList
-- ['a', 'a', 'a', 'b']
#eval ((Vec.replicate 2 10).zipWith (· + ·) (Vec.replicate 2 5)).toList
-- [15, 15]
```

`Vec.tail`, como `Vec.head`, tiene una sola alternativa: el caso `nil` no encaja con el índice `n + 1`. En `Vec.snoc`, mira los tipos de la segunda alternativa: `v` mide `k`, la llamada recursiva devuelve un vector de `k + 1`, y `cons` le añade uno. `Vec.zipWith`, como `Vec.zip`, solo necesita las dos combinaciones en que los dos vectores tienen la misma forma.

La línea comentada de la plantilla:

```lean
#eval ((Vec.replicate 3 1).zip (Vec.replicate 2 'a')).toList
```

```text
Pruebas.lean:34:31: error: Application type mismatch: The argument
  Vec.replicate 2 'a'
has type
  Vec Char 2
but is expected to have type
  Vec ?m.8 3
in the application
  (Vec.replicate 3 1).zip (Vec.replicate 2 'a')
```

El primer argumento de `zip` es un `Vec Nat 3`, y eso fija la `n` de `zip` en `3`. El segundo debe ser entonces un vector de longitud 3, de elementos de un tipo todavía por determinar (`?m.8`), y el que se le da mide 2. Con `List.zip`, esta llamada habría devuelto una lista de dos pares sin decir nada.

## Ejercicio 16.3

```lean
theorem all_elim {α : Type} {r : α → α → Prop} (h : ∀ x y, r x y) (a : α) : r a a :=
  h a a

theorem all_self {α : Type} {p : α → Prop} : ∀ x, p x → p x :=
  fun _ hx => hx

theorem all_mp {α : Type} {p q : α → Prop} (h : ∀ x, p x → q x) (a : α) (ha : p a) : q a :=
  h a ha

theorem twice_all : ∀ n : Nat, Twice n (n + n) :=
  fun _ => rfl
```

En `all_elim`, la hipótesis es una función de dos argumentos y se instancia dos veces en el mismo valor. `all_self` recibe un elemento y una prueba, y devuelve la prueba; el elemento no figura en el cuerpo, solo en el tipo, y por eso lleva guion bajo. `all_mp` instancia y aplica: es el patrón «todo `p` es `q`; `a` es `p`; luego `a` es `q`». En `twice_all`, `Twice n (n + n)` se despliega en `n + n = n + n`, que es un `rfl` sin ningún cálculo.

## Ejercicio 16.4

```lean
theorem all_trans {α : Type} {p q s : α → Prop} :
    (∀ x, p x → q x) → (∀ x, q x → s x) → ∀ x, p x → s x :=
  fun hpq hqs x hx => hqs x (hpq x hx)

theorem all_imp_const {α : Type} {A : Prop} {p : α → Prop} :
    (∀ x, A → p x) ↔ (A → ∀ x, p x) :=
  ⟨fun h a x => h x a, fun h x a => h a x⟩

theorem all_iff {α : Type} {p q : α → Prop} :
    (∀ x, p x ↔ q x) → ((∀ x, p x) ↔ (∀ x, q x)) :=
  fun h => ⟨fun hp x => (h x).mp (hp x), fun hq x => (h x).mpr (hq x)⟩

theorem all_contrapositive {α : Type} {p q : α → Prop} :
    (∀ x, p x → ¬q x) → ∀ x, q x → ¬p x :=
  fun h x hq hp => h x hp hq

theorem not_all_absurd {α : Type} {p : α → Prop} (a : α) : ¬(∀ x, p x ∧ ¬p x) :=
  fun h => (h a).2 (h a).1
```

`all_trans` es `compose` (sección 14.2) con un `x` que se pasa a las dos hipótesis. `all_imp_const` intercambia el orden de dos argumentos, un dato y una prueba, en los dos sentidos: lógicamente, dice que una hipótesis que no habla de `x` puede salir del cuantificador. En `all_contrapositive`, recuerda que `¬p x` es `p x → False`: la función recibe cuatro argumentos, y el último, `hp`, es la prueba de `p x` que hay que refutar.

En `not_all_absurd`, el elemento `a` sirve para instanciar la hipótesis: `h a` es una prueba de `p a ∧ ¬p a`, y sus dos mitades se contradicen. Sin `a` el enunciado sería falso. Si `α` no tiene habitantes, `∀ x, p x ∧ ¬p x` es verdadera por vacuidad, como cualquier otro enunciado universal sobre `α`.

## Ejercicio 16.5

```lean
theorem asymm_of_irrefl_trans {α : Type} {r : α → α → Prop}
    (irrefl : ∀ x, ¬r x x)
    (trans : ∀ x y z, r x y → r y z → r x z) :
    ∀ x y, r x y → ¬r y x :=
  fun x y hxy hyx => irrefl x (trans x y x hxy hyx)

theorem symm_of_refl_euclid {α : Type} {r : α → α → Prop}
    (refl : ∀ x, r x x)
    (euclid : ∀ x y z, r x y → r x z → r y z) :
    ∀ x y, r x y → r y x :=
  fun x y h => euclid x y x h (refl x)
```

En el primero, de `r x y` y `r y x` la transitividad (con `z` instanciada en `x`) da `r x x`, que la irreflexividad refuta. En el segundo, la propiedad euclídea se instancia en `x`, `y`, `x`: de `r x y` y `r x x` concluye `r y x`. En los dos, lo que hay que encontrar es en qué valores instanciar.

## Ejercicio 16.6

Los cinco que salen calculando:

```lean
example : ∀ n : Nat, n + 1 = Nat.succ n := fun _ => rfl

example : ∀ n : Nat, n * 0 = 0 := fun _ => rfl

example : ∀ b : Bool, (false || b) = b := fun _ => rfl

example : ∀ (α : Type) (x y : α), [x, y].length = 2 := fun _ _ _ => rfl

example : ∀ (α : Type) (n : Nat) (x : α) (v : Vec α n), (Vec.cons x v).head = x :=
  fun _ _ _ _ => rfl
```

La suma y el producto de naturales se definen por recursión sobre el segundo argumento: `n + 1` es `(n + 0) + 1`, que es `Nat.succ n`, y `n * 0` es `0` por la primera ecuación del producto. `||` examina su primer argumento, y aquí es un `false` a la vista. `List.length` recorre la lista, y `[x, y]` es `x :: y :: []`, con sus dos `::` a la vista aunque `x` e `y` sean variables. `Vec.head` tiene delante un `Vec.cons`, y su única ecuación se aplica.

Los dos que salen por casos:

```lean
example : ∀ b : Bool, (b || false) = b :=
  fun b =>
    match b with
    | true => rfl
    | false => rfl

example : ∀ b : Bool, (!(!b)) = b
  | true => rfl
  | false => rfl
```

Aquí la función examina justo la variable, y el cálculo no arranca hasta saber cuál de los dos valores es. `Bool` tiene dos, y se prueban los dos. Las dos escrituras, con `fun` y `match` o por ecuaciones, son equivalentes.

Los tres que necesitan recursión:

```lean
example : ∀ n : Nat, 1 + n = Nat.succ n := fun n => rfl
```

```text
Pruebas.lean:34:52: error: Type mismatch
  rfl
has type
  ?m.10 = ?m.10
but is expected to have type
  1 + n = n.succ
```

Lo mismo ocurre con `∀ n : Nat, 0 * n = 0` y con `∀ (α : Type) (xs : List α), xs ++ [] = xs`. En los tres, la función mira la variable (`+` y `*`, su segundo argumento; `++`, su primera lista), y la variable es de un tipo con infinitos valores: no hay tabla que escribir. Hace falta una prueba recursiva, y llegará en los capítulos 18 y 22. Los tres enunciados son verdaderos.

## Ejercicio 16.7

```lean
def Light.prev : Light → Light
  | .red => .amber
  | .amber => .green
  | .green => .red

theorem prev_next : ∀ l : Light, l.next.prev = l
  | .red => rfl
  | .amber => rfl
  | .green => rfl

theorem next_prev : ∀ l : Light, l.prev.next = l
  | .red => rfl
  | .amber => rfl
  | .green => rfl
```

Tres filas por teorema. Si te equivocas en una alternativa de `Light.prev`, el `rfl` de esa fila deja de compilar y el mensaje te dice qué dos colores no coinciden.

```lean
inductive Impossible where

theorem all_impossible (p : Impossible → Prop) : ∀ x, p x :=
  fun x => nomatch x

theorem impossible_false : ∀ _ : Impossible, False :=
  fun x => nomatch x
```

Un `match` sobre un tipo sin constructores no tiene alternativas (sección 8.7), y eso vale para cualquier conclusión, también para `False`.

`impossible_false` no es una prueba de `False`. Es una función de `Impossible` en `False`, y para obtener un `False` habría que aplicarla a un habitante de `Impossible`, que no existe. Leído como enunciado dice «todo habitante de `Impossible` cumple lo falso», que es verdad porque no hay ninguno. La consistencia de Lean sería un problema si hubiera un término *cerrado* de tipo `False`, sin argumentos.

## Ejercicio 16.8

```lean
def Vec.append {α : Type} {n m : Nat} : Vec α n → Vec α m → Vec α (m + n)
  | .nil, w => w
  | .cons x v, w => .cons x (v.append w)

#eval ((Vec.replicate 2 'a').append (Vec.replicate 1 'b')).toList
-- ['a', 'a', 'b']
```

En la primera alternativa `n` es `0`, y hay que devolver un `Vec α (m + 0)`. Se devuelve `w`, que es un `Vec α m`, y Lean lo acepta porque `m + 0` se calcula y da `m`. En la segunda, `n` es `k + 1`; la llamada recursiva da un `Vec α (m + k)`, `cons` lo convierte en un `Vec α (m + k + 1)`, y se esperaba un `Vec α (m + (k + 1))`. Por la segunda ecuación de la suma, `m + (k + 1)` es `(m + k) + 1`: coinciden.

Con la otra firma:

```lean
def Vec.append {α : Type} {n m : Nat} : Vec α n → Vec α m → Vec α (n + m)
  | .nil, w => w
  | .cons x v, w => .cons x (v.append w)
```

```text
Pruebas.lean:35:2: error: Type mismatch
  w
has type
  Vec α m
but is expected to have type
  Vec α (0 + m)
Pruebas.lean:36:2: error: Type mismatch
  cons x (append v w)
has type
  Vec α (n✝ + m + 1)
but is expected to have type
  Vec α (n✝ + 1 + m)
```

El código es el mismo, y es correcto. Lo que falla es la regla de conversión. En la primera alternativa haría falta que `0 + m` fuera `m` por definición, y es el ejemplo de la sección 16.5: la suma mira su segundo argumento, que es una variable. En la segunda, que `(k + 1) + m` fuera `(k + m) + 1`; otra vez el segundo argumento es `m`, y el cálculo no avanza. (`n✝` es el nombre que Lean da a la longitud de `v`, que nosotros no hemos nombrado.)

Para que la segunda firma sirviera habría que demostrar

```lean
#check ∀ m : Nat, 0 + m = m
-- ∀ (m : Nat), 0 + m = m : Prop
#check ∀ k m : Nat, (k + 1) + m = (k + m) + 1
-- ∀ (k m : Nat), k + 1 + m = k + m + 1 : Prop
```

y además disponer de un modo de usar una igualdad demostrada para pasar de `Vec α a` a `Vec α b`. Las dos cosas son del capítulo 18. Mientras tanto, la lección práctica es que la firma de una función dependiente conviene escribirla de modo que los índices se calculen solos, siguiendo la recursión de las funciones que aparecen en ellos.

## Ejercicio 16.9

```lean
theorem dne_of_em : (∀ A : Prop, A ∨ ¬A) → ∀ A : Prop, ¬¬A → A :=
  fun em A nnA =>
    match em A with
    | Or.inl a => a
    | Or.inr notA => False.elim (nnA notA)

theorem dne_of_peirce : (∀ A B : Prop, ((A → B) → A) → A) → ∀ A : Prop, ¬¬A → A :=
  fun peirce A nnA => peirce A False (fun notA => False.elim (nnA notA))
```

`dne_of_em` es `dne_from_em` de la sección 14.8, con el oráculo instanciado en la misma `A`. En `dne_of_peirce`, la ley de Peirce se instancia en `A` y en `False`: con `B` igual a `False`, `(A → B) → A` es `¬A → A`. En el capítulo 14 esa elección había que hacerla al enunciar el teorema; aquí la hace la prueba, al aplicar la hipótesis.

```lean
def FalseEnc : Prop := ∀ C : Prop, C

theorem false_enc_def : FalseEnc = ((C : Prop) → C) :=
  rfl

def TrueEnc : Prop := ∀ C : Prop, C → C

theorem true_enc_iff : TrueEnc ↔ True :=
  ⟨fun _ => True.intro, fun _ _ c => c⟩
```

`∀ C : Prop, C` y `(C : Prop) → C` son dos maneras de escribir el mismo tipo, así que `rfl` basta, y la prueba de `false_enc_iff` del ejercicio 15.6 vale sin cambiar nada. «Toda proposición se sigue de sí misma» equivale a lo verdadero. De izquierda a derecha no hace falta mirar la hipótesis: `True.intro` es una prueba de `True`. De derecha a izquierda, para cada `C` la prueba es la identidad.

```lean
def LeibnizEq {α : Type} (a b : α) : Prop := ∀ p : α → Prop, p a → p b

theorem LeibnizEq.refl {α : Type} (a : α) : LeibnizEq a a :=
  fun _ pa => pa

theorem LeibnizEq.trans {α : Type} {a b c : α}
    (h1 : LeibnizEq a b) (h2 : LeibnizEq b c) : LeibnizEq a c :=
  fun p pa => h2 p (h1 p pa)

theorem LeibnizEq.symm {α : Type} {a b : α} (h : LeibnizEq a b) : LeibnizEq b a :=
  fun p => h (fun x => p x → p a) (fun pa => pa)
```

La reflexividad es la identidad, y la transitividad, una composición: los mismos términos que `iff_refl` e `iff_trans` en el ejercicio 14.5.

La simetría es la interesante. Hay que demostrar, para un predicado `p` cualquiera, `p b → p a`, y la hipótesis `h` solo sabe llevar propiedades de `a` a `b`. El truco es elegir como propiedad «`p x → p a`», en la variable `x`. Instanciada en `a` es `p a → p a`, que se demuestra con la identidad. Instanciada en `b` es `p b → p a`, que es lo que se busca. `h`, aplicada a ese predicado y a la identidad, hace el traslado. El predicado en que se instancia un `∀` no tiene por qué ser uno de los que ya están en el enunciado: se puede construir a medida, con un `fun`.

`LeibnizEq` no es la igualdad de Lean, pero se comporta como ella, y el capítulo 18 empieza por ahí: lo que caracteriza a la igualdad es poder sustituir iguales por iguales dentro de cualquier predicado.
