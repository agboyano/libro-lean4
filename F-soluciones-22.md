# Soluciones del capítulo 22

Soluciones de los ejercicios de [Inducción como recursión dependiente](22-induccion.md). El código está en `codigo/Cap22_Soluciones.lean`, comprobado con la toolchain `leanprover/lean4:v4.36.0`. En las pruebas por inducción hay mucha libertad en el tercer tiempo (cómo se cierra cada caso); lo que importa es que la variable de inducción y los lemas auxiliares sean los adecuados.

## Ejercicio 22.1

```lean
theorem list_ind {α : Type} (P : List α → Prop) (base : P [])
    (step : ∀ x xs, P xs → P (x :: xs)) : ∀ xs, P xs
  | [] => base
  | x :: xs => step x xs (list_ind P base step xs)
```

Una alternativa por constructor y una llamada recursiva sobre la cola, que es el único dato recursivo. La llamada `list_ind P base step xs` es una prueba de `P xs`: la hipótesis de inducción, que se entrega a `step`.

```lean
theorem append_nil_by_ind {α : Type} : ∀ xs : List α, Lst.append xs [] = xs :=
  list_ind (fun xs => Lst.append xs [] = xs) rfl
    (fun x _ ih => congrArg (x :: ·) ih)
```

El predicado es `fun xs => Lst.append xs [] = xs`. El caso base es `rfl`, porque `append [] []` se calcula a `[]`. En el paso, `ih : append xs [] = xs`, y hay que probar `append (x :: xs) [] = x :: xs`, cuyo lado izquierdo se calcula a `x :: append xs []`: es `ih` con `x ::` delante de los dos lados, es decir, `congrArg (x :: ·) ih`.

```lean
#check @List.rec
-- @List.rec : {α : Type u_2} →
--   {motive : List α → Sort u_1} →
--     motive [] → ((head : α) → (tail : List α) → motive tail → motive (head :: tail)) → (t : List α) → motive t
```

`P` corresponde a `motive`; `base`, a `motive []`; `step`, al argumento del caso `cons` (con `x` como `head`, `xs` como `tail` y la prueba de `P xs` como `motive tail`); y el `∀ xs, P xs`, a `(t : List α) → motive t`. `List.rec` es más general en dos cosas: `motive` puede ir a cualquier `Sort`, no solo a `Prop`, y `α` puede vivir en cualquier universo.

## Ejercicio 22.2

```lean
def double : Nat → Nat
  | 0 => 0
  | n + 1 => double n + 2

theorem double_eq (n : Nat) : double n = n + n := by
  induction n with
  | zero => rfl
  | succ k ih =>
    rw [double, ih]
    omega
```

Tras desplegar y usar la hipótesis queda `k + k + 2 = k + 1 + (k + 1)`, lineal.

```lean
def pow2 : Nat → Nat
  | 0 => 1
  | n + 1 => 2 * pow2 n

theorem pow2_pos (n : Nat) : 0 < pow2 n := by
  induction n with
  | zero => decide
  | succ k ih =>
    rw [pow2]
    omega
```

En el caso base, `0 < pow2 0` es una proposición cerrada: `decide` la evalúa. En el paso, la meta es `0 < 2 * pow2 k` y la hipótesis `ih : 0 < pow2 k` está en el contexto. No hay que reescribir con ella: `omega` la recoge sola, y para ella `pow2 k` es una incógnita positiva.

```lean
def sumTo : Nat → Nat
  | 0 => 0
  | n + 1 => sumTo n + (n + 1)

theorem gauss (n : Nat) : 2 * sumTo n = n * (n + 1) := by
  induction n with
  | zero => rfl
  | succ k ih =>
    rw [sumTo, Nat.mul_add, ih]
    grind
```

Hay que distribuir antes de usar la hipótesis, porque `ih` habla de `2 * sumTo k` y tras desplegar lo que hay es `2 * (sumTo k + (k + 1))`. Después:

```text
case succ
k : Nat
ih : 2 * sumTo k = k * (k + 1)
⊢ k * (k + 1) + 2 * (k + 1) = (k + 1) * (k + 1 + 1)
```

Una identidad con productos de variables: `grind`. Es la tercera vez que demostramos esta fórmula. En el capítulo 20, con una función recursiva y una cadena de `rw` o un `calc` de cinco pasos; en el 21, con la recursión a mano y `grind`; ahora, con la táctica que corresponde a la idea.

## Ejercicio 22.3

```lean
theorem length_reverse {α : Type} (xs : List α) : length (reverse xs) = length xs := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    rw [reverse, length_append, ih]
    rfl
```

`reverse (x :: xs)` es `append (reverse xs) [x]`, y su longitud la da `length_append`. Tras la hipótesis:

```text
case cons
α : Type
x : α
xs : List α
ih : length (reverse xs) = length xs
⊢ length xs + length [x] = length (x :: xs)
```

Los dos lados se calculan a `length xs + 1`.

```lean
theorem map_append {α β : Type} (f : α → β) (xs ys : List α) :
    map f (append xs ys) = append (map f xs) (map f ys) := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    rw [append, map, ih, map, append]
```

Inducción sobre `xs`, donde hacen recursión tanto `append` como `map`. La cadena de `rw` despliega el lado izquierdo, aplica la hipótesis y despliega el derecho hasta que coinciden. `simp [append, map, ih]` hace lo mismo sin tener que pensar el orden.

```lean
theorem map_id {α : Type} (xs : List α) : map (fun x => x) xs = xs := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    rw [map, ih]
```

## Ejercicio 22.4

Con `induction zs`, el caso base ya falla:

```lean
theorem append_assoc_wrong {α : Type} (xs ys zs : List α) :
    append (append xs ys) zs = append xs (append ys zs) := by
  induction zs with
  | nil => rfl
  | cons z zs ih => sorry
```

```text
Pruebas.lean:8:11: error: Tactic `rfl` failed: The left-hand side
  append (append xs ys) []
is not definitionally equal to the right-hand side
  append xs (append ys [])
```

Los estados de los dos casos:

```text
case nil
α : Type
xs ys : List α
⊢ append (append xs ys) [] = append xs (append ys [])
```

```text
case cons
α : Type
xs ys : List α
z : α
zs : List α
ih : append (append xs ys) zs = append xs (append ys zs)
⊢ append (append xs ys) (z :: zs) = append xs (append ys (z :: zs))
```

`append` decide por la forma de su *primer* argumento. En todas las apariciones de `append` de las dos metas, el primer argumento es una variable (`xs`, `ys`) o un `append` cuyo primer argumento es una variable. Ninguna se puede desplegar. Saber que el segundo argumento es `[]` o `z :: zs` no sirve de nada, porque `append` no lo mira. (El caso `nil` se podría cerrar con `append_nil` dos veces, pero es un teorema aparte; en el caso `cons` ni eso.)

Con inducción sobre `ys` ocurre lo mismo: `ys` es el primer argumento de `append ys zs`, que sí se desplegaría, pero también es el segundo de `append xs ys`, que no. Solo con `xs` se puede desplegar en los dos lados (a la derecha, el `append` externo; a la izquierda, primero el interno y, con su resultado, el externo), y por eso la inducción sobre `xs` hace avanzar los dos lados a la vez.

## Ejercicio 22.5

Sin `generalizing`, tras desplegar `sumAcc` en el caso `cons`:

```text
case cons
acc x : Nat
xs : List Nat
ih : sumAcc xs acc = sum xs + acc
⊢ sumAcc xs (acc + x) = sum (x :: xs) + acc
```

La meta tiene `sumAcc xs (acc + x)`; la hipótesis, `sumAcc xs acc`. Es el atasco de `revAcc`: el acumulador ha cambiado. Con `generalizing`:

```lean
def sum : List Nat → Nat
  | [] => 0
  | x :: xs => x + sum xs

def sumAcc : List Nat → Nat → Nat
  | [], acc => acc
  | x :: xs, acc => sumAcc xs (acc + x)

theorem sumAcc_eq (xs : List Nat) (acc : Nat) : sumAcc xs acc = sum xs + acc := by
  induction xs generalizing acc with
  | nil =>
    rw [sumAcc, sum]
    omega
  | cons x xs ih =>
    rw [sumAcc, ih, sum]
    omega
```

```text
case cons
x : Nat
xs : List Nat
ih : ∀ (acc : Nat), sumAcc xs acc = sum xs + acc
acc : Nat
⊢ sumAcc (x :: xs) acc = sum (x :: xs) + acc
```

La hipótesis vale para todo acumulador, y `rw [ih]` la instancia con `acc + x`:

```text
case cons
x : Nat
xs : List Nat
ih : ∀ (acc : Nat), sumAcc xs acc = sum xs + acc
acc : Nat
⊢ sum xs + (acc + x) = x + sum xs + acc
```

Aritmética lineal, con `sum xs` como incógnita.

```lean
theorem sumAcc_zero (xs : List Nat) : sumAcc xs 0 = sum xs := by
  rw [sumAcc_eq]
  rfl
```

Como `revAcc_nil`, este es el teorema que interesa y el que no se puede demostrar directamente: con el acumulador fijado en `0`, la hipótesis de inducción no dice nada sobre `sumAcc xs (0 + x)`.

## Ejercicio 22.6

```lean
def Tree.sum : Tree → Nat
  | .leaf => 0
  | .node left value right => left.sum + value + right.sum

def Tree.toList : Tree → List Nat
  | .leaf => []
  | .node left value right => left.toList ++ value :: right.toList

theorem Tree.sum_mirror (t : Tree) : t.mirror.sum = t.sum := by
  induction t with
  | leaf => rfl
  | node left value right ihl ihr =>
    simp [mirror, sum, ihl, ihr]
    omega

theorem Tree.length_toList (t : Tree) : t.toList.length = t.size := by
  induction t with
  | leaf => rfl
  | node left value right ihl ihr =>
    simp [toList, size, ihl, ihr]
    omega
```

Las dos pruebas son la misma: `simp` despliega las definiciones y aplica las dos hipótesis de inducción, y `omega` reordena. En la segunda, `simp` usa además los lemas de la biblioteca sobre la longitud de `++` y de `::`, y deja:

```text
case node
left : Tree
value : Nat
right : Tree
ihl : left.toList.length = left.size
ihr : right.toList.length = right.size
⊢ left.size + (right.size + 1) = left.size + 1 + right.size
```

## Ejercicio 22.7

`pairUp` tiene tres ecuaciones y una sola llamada recursiva, en la tercera. Habrá tres casos, y solo el último tendrá hipótesis de inducción: la meta para `rest`.

```lean
def pairUp {α : Type} : List α → List (α × α)
  | [] => []
  | [_] => []
  | x :: y :: rest => (x, y) :: pairUp rest

#eval pairUp [1, 2, 3, 4, 5]    -- [(1, 2), (3, 4)]

theorem pairUp_length {α : Type} (xs : List α) : 2 * (pairUp xs).length ≤ xs.length := by
  fun_induction pairUp xs with
  | case1 => simp
  | case2 x => simp
  | case3 x y rest ih =>
    simp
    omega
```

El tercer caso empieza con la función ya desplegada:

```text
case case3
α : Type
x y : α
rest : List α
ih : 2 * (pairUp rest).length ≤ rest.length
⊢ 2 * ((x, y) :: pairUp rest).length ≤ (x :: y :: rest).length
```

`simp` calcula las longitudes:

```text
case case3
α : Type
x y : α
rest : List α
ih : 2 * (pairUp rest).length ≤ rest.length
⊢ 2 * ((pairUp rest).length + 1) ≤ rest.length + 1 + 1
```

Y `omega` concluye con `ih`. Con `induction xs` la prueba se habría atascado como la de `halve`: el principio de inducción de las listas quita un elemento, y `pairUp` quita dos.

## Ejercicio 22.8

La inducción directa, tras desplegar `reverse` en el caso `cons`:

```text
case cons
x : Nat
xs : List Nat
ih : sum (reverse xs) = sum xs
⊢ sum (append (reverse xs) [x]) = sum (x :: xs)
```

La hipótesis habla de `sum (reverse xs)`, y en la meta hay `sum (append …)`. Falta saber cómo se comporta `sum` con `append`, y lo razonable es que la suma de una concatenación sea la suma de las sumas:

```lean
theorem sum_append (xs ys : List Nat) : sum (append xs ys) = sum xs + sum ys := by
  induction xs with
  | nil =>
    rw [append, sum]
    omega
  | cons x xs ih =>
    rw [append, sum, ih, sum]
    omega
```

Con el lema:

```lean
theorem sum_reverse (xs : List Nat) : sum (reverse xs) = sum xs := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    rw [reverse, sum_append, ih, sum, sum, sum]
    omega
```

Tras los `rw`, que aplican el lema y la hipótesis y despliegan `sum [x]` y `sum (x :: xs)`:

```text
case cons
x : Nat
xs : List Nat
ih : sum (reverse xs) = sum xs
⊢ sum xs + (x + 0) = x + sum xs
```

```lean
#print axioms sum_reverse
-- 'Lst.sum_reverse' depends on axioms: [propext, Quot.sound]
```

Los dos axiomas son los de `omega`. La meta que cierra es fácil de hacer a mano: `Nat.add_zero` quita el `+ 0` y `Nat.add_comm` conmuta. Lo mismo en el lema, con `Nat.zero_add` y `Nat.add_assoc`:

```lean
theorem sum_append' (xs ys : List Nat) : sum (append xs ys) = sum xs + sum ys := by
  induction xs with
  | nil =>
    rw [append, sum, Nat.zero_add]
  | cons x xs ih =>
    rw [append, sum, ih, sum, Nat.add_assoc]

theorem sum_reverse' (xs : List Nat) : sum (reverse xs) = sum xs := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    rw [reverse, sum_append', ih, sum, sum, sum, Nat.add_zero, Nat.add_comm]

#print axioms sum_reverse'
-- 'Lst.sum_reverse'' does not depend on any axioms
```

Hay que cambiar también el lema: una prueba depende de los axiomas de todo lo que usa. La versión sin axiomas es algo más larga y exige conocer los nombres de cuatro lemas; la otra se escribe sin pensar. Cuál conviene depende de para qué quieras la prueba, como se discutió en la sección 21.7.
