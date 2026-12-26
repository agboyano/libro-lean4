# Capítulo 20. Reescritura y cálculo

## Objetivos de aprendizaje

Al terminar este capítulo sabrás:

- reescribir la meta o una hipótesis con una igualdad usando `rw`, en los dos sentidos, y con lemas generales del núcleo;
- leer los errores de `rw` y distinguir sus causas: el patrón no aparece, la igualdad va en el otro sentido, los paréntesis no están donde crees, o Lean ha elegido otra instancia del lema;
- escribir un cálculo paso a paso con `calc`, con igualdades y con desigualdades;
- estructurar una prueba con `have` y `show`, y manejar definiciones y variables con `unfold`, `subst` y `congr`;
- encontrar en el núcleo el lema que necesitas a partir de las convenciones de nombres;
- demostrar una identidad algebraica sobre `Nat` combinando todo lo anterior.

## Prerrequisitos

Del registro de conceptos, este capítulo usa:

- del [capítulo 10](10-polimorfismo.md): las funciones de `List` (`++`, `length`, `reverse`, `map`);
- del [capítulo 16](16-funciones-dependientes.md): `rfl` con variables (16.5), los argumentos implícitos y `@` (16.6), y `≤` como relación de la que solo se leen lemas: `Nat.le_succ`, `Nat.le_trans`;
- del [capítulo 17](17-pares-dependientes.md): `<` sobre `Nat`, en las mismas condiciones (17.2);
- del [capítulo 18](18-igualdad.md): la igualdad y su sustitución, `motive`, la igualdad definicional y el paso δ (18.3), `▸` (18.4), `Eq.symm`, `Eq.trans` y `congrArg` (18.5), las pruebas recursivas como `zero_add` (18.6) y `calc` en modo término (18.8);
- del [capítulo 19](19-tacticas-basicas.md): el estado de prueba y las tácticas básicas, en particular `exact`, `apply`, `constructor` y el foco `·`; `#print` sobre teoremas hechos con tácticas (19.8) y `#print axioms` (19.9).

El código está en `codigo/Cap20.lean`, comprobado con la toolchain `leanprover/lean4:v4.36.0`; el archivo no importa nada.

## Motivación: calcular sin escribir el predicado

En el capítulo 18 aprendiste que usar una igualdad es sustituir: de `h : a = b` y una prueba de `P a` se obtiene `P b`. Todo lo demás (simetría, transitividad, congruencia) salía de ahí. El precio era escribir, o hacer que Lean adivinara, el predicado `P`: en qué lugares de la expresión se sustituye.

```lean
example (a b : Nat) (h : a = b) : a * a + 1 = b * b + 1 :=
  congrArg (fun x => x * x + 1) h
```

Aquí el predicado es pequeño y se escribe sin esfuerzo. Pero mira lo que cuesta un cálculo de tres pasos, de los que en el instituto se hacen de cabeza: cambiar de sitio los dos últimos sumandos de `a + b + c`.

```lean
example (a b c : Nat) : a + b + c = a + c + b :=
  calc a + b + c = a + (b + c) := Nat.add_assoc a b c
    _ = a + (c + b) := congrArg (a + ·) (Nat.add_comm b c)
    _ = a + c + b := (Nat.add_assoc a c b).symm
```

(`Nat.add_comm` es la conmutatividad que demostraste en el capítulo 18, con el nombre que tiene en el núcleo; `Nat.add_assoc` es la asociatividad, `n + m + k = n + (m + k)`, donde `n + m + k` significa `(n + m) + k`: en Lean la suma asocia por la izquierda. La sección 20.1 los presenta con calma.) Cada línea obliga a tres decisiones: qué lema usar, con qué argumentos, y dónde aplicarlo (el `congrArg (a + ·)` del segundo paso dice «dentro del segundo sumando»). Las dos últimas son contabilidad. Con lápiz y papel no las tomas: ves `b + c` en la expresión, sabes que la suma conmuta, y escribes `c + b` en su lugar.

Eso mismo hace la táctica de este capítulo:

```lean
example (a b : Nat) (h : a = b) : a * a + 1 = b * b + 1 := by
  rw [h]
```

`rw [h]` busca `a` en la meta y lo cambia por `b`. La meta queda `b * b + 1 = b * b + 1`, y la propia `rw` la cierra con `rfl` (sección 20.1). El predicado lo calcula ella. Como todas las tácticas, no añade nada a la lógica: produce un término, hecho con el mismo `congrArg` que habrías usado a mano. Lo veremos al final de la primera sección.

## 20.1 `rw`: reescribir la meta y las hipótesis

### La meta

Empecemos con dos hipótesis y una meta en la que hay que usarlas una detrás de otra.

```lean
example (a b c : Nat) (h1 : a = b) (h2 : b = c) : a + a = c + c := by
  rw [h1]
  rw [h2]
```

El estado inicial:

```text
a b c : Nat
h1 : a = b
h2 : b = c
⊢ a + a = c + c
```

Tras `rw [h1]`:

```text
a b c : Nat
h1 : a = b
h2 : b = c
⊢ b + b = c + c
```

Las dos `a` de la meta se han convertido en `b`. Tras `rw [h2]`, las dos `b` pasan a ser `c`, la meta queda `c + c = c + c`, y no hay que hacer nada más: después de reescribir, `rw` intenta cerrar la meta con `rfl`, y aquí lo consigue.

> **Definición (`rw`).** Si `h : l = r`, la táctica `rw [h]` busca en la meta la expresión `l` y sustituye todas sus apariciones por `r`. Después intenta cerrar la meta resultante con `rfl`. El nombre abrevia *rewrite*, reescribir.

Dentro de los corchetes caben varias igualdades, separadas por comas, que se aplican en orden:

```lean
example (a b c : Nat) (h1 : a = b) (h2 : b = c) : a + a = c + c := by
  rw [h1, h2]
```

Con el cursor del editor entre dos de ellas, el Infoview enseña el estado en ese punto, igual que entre dos líneas.

### En el otro sentido: `←`

Una igualdad `h : a = b` se lee de izquierda a derecha: «donde ponga `a`, pon `b`». A veces hace falta lo contrario.

```lean
example (a b : Nat) (h : a = b) (ha : a + 1 = 5) : b + 1 = 5 := by
  rw [← h]
  exact ha
```

La meta habla de `b`, y lo que sabemos, `ha`, habla de `a`. `rw [← h]` usa `h` de derecha a izquierda: cambia `b` por `a`.

```text
a b : Nat
h : a = b
ha : a + 1 = 5
⊢ a + 1 = 5
```

La flecha se escribe `\l` o `\<-`, y también vale la forma ASCII `<-`. `rw [← h]` hace lo mismo que `rw [h.symm]`.

### Una hipótesis: `at`

La otra manera de casar la meta con `ha` es cambiar `ha`.

```lean
example (a b : Nat) (h : a = b) (ha : a + 1 = 5) : b + 1 = 5 := by
  rw [h] at ha
  exact ha
```

```text
a b : Nat
h : a = b
ha : b + 1 = 5
⊢ b + 1 = 5
```

`rw [h] at ha` reescribe en la hipótesis `ha` y deja la meta como estaba. La hipótesis conserva el nombre, pero ya no dice lo mismo: la antigua `ha : a + 1 = 5` ha desaparecido del contexto. Esto es razonar hacia delante, de las hipótesis hacia la meta; en el capítulo 19 casi todo iba hacia atrás.

Se pueden nombrar varias hipótesis:

```lean
example (a b c : Nat) (h : a = b) (h1 : a + c = 0) (h2 : c + a = 1) :
    b + c = 0 ∧ c + b = 1 := by
  rw [h] at h1 h2
  exact ⟨h1, h2⟩
```

Para incluir la meta en la lista se escribe `⊢`, como en `rw [h] at h1 ⊢`.

### Lemas generales como reglas de reescritura

Lo que va entre corchetes no tiene por qué ser una hipótesis. Vale cualquier prueba de una igualdad, y las más útiles son los teoremas de la biblioteca. Dos que ya conoces, con los nombres que tienen en el núcleo:

```lean
#check Nat.add_comm     -- Nat.add_comm (n m : Nat) : n + m = m + n
#check Nat.add_assoc    -- Nat.add_assoc (n m k : Nat) : n + m + k = n + (m + k)
```

Como se dijo en la motivación, `n + m + k` significa `(n + m) + k`: la suma asocia por la izquierda. `Nat.add_assoc` dice que los paréntesis se pueden mover a la derecha.

Estos lemas son igualdades *para todo* `n`, `m`, `k`. `rw` los trata como reglas con huecos: busca en la meta una expresión con la forma del lado izquierdo, y de ella deduce qué valen `n`, `m` y `k`. Es la misma unificación que hacía `apply` en la sección 19.6. El cálculo de la motivación queda así:

```lean
theorem add_right_comm (a b c : Nat) : a + b + c = a + c + b := by
  rw [Nat.add_assoc]
  rw [Nat.add_comm b c]
  rw [← Nat.add_assoc]
```

Tras `rw [Nat.add_assoc]`:

```text
a b c : Nat
⊢ a + (b + c) = a + c + b
```

`rw` ha encontrado `a + b + c`, que tiene la forma `n + m + k` con `n := a`, `m := b`, `k := c`, y la ha cambiado por `a + (b + c)`. El lado derecho, `a + c + b`, también tiene esa forma, pero con otros valores, y no se toca: una vez que el primer encaje fija los huecos, `rw` solo reescribe las apariciones de *esa* expresión.

En el segundo paso hemos dado los argumentos a mano: `Nat.add_comm b c` es exactamente la igualdad `b + c = c + b`.

```text
a b c : Nat
⊢ a + (c + b) = a + c + b
```

Sin argumentos, `rw [Nat.add_comm]` habría encajado con la primera suma que encontrara, que no es la que queremos; lo veremos en la sección siguiente. El tercer paso usa la asociatividad de derecha a izquierda: convierte `a + (c + b)` en `a + c + b`. Los dos lados coinciden, y el `rfl` final de `rw` cierra la meta.

Las hipótesis con `∀` funcionan igual que los lemas:

```lean
example (f : Nat → Nat) (hf : ∀ x, f x = x + 1) : f (f 0) = 2 := by
  rw [hf, hf]
```

El primer `rw [hf]` encaja `f x` con la aplicación de fuera, con `x := f 0`, y deja `f 0 + 1 = 2`. El segundo encaja con `f 0` y deja `0 + 1 + 1 = 2`, que el `rfl` final cierra: son números concretos.

### Qué hace `rw` por debajo

Pongámosle nombre al primer ejemplo para poder imprimirlo.

```lean
theorem two_steps (a b c : Nat) (h1 : a = b) (h2 : b = c) : a + a = c + c := by
  rw [h1, h2]

#print two_steps
-- theorem two_steps : ∀ (a b c : Nat), a = b → b = c → a + a = c + c :=
-- fun a b c h1 h2 =>
--   Eq.mpr (id (congrArg (fun _a => _a + _a = c + c) h1))
--     (Eq.mpr (id (congrArg (fun _a => _a + _a = c + c) h2)) (Eq.refl (c + c)))
```

Hay una pieza nueva, `Eq.mpr`, y el resto lo conoces.

```lean
#check @Eq.mpr    -- @Eq.mpr : {α β : Sort u_1} → α = β → β → α
```

`Eq.mpr` dice: si dos tipos son iguales y tienes un valor del segundo, tienes un valor del primero. Aquí los «tipos» son proposiciones. Mira el primer argumento del `Eq.mpr` de fuera: `congrArg (fun _a => _a + _a = c + c) h1`. Es `congrArg` aplicado a `h1 : a = b` y a una función que, dado `_a`, devuelve la *proposición* `_a + _a = c + c`. Su tipo es, por tanto,

```text
(a + a = c + c) = (b + b = c + c)
```

una igualdad entre dos proposiciones: la meta de antes y la meta de después. `Eq.mpr` la usa para convertir una prueba de la segunda en una prueba de la primera. Ese es todo el mecanismo:

1. `rw` localiza las apariciones de `a` y las abstrae en una función `fun _a => …`. Es el `motive` de la sección 18.4: el predicado que allí escribías tú.
2. Con `congrArg` obtiene que la meta vieja es igual a la nueva.
3. Con `Eq.mpr` cambia una por otra.

Al final aparece `Eq.refl (c + c)`: el `rfl` con el que `rw` cerró la última meta. El `id` es una marca interna que no altera nada (`id x` es `x`).

> **Intuición.** `rw [h]` es `h ▸ …` con mejores modales: tú dices qué igualdad usar y en qué sentido, y la táctica calcula el predicado. Cuando no pueda calcularlo, fallará, y el mensaje hablará de ese predicado con el nombre de `motive`.

## 20.2 Errores típicos de `rw`

`rw` es una táctica sencilla: busca una expresión con una forma dada, la primera que encuentra, y sustituye. «Primera» tiene un sentido preciso: `rw` recorre la expresión de fuera adentro y, a igual nivel, de izquierda a derecha (es el comportamiento observado en v4.36.0). No reordena sumas, no prueba el lema al revés, no despliega definiciones. Casi todos sus errores vienen de esperar que haga algo de eso.

### El patrón no aparece

```lean
example (a b : Nat) (h : a = b) (ha : a + 1 = 5) : b + 1 = 5 := by
  rw [h]
```

```text
Pruebas.lean:2:6: error: Tactic `rewrite` failed: Did not find an occurrence of the pattern
  a
in the target expression
  b + 1 = 5

a b : Nat
h : a = b
ha : a + 1 = 5
⊢ b + 1 = 5
```

El mensaje dice qué buscaba (`a`, el lado izquierdo de `h`) y dónde (en la meta, *target*), y muestra el estado. En la meta no hay ninguna `a`. La que hay es `b`, el lado *derecho* de `h`: hacía falta `rw [← h]`. Es el error más frecuente, y la corrección casi siempre es una flecha o un `at`. (El mensaje dice `rewrite` y no `rw`: `rewrite` es la táctica que reescribe, y `rw` es `rewrite` seguida del intento con `rfl`.)

### El patrón no aparece, aunque lo estés viendo

```lean
example (a b c : Nat) : a + b + c = a + c + b := by
  rw [Nat.add_comm b c]
```

```text
Pruebas.lean:2:6: error: Tactic `rewrite` failed: Did not find an occurrence of the pattern
  b + c
in the target expression
  a + b + c = a + c + b
```

Parece que `b + c` está ahí, en `a + b + c`. No está: `a + b + c` es `(a + b) + c`, y sus subexpresiones son `a + b`, `a`, `b` y `c`. `rw` busca en el árbol de la expresión, no en los caracteres con que se imprime. Por eso el guion de `add_right_comm` empezaba moviendo los paréntesis con `Nat.add_assoc`: para que `b + c` existiera.

> **Advertencia.** Antes de reescribir dentro de una suma o un producto de tres o más términos, pon mentalmente los paréntesis: `a + b + c` es `(a + b) + c`, y `a * b * c` es `(a * b) * c`. Si dudas, pasa el ratón por encima de la expresión en el Infoview: resalta las subexpresiones de verdad.

### `rw` encuentra otra cosa

```lean
example (a b c : Nat) : a + b + c = a + c + b := by
  rw [Nat.add_comm]
```

```text
Pruebas.lean:1:49: error: unsolved goals
a b c : Nat
⊢ c + (a + b) = a + c + b
```

Aquí `rw` no ha fallado. `Nat.add_comm`, sin argumentos, es `n + m = m + n` con dos huecos, y la primera expresión de esa forma que `rw` encuentra es la suma entera `(a + b) + c`, con `n := a + b` y `m := c`. La ha cambiado por `c + (a + b)`. El error es el de siempre cuando un guion termina antes de tiempo, `unsolved goals`, y la meta que muestra es el resultado de una reescritura que no querías.

La solución es decirle a `rw` cuál quieres, dando argumentos. Aquí, una vez movidos los paréntesis con `Nat.add_assoc` para que `b + c` exista: `Nat.add_comm b c`, o solo el primero, `Nat.add_comm b`, si basta para distinguir.

### El `rfl` que `rw` no hace

```lean
example (a b : Nat) (h : a = b) : a + 0 = b := by
  rw [h]
```

```text
Pruebas.lean:1:47: error: unsolved goals
a b : Nat
h : a = b
⊢ b + 0 = b
```

La reescritura ha ido bien, y la meta que queda, `b + 0 = b`, es de las que `rfl` prueba calculando (sección 16.5). Pero el `rfl` que `rw` intenta al terminar es una versión barata: comprueba que los dos lados son la misma expresión casi sin calcular, para no perder tiempo en cada reescritura. Sí hace cuentas entre números escritos con cifras: `3 + 1` y `4`, `2 * 2` y `4`, e incluso `n + 2` y `n + 1 + 1`. Lo que no hace es desplegar definiciones, y `b + 0 = b` necesita desplegar la de la suma. (Comportamiento observado en v4.36.0.) Cuando lo que falta es un cálculo, hay que pedirlo:

```lean
example (a b : Nat) (h : a = b) : a + 0 = b := by
  rw [h]
  exact rfl
```

### `motive is not type correct`

El último error es raro en este capítulo y frecuente con tipos dependientes. Lo enseñamos para que lo reconozcas. Con el `Vec` del capítulo 16:

```lean
example (α : Type) (n : Nat) (v : Vec α (0 + n)) :
    v.toList.length = v.toList.length := by
  rw [Nat.zero_add]
```

```text
Pruebas.lean:11:6: error: Tactic `rewrite` failed: motive is not type correct:
  fun _a => v.toList.length = v.toList.length
Error: Application type mismatch: The argument
  v
has type
  Vec α (0 + n)
but is expected to have type
  Vec α _a
in the application
  v.toList
```

(El mensaje sigue con una explicación general y el estado.) `rw` ha encontrado `0 + n`: no está a la vista, pero es un argumento implícito de `v.toList`, que por entero es `@Vec.toList α (0 + n) v`. Al abstraerlo como `_a`, la función que resulta no tiene sentido: `v.toList` pediría un `Vec α _a`, y el tipo de `v` sigue siendo `Vec α (0 + n)`. Cambiar el índice sin cambiar a la vez el tipo de `v` deja una expresión mal tipada, y `rw` solo sabe hacer lo primero. Es la situación de `Vec.cast` (sección 18.4) y de la deuda del vector (sección 18.6): para cambiar el índice hay que convertir también el dato, y `rw` no lo hace. Cuando aparezca, la salida suele ser otra herramienta (`subst`, en la sección 20.5, o `simp`, en el capítulo 21), no insistir con `rw`.

## 20.3 `calc`

### Cada paso, a la vista

El guion de `add_right_comm` es correcto y corto, pero no se puede leer sin el Infoview: las tres líneas dicen qué lemas se usan, no qué expresión hay en cada momento. `calc`, que conoces de la sección 18.8 en modo término, pone las expresiones intermedias en el texto. Dentro de un bloque de tácticas se usa igual, y cada paso se puede justificar con su propio `by`:

```lean
example (a b c : Nat) : a + b + c = a + c + b := by
  calc a + b + c
      = a + (b + c) := by rw [Nat.add_assoc]
    _ = a + (c + b) := by rw [Nat.add_comm b c]
    _ = a + c + b := by rw [Nat.add_assoc]
```

Cada línea enuncia una igualdad y la prueba. La de cada paso es una meta pequeña e independiente: en la primera, `a + b + c = a + (b + c)`, y basta `rw [Nat.add_assoc]`. Fíjate en el último paso: su meta es `a + (c + b) = a + c + b`, y ya no hace falta la flecha, porque `rw [Nat.add_assoc]` encuentra `a + c + b` en el lado derecho y lo lleva a `a + (c + b)`. Dentro de un paso da igual qué lado se reescribe: lo que cuenta es que al final coincidan.

`calc` es más largo que una lista de `rw`, y a cambio da dos cosas. La primera, que se lee: quien no conozca los lemas puede seguir el cálculo. La segunda, que los errores quedan localizados. Si en el último paso olvidamos conmutar:

```lean
example (a b c : Nat) : a + b + c = a + c + b := by
  calc a + b + c
      = a + (b + c) := by rw [Nat.add_assoc]
    _ = a + c + b := by rw [Nat.add_assoc]
```

```text
Pruebas.lean:4:21: error: unsolved goals
a b c : Nat
⊢ a + (b + c) = a + (c + b)
```

El error señala la línea 4, el paso que no sale, y la meta dice qué le falta: tras reasociar, los dos lados difieren en el orden de `b` y `c`. En una cadena de `rw` habrías visto una meta final que no cuadra, sin saber qué eslabón falla.

### Desigualdades

En la sección 18.8 quedó dicho, sin ejemplo, que `calc` sirve para otras relaciones. Las primeras que interesan son `≤` y `<` sobre `Nat`. Todavía no hemos visto cómo están definidas (llegará en el capítulo 23); como en los capítulos 16 y 17, basta con leer los tipos de algunos lemas:

```lean
#check @Nat.le_trans
-- @Nat.le_trans : ∀ {n m k : Nat}, n ≤ m → m ≤ k → n ≤ k
#check Nat.le_succ
-- Nat.le_succ (n : Nat) : n ≤ n.succ
#check @Nat.add_le_add_right
-- @Nat.add_le_add_right : ∀ {n m : Nat}, n ≤ m → ∀ (k : Nat), n + k ≤ m + k
#check @Nat.add_le_add_left
-- @Nat.add_le_add_left : ∀ {n m : Nat}, n ≤ m → ∀ (k : Nat), k + n ≤ k + m
```

Los dos últimos dicen que se puede sumar lo mismo a los dos lados de una desigualdad, por la derecha o por la izquierda. (`n.succ` es `n + 1`.)

Un `calc` puede mezclar relaciones:

```lean
example (a b c : Nat) (h1 : a ≤ b) (h2 : b = c) : a ≤ c + 1 := by
  calc a ≤ b := h1
    _ = c := h2
    _ ≤ c + 1 := Nat.le_succ c
```

De `a ≤ b`, `b = c` y `c ≤ c + 1` se concluye `a ≤ c + 1`. `calc` sabe componer cada pareja: `≤` con `=` da `≤`, `≤` con `≤` da `≤` (es `Nat.le_trans`), y `<` con `≤` da `<`:

```lean
example (a b c d : Nat) (h1 : a < b) (h2 : b ≤ c) (h3 : c = d) : a < d := by
  calc a < b := h1
    _ ≤ c := h2
    _ = d := h3
```

La relación del resultado es la más fuerte que se puede garantizar: si algún paso es estricto, el total es estricto. Lo que `calc` no puede hacer es encadenar relaciones que van en sentidos opuestos, como `≤` y `≥`.

> **Nuevo concepto (cadena de relaciones).** Un bloque `calc` encadena pasos `e₀ R₁ e₁`, `_ R₂ e₂`, …, donde cada `Rᵢ` es una relación (`=`, `≤`, `<`…), y prueba `e₀ R eₙ` para la relación `R` que resulta de componerlas. Lean sabe componer dos relaciones cuando alguien ha declarado cómo (para `Nat`, la biblioteca ya lo ha hecho); la declaración es una instancia de una clase, `Trans`, que no necesitaremos escribir.

Las justificaciones de un paso son términos, y por tanto pueden ser un lema aplicado:

```lean
theorem add_le_add_both (a b : Nat) (h : a ≤ b) : a + a ≤ b + b := by
  calc a + a ≤ b + a := Nat.add_le_add_right h a
    _ ≤ b + b := Nat.add_le_add_left h b
```

Primero se cambia el sumando de la izquierda, después el de la derecha. Con igualdades habría bastado un `rw`. Con desigualdades no: `rw` reescribe con igualdades, y `a ≤ b` no permite sustituir `a` por `b` en cualquier sitio (en `5 - a`, por ejemplo, la desigualdad se daría la vuelta). Cada lema como `Nat.add_le_add_right` dice que una operación concreta respeta el orden.

## 20.4 `have` y `show`: estructurar una prueba

### `have`: un resultado intermedio

Una demostración en papel no va de las hipótesis a la conclusión de un tirón. Establece hechos intermedios («observemos que…») y luego los usa. La táctica para eso es `have`.

```lean
example (a b c : Nat) (h1 : a ≤ b) (h2 : b ≤ c) : a ≤ c + 1 := by
  have h : a ≤ c := Nat.le_trans h1 h2
  have h' : c ≤ c + 1 := by
    apply Nat.le_succ
  exact Nat.le_trans h h'
```

Tras el primer `have`:

```text
a b c : Nat
h1 : a ≤ b
h2 : b ≤ c
h : a ≤ c
⊢ a ≤ c + 1
```

La meta no ha cambiado. Lo que ha cambiado es el contexto: hay una hipótesis nueva, `h`, con el enunciado que hemos escrito y la prueba que hemos dado.

> **Definición (`have`).** `have h : P := e` añade al contexto la hipótesis `h : P`, donde `e` es una prueba de `P`. La prueba puede ser un término o un bloque `by`. La meta queda igual.

El segundo `have` usa un bloque `by` sangrado: dentro de él la meta es `c ≤ c + 1`, y al terminar se vuelve a la meta principal con `h'` disponible. Tras él:

```text
a b c : Nat
h1 : a ≤ b
h2 : b ≤ c
h : a ≤ c
h' : c ≤ c + 1
⊢ a ≤ c + 1
```

En términos, `have` no es nada nuevo: probar un hecho `P` y usarlo después es aplicar una función `fun h => …`, el resto de la prueba, a la prueba de `P`. Por Curry-Howard es el `let` de los programas: un valor intermedio con nombre. Es el `have` de los términos (sección 14.10), ahora como táctica.

Con `have` se razona en el sentido contrario al de `apply`. Este es `compose`, que la sección 19.2 demostró hacia atrás, en los dos sentidos:

```lean
example (A B C : Prop) (f : A → B) (g : B → C) : A → C := by
  intro a
  apply g
  apply f
  exact a

example (A B C : Prop) (f : A → B) (g : B → C) : A → C := by
  intro a
  have b : B := f a
  exact g b
```

En el primero la meta va cambiando, de `C` a `B` y de `B` a `A`, y el contexto no se toca. En el segundo la meta es `C` todo el tiempo y lo que crece es el contexto: de `a` sale `b`, y de `b`, lo que se pedía.

> **Nuevo concepto (Razonamiento hacia delante).** Razonar *hacia delante* (forward reasoning) es partir de las hipótesis y añadirles consecuencias hasta que una de ellas sea la meta. Es el sentido contrario al razonamiento hacia atrás de la sección 19.2, que parte de la meta y la cambia por lo que haría falta para probarla. Una misma regla sirve en los dos sentidos: con `f : A → B`, `apply f` usa $(\to\text{E})$ hacia atrás, y `have b := f a` la usa hacia delante.

La sección 20.1 ya dio un paso así, con `rw … at`; también van hacia delante `obtain` y `cases` cuando abren una hipótesis. Con `show_term` (sección 19.8) se ve que los dos guiones construyen casi el mismo término:

```text
Try this:
  [apply] exact fun a => g (f a)
```

```text
Try this:
  [apply] exact fun a =>
    have b := f a;
    g b
```

El segundo conserva el `have`. Al sustituir `b` por su prueba queda el primero.

Un `have` tiene una ventaja sobre un `apply`: no toca la meta. Añade una hipótesis y nada más, así que no es una decisión de las de la sección 19.7, y lo peor que puede pasar es que el hecho nuevo no sirva. En la práctica las pruebas mezclan los dos sentidos: hacia atrás mientras la forma de la meta diga qué hacer, y hacia delante cuando lo que orienta son las hipótesis.

`have` no hace falta nunca: siempre se podría poner la prueba del hecho intermedio en el lugar donde se usa. Sirve para lo mismo que una variable local en un programa: dar nombre a un resultado, enunciarlo para que se lea, y usarlo varias veces sin repetir su prueba. Si omites el nombre (`have : P := …`), Lean llama `this` a la hipótesis.

### `show`: decir cuál es la meta

`show` no prueba nada. Declara qué meta hay.

```lean
example (A B : Prop) (a : A) (b : B) : A ∧ B := by
  constructor
  · show A
    exact a
  · show B
    exact b
```

Aquí cumple su primera función: documentar. Quien lea el guion sin Infoview sabe qué se prueba en cada punto. Y es documentación comprobada. Si no dice la verdad, Lean protesta:

```lean
example (A B : Prop) (a : A) (b : B) : A ∧ B := by
  constructor
  · show B
    exact b
  · show A
    exact a
```

```text
Pruebas.lean:3:4: error: `show` tactic failed, pattern
  B
is not definitionally equal to target
  A
Pruebas.lean:5:4: error: `show` tactic failed, pattern
  A
is not definitionally equal to target
  B
```

El mensaje da la pista de la segunda función: lo que se escribe tras `show` no tiene que ser idéntico a la meta, sino *definicionalmente igual* a ella (sección 18.3). `show` puede, entonces, cambiar la forma en que la meta está escrita por otra que el kernel identifica con ella.

```lean
def double (n : Nat) : Nat := n + n

example (n : Nat) : double n = 2 * n := by
  show n + n = 2 * n
  rw [Nat.two_mul]
```

`double n` y `n + n` son la misma cosa tras un paso δ. Para Lean, las metas `double n = 2 * n` y `n + n = 2 * n` son la misma proposición; para `rw`, que busca formas, no. Tras el `show`, la meta está escrita de la segunda manera, y `Nat.two_mul : 2 * n = n + n` reescribe el lado derecho y cierra. Sin el `show`, `rw [Nat.two_mul]` reescribiría igual el lado derecho, que está a la vista, pero dejaría `double n = n + n` sin cerrar: su `rfl` final no despliega `double` (sección 20.2). Con el `show`, lo que queda es `n + n = n + n`.

> **Definición (`show`).** `show P` comprueba que la meta es definicionalmente igual a `P` y la sustituye por `P`. No añade ningún razonamiento a la prueba (en el término solo deja una marca `id`, como la de la sección 20.1): por la regla de conversión (sección 16.5), una prueba de `P` ya es una prueba de la meta original.

### Pruebas recursivas con `rw`

Con `show` y `rw` se puede volver sobre las pruebas recursivas de la sección 18.6. Allí, el paso inductivo de `zero_add` era `congrArg (· + 1) (zero_add n)`: había que ver que `0 + (n + 1)` se calcula a `(0 + n) + 1` y envolver la hipótesis de inducción en una congruencia. Con tácticas:

```lean
theorem my_zero_add : ∀ n : Nat, 0 + n = n
  | 0 => rfl
  | n + 1 => by
    show (0 + n) + 1 = n + 1
    rw [my_zero_add n]
```

En la segunda ecuación la meta es `0 + (n + 1) = n + 1`. El `show` la reescribe como `(0 + n) + 1 = n + 1`, que es lo mismo por definición de la suma: `Nat.add` hace recursión en el segundo argumento (sección 16.5). Ahora la expresión `0 + n` está a la vista, y la llamada recursiva `my_zero_add n : 0 + n = n` es una igualdad con la que reescribir. Queda `n + 1 = n + 1`.

El esquema se repite con cualquier tipo recursivo. Para listas:

```lean
theorem my_append_nil {α : Type} : ∀ xs : List α, xs ++ [] = xs
  | [] => rfl
  | x :: xs => by
    show x :: (xs ++ []) = x :: xs
    rw [my_append_nil xs]
```

Calcular un paso para que aparezca la expresión pequeña, reescribir con la llamada recursiva, y cerrar. El capítulo 22 convertirá este esquema en una táctica, `induction`; lo que hay debajo seguirá siendo esto.

## 20.5 `unfold`, `subst` y `congr`

Tres tácticas menores para tres situaciones concretas.

### `unfold`: desplegar una definición

`show` obliga a escribir la meta entera. Si solo quieres sustituir una función por su definición, `unfold` lo hace por ti:

```lean
example (n : Nat) : double n = 2 * n := by
  unfold double
  rw [Nat.two_mul]
```

```text
n : Nat
⊢ n + n = 2 * n
```

`unfold double` da el paso δ en todas las apariciones de `double`. Con una función recursiva, `unfold` despliega todas sus apariciones, también las que tienen una variable como argumento, y deja un `match` en la meta; ahí conviene `rw [f]`, como veremos enseguida. Con `at h` actúa sobre una hipótesis:

```lean
example (n : Nat) (h : double n = 6) : n + n = 6 := by
  unfold double at h
  exact h
```

En este último ejemplo, el `unfold` es para ti, no para Lean: `exact h` habría funcionado directamente, porque `exact` compara tipos salvo igualdad definicional. Las que necesitan ver la forma desplegada son las tácticas que buscan patrones, como `rw`, y su `rfl` final, que no despliega definiciones.

También se puede desplegar con `rw`, poniendo entre corchetes el nombre de la función:

```lean
example (n : Nat) : double n = 2 * n := by
  rw [double, Nat.two_mul]
```

`rw [double]` reescribe con la ecuación que define a `double`. Con funciones definidas por casos es la forma más cómoda: `rw [f]` aplica la ecuación que corresponda al argumento. Con una función recursiva se ve la diferencia con `unfold`:

```lean
def sumTo : Nat → Nat
  | 0 => 0
  | n + 1 => sumTo n + (n + 1)

example (n : Nat) : sumTo (n + 1) = n + 1 + sumTo n := by
  rw [sumTo, Nat.add_comm]
```

Tras `rw [sumTo]` la meta es `sumTo n + (n + 1) = n + 1 + sumTo n`: ha aplicado la segunda ecuación a `sumTo (n + 1)` y no ha tocado `sumTo n`, a la que no corresponde ninguna. `unfold sumTo` habría desplegado también esa, y habría dejado `match n with | 0 => 0 | n.succ => sumTo n + (n + 1)` en el lado derecho.

### `subst`: eliminar una variable

Cuando una hipótesis dice que una *variable* es igual a algo, la variable sobra: se puede sustituir en todas partes y olvidarla.

```lean
example (a b : Nat) (h : b = a + 1) : b + b = a + 1 + b := by
  subst h
  exact rfl
```

```text
a : Nat
⊢ a + 1 + (a + 1) = a + 1 + (a + 1)
```

`subst h` ha cambiado `b` por `a + 1` en la meta (y lo habría hecho en todas las hipótesis), y ha borrado del contexto tanto `b` como `h`. Es más radical que `rw [h] at …`: no hay que enumerar dónde, y funciona aunque el tipo de otras hipótesis dependa de la variable, que es justo el caso en que `rw` se queja del `motive`. En términos, es el `match h with | rfl => …` de la sección 18.4.

A cambio, exige que uno de los dos lados sea una variable:

```lean
example (a : Nat) (h : a + 1 = 3) : a + 1 + 1 = 4 := by
  subst h
```

```text
Pruebas.lean:2:2: error: Tactic `subst` failed: invalid equality proof, it is not of the form (x = t) or (t = x)
  a + 1 = 3

a : Nat
h : a + 1 = 3
⊢ a + 1 + 1 = 4
```

Ni `a + 1` ni `3` son variables, y no hay nada que eliminar. Aquí lo que corresponde es `rw`:

```lean
example (a : Nat) (h : a + 1 = 3) : a + 1 + 1 = 4 := by
  rw [h]
```

### `congr`: igualdad de aplicaciones

`congrArg` decía: si `a = b`, entonces `f a = f b`. La táctica `congr` aplica esa idea hacia atrás. Si la meta es una igualdad entre dos aplicaciones de la misma función, la cambia por la igualdad de los argumentos.

```lean
example (f : Nat → Nat) (a b : Nat) (h : a = b) : f (a + 1) = f (b + 1) := by
  congr 1
  rw [h]
```

```text
f : Nat → Nat
a b : Nat
h : a = b
⊢ a + 1 = b + 1
```

El número indica cuántos niveles se desciende. Sin él, `congr` sigue bajando mientras puede, y prueba además a cerrar las metas con las hipótesis; a veces llega más lejos de lo que conviene, y `congr 1` es la forma prudente. En este ejemplo `rw [h]` bastaba sin más; `congr` gana su sitio cuando los dos lados son expresiones grandes que solo difieren en un rincón.

## 20.6 Buscar lemas en el núcleo; convenciones de nombres

Para reescribir con un lema hay que saber cómo se llama. El núcleo trae miles, y nadie los sabe de memoria. No hace falta: los nombres siguen convenciones, y con ellas se adivinan.

### Cómo se forman los nombres

Un lema se nombra describiendo su enunciado, de izquierda a derecha, con estas reglas:

- va en el espacio de nombres del tipo del que habla: `Nat.`, `List.`;
- cada operación tiene una palabra: `add` (`+`), `mul` (`*`), `sub` (`-`), `succ`, `zero`, `one`, `two`, `le` (`≤`), `lt` (`<`), `append` (`++`), `cons` (`::`), `nil` (`[]`), y las funciones conservan su nombre (`length`, `reverse`, `map`);
- las propiedades clásicas tienen abreviatura: `comm` (conmutativa), `assoc` (asociativa);
- cuando el nombre menciona las hipótesis, van al final, tras `of`: `Nat.le_of_lt`. Muchos lemas no las mencionan (`Nat.add_le_add_right`).

Algunos ejemplos de aritmética. Lee cada nombre junto a su enunciado:

```lean
#check Nat.mul_comm      -- Nat.mul_comm (n m : Nat) : n * m = m * n
#check Nat.mul_assoc     -- Nat.mul_assoc (n m k : Nat) : n * m * k = n * (m * k)
#check Nat.mul_add       -- Nat.mul_add (n m k : Nat) : n * (m + k) = n * m + n * k
#check Nat.add_mul       -- Nat.add_mul (n m k : Nat) : (n + m) * k = n * k + m * k
#check Nat.add_zero      -- Nat.add_zero (n : Nat) : n + 0 = n
#check Nat.mul_one       -- Nat.mul_one (n : Nat) : n * 1 = n
#check Nat.two_mul       -- Nat.two_mul (n : Nat) : 2 * n = n + n
```

`Nat.mul_add` es «un producto por una suma», `n * (m + k)`: la distributiva por la izquierda. `Nat.add_mul` es «una suma por algo», `(n + m) * k`: la distributiva por la derecha. `Nat.add_zero` es `n + 0`, y `Nat.zero_add` es `0 + n`. El nombre describe el lado izquierdo, que es lo que `rw` va a buscar; el derecho es «lo que sale».

Con listas, igual:

```lean
#check @List.length_append
-- @List.length_append : ∀ {α : Type u_1} {as bs : List α}, (as ++ bs).length = as.length + bs.length
#check @List.reverse_append
-- @List.reverse_append : ∀ {α : Type u_1} {as bs : List α}, (as ++ bs).reverse = bs.reverse ++ as.reverse
#check @List.reverse_reverse
-- @List.reverse_reverse : ∀ {α : Type u_1} (as : List α), as.reverse.reverse = as
#check @List.length_reverse
-- @List.length_reverse : ∀ {α : Type u_1} {as : List α}, as.reverse.length = as.length
#check @List.append_assoc
-- @List.append_assoc : ∀ {α : Type u_1} (as bs cs : List α), as ++ bs ++ cs = as ++ (bs ++ cs)
```

Aquí la función se nombra primero y su argumento después: `length_append` es «la longitud de una concatenación», y `reverse_append`, «la inversa de una concatenación». Con hipótesis: `Nat.le_of_lt` es «`≤` a partir de `<`», es decir, `n < m → n ≤ m`.

Estas convenciones son las de la biblioteca, no una regla del lenguaje, y tienen excepciones. Pero aciertan casi siempre.

### El procedimiento

Cuando necesites un lema:

1. **Escribe el enunciado que querrías**, o al menos su lado izquierdo. ¿La longitud de una lista invertida? `(xs.reverse).length`.
2. **Forma el nombre** con las reglas: `List.length_reverse`.
3. **Compruébalo** con `#check`. Si existe, verás el enunciado exacto, con sus argumentos explícitos e implícitos.
4. **Si no existe, deja que el editor te ayude.** Escribe `List.length_` y espera: el autocompletado lista todos los nombres que empiezan así, cada uno con su tipo.

Dos ejemplos en los que cada lema se ha encontrado de esa manera:

```lean
example (xs ys : List Nat) : (xs ++ ys).reverse.length = ys.length + xs.length := by
  rw [List.length_reverse, List.length_append, Nat.add_comm]

example (xs ys : List Nat) : (xs.reverse ++ ys.reverse).reverse = ys ++ xs := by
  rw [List.reverse_append, List.reverse_reverse, List.reverse_reverse]
```

En el primero, la meta empieza por «la longitud de una inversa», luego queda «la longitud de una concatenación», y al final dos sumandos en el orden contrario. En el segundo, «la inversa de una concatenación» da `ys.reverse.reverse ++ xs.reverse.reverse`, y hay que quitar dos inversas dobles: una por cada `List.reverse_reverse`, porque el primer `rw` fija el hueco en `ys` y no toca la de `xs`.

> **Para profundizar.** Lean puede buscar por ti. La táctica `exact?` recorre la biblioteca en busca de un lema que cierre la meta tal cual, y propone el término:
>
> ```lean
> example (a b : Nat) : a + b = b + a := by
>   exact?
> -- Try this:
> --   [apply] exact Nat.add_comm a b
> ```
>
> Solo encuentra lo que cierra la meta en un paso, y es lenta con bibliotecas grandes. El capítulo 26 la retoma junto con otras herramientas de búsqueda. No la dejes en una prueba terminada: sustitúyela por lo que propone.

## 20.7 Ejemplo mayor: el cuadrado de una suma

Vamos a demostrar la identidad notable

$$(a + b)^2 = a^2 + 2ab + b^2$$

para números naturales, escribiendo los cuadrados como productos para no depender de la potencia:

```text
(a + b) * (a + b) = a * a + 2 * (a * b) + b * b
```

### El plan, en papel

Antes de tocar Lean conviene tener el cálculo hecho a mano, con cada propiedad a la vista:

$$\begin{aligned}
(a + b)(a + b) &= (a + b)a + (a + b)b && \text{distributiva por la izquierda}\\
&= (aa + ba) + (ab + bb) && \text{distributiva por la derecha, dos veces}\\
&= aa + (ba + ab) + bb && \text{asociativa}\\
&= aa + (ab + ab) + bb && \text{conmutativa del producto}\\
&= aa + 2(ab) + bb && 2x = x + x
\end{aligned}$$

Cinco pasos y cinco lemas: `Nat.mul_add`, `Nat.add_mul`, `Nat.add_assoc`, `Nat.mul_comm` y `Nat.two_mul`. Los nombres salen de la sección anterior.

### Primera versión: una cadena de `rw`

```lean
example (a b : Nat) : (a + b) * (a + b) = a * a + 2 * (a * b) + b * b := by
  rw [Nat.mul_add, Nat.add_mul, Nat.add_mul]
  rw [Nat.mul_comm b a, Nat.two_mul]
  rw [Nat.add_assoc, Nat.add_assoc, Nat.add_assoc]
```

Sigámosla con el Infoview. Tras `Nat.mul_add`:

```text
a b : Nat
⊢ (a + b) * a + (a + b) * b = a * a + 2 * (a * b) + b * b
```

El producto de fuera es `(a + b) * (a + b)`, de la forma `n * (m + k)` con `n := a + b`. Tras los dos `Nat.add_mul`:

```text
a b : Nat
⊢ a * a + b * a + (a * b + b * b) = a * a + 2 * (a * b) + b * b
```

Han hecho falta dos, porque `(a + b) * a` y `(a + b) * b` son expresiones distintas y cada `rw` fija sus huecos con la primera que encuentra.

Ahora, en papel, tocaría reasociar. Aquí se ha hecho otra cosa: la segunda línea del guion conmuta `b * a` y deshace el `2 * (a * b)` del lado derecho.

```text
a b : Nat
⊢ a * a + a * b + (a * b + b * b) = a * a + (a * b + a * b) + b * b
```

Los dos lados son ya la misma suma de cuatro términos, `a * a`, `a * b`, `a * b`, `b * b`, con los paréntesis en sitios distintos. La última línea los lleva todos a la derecha con tres `Nat.add_assoc`. Cada uno encaja donde puede, a un lado o al otro de la igualdad; no hace falta saber dónde, porque el efecto conjunto es que los dos lados acaban asociados igual, y entonces `rfl` cierra.

El guion compila, y tiene tres líneas. También tiene los defectos de toda cadena de `rw`: no se entiende sin ejecutarla, el orden de los pasos se ha ajustado mirando el Infoview, y el truco final («reasocia todo y a ver si coinciden») funciona sin que quede claro por qué. Si la biblioteca cambiara el orden en que `rw` recorre la expresión, habría que rehacerlo.

### Segunda versión: `calc`

```lean
theorem square_add (a b : Nat) :
    (a + b) * (a + b) = a * a + 2 * (a * b) + b * b := by
  calc (a + b) * (a + b)
      = (a + b) * a + (a + b) * b := by rw [Nat.mul_add]
    _ = a * a + b * a + (a * b + b * b) := by rw [Nat.add_mul, Nat.add_mul]
    _ = a * a + (b * a + a * b) + b * b := by
      rw [Nat.add_assoc, Nat.add_assoc, Nat.add_assoc]
    _ = a * a + (a * b + a * b) + b * b := by rw [Nat.mul_comm b a]
    _ = a * a + 2 * (a * b) + b * b := by rw [Nat.two_mul]
```

Es el cálculo en papel, línea por línea. Las expresiones intermedias están escritas, y cada justificación es un `rw` con un solo lema, repetido a lo sumo tres veces, que solo tiene que salvar la distancia entre una línea y la siguiente. El paso de la asociatividad sigue usando el truco de reasociar los dos lados, pero ahora está encerrado en un paso cuyo enunciado dice qué se consigue.

Esta es la división del trabajo que recomendamos: `calc` para la estructura, que es lo que un lector humano necesita, y `rw` para los pasos pequeños, que es donde la contabilidad no interesa a nadie. Y `have` cuando un hecho intermedio no forma parte de la cadena.

### Usar el resultado

Un teorema probado es una regla de reescritura más. Y, como siempre, una función: se le dan argumentos.

```lean
example (n : Nat) : (n + 1) * (n + 1) = n * n + 2 * (n * 1) + 1 * 1 :=
  square_add n 1
```

### Una mirada a los axiomas

Hagamos con estos teoremas la pregunta de la sección 19.9:

```lean
#print axioms add_right_comm
-- 'add_right_comm' does not depend on any axioms
#print axioms square_add
-- 'square_add' depends on axioms: [propext]
#print axioms Nat.add_mul
-- 'Nat.add_mul' depends on axioms: [propext]
```

`add_right_comm` no usa ninguno. `square_add` depende de `propext`, el axioma que la sección 18.8 nombró de pasada. No lo hemos introducido nosotros ni lo ha introducido `rw`: viene de `Nat.add_mul`, cuya prueba en la biblioteca lo usa. Es uno de los tres axiomas que Lean añade a su teoría (sección 15.8), y no hay nada que corregir. Pero es un buen recordatorio de por qué este libro no llama constructiva a una prueba sin haber mirado: al reescribir con lemas ajenos, heredas sus dependencias. El capítulo 21 volverá sobre esto, y el 25 explicará qué dice `propext`.

## Ejercicios

Las plantillas están en `codigo/Cap20_Ejercicios.lean`, y las soluciones, en [F-soluciones-20.md](F-soluciones-20.md). Salvo que el enunciado diga otra cosa, usa solo las tácticas de este capítulo y del anterior, y los lemas que aparecen en el texto o que encuentres con el procedimiento de la sección 20.6.

**Ejercicio 20.1 (★).** Sin ejecutarlos, escribe el estado de prueba después de cada táctica de estos dos guiones. Compruébalo después en el Infoview.

```lean
example (a b c : Nat) (h1 : a = b + 1) (h2 : c = a) : c + a = b + 1 + (b + 1) := by
  rw [h2]
  rw [h1]

example (a b c : Nat) (h1 : b = a) (h2 : b + c = 7) : c + a = 7 := by
  rw [h1] at h2
  rw [Nat.add_comm]
  exact h2
```

**Ejercicio 20.2 (★).** Demuestra, reescribiendo con las hipótesis:

```lean
example (a b c : Nat) (h1 : a = b) (h2 : c = b) : a + c = b + b := sorry

example (f : Nat → Nat) (a b : Nat) (h1 : a = b) (h2 : f b = 0) : f a = 0 := sorry

example (a b : Nat) (h : a + 0 = b) : b = a := sorry
```

Para el segundo hay dos soluciones naturales, una que reescribe la meta y otra que reescribe una hipótesis. Encuentra las dos.

**Ejercicio 20.3 (★).** Demuestra con `rw` y los lemas de `Nat` del capítulo. Antes de cada reescritura, decide a qué subexpresión quieres aplicarla y si necesitas dar argumentos.

```lean
example (a b c : Nat) : a * (b + c) = c * a + b * a := sorry

example (a b c : Nat) : a + (b + c) = b + (a + c) := sorry

example (a b : Nat) : (a + b) + (a + b) = 2 * a + 2 * b := sorry
```

**Ejercicio 20.4 (★★).** Estos tres guiones fallan. Para cada uno: predice el error, descomenta el guion en la plantilla y lee el mensaje real, explica la causa y corrígelo cambiando lo menos posible.

```lean
example (a b c : Nat) (h : a + b = c) : c = b + a := by
  rw [h]
```

```lean
example (a b c : Nat) : a + b + c = c + (b + a) := by
  rw [Nat.add_comm, Nat.add_comm]
```

```lean
example (a b c : Nat) (h : a = b) (h2 : b + 1 = c) : a + 1 = c := by
  rw [h] at h2
  exact h2
```

**Ejercicio 20.5 (★★).** Demuestra con `calc`. Para el segundo necesitas un lema que pase de `<` a `≤`: deduce su nombre con las convenciones de la sección 20.6 y confírmalo con `#check`.

```lean
example (a b c d : Nat) (h1 : a ≤ b) (h2 : c ≤ d) : a + c ≤ b + d := sorry

example (a b c : Nat) (h1 : a < b) (h2 : b = c) : a ≤ c + 1 := sorry
```

Después, demuestra el segundo otra vez sin `calc`, con `have` y `rw … at`.

**Ejercicio 20.6 (★★).** Encuentra en el núcleo los lemas necesarios y demuestra:

```lean
example (xs : List Nat) (f g : Nat → Nat) : ((xs.map f).map g).length = xs.length := sorry

example (xs ys zs : List Nat) :
    (xs ++ ys ++ zs).reverse = zs.reverse ++ ys.reverse ++ xs.reverse := sorry
```

Di, para cada lema que uses, cómo llegaste a su nombre.

**Ejercicio 20.7 (★★).** Con estas definiciones:

```lean
def double (n : Nat) : Nat := n + n
def square (n : Nat) : Nat := n * n
```

demuestra:

```lean
example (a b : Nat) (h : b = double a) : b + a = a + a + a := sorry

example (n : Nat) : double (double n) = 4 * n := sorry

example (n : Nat) : square (double n) = 4 * square n := sorry
```

Para el tercero te vendrá bien un lema que intercambia los dos primeros factores de `n * (m * k)`. Se llama `Nat.mul_left_comm`; mira su tipo antes de usarlo. Las metas `2 * (2 * n) = 4 * n` y parecidas se resuelven reasociando: `2 * 2` y `4` son el mismo número, y `rfl` lo ve.

**Ejercicio 20.8 (★★★).** La suma de los `n` primeros números:

```lean
def sumTo : Nat → Nat
  | 0 => 0
  | n + 1 => sumTo n + (n + 1)
```

Demuestra la fórmula de Gauss, $2 \cdot (1 + 2 + \dots + n) = n(n + 1)$, con una prueba recursiva como las de la sección 20.4:

```lean
theorem gauss : ∀ n : Nat, 2 * sumTo n = n * (n + 1) := sorry
```

Haz primero el cálculo en papel para el caso `n + 1`, suponiendo la fórmula para `n`. Después escríbelo dos veces: como cadena de `rw` y como `calc`. Por último, pregunta a Lean de qué axiomas depende tu prueba y explica la respuesta.

## Resumen

- `rw [h]`, con `h : l = r`, cambia en la meta las apariciones de `l` por `r` y después intenta cerrar con `rfl`. `rw [← h]` reescribe de derecha a izquierda; `rw [h] at h'` reescribe en una hipótesis; `rw [h₁, h₂]` encadena.
- Un lema con `∀` es una regla con huecos: `rw` los rellena con la primera expresión que encaja y reescribe todas las apariciones de esa expresión. Para elegir otra, se dan argumentos.
- Por debajo, `rw` calcula el `motive`, obtiene con `congrArg` que la meta vieja es igual a la nueva y las cambia con `Eq.mpr`.
- Los errores de `rw` tienen pocas causas: el sentido de la igualdad, los paréntesis implícitos de `+` y `*`, una instancia distinta de la esperada, y un `rfl` final que no calcula. `motive is not type correct` indica que la reescritura dejaría una expresión mal tipada.
- `calc` escribe las expresiones intermedias y prueba cada paso por separado; localiza los errores y se deja leer. Admite `=`, `≤`, `<` y sus mezclas.
- `have h : P := …` añade un hecho intermedio al contexto. `show P` declara la meta, y puede cambiarla por otra definicionalmente igual.
- `unfold f` despliega una definición; `subst h` elimina una variable que una hipótesis iguala a otra expresión; `congr` reduce una igualdad entre aplicaciones a la igualdad de sus argumentos.
- Una prueba recursiva con tácticas sigue un esquema: calcular un paso (`show`, o `rw [f]`), reescribir con la llamada recursiva, cerrar.
- Los nombres de los lemas del núcleo describen su enunciado: tipo, operaciones del lado izquierdo en orden, y `of` ante las hipótesis. Con eso y `#check` se encuentran casi todos.
- Reescribir con un lema hereda sus axiomas: `square_add` depende de `propext` porque `Nat.add_mul` depende de él.

## Conceptos introducidos

- `rw [h]`, `rw [← h]` (`\l`), `rw [h₁, h₂]`, `rw … at h`, `at h₁ h₂`, `at h ⊢`; el `rfl` final de `rw`; `rewrite`; lemas con `∀` como reglas de reescritura, primer encaje, argumentos explícitos para elegir instancia; `Nat.add_comm`, `Nat.add_assoc`; `add_right_comm`; `Eq.mpr`; término que genera `rw` (sección 20.1)
- Errores de `rw`: `Did not find an occurrence of the pattern`; subexpresiones y asociatividad por la izquierda; instancia no deseada; `rfl` final insuficiente; `motive is not type correct` (sección 20.2)
- `calc` en modo táctica, pasos con `by`; localización de errores; cadenas con `≤`, `<` y `=` mezclados; cadena de relaciones; `Trans` (solo nombrada); `Nat.add_le_add_left`, `Nat.add_le_add_right`; `add_le_add_both` (sección 20.3)
- `have` (táctica), `this`; `show` (táctica) para documentar y para cambiar la meta por otra definicionalmente igual; pruebas recursivas con `show` y `rw`: `my_zero_add`, `my_append_nil` (sección 20.4)
- `unfold`, `unfold … at`; `rw [f]` con el nombre de una función; `subst`; `congr`, `congr 1` (sección 20.5)
- Convenciones de nombres de la biblioteca (`add`, `mul`, `comm`, `assoc`, `of`…); procedimiento para buscar un lema; `Nat.mul_comm`, `Nat.mul_assoc`, `Nat.mul_add`, `Nat.add_mul`, `Nat.add_zero`, `Nat.mul_one`, `Nat.two_mul`, `Nat.le_of_lt`; `List.length_append`, `List.reverse_append`, `List.reverse_reverse`, `List.length_reverse`, `List.append_assoc`; `exact?` (solo en «Para profundizar») (sección 20.6)
- `square_add`: una identidad algebraica con cadena de `rw` y con `calc`; `calc` para la estructura y `rw` para los pasos; los axiomas se heredan de los lemas usados (`propext` vía `Nat.add_mul`) (sección 20.7)
