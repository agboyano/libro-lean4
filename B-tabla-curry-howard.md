# Apéndice B. Tabla de Curry-Howard

La correspondencia entera, en tablas. Cada fila pone lado a lado lo mismo en cinco lenguajes: la lógica del capítulo 2, el cálculo lambda del capítulo 3, Python y TypeScript (capítulo 4) y Lean (capítulos 14 a 18). La última columna dice dónde se explica.

Los ejemplos de Lean están en `codigo/ApendiceB.lean`, comprobados con Lean 4.36.0. En ellos, `A`, `B` y `C` son proposiciones cualesquiera (`variable {A B C : Prop}`).

## B.1 La idea, en una tabla

| En la lógica | En los programas | Sección |
|---|---|---|
| proposición | tipo | 4.1, 14.1 |
| demostración | programa (término) de ese tipo | 4.1 |
| proposición demostrable | tipo habitado | 1.2, 4.1 |
| hipótesis | variable | 4.3 |
| descargar una hipótesis | ligar una variable con $\lambda$ | 4.3 |
| regla de introducción | construir un valor | 4.3 |
| regla de eliminación | usar un valor | 4.3 |
| rodeo (introducción seguida de eliminación) | redex | 2.7, 3.3, 4.3 |
| normalizar una derivación | evaluar un programa | 4.3 |
| derivación sin rodeos | forma normal (valor) | 4.3 |
| consistencia: $\bot$ no es demostrable | el tipo vacío no tiene habitantes | 4.6 |
| comprobar una demostración | comprobar los tipos | 4.7, 15.8 |

La correspondencia es un teorema para la deducción natural del capítulo 2 y el cálculo lambda del capítulo 3 (sección 4.1). En Python y TypeScript es una analogía, porque esos lenguajes no son totales (sección 4.6). En Lean vuelve a ser exacta: es la definición del sistema.

## B.2 Las conectivas

| N.º | Lógica | Cálculo lambda | Python | TypeScript | Lean | Sección |
|---|---|---|---|---|---|---|
| 1 | $A \to B$ | tipo función; $\lambda x.\, e$ | `Callable[[A], B]` | `(a: A) => B` | `A → B`; `fun a => …` | 14.2 |
| 2 | modus ponens | aplicación $e_1\ e_2$ | `f(a)` | `f(a)` | `f a` | 14.2 |
| 3 | $A \land B$ | producto $A \times B$; $\langle e_1, e_2 \rangle$, $\pi_1$, $\pi_2$ | `tuple[A, B]`; `p[0]`, `p[1]` | `[A, B]`; `p[0]`, `p[1]` | `A ∧ B`; `⟨a, b⟩`, `h.1`, `h.2` | 14.3 |
| 4 | $A \lor B$ | suma $A + B$; $\mathsf{in}_1$, $\mathsf{in}_2$, $\mathsf{case}$ | `Left[A] \| Right[B]`; `match` | unión discriminada; `switch` | `A ∨ B`; `Or.inl`, `Or.inr`, `match` | 14.4 |
| 5 | $\top$ | unit $\mathbf{1}$; $\langle\rangle$ | `None` | `null` | `True`; `trivial` | 14.5 |
| 6 | $\bot$ | vacío $\mathbf{0}$ | `Never` | `never` | `False` | 14.5 |
| 7 | ex falso quodlibet | $\mathsf{absurd}$ | `absurd` | `absurd` | `False.elim h`, `nomatch h` | 14.5 |
| 8 | $\lnot A$ | $A \to \mathbf{0}$ | `Callable[[A], Never]` | `(a: A) => never` | `¬A`, que es `A → False` | 14.6 |
| 9 | $A \leftrightarrow B$ | par de funciones | tupla de dos funciones | tupla de dos funciones | `A ↔ B`; `⟨f, g⟩`, `h.mp`, `h.mpr` | 14.7 |
| 10 | transitividad de $\to$ | composición | `compose` | `compose` | `fun a => g (f a)` | 14.2 |

En Lean:

```lean
-- 1. Implicación: función
example : A → A := fun a => a
-- 2. Modus ponens: aplicación
example (f : A → B) (a : A) : B := f a
-- 3. Conjunción: par
example (a : A) (b : B) : A ∧ B := ⟨a, b⟩
example (h : A ∧ B) : A := h.1
example (h : A ∧ B) : B := h.2
-- 4. Disyunción: suma
example (a : A) : A ∨ B := Or.inl a
example (h : A ∨ B) : B ∨ A :=
  match h with
  | Or.inl a => Or.inr a
  | Or.inr b => Or.inl b
-- 5. Verdadero: unit
example : True := trivial
-- 6 y 7. Falso: vacío; ex falso
example (h : False) : A := nomatch h
example (h : False) : A := False.elim h
-- 8. Negación: función al vacío
example (f : A → B) (nb : ¬B) : ¬A := fun a => nb (f a)
-- 9. Equivalencia: par de funciones
example : (A ∧ B → C) ↔ (A → B → C) :=
  ⟨fun f a b => f ⟨a, b⟩, fun g h => g h.1 h.2⟩
-- 10. Transitividad: composición
example (f : A → B) (g : B → C) : A → C := fun a => g (f a)
```

La fila 9 contiene, de paso, otra entrada del diccionario: la equivalencia $(A \land B \to C) \leftrightarrow (A \to B \to C)$ es la currificación (`curry` y `uncurry`, sección 14.7).

Cada conectiva de Lean es un tipo de los capítulos 8 y 10, con su resultado en `Prop` en lugar de `Type` (sección 23.6):

| Conectiva | En Lean es… | Su pariente entre los datos |
|---|---|---|
| `A → B` | el tipo función | `α → β` |
| `A ∧ B` | una estructura con dos campos | `α × β` |
| `A ∨ B` | un tipo inductivo con dos constructores | `α ⊕ β` |
| `True` | un tipo inductivo con un constructor sin argumentos | `Unit` |
| `False` | un tipo inductivo sin constructores | `Empty` |
| `¬A` | la abreviatura de `A → False` | `α → Empty` |
| `A ↔ B` | una estructura con dos campos que son funciones | `(α → β) × (β → α)` |

## B.3 Cuantificadores e igualdad

Aquí Python y TypeScript se quedan atrás: sus tipos no pueden mencionar valores (sección 4.2).

| N.º | Lógica | Teoría de tipos | Python, TypeScript | Lean | Sección |
|---|---|---|---|---|---|
| 11 | $\forall x \in D.\ P(x)$ | función dependiente, $\Pi$ | no se puede expresar | `∀ x : α, p x`, que es `(x : α) → p x`; `fun x => …`; `h a` | 16.2, 16.4 |
| 12 | $\exists x \in D.\ P(x)$ | par dependiente, $\Sigma$ | no se puede expresar | `∃ x : α, p x`; `⟨w, h⟩`; `match h with \| ⟨w, hw⟩ => …` | 17.3 |
| 13 | $a = b$ | familia inductiva con un constructor | no se puede expresar | `a = b`; `rfl`; `h ▸ e` | 18.2, 18.4 |
| 14 | inducción | recursión estructural; recursor | recursión (sin comprobar) | definición por ecuaciones; `Nat.rec`; `induction` | 18.6, 22.2 |

```lean
-- 11. Para todo: función dependiente
example : ∀ n : Nat, n + 0 = n := fun _ => rfl
example (p : Nat → Prop) (h : ∀ n, p n) : p 7 := h 7
-- 12. Existe: par dependiente
example : ∃ n : Nat, n * n = 49 := ⟨7, rfl⟩
example (p : Nat → Prop) (h : ∃ n, p n ∧ n > 0) : ∃ n, p n :=
  match h with
  | ⟨n, hp, _⟩ => ⟨n, hp⟩
-- 13. Igualdad: reflexividad y sustitución
example : 2 + 2 = 4 := rfl
example (p : Nat → Prop) (a b : Nat) (h : a = b) (ha : p a) : p b := h ▸ ha
```

```lean
-- 14. Inducción: recursión estructural
theorem zero_add : ∀ n : Nat, 0 + n = n
  | 0 => rfl
  | n + 1 => congrArg (· + 1) (zero_add n)
```

La fila 11 absorbe a la 1: la implicación es el caso de `∀` en que la conclusión no menciona la variable (sección 16.3). Y absorbe a los genéricos: `{α : Type} → …` es un «para todo tipo» (sección 16.7).

## B.4 Los usos de la función dependiente

Un solo constructor de tipos, `(x : α) → β x`, hace seis papeles (sección 16.7):

| `α` es… | `β x` es… | Depende de `x` | Se lee como |
|---|---|---|---|
| un tipo de datos | un tipo de datos | no | función corriente, `Nat → Bool` |
| `Type` | un tipo de datos | sí | función genérica, `{α : Type} → α → α` |
| un tipo de datos | un tipo de datos | sí | función dependiente, `(n : Nat) → Vec α n` |
| una proposición | una proposición | no | implicación, `A → B` |
| un tipo de datos | una proposición | sí | cuantificador universal, `∀ n : Nat, p n` |
| `Prop` | una proposición | sí | «para toda proposición», `∀ A : Prop, A → A` |

## B.5 Las tres variantes del par dependiente

El par «un valor, y algo que depende de él» existe en tres versiones, según sea dato o prueba cada componente (sección 17.4):

| Tipo | Primera componente | Segunda componente | Vive en | Se puede extraer la primera |
|---|---|---|---|---|
| `(x : α) × β x` (`Sigma`) | dato | dato | `Type` | sí |
| `{ x : α // p x }` (`Subtype`) | dato | prueba | `Type` | sí |
| `∃ x : α, p x` (`Exists`) | testigo | prueba | `Prop` | solo para demostrar otra proposición |

```lean
example : (n : Nat) × Fin (n + 1) := ⟨3, 2⟩
example : { n : Nat // n * n = 49 } := ⟨7, rfl⟩
example : ∃ n : Nat, n * n = 49 := ⟨7, rfl⟩
```

La última columna es la restricción de eliminación (sección 17.5): de una prueba de un `∃` no se obtiene el testigo como dato.

## B.6 Dónde la correspondencia se ensancha

| En la lógica | En los programas | En Lean | Sección |
|---|---|---|---|
| predicado | familia de tipos | `p : α → Prop` | 16.4 |
| regla de inferencia | constructor de un tipo inductivo | `inductive … : Prop` | 23.1 |
| derivación | valor de ese tipo | término hecho con constructores | 23.2 |
| inducción sobre derivaciones | recursión sobre ese valor | `induction h` | 23.3 |
| inversión de una regla | análisis por casos con índices | `cases h` | 23.3 |
| proposición decidible | función que devuelve la respuesta con su prueba | `Decidable p` | 21.2 |
| especificación | tipo | enunciado de un `theorem` | 24.1 |
| programa correcto | habitante de un tipo refinado | `{ r // Sorted r ∧ Perm l r }` | 24.6 |
| lógica intuicionista | lenguaje total sin operadores de control | Lean sin axiomas | 5.2 |
| tercero excluido, ley de Peirce | operador de control (call/cc) | `Classical.em`, que depende de tres axiomas | 5.5, 25.4 |
| axioma | constante sin definición | `axiom` | 25.2 |

```lean
example (p : Prop) [Decidable p] : p ∨ ¬p := Decidable.em p
example (p : Prop) : p ∨ ¬p := Classical.em p
example (p : Prop) : ¬¬(p ∨ ¬p) := fun k => k (Or.inr (fun hp => k (Or.inl hp)))
```

Las tres líneas resumen el capítulo 25. El tercero excluido es un programa cuando la proposición es decidible, un axioma cuando no lo es, y su doble negación es un programa siempre.

## B.7 Dónde la correspondencia no llega

- **`Prop` no es `Type`.** Las pruebas son términos, pero Lean las trata de otro modo que a los datos: dos pruebas de la misma proposición son iguales por definición (sección 15.4), y al compilar se borran (sección 15.6). Una prueba es un programa que no hace falta ejecutar.
- **Los efectos no demuestran nada.** `IO α` no tiene lectura lógica útil, y `partial` produce definiciones opacas para la lógica (secciones 9.5 y 12.10).
- **Python y TypeScript no son consistentes.** La recursión sin fin, las excepciones, `Any` y `cast` permiten «demostrar» cualquier cosa (sección 4.6). En esos lenguajes la tabla ilustra la idea, y nada más.
