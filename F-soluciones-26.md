# Soluciones del capítulo 26

Soluciones de los ejercicios de [Mathlib](26-mathlib.md). El código está en `codigo-mathlib/LibroMathlib/Cap26_Soluciones.lean`, compilado contra Mathlib `v4.36.0` con la toolchain `leanprover/lean4:v4.36.0`. El archivo empieza con `import Mathlib` y todo va dentro de `namespace Ch26`.

## Ejercicio 26.1

```lean
example (a b : ℝ) : (a - b) ^ 2 = a ^ 2 - 2 * a * b + b ^ 2 := by ring

example (a b : ℝ) : (a + b) * (a - b) = a ^ 2 - b ^ 2 := by ring

example : (7 : ℝ) / 2 - 1 / 2 = 3 := by norm_num

example : Nat.Prime 101 := by norm_num

example (x y : ℝ) (h₁ : x + y ≤ 4) (h₂ : 2 ≤ x) : y ≤ 2 := by linarith
```

La pregunta que decide es qué hay en la meta. Una igualdad entre polinomios con variables: `ring`. Solo números concretos: `norm_num`. Una desigualdad que sale de sumar y restar hipótesis: `linarith`; aquí, de `x + y ≤ 4` y `2 ≤ x` se obtiene `y ≤ 2` restando.

## Ejercicio 26.2

```lean
example : ∃ x : ℝ, x ^ 2 = 2 * x := by
  use 2
  norm_num
```

También sirve `use 0`. Tras `use 2` queda `2 ^ 2 = 2 * 2` sobre los reales, que `use` no cierra sola: su `rfl` no calcula con reales.

```lean
example : ∃ a b : ℕ, 1 < a ∧ 1 < b ∧ a * b = 91 := by
  use 7, 13
  norm_num
```

Queda `1 < 7 ∧ 1 < 13 ∧ 7 * 13 = 91`. Son naturales, y `decide` también la cierra.

```lean
example : ∀ x : ℝ, ∃ y : ℝ, x < y := by
  intro x
  use x + 1
  linarith
```

El testigo depende de `x`, y por eso `intro` va antes que `use`.

## Ejercicio 26.3

La negación de `∃ n, ∀ m, f m ≤ n` es `∀ n, ∃ m, n < f m`: el `∃` pasa a `∀`, el `∀` a `∃`, y `¬(f m ≤ n)` a `n < f m`. Es justo la conclusión, y `push Not` hace el cálculo:

```lean
theorem unbounded_of_not_bounded (f : ℕ → ℕ) (h : ¬ ∃ n, ∀ m, f m ≤ n) :
    ∀ n, ∃ m, n < f m := by
  push Not at h
  exact h
```

```lean
theorem exists_not_of_not_forall (p : ℕ → Prop) (h : ¬ ∀ n, p n) : ∃ n, ¬ p n := by
  by_contra hne
  push Not at hne
  exact h hne
```

La segunda es la prueba de la sección 26.5. También vale `push Not at h; exact h`, sin reducción al absurdo a la vista: `push Not` la lleva dentro.

## Ejercicio 26.4

Los nombres que dan las convenciones:

```lean
example (a b c : ℝ) : a * (b + c) = a * b + a * c := mul_add a b c

example (a b : ℝ) (h : a ≤ b) : -b ≤ -a := neg_le_neg h

example (a b : ℝ) (ha : 0 ≤ a) (hb : 0 ≤ b) : 0 ≤ a * b := mul_nonneg ha hb

example (a b : ℕ) (h : a ∣ b) (c : ℕ) : a ∣ b * c := dvd_mul_of_dvd_left h c
```

`mul_add`: el lado izquierdo es un `mul` de algo por un `add`. `neg_le_neg`: de una desigualdad, la de los opuestos. `mul_nonneg`: como `mul_pos`, con `nonneg`. `dvd_mul_of_dvd_left`: la conclusión (`dvd`, `mul`), y tras `of` la hipótesis, que `a` divide al factor de la izquierda. (`a ∣ b` es notación de `Dvd.dvd a b`, y por eso también vale `h.mul_right c`.)

`exact?`, en `v4.36.0`, respondió con otros nombres:

```text
exact LeftDistribClass.left_distrib a b c
exact neg_le_neg_iff.mpr h
exact Left.mul_nonneg ha hb
exact Nat.dvd_mul_right_of_dvd h c
```

Los cuatro son correctos. `exact?` devuelve el primer lema que encuentra, que no siempre es el de nombre más habitual: a veces es el de la clase más general (`LeftDistribClass.left_distrib`), a veces una equivalencia de la que toma un sentido. Cuando la respuesta tenga un nombre raro, merece la pena probar el que dictan las convenciones.

## Ejercicio 26.5

```lean
theorem sum_sq_ge (a b : ℝ) : 2 * a * b ≤ a ^ 2 + b ^ 2 := by
  have h : 0 ≤ (a - b) ^ 2 := sq_nonneg (a - b)
  linarith
```

La misma idea que `mul_le_half_sq`: el cuadrado de `a - b` no es negativo.

```lean
theorem sq_add_ge (a : ℝ) : 2 * a ≤ a ^ 2 + 1 := by
  have h := sum_sq_ge a 1
  linarith
```

`sum_sq_ge a 1` es `2 * a * 1 ≤ a ^ 2 + 1 ^ 2`, y `linarith` simplifica `* 1` y `1 ^ 2` antes de comparar.

## Ejercicio 26.6

```lean
example (s t : Set ℕ) : s ∪ t = t ∪ s := by
  ext x
  simp [or_comm]
```

Tras `ext x`, la meta es `x ∈ s ∪ t ↔ x ∈ t ∪ s`. `simp` despliega la pertenencia a una unión, que es una disyunción, y `or_comm` la da la vuelta.

```lean
example : (fun x : ℝ => (x + 1) ^ 2) = (fun x => x ^ 2 + 2 * x + 1) := by
  ext x
  ring
```

`ext x` deja `(x + 1) ^ 2 = x ^ 2 + 2 * x + 1`, una identidad polinómica. Sin `ext`, `ring` no puede hacer nada: una igualdad entre funciones no es una igualdad en un anillo.

## Ejercicio 26.7

```lean
theorem prime_dvd_factorial_succ (n p : ℕ) (hp : Nat.Prime p) (h : p ∣ n.factorial + 1) :
    n < p := by
  by_contra hle
  push Not at hle
  have h₁ : p ∣ n.factorial := Nat.dvd_factorial hp.pos hle
  have h₂ : p ∣ 1 := (Nat.dvd_add_right h₁).mp h
  have h₃ : p = 1 := Nat.dvd_one.mp h₂
  have h₄ := hp.one_lt
  omega
```

Es el argumento de Euclides, para cualquier primo `p` que divida a `n! + 1`, no solo para el menor. Con una variable `p` en lugar de la expresión `(n.factorial + 1).minFac`, la prueba se lee mejor.

```lean
theorem infinite_primes' (n : ℕ) : ∃ p, n < p ∧ Nat.Prime p := by
  have hne : n.factorial + 1 ≠ 1 := by
    have hpos := Nat.factorial_pos n
    omega
  have hp : Nat.Prime (n.factorial + 1).minFac := Nat.minFac_prime hne
  exact ⟨_, prime_dvd_factorial_succ n _ hp (Nat.minFac_dvd _), hp⟩
```

El teorema queda en tres pasos: `n! + 1 ≠ 1`, su menor factor es primo, y el lema se aplica a él. El testigo va como `_` en el término anónimo: Lean lo deduce del tipo de `hp`. Separar el lema es lo que se haría en Mathlib, donde los lemas pequeños y generales son la norma, porque son los que se reutilizan.
