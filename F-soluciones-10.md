# Soluciones del capítulo 10

Soluciones de los ejercicios de [Polimorfismo y funciones de orden superior](10-polimorfismo.md). El código está en `codigo/Cap10_Soluciones.lean`, comprobado con la toolchain `leanprover/lean4:v4.36.0`. Casi todos los ejercicios admiten varias soluciones correctas; si la tuya da los mismos resultados y Lean la acepta sin avisos, es buena.

## Ejercicio 10.1

```lean
def swapArgs {α β γ : Type} (f : α → β → γ) : β → α → γ :=
  fun b a => f a b

def constant {α β : Type} : α → β → α :=
  fun a _ => a

def pairWith {α β : Type} (f : α → β) (x : α) : α × β :=
  (x, f x)

#eval swapArgs Nat.sub 3 10               -- 7
#eval swapArgs String.append "b" "a"      -- "ab"
#eval constant 5 "ignorado"               -- 5
#eval pairWith String.length "hola"       -- ("hola", 4)
```

1. Las llaves agrupan las tres variables de tipo, y después van los argumentos explícitos:

```lean
#check @swapArgs
-- @swapArgs : {α β γ : Type} → (α → β → γ) → β → α → γ
```

2. Con la arroba, los dos tipos van primero, en el orden en que se declararon:

```lean
#eval @constant Nat String 5 "ignorado"   -- 5
```

3. El tipo de `constant`, `{α β : Type} → α → β → α`, tiene una sola función total: hay que devolver un `α`, y el único a mano es el primer argumento; con el `β` no se puede hacer nada. Es el enunciado $A \to B \to A$. El tipo `{α : Type} → α → α → α` tiene dos, la que devuelve el primer argumento y la que devuelve el segundo: son `pick_left` y `pick_right`, de la sección 1.4. Como allí, el argumento es informal; lo que Lean garantiza es que no hay atajos como `raise` con los que añadir una tercera.

## Ejercicio 10.2

```lean
def pred? : Nat → Option Nat
  | 0 => none
  | n + 1 => some n

def MyList.last? {α : Type} : MyList α → Option α
  | .nil => none
  | .cons head .nil => some head
  | .cons _ tail => tail.last?

def both {α β : Type} : Option α → Option β → Option (α × β)
  | some a, some b => some (a, b)
  | _, _ => none

def collatzSteps? : Nat → Nat → Option Nat
  | 0, _ => none
  | fuel + 1, n =>
    if n ≤ 1 then some 0
    else if n % 2 = 0 then (collatzSteps? fuel (n / 2)).map (· + 1)
    else (collatzSteps? fuel (3 * n + 1)).map (· + 1)
```

`pred?` es la alternativa honrada a la resta truncada: `0 - 1` vale `0` en `Nat`, y `pred? 0` dice que no hay anterior. En `MyList.last?`, la segunda alternativa usa un patrón anidado para reconocer la lista de un solo elemento; la tercera solo se alcanza cuando la cola no está vacía. En `collatzSteps?`, la llamada recursiva devuelve un `Option Nat`, y `Option.map (· + 1)` suma un paso si hubo resultado y deja el `none` como está si no lo hubo. Compara con `collatzFuel 50 27`, que devolvía un `50` imposible de distinguir de una respuesta verdadera.

## Ejercicio 10.3

```lean
def takeFirst {α : Type} : Nat → List α → List α
  | 0, _ => []
  | _, [] => []
  | n + 1, x :: xs => x :: takeFirst n xs

def pairUp {α β : Type} : List α → List β → List (α × β)
  | x :: xs, y :: ys => (x, y) :: pairUp xs ys
  | _, _ => []

def lookup (key : String) : List (String × Nat) → Option Nat
  | [] => none
  | (k, v) :: rest => if k == key then some v else lookup key rest
```

En `takeFirst` la llamada recursiva reduce a la vez el número y la lista; Lean se queda con cualquiera de los dos para justificar la terminación. En `lookup`, el patrón `(k, v) :: rest` desmonta de una vez la lista y el par que hay en su cabeza. Una lista de pares usada así se llama *lista de asociación*, y es la manera más sencilla de guardar, por ejemplo, los valores de unas variables.

## Ejercicio 10.4

```lean
def sumOfSquares (l : List Nat) : Nat :=
  (l.map (· ^ 2)).foldl (· + ·) 0

def countWhere {α : Type} (p : α → Bool) (l : List α) : Nat :=
  l.foldl (fun acc x => if p x then acc + 1 else acc) 0

def longest (l : List String) : Option String :=
  l.foldl
    (fun best w =>
      match best with
      | none => some w
      | some b => if w.length > b.length then some w else some b)
    none

def mapWithFold {α β : Type} (f : α → β) (l : List α) : List β :=
  l.foldr (fun x acc => f x :: acc) []
```

`countWhere` también se puede escribir `(l.filter p).length`. En `longest` el acumulador empieza en `none`, «todavía no he visto ninguna palabra», y por eso el resultado para la lista vacía es `none` sin tratarla aparte. La comparación estricta, `>`, hace que en caso de empate se conserve la primera.

Con `foldl`, `mapWithFold` devuelve la lista al revés, porque cada resultado se coloca delante de los anteriores:

```lean
#eval [1, 2, 3].foldl (fun acc x => (x + 1) :: acc) []    -- [4, 3, 2]
```

`foldr` reconstruye la lista en su orden porque sustituye cada `::` por la operación, sin cambiar la forma.

## Ejercicio 10.5

```lean
def Tree.map {α β : Type} (f : α → β) : Tree α → Tree β
  | .leaf => .leaf
  | .node left value right => .node (left.map f) (f value) (right.map f)

def Tree.toList {α : Type} : Tree α → List α
  | .leaf => []
  | .node left value right => left.toList ++ value :: right.toList

def Tree.insertBy {α : Type} (lt : α → α → Bool) (x : α) : Tree α → Tree α
  | .leaf => .node .leaf x .leaf
  | .node left value right =>
    if lt x value then .node (left.insertBy lt x) value right
    else .node left value (right.insertBy lt x)

def treeSortBy {α : Type} (lt : α → α → Bool) (l : List α) : List α :=
  (l.foldl (fun t x => Tree.insertBy lt x t) Tree.leaf).toList
```

`Tree.map` conserva la forma del árbol y cambia los valores, igual que `List.map` conserva la longitud. La idea de `map` no es exclusiva de las listas, y el capítulo 12 le pondrá nombre.

En `treeSortBy` hay un detalle de inferencia. Si escribes la función del `foldl` como `fun t x => t.insertBy lt x` y el valor inicial como `.leaf`, Lean protesta: al llegar a `t.insertBy` aún no sabe que `t` es un árbol, y la notación de punto necesita conocer el tipo. Con los nombres completos, `Tree.insertBy` y `Tree.leaf`, no hay nada que adivinar.

## Ejercicio 10.6

```lean
def letters : Array String := #["a", "b", "c"]

#eval letters[1]?               -- some "b"
#eval letters[3]?               -- none
#eval letters[3]?.getD "?"      -- "?"
#eval (letters.push "d")[3]!    -- "d"
#eval letters.size              -- 3
#eval letters[0]                -- "a"
```

La quinta respuesta es `3` y no `4`: el `push` de la línea anterior construyó otro array y no cambió `letters`. La última usa `a[i]` a secas, y Lean la acepta porque consigue demostrar por su cuenta que `0` es menor que el tamaño de `letters`, calculándolo; es el caso de `scores[1]` en la sección 10.5.

```lean
def sumAt (a : Array Nat) (indices : List Nat) : Nat :=
  indices.foldl (fun acc i => acc + a[i]?.getD 0) 0

def runningTotals (a : Array Nat) : Array Nat :=
  (a.foldl (fun (total, result) x => (total + x, result.push (total + x))) (0, #[])).2
```

En `sumAt`, `a[i]?.getD 0` convierte una posición que no existe en un `0`, que no altera la suma. En `runningTotals`, el acumulador es un par, y la función del `foldl` lo desmonta con un patrón en su primer argumento: `fun (total, result) x => …`. Al terminar, `.2` se queda con el array.

## Ejercicio 10.7

```lean
def isSorted : List Nat → Bool
  | [] => true
  | [_] => true
  | x :: y :: rest => x ≤ y && isSorted (y :: rest)

def count (x : Nat) (l : List Nat) : Nat :=
  (l.filter (· == x)).length

def sortsCorrectly (sort : List Nat → List Nat) (l : List Nat) : Bool :=
  let sorted := sort l
  isSorted sorted && sorted.length == l.length && l.all (fun x => count x l == count x sorted)
```

En `isSorted`, la llamada recursiva recibe `y :: rest`, que es la cola de la lista examinada, y la recursión es estructural. `sortsCorrectly` comprueba tres cosas: que el resultado está ordenado, que tiene la misma longitud, y que cada elemento de la entrada aparece las mismas veces en los dos. La segunda hace falta: sin ella, un resultado con elementos de más pasaría la prueba.

1. Cualquier lista que ya esté ordenada:

```lean
#eval sortsCorrectly (fun l => l) [1, 2, 3]                   -- true
```

2. Con una lista de listas y `List.all`:

```lean
def samples : List (List Nat) :=
  [[], [1], [2, 1], [3, 1, 2], [5, 5, 5], [9, 8, 7, 6, 5, 4, 3, 2, 1, 0]]

#eval samples.all (sortsCorrectly Sorting.insertionSort)      -- true
```

3. Has comprobado que `insertionSort` ordena bien seis listas. Sobre las demás, que son infinitas, no has demostrado nada: la identidad también pasaba la prueba con la lista del apartado 1. Falta un argumento que valga para toda lista, y antes de eso, decir con precisión qué significa «ordenada» y «los mismos elementos» en el lenguaje de Lean, y no con funciones que podrían estar mal escritas. Es el programa del capítulo 24.

## Ejercicio 10.8

```lean
namespace CurryHoward

def uncurry {α β γ : Type} (f : α → β → γ) : α × β → γ :=
  fun p => f p.1 p.2

def distribute {α β γ : Type} : α × (β ⊕ γ) → (α × β) ⊕ (α × γ)
  | (a, .inl b) => .inl (a, b)
  | (a, .inr c) => .inr (a, c)

def orElim {α β γ : Type} (f : α → γ) (g : β → γ) : α ⊕ β → γ
  | .inl a => f a
  | .inr b => g b

def fromImpossible {α : Type} : Impossible → α :=
  fun i => nomatch i

end CurryHoward
```

Los enunciados: `uncurry` demuestra $(A \to B \to C) \to (A \land B \to C)$, la otra mitad de la currificación. `distribute`, la distributividad $A \land (B \lor C) \to (A \land B) \lor (A \land C)$. `orElim` es la regla de eliminación de la disyunción, el razonamiento por casos: $(A \to C) \to (B \to C) \to (A \lor B \to C)$. `fromImpossible` es *ex falso quodlibet*, $\bot \to A$: el `absurd` de la Parte I, ahora genérico en el tipo del resultado.

Los cinco tipos:

- **(a)** `α ⊕ β → α` no tiene ninguna función genérica. Ante un valor `.inr b` hay que devolver un `α`, y solo se tiene un `β`. El enunciado sería $A \lor B \to A$, que es falso cuando $B$ es verdadera y $A$ no. Lean señala el caso que no se puede cubrir:

```text
Pruebas.lean:2:2: error: Missing cases:
(Sum.inr _)
```

- **(b)** `α × β → α ⊕ β` tiene dos, una por cada lado. Es $A \land B \to A \lor B$, que tiene dos demostraciones:

```lean
def toLeft {α β : Type} : α × β → α ⊕ β := fun p => .inl p.1
def toRight {α β : Type} : α × β → α ⊕ β := fun p => .inr p.2
```

- **(c)** `(α → β) → Option α → Option β` existe, y es `Option.map`. Tiene además una implementación inútil con el mismo tipo, la que devuelve siempre `none`.

```lean
def mapOption {α β : Type} (f : α → β) : Option α → Option β
  | none => none
  | some a => some (f a)
```

- **(d)** `List α → α` no existe: la lista vacía no tiene ningún elemento que devolver, y `α` podría ser un tipo sin habitantes. Lean lo dice con `Missing cases: []`. El enunciado no es una ley por la misma razón que `Option α → α` en la sección 10.7. Las versiones que sí existen son `List.head?`, que cambia el tipo del resultado, y una función que reciba un valor de reserva.
- **(e)** `α × β → α` es la primera proyección, $A \land B \to A$, y es la única:

```lean
def first {α β : Type} : α × β → α := fun p => p.1
```

En (c) se ve un límite de la lectura lógica que ya señaló el capítulo 1: que un tipo tenga habitantes dice que el enunciado es demostrable, pero no que cualquier habitante sea el programa que uno quería. El tipo de `Option.map` no impide devolver siempre `none`.
