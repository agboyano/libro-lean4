# Soluciones del capítulo 20

Soluciones de los ejercicios de [Reescritura y cálculo](20-reescritura-y-calculo.md). El código está en `codigo/Cap20_Soluciones.lean`, comprobado con la toolchain `leanprover/lean4:v4.36.0`. Casi todos los ejercicios admiten varias cadenas de reescritura correctas; si la tuya compila sin `sorry`, es una solución.

## Ejercicio 20.1

```lean
example (a b c : Nat) (h1 : a = b + 1) (h2 : c = a) : c + a = b + 1 + (b + 1) := by
  rw [h2]
  rw [h1]
```

Tras `rw [h2]`, la `c` de la meta pasa a ser `a`:

```text
a b c : Nat
h1 : a = b + 1
h2 : c = a
⊢ a + a = b + 1 + (b + 1)
```

Tras `rw [h1]`, las dos `a` pasan a ser `b + 1`. La meta queda `b + 1 + (b + 1) = b + 1 + (b + 1)`, el `rfl` de `rw` la cierra, y no hay más estado que mostrar. Fíjate en que `rw` ha puesto los paréntesis que hacían falta: sustituye subexpresiones, no texto.

```lean
example (a b c : Nat) (h1 : b = a) (h2 : b + c = 7) : c + a = 7 := by
  rw [h1] at h2
  rw [Nat.add_comm]
  exact h2
```

Tras `rw [h1] at h2`, cambia la hipótesis y no la meta:

```text
a b c : Nat
h1 : b = a
h2 : a + c = 7
⊢ c + a = 7
```

Tras `rw [Nat.add_comm]`, la única suma de la meta se da la vuelta:

```text
a b c : Nat
h1 : b = a
h2 : a + c = 7
⊢ a + c = 7
```

Aquí `rw` no cierra la meta: `a + c = 7` no es de las que salen por `rfl`. La cierra `exact h2`.

## Ejercicio 20.2

```lean
example (a b c : Nat) (h1 : a = b) (h2 : c = b) : a + c = b + b := by
  rw [h1, h2]
```

Para el segundo, reescribiendo la meta:

```lean
example (f : Nat → Nat) (a b : Nat) (h1 : a = b) (h2 : f b = 0) : f a = 0 := by
  rw [h1]
  exact h2
```

y reescribiendo la hipótesis, para lo que `h1` se usa al revés:

```lean
example (f : Nat → Nat) (a b : Nat) (h1 : a = b) (h2 : f b = 0) : f a = 0 := by
  rw [← h1] at h2
  exact h2
```

La primera razona hacia atrás (transforma lo que hay que probar hasta que coincide con lo que se sabe) y la segunda hacia delante. Las dos son correctas; se elige la que deje el guion más claro.

```lean
example (a b : Nat) (h : a + 0 = b) : b = a := by
  rw [Nat.add_zero] at h
  rw [h]
```

`Nat.add_zero` limpia la hipótesis, que queda `h : a = b`; después `rw [h]` deja `b = b`. Hay una alternativa más corta:

```lean
example (a b : Nat) (h : a + 0 = b) : b = a := by
  rw [← h]
  exact rfl
```

`rw [← h]` cambia `b` por `a + 0` y deja `a + 0 = a`. Es el caso de la sección 20.2: cierto por cálculo, pero el `rfl` de `rw` no lo intenta, y hay que pedirlo con `exact rfl`.

## Ejercicio 20.3

```lean
example (a b c : Nat) : a * (b + c) = c * a + b * a := by
  rw [Nat.mul_add]
  rw [Nat.add_comm]
  rw [Nat.mul_comm a c, Nat.mul_comm a b]
```

Tras distribuir:

```text
a b c : Nat
⊢ a * b + a * c = c * a + b * a
```

`rw [Nat.add_comm]` sin argumentos encaja con la primera suma, que es el lado izquierdo entero, y aquí es justo lo que se quiere:

```text
a b c : Nat
⊢ a * c + a * b = c * a + b * a
```

Para los productos sí hay que dar argumentos. `rw [Nat.mul_comm]` a secas reescribiría `a * c` como `c * a`, y un segundo `rw [Nat.mul_comm]` encontraría ese `c * a`, que ahora está en los dos lados, y cambiaría los dos: la meta quedaría `a * c + a * b = a * c + b * a`, tan lejos como antes.

```lean
example (a b c : Nat) : a + (b + c) = b + (a + c) := by
  rw [← Nat.add_assoc, Nat.add_comm a b, Nat.add_assoc]
```

Para conmutar `a` y `b` tienen que estar juntos en una suma. Se quitan los paréntesis (`a + b + c`), se conmuta (`b + a + c`) y se vuelven a poner (`b + (a + c)`). Este resultado está en el núcleo con el nombre `Nat.add_left_comm`.

```lean
example (a b : Nat) : (a + b) + (a + b) = 2 * a + 2 * b := by
  rw [← Nat.two_mul, Nat.mul_add]
```

`Nat.two_mul : 2 * n = n + n`, usado de derecha a izquierda, busca una suma de dos expresiones iguales; la primera que encuentra es `(a + b) + (a + b)`, y la convierte en `2 * (a + b)`. Distribuir termina.

## Ejercicio 20.4

**Primero.**

```lean
example (a b c : Nat) (h : a + b = c) : c = b + a := by
  rw [h]
```

```text
Pruebas.lean:2:6: error: Tactic `rewrite` failed: Did not find an occurrence of the pattern
  a + b
in the target expression
  c = b + a

a b c : Nat
h : a + b = c
⊢ c = b + a
```

El lado izquierdo de `h` es `a + b`, y en la meta hay `b + a`, que es otra expresión: `rw` no sabe que la suma conmuta si no se lo dices. El arreglo mínimo tiene dos pasos: usar `h` al revés para cambiar la `c`, y conmutar después.

```lean
example (a b c : Nat) (h : a + b = c) : c = b + a := by
  rw [← h, Nat.add_comm]
```

**Segundo.**

```lean
example (a b c : Nat) : a + b + c = c + (b + a) := by
  rw [Nat.add_comm, Nat.add_comm]
```

```text
Pruebas.lean:1:51: error: unsolved goals
a b c : Nat
⊢ a + b + c = c + (b + a)
```

La meta que queda es la inicial. El primer `rw [Nat.add_comm]` encaja con la suma de fuera del lado izquierdo y la convierte en `c + (a + b)`. El segundo vuelve a encajar con la suma de fuera, que ahora es `c + (a + b)`, y la devuelve a `a + b + c`. Dos conmutaciones del mismo sitio se anulan. La intención era conmutar una vez fuera y otra dentro, y la de dentro hay que señalarla:

```lean
example (a b c : Nat) : a + b + c = c + (b + a) := by
  rw [Nat.add_comm, Nat.add_comm a b]
```

**Tercero.**

```lean
example (a b c : Nat) (h : a = b) (h2 : b + 1 = c) : a + 1 = c := by
  rw [h] at h2
  exact h2
```

```text
Pruebas.lean:2:6: error: Tactic `rewrite` failed: Did not find an occurrence of the pattern
  a
in the target expression
  b + 1 = c

a b c : Nat
h : a = b
h2 : b + 1 = c
⊢ a + 1 = c
```

El mensaje llama *target expression* a `b + 1 = c`, que es `h2`: con `at`, el objetivo de la reescritura es la hipótesis. En `h2` no hay ninguna `a`. O se reescribe `h2` en el otro sentido, o se reescribe la meta:

```lean
example (a b c : Nat) (h : a = b) (h2 : b + 1 = c) : a + 1 = c := by
  rw [← h] at h2
  exact h2

example (a b c : Nat) (h : a = b) (h2 : b + 1 = c) : a + 1 = c := by
  rw [h]
  exact h2
```

## Ejercicio 20.5

```lean
example (a b c d : Nat) (h1 : a ≤ b) (h2 : c ≤ d) : a + c ≤ b + d := by
  calc a + c ≤ b + c := Nat.add_le_add_right h1 c
    _ ≤ b + d := Nat.add_le_add_left h2 b
```

Como en `add_le_add_both`, se cambia un sumando cada vez. La expresión intermedia, `b + c`, hay que inventarla: es la que tiene ya el primer cambio hecho y todavía no el segundo.

Para el segundo, «`≤` a partir de `<`» es `le_of_lt`:

```lean
#check @Nat.le_of_lt    -- @Nat.le_of_lt : ∀ {n m : Nat}, n < m → n ≤ m

example (a b c : Nat) (h1 : a < b) (h2 : b = c) : a ≤ c + 1 := by
  calc a ≤ b := Nat.le_of_lt h1
    _ = c := h2
    _ ≤ c + 1 := Nat.le_succ c
```

No vale empezar con `a < b := h1`: la cadena probaría `a < c + 1`, que no es la meta, y Lean la rechaza (`'calc' expression has type a < c + 1 but is expected to have type a ≤ c + 1`). La relación que resulta de un `calc` tiene que ser la del enunciado.

Sin `calc`:

```lean
example (a b c : Nat) (h1 : a < b) (h2 : b = c) : a ≤ c + 1 := by
  have h : a ≤ b := Nat.le_of_lt h1
  rw [h2] at h
  exact Nat.le_trans h (Nat.le_succ c)
```

`rw` no reescribe *con* una desigualdad, pero sí *dentro* de una: `h : a ≤ b` es una proposición como otra cualquiera, y la igualdad `h2` cambia su `b` por `c`.

## Ejercicio 20.6

```lean
#check @List.length_map
-- @List.length_map : ∀ {α : Type u_1} {β : Type u_2} {as : List α} (f : α → β), (List.map f as).length = as.length

example (xs : List Nat) (f g : Nat → Nat) : ((xs.map f).map g).length = xs.length := by
  rw [List.length_map, List.length_map]
```

El lado izquierdo es «la longitud de un `map`»: `List.length_map`. Hacen falta dos, uno por cada `map`: el primero encaja con el de fuera y deja `(xs.map f).length = xs.length`.

```lean
example (xs ys zs : List Nat) :
    (xs ++ ys ++ zs).reverse = zs.reverse ++ ys.reverse ++ xs.reverse := by
  rw [List.reverse_append, List.reverse_append, List.append_assoc]
```

«La inversa de una concatenación» es `List.reverse_append`. La meta es `((xs ++ ys) ++ zs).reverse`; el primer `rw` da `zs.reverse ++ (xs ++ ys).reverse`, y el segundo, `zs.reverse ++ (ys.reverse ++ xs.reverse)`. Es el lado derecho salvo por los paréntesis, y «asociatividad de la concatenación» es `List.append_assoc`, que aquí encaja con el lado derecho de la meta y lo lleva a la misma forma.

## Ejercicio 20.7

```lean
def double (n : Nat) : Nat := n + n
def square (n : Nat) : Nat := n * n

example (a b : Nat) (h : b = double a) : b + a = a + a + a := by
  subst h
  unfold double
  exact rfl
```

`h` iguala la variable `b` a una expresión, así que `subst h` la elimina: la meta pasa a ser `double a + a = a + a + a`. Tras `unfold double` los dos lados son idénticos. En realidad `exact rfl` basta justo después del `subst`, porque `rfl` despliega `double` por su cuenta; el `unfold` deja ver por qué.

```lean
example (n : Nat) : double (double n) = 4 * n := by
  unfold double
  rw [← Nat.two_mul, ← Nat.two_mul, ← Nat.mul_assoc]
```

Tras `unfold double` la meta es `n + n + (n + n) = 4 * n`. El primer `← Nat.two_mul` encaja con la suma de fuera, cuyos dos sumandos son iguales, y da `2 * (n + n)`; el segundo da `2 * (2 * n)`. Con `← Nat.mul_assoc` queda `2 * 2 * n = 4 * n`, y `rfl` identifica `2 * 2` con `4`.

```lean
#check Nat.mul_left_comm
-- Nat.mul_left_comm (n m k : Nat) : n * (m * k) = m * (n * k)

example (n : Nat) : square (double n) = 4 * square n := by
  unfold square double
  rw [← Nat.two_mul]
  rw [Nat.mul_assoc]
  rw [Nat.mul_left_comm n 2 n]
  rw [← Nat.mul_assoc]
```

Los estados, uno tras otro:

```text
n : Nat
⊢ (n + n) * (n + n) = 4 * (n * n)
```

```text
n : Nat
⊢ 2 * n * (2 * n) = 4 * (n * n)
```

Un solo `← Nat.two_mul` ha cambiado las dos apariciones de `n + n`: son la misma expresión.

```text
n : Nat
⊢ 2 * (n * (2 * n)) = 4 * (n * n)
```

```text
n : Nat
⊢ 2 * (2 * (n * n)) = 4 * (n * n)
```

`Nat.mul_left_comm n 2 n` ha sacado el `2` de dentro. El último paso reasocia a `2 * 2 * (n * n)`, y `rfl` cierra.

## Ejercicio 20.8

En papel, para `n + 1`, suponiendo $2 \cdot S(n) = n(n + 1)$:

$$\begin{aligned}
2 \cdot S(n + 1) &= 2 \cdot (S(n) + (n + 1)) && \text{definición}\\
&= 2 \cdot S(n) + 2(n + 1) && \text{distributiva}\\
&= n(n + 1) + 2(n + 1) && \text{hipótesis de inducción}\\
&= (n + 2)(n + 1) && \text{distributiva, al revés}\\
&= (n + 1)(n + 2) && \text{conmutativa}
\end{aligned}$$

Como cadena de `rw`:

```lean
def sumTo : Nat → Nat
  | 0 => 0
  | n + 1 => sumTo n + (n + 1)

theorem gauss : ∀ n : Nat, 2 * sumTo n = n * (n + 1)
  | 0 => rfl
  | n + 1 => by
    rw [sumTo]
    rw [Nat.mul_add, gauss n]
    rw [← Nat.add_mul]
    rw [Nat.mul_comm]
```

El caso `0` sale por cálculo: `2 * 0` y `0 * 1` son `0`. En el caso `n + 1` la meta es:

```text
n : Nat
⊢ 2 * sumTo (n + 1) = (n + 1) * (n + 1 + 1)
```

`rw [sumTo]` aplica la segunda ecuación de la definición:

```text
n : Nat
⊢ 2 * (sumTo n + (n + 1)) = (n + 1) * (n + 1 + 1)
```

Se distribuye y se reescribe con la llamada recursiva `gauss n`, que es la hipótesis de inducción:

```text
n : Nat
⊢ n * (n + 1) + 2 * (n + 1) = (n + 1) * (n + 1 + 1)
```

`← Nat.add_mul` saca el factor común `n + 1`:

```text
n : Nat
⊢ (n + 2) * (n + 1) = (n + 1) * (n + 1 + 1)
```

Y `rw [Nat.mul_comm]` conmuta el lado izquierdo. Queda `(n + 1) * (n + 2) = (n + 1) * (n + 1 + 1)`; `n + 2` y `n + 1 + 1` son el mismo número y el `rfl` de `rw` lo acepta.

Como `calc`, sin `by` delante, porque `calc` también es un término:

```lean
theorem gauss_calc : ∀ n : Nat, 2 * sumTo n = n * (n + 1)
  | 0 => rfl
  | n + 1 =>
    calc 2 * sumTo (n + 1)
        = 2 * (sumTo n + (n + 1)) := rfl
      _ = 2 * sumTo n + 2 * (n + 1) := by rw [Nat.mul_add]
      _ = n * (n + 1) + 2 * (n + 1) := by rw [gauss_calc n]
      _ = (n + 2) * (n + 1) := by rw [Nat.add_mul]
      _ = (n + 1) * (n + 1 + 1) := by rw [Nat.mul_comm]
```

Es el cálculo en papel. El primer paso es `rfl`: desplegar una definición no necesita prueba.

```lean
#print axioms gauss
```

```text
'gauss' depends on axioms: [propext]
```

La prueba usa `Nat.add_mul`, y ese lema del núcleo depende de `propext`, como se vio en la sección 20.7. El axioma no viene de la recursión ni de `rw`.
