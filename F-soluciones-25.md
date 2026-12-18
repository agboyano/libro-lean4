# Soluciones del capítulo 25

Soluciones de los ejercicios de [Lógica clásica en Lean](25-logica-clasica.md). El código está en `codigo/Cap25_Soluciones.lean`, comprobado con la toolchain `leanprover/lean4:v4.36.0`; el archivo no importa nada y todo va dentro de `namespace Ch25`.

## Ejercicio 25.1

```lean
theorem not_and_or (p q : Prop) : ¬(p ∧ q) → ¬p ∨ ¬q := by
  intro h
  by_cases hp : p
  · exact .inr (fun hq => h ⟨hp, hq⟩)
  · exact .inl hp
```

Hay que elegir un lado de la disyunción, y la hipótesis no dice cuál de las dos proposiciones falla. Se pregunta por `p`. Si vale, entonces `q` no puede valer, porque juntas contradirían `h`: lado derecho. Si no vale, lado izquierdo.

```lean
theorem or_of_imp (p q : Prop) : (p → q) → ¬p ∨ q :=
  fun h => (Classical.em p).elim (fun hp => .inr (h hp)) (fun hnp => .inl hnp)
```

El mismo análisis, escrito como término: `Or.elim` sobre `Classical.em p`, con una función para cada caso.

```lean
#print axioms not_and_or
-- 'Ch25.not_and_or' depends on axioms: [propext, Classical.choice, Quot.sound]
```

`p` es una proposición cualquiera, sin instancia de `Decidable`, y `by_cases` recurre a `Classical.em`.

## Ejercicio 25.2

El que no tiene prueba sin axiomas es `contra_conv`. Los otros tres:

```lean
theorem triple_neg (p : Prop) : ¬¬¬p → ¬p :=
  fun h hp => h (fun hnp => hnp hp)

theorem contra (p q : Prop) : (p → q) → (¬q → ¬p) :=
  fun h hnq hp => hnq (h hp)

theorem not_not_em (p : Prop) : ¬¬(p ∨ ¬p) :=
  fun h => h (.inr (fun hp => h (.inl hp)))
```

Los tres concluyen una negación, y demostrar una negación es escribir una función hacia `False`. En `triple_neg`, de `hp : p` se obtiene `¬¬p`, que es `fun hnp => hnp hp`, y se le pasa a `h`. `not_not_em` es el término de la sección 14.8: se usa `h` dos veces, la segunda dentro de la prueba de `¬p` que se le entrega la primera.

```lean
theorem contra_conv (p q : Prop) : (¬q → ¬p) → (p → q) := by
  intro h hp
  apply Classical.byContradiction
  intro hnq
  exact h hnq hp
```

Aquí la conclusión es `q`, una afirmación positiva, y las hipótesis solo saben refutar. Sin reducción al absurdo no hay de dónde sacarla.

```lean
#print axioms triple_neg
-- 'Ch25.triple_neg' does not depend on any axioms
#print axioms contra
-- 'Ch25.contra' does not depend on any axioms
#print axioms contra_conv
-- 'Ch25.contra_conv' depends on axioms: [propext, Classical.choice, Quot.sound]
#print axioms not_not_em
-- 'Ch25.not_not_em' does not depend on any axioms
```

`triple_neg` y `not_not_em` son los dos resultados que la sección 5.3 dio como muestra de lo que la lógica intuicionista sí demuestra sobre la negación: tres negaciones se reducen a una, y el tercero excluido no es refutable.

## Ejercicio 25.3

```lean
theorem and_true_fun : (fun (p : Prop) => p ∧ True) = (fun p => p) :=
  funext fun _ => propext ⟨fun h => h.1, fun h => ⟨h, trivial⟩⟩

#print axioms and_true_fun
-- 'Ch25.and_true_fun' depends on axioms: [propext, Quot.sound]
```

Dos pasos de extensionalidad. `funext` reduce la igualdad de funciones a la igualdad en cada punto, que es `(p ∧ True) = p`: una igualdad entre proposiciones, que `propext` obtiene de la equivalencia. La lista tiene `Quot.sound` por `funext` y `propext` por sí mismo. No tiene `Classical.choice`: la prueba no es clásica.

```lean
theorem double_fun : (fun n : Nat => n + n) = (fun n => 2 * n) :=
  funext fun n => by omega

#print axioms double_fun
-- 'Ch25.double_fun' depends on axioms: [propext, Quot.sound]
```

`Quot.sound` es inevitable, por `funext`. El `propext` lo ha traído `omega`, y no es necesario; con el lema de la biblioteca desaparece:

```lean
theorem double_fun' : (fun n : Nat => n + n) = (fun n => 2 * n) :=
  funext fun n => (Nat.two_mul n).symm

#print axioms double_fun'
-- 'Ch25.double_fun'' depends on axioms: [Quot.sound]
```

## Ejercicio 25.4

```lean
theorem not_and_or_dec (p q : Prop) [Decidable p] : ¬(p ∧ q) → ¬p ∨ ¬q := by
  intro h
  by_cases hp : p
  · exact .inr (fun hq => h ⟨hp, hq⟩)
  · exact .inl hp

#print axioms not_and_or_dec
-- 'Ch25.not_and_or_dec' does not depend on any axioms
```

La prueba es la del ejercicio 25.1, letra por letra. Ha cambiado el enunciado: ahora hay una instancia de `Decidable p`, y `by_cases` la usa.

```lean
example (a b : Nat) : ¬(a = 0 ∧ b = 0) → a ≠ 0 ∨ b ≠ 0 := not_and_or_dec _ _
```

Lean encuentra sola la instancia de `Decidable (a = 0)`. (`a ≠ 0` es `¬(a = 0)` por definición.)

Basta con decidir `p` porque es la única pregunta que la prueba hace. Una vez que se sabe si `p` vale, el lado de la disyunción está determinado: si `p` no vale, el izquierdo; si vale, el derecho, y la prueba de `¬q` se construye con `h`, sin necesidad de averiguar nada sobre `q`.

## Ejercicio 25.5

```lean
theorem drinker {α : Type} [Inhabited α] (p : α → Prop) : ∃ x, p x → ∀ y, p y := by
  by_cases h : ∀ y, p y
  · exact ⟨default, fun _ => h⟩
  · obtain ⟨x, hx⟩ := Classical.not_forall.mp h
    exact ⟨x, fun hpx => absurd hpx hx⟩

#print axioms drinker
-- 'Ch25.drinker' depends on axioms: [propext, Classical.choice, Quot.sound]
```

Si todos beben, sirve cualquiera como testigo: se toma `default`, el elemento que da `Inhabited` (por eso el bar no puede estar vacío), y la implicación vale porque su conclusión vale. Si no todos beben, `Classical.not_forall` da alguien que no bebe, `x`, y para él la implicación vale porque su premisa es falsa.

El testigo depende de la rama: `default` en una, el abstemio en la otra. Una prueba constructiva tendría que entregar una persona concreta, y para saber cuál tendría que decidir si `∀ y, p y`, lo que para un predicado y un tipo arbitrarios no es posible. Además, la segunda rama usa un segundo principio clásico: de «no todos» pasa a «hay uno que no», el enunciado que la sección 25.5 demostró por doble reducción al absurdo. La prueba no dice quién es el bebedor; dice que no puede no haberlo.

## Ejercicio 25.6

```lean
noncomputable def big : Nat := Classical.choose exists_big

theorem big_spec : 1000 < big := Classical.choose_spec exists_big

theorem big_pos : 0 < big := by
  have h := big_spec
  omega
```

De `big` solo se sabe lo que dice `big_spec`, y con eso basta para `big_pos`. Evaluarlo no se puede:

```lean
#eval big
```

```text
Pruebas.lean:5:0: error(lean.dependsOnNoncomputable): failed to compile definition, consider marking it as 'noncomputable' because it depends on 'big', which is 'noncomputable'
```

La versión computable guarda el dato y la prueba en un subtipo (sección 17.2):

```lean
def bigComputable : { n : Nat // 1000 < n } := ⟨1001, by decide⟩

#eval bigComputable.val    -- 1001
```

La prueba de `exists_big` contenía el testigo, 1001. Pero `exists_big` es una prueba de una proposición: por irrelevancia de pruebas, es igual a cualquier otra prueba del mismo enunciado, construida con 1002 o con un millón, y por la restricción de eliminación no se puede abrir para sacar el número. `Classical.choose` recibe solo el hecho de que hay alguno, y devuelve «uno», sin compromiso. Ni siquiera es demostrable que `big = 1001`. Si el testigo importa, hay que guardarlo en un dato desde el principio, que es lo que hace el subtipo.

## Ejercicio 25.7

```lean
#print axioms t_simp
-- 'Ch25.t_simp' depends on axioms: [propext]
#print axioms t_omega
-- 'Ch25.t_omega' depends on axioms: [propext, Quot.sound]
#print axioms t_grind
-- 'Ch25.t_grind' depends on axioms: [propext, Classical.choice, Quot.sound]
#print axioms t_decide
-- 'Ch25.t_decide' does not depend on any axioms
```

Es la tabla de la sección 25.8. `simp` reescribe con equivalencias y usa `propext`. `omega` añade `Quot.sound`. `grind` razona por refutación y trae los tres. `decide` evalúa un procedimiento de decisión en el kernel, sin axiomas.

```lean
theorem t_hand (a b : Nat) (h : a ≤ b) : a < b + 1 := Nat.lt_succ_of_le h

#print axioms t_hand
-- 'Ch25.t_hand' does not depend on any axioms
```

El enunciado de `t_grind` no tenía nada de clásico. Lo era el camino que tomó la táctica.

## Ejercicio 25.8

```lean
noncomputable def decideAll (p : Prop) : Decidable p :=
  Classical.choice
    ((Classical.em p).elim (fun hp => ⟨isTrue hp⟩) (fun hnp => ⟨isFalse hnp⟩))

#print axioms decideAll
-- 'Ch25.decideAll' depends on axioms: [propext, Classical.choice, Quot.sound]
```

El argumento de `Classical.choice` es una prueba de `Nonempty (Decidable p)`, construida por casos sobre `Classical.em p`: si `p` vale, `isTrue hp` es un elemento de `Decidable p`; si no, lo es `isFalse hnp`. Ese análisis por casos es legítimo porque su conclusión, `Nonempty (Decidable p)`, es una proposición. Después, la elección convierte «hay un elemento» en un elemento.

Con `match` directamente, la conclusión sería `Decidable p`, que es un dato:

```lean
def decideAll (p : Prop) : Decidable p :=
  match Classical.em p with
  | .inl hp => isTrue hp
  | .inr hnp => isFalse hnp
```

```text
Pruebas.lean:2:2: error(nested.lean.propRecLargeElim): Tactic `cases` failed with a nested error:
Tactic `induction` failed: recursor `Or.casesOn` can only eliminate into `Prop`
```

Es la restricción de eliminación de la sección 17.5: una prueba de una disyunción no se puede examinar para producir un dato, porque no hay nada que examinar. `Classical.em p` afirma que uno de los dos lados vale y no contiene cuál. El rodeo por `Nonempty` y `Classical.choice` es justo el paso que la restricción prohíbe, concedido por axioma, y `noncomputable` es la marca que deja.
