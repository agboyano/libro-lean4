# Soluciones del capítulo 19

Soluciones de los ejercicios de [Del término a la táctica](19-tacticas-basicas.md). El código está en `codigo/Cap19_Soluciones.lean`, comprobado con la toolchain `leanprover/lean4:v4.36.0`. Casi todos los ejercicios admiten varios guiones correctos; aquí se da uno, y en algún caso una variante. Si el tuyo compila sin `sorry`, es una solución.

## Ejercicio 19.1

```lean
example (A B C : Prop) : (A → B) ∧ (A → C) → A → B ∧ C := by
  intro h
  intro a
  constructor
  · apply h.1
    exact a
  · apply h.2
    exact a
```

Tras `intro h`:

```text
A B C : Prop
h : (A → B) ∧ (A → C)
⊢ A → B ∧ C
```

Tras `intro a`:

```text
A B C : Prop
h : (A → B) ∧ (A → C)
a : A
⊢ B ∧ C
```

Tras `constructor`, dos metas:

```text
case left
A B C : Prop
h : (A → B) ∧ (A → C)
a : A
⊢ B

case right
A B C : Prop
h : (A → B) ∧ (A → C)
a : A
⊢ C
```

Dentro del primer punto, tras `apply h.1`:

```text
case left
A B C : Prop
h : (A → B) ∧ (A → C)
a : A
⊢ A
```

`h.1 : A → B` concluye `B`, que era la meta, y deja su premisa. `exact a` la cierra. En el segundo punto ocurre lo mismo con `h.2`, y la meta intermedia es otra vez `A`, ahora con la etiqueta `case right`. Después del último `exact`, no queda ninguna.

## Ejercicio 19.2

```lean
example (A B C : Prop) : (A → B → C) → (A → B) → A → C := by
  intro f g a
  apply f
  · exact a
  · apply g
    exact a

example (A B C : Prop) : A ∧ (B ∧ C) → (A ∧ B) ∧ C := by
  intro ⟨a, b, c⟩
  constructor
  · constructor
    · exact a
    · exact b
  · exact c

example (A B : Prop) : A ∧ B ↔ B ∧ A := by
  constructor
  · intro ⟨a, b⟩
    constructor
    · exact b
    · exact a
  · intro ⟨b, a⟩
    constructor
    · exact a
    · exact b
```

En el primero, `f : A → B → C` tiene dos premisas, y `apply f` deja dos metas, `A` y `B`. La segunda no es una hipótesis: hay que obtenerla con `g`.

En el segundo, el patrón `⟨a, b, c⟩` desmonta de una vez `A ∧ (B ∧ C)`, como hacía el constructor anónimo en la sección 14.3. La meta, `(A ∧ B) ∧ C`, está agrupada al revés, y por eso los `constructor` se anidan en el primer punto y no en el segundo.

En el tercero, las dos mitades son la misma prueba con los nombres cambiados: es `swap` dos veces.

## Ejercicio 19.3

```lean
example (A B C : Prop) : (A ∨ B) ∨ C → A ∨ (B ∨ C) := by
  intro h
  rcases h with (a | b) | c
  · left
    exact a
  · right
    left
    exact b
  · right
    right
    exact c

example (A B C : Prop) : (A → C) → (B → C) → A ∨ B → C := by
  intro f g s
  cases s with
  | inl a =>
    apply f
    exact a
  | inr b =>
    apply g
    exact b

example (A B C : Prop) : (A ∧ B) ∨ (A ∧ C) → A ∧ (B ∨ C) := by
  intro h
  cases h with
  | inl p =>
    obtain ⟨a, b⟩ := p
    constructor
    · exact a
    · left
      exact b
  | inr p =>
    obtain ⟨a, c⟩ := p
    constructor
    · exact a
    · right
      exact c
```

En el primero, el patrón `(a | b) | c` tiene la forma de la hipótesis y produce tres metas, una por cada manera de que `(A ∨ B) ∨ C` sea cierta. Para llegar a `B` dentro de `A ∨ (B ∨ C)` hay que elegir lado dos veces: `right` y luego `left`. Con `cases` habrían hecho falta dos, anidados.

El segundo es la regla $(\lor\text{E})$ enunciada como teorema: el `Or.elim` de la sección 14.4.

El tercero es el recíproco de `distribute`. Aquí la meta es una conjunción y se podría empezar por `constructor`; pero entonces habría que analizar `h` dos veces, una en cada mitad. Analizarla primero ahorra trabajo.

## Ejercicio 19.4

```lean
example (A : Prop) : A → ¬¬A := by
  intro a notA
  apply notA
  exact a

example (A : Prop) : ¬(A ∧ ¬A) := by
  intro ⟨a, notA⟩
  contradiction

example (A B : Prop) : ¬(A ∨ B) ↔ ¬A ∧ ¬B := by
  constructor
  · intro h
    constructor
    · intro a
      apply h
      left
      exact a
    · intro b
      apply h
      right
      exact b
  · intro ⟨notA, notB⟩ s
    cases s with
    | inl a => contradiction
    | inr b => contradiction

example (A : Prop) (em : A ∨ ¬A) (nnA : ¬¬A) : A := by
  cases em with
  | inl a => exact a
  | inr notA => contradiction
```

En el primero, `¬¬A` es `¬A → False`: el segundo nombre del `intro`, `notA`, introduce la hipótesis de esa implicación. También valdría `contradiction` en lugar de las dos últimas líneas.

En el tercero, de izquierda a derecha, cada mitad de la conjunción es una negación: se introduce su hipótesis y se usa `h`, que es lo único que concluye `False`. De derecha a izquierda, el `intro` hace dos cosas: desmonta la conjunción con el patrón e introduce la hipótesis `s : A ∨ B` de la negación.

En el cuarto, la alternativa `inr` tiene a la vez `notA : ¬A` y `nnA : ¬¬A`. Son una proposición, `¬A`, y su negación, y `contradiction` las encuentra. No ha hecho falta ningún axioma: el tercero excluido era una hipótesis.

## Ejercicio 19.5

```lean
example : ∃ n : Nat, n + n = 10 := by
  exists 5

example {α : Type} {p q : α → Prop} :
    (∀ x, p x ∧ q x) → (∀ x, p x) ∧ (∀ x, q x) := by
  intro h
  constructor
  · intro x
    exact (h x).1
  · intro x
    exact (h x).2

example {α : Type} {p q : α → Prop} :
    (∃ x, p x ∨ q x) → (∃ x, p x) ∨ (∃ x, q x) := by
  intro ⟨w, hw⟩
  cases hw with
  | inl hp =>
    left
    exists w
  | inr hq =>
    right
    exists w

example {α : Type} {r : α → α → Prop} :
    (∃ x, ∀ y, r x y) → ∀ y, ∃ x, r x y := by
  intro ⟨w, h⟩ y
  exists w
  apply h
```

En el segundo, `h x` es una conjunción, y lo más directo es tomar su proyección con un término. Con tácticas puras sería `obtain ⟨hp, _⟩ := h x` y `exact hp`: `obtain` acepta cualquier término a la derecha de `:=`, no solo un nombre.

En el tercero, como en `distribute`, hay que mirar `hw` antes de elegir lado. En las dos alternativas, `exists w` da el testigo y cierra la meta con la hipótesis recién nombrada.

En el cuarto, tras `exists w` la meta es `r w y`. `exists` no ha podido cerrarla sola, porque hace falta instanciar `h`; `apply h` lo hace, y deduce el argumento `y`.

## Ejercicio 19.6

**Primero.**

```lean
example (A B : Prop) (a : A) (b : B) : A ∧ B := by
  constructor
  · exact b
  · exact a
```

```text
Pruebas.lean:3:4: error: Type mismatch
  b
has type
  B
but is expected to have type
  A
Pruebas.lean:4:4: error: Type mismatch
  a
has type
  A
but is expected to have type
  B
```

Las metas que deja `constructor` van en el orden de los campos: primero `left`, que es `A`, y después `right`. El guion las cierra en el orden contrario. Dos errores, uno por punto: gracias al foco, el fallo del primero no impide comprobar el segundo.

```lean
example (A B : Prop) (a : A) (b : B) : A ∧ B := by
  constructor
  · exact a
  · exact b
```

**Segundo.**

```lean
example (A B C : Prop) (f : A → B) (g : B → C) (a : A) : C := by
  apply f
  apply g
  exact a
```

```text
Pruebas.lean:2:2: error: Tactic `apply` failed: could not unify the conclusion of `f`
  B
with the goal
  C

Note: The full type of `f` is
  A → B

A B C : Prop
f : A → B
g : B → C
a : A
⊢ C
```

El guion está escrito en el orden en que se *calcula* (primero `f`, luego `g`), y las tácticas van en el orden contrario, de la meta hacia las hipótesis. La meta es `C`, y lo que concluye `C` es `g`.

```lean
example (A B C : Prop) (f : A → B) (g : B → C) (a : A) : C := by
  apply g
  apply f
  exact a
```

**Tercero.**

```lean
example (A B : Prop) : A ∧ (A → B) → B ∨ A := by
  intro ⟨a, f⟩
  left
  exact a
```

```text
Pruebas.lean:4:2: error: Type mismatch
  a
has type
  A
but is expected to have type
  B
```

La meta es `B ∨ A`: el lado izquierdo es `B`, no `A`. El cambio mínimo es `right`:

```lean
example (A B : Prop) : A ∧ (A → B) → B ∨ A := by
  intro ⟨a, f⟩
  right
  exact a
```

También vale conservar `left` y probar `B`, con `exact f a`. Las dos pruebas son correctas, y por la irrelevancia de pruebas, iguales.

## Ejercicio 19.7

```lean
theorem t1 (A B : Prop) : A → B → A ∧ B := by
  intro a b
  constructor
  · exact a
  · exact b

theorem t2 (A B C : Prop) (f : A → B) (g : A → C) : A → B ∧ C := by
  intro a
  constructor
  · apply f
    exact a
  · apply g
    exact a

theorem t3 (A B : Prop) : A ∧ B → A := by
  intro p
  obtain ⟨a, _⟩ := p
  exact a
```

```lean
#print t1
-- theorem t1 : ∀ (A B : Prop), A → B → A ∧ B :=
-- fun A B a b => ⟨a, b⟩

#print t2
-- theorem t2 : ∀ (A B C : Prop), (A → B) → (A → C) → A → B ∧ C :=
-- fun A B C f g a => ⟨f a, g a⟩

#print t3
-- theorem t3 : ∀ (A B : Prop), A ∧ B → A :=
-- fun A B p => And.casesOn p fun a right => a
```

Los dos primeros salen como se espera: cada `intro` es un `fun`, `constructor` es `⟨_, _⟩`, y `apply f` seguido de `exact a` es `f a`. Los parámetros de la cabecera, aquí explícitos, aparecen como los primeros argumentos del `fun`.

En el tercero uno espera `fun A B p => p.1`, o un `match`. Lean ha escrito `And.casesOn p fun a right => a`: `obtain` no usa la proyección, sino el análisis por casos de `And`, al que le pasa una función que recibe las dos componentes y devuelve la primera. A la que no nombramos, Lean la ha llamado `right`, por el campo. Da igual por dos razones. Una, la de siempre: son dos pruebas de la misma proposición. La otra, que en este caso ni siquiera hace falta la irrelevancia: aplicado a un par concreto `⟨x, y⟩`, ese término se reduce a `x`, lo mismo que `p.1`.

## Ejercicio 19.8

```lean
theorem not_not_dne (A : Prop) : ¬¬(¬¬A → A) := by
  intro h
  apply h
  intro nnA
  exfalso
  apply nnA
  intro a
  apply h
  intro _
  exact a
```

La idea es la de `not_not_excluded_middle`. Tras `intro h` la meta es `False`, y solo `h` la concluye. `apply h` pide probar `¬¬A → A`; se introduce `nnA`:

```text
A : Prop
h : ¬(¬¬A → A)
nnA : ¬¬A
⊢ A
```

No hay de dónde sacar un `A`. Pero las hipótesis ya son contradictorias en potencia, así que se abandona la meta con `exfalso` y se busca el absurdo. `apply nnA` pide `¬A`; `intro a` da, por fin, una prueba de `A`:

```text
A : Prop
h : ¬(¬¬A → A)
nnA : ¬¬A
a : A
⊢ False
```

Segundo uso de `h`: pide otra vez `¬¬A → A`, y ahora es trivial, porque tenemos `a`. Se introduce la hipótesis sin nombre y se entrega `a`.

```lean
theorem em_from_peirce (peirce : ∀ P Q : Prop, ((P → Q) → P) → P) (A : Prop) :
    A ∨ ¬A := by
  apply peirce (A ∨ ¬A) False
  intro k
  right
  intro a
  apply k
  left
  exact a
```

La ley de Peirce se instancia con `P := A ∨ ¬A` y `Q := False`. Aquí `apply` no podría deducir `Q`, que no aparece en la conclusión, y por eso se le dan los dos argumentos. La meta queda así:

```text
peirce : ∀ (P Q : Prop), ((P → Q) → P) → P
A : Prop
⊢ (A ∨ ¬A → False) → A ∨ ¬A
```

Es decir: suponiendo `k : ¬(A ∨ ¬A)`, probar `A ∨ ¬A`. A partir de `intro k`, el guion es el de `not_not_excluded_middle` sin sus dos primeras líneas. Peirce convierte «no es refutable» en «es cierto», que es justo lo que le falta a la lógica intuicionista.

```lean
#print axioms not_not_dne
-- 'not_not_dne' does not depend on any axioms
#print axioms em_from_peirce
-- 'em_from_peirce' does not depend on any axioms
```

Ninguno depende de axiomas: en el segundo, el principio clásico es una hipótesis, no algo que Lean dé por bueno.
