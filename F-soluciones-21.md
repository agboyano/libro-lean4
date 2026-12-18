# Soluciones del capítulo 21

Soluciones de los ejercicios de [Automatización y procedimientos de decisión](21-automatizacion.md). El código está en `codigo/Cap21_Soluciones.lean`, comprobado con la toolchain `leanprover/lean4:v4.36.0`. Lo que cada táctica automática consigue depende de la versión: si usas otra, alguna celda de la tabla del primer ejercicio puede cambiar.

## Ejercicio 21.1

| Meta | `rfl` | `decide` | `simp` | `omega` |
|---|---|---|---|---|
| `2 ^ 10 = 1024` | sí | sí | sí | sí |
| `0 + n = n` | no | no | sí | sí |
| `a + b = b + a` | no | no | no | sí |
| `xs ++ [] = xs` | no | no | sí | no |
| `∀ n, n < 5 → n * n < 25` | no | sí | no | no |
| `a < b → ¬ (b ≤ a)` (con `h`) | no | no | no | sí |

```lean
-- (a) las cuatro
example : 2 ^ 10 = 1024 := by rfl
example : 2 ^ 10 = 1024 := by decide
example : 2 ^ 10 = 1024 := by simp
example : 2 ^ 10 = 1024 := by omega

-- (b) `simp` y `omega`
example (n : Nat) : 0 + n = n := by simp
example (n : Nat) : 0 + n = n := by omega

-- (c) solo `omega`
example (a b : Nat) : a + b = b + a := by omega

-- (d) solo `simp`
example (xs : List Nat) : xs ++ [] = xs := by simp

-- (e) solo `decide`
example : ∀ n, n < 5 → n * n < 25 := by decide

-- (f) solo `omega`
example (a b : Nat) (h : a < b) : ¬ (b ≤ a) := by omega
```

Las razones, fila a fila:

- **(a)** Es un cálculo con números concretos: todas saben hacerlo.
- **(b)** Hay una variable, y `0 + n` no se reduce a `n` (la suma hace recursión en el segundo argumento): fuera `rfl`. `decide` no admite variables. `simp` tiene el lema `Nat.zero_add`, y para `omega` es aritmética lineal.
- **(c)** No es cierto por cálculo, tiene variables, y no hay nada que simplificar (`simp made no progress`). Es lineal.
- **(d)** `xs ++ []` no se reduce, porque `++` hace recursión en el primer argumento y `xs` es una variable. `simp` tiene `List.append_nil`. `omega` no sabe de listas. (En cambio, `[] ++ xs = xs` sí sale por `rfl`.)
- **(e)** La meta es una implicación cuantificada, no una igualdad: `rfl` no se aplica. `decide` prueba los cinco casos. `simp` no avanza. Para `omega`, `n * n` no es lineal.
- **(f)** `decide` no admite las variables `a`, `b`. `simp` reescribe la meta como `a < b` y se detiene, porque no mira las hipótesis que no se le dan (con `simp [h]` sí la cierra). `omega` recoge `h` sola.

## Ejercicio 21.2

```lean
example : 17 * 3 = 51 ∧ 51 ≠ 50 := by decide

example : "lean".length = 4 := by decide

example : ∀ n, n < 10 → n * n ≠ 50 := by decide
```

El tercero dice que 50 no es el cuadrado de ningún número menor que 10; `decide` lo comprueba con los diez.

```lean
example (n : Nat) : n = n := by decide
```

```text
Pruebas.lean:1:32: error: Expected type must not contain free variables
  n = n
```

Hay una variable: `decide` evalúa, y `n` no tiene valor. La instancia existe (`Nat.decEq n n`), pero no se reduce a `true` sin saber quién es `n`. La prueba es la reflexividad:

```lean
example (n : Nat) : n = n := by rfl
```

```lean
example : ∀ n : Nat, n * 0 = 0 := by decide
```

```text
Pruebas.lean:1:37: error: failed to synthesize
  Decidable (∀ (n : Nat), n * 0 = 0)
```

Aquí no hay variables libres: la meta es cerrada. Lo que falta es la instancia, porque el cuantificador no está acotado. Se introduce `n`, y lo que queda es cierto por cálculo, ya que el producto hace recursión en el segundo argumento:

```lean
example : ∀ n : Nat, n * 0 = 0 := by
  intro n
  rfl
```

## Ejercicio 21.3

```lean
def IsEven (n : Nat) : Prop := n % 2 = 0

instance (n : Nat) : Decidable (IsEven n) :=
  if h : n % 2 = 0 then isTrue h else isFalse h
```

`n % 2 = 0` es una igualdad entre naturales, que ya es decidible. El `if` dependiente la decide y entrega la prueba: en la primera rama, `h : n % 2 = 0`, que es una prueba de `IsEven n` (por definición); en la segunda, `h : ¬(n % 2 = 0)`, que lo es de `¬IsEven n`. Hace falta escribir la instancia porque la búsqueda de instancias no despliega `IsEven` para descubrir que debajo hay una igualdad.

```lean
#eval decide (IsEven 10)    -- true

example : IsEven 10 := by decide

example : ¬ IsEven 7 := by decide

#eval (List.range 10).filter (fun n => IsEven n)    -- [0, 2, 4, 6, 8]
```

`List.filter` pide una función a `Bool`; al darle una proposición decidible, Lean inserta `decide`.

La instancia es `decide_even` del capítulo 5 con otro tipo de retorno. Aquella devolvía un `Either` con un testigo a cada lado (la mitad, y la prueba de que `n` es su doble o su doble más uno); esta devuelve un `Decidable`, con una prueba de la proposición o de su negación. Las dos hacen lo que define a una proposición decidible: calculan cuál de los dos casos se da y aportan la evidencia.

## Ejercicio 21.4

**a)**

```lean
example (xs : List Nat) : (xs.reverse.reverse ++ []).length = xs.length := by
  simp?
-- Try this:
--   [apply] simp only [List.reverse_reverse, List.append_nil]

example (xs : List Nat) : (xs.reverse.reverse ++ []).length = xs.length := by
  simp only [List.reverse_reverse, List.append_nil]
```

**b)** Hay que decirle a `simp` qué es `triple`. Lo que deja es aritmética:

```lean
def triple (n : Nat) : Nat := n + n + n

example (n : Nat) : triple n = 3 * n := by
  simp [triple]
  omega
```

Tras `simp [triple]` la meta es:

```text
n : Nat
⊢ n + n + n = 3 * n
```

No hay nada más que simplificar, y es lineal: `omega`. Como `simp` solo se usa aquí para desplegar, `unfold` es más honrado:

```lean
example (n : Nat) : triple n = 3 * n := by
  unfold triple
  omega
```

**c)**

```lean
example (xs ys : List Nat) (h : xs ++ [] = ys) (h2 : ys.length = 3) : xs.length = 3 := by
  simp at h
  rw [h]
  exact h2
```

`simp at h` quita el `++ []`:

```text
xs ys : List Nat
h2 : ys.length = 3
h : xs = ys
⊢ xs.length = 3
```

(La hipótesis simplificada pasa al final del contexto.) Después, `rw [h]` cambia `xs` por `ys` en la meta.

## Ejercicio 21.5

Las tres que `omega` cierra:

```lean
example (a b c : Nat) (h : a + b ≤ c) : a ≤ c := by omega

example (n : Nat) : n / 2 ≤ n := by omega

example (a b : Nat) (h : a - b = 0) : a ≤ b := by omega
```

La segunda tiene una división, pero por una constante. La tercera usa la resta truncada, que `omega` entiende: `a - b = 0` ocurre justo cuando `a ≤ b`.

La cuarta no es lineal:

```lean
example (a b : Nat) (h : a ≤ b) : a * a ≤ b * b := by
  omega
```

```text
Pruebas.lean:2:2: error: omega could not prove the goal:
a possible counterexample may satisfy the constraints
  f ≥ 0
  e ≥ 0
  e - f ≥ 1
  d ≥ 0
  c ≥ 0
  c - d ≥ 0
where
 c := ↑b
 d := ↑a
 e := ↑a * ↑a
 f := ↑b * ↑b
```

En el `where`, `e` y `f` son los productos `a * a` y `b * b`: dos cajas cerradas, sin relación con `a` y `b`. El lema que hace falta dice que el producto respeta el orden: «`mul`, `le`, `mul`».

```lean
#check @Nat.mul_le_mul
-- @Nat.mul_le_mul : ∀ {n₁ m₁ n₂ m₂ : Nat}, n₁ ≤ n₂ → m₁ ≤ m₂ → n₁ * m₁ ≤ n₂ * m₂

example (a b : Nat) (h : a ≤ b) : a * a ≤ b * b :=
  Nat.mul_le_mul h h
```

En v4.36.0 tampoco `grind` prueba esta meta: es cierta, y la búsqueda no da con ella. Un buen recordatorio de que «automático» no es «completo».

La quinta no es aritmética:

```lean
example (xs : List Nat) : (0 :: xs).length > 0 := by
  omega
```

```text
Pruebas.lean:2:2: error: omega could not prove the goal:
No usable constraints found. You may need to unfold definitions so `omega` can see linear arithmetic facts about `Nat` and `Int`, which may also involve multiplication, division, and modular remainder by constants.
```

Para `omega`, `(0 :: xs).length` es un número cualquiera, y de un número cualquiera no se sabe que sea positivo. `simp` sí sabe cuánto mide una lista con un elemento delante:

```lean
example (xs : List Nat) : (0 :: xs).length > 0 := by
  simp
```

## Ejercicio 21.6

**a)**

```lean
theorem swap_term (p q : Prop) : p ∧ q → q ∧ p :=
  fun ⟨hp, hq⟩ => ⟨hq, hp⟩

theorem swap_tactic (p q : Prop) : p ∧ q → q ∧ p := by
  intro ⟨hp, hq⟩
  constructor
  · exact hq
  · exact hp

theorem swap_simp (p q : Prop) : p ∧ q → q ∧ p := by
  intro ⟨hp, hq⟩
  simp [hp, hq]

theorem swap_grind (p q : Prop) : p ∧ q → q ∧ p := by
  grind
```

```lean
#print axioms swap_term
-- 'swap_term' does not depend on any axioms
#print axioms swap_tactic
-- 'swap_tactic' does not depend on any axioms
#print axioms swap_simp
-- 'swap_simp' depends on axioms: [propext]
#print axioms swap_grind
-- 'swap_grind' depends on axioms: [propext, Classical.choice, Quot.sound]
```

Las dos primeras son constructivas sin discusión: no usan ningún axioma, y de hecho son el mismo término, el `swap` del capítulo 14. La de `simp` usa `propext`, que no introduce razonamiento clásico; se puede seguir llamando constructiva, con esa precisión. La de `grind` depende de `Classical.choice` y no se puede: el enunciado más constructivo del libro, probado por un camino clásico.

**b)**

```lean
def sumTo : Nat → Nat
  | 0 => 0
  | n + 1 => sumTo n + (n + 1)

theorem gauss : ∀ n : Nat, 2 * sumTo n = n * (n + 1)
  | 0 => rfl
  | n + 1 => by
    have ih := gauss n
    rw [sumTo]
    grind
```

Tras el `have` y el `rw`, el estado es:

```text
n : Nat
ih : 2 * sumTo n = n * (n + 1)
⊢ 2 * (sumTo n + (n + 1)) = (n + 1) * (n + 1 + 1)
```

La idea de la prueba, que es usar la fórmula para `n`, está en el `have`. Lo que queda es álgebra: tratar `sumTo n` como una incógnita, sustituir con `ih` y comprobar una identidad entre polinomios. `omega` no sirve, porque `n * (n + 1)` y `(n + 1) * (n + 1 + 1)` son productos de variables. `grind` sí.

El `have` hace falta: la automatización no sabe que puede llamar a `gauss n`. La recursión es la única parte de la prueba que es una idea, y sigue siendo tuya.

```lean
#print axioms gauss
-- 'gauss' depends on axioms: [propext, Classical.choice, Quot.sound]
```

Tres líneas de tácticas en lugar de cuatro, y ninguna de ellas pide buscar un lema; al precio de tres axiomas en lugar de uno.

## Ejercicio 21.7

```lean
def firstPlusLast (a : Array Nat) (h : 0 < a.size) : Nat :=
  a[0] + a[a.size - 1]

#eval firstPlusLast #[3, 1, 4, 1, 5] (by decide)    -- 8
```

Los dos accesos generan una meta cada uno, `0 < a.size` y `a.size - 1 < a.size`. La primera es `h`; la segunda se sigue de `h`, y Lean lo deduce. Quien llama aporta la prueba con `by decide`, porque para un array concreto `0 < 5` es un cálculo.

```lean
def isSortedFrom (a : Array Nat) (i : Nat) : Bool :=
  if h : i + 1 < a.size then a[i] ≤ a[i + 1] && isSortedFrom a (i + 1) else true
termination_by a.size - i

#eval isSortedFrom #[1, 2, 5, 7] 0    -- true
#eval isSortedFrom #[1, 2, 5, 3] 0    -- false
```

La condición es `i + 1 < a.size`, y no `i < a.size`, porque se accede a `a[i + 1]`: con ella valen los dos accesos (`i < a.size` se sigue de `h`). Cuando no hay siguiente elemento, lo que queda está ordenado. La comparación `a[i] ≤ a[i + 1]` es una proposición en un lugar donde se espera un `Bool`, y Lean inserta `decide`. La terminación sale sola: de `h` se deduce que `a.size - (i + 1) < a.size - i`.

## Ejercicio 21.8

Sin `decreasing_by`:

```lean
def toBase (b n : Nat) : List Nat :=
  if b ≤ 1 ∨ n = 0 then [] else n % b :: toBase b (n / b)
termination_by n
```

```text
Pruebas.lean:2:41: error: failed to prove termination, possible solutions:
  - Use `have`-expressions to prove the remaining goals
  - Use `termination_by` to specify a different well-founded relation
  - Use `decreasing_by` to specify your own tactic for discharging this kind of goal
b n : Nat
h✝ : ¬(b ≤ 1 ∨ n = 0)
⊢ n / b < n
```

Hay que probar `n / b < n` sabiendo que no se cumple `b ≤ 1 ∨ n = 0`. «Una división es menor que el propio número»: `div`, `lt`, `self`.

```lean
#check @Nat.div_lt_self
-- @Nat.div_lt_self : ∀ {n k : Nat}, 0 < n → 1 < k → n / k < n
```

El lema tiene dos premisas, y `apply` deja una meta por cada una: `0 < n` y `1 < b`. Las dos se siguen de la hipótesis sin nombre, y son lineales:

```lean
def toBase (b n : Nat) : List Nat :=
  if b ≤ 1 ∨ n = 0 then [] else n % b :: toBase b (n / b)
termination_by n
decreasing_by
  apply Nat.div_lt_self
  · omega
  · omega

#eval toBase 2 6      -- [0, 1, 1]
#eval toBase 10 472   -- [2, 7, 4]
#eval toBase 1 5      -- []
```

`omega` entiende la negación de una disyunción: de `¬(b ≤ 1 ∨ n = 0)` obtiene `1 < b` y `0 < n`.

Si la condición fuera solo `n = 0`, la meta sería:

```text
b n : Nat
h✝ : ¬n = 0
⊢ n / b < n
```

Y es falsa: con `b = 1`, `n / 1` es `n`, que no es menor que `n`; con `b = 0`, `n / 0` es `0` en Lean, y esa llamada sí terminaría, pero el caso `b = 1` basta. No es un defecto de la prueba, sino del programa: `toBase 1 5` no terminaría nunca. Lean se niega a aceptar la definición porque la función que describe no es total. La condición `b ≤ 1` no es un adorno para contentar al compilador: es el caso que faltaba.
