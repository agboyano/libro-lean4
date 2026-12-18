# Soluciones del capítulo 18

Soluciones de los ejercicios de [La igualdad](18-igualdad.md). El código está en `codigo/Cap18_Soluciones.lean`, comprobado con la toolchain `leanprover/lean4:v4.36.0`. El archivo empieza con las definiciones del capítulo que las plantillas repiten: dentro de `namespace Dep`, `Vec` con `toList` y `cast`, y el vector `abc`; fuera, los teoremas `zero_add`, `succ_add` y `add_comm`. Todas las pruebas son términos.

## Ejercicio 18.1

```lean
def twice (f : Nat → Nat) (n : Nat) : Nat := f (f n)

example : twice (· + 3) 4 = 10 := rfl

example (f : Nat → Nat) : twice f = fun n => f (f n) := rfl

example (n : Nat) : n + 2 = (n + 1) + 1 := rfl

example (xs : List Nat) : ([] ++ xs).length = xs.length := rfl

example (p : Nat × Nat) : (p.1, p.2).1 = p.1 := rfl

example (h1 h2 : 2 + 2 = 4) : h1 = h2 := rfl

example (s : Unit → Nat) : (fun u => s u) = s := rfl
```

Salen siete:

1. `twice (· + 3) 4 = 10`: δ para desplegar `twice`, β dos veces para aplicar `(· + 3)`, y los δ y ι de la suma.
2. `twice f = fun n => f (f n)`: δ despliega `twice` y deja `fun f n => f (f n)` aplicada a `f`; un β la convierte en el lado derecho. Si prefieres verlo al revés, la η iguala `twice f` con `fun n => twice f n`.
3. `n + 2 = (n + 1) + 1`: ι. El segundo sumando, `2`, empieza por un constructor, y la suma avanza dos pasos sin saber nada de `n`.
4. `([] ++ xs).length = xs.length`: ι. `++` examina su primera lista, que es `[]`.
5. `(p.1, p.2).1 = p.1`: ι, la proyección de un par construido a la vista. No hace falta η: no se pide que el par sea `p`, solo su primera componente.
6. `h1 = h2`: irrelevancia de pruebas.
7. `(fun u => s u) = s`: η de funciones.

No salen tres:

```lean
example (n : Nat) : 2 + n = (1 + n) + 1 := rfl

example (xs : List Nat) : (xs ++ []).length = xs.length := rfl

example (b : Bool) : (if b then 1 else 1) = 1 := rfl
```

En las dos primeras, la función examina el argumento que es una variable (el segundo de la suma, el primero de `++`) y el cálculo se detiene. La tercera es la más instructiva: las dos ramas dan `1`, y aun así el `if` no se reduce, porque para elegir rama hay que saber cuál de los dos constructores es `b`. El kernel calcula; no razona «da igual cuál sea». Las tres son demostrables: la primera y la segunda por recursión (son variantes del ejercicio 18.4), la tercera por casos sobre `b`, con `rfl` en cada uno.

## Ejercicio 18.2

```lean
example (a b : Nat) (h : a = b) (ha : a * 2 = 10) : b * 2 = 10 := h ▸ ha

example (a b : Nat) (h : a = b) (ha : a * 2 = 10) : b * 2 = 10 :=
  Eq.subst (motive := fun x => x * 2 = 10) h ha

example (xs ys : List Nat) (h : xs = ys) (hx : xs.length = 3) : ys.length = 3 := h ▸ hx

example (xs ys : List Nat) (h : xs = ys) (hx : xs.length = 3) : ys.length = 3 :=
  Eq.subst (motive := fun l => l.length = 3) h hx

example (p q : Nat → Prop) (a b : Nat) (h : a = b) (hp : p a) (hq : q b) : p b ∧ q a :=
  ⟨h ▸ hp, h ▸ hq⟩

example (p q : Nat → Prop) (a b : Nat) (h : a = b) (hp : p a) (hq : q b) : p b ∧ q a :=
  ⟨Eq.subst (motive := p) h hp, Eq.subst (motive := q) h.symm hq⟩

example (f : Nat → Nat) (a : Nat) (h : f a = a) : f (f a) = a := h.symm ▸ h

example (f : Nat → Nat) (a : Nat) (h : f a = a) : f (f a) = a :=
  Eq.subst (motive := fun x => f x = a) h.symm h
```

En el tercero, las dos componentes usan la misma `h` en sentidos opuestos: `hp` viaja de `a` a `b` y `hq` de `b` a `a`. `▸` lo resuelve solo; con `Eq.subst` hay que escribir `h.symm` en la segunda.

El cuarto tiene su gracia: la igualdad `h` se usa para reescribirse a sí misma. Queremos `f (f a) = a` y tenemos `h : f a = a`. El predicado es `fun x => f x = a`: para `a` se cumple, por `h`, y hay que llevarlo a `f a`. Eso es sustituir `a` por `f a`, es decir, usar `h` al revés: `h.symm : a = f a`.

## Ejercicio 18.3

```lean
theorem eq_trans_left {α : Type} {a b c : α} (h1 : a = c) (h2 : b = c) : a = b :=
  h2 ▸ h1

theorem congr_fun {α β : Type} {f g : α → β} (h : f = g) (a : α) : f a = g a :=
  h ▸ rfl

theorem congr_two {α β γ : Type} (f : α → β → γ) {a a' : α} {b b' : β}
    (h1 : a = a') (h2 : b = b') : f a b = f a' b' :=
  h1 ▸ h2 ▸ rfl
```

Con el `motive` a la vista se entiende qué hace cada `▸`:

```lean
example {α : Type} {a b c : α} (h1 : a = c) (h2 : b = c) : a = b :=
  Eq.subst (motive := fun x => a = x) (Eq.subst (motive := fun x => x = b) h2 rfl) h1

example {α β : Type} {f g : α → β} (h : f = g) (a : α) : f a = g a :=
  Eq.subst (motive := fun k => f a = k a) h rfl

example {α β γ : Type} (f : α → β → γ) {a a' : α} {b b' : β}
    (h1 : a = a') (h2 : b = b') : f a b = f a' b' :=
  Eq.subst (motive := fun x => f a b = f x b') h1
    (Eq.subst (motive := fun y => f a b = f a y) h2 rfl)
```

En `eq_trans_left` hay que ir de `c` a `b` con una igualdad que va de `b` a `c`. La versión explícita primero le da la vuelta a `h2` (el `Eq.subst` interior es la prueba de simetría de la sección 18.5) y después sustituye. En `congr_fun`, lo que se sustituye es una función: el predicado `fun k => f a = k a` habla de funciones, y nada lo impide, porque `Eq.subst` vale para cualquier tipo. `congr_two` son dos sustituciones encadenadas, una por argumento.

## Ejercicio 18.4

```lean
theorem one_add : ∀ n : Nat, 1 + n = n + 1
  | 0 => rfl
  | n + 1 => congrArg (· + 1) (one_add n)

theorem zero_mul : ∀ n : Nat, 0 * n = 0
  | 0 => rfl
  | n + 1 => zero_mul n

theorem append_nil {α : Type} : ∀ xs : List α, xs ++ [] = xs
  | [] => rfl
  | x :: xs => congrArg (x :: ·) (append_nil xs)

theorem map_id {α : Type} : ∀ xs : List α, xs.map (fun x => x) = xs
  | [] => rfl
  | x :: xs => congrArg (x :: ·) (map_id xs)
```

El patrón es siempre el de `zero_add`: en la alternativa recursiva, la función da un paso de cálculo y deja a la vista la expresión del enunciado para el argumento menor, envuelta en algo. `congrArg` aplica ese envoltorio a la llamada recursiva. En `one_add`, el envoltorio es `(· + 1)`: hay que probar `1 + (n + 1) = (n + 1) + 1`, y el lado izquierdo es `(1 + n) + 1`. En las dos de listas es `(x :: ·)`, «poner `x` delante»: `(x :: xs) ++ []` es `x :: (xs ++ [])`.

La excepción es `zero_mul`. La multiplicación también hace recursión en su segundo argumento, con las ecuaciones `n * 0 = 0` y `n * (m + 1) = n * m + n`. Hay que probar `0 * (n + 1) = 0`. El lado izquierdo es, calculando, `0 * n + 0`, y este, por la primera ecuación de la suma, `0 * n`. Lo pedido es entonces, por definición, `0 * n = 0`: el enunciado para `n`, sin envoltorio. La llamada recursiva es directamente la prueba, y el kernel pone la conversión.

## Ejercicio 18.5

```lean
def IsTrue : Bool → Prop
  | true => True
  | false => False

theorem true_not_false : true ≠ false :=
  fun h => Eq.subst (motive := IsTrue) h trivial

theorem cons_ne_nil {α : Type} (x : α) (xs : List α) : x :: xs ≠ [] :=
  fun h => nomatch h

theorem ne_of_apply {α β : Type} (f : α → β) {a b : α} (h : f a ≠ f b) : a ≠ b :=
  fun hab => h (congrArg f hab)

def headOr {α : Type} (d : α) : List α → α
  | [] => d
  | x :: _ => x

theorem cons_inj_head {α : Type} {x y : α} {xs ys : List α}
    (h : x :: xs = y :: ys) : x = y :=
  congrArg (headOr x) h
```

`IsTrue` separa los dos booleanos como `AtZero` separaba el cero de los sucesores. (El nombre `true_ne_false` ya está ocupado en la biblioteca por otro teorema, `¬True = False`, sobre proposiciones; por eso el del ejercicio se llama de otro modo. Para booleanos la biblioteca tiene `Bool.false_ne_true`.)

`ne_of_apply` es el contrarrecíproco de la congruencia: `congrArg f` dice que iguales van a iguales, luego si las imágenes son distintas, los originales lo eran. Es la forma general del argumento del discriminador: en `zero_ne_one`, la «función que separa» era el predicado `AtZero`.

En `cons_inj_head`, `congrArg (headOr x) h` prueba `headOr x (x :: xs) = headOr x (y :: ys)`, y los dos lados se calculan: `x = y`. El valor de reserva no se usa nunca, pero la función tiene que ser total; cualquier habitante de `α` sirve, y el único que tenemos a mano es `x`.

## Ejercicio 18.6

```lean
theorem add_assoc : ∀ a b c : Nat, (a + b) + c = a + (b + c)
  | _, _, 0 => rfl
  | a, b, c + 1 => congrArg (· + 1) (add_assoc a b c)

theorem add_left_comm (a b c : Nat) : a + (b + c) = b + (a + c) :=
  calc a + (b + c)
      = (a + b) + c := (add_assoc a b c).symm
    _ = (b + a) + c := congrArg (· + c) (add_comm a b)
    _ = b + (a + c) := add_assoc b a c

theorem length_append {α : Type} :
    ∀ xs ys : List α, (xs ++ ys).length = xs.length + ys.length
  | [], ys => (zero_add ys.length).symm
  | x :: xs, ys =>
    calc ((x :: xs) ++ ys).length
        = (xs ++ ys).length + 1 := rfl
      _ = (xs.length + ys.length) + 1 := congrArg (· + 1) (length_append xs ys)
      _ = (xs.length + 1) + ys.length := (succ_add xs.length ys.length).symm
```

`add_assoc` hace recursión sobre `c` porque es el argumento que las sumas exteriores examinan: con `c + 1`, los dos lados sacan un `+ 1` fuera y queda el enunciado para `c`.

`add_left_comm` no necesita recursión: es álgebra con teoremas ya probados. En el segundo paso, `congrArg (· + c)` dice dónde se aplica la conmutatividad: dentro del primer sumando.

`length_append` tiene exactamente la forma de `add_comm`. En el caso base hay que probar `([] ++ ys).length = [].length + ys.length`, que calculando es `ys.length = 0 + ys.length`: otra vez `zero_add` al revés. El paso recursivo termina con `succ_add`, porque `(x :: xs).length` es `xs.length + 1` y ese `+ 1` queda en el primer sumando. Que una propiedad de las listas acabe dependiendo de dos lemas sobre la suma no es casualidad: `length` convierte `++` en `+`, y la recursión de `++` va por el primer argumento mientras que la de `+` va por el segundo.

## Ejercicio 18.7

```lean
inductive Light where
  | red | amber | green
  deriving BEq

theorem light_beq_refl : ∀ l : Light, (l == l) = true
  | .red => rfl
  | .amber => rfl
  | .green => rfl
```

Una tabla de tres filas, como `next_three` en la sección 16.5.

Para `Nat`, el intento sin recursión:

```lean
example : ∀ n : Nat, (n == n) = true := fun _ => rfl
```

```text
Pruebas.lean:1:49: error: Type mismatch
  rfl
has type
  ?m.6 = ?m.6
but is expected to have type
  (x✝ == x✝) = true
```

(`x✝` es el nombre que Lean pone al argumento que hemos dejado sin nombre.) El `==` de `Nat` es una función recursiva que compara los dos números constructor a constructor. Con una variable no puede empezar. Es el mismo atasco que el de `0 + n`, y tiene el mismo remedio:

```lean
theorem beq_refl : ∀ n : Nat, (n == n) = true
  | 0 => rfl
  | n + 1 => beq_refl n
```

Como en `zero_mul`, la alternativa recursiva es solo la llamada: `(n + 1 == n + 1)` se reduce, por definición, a `(n == n)`.

```lean
inductive Parity where
  | even | odd | alsoEven

instance : BEq Parity where
  beq
    | .odd, .odd => true
    | .odd, _ => false
    | _, .odd => false
    | _, _ => true

theorem parity_beq : (Parity.even == Parity.alsoEven) = true :=
  rfl

theorem parity_ne : Parity.even ≠ Parity.alsoEven :=
  fun h => nomatch h
```

Esta instancia compara «por paridad»: es reflexiva y simétrica, incluso transitiva, y no es la igualdad, porque identifica `even` con `alsoEven`. Es una relación de equivalencia más gruesa que `=`. Una instancia así es legítima y a veces útil (comparar cadenas sin distinguir mayúsculas, por ejemplo); lo que no puede tener es un certificado `LawfulBEq`. Cualquier teorema que quieras demostrar sobre código que la use tendrá que hablar de `==`, no de `=`.

Sobre `NaN`:

```lean
#eval [0.0 / 0.0].contains (0.0 / 0.0 : Float)    -- false
```

La lista contiene a `NaN` y `contains` responde que no, porque pregunta con `==`, y `NaN == NaN` es `false`. En cambio `(0.0 / 0.0 : Float) ≠ 0.0 / 0.0` no es demostrable: sería una función que convierte una prueba de `x = x` en una de `False`, y `rfl` es una prueba de `x = x`. Tendríamos un habitante de `False`. Ningún valor es distinto de sí mismo, tampoco `NaN`.

## Ejercicio 18.8

```lean
def Vec.append {α : Type} {n m : Nat} : Vec α n → Vec α m → Vec α (n + m)
  | .nil, w => Vec.cast (zero_add _).symm w
  | .cons x v, w => Vec.cast (succ_add _ _).symm (.cons x (v.append w))

#eval (abc.append abc).toList    -- ['a', 'b', 'c', 'a', 'b', 'c']
```

En la primera alternativa, `n` es `0`. Lo natural es devolver `w`, que es un `Vec α m`, y se pide un `Vec α (0 + m)`. La igualdad que hace falta es `m = 0 + m`: `zero_add m` al revés. Era el primero de los dos errores del ejercicio 16.8.

En la segunda, `n` es `k + 1`. La llamada recursiva da un `Vec α (k + m)`, y `cons` le añade un elemento: `Vec α ((k + m) + 1)`. Se pide un `Vec α ((k + 1) + m)`. La igualdad es `(k + m) + 1 = (k + 1) + m`: `succ_add k m` al revés. Era el segundo error.

Los guiones bajos dejan que Lean deduzca `m` y `k` del tipo que `Vec.cast` debe producir. Con `Vec.cast` el sentido de la conversión está en su firma, y no hay que confiar en que `▸` lo adivine.

La pregunta 3 del ejercicio 16.8, «¿qué habría que demostrar para que la segunda firma fuera aceptable?», tiene ahora respuesta completa: esos dos teoremas, y además *usarlos* en el término. Demostrar que `0 + m = m` no cambia lo que el kernel calcula, y por eso la versión sin `Vec.cast` sigue sin compilar. Lo que cambia es que hay una prueba que poner donde el cálculo no llega.

Al ejecutar, las dos funciones hacen lo mismo. Al *razonar* sobre ellas, no: la versión del ejercicio 16.8 se despliega con `rfl`, y la de aquí tiene conversiones atravesadas en cada paso que estorban en las pruebas. Por eso, cuando se puede, se prefiere elegir la firma que hace coincidir los tipos por definición, como hizo aquel ejercicio. Es una lección práctica sobre los tipos dependientes: la igualdad proposicional siempre saca del apuro, y casi siempre compensa organizar las definiciones para no necesitarla.

## Ejercicio 18.9

```lean
def LeibnizEq {α : Type} (a b : α) : Prop := ∀ p : α → Prop, p a → p b

theorem leibniz_iff_eq {α : Type} (a b : α) : LeibnizEq a b ↔ a = b :=
  ⟨fun h => h (fun x => a = x) rfl, fun h _ ha => h ▸ ha⟩
```

De izquierda a derecha: `h` vale para todo predicado, y se instancia en «ser igual a `a`», `fun x => a = x`. Para `a` se cumple por `rfl`, luego para `b` también: `a = b`. Es la misma elección de predicado con la que la sección 18.5 demostró la transitividad.

De derecha a izquierda: dado un predicado y una prueba `ha : p a`, la sustitución da `p b`. `LeibnizEq a b` es, literalmente, el tipo de `Eq.subst` con la igualdad ya aplicada.

¿En qué es más fuerte `Eq`? Como proposiciones son equivalentes, de modo que para *demostrar* da igual cuál se tenga. La diferencia aparece al *calcular*. `LeibnizEq a b` solo cuantifica sobre predicados `α → Prop`: sabe transportar pruebas y nada más. Para convertir un `Vec α n` en un `Vec α m` hace falta sustituir en una familia `Nat → Type`, y eso `LeibnizEq n m` no lo ofrece. `Eq` sí, porque es un tipo inductivo con eliminación hacia `Type` (la eliminación de singleton). Se puede pasar de `LeibnizEq n m` a `n = m`, como acabamos de ver, y entonces usar `Vec.cast`; el camino existe, pero pasa por `Eq`. Es otra cara de algo que el capítulo 17 enseñó con `∃` y `Subtype`: dos enunciados pueden ser lógicamente equivalentes y diferir en lo que permiten hacer a un programa.
