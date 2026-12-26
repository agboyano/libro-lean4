# Capítulo 26. Mathlib

> **Dónde estamos.** Empieza la Parte VII, *Hacia la práctica* (capítulos 26 y 27). El mapa de la [introducción](00-introduccion.md) está completo: sabes qué garantiza Lean y por qué. Lo que queda es dejar de construirlo todo a mano. El capítulo 26 presenta Mathlib, la biblioteca donde las matemáticas ya están hechas, y el 27 orienta sobre cómo seguir según lo que quieras hacer.

## Objetivos de aprendizaje

Al terminar este capítulo sabrás:

- decir qué es Mathlib, cómo se organiza y qué relación tiene con el Lean que has usado hasta aquí;
- crear un proyecto que dependa de Mathlib, descargar su caché y escribir un archivo con `import Mathlib`;
- reconocer en Mathlib definiciones que ya conoces con otro nombre o con más generalidad (`Even`, `List.Perm`, `mul_comm`);
- cerrar metas de cálculo con `ring`, `norm_num` y `linarith`, y saber qué tipo de meta resuelve cada una y cuál no;
- usar `use`, `by_contra`, `push Not` y `ext` para las metas lógicas más frecuentes;
- encontrar un lema que no conoces: con `exact?`, `apply?` y `rw?`, con la documentación, y adivinando su nombre por las convenciones;
- seguir una demostración matemática completa escrita con Mathlib, la de que hay infinitos números primos;
- leer la lista de axiomas y las marcas `noncomputable` de Mathlib con lo aprendido en el capítulo 25.

## Prerrequisitos

Del registro de conceptos, este capítulo usa:

- del [capítulo 6](06-instalacion-y-entorno.md): `lake new`, `lakefile.toml`, `lean-toolchain`, y la sección 6.6 sobre proyectos con Mathlib;
- del [capítulo 11](11-clases-de-tipos.md): las clases de tipos y la resolución de instancias;
- del [capítulo 17](17-pares-dependientes.md): `∃` y el constructor anónimo;
- de los capítulos [19](19-tacticas-basicas.md), [20](20-reescritura-y-calculo.md) y [21](21-automatizacion.md): las tácticas básicas, `rw`, `have`, `simp`, `omega` y `decide`;
- del [capítulo 23](23-predicados-inductivos.md): `IsEven`; del [capítulo 24](24-verificacion.md): `Perm`;
- del [capítulo 25](25-logica-clasica.md): los tres axiomas, `Classical.byContradiction`, `funext`, `noncomputable` y la auditoría con `#print axioms`.

**Este es el único capítulo del libro con una dependencia externa.** Su código no está en `codigo/`, sino en un proyecto aparte, `codigo-mathlib/`, que depende de Mathlib en su revisión `v4.36.0`. Los archivos son `codigo-mathlib/LibroMathlib/Cap26.lean`, `Cap26_Ejercicios.lean` y `Cap26_Soluciones.lean`. Todo lo que el capítulo muestra se ha compilado contra esa revisión, con la toolchain `leanprover/lean4:v4.36.0`.

## Motivación: no empezar de cero

Repasa lo que has construido en veinticinco capítulos. Los naturales con su suma, y la prueba de que `0 + n = n`. Las listas, `append` y `reverse`. Un predicado `IsEven`. Una relación `Perm`. Cada cosa, desde las definiciones, con sus lemas demostrados uno a uno.

Ese es el modo correcto de aprender, y es un modo ruinoso de trabajar. Quien quiera demostrar algo sobre números primos no debería empezar por definir la divisibilidad; quien quiera verificar un algoritmo numérico no debería empezar por construir los números reales. Hace falta una biblioteca donde eso esté hecho, bien hecho, y de una sola manera, para que los resultados de unos sirvan a otros.

En Lean esa biblioteca existe y se llama Mathlib. Contiene, a día de hoy, buena parte de las matemáticas de un grado universitario y bastantes de más allá: álgebra, análisis, topología, teoría de números, combinatoria, probabilidad. La escriben cientos de personas, y cada línea pasa por el mismo kernel que ha comprobado tus pruebas.

Este capítulo no enseña matemáticas ni recorre Mathlib, que no cabe en un libro. Enseña a entrar: a montar el proyecto, a usar la media docena de tácticas que cambian el trabajo diario, a encontrar lo que ya está demostrado, y a leer lo que encuentres con los conceptos que ya tienes. La tesis del capítulo es que no hay nada nuevo que entender. Mathlib es Lean: tipos inductivos, estructuras, clases, términos de prueba. Lo que cambia es la escala.

## 26.1 Qué es Mathlib

Mathlib es una biblioteca de Lean, mantenida por la comunidad y publicada como un paquete de Lake con el nombre `mathlib`. Tres rasgos la distinguen de una colección de archivos.

**Es una sola biblioteca.** No hay un paquete para el álgebra y otro para el análisis, cada uno con sus números reales. Hay una definición de cada cosa, y todo lo demás se apoya en ella. El coste es que la biblioteca es enorme y cambia a diario; la ganancia, que un teorema de teoría de números puede usar uno de topología sin traducciones.

**Busca la generalidad.** Un lema como «el producto es conmutativo» no se enuncia para los naturales, luego para los enteros, luego para los reales. Se enuncia una vez, para cualquier tipo con una multiplicación conmutativa, usando las clases de tipos del capítulo 11. Lo veremos en la sección 26.3, y es lo primero que desconcierta al leer Mathlib.

**Es clásica.** Mathlib usa el tercero excluido y el axioma de elección sin restricciones, como la matemática corriente (sección 25.9). Usa los tres axiomas del capítulo 25 y ninguno más.

Sus archivos se organizan en carpetas por áreas: `Mathlib/Algebra`, `Mathlib/Analysis`, `Mathlib/Data`, `Mathlib/Logic`, `Mathlib/NumberTheory`, `Mathlib/Order`, `Mathlib/Tactic`, `Mathlib/Topology`, y unas cuantas más. `Mathlib/Data/Nat` reúne lo que se sabe de los naturales; `Mathlib/Tactic` contiene las tácticas, que están escritas en Lean, como programas que construyen términos de prueba.

> **Advertencia (versiones).** Mathlib sigue de cerca las versiones de Lean, y cada revisión de Mathlib funciona con una única versión de Lean. Entre una revisión y otra se renombran lemas y se cambian tácticas. Lo que este capítulo muestra vale para `v4.36.0`; con otra revisión, algún nombre puede haber cambiado. La sección 26.5 contiene un ejemplo real.

## 26.2 El proyecto y `import Mathlib`

### Crear el proyecto

La sección 6.6 explicó la orden y remitió aquí para ver su salida real. La variante que usamos, desde una carpeta vacía con el nombre que quieras para el proyecto:

```bash
lake +leanprover/lean4:v4.36.0 init LibroMathlib math
```

`lake init` es como `lake new`, pero usa la carpeta actual en lugar de crear una. La plantilla `math` escribe el `lakefile.toml` con la dependencia, descarga Mathlib y las bibliotecas de las que depende a `.lake/packages`, y en esta versión trae además la caché sin que haya que pedírselo: las últimas líneas de su salida fueron

```text
Attempting to download 9117 file(s) from leanprover-community/mathlib4 cache at https://cache.mathlib.org/mathlib4-master
```

y, al terminar,

```text
Decompressed 9117 file(s)
```

Si la descarga se interrumpe, o si recibes el proyecto de otra persona, la caché se trae a mano:

```bash
lake exe cache get
```

En nuestra máquina, la carpeta `.lake` del proyecto ocupa 7,3 GB tras la descarga. No intentes ahorrarte la caché: sin ella, `lake build` compilaría Mathlib entero, que son horas.

El `lakefile.toml` que queda es el de la sección 6.6. En el de `codigo-mathlib/` hemos quitado una línea, `weak.linter.mathlibStandardSet = true`, que activa las comprobaciones de estilo que Mathlib exige a sus propios archivos y que para el código de un libro solo producen avisos.

### El primer archivo

Los archivos del proyecto van en la carpeta de la biblioteca, `LibroMathlib/`, y empiezan así:

```lean
import Mathlib
```

Esa línea importa la biblioteca entera. Es lo más cómodo para aprender y lo que haremos; un proyecto serio importa solo los módulos que usa (`import Mathlib.Data.Nat.Prime.Basic`), para que sus archivos carguen más deprisa. Con todo Mathlib importado, Lean tarda unos veinte segundos en comprobar cada archivo de este capítulo.

Al compilar verás este aviso, que puedes ignorar:

```text
warning: LibroMathlib/Cap26.lean: imports `Mathlib` from package `mathlib`, which is designed for use with the module system; consider adding `module` to the start of this file
```

Se refiere a un sistema de módulos más reciente que el `import` que conoces, y no afecta a nada de lo que haremos.

### La notación

Lo primero que se nota es tipográfico:

```lean
#check (2 : ℕ)
-- 2 : ℕ
#check (2 : ℝ)
-- 2 : ℝ
#check fun (x : ℝ) => x + 1
-- fun x ↦ x + 1 : ℝ → ℝ
```

`ℕ`, `ℤ`, `ℚ` y `ℝ` son los naturales, los enteros, los racionales y los reales. `ℕ`, `ℤ` y `ℚ` son notación para `Nat`, `Int` y `Rat`, que son de Lean; `ℝ` es notación para `Real`, un tipo que define Mathlib. Se escriben `\N`, `\Z`, `\Q`, `\R`. Y Lean muestra las funciones con `↦` en lugar de `=>`, porque el `lakefile.toml` de la plantilla lo pide (`pp.unicode.fun = true`). Puedes escribirlas de las dos maneras.

Los racionales se pueden calcular:

```lean
#eval (7 : ℚ) / 21    -- 1 / 3
```

Los reales, en la práctica, no, y la sección 26.8 dice por qué.

## 26.3 Lo que ya conoces, con otro nombre

Buena parte de lo que este libro ha definido a mano está en Mathlib. Verlo es la manera más rápida de aprender a leerla.

### `Even` frente a `IsEven`

En el capítulo 23 definimos `IsEven` como predicado inductivo, con dos reglas. Mathlib lo define de otro modo:

```lean
#print Even
-- def Even.{u_2} : {α : Type u_2} → [Add α] → α → Prop :=
-- fun {α} [Add α] a ↦ ∃ r, a = r + r
```

`Even a` dice que `a` es la suma de algo consigo mismo. No es un tipo inductivo: es una definición con un existencial. Y no habla de los naturales, sino de cualquier tipo `α` que tenga una suma (`[Add α]`): vale para enteros, reales, polinomios o matrices.

Una prueba es un testigo y una igualdad:

```lean
example : Even 4 := ⟨2, rfl⟩
```

Las dos definiciones caracterizan lo mismo sobre los naturales. La inductiva es mejor para aprender qué es una derivación; la de Mathlib, para trabajar, porque es general y porque de `Even n` se obtiene directamente el `r` con el que calcular.

### `List.Perm`

La relación `Perm` del capítulo 24 era una copia de esta, que ya estaba en el núcleo de Lean; Mathlib le añade cientos de lemas:

```lean
#check @List.Perm
-- @List.Perm : {α : Type u_1} → List α → List α → Prop
```

Con los mismos cuatro constructores, para listas de cualquier tipo, y con cientos de lemas ya demostrados. Mathlib tiene también `List.insertionSort` y los dos teoremas del capítulo 24: `List.perm_insertionSort`, que su resultado es una permutación de la entrada, y `List.sortedLE_insertionSort`, que está ordenado.

### Un lema para todos los tipos

Este es el rasgo de Mathlib que más cuesta la primera vez:

```lean
#check @mul_comm
-- @mul_comm : ∀ {G : Type u_1} [inst : CommMagma G] (a b : G), a * b = b * a
```

«Para todo tipo `G` que sea un `CommMagma`, y todo `a`, `b` de `G`, `a * b = b * a`». `CommMagma` es una clase de tipos: la de los tipos con una multiplicación conmutativa. No hace falta saber más de ella. Lo que importa es que `ℕ`, `ℤ`, `ℚ` y `ℝ` tienen instancia, y que Lean la encuentra sola:

```lean
example (a b : ℕ) : a * b = b * a := mul_comm a b
example (a b : ℝ) : a * b = b * a := mul_comm a b
```

Un solo lema, sin prefijo `Nat.` ni `Real.`, para todos. Es el mecanismo del capítulo 11 (`[Add α]`, `[ToString α]`) llevado al extremo: Mathlib organiza el álgebra en una jerarquía de varios cientos de clases (`Monoid`, `Group`, `Ring`, `Field`, `PartialOrder`…), y cada lema se enuncia en la clase más general en que vale.

> **Intuición (cómo leer un enunciado de Mathlib).** Salta los corchetes. En `∀ {G} [inst : CommMagma G] (a b : G), a * b = b * a`, lo que hay entre corchetes dice «para los tipos donde esto tenga sentido», y Lean se ocupa de comprobarlo. Lo que el lema afirma es lo que queda: `a * b = b * a`.

## 26.4 Tácticas de cálculo: `ring`, `norm_num`, `linarith`

En el capítulo 20 demostramos identidades algebraicas reescribiendo con `rw`, un lema cada vez. Mathlib trae tácticas que hacen ese trabajo completo. Las tres que siguen cubren la mayor parte de las metas de cálculo.

### `ring`: identidades algebraicas

```lean
example (a b : ℝ) : (a + b) ^ 2 = a ^ 2 + 2 * a * b + b ^ 2 := by ring

example (a b : ℕ) : (a + b) ^ 2 = a ^ 2 + 2 * a * b + b ^ 2 := by ring
```

> **Definición (`ring`).** `ring` demuestra igualdades que se siguen de las leyes de un anillo conmutativo (asociatividad, conmutatividad, distributividad), o de un semianillo como `ℕ`, donde hay suma y producto pero no resta de verdad, y de la aritmética de los coeficientes. Desarrolla los dos lados hasta una forma normal y los compara. No usa las hipótesis del contexto.

Es un procedimiento de decisión, como `omega` (sección 21.5), para otro fragmento: `omega` entiende igualdades y desigualdades lineales sobre `Nat` e `Int`; `ring`, igualdades polinómicas sobre cualquier anillo conmutativo. Ninguna de las dos hace el trabajo de la otra.

Su límite más instructivo:

```lean
example (a b : ℤ) : a - b + b = a := by ring
```

```lean
example (a b : ℕ) : a - b + b = a := by ring
```

```text
Pruebas.lean:3:37: error: unsolved goals
a b : ℕ
⊢ a - b + b = a
```

Sobre los enteros, la identidad es cierta y `ring` la prueba. Sobre los naturales es falsa: la resta trunca (sección 7.7), y con `a = 0`, `b = 1` el lado izquierdo vale 1. `ring` no la demuestra porque no hay nada que demostrar. (Antes del error, Lean sugiere probar con `ring_nf`, una variante que solo normaliza.)

### `norm_num`: cuentas con números concretos

```lean
example : (3 : ℝ) / 4 + 1 / 4 = 1 := by norm_num

example : (2 : ℝ) ^ 10 = 1024 := by norm_num

example : Nat.Prime 97 := by norm_num

example : ¬ Nat.Prime 91 := by norm_num
```

`Nat.Prime n` es la proposición «`n` es primo»; la veremos despacio en la sección 26.7.

> **Definición (`norm_num`).** `norm_num` simplifica expresiones numéricas con literales (sumas, productos, potencias, fracciones, comparaciones, divisibilidad, primalidad) y cierra la meta si el resultado es verdadero. Es `simp` con extensiones que saben hacer cuentas.

¿Por qué no `decide`, o `rfl`? Porque sobre los reales no hay nada que calcular: la igualdad de `ℝ` no es decidible por ningún algoritmo (su instancia de `Decidable` es clásica, y `decide` se atasca en ella; sección 25.9), y `(3 : ℝ) / 4 + 1 / 4` no se reduce a nada (sección 26.8). `norm_num` no evalúa la expresión; construye una *prueba* de la igualdad a partir de lemas sobre la aritmética de los literales. Sobre los naturales `decide` sirve para números pequeños, y `norm_num` llega más lejos.

### `linarith`: desigualdades lineales

```lean
example (x y : ℝ) (h₁ : x < y) (h₂ : 0 < x) : 0 < x + y := by linarith

example (x y : ℝ) (h : 2 * x + 1 < 2 * y) : x < y := by linarith

example (x y : ℝ) (h₁ : x ≤ y) (h₂ : y ≤ x) : x = y := by linarith
```

> **Definición (`linarith`).** `linarith` demuestra igualdades y desigualdades que se siguen, por combinación lineal, de las hipótesis del contexto que sean igualdades o desigualdades. Funciona sobre tipos numéricos con división y orden, como `ℚ` y `ℝ` (cuerpos ordenados), y, con menos fuerza, sobre `ℕ` y `ℤ`.

Es el `omega` de los reales. A diferencia de `ring`, usa las hipótesis: busca coeficientes con los que sumarlas hasta llegar a la meta. Su nombre dice su límite, que es la linealidad:

```lean
example (a b : ℝ) (h : a < b) : a ^ 2 < b ^ 2 := by linarith
```

```text
Pruebas.lean:3:52: error: linarith failed to find a contradiction
a b : ℝ
h : a < b
a✝ : b ^ 2 ≤ a ^ 2
⊢ False
failed
```

El mensaje enseña cómo trabaja: niega la meta (`a✝ : b ^ 2 ≤ a ^ 2`) y busca una contradicción con las hipótesis. No la encuentra, y hace bien, porque el enunciado es falso: con `a = -2` y `b = 1`, `a < b` y `a ^ 2 > b ^ 2`.

Para `linarith`, un producto de variables como `a * b` o `a ^ 2` es una incógnita más, sin relación con `a` ni con `b`. Eso basta para muchas desigualdades no lineales, si se le da el hecho clave:

```lean
theorem mul_le_half_sq (a b : ℝ) : a * b ≤ (a ^ 2 + b ^ 2) / 2 := by
  have h : 0 ≤ (a - b) ^ 2 := sq_nonneg (a - b)
  linarith
```

La idea matemática es una sola: un cuadrado no es negativo, y es el lema `sq_nonneg`. Desarrollado, $(a - b)^2 = a^2 - 2ab + b^2 \ge 0$ da la meta. El desarrollo y la combinación lineal los hace `linarith`. Este reparto es el estilo habitual con Mathlib: la persona aporta la idea en un `have`, y una táctica hace las cuentas.

| Táctica | Demuestra | Usa hipótesis | Ejemplo de lo que no hace |
|---|---|---|---|
| `ring` | igualdades polinómicas | no | desigualdades; resta en `ℕ` |
| `norm_num` | cuentas con literales | no (solo las que se le pasen: `norm_num [h]`) | enunciados con variables |
| `linarith` | (des)igualdades lineales | sí | deducir algo de un producto (p. ej. `0 ≤ a ^ 2`) |
| `omega` | (des)igualdades lineales en `ℕ`, `ℤ` | sí | reales; multiplicación de variables |

## 26.5 Tácticas lógicas: `use`, `by_contra`, `push Not`, `ext`

### `use`: dar el testigo

```lean
example : ∃ x : ℝ, 2 * x + 1 = 7 := by
  use 3
  norm_num
```

Tras `use 3`, la meta es lo que queda por probar del testigo:

```text
case h
⊢ 2 * 3 + 1 = 7
```

> **Definición (`use`).** Ante una meta `∃ x, p x`, `use a` da `a` como testigo y deja la meta `p a`. Después intenta cerrarla con comprobaciones baratas (`rfl`, hipótesis del contexto, partir una conjunción); si no puede, la deja entera. Con varios existenciales seguidos, `use a, b`.

Hace lo que `apply Exists.intro 3`: da el testigo y deja la prueba como meta. Si lo que queda es un cálculo que `rfl` sabe hacer, como aquí sobre `ℕ`, no deja nada; en el ejemplo anterior quedó una meta porque sobre `ℝ` `rfl` no calcula (sección 26.4):

```lean
example : ∃ a b : ℕ, a + b = 10 ∧ a * b = 21 := by
  use 3, 7
```

### `by_contra` y `push Not`

La sección 25.5 demostró `¬(∀ x, p x) → ∃ x, ¬p x` con dos `apply Classical.byContradiction` anidados. Con Mathlib:

```lean
theorem not_forall_exists {α : Type} (p : α → Prop) (h : ¬ ∀ x, p x) : ∃ x, ¬ p x := by
  by_contra hne
  push Not at hne
  exact h hne
```

`by_contra hne` es la reducción al absurdo: supone la negación de la meta, la llama `hne`, y deja `False` por demostrar.

```text
α : Type
p : α → Prop
h : ¬∀ (x : α), p x
hne : ¬∃ x, ¬p x
⊢ False
```

`push Not at hne` empuja la negación hacia dentro de la fórmula, cambiando cada cuantificador por su dual:

```text
α : Type
p : α → Prop
h : ¬∀ (x : α), p x
hne : ∀ (x : α), p x
⊢ False
```

`¬∃ x, ¬p x` se ha convertido en `∀ x, p x`: la negación cruza el `∃`, que pasa a `∀`, y se encuentra con la otra negación, con la que se cancela. Eso último es la eliminación de la doble negación, y es clásico.

> **Definición (`by_contra`, `push Not`).** `by_contra h` introduce como hipótesis `h` la negación de la meta y cambia la meta por `False`; si la meta no es decidible, equivale a `apply Classical.byContradiction; intro h`; si lo es, usa la instancia de `Decidable` y no añade axiomas. `push Not` reescribe la meta, o con `at h` una hipótesis, empujando las negaciones hasta las fórmulas atómicas: `¬∀` pasa a `∃ ¬`, `¬∃` a `∀ ¬`, `¬(a ∧ b)` a `a → ¬b`, `¬(a ≤ b)` a `b < a`, y `¬¬a` a `a`.

Sirve sobre todo con enunciados de varios cuantificadores, donde negar a mano es pesado y propenso a errores:

```lean
example (f : ℕ → ℕ) (h : ¬ ∀ n, ∃ m, f m > n) : ∃ n, ∀ m, f m ≤ n := by
  push Not at h
  exact h
```

«`f` no supera todas las cotas» es «`f` está acotada», y `push Not` hace la traducción entera.

> **Advertencia (`push_neg`).** En casi todos los tutoriales esta táctica se llama `push_neg`. En Mathlib `v4.36.0` ese nombre sigue funcionando y produce un aviso que empieza así:
>
> ```text
> Pruebas.lean:5:2: warning: `push_neg` has been deprecated. Prefer using `push Not` instead.
> ```
>
> Es un ejemplo real de lo que dijo la sección 26.1: los nombres cambian. Un aviso de *deprecated* indica que algo se retirará en una versión futura y dice con qué sustituirlo.

### `ext`: igualdad por extensionalidad

```lean
example (f g : ℕ → ℕ) (h : ∀ n, f n = g n) : f = g := by
  ext n
  exact h n
```

Tras `ext n`:

```text
f g : ℕ → ℕ
h : ∀ (n : ℕ), f n = g n
n : ℕ
⊢ f n = g n
```

Para funciones, `ext n` es `apply funext; intro n` (sección 25.3). Pero `ext` no es solo para funciones. Aplica el lema de extensionalidad que corresponda al tipo de la igualdad: dos funciones son iguales si coinciden en cada punto; dos conjuntos, si tienen los mismos elementos; dos estructuras, si coinciden campo a campo.

```lean
example (s t : Set ℕ) : s ∩ t = t ∩ s := by
  ext x
  simp [and_comm]
```

`Set ℕ` es el tipo de los conjuntos de naturales. En Mathlib un conjunto es un predicado con envoltorio: `Set α` es una estructura con un solo campo, de tipo `α → Prop`, que dice qué elementos pertenecen. Tras `ext x` la meta es `x ∈ s ∩ t ↔ x ∈ t ∩ s`, una equivalencia entre proposiciones (`x ∈ s`, con `\in`, es la proposición «`x` pertenece a `s`»; `s ∩ t`, con `\cap`, y `s ∪ t`, con `\cup`, son la intersección y la unión, y `x ∈ s ∩ t` equivale a `x ∈ s ∧ x ∈ t`), y `simp` la reduce a la conmutatividad de `∧`.

> **Definición (`ext`).** Ante una igualdad entre objetos determinados por sus componentes (funciones, conjuntos, estructuras), `ext x` la sustituye por la igualdad o equivalencia de las componentes, con `x` como nombre de la variable nueva.

## 26.6 Buscar lemas

Mathlib tiene cientos de miles de teoremas. Nadie los conoce, y nadie lo pretende. El oficio consiste en encontrar el que hace falta, y hay cuatro maneras.

### Preguntarle a Lean: `exact?`, `apply?`, `rw?`

```lean
example (a b c : ℕ) : a * b * c = a * (b * c) := by exact?
```

```text
Try this:
  [apply] exact Nat.mul_assoc a b c
```

La respuesta es `Nat.mul_assoc`, el lema del núcleo de Lean que usamos en el capítulo 20, y no el general `mul_assoc` de Mathlib, que sirve igual: `exact?` devuelve el primero que encuentra, no el de nombre más habitual.

`exact?` busca en toda la biblioteca un lema que, aplicado a las hipótesis disponibles, cierre la meta. (En los ejemplos, `|x|` es el valor absoluto de `x`, y `n.factorial` es $n!$.) Si lo encuentra, lo propone, y el editor ofrece sustituir `exact?` por la respuesta con una pulsación. Más ejemplos:

```lean
example (x : ℝ) : 0 ≤ |x| := by exact?
```

```text
Try this:
  [apply] exact abs_nonneg x
```

```lean
example (n : ℕ) : 0 < n.factorial := by exact?
```

```text
Try this:
  [apply] exact Nat.factorial_pos n
```

> **Definición (`exact?`, `apply?`, `rw?`).** `exact?` busca un lema que cierre la meta. `apply?` busca lemas cuya conclusión encaje con la meta aunque dejen premisas por demostrar, y lista varios. `rw?` busca igualdades con las que reescribir la meta, y muestra en qué quedaría con cada una. Las tres responden con un `Try this`, y la respuesta debe sustituir a la pregunta: un archivo terminado no contiene tácticas con `?`.

`rw?` responde así:

```lean
example (xs : List ℕ) : (xs ++ []).length = xs.length := by rw?
```

```text
Try this:
  [apply] rw [List.append_nil]
  -- no goals
```

Las tres son lentas (segundos) y tienen límites. `exact?` solo encuentra pruebas de un paso: un lema y sus argumentos. Si la prueba necesita dos lemas encadenados, falla con

```text
Pruebas.lean:3:52: error: `exact?` could not close the goal. Try `apply?` to see partial suggestions.
```

y entonces toca partir el problema con un `have` y preguntar por cada parte.

### Adivinar el nombre

Los nombres de Mathlib siguen convenciones lo bastante estrictas como para acertar sin buscar. Las principales:

| Convención | Ejemplo | Enunciado |
|---|---|---|
| el nombre describe la conclusión, con los nombres de las operaciones | `mul_comm` | `a * b = b * a` |
| propiedades con nombre propio: `comm`, `assoc`, `pos`, `nonneg` | `sq_nonneg` | `0 ≤ a ^ 2` |
| las hipótesis van detrás de `_of_` | `Nat.succ_le_of_lt` | `n < m → n.succ ≤ m` |
| las hipótesis que se sobreentienden no se nombran: basta la conclusión | `mul_pos` | `0 < a → 0 < b → 0 < a * b` |
| una equivalencia termina en `_iff`, o lleva solo el nombre de su lado izquierdo | `sub_nonneg` | `0 ≤ a - b ↔ b ≤ a` |
| lo específico de un tipo lleva su prefijo | `Nat.factorial_pos` | `0 < n.factorial` |
| lo que se dice de un objeto lleva el prefijo de su tipo | `Nat.Prime.two_le` | `Nat.Prime p → 2 ≤ p` |

Los símbolos tienen nombre fijo: `add`, `sub`, `mul`, `div`, `neg`, `pow`, `le`, `lt`, `dvd` (divide, `∣`), `abs`, `zero`, `one`, `succ`. Así, «el producto de positivos es positivo» será `mul_pos`; «si `a` divide a `b`, divide a `b * c`» tendrá `dvd` y `mul` en el nombre.

La última fila de la tabla permite la notación de punto de la sección 7.8: si `hp : Nat.Prime p`, entonces `hp.two_le` es una prueba de `2 ≤ p`. Y con una equivalencia `h : a ↔ b`, `h.mp` y `h.mpr` son sus dos sentidos. Las pruebas de Mathlib están llenas de las dos cosas.

Con un nombre a medio adivinar, el autocompletado del editor hace el resto: escribe `Nat.factorial_` y mira la lista.

### La documentación y los buscadores

- La **documentación de Mathlib**, en `https://leanprover-community.github.io/mathlib4_docs/`, se genera a partir del código: cada definición y cada teorema, con su enunciado, su texto explicativo y un enlace al código fuente. Tiene buscador por nombre. Corresponde a la versión más reciente de Mathlib, no necesariamente a la tuya.
- **Loogle**, en `https://loogle.lean-lang.org/`, busca por la forma del enunciado: se le da un patrón como `_ * _ ≤ _ * _`, o una lista de constantes que deben aparecer, y devuelve los lemas que encajan.
- **Ir a la definición.** En el editor, sobre cualquier nombre, la orden de ir a la definición abre el archivo de Mathlib donde está. Los lemas vecinos suelen ser los que uno necesita después.

### Preguntar con `#check`

Cuando ya tienes el nombre, `#check` da el enunciado exacto, con los argumentos implícitos y explícitos:

```lean
#check @le_antisymm
-- @le_antisymm : ∀ {α : Type u_1} [inst : PartialOrder α] {a b : α}, a ≤ b → b ≤ a → a = b
```

## 26.7 Un ejemplo de principio a fin: hay infinitos primos

El teorema es de Euclides, y su demostración es una de las más conocidas de las matemáticas.

> **Teorema.** Para todo número natural $n$ existe un primo $p$ mayor que $n$.
>
> *Demostración.* Sea $N = n! + 1$. Como $N \neq 1$, tiene algún factor primo; sea $p$ uno de ellos. Si fuera $p \le n$, entonces $p$ dividiría a $n!$, que es el producto de todos los números de $1$ a $n$. Como también divide a $n! + 1$, dividiría a la diferencia, que es $1$. Pero ningún primo divide a $1$. Luego $p > n$. ∎

Vamos a formalizarla. No definiremos nada: los primos, el factorial y la divisibilidad están en Mathlib. El trabajo consiste en encontrar los lemas que corresponden a cada frase.

### Los ingredientes

```lean
#check Nat.Prime
-- Nat.Prime (p : ℕ) : Prop
#eval Nat.factorial 5    -- 120
#eval Nat.minFac 91      -- 7
```

`Nat.Prime p` es la proposición «`p` es primo». `Nat.factorial n` es $n!$. `Nat.minFac n` es el menor factor de `n` mayor que 1 (para `n = 1`, que no tiene ninguno, devuelve 1; de ahí la hipótesis `n ≠ 1` de `Nat.minFac_prime`): una función que se puede evaluar, y que nos da el «sea $p$ uno de ellos» de la demostración sin tener que elegir. La divisibilidad se escribe `a ∣ b`, con el símbolo `∣` (`\|`), que no es la barra vertical del teclado.

Cada frase de la demostración tiene su lema. Los hemos encontrado con `exact?` y con las convenciones de nombres:

| Frase | Lema | Enunciado |
|---|---|---|
| $n! > 0$ | `Nat.factorial_pos` | `0 < n.factorial` |
| si $N \ne 1$, su menor factor es primo | `Nat.minFac_prime` | `n ≠ 1 → Nat.Prime n.minFac` |
| el menor factor divide a $N$ | `Nat.minFac_dvd` | `n.minFac ∣ n` |
| si $0 < m \le n$, $m$ divide a $n!$ | `Nat.dvd_factorial` | `0 < m → m ≤ n → m ∣ n.factorial` |
| si $a \mid b$: $a \mid b + c$ si y solo si $a \mid c$ | `Nat.dvd_add_right` | `a ∣ b → (a ∣ b + c ↔ a ∣ c)` |
| solo el $1$ divide a $1$ | `Nat.dvd_one` | `n ∣ 1 ↔ n = 1` |
| un primo es mayor que $1$ | `Nat.Prime.one_lt` | `Nat.Prime p → 1 < p` |
| un primo es positivo | `Nat.Prime.pos` | `Nat.Prime p → 0 < p` |

### La prueba

```lean
theorem infinite_primes (n : ℕ) : ∃ p, n < p ∧ Nat.Prime p := by
  have hne : n.factorial + 1 ≠ 1 := by
    have hpos := Nat.factorial_pos n
    omega
  have hp : Nat.Prime (n.factorial + 1).minFac := Nat.minFac_prime hne
  use (n.factorial + 1).minFac
  constructor
  · by_contra hle
    push Not at hle
    have h₁ : (n.factorial + 1).minFac ∣ n.factorial := Nat.dvd_factorial hp.pos hle
    have h₂ : (n.factorial + 1).minFac ∣ n.factorial + 1 := Nat.minFac_dvd _
    have h₃ : (n.factorial + 1).minFac ∣ 1 := (Nat.dvd_add_right h₁).mp h₂
    have h₄ : (n.factorial + 1).minFac = 1 := Nat.dvd_one.mp h₃
    have h₅ := hp.one_lt
    omega
  · exact hp
```

Léela junto a la demostración en prosa.

**«Como $N \ne 1$».** El primer `have`. De `0 < n.factorial`, `omega` concluye que `n.factorial + 1 ≠ 1`. Para `omega`, `n.factorial` es un número desconocido del que solo sabe que es positivo, y no necesita más.

**«Sea $p$ uno de sus factores primos».** El segundo `have` establece que `(n.factorial + 1).minFac` es primo, y `use` lo da como testigo. Queda:

```text
case h
n : ℕ
hne : n.factorial + 1 ≠ 1
hp : Nat.Prime (n.factorial + 1).minFac
⊢ n < (n.factorial + 1).minFac ∧ Nat.Prime (n.factorial + 1).minFac
```

`constructor` separa la conjunción. La segunda parte es `hp`. La primera es el argumento.

**«Si fuera $p \le n$».** `by_contra hle` supone `¬n < p`, y `push Not` lo convierte en la forma útil:

```text
case h.left
n : ℕ
hne : n.factorial + 1 ≠ 1
hp : Nat.Prime (n.factorial + 1).minFac
hle : (n.factorial + 1).minFac ≤ n
⊢ False
```

**«Entonces $p$ dividiría a $n!$… y a la diferencia, que es $1$».** Los cuatro `have` siguientes, uno por paso. `h₁`: `p` divide a `n!`, por `Nat.dvd_factorial`, que pide que `p` sea positivo (`hp.pos`) y que `p ≤ n` (`hle`). `h₂`: `p` divide a `n! + 1`. `h₃`: luego divide a `1`; `Nat.dvd_add_right h₁` es una equivalencia, y `.mp` toma el sentido que necesitamos. `h₄`: luego `p = 1`.

**«Pero ningún primo divide a $1$».** `h₅ : 1 < p`. El contexto contiene ahora, entre otras hipótesis, `p = 1` y `1 < p`:

```text
h₄ : (n.factorial + 1).minFac = 1
h₅ : 1 < (n.factorial + 1).minFac
⊢ False
```

y `omega` cierra.

### Lo que hay que observar

La prueba formal tiene la misma estructura que la de Euclides, frase por frase, y más o menos la misma longitud. Eso es lo que da una biblioteca: sin Mathlib habríamos necesitado definir primos, factorial y divisibilidad, y demostrar los ocho lemas de la tabla, alguno de los cuales (que todo número distinto de 1 tiene un factor primo) no es corto.

Nada de la prueba es nuevo. `have`, `constructor`, `omega`, `exact`: tácticas de los capítulos 19 a 21, más tres de la sección 26.5. Y los lemas son funciones que reciben pruebas y devuelven pruebas, como todo desde el capítulo 14.

Queda mirar los axiomas:

```lean
#print axioms infinite_primes
-- 'Ch26.infinite_primes' depends on axioms: [propext, Classical.choice, Quot.sound]
```

La lista contiene los tres, pero no por el `by_contra`: `n < p` es decidible, y sobre una meta decidible `by_contra` no usa `Classical.choice`. Los trae `Nat.minFac_prime` (compruébalo con `#print axioms Nat.minFac_prime`). La lista habla de toda la cadena de dependencias, no del texto de tu prueba; es la advertencia de la sección 25.8. En Mathlib nadie se molesta en evitarlo. Observa además que el testigo sí es explícito: `(n.factorial + 1).minFac` es una expresión computable, y la prueba dice qué primo es. Clásica en sus dependencias, constructiva en el dato: la distinción de la sección 25.7.

Y, por supuesto, el teorema ya estaba:

```lean
#check Nat.exists_infinite_primes
-- Nat.exists_infinite_primes (n : ℕ) : ∃ p, n ≤ p ∧ Nat.Prime p
```

Con `≤` en lugar de `<`; una de las dos formas se sigue de la otra aplicada a `n + 1`. Antes de demostrar algo con Mathlib, busca si está.

## 26.8 Leer Mathlib con lo que sabes

### Los axiomas

Casi todo lo que demuestres con Mathlib mostrará la lista completa:

```lean
theorem sq_add_real (a b : ℝ) : (a + b) ^ 2 = a ^ 2 + 2 * a * b + b ^ 2 := by ring
theorem sq_add_nat (a b : ℕ) : (a + b) ^ 2 = a ^ 2 + 2 * a * b + b ^ 2 := by ring

#print axioms sq_add_real
-- 'Ch26.sq_add_real' depends on axioms: [propext, Classical.choice, Quot.sound]
#print axioms sq_add_nat
-- 'Ch26.sq_add_nat' depends on axioms: [propext]
```

La misma identidad y la misma táctica. Sobre `ℕ`, solo `propext`. Sobre `ℝ`, los tres: la *construcción* de los números reales y de sus operaciones usa la lógica clásica, y cualquier teorema que mencione `ℝ` la hereda. Con Mathlib, `Classical.choice` en la lista no dice nada sobre tu prueba; dice que estás haciendo matemática corriente. Lo que sigue importando es lo otro que enseñó la sección 25.8: que no aparezca `sorryAx` ni un axioma desconocido.

### Los reales no se ejecutan

```lean
def root2 : ℝ := Real.sqrt 2
```

```text
Pruebas.lean:3:4: error(lean.dependsOnNoncomputable): failed to compile definition, consider marking it as 'noncomputable' because it depends on 'Real.sqrt', which is 'noncomputable'
```

```lean
noncomputable def root2 : ℝ := Real.sqrt 2
```

Un número real, en Mathlib, es una clase de equivalencia de sucesiones de racionales que se aproximan cada vez más entre sí (sucesiones de Cauchy): un cociente, en el sentido de la sección 25.3. La suma, la resta y el producto de reales sí tienen código, pero lo que devuelven es una sucesión, no un número: `#eval (2 : ℝ) + 1` muestra `Real.ofCauchy (sorry /- 3, 3, 3, … -/)`. Operaciones como la división, la raíz cuadrada o la comparación de dos reales no tienen algoritmo, y se definen con los medios de la sección 25.7. Por eso las cuentas con reales se hacen con `norm_num`, que demuestra, y no con `#eval`, que ejecuta. Y por eso esto es un teorema clásico y no una instancia de `Decidable` con contenido:

```lean
example (a b : ℝ) : a = b ∨ a ≠ b := eq_or_ne a b
```

Si necesitas *calcular*, los tipos son `ℕ`, `ℤ` y `ℚ`, o los números de coma flotante, `Float`, que no son los reales y sobre los que casi nada es demostrable.

### El estilo

Una prueba de Mathlib no se parece a las de este libro. Es más corta y más densa: términos anónimos, notación de punto encadenada, `simp` con listas de lemas, y pocas explicaciones. Está escrita para que la mantengan expertos y para compilar deprisa, no para enseñar. No es un modelo de cómo debes escribir al empezar; sí conviene saber leerla, y todo lo que hace falta lo tienes:

- un enunciado con corchetes se lee saltando los corchetes (sección 26.3);
- `⟨_, _⟩`, `fun ⟨a, b⟩ => …`, `h.1`, `h.mp` son los constructores y proyecciones de los capítulos 14 y 17;
- `hp.one_lt` es un lema del espacio de nombres del tipo de `hp`;
- una táctica desconocida se puede buscar en la documentación, y su efecto se ve poniendo el cursor antes y después.

Para cerrar el círculo que abrió el capítulo 5: en Mathlib está también el teorema de aquella demostración.

```lean
#check irrational_sqrt_two
-- irrational_sqrt_two : Irrational √2
```

Con él, y con las propiedades de las potencias reales, la prueba de que existen dos irracionales $a$, $b$ con $a^b$ racional se escribe con un `by_cases` sobre `Irrational (√2 ^ √2)` (`Real.sqrt` es la raíz cuadrada real, que Mathlib muestra con la notación `√`, `\sqrt`; `Irrational x` es la proposición «`x` no es racional»), exactamente como la escribiría un matemático, y con la lista de tres axiomas que ya sabes leer. No la escribimos aquí; es un buen ejercicio para después del capítulo 27.

## Ejercicios

Las plantillas están en `codigo-mathlib/LibroMathlib/Cap26_Ejercicios.lean`, y las soluciones, en [F-soluciones-26.md](F-soluciones-26.md). Todos los archivos empiezan con `import Mathlib`.

**Ejercicio 26.1 (★).** Cierra cada una de estas metas con una sola táctica, eligiendo entre `ring`, `norm_num` y `linarith`.

```lean
example (a b : ℝ) : (a - b) ^ 2 = a ^ 2 - 2 * a * b + b ^ 2 := sorry

example (a b : ℝ) : (a + b) * (a - b) = a ^ 2 - b ^ 2 := sorry

example : (7 : ℝ) / 2 - 1 / 2 = 3 := sorry

example : Nat.Prime 101 := sorry

example (x y : ℝ) (h₁ : x + y ≤ 4) (h₂ : 2 ≤ x) : y ≤ 2 := sorry
```

**Ejercicio 26.2 (★).** Demuestra estos existenciales con `use`.

```lean
example : ∃ x : ℝ, x ^ 2 = 2 * x := sorry

example : ∃ a b : ℕ, 1 < a ∧ 1 < b ∧ a * b = 91 := sorry

example : ∀ x : ℝ, ∃ y : ℝ, x < y := sorry
```

**Ejercicio 26.3 (★★).** Antes de escribir nada, escribe en papel la negación de `∃ n, ∀ m, f m ≤ n` con la negación empujada hasta dentro. Después demuestra:

```lean
theorem unbounded_of_not_bounded (f : ℕ → ℕ) (h : ¬ ∃ n, ∀ m, f m ≤ n) :
    ∀ n, ∃ m, n < f m := sorry

theorem exists_not_of_not_forall (p : ℕ → Prop) (h : ¬ ∀ n, p n) : ∃ n, ¬ p n := sorry
```

**Ejercicio 26.4 (★★).** Para cada enunciado, adivina primero el nombre del lema de Mathlib con las convenciones de la sección 26.6 y compruébalo con `#check`. Si no aciertas, usa `exact?`.

```lean
example (a b c : ℝ) : a * (b + c) = a * b + a * c := sorry

example (a b : ℝ) (h : a ≤ b) : -b ≤ -a := sorry

example (a b : ℝ) (ha : 0 ≤ a) (hb : 0 ≤ b) : 0 ≤ a * b := sorry

example (a b : ℕ) (h : a ∣ b) (c : ℕ) : a ∣ b * c := sorry
```

**Ejercicio 26.5 (★★).** Demuestra la primera desigualdad al estilo de `mul_le_half_sq`, y deduce de ella la segunda.

```lean
theorem sum_sq_ge (a b : ℝ) : 2 * a * b ≤ a ^ 2 + b ^ 2 := sorry

theorem sq_add_ge (a : ℝ) : 2 * a ≤ a ^ 2 + 1 := sorry
```

**Ejercicio 26.6 (★★).** Demuestra con `ext` estas dos igualdades, una entre conjuntos y otra entre funciones.

```lean
example (s t : Set ℕ) : s ∪ t = t ∪ s := sorry

example : (fun x : ℝ => (x + 1) ^ 2) = (fun x => x ^ 2 + 2 * x + 1) := sorry
```

**Ejercicio 26.7 (★★★).** Separa de `infinite_primes` el argumento central como lema propio, y vuelve a demostrar el teorema usándolo, sin `by_contra` en la segunda prueba.

```lean
theorem prime_dvd_factorial_succ (n p : ℕ) (hp : Nat.Prime p) (h : p ∣ n.factorial + 1) :
    n < p := sorry

theorem infinite_primes' (n : ℕ) : ∃ p, n < p ∧ Nat.Prime p := sorry
```

## Resumen

- Mathlib es la biblioteca matemática de la comunidad de Lean: una sola, general y clásica. Usa los tres axiomas del capítulo 25 y ninguno más.
- Cada revisión de Mathlib va con una versión de Lean. El proyecto se crea con la plantilla `math`, fijando la toolchain; la caché (`lake exe cache get`) evita compilar la biblioteca.
- `import Mathlib` importa todo. `ℕ`, `ℤ`, `ℚ`, `ℝ` son los tipos numéricos; las funciones se muestran con `↦`.
- Mathlib define de nuevo, con más generalidad, cosas de este libro: `Even` (con un existencial, para cualquier tipo con suma); y aprovecha `List.Perm`, del núcleo.
- Los lemas se enuncian una vez, para toda una clase de tipos: `mul_comm` vale para `ℕ` y para `ℝ`. Un enunciado se lee saltando los corchetes.
- `ring` demuestra identidades polinómicas; `norm_num`, cuentas con literales; `linarith`, desigualdades lineales a partir de las hipótesis. Ninguna demuestra enunciados falsos: la resta de naturales y los cuadrados lo recuerdan.
- El estilo habitual: la idea en un `have`, las cuentas para una táctica.
- `use a` da el testigo de un existencial. `by_contra h` es la reducción al absurdo (sin axiomas si la meta es decidible). `push Not` empuja las negaciones hacia dentro (antes `push_neg`, hoy obsoleto). `ext x` reduce una igualdad de funciones o conjuntos a sus componentes.
- Para encontrar un lema: `exact?`, `apply?`, `rw?`; las convenciones de nombres; la documentación; Loogle; ir a la definición.
- La infinitud de los primos se formaliza frase a frase, con lemas de Mathlib y tácticas ya conocidas.
- Con Mathlib, `Classical.choice` aparece en casi todo, porque la construcción de `ℝ` es clásica. Los reales, en la práctica, no se ejecutan: se demuestra con `norm_num`, no se evalúa.

## Conceptos introducidos

- Mathlib: una sola biblioteca, general, clásica; organización en carpetas; dependencia de la versión (sección 26.1)
- `lake init … math`; la caché y `lake exe cache get`; `import Mathlib`; `ℕ`, `ℤ`, `ℚ`, `ℝ`; `↦` (sección 26.2)
- `Even` frente a `IsEven`; `List.Perm`; lemas genéricos sobre clases (`mul_comm`, `CommMagma`); leer un enunciado saltando los corchetes (sección 26.3)
- `ring`; `norm_num`; `linarith`; `sq_nonneg`; `mul_le_half_sq`; la idea en un `have` y las cuentas para la táctica (sección 26.4)
- `use`; `by_contra`; `push Not` (antes `push_neg`); `ext`; `Set α`, un predicado `α → Prop` envuelto en una estructura (sección 26.5)
- `exact?`, `apply?`, `rw?`; convenciones de nombres de Mathlib; `∣` y `dvd`; notación de punto sobre hipótesis (`hp.two_le`), `.mp` y `.mpr`; documentación de Mathlib, Loogle (sección 26.6)
- `Nat.Prime`, `Nat.factorial`, `Nat.minFac`; `infinite_primes`; `Nat.exists_infinite_primes` (sección 26.7)
- Axiomas en Mathlib; `ℝ` como cociente y `noncomputable`; `Real.sqrt`; `eq_or_ne`; `irrational_sqrt_two`; el estilo de Mathlib (sección 26.8)
