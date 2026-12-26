# Apéndice C. Chuleta de tácticas

Todas las tácticas del libro: qué hace cada una, qué término construye y dónde se explica. Una táctica es un programa que rellena el hueco de una meta con un trozo de término (sección 19.1); la columna «Término» dice cuál, y es la mejor manera de recordar qué hace.

Los ejemplos están en `codigo/ApendiceC.lean`, comprobados con Lean 4.36.0; en ellos `A`, `B` y `C` son proposiciones cualesquiera. Las tácticas del apartado C.8 son de Mathlib y sus ejemplos están en `codigo-mathlib/LibroMathlib/Cap26.lean`.

En las tablas, `☐` es el hueco que queda por rellenar: la meta nueva.

## C.1 Cómo elegir

| La meta es… | Para demostrarla | Si es una hipótesis `h`, para usarla |
|---|---|---|
| `A → B` | `intro a` | `apply h`, o `have b := h a` |
| `∀ x, p x` | `intro x` | `apply h`, o `have := h a` |
| `A ∧ B` | `constructor` | `obtain ⟨a, b⟩ := h` |
| `A ↔ B` | `constructor` | `h.mp`, `h.mpr`, `rw [h]` |
| `A ∨ B` | `left` o `right` | `cases h with` |
| `∃ x, p x` | `exists w` (con Mathlib, `use w`) | `obtain ⟨w, hw⟩ := h` |
| `¬A` | `intro a` | `apply h`, `exact absurd a h` |
| `False` | — | `contradiction`, `cases h` |
| `True` | `trivial` | no sirve de nada |
| `a = b` | `rfl`, `rw`, `simp`, `calc` | `rw [h]`, `subst h` |
| una cuenta con números concretos | `decide` | |
| una (des)igualdad lineal en `Nat` o `Int` | `omega` | |
| algo sobre un tipo inductivo | `induction x with` | `cases h with` |

En las nueve primeras filas hay tres sitios donde se elige algo, y la elección puede salir mal: el lado (`left` o `right`), el testigo (`exists w`) y la hipótesis que se aplica (`apply h`). Son *decisiones* (sección 19.7). Lo demás son pasos reversibles, que no cambian una meta demostrable por otra que no lo es, y conviene darlos primero. `have` va hacia delante (sección 20.4): añade una hipótesis y no toca la meta.

Y, para cerrar una meta con automatización, de lo más específico a lo más general (sección 21.9): `rfl`, `decide`, `simp`, `omega`, `simp` seguido de `omega`, `grind`. Si ninguna sirve, hace falta una idea: un `have`, un lema auxiliar o una inducción.

## C.2 Estructura de una prueba

| Táctica | Qué hace | Término | Sección |
|---|---|---|---|
| `by t₁; t₂ …` | abre un bloque de tácticas donde se espera un término | el que construyan las tácticas | 19.1 |
| `exact e` | cierra la meta con el término `e` | `e` | 19.2 |
| `intro a` | pasa la premisa de `→`, o la variable de `∀`, al contexto | `fun a => ☐` | 19.2 |
| `apply f` | cambia la meta por las premisas de `f` | `f ☐ … ☐` | 19.2 |
| `assumption` | cierra con una hipótesis del contexto | esa hipótesis | 19.2 |
| `constructor` | aplica el constructor del tipo de la meta | `And.intro ☐ ☐`, `Iff.intro ☐ ☐`… | 19.3 |
| `· t` | enfoca la primera meta; debe quedar cerrada | — | 19.3 |
| `case nombre => t` | enfoca la meta con ese nombre | — | 19.3 |
| `t₁ <;> t₂` | aplica `t₂` a todas las metas que deja `t₁` | — | 19.3 |
| `have h : P := e` | añade una hipótesis `h : P`; sin nombre se llama `this` | `have h := e; ☐` | 20.4 |
| `show P` | declara la meta, o la cambia por otra igual por definición | el mismo | 20.4 |
| `trivial` | cierra metas inmediatas (`True`, una hipótesis, `rfl`) | `True.intro`… | 19.3 |

```lean
example (a : A) : A := by exact a
example : A → A := by intro a; exact a
example (f : A → B) (a : A) : B := by apply f; exact a
example (a : A) (_ : B) : A := by assumption
example (a : A) (b : B) : A ∧ B := by
  constructor
  · exact a
  · exact b
example (a : A) (b : B) : A ∧ B := by
  constructor
  case left => exact a
  case right => exact b
example (a : A) : A ∧ A := by constructor <;> exact a
example (a : A) (f : A → B) : B := by
  have b : B := f a
  exact b
example (n : Nat) : n + 0 = n := by
  show n = n
  rfl
example : True := by trivial
```

## C.3 Conectivas y cuantificadores

| Táctica | Qué hace | Término | Sección |
|---|---|---|---|
| `left`, `right` | elige un lado de una disyunción | `Or.inl ☐`, `Or.inr ☐` | 19.4 |
| `cases h with \| c₁ … => … \| c₂ … => …` | análisis por casos, una meta por constructor | `match h with …` (`T.casesOn`) | 19.4 |
| `obtain ⟨a, b⟩ := h` | descompone `h` con un patrón; `a \| b` para disyunciones | `match h with \| ⟨a, b⟩ => ☐` | 19.4 |
| `rcases h with patrón` | como `obtain`, con patrones anidados | varios `match` | 19.4 |
| `intro ⟨a, b⟩` | `intro` y descomposición a la vez | `fun ⟨a, b⟩ => ☐` | 19.4 |
| `exfalso` | cambia la meta por `False` | `False.elim ☐` | 19.5 |
| `contradiction` | cierra si el contexto tiene `False`, o `P` y `¬P` | `False.elim (hnp hp)`… | 19.5 |
| `exists w` | da el testigo de un `∃` e intenta cerrar lo que queda | `⟨w, ☐⟩` | 19.6 |
| `by_cases h : p` | dos metas: una con `h : p`, otra con `h : ¬p` | `if h : p then ☐ else ☐`, o `Classical.em` | 23.8, 25.5 |

`by_cases` es constructiva si hay una instancia de `Decidable p`, y usa los tres axiomas si no la hay (sección 25.6).

```lean
example (a : A) : A ∨ B := by left; exact a
example (b : B) : A ∨ B := by right; exact b
example (h : A ∨ B) : B ∨ A := by
  cases h with
  | inl a => right; exact a
  | inr b => left; exact b
example (h : A ∧ B) : B ∧ A := by
  obtain ⟨a, b⟩ := h
  exact ⟨b, a⟩
example (h : A ∧ B ∨ C) : B ∨ C := by
  rcases h with ⟨_, b⟩ | c
  · left; exact b
  · right; exact c
example : A ∧ B → B := by
  intro ⟨_, b⟩
  exact b
example (a : A) (na : ¬A) : B := by
  exfalso
  exact na a
example (a : A) (na : ¬A) : B := by contradiction
example : ∃ n : Nat, n * n = 49 := by exists 7
example (p : Nat → Prop) (h : ∀ n, p n) : p 7 := by apply h
example (p : Prop) (h : ¬¬p) : p := by
  by_cases hp : p
  · exact hp
  · exact absurd hp h
```

## C.4 Igualdad y reescritura

| Táctica | Qué hace | Término | Sección |
|---|---|---|---|
| `rfl` | cierra `a = b` si los dos lados son iguales por cálculo | `Eq.refl a` | 21.1 |
| `rw [h]` | con `h : l = r`, cambia `l` por `r` en la meta; después prueba `rfl` | `Eq.mpr (congrArg … h) ☐` | 20.1 |
| `rw [← h]` | lo mismo, de derecha a izquierda | con `h.symm` | 20.1 |
| `rw [h] at k` | reescribe en la hipótesis `k` | | 20.1 |
| `rw [f]` | reescribe con las ecuaciones de la definición `f` | | 20.5 |
| `calc a = b := p₁` / `_ = c := p₂` | cadena de pasos, cada uno con su prueba | `Eq.trans p₁ p₂` (`Trans`) | 20.3 |
| `unfold f` | despliega la definición de `f` | paso δ; el mismo término | 20.5 |
| `subst h` | con `h : x = e`, elimina la variable `x` | `h ▸ ☐` | 20.5 |
| `congr` | reduce `f a = f b` a `a = b` | una sustitución; equivale a `congrArg f ☐` | 20.5 |

`rw` reescribe todas las apariciones de la primera instancia que encuentra, no reescribe dentro de un `fun` ni de un `∀` (para eso, `simp only`), y solo reescribe con igualdades y equivalencias, no con desigualdades. Sus mensajes de error están en la sección 20.2.

```lean
example : 2 + 2 = 4 := by rfl
example (a b : Nat) (h : a = b) : a + 1 = b + 1 := by rw [h]
example (a b : Nat) (h : a = b) : b + 1 = a + 1 := by rw [← h]
example (a b : Nat) (h : a = b) (k : a < 3) : b < 3 := by
  rw [h] at k
  exact k
example (a b c : Nat) (h₁ : a = b) (h₂ : b = c) : a = c := by
  calc a = b := h₁
    _ = c := h₂
def double (n : Nat) : Nat := n + n
example (n : Nat) : double n = n + n := by
  unfold double
  rfl
example (a b : Nat) (h : a = b) (k : a < 3) : b < 3 := by
  subst h
  exact k
example (f : Nat → Nat) (a b : Nat) (h : a = b) : f a = f b := by
  congr
```

## C.5 Automatización

| Táctica | Qué hace | Término | Axiomas observados | Sección |
|---|---|---|---|---|
| `decide` | evalúa el procedimiento de decisión de una proposición cerrada | `of_decide_eq_true rfl` | ninguno | 21.2 |
| `simp` | reescribe repetidamente con los lemas marcados `@[simp]` | `of_eq_true (…)` | `propext`; a veces los tres | 21.4 |
| `simp only [l₁, l₂]` | lo mismo, solo con los lemas de la lista | | los de esos lemas | 21.4 |
| `simp [f, h]` | añade al conjunto la definición `f` y la hipótesis `h` | | | 21.4 |
| `simp at h` | simplifica una hipótesis | | | 21.4 |
| `simp?` | como `simp`, y dice qué `simp only` lo sustituye | | | 21.4 |
| `omega` | decide (des)igualdades lineales sobre `Nat` e `Int`, con las hipótesis | un certificado aritmético | `propext`, `Quot.sound` | 21.5 |
| `grind` | búsqueda general por refutación: congruencia, casos, aritmética | por contradicción | los tres | 21.6 |

La columna de axiomas es lo que hemos observado con v4.36.0 (sección 25.8), y no una garantía. Si importa, pregunta con `#print axioms`.

```lean
example : 17 * 3 = 51 := by decide
example (xs : List Nat) : (xs ++ []).length = xs.length := by simp
example (xs : List Nat) : (xs ++ []).length = xs.length := by
  simp only [List.append_nil]
example (n : Nat) : double n = 2 * n := by
  simp [double]
  omega
example (a b : Nat) (h : a < b) : a + 1 ≤ b := by omega
example (a b : Nat) (f : Nat → Nat) (h : a = b) : f a = f b := by grind
```

Ninguna hace inducción. En una prueba que deba durar, `simp only` es preferible a `simp` (sección 21.4).

## C.6 Inducción y análisis por casos

| Táctica | Qué hace | Término | Sección |
|---|---|---|---|
| `induction x with \| c₁ … => … \| c₂ … ih => …` | una meta por constructor; `ih` por cada argumento recursivo | el recursor, `T.rec` | 22.3 |
| `induction x generalizing y` | la hipótesis de inducción cuantifica sobre `y` | recursor con un `motive` más fuerte | 22.5 |
| `induction h with` (con `h : P a`) | inducción sobre la derivación de un predicado inductivo | `P.rec` | 23.3 |
| `cases h` (con `h : P a`) | inversión: solo quedan las reglas compatibles con los índices | `P.casesOn` | 23.3 |
| `cases hv : e with` | casos sobre una expresión, recordando la igualdad `hv : e = …` | | 23.8 |
| `fun_induction f x` | inducción con la forma de la definición de `f`: un caso por rama | `f.induct` | 22.7 |
| `fun_cases f x` | casos por las ramas de `f`, sin hipótesis de inducción | `f.fun_cases` | 24.2 |
| `\| @c a b … ih => …` | en una alternativa, nombra también los argumentos implícitos | | 24.5 |

```lean
theorem zero_add (n : Nat) : 0 + n = n := by
  induction n with
  | zero => rfl
  | succ k ih => rw [Nat.add_succ, ih]

def sumTo : Nat → Nat
  | 0 => 0
  | n + 1 => (n + 1) + sumTo n

theorem sumTo_ge (n : Nat) : n ≤ sumTo n := by
  fun_induction sumTo n with
  | case1 => exact Nat.le_refl 0
  | case2 n ih => omega

def clamp (n : Nat) : Nat := if n > 10 then 10 else n

theorem clamp_le (n : Nat) : clamp n ≤ 10 := by
  fun_cases clamp n with
  | case1 h => exact Nat.le_refl 10
  | case2 h => omega

inductive IsEven : Nat → Prop where
  | zero : IsEven 0
  | add_two (n : Nat) (h : IsEven n) : IsEven (n + 2)

example : ¬ IsEven 1 := by
  intro h
  cases h
```

Se induce sobre la variable en la que la función hace recursión (sección 22.4). Si la hipótesis de inducción resulta demasiado débil, hay que generalizar (sección 22.5) o buscar un lema auxiliar (sección 22.8). `induction` exige que los índices del predicado sean variables (sección 23.3).

## C.7 Herramientas

| Táctica u orden | Qué hace | Sección |
|---|---|---|
| `sorry` | cierra cualquier meta con el axioma `sorryAx`; deja un aviso | 19.9 |
| `show_term t` | ejecuta `t` y muestra el término que ha construido | 19.8 |
| `exact?` | busca en la biblioteca un lema que cierre la meta | 20.6, 26.6 |
| `#print axioms nombre` | lista los axiomas de los que depende un teorema | 19.9, 25.8 |
| `#print nombre` | muestra el término de un teorema | 19.8 |
| `decreasing_by t` | demuestra que una recursión decrece (no es una táctica: es una cláusula de `def`) | 21.8 |

```lean
example (a : A) (b : B) : A ∧ B := by
  show_term constructor <;> assumption

theorem unfinished : A → A := by sorry
```

El primero responde `Try this: exact ⟨a, b⟩`. El segundo compila con el aviso `declaration uses 'sorry'`, y `#print axioms unfinished` lo delata.

## C.8 Tácticas de Mathlib

Solo con `import Mathlib` (capítulo 26).

| Táctica | Qué hace | Lo que no hace | Sección |
|---|---|---|---|
| `ring` | igualdades que se siguen de las leyes de un anillo conmutativo | desigualdades; no usa hipótesis | 26.4 |
| `norm_num` | cuentas con números concretos, también en `ℝ`; primalidad | enunciados con variables | 26.4 |
| `linarith` | (des)igualdades lineales a partir de las hipótesis, en `ℚ`, `ℝ`… | deducir algo de un producto (p. ej. `0 ≤ a ^ 2`) | 26.4 |
| `use w` | da el testigo de un `∃`; prueba `rfl` con lo que queda | | 26.5 |
| `by_contra h` | supone la negación de la meta; la meta pasa a ser `False` | | 26.5 |
| `push Not` | empuja las negaciones hacia dentro; `at h` para una hipótesis | | 26.5 |
| `ext x` | reduce una igualdad de funciones o conjuntos a sus componentes | | 26.5 |
| `exact?`, `apply?`, `rw?` | buscan lemas que cierran, se aplican o reescriben | pruebas de más de un paso | 26.6 |

`push Not` se llamaba `push_neg`, nombre que en Mathlib `v4.36.0` sigue funcionando con un aviso de obsolescencia. `by_contra h` equivale a `apply Classical.byContradiction; intro h`, y `ext x` sobre funciones, a `apply funext; intro x`: las dos se pueden escribir sin Mathlib (secciones 25.3 y 25.5).

## C.9 Tácticas que el libro nombra y no usa

Aparecen en mensajes de Lean o en documentación, y conviene reconocerlas:

| Táctica | Qué es | Dónde se menciona |
|---|---|---|
| `rewrite` | `rw` sin el `rfl` final | 20.1 |
| `native_decide` | `decide` evaluado con código compilado; añade un axioma propio | 25.8 |
| `ring_nf` | la forma normal de `ring`, sin cerrar la meta | 26.4 |
