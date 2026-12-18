# Soluciones del capítulo 24

Soluciones de los ejercicios de [Especificar y verificar funciones](24-verificacion.md). El código está en `codigo/Cap24_Soluciones.lean`, comprobado con la toolchain `leanprover/lean4:v4.36.0`; el archivo importa `Cap24`.

## Ejercicio 24.1

```lean
example : Sorted [3, 3, 7] := .cons (by decide) (.cons (by decide) (.single 7))
```

Dos comparaciones, `3 ≤ 3` y `3 ≤ 7`, y la regla `single` para el último elemento.

```lean
example : Perm [1, 2, 3] [2, 3, 1] :=
  .trans (.swap 1 2 [3]) (.cons 2 (.swap 1 3 []))
```

De `[1, 2, 3]` a `[2, 1, 3]` intercambiando los dos primeros, y de ahí a `[2, 3, 1]` intercambiando el `1` y el `3` debajo del `2`. El `1` va avanzando hacia el final, un vecino cada vez. Hay otras derivaciones; todas prueban la misma proposición.

```lean
example : ¬ Sorted [1, 3, 2] := by
  intro h
  cases h with
  | cons _ tail =>
    cases tail with
    | cons h _ => omega
```

La primera inversión da `1 ≤ 3`, que es cierto, y una derivación para la cola:

```text
case cons
h✝ : 1 ≤ 3
tail : Sorted [3, 2]
⊢ False
```

La segunda da la comparación imposible:

```text
case cons.cons
h✝ : 1 ≤ 3
h : 3 ≤ 2
tail✝ : Sorted [2]
⊢ False
```

## Ejercicio 24.2

```lean
theorem eval_mkSub' (env : Env) (a b : Expr) : eval env (mkSub' a b) = eval env (.sub a b) := by
  fun_cases mkSub' a b with
  | case1 x y => rfl
  | case2 a ha =>
    rw [eval, eval]
    cases eval env a with
    | error err => rfl
    | ok x => simp [bind, Except.bind, pure, Except.pure]
  | case3 a y ha hy => rfl
  | case4 a b h₁ h₂ => rfl
```

Cuatro casos: dos constantes, un cero a la derecha, otra constante a la derecha, y el resto. Solo el segundo tiene contenido:

```text
case case2
env : Env
a : Expr
ha : ∀ (x : Int), a = Expr.num x → False
⊢ eval env a = eval env (a.sub (Expr.num 0))
```

Como en `eval_mkAdd`: se despliega `eval`, se pregunta qué da `eval env a`; si es un error, los dos lados son ese error, y si es `x`, queda `x - 0 = x`, que cierra `simp`. La regla es correcta porque no descarta ninguna subexpresión: `a` se sigue evaluando, y si falla, falla igual.

La otra regla sí descarta:

```lean
theorem sub_self_wrong :
    eval Env.empty (.num 0) ≠ eval Env.empty (.sub (.var "x") (.var "x")) := by
  intro h
  cases h
```

`x - x` con `x` sin valor da `Except.error (.unboundVar "x")`, y `0` da `Except.ok 0`. La supuesta igualdad no sobrevive a la inversión. Es el mismo fenómeno que con `e * 0`: una identidad algebraica que deja de valer cuando evaluar puede fallar. La regla general es que una simplificación puede precalcular, pero no eliminar una subexpresión que podría dar un error, ni cambiar el orden en que se evalúan dos que podrían darlo.

## Ejercicio 24.3

```lean
theorem evalOrZero_of_bigStep {env : Env} {e : Expr} {v : Int} (h : BigStep env e v) :
    evalOrZero env e = v := by
  induction h with
  | num n => rfl
  | var name v h =>
    rw [evalOrZero, h]
    rfl
  | add ha hb iha ihb => rw [evalOrZero, iha, ihb]
  | sub ha hb iha ihb => rw [evalOrZero, iha, ihb]
  | mul ha hb iha ihb => rw [evalOrZero, iha, ihb]
  | div ha hb hy iha ihb => rw [evalOrZero, iha, ihb]
```

Inducción sobre la derivación. `evalOrZero` no tiene `Except` ni `do`, así que cada caso es desplegar y reescribir con las hipótesis:

```text
case add
env : Env
e : Expr
v : Int
a✝ b✝ : Expr
x✝ y✝ : Int
ha : BigStep env a✝ x✝
hb : BigStep env b✝ y✝
iha : evalOrZero env a✝ = x✝
ihb : evalOrZero env b✝ = y✝
⊢ evalOrZero env (a✝.add b✝) = x✝ + y✝
```

En el caso `var`, tras desplegar y usar la premisa de la regla:

```text
case var
env : Env
e : Expr
v✝ : Int
name : String
v : Int
h : env name = some v
⊢ (some v).getD 0 = v
```

que es un cálculo. El caso `div` no necesita `hy`: `evalOrZero` divide sin comprobar nada, y cuando el divisor no es cero coincide con `eval`.

```lean
theorem eval_refines {env : Env} {e : Expr} {v : Int} (h : eval env e = .ok v) :
    evalOrZero env e = v :=
  evalOrZero_of_bigStep (bigStep_of_eval h)
```

Aquí se ve para qué sirve tener la semántica relacional. Demostrar `eval_refines` directamente obligaría a repetir el análisis de `bigStep_of_eval`: inducción sobre la expresión, casos sobre los resultados parciales, inversión de los errores. Ese trabajo ya está hecho una vez, en el teorema que convierte un resultado de `eval` en una derivación, y la derivación es un objeto sobre el que la inducción es directa. El enunciado no dice nada cuando `eval` da un error: en ese caso `evalOrZero` devuelve algún número, y no hay nada que comparar.

## Ejercicio 24.4

```lean
theorem Perm.symm {l₁ l₂ : List Nat} (h : Perm l₁ l₂) : Perm l₂ l₁ := by
  induction h with
  | nil => exact .nil
  | cons x _ ih => exact .cons x ih
  | swap x y l => exact .swap y x l
  | trans _ _ ih₁ ih₂ => exact .trans ih₂ ih₁
```

Cada regla tiene su simétrica. La de `swap` es otro `swap` con los elementos en el otro orden:

```text
case swap
l₁ l₂ : List Nat
x y : Nat
l : List Nat
⊢ Perm (y :: x :: l) (x :: y :: l)
```

Y la de `trans` es `trans` con las dos mitades, ya invertidas por las hipótesis de inducción, en el orden contrario:

```text
case trans
l₁ l₂ l₁✝ l₂✝ l₃✝ : List Nat
h₁✝ : Perm l₁✝ l₂✝
h₂✝ : Perm l₂✝ l₃✝
ih₁ : Perm l₂✝ l₁✝
ih₂ : Perm l₃✝ l₂✝
⊢ Perm l₃✝ l₁✝
```

Con `Perm.refl`, `Perm.symm` y la regla `trans`, `Perm` es una relación de equivalencia.

```lean
theorem insertionSort_length (l : List Nat) : (insertionSort l).length = l.length := by
  rw [(insertionSort_perm l).length_eq]
```

`insertionSort_perm l : Perm l (insertionSort l)`, y `Perm.length_eq` lo convierte en `l.length = (insertionSort l).length`. Reescribiendo con esa igualdad, los dos lados de la meta coinciden. No hace falta ninguna inducción nueva: la longitud es una consecuencia de la especificación.

## Ejercicio 24.5

```lean
theorem Sorted.tail {x : Nat} {l : List Nat} (h : Sorted (x :: l)) : Sorted l := by
  cases h with
  | single => exact .nil
  | cons _ tail => exact tail
```

Inversión. `Sorted (x :: l)` no puede venir de `nil`. Si viene de `single`, `l` es `[]`. Si viene de `cons`, la segunda premisa es justo `Sorted l`.

```lean
def SortedList.tail (s : SortedList) : SortedList :=
  match s with
  | ⟨[], _⟩ => .empty
  | ⟨_ :: l, h⟩ => ⟨l, h.tail⟩

#eval (SortedList.ofList [3, 1, 2]).tail.val    -- [2, 3]
```

El patrón `⟨_ :: l, h⟩` descompone el subtipo en la lista y su prueba, y en esa rama `h : Sorted (_ :: l)`. Es el estilo intrínseco: la función no puede devolver la cola sin justificar que sigue ordenada, y el lema es lo que se lo permite.

## Ejercicio 24.6

Una lista de ceros de la misma longitud:

```lean
def zeros : Nat → List Nat
  | 0 => []
  | n + 1 => 0 :: zeros n

theorem zeros_length (n : Nat) : (zeros n).length = n := by
  induction n with
  | zero => rfl
  | succ k ih => simp [zeros, ih]

theorem zeros_sorted (n : Nat) : Sorted (zeros n) := by
  induction n with
  | zero => exact .nil
  | succ k ih =>
    cases k with
    | zero => exact .single 0
    | succ j => exact .cons (Nat.le_refl 0) ih

def fakeSort (l : List Nat) : List Nat := zeros l.length

theorem fakeSort_spec (l : List Nat) :
    (fakeSort l).length = l.length ∧ Sorted (fakeSort l) :=
  ⟨zeros_length l.length, zeros_sorted l.length⟩

#eval fakeSort [3, 1, 2]    -- [0, 0, 0]
```

En `zeros_sorted` hay que distinguir si la lista tiene uno o más elementos, porque `Sorted` tiene una regla para cada situación:

```text
case succ.succ
j : Nat
ih : Sorted (zeros (j + 1))
⊢ Sorted (zeros (j + 1 + 1))
```

`zeros (j + 1 + 1)` se calcula a `0 :: 0 :: zeros j`, y la regla `cons` pide `0 ≤ 0` y la hipótesis.

`fakeSort` cumple la especificación propuesta y devuelve `[0, 0, 0]`. Añadir la longitud a `Sorted` descarta `badSort`, pero no dice nada de *qué* elementos hay.

Sobre `insertionSort_length`: es un teorema verdadero y útil, y es una especificación parcial. Demostrarlo no habría sido demostrar que `insertionSort` ordena. Es lo que ocurre con casi todas las propiedades sueltas que se le ocurren a uno sobre un programa (la longitud, que el resultado esté ordenado, que el primer elemento sea el mínimo): cada una es cierta y ninguna basta. La pregunta que hay que hacerse ante una lista de propiedades es si juntas determinan el resultado. `Sorted` y `Perm` juntas, sí.

## Ejercicio 24.7

El lema: insertar un elemento que ya es menor o igual que el primero lo pone delante.

```lean
theorem insert_of_sorted {x : Nat} {l : List Nat} (h : Sorted (x :: l)) :
    insert x l = x :: l := by
  cases h with
  | single => rfl
  | cons hxy _ => simp [insert, hxy]
```

Por inversión de `Sorted (x :: l)`. Si `l` es vacía, `insert x []` se calcula a `[x]`. Si `l` es `y :: rest` con `hxy : x ≤ y`, el `if` de `insert` toma la primera rama.

```lean
theorem insertionSort_of_sorted {l : List Nat} (h : Sorted l) : insertionSort l = l := by
  induction h with
  | nil => rfl
  | single x => rfl
  | @cons x y rest hxy tail ih =>
    rw [insertionSort, ih]
    exact insert_of_sorted (.cons hxy tail)
```

Inducción sobre la derivación de `Sorted l`. En el caso `cons`:

```text
case cons
l : List Nat
x y : Nat
rest : List Nat
hxy : x ≤ y
tail : Sorted (y :: rest)
ih : insertionSort (y :: rest) = y :: rest
⊢ insertionSort (x :: y :: rest) = x :: y :: rest
```

Desplegando un paso y usando la hipótesis de inducción:

```text
case cons
l : List Nat
x y : Nat
rest : List Nat
hxy : x ≤ y
tail : Sorted (y :: rest)
ih : insertionSort (y :: rest) = y :: rest
⊢ insert x (y :: rest) = x :: y :: rest
```

que es el lema, aplicado a la derivación de `Sorted (x :: y :: rest)` reconstruida con `hxy` y `tail`.

```lean
theorem insertionSort_idempotent (l : List Nat) :
    insertionSort (insertionSort l) = insertionSort l :=
  insertionSort_of_sorted (insertionSort_sorted l)
```

La idempotencia no necesita inducción propia: `insertionSort l` está ordenada, por el teorema del capítulo, y ordenar una lista ordenada la deja igual. Los teoremas ya demostrados son piezas para los siguientes.

## Ejercicio 24.8

La inducción directa falla porque los índices de `h` no son variables:

```text
Star (MStep env) (code, stack) ([], final)
```

`induction h` responde con el error de la sección 23.3, `Index in target's type is not a variable`, señalando `(code, stack)`. La salida es enunciar el resultado para configuraciones cualesquiera. ¿Qué se puede decir de `c₁` y `c₂` si la máquina llega de una a otra? Que lo que `run` haga desde `c₂`, lo hace también desde `c₁`:

```lean
theorem run_of_star_aux {env : Env} {c₁ c₂ : List Instr × List Int}
    (h : Star (MStep env) c₁ c₂) {final : List Int}
    (h₂ : run env c₂.1 c₂.2 = .ok final) : run env c₁.1 c₁.2 = .ok final := by
  induction h with
  | refl => exact h₂
  | step hstep rest ih =>
    cases hstep with
    | intro hs =>
      rw [run, hs]
      exact ih h₂
```

Ahora los índices son las variables `c₁` y `c₂`, y la inducción sobre la cadena funciona. En el caso `step`:

```text
case step
env : Env
c₁ c₂ : List Instr × List Int
final : List Int
a✝ b✝ c✝ : List Instr × List Int
hstep : MStep env a✝ b✝
rest : Star (MStep env) b✝ c✝
ih : run env c✝.fst c✝.snd = Except.ok final → run env b✝.fst b✝.snd = Except.ok final
h₂ : run env c✝.fst c✝.snd = Except.ok final
⊢ run env a✝.fst a✝.snd = Except.ok final
```

La cadena empieza con un paso de `a✝` a `b✝`. La inversión de `hstep` dice cómo son esas configuraciones: `a✝` es `(instr :: rest, stack)`, `b✝` es `(rest, next)`, y `step env instr stack = .ok next`. Con eso, `rw [run, hs]` despliega `run` sobre `instr :: rest` y sustituye el resultado del paso:

```text
⊢ (do
      let next ← Except.ok next✝
      run env rest✝ next) =
    Except.ok final
```

(Solo la meta.) El bloque `do` se calcula a `run env rest✝ next✝`, que es lo que da la hipótesis de inducción.

El teorema pedido es el caso particular en el que `c₂` es `([], final)`, donde `run` devuelve la pila sin hacer nada:

```lean
theorem run_of_star {env : Env} {code : List Instr} {stack final : List Int}
    (h : Star (MStep env) (code, stack) ([], final)) : run env code stack = .ok final :=
  run_of_star_aux h rfl
```

Es la tercera vez en dos capítulos que un enunciado particular solo se deja demostrar a través de uno más general: `revAcc`, la pila de `compile_correct`, y este. Aquí la razón no es que la hipótesis de inducción sea débil, sino que la táctica no sabe hacer inducción con índices que no sean variables; pero el remedio es el mismo.

```lean
#print axioms run_of_star
-- 'Evaluator.run_of_star' depends on axioms: [propext]
```
