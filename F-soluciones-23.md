# Soluciones del capítulo 23

Soluciones de los ejercicios de [Proposiciones definidas inductivamente](23-predicados-inductivos.md). El código está en `codigo/Cap23_Soluciones.lean`, comprobado con la toolchain `leanprover/lean4:v4.36.0`; el archivo importa `Cap23`.

## Ejercicio 23.1

```lean
theorem isEven_six : IsEven 6 :=
  .add_two 4 (.add_two 2 (.add_two 0 .zero))

example : IsEven 6 := by
  apply IsEven.add_two
  apply IsEven.add_two
  apply IsEven.add_two
  exact IsEven.zero
```

Tres usos de `add_two` sobre `zero`: la derivación de `IsEven n` tiene tantos `add_two` como la mitad de `n`.

```lean
theorem not_isEven_five : ¬ IsEven 5 := by
  intro h
  cases h with
  | add_two _ h =>
    cases h with
    | add_two _ h => cases h
```

Hacen falta tres `cases`. Cada inversión por `add_two` resta dos: de `IsEven 5` a `IsEven 3`, y de ahí a `IsEven 1`.

```text
case add_two
h : IsEven (0 + 3)
⊢ False
```

```text
case add_two.add_two
h : IsEven (0 + 1)
⊢ False
```

La tercera inversión no deja ningún caso. Con un impar `2 * k + 1` harían falta `k + 1`. Para probar de una vez que ningún impar es par no sirve encadenar inversiones: hace falta una inducción, como la del ejercicio 23.3.

## Ejercicio 23.2

```lean
inductive IsOdd : Nat → Prop where
  | one : IsOdd 1
  | add_two (n : Nat) (h : IsOdd n) : IsOdd (n + 2)

theorem isOdd_three : IsOdd 3 := .add_two 1 .one

theorem not_isOdd_zero : ¬ IsOdd 0 := by
  intro h
  cases h
```

Las mismas reglas que `IsEven`, empezando en `1`. `IsOdd 0` no sale de ninguna: `0` no es `1` ni es de la forma `n + 2`.

```lean
theorem IsOdd.of_isEven {n : Nat} (h : IsEven n) : IsOdd (n + 1) := by
  induction h with
  | zero => exact .one
  | add_two n _ ih => exact .add_two _ ih

theorem IsEven.of_isOdd {n : Nat} (h : IsOdd n) : IsEven (n + 1) := by
  induction h with
  | one => exact .add_two 0 .zero
  | add_two n _ ih => exact .add_two _ ih
```

Las dos por inducción sobre la derivación, que se traduce regla a regla: la derivación de `IsOdd (n + 1)` tiene la misma forma que la de `IsEven n`, con `one` donde estaba `zero`. En el paso, la meta es `IsOdd (n + 2 + 1)`, que se calcula a `IsOdd (n + 1 + 2)`, la conclusión de `add_two` aplicada a `ih`.

## Ejercicio 23.3

Inducción sobre la derivación `h`, no sobre `n`: así los casos van de dos en dos, como la propiedad.

```lean
theorem IsEven.not_succ {n : Nat} (h : IsEven n) : ¬ IsEven (n + 1) := by
  induction h with
  | zero => exact not_isEven_one
  | add_two n _ ih =>
    intro h'
    exact ih h'.of_add_two
```

```text
case zero
n : Nat
⊢ ¬IsEven (0 + 1)
```

Es `not_isEven_one`.

```text
case add_two
n✝ n : Nat
h✝ : IsEven n
ih : ¬IsEven (n + 1)
⊢ ¬IsEven (n + 2 + 1)
```

Supuesto `h' : IsEven (n + 2 + 1)`, que es `IsEven (n + 1 + 2)`, la inversión `of_add_two` da `IsEven (n + 1)`, que contradice `ih`. La prueba combina las dos técnicas de la sección 23.3: inducción sobre la derivación que se tiene, inversión de la que se supone.

## Ejercicio 23.4

```lean
theorem Le.succ_succ {m n : Nat} (h : Le m n) : Le (m + 1) (n + 1) := by
  induction h with
  | refl => exact .refl
  | step _ ih => exact .step ih

theorem Le.exists_add {m n : Nat} (h : Le m n) : ∃ k, n = m + k := by
  induction h with
  | refl => exact ⟨0, rfl⟩
  | step _ ih =>
    obtain ⟨k, hk⟩ := ih
    exact ⟨k + 1, by omega⟩
```

En la segunda, el testigo `k` cuenta los `step` de la derivación:

```text
case step
m n n✝ : Nat
h✝ : Le m n✝
ih : ∃ k, n✝ = m + k
⊢ ∃ k, n✝ + 1 = m + k
```

Para la tercera, la inversión directa no termina:

```lean
example (n : Nat) : ¬ Le (n + 1) n := by
  intro h
  cases h
```

```text
Pruebas.lean:5:38: error: unsolved goals
case step
n✝ : Nat
h✝ : Le (n✝ + 1 + 1) n✝
⊢ False
```

`cases` descarta la regla `refl`, que exigiría `n = n + 1`. Pero `step` encaja si `n` es un sucesor `n✝ + 1`, y deja `Le (n✝ + 2) n✝`: una hipótesis parecida, pero con la distancia aumentada, de modo que una inducción sobre `n` no puede usarla directamente (haría falta antes el lema `Le (m + 1) n → Le m n`). Es más corto traducir a aritmética con el lema anterior:

```lean
theorem Le.not_succ_self (n : Nat) : ¬ Le (n + 1) n := by
  intro h
  obtain ⟨k, hk⟩ := h.exists_add
  omega
```

```text
n : Nat
h : Le (n + 1) n
k : Nat
hk : n = n + 1 + k
⊢ False
```

`hk` es imposible, y `omega` lo ve.

## Ejercicio 23.5

```lean
inductive MyAnd (a b : Prop) : Prop where
  | intro (ha : a) (hb : b) : MyAnd a b

theorem myAnd_iff (a b : Prop) : MyAnd a b ↔ a ∧ b := by
  constructor
  · intro h
    cases h with
    | intro ha hb => exact ⟨ha, hb⟩
  · intro ⟨ha, hb⟩
    exact .intro ha hb
```

Una regla con dos premisas. En la ida, `cases` sobre `MyAnd a b` da las dos; en la vuelta, el patrón `⟨ha, hb⟩` hace lo mismo con `a ∧ b`.

```lean
theorem MyEq.trans {α : Type} {a b c : α} (h₁ : MyEq a b) (h₂ : MyEq b c) : MyEq a c := by
  cases h₂
  exact h₁
```

La inversión de `h₂ : MyEq b c` identifica `c` con `b`, y la meta pasa a ser `MyEq a b`. Vale invertir cualquiera de las dos: en ambas el índice es una variable. (En `Le.trans` la elección importaba porque era una inducción.)

```lean
#check @MyAnd.rec
-- @MyAnd.rec : {a b : Prop} →
--   {motive : MyAnd a b → Sort u_1} → ((ha : a) → (hb : b) → motive ⋯) → (t : MyAnd a b) → motive t
```

El `motive` de `MyAnd.rec` va a `Sort u_1`; el de `MyOr.rec`, a `Prop`. De una prueba de `MyAnd a b` se puede extraer un dato; de una de `MyOr a b`, solo otra prueba. Es la eliminación de singleton de la sección 17.6: `MyAnd` tiene un solo constructor y todos sus argumentos son pruebas, así que una prueba de `MyAnd a b` no esconde ninguna información que un programa pudiera aprovechar. `MyOr` tiene dos constructores, y saber cuál se usó sería un bit de información sacado de una prueba, que es lo que la restricción de eliminación prohíbe.

## Ejercicio 23.6

De `Le` a `Star`, por inducción sobre la derivación de `Le`:

```lean
theorem star_of_le {m n : Nat} (h : Le m n) : Star Next m n := by
  induction h with
  | refl => exact .refl m
  | step _ ih => exact ih.trans (.single (.intro _))
```

```text
case step
m n n✝ : Nat
h✝ : Le m n✝
ih : Star Next m n✝
⊢ Star Next m (n✝ + 1)
```

Hay una cadena de `m` a `n✝` y falta un paso más *al final*. La regla `Star.step` los añade al principio, así que se construye la cadena de un paso, `Star.single (Next.intro n✝)`, y se une con `Star.trans`.

De `Star` a `Le`, por inducción sobre la cadena:

```lean
theorem le_of_star {m n : Nat} (h : Star Next m n) : Le m n := by
  induction h with
  | refl a => exact .refl
  | step h rest ih =>
    cases h
    exact Le.trans (.step .refl) ih
```

```text
case step
m n a✝ b✝ c✝ : Nat
h : Next a✝ b✝
rest : Star Next b✝ c✝
ih : Le b✝ c✝
⊢ Le a✝ c✝
```

`h : Next a✝ b✝` es un paso, y su inversión dice cuál: la única regla de `Next` obliga a que `b✝` sea `a✝ + 1`.

```text
case step.intro
m n a✝ c✝ : Nat
rest : Star Next (a✝ + 1) c✝
ih : Le (a✝ + 1) c✝
⊢ Le a✝ c✝
```

Ahora el paso que falta está *al principio*: `Le a✝ (a✝ + 1)`, que es `.step .refl`, seguido de `ih`, con `Le.trans`.

Las dos relaciones describen lo mismo con las reglas montadas en sentidos opuestos, y por eso cada dirección necesita la transitividad de la otra. Elegir por qué extremo crece una relación inductiva determina qué pruebas serán directas; es una decisión de diseño parecida a la de en qué argumento hace recursión una función.

## Ejercicio 23.7

```lean
example : BigStep sampleEnv (.div (.sub (.var "x") (.var "y")) (.num 3)) 1 :=
  .div (.sub (.var "x" 5 rfl) (.var "y" 2 rfl)) (.num 3) (by decide)
```

La derivación sigue la forma de la expresión. La regla `div` pide una tercera premisa, `3 ≠ 0`, que es decidible. El valor que resulta es `(5 - 2) / 3`, que se calcula a `1`.

```lean
theorem BigStep.var_inv {env : Env} {name : String} {v : Int}
    (h : BigStep env (.var name) v) : env name = some v := by
  cases h with
  | var _ _ h => exact h

theorem BigStep.add_inv {env : Env} {a b : Expr} {v : Int} (h : BigStep env (.add a b) v) :
    ∃ x y, BigStep env a x ∧ BigStep env b y ∧ v = x + y := by
  cases h with
  | add ha hb => exact ⟨_, _, ha, hb, rfl⟩
```

Cada forma de expresión es la conclusión de una sola regla, así que la inversión deja siempre un caso y entrega sus premisas. En el segundo, `cases` sustituye además `v` por `x + y`, y la igualdad que pide el enunciado es `rfl`. Lemas así se llaman *lemas de inversión*; enunciarlos aparte es útil cuando se van a usar muchas veces o desde un término.

## Ejercicio 23.8

Con `induction hv` a secas, la hipótesis de inducción del caso `add` es:

```text
case add
env : Env
e : Expr
v w : Int
a✝ b✝ : Expr
x✝ y✝ : Int
ha : BigStep env a✝ x✝
hb : BigStep env b✝ y✝
iha : BigStep env a✝ w → x✝ = w
ihb : BigStep env b✝ w → y✝ = w
hw : BigStep env (a✝.add b✝) w
⊢ x✝ + y✝ = w
```

`iha` habla del `w` del enunciado, el valor de la suma entera. Pero las partes valdrán otra cosa, y lo que haría falta es poder usar `iha` con el valor que la segunda derivación atribuya a `a✝`. Es el problema de la sección 22.5: hay que generalizar `w`.

```lean
theorem bigStep_det {env : Env} {e : Expr} {v w : Int}
    (hv : BigStep env e v) (hw : BigStep env e w) : v = w := by
  induction hv generalizing w with
  | num n =>
    cases hw
    rfl
  | var name v h =>
    cases hw with
    | var _ _ h' =>
      rw [h] at h'
      cases h'
      rfl
  | add ha hb iha ihb =>
    cases hw with
    | add ha' hb' => rw [iha ha', ihb hb']
  | sub ha hb iha ihb =>
    cases hw with
    | sub ha' hb' => rw [iha ha', ihb hb']
  | mul ha hb iha ihb =>
    cases hw with
    | mul ha' hb' => rw [iha ha', ihb hb']
  | div ha hb hy iha ihb =>
    cases hw with
    | div ha' hb' hy' => rw [iha ha', ihb hb']
```

En cada caso se sabe con qué regla terminó la primera derivación, y por tanto qué forma tiene la expresión. La segunda derivación, `hw`, es sobre la misma expresión: su inversión solo deja la misma regla. En el caso `add`:

```text
case add.add
env : Env
e : Expr
v : Int
a✝ b✝ : Expr
x✝¹ y✝¹ : Int
ha : BigStep env a✝ x✝¹
hb : BigStep env b✝ y✝¹
iha : ∀ {w : Int}, BigStep env a✝ w → x✝¹ = w
ihb : ∀ {w : Int}, BigStep env b✝ w → y✝¹ = w
x✝ y✝ : Int
ha' : BigStep env a✝ x✝
hb' : BigStep env b✝ y✝
⊢ x✝¹ + y✝¹ = x✝ + y✝
```

Las dos derivaciones atribuyen valores a las partes: `x✝¹`, `y✝¹` la primera; `x✝`, `y✝` la segunda. Las hipótesis de inducción, ahora con su `∀`, dicen que coinciden: `iha ha' : x✝¹ = x✝`. Reescribiendo con las dos, los lados de la meta son idénticos y `rw` cierra con `rfl`.

En el caso `var`, las dos derivaciones dan dos ecuaciones sobre el entorno:

```text
case var.var
env : Env
e : Expr
v✝ : Int
name : String
v : Int
h : env name = some v
w : Int
h' : env name = some w
⊢ v = w
```

Reescribiendo una en la otra queda `h' : some v = some w`, cuya inversión identifica `v` con `w`.

```lean
#print axioms bigStep_det
-- 'Evaluator.bigStep_det' does not depend on any axioms
#print axioms bigStep_deterministic
-- 'Evaluator.bigStep_deterministic' depends on axioms: [propext]
```

La prueba directa no depende de ningún axioma. La del capítulo es más corta porque se apoya en `eval_of_bigStep`, y hereda su `propext`, que venía de un `simp`. También hay una diferencia de fondo: la prueba directa solo usa las reglas, y seguiría valiendo para un lenguaje del que no tuviéramos intérprete.
