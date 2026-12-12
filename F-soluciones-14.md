# Soluciones del capítulo 14

Soluciones de los ejercicios de [La Parte I, en Lean: conectivas y términos de prueba](14-conectivas-en-lean.md). El código está en `codigo/Cap14_Soluciones.lean`, comprobado con la toolchain `leanprover/lean4:v4.36.0`. Todo va dentro de `namespace CH`, y `absurd` es el del capítulo, `False → A`.

Casi todos los enunciados admiten varios términos de prueba. Si Lean acepta el tuyo sin avisos y no has usado `sorry` ni `Classical.em`, es una demostración tan buena como la de aquí.

## Ejercicio 14.1

```lean
theorem and_to_or {A B : Prop} : A ∧ B → A ∨ B :=
  fun p => Or.inl p.1

-- La otra prueba:
example (A B : Prop) : A ∧ B → A ∨ B :=
  fun p => Or.inr p.2

theorem or_idem {A : Prop} : A ∨ A → A :=
  fun s =>
    match s with
    | Or.inl a => a
    | Or.inr a => a

theorem non_contradiction {A : Prop} : ¬(A ∧ ¬A) :=
  fun ⟨a, notA⟩ => notA a

theorem and_assoc_right {A B C : Prop} : (A ∧ B) ∧ C → A ∧ (B ∧ C) :=
  fun ⟨⟨a, b⟩, c⟩ => ⟨a, b, c⟩

-- Con proyecciones:
example (A B C : Prop) : (A ∧ B) ∧ C → A ∧ (B ∧ C) :=
  fun p => ⟨p.1.1, p.1.2, p.2⟩
```

`and_to_or` tiene dos pruebas porque se puede elegir el lado: con `A` y `B` demostradas, vale cualquiera de las dos inyecciones. Son dos términos distintos del mismo tipo, como `pick_left` y `pick_right` en la sección 1.4, y Lean acepta ambos sin distinguirlos.

En `or_idem` las dos alternativas hacen lo mismo, pero hay que escribir las dos: el análisis por casos debe cubrir los dos constructores. Con `Or.elim` cabe en una línea, `fun s => s.elim (fun a => a) (fun a => a)`.

En `and_assoc_right` el patrón está anidado, `⟨⟨a, b⟩, c⟩`, porque la hipótesis es `(A ∧ B) ∧ C`. El resultado `⟨a, b, c⟩` abrevia `⟨a, ⟨b, c⟩⟩`.

## Ejercicio 14.2

```lean
theorem const {A B : Prop} : A → B → A :=
  fun a _ => a

theorem flip_args {A B C : Prop} : (A → B → C) → (B → A → C) :=
  fun f b a => f a b

theorem share {A B C : Prop} : (A → B → C) → (A → B) → A → C :=
  fun f g a => f a (g a)
```

`const` tiene el cuerpo de `constant`, y `flip_args`, el de `swapArgs`, las dos del ejercicio 10.1. Allí eran programas sobre `Type`; aquí el mismo `fun` demuestra un enunciado.

Leído como lógica, `const` es el debilitamiento de la sección 2.3: si ya se tiene `A`, una hipótesis `B` de más no estorba. El guion bajo deja sin nombre la hipótesis que no se usa. `flip_args` dice que el orden de las hipótesis no importa. En `share`, la prueba `a` se usa dos veces, una para `f` y otra para `g`: una hipótesis se puede usar las veces que haga falta, como ya vimos con `k` en `not_not_excluded_middle`.

## Ejercicio 14.3

```lean
theorem distribute_converse {A B C : Prop} : (A ∧ B) ∨ (A ∧ C) → A ∧ (B ∨ C) :=
  fun s =>
    match s with
    | Or.inl ⟨a, b⟩ => ⟨a, Or.inl b⟩
    | Or.inr ⟨a, c⟩ => ⟨a, Or.inr c⟩

theorem distribute_iff {A B C : Prop} : A ∧ (B ∨ C) ↔ (A ∧ B) ∨ (A ∧ C) :=
  ⟨distribute, distribute_converse⟩
```

Los patrones se anidan: `Or.inl ⟨a, b⟩` distingue el caso y, a la vez, desmonta la conjunción que lleva dentro. En las dos alternativas hay que entregar una prueba de `A`, y en cada una la `a` es distinta: la que venía en ese lado.

```lean
#check and_or_left
-- and_or_left {a b c : Prop} : a ∧ (b ∨ c) ↔ a ∧ b ∨ a ∧ c
```

Es el mismo enunciado. Lean lo muestra sin los paréntesis del lado derecho porque `∧` liga más que `∨` (sección 14.7).

## Ejercicio 14.4

```lean
theorem de_morgan {A B : Prop} : ¬(A ∨ B) ↔ ¬A ∧ ¬B :=
  Iff.intro
    (fun notOr => ⟨fun a => notOr (Or.inl a), fun b => notOr (Or.inr b)⟩)
    (fun ⟨notA, notB⟩ s =>
      match s with
      | Or.inl a => notA a
      | Or.inr b => notB b)

theorem de_morgan_weak {A B : Prop} : ¬A ∨ ¬B → ¬(A ∧ B) :=
  fun s ⟨a, b⟩ =>
    match s with
    | Or.inl notA => notA a
    | Or.inr notB => notB b
```

En la ida de `de_morgan` hay que construir un par de refutaciones. Cada una es una función: la de `A` recibe `a`, lo inyecta en `A ∨ B` y se lo entrega a `notOr`. En la vuelta, la conclusión `¬(A ∨ B)` es una implicación, y por eso el `fun` tiene dos parámetros: el par `⟨notA, notB⟩` y la prueba `s` de `A ∨ B` que hay que llevar al absurdo.

En `de_morgan_weak` pasa lo mismo: `¬(A ∧ B)` es `A ∧ B → False`, y el segundo parámetro del `fun`, con su patrón, es la prueba de `A ∧ B`.

La biblioteca tiene la primera con el nombre `not_or`:

```lean
#check not_or
-- not_or {p q : Prop} : ¬(p ∨ q) ↔ ¬p ∧ ¬q
```

El recíproco de `de_morgan_weak` es la ley de De Morgan que no se puede demostrar sin un oráculo; es `de_morgan_classical`, en el ejercicio 14.8.

## Ejercicio 14.5

```lean
theorem iff_refl {A : Prop} : A ↔ A :=
  ⟨fun a => a, fun a => a⟩

theorem iff_symm {A B : Prop} : (A ↔ B) → (B ↔ A) :=
  fun h => ⟨h.mpr, h.mp⟩

theorem iff_trans {A B C : Prop} : (A ↔ B) → (B ↔ C) → (A ↔ C) :=
  fun h₁ h₂ => ⟨compose h₁.mp h₂.mp, compose h₂.mpr h₁.mpr⟩

theorem iff_as_and {A B : Prop} : (A ↔ B) ↔ (A → B) ∧ (B → A) :=
  ⟨fun h => ⟨h.mp, h.mpr⟩, fun p => ⟨p.1, p.2⟩⟩
```

(Los subíndices de `h₁` y `h₂` se escriben `\1` y `\2` en el editor; sirven igual `h1` y `h2`.)

1. La simetría intercambia los dos campos. La transitividad compone las idas en un orden y las vueltas en el contrario.
2. En `iff_as_and`, las dos funciones copian los campos de una estructura a la otra. En la ida, el `⟨…, …⟩` exterior construye un `Iff` y el interior un `And`; el constructor anónimo toma en cada sitio el constructor del tipo que se espera. La segunda función no puede abreviarse a `fun p => p`, porque `p` es un `And` y hace falta un `Iff`: son estructuras distintas, aunque tengan la misma forma.
3. Las dos mitades de `iff_refl` son la función identidad, `identity` en la sección 10.1. Las de `iff_trans` son composiciones de funciones, y por eso se escriben con `compose`. Que la equivalencia sea reflexiva y transitiva es que exista la identidad y que las funciones se puedan componer.

En la biblioteca son `Iff.refl`, `Iff.symm` e `Iff.trans`.

## Ejercicio 14.6

```lean
def ExclusiveOr (A B : Prop) : Prop :=
  (A ∧ ¬B) ∨ (B ∧ ¬A)

theorem xor_swap {A B : Prop} : ExclusiveOr A B → ExclusiveOr B A :=
  fun x => or_swap x

theorem xor_to_or {A B : Prop} : ExclusiveOr A B → A ∨ B :=
  fun x =>
    match x with
    | Or.inl p => Or.inl p.1
    | Or.inr p => Or.inr p.1

theorem xor_not_iff {A B : Prop} : ExclusiveOr A B → ¬(A ↔ B) :=
  fun x h =>
    match x with
    | Or.inl ⟨a, notB⟩ => notB (h.mp a)
    | Or.inr ⟨b, notA⟩ => notA (h.mpr b)
```

`ExclusiveOr A B` es, al desplegar la definición, una disyunción entre `A ∧ ¬B` y `B ∧ ¬A`. Intercambiar `A` y `B` da la disyunción entre `B ∧ ¬A` y `A ∧ ¬B`: los mismos dos lados, en el otro orden. Por eso `xor_swap` es `or_swap`, sin más. Lean despliega `ExclusiveOr` para comprobar que los tipos encajan.

En `xor_to_or`, cada alternativa recibe una conjunción y se queda con su primera mitad. En `xor_not_iff`, `h` es la supuesta equivalencia: en el primer caso tenemos `a` y `notB`, y `h.mp a` es una prueba de `B` que choca con `notB`; el segundo es simétrico.

## Ejercicio 14.7

```lean
theorem not_not_map {A B : Prop} (f : A → B) (nnA : ¬¬A) : ¬¬B :=
  contrapositive (contrapositive f) nnA

-- Desplegada:
example (A B : Prop) (f : A → B) (nnA : ¬¬A) : ¬¬B :=
  fun notB => nnA (fun a => notB (f a))

theorem not_not_dne {A : Prop} : ¬¬(¬¬A → A) :=
  fun k => k (fun nnA => absurd (nnA (fun a => k (fun _ => a))))
```

`contrapositive f` tiene tipo `¬B → ¬A`. Contraponer otra vez da `¬¬A → ¬¬B`, y se aplica a `nnA`.

`not_not_dne` sigue el patrón de `not_not_excluded_middle`. Tenemos `k`, que refuta `¬¬A → A`, y hay que llegar a `False`. Le damos a `k` una función que recibe `nnA : ¬¬A` y debe devolver un `A`. No tenemos ningún `A`, así que usamos `nnA` para obtener `False`, y de ahí, con `absurd`, lo que haga falta. Para usar `nnA` hay que darle una refutación de `A`: `fun a => …`. Y dentro de ella, con `a` en la mano, sí sabemos demostrar `¬¬A → A`: es la función constante `fun _ => a`, que se le entrega a `k`. La hipótesis `k` aparece dos veces, y `absurd` es el del capítulo.

## Ejercicio 14.8

```lean
theorem em_from_peirce {A : Prop}
    (peirce : ((A ∨ ¬A → False) → A ∨ ¬A) → A ∨ ¬A) : A ∨ ¬A :=
  peirce (fun k => Or.inr (fun a => k (Or.inl a)))

theorem peirce_from_dne {A B : Prop} (dne : ¬¬A → A) (f : (A → B) → A) : A :=
  dne (fun notA => notA (f (fun a => absurd (notA a))))

theorem de_morgan_classical {A B : Prop} (em : A ∨ ¬A) (notAnd : ¬(A ∧ B)) : ¬A ∨ ¬B :=
  match em with
  | Or.inl a => Or.inr (fun b => notAnd ⟨a, b⟩)
  | Or.inr notA => Or.inl notA

theorem implies_to_or {A B : Prop} (em : A ∨ ¬A) (f : A → B) : ¬A ∨ B :=
  match em with
  | Or.inl a => Or.inr (f a)
  | Or.inr notA => Or.inl notA

theorem contrapositive_converse {A B : Prop} (dne : ¬¬B → B) (f : ¬B → ¬A) (a : A) : B :=
  dne (fun notB => f notB a)
```

Son las soluciones de los ejercicios 5.4, 5.5 y 5.6, sin las funciones interiores que pedía mypy.

- `em_from_peirce`: la ley de Peirce se pide para la proposición `A ∨ ¬A`, con `False` en el lugar de `B`. Su argumento recibe `k : ¬(A ∨ ¬A)` y responde `Or.inr (fun a => k (Or.inl a))`, que es el interior de `not_not_excluded_middle`. No usa `absurd`: como observó la solución 5.4, esta conversión no necesita la regla ($\bot\text{E}$).
- `peirce_from_dne`: para usar `dne` hay que demostrar `¬¬A`. Dada `notA`, fabricamos la función `A → B` que `f` pide (de un `A` y su refutación sale un `B`), `f` nos devuelve un `A`, y `notA` lo refuta.
- `de_morgan_classical` e `implies_to_or` hacen `match` sobre el oráculo. Sin él no hay forma de elegir el lado de la disyunción que hay que construir: es lo que la función tendría que decidir, y no tiene con qué.
- `contrapositive_converse`: suponiendo `¬B`, `f` da `¬A`, que choca con `a`. Eso demuestra `¬¬B`, y el oráculo le quita la doble negación.

En todas, el principio clásico es una hipótesis de la cabecera. Ninguna afirma que el principio valga: dicen qué se obtiene de él.

## Ejercicio 14.9

Se pueden demostrar `q1`, `q3`, `q5` y `q6`.

```lean
theorem q1 {A B : Prop} : (¬A ∨ B) → (A → B) :=
  fun s a =>
    match s with
    | Or.inl notA => absurd (notA a)
    | Or.inr b => b

theorem q3 {A B : Prop} : ¬¬(A ∧ B) → ¬¬A ∧ ¬¬B :=
  fun nn => ⟨fun notA => nn (fun p => notA p.1), fun notB => nn (fun p => notB p.2)⟩

theorem q5 {A B : Prop} : (¬B → ¬A) → (A → ¬¬B) :=
  fun f a notB => f notB a

theorem q6 {A B : Prop} : ¬(A → B) → ¬B :=
  fun h b => h (fun _ => b)
```

`q1` es el silogismo disyuntivo con las hipótesis en otro orden. En `q3`, cada mitad refuta una refutación: dada `notA`, se construye una refutación de `A ∧ B` (que proyecta y aplica `notA`) y se le pasa a `nn`. En `q5`, la conclusión `¬¬B` es una función más, y su argumento `notB` es justo lo que `f` necesita. En `q6`, si hubiera una prueba `b` de `B`, la función constante `fun _ => b` demostraría `A → B`, contra `h`.

No se pueden demostrar `q2` ni `q4`.

- `q2`, $(A \to B) \to \lnot A \lor B$. El término tiene que empezar por `fun f =>` y entregar después `Or.inl` con una refutación de `A`, o `Or.inr` con una prueba de `B`. Para lo segundo haría falta un `A` que darle a `f`; para lo primero, llegar a `False` desde un `A`, y con `f` solo se llega a `B`. Hay que elegir un lado sin saber si `A` se cumple. Si `q2` tuviera prueba, aplicándola con `B` igual a `A` y con la identidad como `f` se obtendría `¬A ∨ A`, y de ahí, con `or_swap`, el tercero excluido, que no es demostrable (secciones 2.7 y 5.1).
- `q4`, $(\lnot B \to \lnot A) \to (A \to B)$. Tras `fun f a =>` hay que entregar una prueba de `B`, y las hipótesis solo saben producir `False`: `f` devuelve una refutación. Se puede demostrar `¬¬B`, que es `q5`, pero no quitar la doble negación. Es el recíproco de la contraposición, y el ejercicio 5.6 demostró que, como esquema, equivale a la eliminación de la doble negación, que no es demostrable (corolario de la sección 5.4).

Con un oráculo, `q2` es `implies_to_or` y `q4` es `contrapositive_converse`, los dos del ejercicio 14.8. En `codigo/Cap14_Soluciones.lean`, `q2` y `q4` están comentados.

Una observación sobre el método. Que un intento se atasque no demuestra que no haya prueba: lo que lo demuestra es reducir el enunciado a otro del que ya se sabe que no la tiene, como acabamos de hacer. Lean comprueba las demostraciones que se le dan, pero no dice nada sobre las que no existen.
