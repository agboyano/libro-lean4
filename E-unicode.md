# Apéndice E. Símbolos Unicode en el editor

Este apéndice reúne los símbolos que aparecen en el libro, con la abreviatura que los escribe en VS Code y, cuando existe, la alternativa en texto plano que Lean acepta. Completa la sección 6.7.

## E.1 Cómo se escriben

En un archivo `.lean` abierto en VS Code con la extensión de Lean 4, se teclea una barra invertida seguida de una abreviatura, y la extensión la sustituye por el símbolo: `\to` se convierte en `→`.

- La sustitución ocurre en cuanto la abreviatura está completa y no puede ser el principio de otra más larga. Si no ocurre sola, la tecla `Tab` la fuerza. Un espacio, o cualquier carácter que no pueda continuar la abreviatura, también la termina.
- Casi todos los símbolos tienen varias abreviaturas. La tabla da la más corta y, si es distinta, la más fácil de recordar.
- Para saber cómo se escribe un símbolo que ves en un código, deja el ratón sobre él: la extensión muestra sus abreviaturas.
- Las abreviaturas son de la extensión del editor, no de Lean. En otros editores con soporte de Lean (Neovim, Emacs) son las mismas o muy parecidas. En `https://live.lean-lang.org/` funcionan igual.

Las abreviaturas de este apéndice se han cotejado con la tabla de la extensión (el archivo `abbreviations.json` del repositorio `leanprover/vscode-lean4`) el 18 de diciembre de 2026. Las alternativas en texto plano se han comprobado con Lean 4.36.0.

## E.2 Lógica

| Símbolo | Abreviaturas | Texto plano | Significado | Primera aparición |
|---|---|---|---|---|
| `→` | `\to`, `\r`, `\->` | `->` | tipo función; implicación | 7.2, 14.2 |
| `∧` | `\and`, `\an` | `/\` | conjunción | 14.3 |
| `∨` | `\or`, `\v` | `\/` | disyunción | 14.4 |
| `¬` | `\not`, `\neg` | `Not p` | negación | 14.6 |
| `↔` | `\iff`, `\lr`, `\<->` | `<->` | equivalencia | 14.7 |
| `∀` | `\forall`, `\all` | `forall` | para todo | 16.4 |
| `∃` | `\exists`, `\ex` | `exists` | existe | 17.3 |
| `≠` | `\ne`, `\neq` | `Not (a = b)` | distinto | 18.7 |
| `⊢` | `\\|-`, `\vdash`, `\goal` | — | separa hipótesis y meta; solo aparece en mensajes | 9.4, 19.1 |

`⊢` no se escribe en el código: lo muestra Lean en los estados de prueba. Está en la tabla para poder copiarlo a una explicación. La única vez que se teclea es en `rw … at h ⊢` (sección 20.1).

No confundas `≠` con `!=`. El primero es una proposición; el segundo, una función que devuelve un `Bool` (sección 18.7).

## E.3 Comparaciones y aritmética

| Símbolo | Abreviaturas | Texto plano | Significado | Primera aparición |
|---|---|---|---|---|
| `≤` | `\le`, `\leq`, `\<=` | `<=` | menor o igual | 7.4 |
| `≥` | `\ge`, `\geq`, `\>=` | `>=` | mayor o igual | 7.4 |
| `×` | `\times`, `\x` | `Prod α β` | tipo producto | 10.2 |
| `⊕` | `\oplus`, `\o+` | `Sum α β` | tipo suma | 10.2 |
| `∣` | `\\|`, `\dvd` | — | divide (Mathlib) | 26.6 |
| `√` | `\sqrt` | `Real.sqrt x` | raíz cuadrada (Mathlib) | 26.8 |

`∣`, «divide», no es la barra vertical `|` del teclado, que Lean usa para las alternativas de `match`. Se parecen mucho en pantalla, y confundirlas da errores de sintaxis difíciles de leer.

## E.4 Funciones, datos y pruebas

| Símbolo | Abreviaturas | Texto plano | Significado | Primera aparición |
|---|---|---|---|---|
| `⟨` `⟩` | `\<` `\>`, `\langle` `\rangle` | — | constructor anónimo | 8.1 |
| `·` | `\.`, `\cdot` | `.` | hueco de una función, `(· + 1)`; foco en una meta | 7.5, 19.3 |
| `∘` | `\circ`, `\comp` | — | composición de funciones | 7.5 |
| `←` | `\l`, `\<-` | `<-` | extraer en un bloque `do`; reescribir al revés en `rw [← h]` | 12.5, 20.1 |
| `▸` | `\t` | — | sustituir con una igualdad | 18.4 |
| `↦` | `\mapsto` | `=>` | flecha de `fun` en la notación de Mathlib | 26.2 |
| `↑` | `\u` | — | coerción; aparece en mensajes | 11.4 |
| `λ` | `\lambda`, `\fun` | `fun` | función anónima (el libro escribe siempre `fun`) | 7.3 |
| `Σ` | `\Sigma`, `\S` | `Sigma β` | par dependiente | 17.1 |
| `Π` | `\Pi`, `\P` | — | solo en el texto; Lean 4 escribe `(x : α) → β x` | 16.2 |
| `⦃` `⦄` | `\{{` `\}}` | — | implícitos estrictos | 16.6 |

Los corchetes angulares `⟨ ⟩` no son los signos `<` y `>`. Es el error de tecleo más frecuente al empezar.

## E.5 Letras griegas y subíndices

Por convención, los tipos se nombran con letras griegas minúsculas, y las hipótesis numeradas, con subíndices.

| Símbolo | Abreviaturas | Uso habitual |
|---|---|---|
| `α` | `\a`, `\alpha` | variable de tipo |
| `β` | `\b`, `\beta` | variable de tipo |
| `γ` | `\g`, `\gamma` | variable de tipo |
| `δ` | `\delta` | variable de tipo; paso δ (18.3) |
| `ε` | `\e`, `\epsilon` | tipo del error en `Except ε α` |
| `σ` | `\sigma` | tipo del estado |
| `₀` `₁` `₂` | `\0` `\1` `\2` | subíndices: `h₁`, `h₂` |

Las letras griegas no tienen nada de especial para Lean: `α` es un identificador como `a`. Puedes escribir `(A : Type)` en lugar de `(α : Type)`; el libro sigue la costumbre de la biblioteca para que su código se parezca al que vas a leer. Hay dos excepciones, que no sirven como nombres porque son notación: `λ` y `Σ`.

Los subíndices van hasta `\9`. Son parte del nombre: `h₁` y `h1` son identificadores distintos.

## E.6 Conjuntos y números (Mathlib)

Estos símbolos solo aparecen en el capítulo 26. Necesitan `import Mathlib`.

| Símbolo | Abreviaturas | Significado |
|---|---|---|
| `ℕ` | `\N`, `\nat` | naturales (`Nat`) |
| `ℤ` | `\Z`, `\int` | enteros (`Int`) |
| `ℚ` | `\Q` | racionales |
| `ℝ` | `\R`, `\real` | reales |
| `∈` | `\in`, `\mem` | pertenece |
| `∉` | `\notin`, `\nin` | no pertenece |
| `∩` | `\cap`, `\inter` | intersección |
| `∪` | `\cup`, `\un` | unión |
| `⊆` | `\sub`, `\subset` | contenido en |
| `∅` | `\empty`, `\emptyset` | conjunto vacío |

## E.7 Símbolos del texto que no se teclean

La Parte I usa notación matemática que no es código de Lean: $\vdash$, $\lambda$, $\Gamma$, $\bot$, $\top$, $\land$, $\lor$, $\lnot$, $\leadsto$, $\equiv$. En Lean, la mayoría tienen su equivalente en las tablas anteriores. Dos no lo tienen como símbolo: $\top$ y $\bot$ se escriben `True` y `False`.

## E.8 Trabajar sin Unicode

Todo el código de los capítulos 6 a 25 se puede escribir sin un solo símbolo, con las alternativas de la columna «Texto plano» y, donde no la hay, con el nombre de la función: `And.intro a b` en lugar de `⟨a, b⟩`, `Function.comp f g` en lugar de `f ∘ g`, `Eq.subst` en lugar de `▸`. Por ejemplo, estas dos declaraciones son la misma:

```lean
example (p q : Prop) : p ∧ q → q ∧ p := fun h => ⟨h.2, h.1⟩

example (p q : Prop) : p /\ q -> q /\ p := fun h => And.intro h.2 h.1
```

No es lo recomendable. Lean muestra siempre sus respuestas con símbolos, la biblioteca está escrita con ellos, y un código que los evita resulta más difícil de leer para todos los demás. Pero conviene saber que se puede: en un terminal sin la extensión, o al escribir una línea deprisa en un mensaje, `->` y `forall` funcionan.
