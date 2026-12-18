# Soluciones del capítulo 17

Soluciones de los ejercicios de [Pares dependientes, subtipos y `∃`](17-pares-dependientes.md). El código está en `codigo/Cap17_Soluciones.lean`, comprobado con la toolchain `leanprover/lean4:v4.36.0`. El archivo empieza con las definiciones del capítulo que las plantillas repiten: dentro de `namespace Dep`, `Vec` con `toList` y `get`, el tipo `Pos` y la relación `Twice`. Todas las pruebas son términos, y ninguna depende de axiomas.

## Ejercicio 17.1

```lean
#check (n : Nat) × Vec Bool n
-- (n : Nat) × Vec Bool n : Type
#check { n : Nat // n = 0 }
-- { n // n = 0 } : Type
#check ∃ n : Nat, n = 0
-- ∃ n, n = 0 : Prop
#check (α : Type) × (α → α)
-- (α : Type) × (α → α) : Type 1
#check ∃ α : Type, ∀ x : α, x = x
-- ∃ α, ∀ (x : α), x = x : Prop
#check { xs : List Nat // xs.length = 2 }
-- { xs // xs.length = 2 } : Type
#check Nonempty (Nat → Nat)
-- Nonempty (Nat → Nat) : Prop
#check (_ : Bool) × Fin 2
-- (_ : Bool) × Fin 2 : Type
```

Son proposiciones la tercera, la quinta y la séptima: un `∃`, otro `∃` y un `Nonempty`. Las demás son tipos de datos. La segunda y la tercera tienen las mismas dos componentes, «un `n` y una prueba de `n = 0`», y viven en universos distintos: es la diferencia entre `Subtype` y `Exists`.

El `Prod` disfrazado es la última: la segunda componente, `Fin 2`, no menciona a la primera. Contiene la misma información que `Bool × Fin 2`, aunque para Lean sea otro tipo (sección 17.1).

Sube a `Type 1` la cuarta, porque el par guarda un tipo. La quinta recorre también todos los tipos y se queda en `Prop`: es la impredicatividad. Un existencial es una proposición recorra lo que recorra.

## Ejercicio 17.2

```lean
def Vec.ofList {α : Type} : List α → (n : Nat) × Vec α n
  | [] => ⟨0, .nil⟩
  | x :: xs =>
    let ⟨n, v⟩ := Vec.ofList xs
    ⟨n + 1, .cons x v⟩

def packedToList {α : Type} (s : (n : Nat) × Vec α n) : List α :=
  s.2.toList

#eval (Vec.ofList ['x', 'y', 'z']).1
-- 3
#eval packedToList (Vec.ofList ['x', 'y', 'z'])
-- ['x', 'y', 'z']

example : packedToList (Vec.ofList [1, 2, 3]) = [1, 2, 3] := rfl
```

`Vec.ofList` es el caso típico de par dependiente: la longitud del vector no se conoce hasta recorrer la lista, así que la función la devuelve junto con él. En la segunda alternativa, el `let` desmonta el resultado de la llamada recursiva en una longitud `n` y un vector `v : Vec α n`, y el resultado es `n + 1` con un vector de esa longitud. `packedToList` solo necesita la segunda componente; `s.2` tiene tipo `Vec α s.1`, y `toList` acepta un vector de cualquier longitud.

```lean
example {α β : Type} : ∀ p : α × β, toProd (ofProd p) = p :=
  fun _ => rfl

example {α β : Type} : ∀ s : (_ : α) × β, ofProd (toProd s) = s :=
  fun _ => rfl
```

Lean despliega las dos funciones. En el primer caso llega a `(p.1, p.2) = p`. Los dos lados no son la misma expresión, y aun así `rfl` lo acepta: una estructura es igual por definición al resultado de reconstruirla a partir de sus proyecciones. Es una de las reglas con que Lean compara expresiones; el capítulo 18 las repasa. En el segundo caso ocurre lo mismo con `⟨s.1, s.2⟩ = s`. Las dos igualdades juntas dicen que `α × β` y `(_ : α) × β` contienen exactamente la misma información.

## Ejercicio 17.3

```lean
example : ∃ n : Nat, n + n = 10 := ⟨5, rfl⟩

example : ∃ n : Nat, 2 * n = n + 3 := ⟨3, rfl⟩

example : ∃ xs : List Nat, xs.reverse = [1, 2, 3] := ⟨[3, 2, 1], rfl⟩

example : ∃ x y : Nat, x * y = 12 ∧ x + y = 7 := ⟨3, 4, rfl, rfl⟩

example : ∃ f : Nat → Nat, f 0 = 1 ∧ f 1 = 0 := ⟨fun n => 1 - n, rfl, rfl⟩

example : ∀ n : Nat, ∃ m : Nat, m = n + n := fun n => ⟨n + n, rfl⟩

theorem twice_ex : ∀ n : Nat, ∃ m : Nat, Twice n m :=
  fun n => ⟨n + n, rfl⟩
```

En el cuarto, `⟨3, 4, rfl, rfl⟩` aplana tres niveles: dos existenciales y una conjunción. También sirve `⟨4, 3, rfl, rfl⟩`, y Lean no distingue una prueba de otra. En el quinto hay muchas funciones posibles; `fun n => 1 - n` aprovecha la resta truncada de `Nat` (sección 7.7), y habría valido una definida por casos. En los dos últimos, el existencial está dentro de un `∀`: la prueba es una función que, para cada `n`, calcula el testigo `n + n`. `Twice n (n + n)` se despliega en `n + n = n + n`.

## Ejercicio 17.4

```lean
def first {α : Type} : { xs : List α // 0 < xs.length } → α
  | ⟨[], h⟩ => absurd h (Nat.lt_irrefl 0)
  | ⟨x :: _, _⟩ => x

#eval first ⟨[7, 8, 9], Nat.zero_lt_succ 2⟩
-- 7
```

Es `Pos.pred` con listas. En la primera alternativa la lista es `[]`, y `h` es una prueba de `0 < [].length`. Lean calcula que `[].length` es `0`, de modo que `h` prueba `0 < 0`, y `Nat.lt_irrefl 0` lo refuta. En el `#eval`, la prueba pedida es de `0 < [7, 8, 9].length`, o sea, de `0 < 3`.

```lean
def lastIndex (n : Nat) : Fin (n + 1) := ⟨n, Nat.lt_add_one n⟩

def toSub {n : Nat} (i : Fin n) : { k : Nat // k < n } := ⟨i.val, i.isLt⟩

def ofSub {n : Nat} (s : { k : Nat // k < n }) : Fin n := ⟨s.val, s.property⟩

example {n : Nat} : ∀ i : Fin n, ofSub (toSub i) = i := fun _ => rfl

def Vec.head {α : Type} {n : Nat} (v : Vec α (n + 1)) : α :=
  v.get ⟨0, Nat.zero_lt_succ n⟩

def Vec.last {α : Type} {n : Nat} (v : Vec α (n + 1)) : α :=
  v.get (lastIndex n)

def abc : Vec Char 3 := .cons 'a' (.cons 'b' (.cons 'c' .nil))

#eval abc.head
-- 'a'
#eval abc.last
-- 'c'
```

`toSub` y `ofSub` copian las dos componentes de una estructura a la otra: `Fin n` y `{ k : Nat // k < n }` son el mismo tipo salvo los nombres, como `SizedText` y `(n : Nat) × Vec Char n`. El `example` añadido comprueba una de las dos idas y vueltas.

`Vec.head` y `Vec.last` reciben un vector de longitud `n + 1`, y por eso tienen índices que ofrecer: el `0`, que es menor que `n + 1` por `Nat.zero_lt_succ n`, y el `n`, que lo es por `Nat.lt_add_one n`. Para un vector de longitud `n` cualquiera no se podrían escribir, porque `Fin 0` está vacío. La precondición «no vacío» está en el tipo del argumento, y las pruebas se construyen a partir de ella.

## Ejercicio 17.5

```lean
section
variable {α : Type} {p q : α → Prop} {A B : Prop}

theorem ex_imp : (∀ x, p x → q x) → (∃ x, p x) → ∃ x, q x :=
  fun h ⟨w, hw⟩ => ⟨w, h w hw⟩

theorem ex_or : (∃ x, p x ∨ q x) ↔ (∃ x, p x) ∨ (∃ x, q x) :=
  Iff.intro
    (fun ⟨w, h⟩ =>
      match h with
      | Or.inl hp => Or.inl ⟨w, hp⟩
      | Or.inr hq => Or.inr ⟨w, hq⟩)
    (fun h =>
      match h with
      | Or.inl ⟨w, hp⟩ => ⟨w, Or.inl hp⟩
      | Or.inr ⟨w, hq⟩ => ⟨w, Or.inr hq⟩)

theorem ex_curry : ((∃ x, p x) → B) ↔ (∀ x, p x → B) :=
  Iff.intro
    (fun h x hx => h ⟨x, hx⟩)
    (fun h ⟨w, hw⟩ => h w hw)

theorem ex_const : (∃ _ : A, B) ↔ A ∧ B :=
  Iff.intro
    (fun ⟨a, b⟩ => ⟨a, b⟩)
    (fun ⟨a, b⟩ => ⟨a, b⟩)

theorem nonempty_iff : Nonempty α ↔ ∃ _ : α, True :=
  Iff.intro
    (fun ⟨a⟩ => ⟨a, trivial⟩)
    (fun ⟨a, _⟩ => ⟨a⟩)

end
```

**`ex_imp`.** El testigo no cambia; cambia lo que se sabe de él. La hipótesis universal se instancia en el testigo.

**`ex_or`.** En la ida, primero se desmonta el existencial y después se mira de qué lado está la disyunción: el testigo sirve para el lado que toque. En la vuelta, los patrones `Or.inl ⟨w, hp⟩` desmontan a la vez la disyunción y el existencial. `∃` se reparte sobre `∨` en los dos sentidos, como `∀` sobre `∧`; sobre `∧`, solo en uno (`ex_and`).

**`ex_curry`.** Las dos funciones son las de `not_ex_iff`, letra por letra. No es casualidad: `¬(∃ x, p x)` es `(∃ x, p x) → False`, y `∀ x, ¬p x` es `∀ x, p x → False`, así que `not_ex_iff` es `ex_curry` con `False` en el lugar de `B`. Y es la currificación de la sección 14.7: una función que recibe un par dependiente equivale a una función dependiente de dos argumentos. Es también, leída de derecha a izquierda, la regla ($\exists\text{E}$) y el tipo de `Exists.elim`.

**`ex_const`.** Si el «testigo» es una prueba de `A` y el predicado no lo menciona, el par dependiente es un par corriente de pruebas: una conjunción. Los dos sentidos se escriben igual, `fun ⟨a, b⟩ => ⟨a, b⟩`, pero cada `⟨…⟩` significa una cosa distinta: en la ida, el patrón es `Exists.intro` y el resultado es `And.intro`; en la vuelta, al revés.

**`nonempty_iff`.** El otro extremo: un testigo del que no se afirma nada. `Nonempty α` es el existencial que solo dice «hay alguno».

## Ejercicio 17.6

**1.** Se rechaza `e3`:

```lean
def e3 (h : Nonempty Bool) : Bool :=
  match h with
  | ⟨b⟩ => b
```

```text
Pruebas.lean:2:2: error(nested.lean.propRecLargeElim): Tactic `cases` failed with a nested error:
Tactic `induction` failed: recursor `Nonempty.casesOn` can only eliminate into `Prop`
```

Hace un `match` sobre una prueba de `Nonempty Bool` para devolver un `Bool`, y el constructor de `Nonempty` guarda un dato. Las otras cuatro:

```lean
def e1 (_ : ∃ n : Nat, n = 0) : Nat := 0

theorem e2 (h : ∃ n : Nat, n + 1 = 3) : ∃ m : Nat, m + 1 = 3 ∨ m = 0 :=
  match h with
  | ⟨w, hw⟩ => ⟨w, Or.inl hw⟩

def e4 (A : Prop) (h : A ↔ A) : Nat :=
  match h with
  | ⟨_, _⟩ => 0

def e5 (s : { n : Nat // n = 0 }) : Nat := s.val
```

- `e1` recibe una prueba y no la mira. Recibir no es eliminar.
- `e2` sí hace `match` sobre un existencial y usa el testigo, pero para construir otra proposición.
- `e4` elimina hacia `Nat` una prueba de `A ↔ A`. `Iff` tiene un solo constructor, que guarda dos pruebas: es la eliminación de singleton.
- `e5` no trata con ninguna prueba: un subtipo es un dato, y `.val`, una proyección corriente.

**2.** Si Lean aceptara `e3`, `e3 ⟨true⟩` sería `true` y `e3 ⟨false⟩` sería `false`. Pero los dos argumentos son pruebas de la misma proposición:

```lean
example : (⟨true⟩ : Nonempty Bool) = ⟨false⟩ := rfl
```

Tendríamos `true = false`, igual que con `side` en la sección 15.6.

**3.** Solo `Both` cumple las dos condiciones.

```lean
inductive Two (A : Prop) : Prop where
  | left (a : A) : Two A
  | right (a : A) : Two A

inductive Both (A B : Prop) : Prop where
  | mk (a : A) (b : B) : Both A B

inductive Tagged (A : Prop) : Prop where
  | mk (tag : Bool) (a : A) : Tagged A

def fromBoth (A B : Prop) (h : Both A B) : Nat :=
  match h with
  | .mk _ _ => 0
```

`Two` tiene dos constructores, aunque los dos guarden solo pruebas: es `A ∨ A`, y un `match` podría distinguir el lado. `Tagged` tiene un constructor, pero guarda un `Bool`: es un existencial sobre `Bool`, y un `match` podría sacar la etiqueta. Lean rechaza los dos intentos con el mensaje de siempre:

```lean
def fromTwo (A : Prop) (h : Two A) : Nat :=
  match h with
  | .left _ => 0
  | .right _ => 1
```

```text
Pruebas.lean:12:2: error(nested.lean.propRecLargeElim): Tactic `cases` failed with a nested error:
Tactic `induction` failed: recursor `Two.casesOn` can only eliminate into `Prop`
```

```lean
def fromTagged (A : Prop) (h : Tagged A) : Bool :=
  match h with
  | .mk tag _ => tag
```

```text
Pruebas.lean:12:2: error(nested.lean.propRecLargeElim): Tactic `cases` failed with a nested error:
Tactic `induction` failed: recursor `Tagged.casesOn` can only eliminate into `Prop`
```

(Los números de línea son los de un archivo que contiene antes las tres declaraciones.) `Both` es `And` con otro nombre, y `fromBoth` se acepta como se aceptaba `fromAnd`.

## Ejercicio 17.7

```lean
section
variable {α : Type} {p : α → Prop}

theorem not_all_not : (∃ x, p x) → ¬∀ x, ¬p x :=
  fun ⟨w, hw⟩ h => h w hw

theorem all_to_ex (a : α) : (∀ x, p x) → ∃ x, p x :=
  fun h => ⟨a, h a⟩

theorem not_not_ex : ¬¬(∃ x, p x) ↔ ¬∀ x, ¬p x :=
  Iff.intro
    (fun h k => h (fun ⟨w, hw⟩ => k w hw))
    (fun h k => h (fun x hx => k ⟨x, hx⟩))

theorem not_all_ex_not (dne : ∀ A : Prop, ¬¬A → A) : ¬(∀ x, p x) → ∃ x, ¬p x :=
  fun h =>
    dne (∃ x, ¬p x) (fun k =>
      h (fun x => dne (p x) (fun npx => k ⟨x, npx⟩)))

end
```

**1.** `not_all_not` enfrenta el testigo con la hipótesis universal instanciada en él. `all_to_ex` necesita el elemento `a` porque un existencial exige un testigo, y un `∀` no proporciona ninguno: si `α` está vacío, `∀ x, p x` es verdad por vacuidad y `∃ x, p x` es falso. Sin `a` el enunciado no es demostrable. En lógica clásica se suele dar por supuesto que el dominio no está vacío; aquí hay que decirlo.

**2.** `not_not_ex` es `not_ex_iff` con una negación más en cada lado. Las dos funciones interiores, `fun ⟨w, hw⟩ => k w hw` y `fun x hx => k ⟨x, hx⟩`, son las de aquel teorema. El enunciado dice que `¬∀ x, ¬p x` equivale a la doble negación del existencial, y no al existencial: sin la doble negación haría falta sacar un testigo de la nada.

**3.** Léela de fuera adentro. Para obtener `∃ x, ¬p x` se pide a `dne` que elimine su doble negación: basta refutar `k : ¬∃ x, ¬p x`. Para ello se usa `h`, que refuta `∀ x, p x`, y hay que darle una prueba de `∀ x, p x`. Dado un `x`, la prueba de `p x` se obtiene otra vez con `dne`: si `npx : ¬p x`, entonces `⟨x, npx⟩` es un contraejemplo, y `k` dice que no los hay.

La demostración no construye ningún contraejemplo: el único `⟨x, npx⟩` que aparece está dentro de una hipótesis que se refuta. El testigo del resultado lo «proporciona» `dne`, que es una hipótesis. Mientras `dne` sea una hipótesis, el teorema es constructivo y dice solo que un principio clásico implica otro; el día que se le pase una prueba real de la doble negación, esa prueba vendrá de un axioma (capítulo 25).

## Ejercicio 17.8

```lean
def choice_sub {α β : Type} {r : α → β → Prop} :
    ((x : α) → { y : β // r x y }) → { f : α → β // ∀ x, r x (f x) } :=
  fun g => ⟨fun x => (g x).val, fun x => (g x).property⟩

theorem ex_fun {α β : Type} {r : α → β → Prop} :
    (∃ f : α → β, ∀ x, r x (f x)) → ∀ x, ∃ y, r x y :=
  fun ⟨f, h⟩ x => ⟨f x, h x⟩
```

**1.** `g` devuelve, para cada `x`, un subtipo: un `y` y una prueba. La función que se pide es la que se queda con los `y`, `fun x => (g x).val`, y la prueba de que cumple lo debido es la que se queda con las pruebas, `fun x => (g x).property`. Es convertir una función que devuelve pares en un par de funciones, como en `all_and` (sección 16.4), con la diferencia de que aquí el tipo de la segunda función menciona a la primera.

**2.** Dado el par `⟨f, h⟩` y un `x`, el testigo es `f x`.

**3.** El intento:

```lean
def pickY {α β : Type} {r : α → β → Prop} (h : ∀ x, ∃ y, r x y) : α → β :=
  fun x => match h x with | ⟨y, _⟩ => y
```

```text
Pruebas.lean:2:11: error(nested.lean.propRecLargeElim): Tactic `cases` failed with a nested error:
Tactic `induction` failed: recursor `Exists.casesOn` can only eliminate into `Prop`
```

Para construir la función `f : α → β` hay que producir, para cada `x`, un *dato* de tipo `β`, y lo único que se tiene es una prueba de `∃ y, r x y`. Extraer de ella el `y` es eliminar un existencial hacia `Type`: la restricción de eliminación. `choice_sub` no tropieza porque su hipótesis entrega subtipos, y de un subtipo el dato se saca con `.val`.

El enunciado con `∃` es el *axioma de elección* de las matemáticas: si para cada `x` hay algún `y`, existe una función que elige uno para cada `x`. El ejercicio muestra las dos caras. Cuando «hay un `y`» significa que alguien lo entrega como dato, la elección es un programa de una línea y no hay nada que postular. Cuando significa solo que existe, hace falta un principio nuevo, y en Lean ese principio es el axioma `Classical.choice` de la sección 17.6. El capítulo 25 presenta `Classical.choose`, con el que este enunciado se demuestra en una línea.
