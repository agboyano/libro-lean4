# Capítulo 4. La correspondencia

## Objetivos de aprendizaje

Al terminar este capítulo sabrás:

- obtener una regla de la deducción natural borrando los términos de una regla de tipado, y enunciar la correspondencia de Curry-Howard como un resultado preciso sobre los sistemas de los capítulos 2 y 3;
- traducir en los dos sentidos entre una derivación, un término y un programa de Python o TypeScript, para todas las conectivas proposicionales;
- explicar por qué eliminar un rodeo de una demostración y ejecutar un paso de un programa son la misma operación;
- definir «lenguaje total» y «consistencia», y escribir «demostraciones» de lo falso que mypy, pyright y tsc aceptan, diciendo qué condición incumple cada una;
- decir qué necesita un lenguaje para que la lectura lógica de sus tipos sea fiable, y leer símbolo a símbolo un primer teorema escrito en Lean.

## Prerrequisitos

Del [capítulo 1](01-tipos-habitados.md): tipo habitado y tipo vacío, `Never` y `never`; las funciones genéricas `swap`, `identity` y `compose`; la proposición de la sección 1.4 (firma habitada, luego tautología); las trampas de la sección 1.5 y el pacto de no hacerlas.

Del [capítulo 2](02-deduccion-natural.md): juicios $\Gamma \vdash A$ y las once reglas (sección 2.5); las derivaciones con nombre de la sección 2.6; la corrección respecto de las tablas de verdad (2.6); rodeo, sustitución, normalización y consistencia, y el ejemplo de `swap` aplicado a las hipótesis $A$ y $B$ (2.7).

Del [capítulo 3](03-calculo-lambda.md): términos, sustitución y reducción (3.2, 3.3); juicios $\Gamma \vdash e : A$ y las once reglas de tipado (3.4, 3.5); `Left`, `Right`, `Either` y `case_of` (3.5); la derivación y la reducción de `swap` (3.5); preservación de tipos, normalización fuerte y formas canónicas (3.6); el tipo recursivo `SelfFn` del ejercicio 3.8.

## Motivación: demasiadas coincidencias

Pon una junto a otra la tabla que cierra la sección 2.5 y la que cierra la sección 3.5. Las dos tienen once reglas. Las dos tienen cinco filas y dos columnas: introducción y eliminación en una, construir y usar en la otra. En las dos hay una fila sin regla a la derecha y otra sin regla a la izquierda. La derivación de `swap` ocupa cinco líneas en 2.6 y cinco en 3.5, con los mismos contextos. Los dos capítulos tienen una proposición llamada «sustitución». Un rodeo es una introducción seguida de su eliminación; un redex, una construcción seguida de su uso. Y el capítulo 3 escribió los tipos con las letras $A$, $B$, $C$, las mismas de las fórmulas.

El capítulo 3 fue dejando estas señales a propósito y pidiendo que las guardaras. Ahora toca responder a lo que plantean:

> ¿Qué es exactamente «lo mismo» en los dos sistemas? ¿Es un parecido, o es algo que se puede enunciar y demostrar? Y si lo es, ¿por qué no basta con Python y TypeScript para demostrar teoremas?

Las respuestas, por adelantado. Los dos sistemas son el mismo sistema escrito con dos notaciones: uno anota lo que el otro calla. Eso es un teorema, corto y de demostración casi mecánica, y lleva los nombres de Haskell Curry y William Howard. Python y TypeScript quedan fuera de él porque sus verificadores aceptan programas que no corresponden a ninguna derivación, y veremos unos cuantos. El capítulo termina con el primer fragmento de Lean del libro, que es donde la correspondencia deja de necesitar pactos.

## 4.1 Las dos columnas, lado a lado

### Borrar los términos

Toma la regla de tipado de la aplicación y, debajo, la eliminación de la implicación:

$$\frac{\Gamma \vdash e_1 : A \to B \qquad \Gamma \vdash e_2 : A}{\Gamma \vdash e_1\ e_2 : B}\ (\text{App})$$

$$\frac{\Gamma \vdash A \to B \qquad \Gamma \vdash A}{\Gamma \vdash B}\ (\to\text{E})$$

Tapa en la primera todo lo que hay entre cada torniquete y los dos puntos que lo siguen, es decir, los términos $e_1$, $e_2$ y $e_1\ e_2$. Lo que queda a la vista es la segunda. No se parece a ella: es ella, con las mismas letras y las premisas en el mismo orden.

Hagámoslo con la regla más complicada de cada sistema:

$$\frac{\Gamma \vdash e : A + B \qquad \Gamma,\ x : A \vdash e_1 : C \qquad \Gamma,\ y : B \vdash e_2 : C}{\Gamma \vdash \mathsf{case}\ e\ \mathsf{of}\ \mathsf{in}_1\, x \Rightarrow e_1;\ \mathsf{in}_2\, y \Rightarrow e_2 : C}\ (\text{Case})$$

$$\frac{\Gamma \vdash A \lor B \qquad \Gamma, A \vdash C \qquad \Gamma, B \vdash C}{\Gamma \vdash C}\ (\lor\text{E})$$

Aquí hay que borrar algo más: los términos, los nombres $x$ e $y$ de las variables que entran en el contexto, y cambiar el símbolo $+$ por $\lor$. Precisemos la operación.

> **Definición (Borrado).** A cada tipo le corresponde una fórmula: se dejan igual las flechas, se lee cada tipo base $p$ como la letra proposicional $p$, y se cambia $\times$ por $\land$, $+$ por $\lor$, $\mathbf{1}$ por $\top$ y $\mathbf{0}$ por $\bot$. El *borrado* de un juicio de tipado $x_1 : A_1, \dots, x_n : A_n \vdash e : A$ es el juicio lógico $A_1, \dots, A_n \vdash A$: se suprimen el término, los nombres de las variables y los dos puntos, y los tipos se leen como fórmulas.

La traducción entre tipos y fórmulas es un simple cambio de símbolos, y funciona igual en sentido contrario. Por eso, en lo que queda de capítulo, escribiremos a veces $A \land B$ donde el capítulo 3 escribía $A \times B$, y hablaremos de «el tipo $A \to \bot$» sin más ceremonia.

Esta tabla aplica el borrado a las diez reglas restantes. La columna de la izquierda está copiada de la sección 3.5; la de la derecha es lo que queda al borrar, y coincide, símbolo por símbolo, con la regla de la sección 2.5 cuyo nombre se indica:

| Regla de tipado | Su borrado |
|---|---|
| $\dfrac{x : A \in \Gamma}{\Gamma \vdash x : A}\ (\text{Var})$ | $\dfrac{A \in \Gamma}{\Gamma \vdash A}\ (\text{Hip})$ |
| $\dfrac{\Gamma,\ x : A \vdash e : B}{\Gamma \vdash \lambda x.\, e : A \to B}\ (\text{Abs})$ | $\dfrac{\Gamma, A \vdash B}{\Gamma \vdash A \to B}\ (\to\text{I})$ |
| $\dfrac{\Gamma \vdash e_1 : A \to B \qquad \Gamma \vdash e_2 : A}{\Gamma \vdash e_1\ e_2 : B}\ (\text{App})$ | $\dfrac{\Gamma \vdash A \to B \qquad \Gamma \vdash A}{\Gamma \vdash B}\ (\to\text{E})$ |
| $\dfrac{\Gamma \vdash e_1 : A \qquad \Gamma \vdash e_2 : B}{\Gamma \vdash \langle e_1, e_2 \rangle : A \times B}\ (\text{Par})$ | $\dfrac{\Gamma \vdash A \qquad \Gamma \vdash B}{\Gamma \vdash A \land B}\ (\land\text{I})$ |
| $\dfrac{\Gamma \vdash e : A \times B}{\Gamma \vdash \pi_1\, e : A}\ (\text{Proy}_1)$ | $\dfrac{\Gamma \vdash A \land B}{\Gamma \vdash A}\ (\land\text{E}_1)$ |
| $\dfrac{\Gamma \vdash e : A \times B}{\Gamma \vdash \pi_2\, e : B}\ (\text{Proy}_2)$ | $\dfrac{\Gamma \vdash A \land B}{\Gamma \vdash B}\ (\land\text{E}_2)$ |
| $\dfrac{\Gamma \vdash e : A}{\Gamma \vdash \mathsf{in}_1\, e : A + B}\ (\text{Iny}_1)$ | $\dfrac{\Gamma \vdash A}{\Gamma \vdash A \lor B}\ (\lor\text{I}_1)$ |
| $\dfrac{\Gamma \vdash e : B}{\Gamma \vdash \mathsf{in}_2\, e : A + B}\ (\text{Iny}_2)$ | $\dfrac{\Gamma \vdash B}{\Gamma \vdash A \lor B}\ (\lor\text{I}_2)$ |
| $\dfrac{}{\Gamma \vdash \langle\rangle : \mathbf{1}}\ (\text{Unit})$ | $\dfrac{}{\Gamma \vdash \top}\ (\top\text{I})$ |
| $\dfrac{\Gamma \vdash e : \mathbf{0}}{\Gamma \vdash \mathsf{absurd}\ e : A}\ (\text{Absurd})$ | $\dfrac{\Gamma \vdash \bot}{\Gamma \vdash A}\ (\bot\text{E})$ |

Con (Case) y ($\lor\text{E}$) son las once. No sobra ninguna regla en ningún lado. Las que el capítulo 3 llamaba «de construir» son las de introducción, y las «de usar», las de eliminación. El producto no tiene más términos de uso que las dos proyecciones porque la conjunción no tiene más eliminaciones que esas dos; el vacío no tiene término de construcción porque lo falso no tiene regla de introducción.

### De una derivación a un término, y vuelta

Si el borrado convierte cada regla en una regla, convierte cada derivación en una derivación. Compruébalo con `swap`. A la izquierda, las cinco líneas de la sección 3.5; a la derecha, las cinco de la sección 2.6:

| N.º | Juicio de tipado (3.5) | Regla | Su borrado (2.6) | Regla |
|---|---|---|---|---|
| 1 | $p : A \times B \vdash p : A \times B$ | Var | $A \land B \vdash A \land B$ | Hip |
| 2 | $p : A \times B \vdash \pi_2\, p : B$ | $\text{Proy}_2$, de 1 | $A \land B \vdash B$ | $\land\text{E}_2$, de 1 |
| 3 | $p : A \times B \vdash \pi_1\, p : A$ | $\text{Proy}_1$, de 1 | $A \land B \vdash A$ | $\land\text{E}_1$, de 1 |
| 4 | $p : A \times B \vdash \langle \pi_2\, p, \pi_1\, p \rangle : B \times A$ | Par, de 2 y 3 | $A \land B \vdash B \land A$ | $\land\text{I}$, de 2 y 3 |
| 5 | $\vdash \lambda p.\, \langle \pi_2\, p, \pi_1\, p \rangle : A \times B \to B \times A$ | Abs, de 4 | $\vdash A \land B \to B \land A$ | $\to\text{I}$, de 4 |

Ahora recorre la tabla de derecha a izquierda. Partiendo de la derivación lógica, se elige un nombre para cada hipótesis ($p$ para $A \land B$) y se escribe, en cada línea, el término que su regla construye a partir de los términos de las líneas que cita. La última línea entrega un término, $\lambda p.\, \langle \pi_2\, p, \pi_1\, p \rangle$, que es la derivación entera escrita en un renglón: leyéndolo de fuera adentro se sabe qué regla se usó en cada paso, porque, como dijo la sección 3.4, el término dicta la derivación.

> **Nuevo concepto (Término de prueba).** Un *término de prueba* (proof term) es el término que resulta de anotar una derivación lógica como acabamos de hacer. Es una manera compacta de escribir la derivación: una variable por cada hipótesis, una $\lambda$ por cada ($\to\text{I}$), una aplicación por cada ($\to\text{E}$), y así con cada regla.

Los nombres `modus_ponens`, `swap`, `compose` y los demás de la sección 2.6 eran nombres de derivaciones. Desde ahora lo son también de sus términos de prueba, que son los que la sección 3.5 y el ejercicio 3.4 fueron escribiendo.

### La misma búsqueda, con huecos

La tabla anterior anota una derivación ya terminada, de las hojas a la raíz. Pero la sección 2.6 dijo que una derivación casi nunca se encuentra así: se parte de lo que se quiere derivar y se aplican las reglas hacia atrás. Esa búsqueda también tiene su lado en la columna de los programas. Consiste en escribir el término de fuera adentro, dejando un *hueco*, $\square$, donde todavía no se sabe qué poner:

| Paso | Regla, hacia atrás | El término, con sus huecos | Lo que queda por derivar |
|---|---|---|---|
| 0 | | $\square$ | $\vdash A \land B \to B \land A$ |
| 1 | $\to\text{I}$ | $\lambda p.\, \square$ | $A \land B \vdash B \land A$ |
| 2 | $\land\text{I}$ | $\lambda p.\, \langle \square, \square \rangle$ | $A \land B \vdash B$ y $A \land B \vdash A$ |
| 3 | $\land\text{E}_2$ e Hip | $\lambda p.\, \langle \pi_2\, p, \square \rangle$ | $A \land B \vdash A$ |
| 4 | $\land\text{E}_1$ e Hip | $\lambda p.\, \langle \pi_2\, p, \pi_1\, p \rangle$ | nada |

> **Nuevo concepto (Hueco).** Un *hueco* (hole) es un lugar del término que aún no se ha escrito, del que se sabe qué tipo debe tener y qué variables hay disponibles en él. Es un juicio de tipado al que le falta el término, $\Gamma \vdash \square : A$, y su borrado es un juicio por derivar, $\Gamma \vdash A$.

Cada paso rellena un hueco con una construcción, que puede traer huecos nuevos. Cuando no queda ninguno, el término está escrito y la derivación, completa. No se ha hecho primero una cosa y después se ha traducido a la otra: ha habido una sola construcción, y cada paso ha valido por dos.

Dos detalles. El contexto es de cada hueco, no del término: los dos huecos del paso 2 disponen de $p$ porque están dentro de $\lambda p$, y el del paso 0 no disponía de nada. Y los pasos 1 y 2 son reversibles, en el sentido de la sección 2.6: el tipo que se pide dicta la construcción, sin nada que elegir. Entre programadores, trabajar así se llama *desarrollo dirigido por tipos* (type-driven development). En Lean será la manera habitual de escribir una demostración, y el capítulo 19 le dará una notación propia.

### El teorema

> **Teorema (Correspondencia de Curry-Howard, para la lógica proposicional intuicionista y el cálculo lambda simplemente tipado).** Con la traducción entre tipos y fórmulas de la definición de borrado:
>
> 1. *De programas a pruebas.* Si $x_1 : A_1, \dots, x_n : A_n \vdash e : A$ es derivable con las reglas de tipado, entonces $A_1, \dots, A_n \vdash A$ es derivable en deducción natural. La derivación lógica es el borrado, barra por barra, de la derivación de tipado.
> 2. *De pruebas a programas.* Si $A_1, \dots, A_n \vdash A$ es derivable en deducción natural, entonces, elegidas variables distintas $x_1, \dots, x_n$, hay un término $e$ tal que $x_1 : A_1, \dots, x_n : A_n \vdash e : A$ es derivable, y el borrado de su derivación de tipado es la derivación de partida.
> 3. *De rodeos a redex.* En esa correspondencia, cada rodeo de la derivación es un redex del término y viceversa, y eliminar el rodeo como indica la sección 2.7 es dar el paso de reducción correspondiente.

*Idea de la demostración.* Las partes 1 y 2 se prueban recorriendo la derivación desde las hojas: cada barra es un uso de una de las once reglas, y la tabla anterior dice en qué regla del otro sistema se convierte. No hay nada más que comprobar, y por eso el trabajo de este capítulo estaba casi hecho al terminar el anterior; el ejercicio 4.9 te pide escribir dos casos. La parte 3 es el contenido de la sección 4.3. ∎

En particular, con el contexto vacío: **una fórmula es demostrable si y solo si, leída como tipo, está habitada**. Este es el enunciado preciso que el capítulo 1 anunció como «el tipo está habitado, el enunciado tiene demostración», y se resume en tres consignas que oirás a menudo: *las proposiciones son tipos*, *las pruebas son programas* y *normalizar una prueba es evaluar un programa*.

Conviene dejar claro el alcance del resultado. Es un teorema sobre dos sistemas formales concretos, el de las once reglas del capítulo 2 y el de las once del capítulo 3. No dice nada de Python ni de TypeScript, que no son ninguno de los dos; no dice nada de la lógica de las tablas de verdad, que tiene una regla más; y no alcanza a enunciados con «para todo» o «existe». De esas tres fronteras se ocupan, por orden, la sección 4.6, el [capítulo 5](05-intuicionista-y-clasica.md) y la sección 4.2.

### Lo que el borrado pierde

El borrado tira información, y hay que saber cuál. En la sección 3.4 vimos dos términos distintos del mismo tipo, $\lambda x.\, \lambda y.\, x$ y $\lambda x.\, \lambda y.\, y$, de tipo $A \to A \to A$. Al borrar sus derivaciones, los contextos $x : A,\ y : A$ se convierten en $A, A$, que para el capítulo 2 es el contexto $A$, y las dos derivaciones se confunden en una: suponer $A$, suponer $A$ otra vez y concluir $A$ «por hipótesis», sin decir cuál de las dos.

La lógica del capítulo 2 no distingue las dos pruebas porque le interesa *si* una fórmula es demostrable. A un programa le importa *cuál* es la demostración: `pick_left` y `pick_right` devuelven cosas distintas. Así que, dicho con toda exactitud, los términos corresponden a las derivaciones en las que cada hipótesis lleva una etiqueta y cada uso de (Hip) dice qué etiqueta usa. Lo mismo vale para la parte 3: el paso de reducción sustituye solo los usos de la hipótesis etiquetada con la variable ligada, no los de otra hipótesis que tenga la misma fórmula. Poner esas etiquetas es justo lo que hace la parte 2 del teorema al «elegir variables distintas». El cálculo lambda es la deducción natural con las hipótesis numeradas.

> **Para profundizar.** Tampoco el término lo guarda todo. En $(\lambda x.\, y)\ (\lambda z.\, z)$, con $y : B$, el argumento puede tener tipo $C \to C$ para cualquier $C$, y el término no dice cuál: varias derivaciones de tipado comparten término. Se evita anotando el tipo del parámetro en cada abstracción, $\lambda x : A.\, e$, como hacen Python, TypeScript y Lean cuando se les pide. La biyección exacta es entre derivaciones lógicas con hipótesis etiquetadas y derivaciones de tipado; para todo lo que sigue basta con el teorema tal como está enunciado.

### Primera consecuencia: la proposición del capítulo 1

La sección 1.4 enunció, pidiéndote que la aceptaras, que una firma habitada «sin trampas» corresponde a una tautología. Ya se puede demostrar, una vez dicho qué es «sin trampas».

> **Corolario.** Si un tipo tiene un habitante en el cálculo lambda simplemente tipado, la fórmula correspondiente es una tautología.

*Demostración.* Un habitante de $A$ es un término cerrado $e$ con $\vdash e : A$ derivable (sección 3.4). Por la parte 1 del teorema, $\vdash A$ es derivable en deducción natural. Por la proposición de corrección de la sección 2.6, $A$ es una tautología. ∎

El recíproco es falso, y por la misma razón que en el capítulo 2: $p \lor \lnot p$ es una tautología que no es demostrable (sección 2.7), luego, por la parte 1 del teorema, el tipo $p + (p \to \mathbf{0})$ no tiene habitantes. La lógica de los programas es la de las once reglas, la intuicionista, y no la de las tablas de verdad.

Fíjate en qué dice el corolario y qué no. Habla de términos del cálculo, no de funciones de Python. Para una función de Python vale en la medida en que sea la transcripción de un término del cálculo, que es lo que el pacto de la sección 1.5 intentaba garantizar. La sección 4.6 vuelve sobre esto.

## 4.2 La tabla de correspondencias

Esta es la tabla que el capítulo 1 dejó a medias, completa. Cada fila tiene un ejemplo; los que llevan nombre están programados en las secciones 4.4 y 4.5.

| N.º | En la lógica | En los programas | Python | TypeScript | Ejemplo |
|---|---|---|---|---|---|
| 1 | implicación $A \to B$; probarla es ($\to\text{I}$) | tipo función; abstracción $\lambda x.\, e$ | `Callable[[A], B]` | `(a: A) => B` | `identity`: $\lambda x.\, x$ prueba $A \to A$ |
| 2 | modus ponens ($\to\text{E}$) | aplicación $e_1\ e_2$ | `f(a)` | `f(a)` | `modus_ponens` |
| 3 | conjunción $A \land B$; eliminarla es proyectar | producto $A \times B$; par y proyecciones | `tuple[A, B]`, `p[0]`, `p[1]` | `[A, B]`, `p[0]`, `p[1]` | `swap` |
| 4 | disyunción $A \lor B$; eliminarla es razonar por casos | suma $A + B$; inyecciones y análisis por casos | `Left[A]`, `Right[B]`, `match` | objetos con campo `tag`, `switch` | `or_swap` |
| 5 | verdadero $\top$ | unit $\mathbf{1}$, con el único valor $\langle\rangle$ | `None` | `null` | `trivial`: $\langle\rangle$ prueba $\top$ |
| 6 | falso $\bot$, sin regla de introducción | vacío $\mathbf{0}$, sin término de construcción | `Never` | `never` | `x: Never = 0` no pasa el verificador (sección 1.2) |
| 7 | ex falso quodlibet ($\bot\text{E}$) | función desde el vacío, $\mathsf{absurd}$ | `absurd` | `absurd` | `absurd`: $\lambda x.\, \mathsf{absurd}\ x$ prueba $\bot \to A$ |
| 8 | negación $\lnot A$ | tipo función $A \to \mathbf{0}$ | `Callable[[A], Never]` | `(a: A) => never` | `contrapositive` |
| 9 | $(A \land B \to C) \leftrightarrow (A \to B \to C)$ | currificación: $A \times B \to C$ y $A \to B \to C$ se convierten uno en otro | `curry`, `uncurry` | `curry`, `uncurry` | `curry`, `uncurry` |
| 10 | transitividad de la implicación | composición de funciones | `compose` | `compose` | `compose` |
| 11 | $\forall x \in D.\ P(x)$ | tipo función dependiente, $\Pi$ | no se puede expresar en general | no se puede expresar en general | informal, más abajo |
| 12 | $\exists x \in D.\ P(x)$ | par dependiente, $\Sigma$ | no se puede expresar en general | no se puede expresar en general | informal, más abajo |

Las filas no son todas de la misma clase, y es mejor decirlo. Las filas 1 a 8 son el teorema de la sección 4.1 leído conectiva por conectiva: la 1, la 3, la 4, la 5 y la 6 dicen qué tipo es cada fórmula; la 2 y la 7 emparejan una regla con una forma de término; la 8 no añade nada, porque $\lnot A$ era ya una abreviatura de $A \to \bot$. Las filas 9 y 10 son consecuencias: dos teoremas de la lógica cuyos términos de prueba resultan ser dos programas conocidos de cualquier programador funcional. En la fila 9 los programas dicen incluso algo más que la lógica: `curry` y `uncurry` no solo existen, sino que deshacen uno lo que hace el otro: `uncurry(curry(f))` se comporta como `f` con cualquier argumento. Las columnas de Python y TypeScript son, en todas las filas, ilustraciones, con las reservas de la sección 4.6.

Las filas 11 y 12 quedan fuera de los dos sistemas de la Parte I y merecen explicación aparte.

### Para todo y existe

La lógica proposicional no puede decir «todo número natural $n$ cumple $n + 0 = n$». Hacen falta los *cuantificadores*: $\forall$, «para todo», y $\exists$, «existe». La interpretación BHK, de la que la sección 2.1 dio las filas proposicionales, tiene además una fila para cada uno:

| Fórmula | Qué cuenta como prueba |
|---|---|
| $\forall x \in D.\ P(x)$ | un método que, para cada elemento $x$ de $D$, entrega una prueba de $P(x)$ |
| $\exists x \in D.\ P(x)$ | un elemento concreto $x$ de $D$, el *testigo*, junto con una prueba de $P(x)$ |

La primera se parece a la fila de la implicación, y la segunda, a la de la conjunción. La diferencia está en la dependencia.

**Para todo.** Una prueba de $\forall n \in \mathbb{N}.\ n + 0 = n$ es una función que recibe un número $n$ y devuelve una prueba de $n + 0 = n$. Si le das el 3, devuelve una prueba de $3 + 0 = 3$; si le das el 5, una de $5 + 0 = 5$. Son pruebas de proposiciones distintas, es decir, valores de tipos distintos: **el tipo del resultado depende del valor del argumento**. Un tipo función con esa propiedad se llama *tipo función dependiente* (dependent function type) y se escribe con la letra griega pi mayúscula, $\Pi$. Cuando el tipo del resultado no depende del argumento, queda una función corriente, $A \to B$: la implicación es el caso particular.

**Existe.** Una prueba de $\exists n \in \mathbb{N}.\ n \cdot n = 49$ es un par: el testigo, 7, y una prueba de $7 \cdot 7 = 49$. La proposición que debe probar la segunda componente menciona la primera: con el testigo 6 haría falta una prueba de $6 \cdot 6 = 49$, que no existe. **El tipo de la segunda componente depende del valor de la primera.** Es un *par dependiente* (dependent pair), y su tipo se escribe con sigma mayúscula, $\Sigma$. Sin dependencia queda el producto $A \times B$: la conjunción es el caso particular.

Por qué no hay ejemplo de código: en Python y en TypeScript el tipo de retorno de una función no puede mencionar el *valor* de su argumento, salvo en casos muy limitados (los tipos literales, que solo alcanzan a valores escritos tal cual en el código), ni el tipo de una componente de una tupla, el valor de otra. No hay forma de escribir la anotación «devuelve una prueba de que *este* `n` cumple `n + 0 == n`», entre otras cosas porque `n + 0 == n` no es un tipo. Un lenguaje en el que los tipos pueden mencionar valores tiene *tipos dependientes* (dependent types). Lean los tiene, y los capítulos 16 y 17 desarrollan estas dos filas con todo detalle.

> **Advertencia (los genéricos no son este «para todo»).** `def swap[A, B]` se lee «para cualesquiera `A` y `B`», y es una cuantificación, pero sobre *tipos*, o sea, sobre proposiciones. Es la que hace que una derivación con letras $A$ y $B$ sea un esquema (sección 2.2). El $\forall$ de la fila 11 cuantifica sobre *valores*: números, listas, programas. Con genéricos se puede enunciar «para toda proposición $A$, $A \to A$»; no se puede enunciar «para todo número $n$, $n + 0 = n$».

## 4.3 Normalización = evaluación

Falta la parte 3 del teorema, la que justifica la tercera consigna. La sección 2.7 simplificó una derivación en tres etapas y prometió que este capítulo retomaría el ejemplo. La sección 3.5 redujo un término en tres pasos. Son el mismo cálculo.

### El ejemplo de 2.7, anotado

El problema era obtener $B \land A$ de las hipótesis $A$ y $B$ usando el resultado general `swap`. Llamemos $x$ e $y$ a las hipótesis y $p$ a la que `swap` introduce, y anotemos la derivación de nueve líneas de la sección 2.7. La columna del juicio es la de entonces; la del término es nueva:

| N.º | Juicio | Justificación | Término |
|---|---|---|---|
| 1 | $A,\ B,\ A \land B \vdash A \land B$ | Hip | $p$ |
| 2 | $A,\ B,\ A \land B \vdash B$ | $\land\text{E}_2$, de 1 | $\pi_2\, p$ |
| 3 | $A,\ B,\ A \land B \vdash A$ | $\land\text{E}_1$, de 1 | $\pi_1\, p$ |
| 4 | $A,\ B,\ A \land B \vdash B \land A$ | $\land\text{I}$, de 2 y 3 | $\langle \pi_2\, p, \pi_1\, p \rangle$ |
| 5 | $A,\ B \vdash A \land B \to B \land A$ | $\to\text{I}$, de 4 | $\lambda p.\, \langle \pi_2\, p, \pi_1\, p \rangle$ |
| 6 | $A,\ B \vdash A$ | Hip | $x$ |
| 7 | $A,\ B \vdash B$ | Hip | $y$ |
| 8 | $A,\ B \vdash A \land B$ | $\land\text{I}$, de 6 y 7 | $\langle x, y \rangle$ |
| 9 | $A,\ B \vdash B \land A$ | $\to\text{E}$, de 5 y 8 | $(\lambda p.\, \langle \pi_2\, p, \pi_1\, p \rangle)\ \langle x, y \rangle$ |

El término de la línea 9 es el punto de partida de la reducción de la sección 3.5: `swap` aplicado al par $\langle x, y \rangle$. El rodeo que la sección 2.7 señaló, «la línea 5 introduce una implicación que la línea 9 elimina de inmediato», es, en el término, una abstracción aplicada a un argumento: un redex de función.

La sección 2.7 lo eliminó así: borrar la hipótesis $A \land B$ y poner, donde se usaba, la derivación de $A \land B$ que se tenía. En el término, poner $\langle x, y \rangle$ donde estaba $p$: la sustitución $\langle \pi_2\, p, \pi_1\, p \rangle[p := \langle x, y \rangle]$. La derivación de seis líneas que resultó entonces, anotada:

| N.º | Juicio | Justificación | Término |
|---|---|---|---|
| 1 | $A,\ B \vdash A$ | Hip | $x$ |
| 2 | $A,\ B \vdash B$ | Hip | $y$ |
| 3 | $A,\ B \vdash A \land B$ | $\land\text{I}$, de 1 y 2 | $\langle x, y \rangle$ |
| 4 | $A,\ B \vdash B$ | $\land\text{E}_2$, de 3 | $\pi_2\, \langle x, y \rangle$ |
| 5 | $A,\ B \vdash A$ | $\land\text{E}_1$, de 3 | $\pi_1\, \langle x, y \rangle$ |
| 6 | $A,\ B \vdash B \land A$ | $\land\text{I}$, de 4 y 5 | $\langle \pi_2\, \langle x, y \rangle, \pi_1\, \langle x, y \rangle \rangle$ |

El término de la línea 6 es el segundo de la cadena de 3.5. «Al quitarlo han aparecido dos nuevos, de conjunción», decía el capítulo 2; «eso crea dos redex de producto que antes no estaban», decía el capítulo 3. Las líneas 4 y 5 son esos dos rodeos y esos dos redex. Al eliminarlos quedó la derivación de tres líneas:

| N.º | Juicio | Justificación | Término |
|---|---|---|---|
| 1 | $A,\ B \vdash B$ | Hip | $y$ |
| 2 | $A,\ B \vdash A$ | Hip | $x$ |
| 3 | $A,\ B \vdash B \land A$ | $\land\text{I}$, de 1 y 2 | $\langle y, x \rangle$ |

Reunido en una línea:

$$(\lambda p.\, \langle \pi_2\, p, \pi_1\, p \rangle)\ \langle x, y \rangle \leadsto \langle \pi_2\, \langle x, y \rangle, \pi_1\, \langle x, y \rangle \rangle \leadsto \langle y, \pi_1\, \langle x, y \rangle \rangle \leadsto \langle y, x \rangle$$

El primer paso es el rodeo de implicación; el segundo y el tercero, los dos de conjunción, que el capítulo 2 quitó a la vez y el capítulo 3, de uno en uno. La derivación sin rodeos es la forma normal. Y si en lugar de variables pones valores, la cadena es lo que hace el intérprete de Python al calcular `swap((1, "uno"))`.

Dos detalles del ejemplo que valen en general:

- La hipótesis $A \land B$ se usaba dos veces (la línea 1 se cita en la 2 y en la 3), y por eso la variable $p$ aparece dos veces en el cuerpo y la sustitución copia el argumento. En la lista de seis líneas no se nota, porque la línea 3 se cita dos veces; en el árbol, y en el término, la derivación de $A \land B$ está escrita dos veces. Por eso simplificar una demostración puede hacerla más larga antes de acortarla.
- Aplicar un resultado general a un caso concreto es llamar a una función. Desplegar ese resultado dentro del caso y simplificar es ejecutar la llamada.

### El diccionario de nociones

La tabla de la sección 4.2 emparejaba conectivas con tipos. Esta empareja los conceptos que los capítulos 2 y 3 definieron por separado:

| Capítulo 2 | Capítulo 3 |
|---|---|
| fórmula | tipo |
| derivación | término bien tipado, con su derivación de tipado |
| hipótesis | variable declarada en el contexto |
| descarga de una hipótesis | ligadura de una variable |
| regla de introducción / de eliminación | término de construcción / de uso |
| debilitamiento | declarar una variable que no se usa |
| proposición de sustitución (2.7) | proposición de sustitución (3.6) |
| rodeo | redex |
| eliminar un rodeo | un paso de reducción |
| derivación sin rodeos | término en forma normal |
| teorema de normalización (2.7) | normalización fuerte (3.6) |
| una derivación sin rodeos de $\vdash A$ termina en una introducción (2.7) | formas canónicas (3.6) |
| consistencia: $\vdash \bot$ no es derivable (2.7) | el tipo $\mathbf{0}$ no tiene habitantes (3.6) |
| propiedad de la disyunción (ejercicio 2.9) | un programa cerrado de tipo suma se reduce a una inyección (3.6) |

La fila de la sustitución y las cuatro últimas emparejan resultados, y eso tiene una consecuencia práctica: no eran diez, sino cinco, vistos desde dos lados (con un matiz en la normalización: el capítulo 3 afirma algo más fuerte, y lo del capítulo 2 se sigue de ello). El teorema de normalización de Prawitz, que el capítulo 2 enunció sin demostrar, se sigue de la normalización fuerte del capítulo 3: se anota la derivación, se reduce el término hasta que no queden redex, cosa que ocurre en un número finito de pasos, y se borra. Y la demostración de formas canónicas que el ejercicio 3.9 te hizo escribir siguiendo «paso a paso» la de la sección 2.7 la seguía paso a paso porque era la misma.

Hay también una fila que explica una decisión del capítulo 3. Un intérprete de Python no reduce nunca dentro del cuerpo de una función que nadie ha llamado. Pero una derivación de $\vdash A \to B$ puede tener rodeos por encima de su última regla, que es un ($\to\text{I}$); en el término, redex dentro de una abstracción. Para dejar una demostración sin rodeos hay que poder reducir ahí. Por eso el cálculo permite reducir cualquier redex, esté donde esté: era, como dijo la sección 3.3, lo flexible que este capítulo necesitaba.

> **Intuición.** Una demostración con rodeos es un programa sin ejecutar: correcto, pero con el trabajo por hacer. Una demostración sin rodeos es un resultado. Por eso de una demostración sin hipótesis de $A \lor B$ se puede *extraer* cuál de las dos se cumple: basta ejecutarla y mirar la etiqueta.

## 4.4 Los ejemplos en Python y TypeScript: implicación y conjunción

Volvemos a los lenguajes del capítulo 1, ahora sabiendo qué buscamos: cada ejemplo con nombre de la sección 2.6 es una derivación, tiene un término de prueba, y ese término se puede transcribir a Python y a TypeScript. Todo el código de esta sección y de la siguiente respeta el pacto de no hacer trampas, y se ha comprobado con las mismas versiones que en el capítulo 1: Python 3.13 (basta la sintaxis de 3.12), mypy 2.3.1 en modo estricto, pyright 1.1.414, y TypeScript 6.0.2 con `--strict` (vale la versión 5). Está en `codigo/cap04.py` y `codigo/cap04.ts`.

Un convenio antes de empezar. En el capítulo 1 leímos los parámetros de una función unidos por «y». Desde la sección 2.6 sabemos que da igual leerlos como hipótesis sucesivas: `def f(x: A, y: B) -> C` se puede leer $A \land B \to C$ o $A \to B \to C$, porque `curry` y `uncurry` pasan de una forma a otra. Usaremos la segunda lectura, que es la de las derivaciones del capítulo 2.

### `modus_ponens`

Enunciado: $(A \to B) \to A \to B$. Término de prueba: $\lambda f.\, \lambda x.\, f\ x$, cuyo árbol de tipado dibujó la sección 3.4.

```python
def modus_ponens[A, B](f: Callable[[A], B], a: A) -> B:
    return f(a)
```

```typescript
function modusPonens<A, B>(f: (a: A) => B, a: A): B {
  return f(a);
}
```

La regla ($\to\text{E}$) es la llamada `f(a)`. Usar una implicación es llamar a una función; es la función `apply` del ejercicio 1.4, con su nombre lógico. En TypeScript los nombres siguen la costumbre del lenguaje y se escriben `modusPonens`, `orSwap`, `excludedMiddle`.

### `swap`

Enunciado: $A \land B \to B \land A$. Término: $\lambda p.\, \langle \pi_2\, p, \pi_1\, p \rangle$.

```python
def swap[A, B](p: tuple[A, B]) -> tuple[B, A]:
    return (p[1], p[0])
```

```typescript
function swap<A, B>(p: [A, B]): [B, A] {
  return [p[1], p[0]];
}
```

Es la función con la que empezó el libro, escrita esta vez con proyecciones para que se lea el término: `p[1]` es $\pi_2\, p$, la regla ($\land\text{E}_2$), y la tupla que se devuelve es ($\land\text{I}$). La versión del capítulo 1, con `a, b = p`, hace las dos proyecciones de una vez.

### `curry` y `uncurry`

Enunciados: $(A \land B \to C) \to (A \to B \to C)$ y su recíproco. Términos, de la sección 3.5: $\lambda f.\, \lambda x.\, \lambda y.\, f\ \langle x, y \rangle$ y $\lambda f.\, \lambda p.\, f\ (\pi_1\, p)\ (\pi_2\, p)$.

```python
def curry[A, B, C](f: Callable[[tuple[A, B]], C]) -> Callable[[A], Callable[[B], C]]:
    return lambda a: lambda b: f((a, b))


def uncurry[A, B, C](f: Callable[[A], Callable[[B], C]]) -> Callable[[tuple[A, B]], C]:
    return lambda p: f(p[0])(p[1])
```

```typescript
function curry<A, B, C>(f: (p: [A, B]) => C): (a: A) => (b: B) => C {
  return (a) => (b) => f([a, b]);
}

function uncurry<A, B, C>(f: (a: A) => (b: B) => C): (p: [A, B]) => C {
  return (p) => f(p[0])(p[1]);
}
```

`Callable[[tuple[A, B]], C]` es el tipo de las funciones con *un* argumento que es un par, $A \times B \to C$; no lo confundas con `Callable[[A, B], C]`, el de las funciones con dos argumentos. Los dobles paréntesis de `f((a, b))` son por eso: se llama a `f` con un solo argumento, la tupla `(a, b)`.

Como programas, convierten una función en otra:

```python
def area(p: tuple[int, int]) -> int:
    return p[0] * p[1]


area_curried = curry(area)
print(area_curried(3)(4))  # 12
print(uncurry(area_curried)((3, 4)))  # 12
```

```typescript
const area = (p: [number, number]): number => p[0] * p[1];

const areaCurried = curry(area);
console.log(areaCurried(3)(4)); // 12
console.log(uncurry(areaCurried)([3, 4])); // 12
```

Como pruebas, dicen que tener una prueba de $C$ a partir de $A \land B$ y tenerla a partir de $A$ y, después, de $B$ es lo mismo. Es la fila 9 de la tabla, y es lo que justifica el convenio de arriba.

### `compose`

Enunciado: $(A \to B) \to (B \to C) \to (A \to C)$. Término: $\lambda f.\, \lambda g.\, \lambda x.\, g\ (f\ x)$, del ejercicio 3.4.

```python
def compose[A, B, C](f: Callable[[A], B], g: Callable[[B], C]) -> Callable[[A], C]:
    return lambda a: g(f(a))
```

```typescript
function compose<A, B, C>(f: (a: A) => B, g: (b: B) => C): (a: A) => C {
  return (a) => g(f(a));
}
```

La transitividad de la implicación es la composición de funciones: encadenar dos razonamientos es conectar la salida de una función con la entrada de otra. En el capítulo 1 lo vimos como un parecido; ahora sabemos que el cuerpo `g(f(a))` son las líneas 2, 3 y 5 de la derivación de la sección 2.6.

### Verdadero

La fórmula $\top$ tiene una prueba que no pide nada, y el tipo $\mathbf{1}$, un único valor:

```python
trivial: None = None
```

```typescript
const trivial: null = null;
```

No se le puede sacar partido, porque $\top$ no tiene eliminación: una función que recibe un `None` no ha recibido ninguna información.

> **Advertencia (`None` no es lo falso).** Es fácil confundir «no devuelve nada útil» con «no devuelve». Una función `-> None` termina y entrega el único valor de su tipo: corresponde a $\top$, la proposición que siempre tiene prueba. Una función `-> Never` no entrega nada porque no hay nada que entregar: corresponde a $\bot$. En TypeScript, la misma diferencia separa `null` (o `void`) de `never`.

## 4.5 Disyunción, falso y negación

### Sumas con etiqueta

La sección 3.5 construyó el tipo suma en los dos lenguajes y dejó para este capítulo la explicación. En TypeScript era una *unión discriminada* (discriminated union): dos formas de objeto que comparten un campo, `tag`, con un valor distinto en cada una. El tipo `"left"` es un tipo con un solo habitante, la cadena `"left"`.

```typescript
type Either<A, B> = { tag: "left"; value: A } | { tag: "right"; value: B };
```

En Python eran dos clases de datos genéricas. Les damos ahora un nombre común con la instrucción `type`, que define un alias:

```python
@dataclass(frozen=True)
class Left[A]:
    value: A


@dataclass(frozen=True)
class Right[B]:
    value: B


type Either[A, B] = Left[A] | Right[B]
```

`Left(e)` es la inyección $\mathsf{in}_1\, e$, la regla ($\lor\text{I}_1$); `Right(e)` es $\mathsf{in}_2\, e$. En TypeScript se escriben `{ tag: "left", value: e }` y `{ tag: "right", value: e }`.

Los dos lenguajes ya tenían un operador de unión de tipos, `A | B`. ¿Por qué no usarlo directamente como disyunción? Porque le falta lo que la tabla BHK exigía: la indicación de qué lado se ha probado. Hay dos maneras de verlo.

La primera: cuando los dos lados coinciden, la unión se funde. `int | int` es el mismo tipo que `int`, y un valor suyo, pongamos `7`, no dice si llegó como prueba del lado izquierdo o del derecho. Con etiquetas, `Left(7)` y `Right(7)` son valores distintos de `Either[int, int]`, y un programa puede preguntar cuál tiene delante (el patrón `Left()`, sin campos, acepta cualquier `Left`):

```python
def side(s: Either[int, int]) -> str:
    match s:
        case Left():
            return "izquierda"
        case Right():
            return "derecha"


print(side(Left(7)))  # izquierda
print(side(Right(7)))  # derecha
```

```typescript
function side(s: Either<number, number>): string {
  switch (s.tag) {
    case "left":
      return "izquierda";
    case "right":
      return "derecha";
  }
}

console.log(side({ tag: "left", value: 7 })); // izquierda
console.log(side({ tag: "right", value: 7 })); // derecha
```

La segunda: con la unión sin etiqueta, la conmutatividad de la disyunción se «demuestra» sin hacer nada.

```python
def or_swap_untagged[A, B](s: A | B) -> B | A:
    return s
```

```typescript
function orSwapUntagged<A, B>(s: A | B): B | A {
  return s;
}
```

Los verificadores lo aceptan porque `A | B` y `B | A` son el mismo tipo. Pero la derivación de `or_swap` en la sección 2.6 tenía siete líneas y un razonamiento por casos; aquí no hay casos. Y no puede haberlos: con `A` y `B` desconocidos, la función no tiene forma de averiguar si `s` es un `A` o un `B`. La unión sin etiqueta dice «es una de las dos cosas», y en eso se parece a la disyunción de las tablas de verdad, que tampoco dice cuál. La suma dice «es esta, y aquí la tienes», que es la de las pruebas.

> **Advertencia (`A | B` no es $A \lor B$).** La unión de tipos de Python y TypeScript es un modelo imperfecto de la disyunción: pierde el lado cuando los dos tipos coinciden o se solapan, y no permite el análisis por casos sobre tipos genéricos. Para leer un tipo como una disyunción hace falta la etiqueta.

> **Para profundizar.** La unión `A | B` y la suma con etiqueta responden a dos maneras de entender qué es un tipo. En los *sistemas de tipos basados en conjuntos* (set-theoretic types), un tipo es un conjunto de valores, y con los tipos se opera como con conjuntos: unión, intersección, complemento. La unión de un conjunto consigo mismo es el mismo conjunto, y por eso `int | int` es `int`. Así se comportan las uniones de Python y de TypeScript, y es el diseño del sistema de tipos que se está incorporando al lenguaje Elixir. En los *tipos algebraicos*, que son los del capítulo 3 y los de Lean, la suma $A + A$ tiene el doble de habitantes que $A$, porque cada uno lleva su etiqueta. Los dos diseños son útiles para programar. Solo el segundo corresponde a la disyunción.

### Falso y `absurd`

El tipo vacío es `Never` en Python y `never` en TypeScript, y su regla, (Absurd), dice que de un valor de tipo vacío se obtiene uno de cualquier tipo. En TypeScript se escribe tal cual:

```typescript
function absurd<A>(x: never): A {
  return x;
}
```

El cuerpo devuelve `x`, y el verificador lo admite como valor de tipo `A`, sea cual sea `A`. La razón es que `never` es *subtipo* de todos los tipos: un valor de tipo `never` sirve allí donde se espere cualquier otra cosa, precisamente porque no hay ninguno. Esa regla de subtipos es ($\bot\text{E}$) incorporada al verificador, y `absurd` se limita a darle nombre. La función no se ejecutará nunca en un programa sin trampas: para llamarla habría que tener un habitante de `never`.

En Python la misma firma no pasa mypy:

```python
def absurd[A](x: Never) -> A:
    return x
```

```text
error: A function returning TypeVar should receive at least one argument containing the same TypeVar  [type-var]
```

Es la regla práctica que la sección 1.4 encontró con `impossible`: mypy desconfía de toda función que promete devolver un `A` sin haber recibido nada que mencione `A`. Aquí la sospecha es injusta, porque `absurd` es la única función con esa forma que es legítima, pero el verificador no hace excepciones. La formulación que sí pasa `mypy --strict` y pyright es esta:

```python
def absurd(x: Never) -> Never:
    assert_never(x)
```

Devuelve `Never` en lugar de un `A` genérico, y sirve para lo mismo: como `Never` es subtipo de todo también en Python, el resultado de `absurd(e)` se puede usar donde se espere un valor de cualquier tipo. En las próximas páginas lo verás devolver un `B`.

> **Advertencia (tres rarezas de `Never` en Python).** Conviene conocerlas antes de los ejercicios.
>
> - Una función declarada `-> Never` no puede contener `return`, ni siquiera `return x` con `x` de tipo `Never`; mypy responde «`Return statement in function which does not return`». Por eso el cuerpo de `absurd` no es `return x`. Dentro de una función así, una llamada a otra función `-> Never` se escribe como instrucción suelta, sin `return` delante.
> - Algo hay que poner en el cuerpo, y lo que hemos puesto es `assert_never`, que se importa de `typing` y tiene exactamente la firma de nuestro `absurd`: la biblioteca estándar ya traía la regla ($\bot\text{E}$) con otro nombre. Si alguien llegara a ejecutarla, lanzaría una excepción. No rompe el pacto, porque esa línea no se puede alcanzar sin haber hecho antes una trampa en otro sitio.
> - Si una llamada devuelve `Never`, los verificadores dan por inalcanzable todo lo que viene después y no lo revisan. A menudo `absurd` es innecesario para que el programa pase; lo escribiremos igualmente, para que el término de prueba se vea entero.

### `or_swap`: análisis por casos exhaustivo

Enunciado: $A \lor B \to B \lor A$. Término, del ejercicio 3.6: $\lambda s.\, \mathsf{case}\ s\ \mathsf{of}\ \mathsf{in}_1\, x \Rightarrow \mathsf{in}_2\, x;\ \mathsf{in}_2\, y \Rightarrow \mathsf{in}_1\, y$.

```python
def or_swap[A, B](s: Either[A, B]) -> Either[B, A]:
    match s:
        case Left(value=a):
            return Right(a)
        case Right(value=b):
            return Left(b)
        case _:
            assert_never(s)
```

```typescript
function orSwap<A, B>(s: Either<A, B>): Either<B, A> {
  switch (s.tag) {
    case "left":
      return { tag: "right", value: s.value };
    case "right":
      return { tag: "left", value: s.value };
    default:
      return absurd(s);
  }
}
```

El `match` y el `switch` son la regla ($\lor\text{E}$): la primera premisa es el valor que se examina; las otras dos, las ramas, cada una con una variable nueva en su contexto (`a` y `b`; en TypeScript, `s.value` con el tipo que le corresponde en cada rama). Dentro de cada rama se elige el lado contrario con una inyección, como en las líneas 3 y 5 de la derivación de la sección 2.6.

Lo nuevo respecto de `case_of` es la última rama. El patrón `_` de Python y la cláusula `default` de TypeScript recogen «cualquier otro caso». Los verificadores van descontando, rama a rama, las formas ya atendidas: después de `Left` y `Right` no queda ninguna, y en la última rama `s` tiene tipo `Never`. Pasárselo a `assert_never` o a `absurd` es decir «este caso no puede darse», con la regla ($\bot\text{E}$), y el verificador lo comprueba. A esa comprobación se la llama *exhaustividad* (exhaustiveness): el análisis cubre todos los casos.

Mira qué ocurre si se olvida uno:

```python
def or_swap_incomplete[A, B](s: Either[A, B]) -> Either[B, A]:
    match s:
        case Left(value=a):
            return Right(a)
        case _:
            assert_never(s)
```

```text
error: Argument 1 to "assert_never" has incompatible type "Right[B]"; expected "Never"  [arg-type]
```

```typescript
function orSwapIncomplete<A, B>(s: Either<A, B>): Either<B, A> {
  switch (s.tag) {
    case "left":
      return { tag: "right", value: s.value };
    default:
      return absurd(s);
  }
}
```

```text
error TS2345: Argument of type '{ tag: "right"; value: B; }' is not assignable to parameter of type 'never'.
```

El mensaje dice qué caso falta: en la última rama, `s` todavía puede ser un `Right`. Un razonamiento por casos que se deja un caso no es una demostración, y un programa que se deja un caso fallará el día que ese caso llegue. La rama final con `assert_never` o `absurd` no es obligatoria en funciones tan pequeñas, porque los verificadores detectan también que falta un `return`, pero deja la exhaustividad a la vista y da el mejor mensaje de error.

### Negación y `contrapositive`

Como $\lnot A$ abrevia $A \to \bot$, el tipo de las pruebas de $\lnot A$ es el de las funciones de `A` en el tipo vacío. Le damos nombre:

```python
type Not[A] = Callable[[A], Never]
```

```typescript
type Not<A> = (a: A) => never;
```

Un habitante de `Not[A]` es una función que, si alguien le entregara un `A`, entregaría un imposible. En un programa sin trampas eso solo puede ocurrir si nadie puede entregarle un `A`: es la explicación BHK de la negación.

La contraposición, $(A \to B) \to (\lnot B \to \lnot A)$, era en la sección 2.6 la derivación de `compose` con $\bot$ en el lugar de $C$. En código, también:

```python
def contrapositive[A, B](f: Callable[[A], B], not_b: Not[B]) -> Not[A]:
    return compose(f, not_b)
```

```typescript
function contrapositive<A, B>(f: (a: A) => B, notB: Not<B>): Not<A> {
  return compose(f, notB);
}
```

El verificador elige el tipo vacío para el parámetro `C` de `compose`, y no hay más que hacer. Desplegando `compose`, el resultado es la función que a cada `a` le asigna `not_b(f(a))`: de un `A` se obtiene un `B` con `f`, y de ese `B`, el imposible.

### Un ejemplo completo: el silogismo disyuntivo

Reunamos todas las piezas en un enunciado que no estaba en la lista: $A \lor B \to \lnot A \to B$. «Si se cumple $A$ o $B$, y no se cumple $A$, se cumple $B$». Es el argumento del detective que descarta sospechosos, y se llama silogismo disyuntivo.

La derivación, escrita ya con sus términos. $\Gamma$ es el contexto $s : A + B,\ n : A \to \mathbf{0}$:

| N.º | Juicio de tipado | Regla | Regla lógica al borrar |
|---|---|---|---|
| 1 | $\Gamma \vdash s : A + B$ | Var | Hip |
| 2 | $\Gamma,\ a : A \vdash n : A \to \mathbf{0}$ | Var | Hip |
| 3 | $\Gamma,\ a : A \vdash a : A$ | Var | Hip |
| 4 | $\Gamma,\ a : A \vdash n\ a : \mathbf{0}$ | App, de 2 y 3 | $\to\text{E}$ |
| 5 | $\Gamma,\ a : A \vdash \mathsf{absurd}\ (n\ a) : B$ | Absurd, de 4 | $\bot\text{E}$ |
| 6 | $\Gamma,\ b : B \vdash b : B$ | Var | Hip |
| 7 | $\Gamma \vdash \mathsf{case}\ s\ \mathsf{of}\ \mathsf{in}_1\, a \Rightarrow \mathsf{absurd}\ (n\ a);\ \mathsf{in}_2\, b \Rightarrow b : B$ | Case, de 1, 5 y 6 | $\lor\text{E}$ |

Dos usos de (Abs), que al borrar son dos ($\to\text{I}$), descargan $n$ y $s$ y completan el término. En el caso izquierdo tenemos un $A$ y una refutación de $A$: la línea 4 obtiene lo falso, y la línea 5 lo convierte en el $B$ que hacía falta. Es el «este caso no puede ocurrir» de la sección 2.5.

```python
def disjunctive_syllogism[A, B](s: Either[A, B], not_a: Not[A]) -> B:
    match s:
        case Left(value=a):
            return absurd(not_a(a))
        case Right(value=b):
            return b
        case _:
            assert_never(s)
```

```typescript
function disjunctiveSyllogism<A, B>(s: Either<A, B>, notA: Not<A>): B {
  switch (s.tag) {
    case "left":
      return absurd(notA(s.value));
    case "right":
      return s.value;
    default:
      return absurd(s);
  }
}
```

Cada línea de la tabla tiene su lugar en el código: la 4 es `not_a(a)`; la 5, `absurd(...)`, que aquí se usa con el tipo `B`; la 6, `return b`; la 7, el `match` entero. Y el `absurd` aparece dos veces en la versión de TypeScript por dos motivos distintos: en la rama `"left"`, porque las hipótesis se contradicen; en `default`, porque no quedan casos.

### El intento fallido: `excluded_middle`

Queda el último nombre de la lista, $A \lor \lnot A$, que según la sección 2.7 no tiene derivación. El teorema de la sección 4.1 dice entonces que su tipo no tiene habitantes en el cálculo. Veamos qué pasa al intentarlo en los lenguajes de verdad. La firma no tiene argumentos: hay que fabricar el resultado de la nada.

Hay dos caminos, uno por cada inyección. Con `Left` habría que entregar un valor de tipo `A`, y no hay ninguno a mano ni forma de fabricarlo. Con `Right` hay que entregar una función de `A` en el tipo vacío, y dentro de ella lo único disponible es su argumento:

```python
def excluded_middle[A]() -> Either[A, Not[A]]:
    def not_a(a: A) -> Never:
        absurd(a)

    return Right(not_a)
```

```text
error: Argument 1 to "absurd" has incompatible type "A"; expected "Never"  [arg-type]
```

```typescript
function excludedMiddle<A>(): Either<A, Not<A>> {
  return { tag: "right", value: (a) => absurd(a) };
}
```

```text
error TS2345: Argument of type 'A' is not assignable to parameter of type 'never'.
```

Para obtener un imposible hay que partir de un imposible, y `a` no lo es: es un valor corriente de un tipo desconocido. Los dos caminos están cerrados, y son exactamente los dos que la sección 2.6 encontró al buscar la derivación hacia atrás. El [capítulo 5](05-intuicionista-y-clasica.md) analiza este fracaso con calma: qué significa, qué se puede demostrar en su lugar y qué habría que añadir al lenguaje para que la función existiera.

Antes hay que atender a una frase sospechosa del párrafo anterior: «los dos caminos están cerrados». En Python y en TypeScript hay más caminos.

## 4.6 Limitaciones

Todo lo que hemos programado en las dos secciones anteriores descansaba en el pacto de la sección 1.5. Esta sección lo rompe a conciencia, para ver qué vale la lectura lógica de un tipo cuando el lenguaje no obliga a cumplirlo. La respuesta corta: nada.

### Totalidad y consistencia

Primero, las dos definiciones que el capítulo 1 dejó pendientes.

> **Definición (Función total, lenguaje total).** Una función es *total* (total) si, para cada argumento de su tipo de entrada, su ejecución termina y entrega un valor de su tipo de salida. Un lenguaje de programación es *total* si todo programa que su verificador de tipos acepta cumple lo mismo: la evaluación de cualquier expresión cerrada de tipo $A$ termina, en un número finito de pasos, en un valor de tipo $A$.

Son tres exigencias en una: que la evaluación *termine*; que termine *en un valor*, y no en un error, una excepción o un caso que nadie previó; y que el valor sea *del tipo anunciado*, lo que excluye cualquier manera de engañar al verificador.

El cálculo lambda simplemente tipado es total, y ya tenemos la demostración: la evaluación termina, por la normalización fuerte; el resultado tiene el mismo tipo, por la preservación; y es un valor, es decir, un término de construcción, por las formas canónicas. No puede acabar en una excepción porque el cálculo no tiene.

> **Definición (Consistencia).** Una lógica es *consistente* (consistent) si $\bot$ no es demostrable en ella. Un sistema de tipos, leído como una lógica, es *consistente* si su tipo vacío no tiene habitantes: ningún programa cerrado que el verificador acepte tiene el tipo vacío.

La sección 2.7 dio la definición para la deducción natural; esta la extiende a cualquier sistema de tipos con un tipo vacío. Donde hay regla ($\bot\text{E}$), ser inconsistente equivale a que *todo* tipo esté habitado, y entonces que un programa tenga un tipo no informa de nada. Es la piedra de toque de la sección 1.5, vista desde el otro lado: con un habitante del tipo vacío y la regla ($\bot\text{E}$) se escribe `impossible`, y con un `impossible` total se obtenía un habitante del tipo vacío (sección 1.4). Que $A \to B$ no tenga habitantes y que el sistema sea consistente son la misma condición.

> **Proposición.** Un lenguaje total cuyo tipo vacío no tiene valores es consistente.

*Demostración.* Si un programa cerrado tuviera el tipo vacío, su evaluación terminaría, por ser el lenguaje total, en un valor del tipo vacío. No hay ninguno. ∎

La totalidad es, pues, lo que convierte «pasa el verificador» en «hay un valor». Releída ahora, la proposición de la sección 1.4 pedía una función que «termina y devuelve un resultado», sin usar ninguna de las vías de escape de la sección 1.5: pedía una función total. Con funciones totales transcritas del cálculo, el corolario de la sección 4.1 la demuestra. Sin totalidad no hay nada que demostrar, como vamos a ver.

### Un catálogo de pruebas de lo falso

Ni Python ni TypeScript son totales. Cada una de las tres exigencias se puede incumplir, y casi siempre de varias maneras. Todo el código que sigue pasa `mypy --strict`, `pyright` y `tsc --strict` sin un solo aviso, y todo él «demuestra» $\bot$: define un habitante del tipo vacío.

```python
def false_by_recursion() -> Never:
    false_by_recursion()


def false_by_exception() -> Never:
    raise RuntimeError("no hay ninguna prueba")


leak: Any = "no soy una prueba"
false_by_any: Never = leak

false_by_cast: Never = cast(Never, "yo tampoco")

false_by_ignore: Never = "ni yo"  # type: ignore[assignment]
```

```typescript
function falseByRecursion(): never {
  return falseByRecursion();
}

function falseByException(): never {
  throw new Error("no hay ninguna prueba");
}

function coerce<A, B>(a: A): B {
  const leak: any = a;
  return leak;
}

const falseByAny: never = coerce<string, never>("no soy una prueba");

const falseByCast: never = "yo tampoco" as never;

const noProofs: never[] = [];
const falseByUndefined: never = noProofs[0];

// @ts-ignore
const falseByIgnore: never = "ni yo";
```

Una por una, con la exigencia que incumple:

| Mecanismo | Python | TypeScript | Qué falla |
|---|---|---|---|
| recursión sin fin | `false_by_recursion` | `falseByRecursion` | la evaluación no termina |
| excepciones | `raise` | `throw` | no termina en un valor |
| tipo comodín | `Any` | `any` | el valor no es del tipo anunciado |
| conversión forzada | `cast` | `as` | el valor no es del tipo anunciado |
| valores nulos | no en modo estricto (ver abajo) | `undefined` al indexar un array | el valor no es del tipo anunciado |
| silenciar al verificador | `# type: ignore` | `// @ts-ignore` | no se comprueba nada |

**Recursión y excepciones** son las trampas de la sección 1.5, aplicadas ahora directamente a $\bot$. Una función sin argumentos de tipo `Never` es una prueba de lo falso, y los dos verificadores la aceptan con tal de que su cuerpo no llegue a devolver nada. La «demostración» que contiene `false_by_recursion` es «lo falso se cumple porque lo falso se cumple».

**`Any` y `any`** son tipos que el verificador considera compatibles con todos los demás, en los dos sentidos: cualquier valor se puede guardar en una variable `Any`, y una variable `Any` se puede usar donde se espere cualquier tipo. Son una puerta entre tipos sin relación alguna. `Any` se importa de `typing`. Los dos lenguajes ponen algún reparo, que no pasa de estorbo: TypeScript no deja asignar un `any` directamente a `never`, y hay que pasar por una función como `coerce`, a la que la llamada `coerce<string, never>(…)` le fija a mano los dos parámetros de tipo; mypy en modo estricto no deja devolver un `Any` desde una función con tipo de retorno declarado (el error se llama `no-any-return`), y hay que pasar por una variable anotada.

**`cast` y `as`** son la conversión forzada de tipo: el programador afirma que un valor tiene cierto tipo y el verificador le cree sin comprobarlo. `cast` se importa de `typing`. En ejecución no hacen nada: `false_by_cast` es la cadena `"yo tampoco"`, con una etiqueta falsa.

**Los valores nulos.** Durante décadas, en muchos lenguajes, un valor nulo fue habitante de todos los tipos. En modo estricto, Python y TypeScript ya no lo permiten: `None`, `null` y `undefined` tienen su propio tipo, que es $\mathbf{1}$ y no $\mathbf{0}$, y `x: Never = None` no pasa (mypy vuelve a aceptarlo si se le da la opción `--no-strict-optional`). Pero en TypeScript queda una rendija muy transitada: leer una posición de un array que no existe devuelve `undefined`, y el verificador da por hecho que ahí hay un elemento. `noProofs` es un array vacío de pruebas de lo falso, cosa perfectamente legítima; `noProofs[0]` es `undefined`, y `tsc` lo acepta como habitante de `never`. En Python el acceso equivalente lanza una excepción, con lo que el agujero es el de la fila anterior.

**`# type: ignore` y `// @ts-ignore`** son comentarios que ordenan al verificador pasar por alto los errores de una línea; en Python se puede indicar entre corchetes qué clase de error se silencia. No requieren más explicación.

Con una prueba de lo falso se demuestra lo que se quiera, por ejemplo la conversa del capítulo 1:

```python
def converse_fake[A, B](f: Callable[[A], B]) -> Callable[[B], A]:
    return absurd(false_by_cast)
```

```typescript
function converseFake<A, B>(f: (a: A) => B): (b: B) => A {
  return absurd(falseByCast);
}
```

La regla ($\bot\text{E}$) se ha usado bien: el fallo está en la premisa. Al ejecutar, cada lenguaje reacciona a su manera. En Python, `converse_fake(len)` se detiene dentro de `absurd`, porque `assert_never` sí mira lo que recibe:

```text
AssertionError: Expected code to be unreachable, but got: 'yo tampoco'
```

En TypeScript no se detiene nadie: `converseFake` devuelve la cadena `"yo tampoco"` etiquetada como función, y el error aparece más tarde y en otro sitio, cuando alguien intenta llamarla (`TypeError: fakeInverse is not a function`, si se guardó en una variable `fakeInverse`). Es el caso peor: un valor con el tipo equivocado que viaja por el programa.

### Sin vías de escape también se puede

Se dirá que basta con prohibir todo lo anterior, y de hecho hay equipos que prohíben `Any`, `cast` y los comentarios de supresión. No basta. El ejercicio 3.8 construyó $\Omega$ con un tipo definido en función de sí mismo (un *tipo recursivo*), y con él se implementa cualquier firma:

```python
type SelfFn[B] = Callable[[SelfFn[B]], B]


def self_apply_rec[B](x: SelfFn[B]) -> B:
    return x(x)


def converse_omega[A, B](f: Callable[[A], B]) -> Callable[[B], A]:
    return self_apply_rec(self_apply_rec)
```

```typescript
type SelfFn<B> = (x: SelfFn<B>) => B;

function selfApplyRec<B>(x: SelfFn<B>): B {
  return x(x);
}

function falseBySelfApplication(): never {
  return selfApplyRec<never>(selfApplyRec);
}
```

No hay `Any`, ni conversiones, ni excepciones, ni comentarios, ni una función que se llame a sí misma por su nombre. Hay un programa que no termina, y eso no se puede prohibir con una lista de palabras vetadas: decidir si un programa cualquiera termina es el problema de la parada, que ningún verificador puede resolver. Un lenguaje que quiera ser total tiene que renunciar a algo más profundo: a aceptar todos los programas que terminan, quedándose con aquellos cuya terminación sabe justificar.

Queda una fuente más de falsedades, la más humilde: los errores del propio verificador. Este intento de `excluded_middle` pasa `mypy --strict` en la versión 2.3.1:

```python
def excluded_middle[A]() -> Either[A, Not[A]]:
    return Right(lambda a: absurd(a))
```

Es el intento fallido de la sección 4.5 con una `lambda` en lugar de una función con nombre. Tiene el mismo error, pasar a `absurd` un `A` que no es `Never`, y pyright lo señala («`Argument of type "A@excluded_middle" cannot be assigned to parameter "x" of type "Never" in function "absurd"`»). mypy, en esta versión, no señala el error cuando la `lambda` se pasa como argumento a un constructor genérico como `Right`, y lo deja pasar. Por eso en este libro usamos dos verificadores, y por eso una «prueba» en Python hay que comprobarla siempre una a una, con las dos herramientas. Un verificador de tipos industrial es un programa grande, hecho para encontrar errores frecuentes con pocas molestias, y no para garantizar que no se le escapa ninguno.

### Lo que los genéricos no alcanzan

La última limitación es de otra naturaleza: no se trata de lo que estos lenguajes dejan demostrar en falso, sino de lo que no dejan ni enunciar. Como vimos en la sección 4.2, sus tipos no pueden mencionar valores. Los genéricos cuantifican sobre tipos, esto es, sobre proposiciones; no hay $\forall$ sobre números ni $\exists$ con testigo. Aunque fueran totales, Python y TypeScript solo podrían enunciar lógica proposicional, y casi nada de lo que uno quiere demostrar de un programa cabe en ella: «esta función ordena cualquier lista» empieza por «para toda lista».

### Balance

¿Qué han demostrado entonces `swap`, `compose` y los demás ejemplos de las secciones 4.4 y 4.5? Sus enunciados son teoremas, pero no porque mypy o tsc los hayan aceptado. Lo son porque cada función es la transcripción de un término del cálculo, cuya derivación de tipado hemos comprobado nosotros, a mano, en los capítulos 2 y 3. El verificador ha ayudado a no cometer errores de transcripción, y poco más.

> **Advertencia (analogía y resultado).** La correspondencia de Curry-Howard de la sección 4.1 es un **teorema** sobre la deducción natural y el cálculo lambda simplemente tipado. Aplicada a Python y a TypeScript es una **analogía**: útil para pensar, fiable solo mientras uno mismo se encargue de no hacer trampas, y limitada a la lógica proposicional. Sus sistemas de tipos, leídos como lógicas, son inconsistentes.

## 4.7 Qué exige Lean, y qué papel tiene en él la correspondencia

Para que «pasa el verificador» signifique «está demostrado» hace falta un lenguaje que cumpla tres condiciones: ser total, tener tipos capaces de enunciar algo más que lógica proposicional, y tener un verificador en el que se pueda confiar. Lean está diseñado en torno a las tres. Esta sección lo describe en prosa; el código llega en la Parte II, y lo que aquí se afirma se irá comprobando capítulo a capítulo.

### Totalidad

Compara el catálogo de la sección 4.6 con lo que hace Lean en cada fila:

- **Terminación.** Lean no acepta una definición recursiva hasta estar convencido de que termina. En el caso más común lo comprueba solo, viendo que cada llamada recursiva recibe un dato más pequeño; en los demás, pide una justificación. Una definición como `false_by_recursion` se rechaza. Es el [capítulo 9](09-recursion-y-totalidad.md).
- **Casos.** Todo análisis por casos debe ser exhaustivo, y lo comprueba el lenguaje, sin necesidad de ramas `assert_never`. Lo veremos en el capítulo 8.
- **Excepciones y nulos.** Una función que puede fallar lo dice en su tipo de retorno, con tipos parecidos a `Either`; no hay un valor nulo que habite todos los tipos (capítulos 10 y 12).
- **Comodines y conversiones.** No existe un tipo `Any`, y convertir un valor de un tipo a otro exige justificar que los dos tipos coinciden.

Lean es además un lenguaje de programación de uso general, y a veces se quiere escribir un programa que no termina, como un servidor. Para casos así tiene vías de escape, pero van marcadas con una palabra clave, y lo que se define con ellas no sirve como demostración. El pacto de caballeros de la Parte I pasa a ser una regla que el lenguaje hace cumplir.

El precio se pagó ya en la sección 3.6: un lenguaje total no puede aceptar todos los programas que terminan. Lean lo reduce mucho con un sistema de tipos más rico y con formas de recursión más generales que las del cálculo simple, pero no lo elimina, y habrá ocasiones en que tengas que explicarle por qué tu función termina.

### `Prop`: los tipos que son proposiciones

En el cálculo del capítulo 3 no hay diferencia entre un tipo «de datos» y un tipo «que es una proposición»: $A \times B$ es las dos cosas. Lean mantiene esa unidad, porque las proposiciones son tipos y las pruebas son términos, pero clasifica los tipos en dos grandes familias. Los que se usan como proposiciones pertenecen a una llamada `Prop`; los tipos de datos, a otra llamada `Type`.

La separación responde a que de unos y otros se esperan cosas distintas:

- De un tipo de datos importa *qué* habitante se tiene: 3 y 5 son valores distintos de un tipo de números. De una proposición solo importa *si* tiene alguno. Lean lleva esto al extremo y trata como iguales dos pruebas cualesquiera de una misma proposición.
- Los programas se compilan y se ejecutan. Las pruebas se comprueban, y después se descartan: no ocupan memoria ni tiempo en el programa compilado.
- Sobre las proposiciones se pueden admitir principios, como el tercero excluido, que no corresponden a ningún programa, sin que por ello los programas dejen de poder ejecutarse. El [capítulo 5](05-intuicionista-y-clasica.md) explica cuáles y por qué.

El capítulo 15 estudia `Prop` y `Type` con detalle. De momento basta con la idea: en Lean, el enunciado de un teorema es un tipo de la familia `Prop`.

### Tipos dependientes

Lean tiene los tipos de las filas 11 y 12 de la tabla. Un tipo puede mencionar valores, así que «$n + 0 = n$» es un tipo, uno para cada $n$, y «para todo $n$» es un tipo función dependiente. Con eso se pueden enunciar las propiedades de los programas de las que se ocupa la segunda mitad del libro.

### El papel de la correspondencia

En la Parte I la correspondencia ha sido un teorema que relaciona dos sistemas definidos por separado. En Lean no hay dos sistemas que relacionar. Hay un solo lenguaje de términos y tipos, y la lógica consiste en usar ese lenguaje:

- **Enunciar es escribir un tipo.** Una proposición es un tipo. No existe un lenguaje aparte para las fórmulas.
- **Demostrar es escribir un término.** Un teorema es una definición cuyo tipo es una proposición y cuyo cuerpo es un término de prueba. Se escribe con las mismas construcciones que un programa: funciones, pares, análisis por casos.
- **Comprobar una demostración es comprobar un tipo.** Lean no tiene un comprobador de demostraciones separado del verificador de tipos. La parte de Lean que da por bueno un teorema es un programa pequeño, el *núcleo* (kernel), que hace una sola cosa: verificar que un término tiene el tipo que se dice. Que sea pequeño es lo que permite fiarse de él, a diferencia de lo que vimos con mypy.
- **Simplificar una demostración es ejecutar.** Lean evalúa términos también mientras comprueba tipos, y eso le permite dar por demostrados ciertos enunciados con solo hacer las cuentas. Lo veremos en el capítulo 18.

Más adelante aprenderás a demostrar con *tácticas*, órdenes que construyen la demostración paso a paso. No cambian nada de lo anterior: una táctica es un programa que fabrica un término de prueba, y el núcleo comprueba ese término como cualquier otro. Debajo de toda demostración de Lean hay siempre un término, y un tipo que es su enunciado.

Por eso este libro ha empezado por aquí. La correspondencia de Curry-Howard no es una curiosidad sobre Lean: es su principio de construcción.

## 4.8 Vista previa: `swap` en Lean

La Parte I no contiene código Lean, con una excepción: este ejemplo, que no necesitas ejecutar todavía (el [capítulo 6](06-instalacion-y-entorno.md) explica cómo instalar Lean y cómo teclear sus símbolos). Está aquí para que veas adónde conducen los cuatro capítulos que llevas leídos.

> **Vista previa (`swap` en Lean).** Este es el teorema `swap`, enunciado y demostrado:
>
> ```lean
> theorem swap (A B : Prop) : A ∧ B → B ∧ A :=
>   fun p => ⟨p.2, p.1⟩
> ```
>
> Símbolo a símbolo:
>
> - `theorem swap` declara un teorema y le da el nombre `swap`.
> - `(A B : Prop)` son sus parámetros: `A` y `B` son proposiciones cualesquiera. Hacen el papel de `[A, B]` en Python y de `<A, B>` en TypeScript. Los dos puntos se leen «es de tipo», como en un juicio de tipado, y `Prop` es la familia de las proposiciones.
> - Los dos puntos siguientes separan el nombre de su tipo, que es el enunciado: `A ∧ B → B ∧ A`, con los símbolos y las convenciones de paréntesis del capítulo 2.
> - `:=` se lee «se define como». Lo que sigue es la demostración.
> - `fun p =>` es $\lambda p.$, una función anónima de parámetro `p`. Corresponde a ($\to\text{I}$): «supongamos una prueba `p` de `A ∧ B`».
> - `p.1` y `p.2` son las proyecciones $\pi_1\, p$ y $\pi_2\, p$: las reglas ($\land\text{E}_1$) y ($\land\text{E}_2$).
> - `⟨ … , … ⟩` forma un par: la regla ($\land\text{I}$).
>
> La segunda línea es, por tanto, el término $\lambda p.\, \langle \pi_2\, p, \pi_1\, p \rangle$ de la sección 3.5, y la primera, el juicio que la sección 2.6 derivó en cinco líneas. Cuando Lean acepta este texto ha comprobado esa derivación. No hay pacto que respetar: si en lugar de la segunda línea escribieras algo que no fuera una demostración, Lean no lo daría por bueno.

Compara con las versiones de la sección 4.4. Lo que en Python era una función entre tuplas con una lectura lógica que debías poner tú, aquí es directamente un teorema: el tipo habla de proposiciones y de $\land$, y el lenguaje garantiza lo que el tipo dice. El mismo término sirve también de programa. Con tipos de datos en lugar de proposiciones y el producto en lugar de la conjunción, es la función que intercambia las componentes de un par, y Lean la ejecuta. Los ocho ejemplos con nombre volverán, uno por uno y con estas dos lecturas, en el [capítulo 14](14-conectivas-en-lean.md).

Antes de dejar la Parte I queda una cuenta pendiente, que el intento fallido de `excluded_middle` ha vuelto a poner sobre la mesa: qué lógica es esta en la que «$A$ o no $A$» no se puede demostrar, y qué relación tiene con la que aprendiste con las tablas de verdad. Es el tema del [capítulo 5](05-intuicionista-y-clasica.md).

## Ejercicios

Las plantillas de los ejercicios de programación están en `codigo/cap04_ejercicios.py` y `codigo/cap04_ejercicios.ts`, con la convención de siempre: los cuerpos por hacer contienen `raise NotImplementedError` o `throw new Error("por hacer")`. Salvo en el ejercicio 4.7, se trata de sustituirlos por implementaciones sin trampas. Las soluciones están en [F-soluciones-04.md](F-soluciones-04.md).

**Ejercicio 4.1 (★).** Borrar y anotar.

1. Escribe el término de prueba de cada una de las dos derivaciones de `modus_ponens` que comenta la sección 2.3: la de cinco líneas, y la que justifica $A \to B \vdash A \to B$ directamente con (Hip).
2. Anota con términos la derivación de $A \lor A \to A$ de la sección 2.4 y la de $\lnot (A \land \lnot A)$ de la sección 2.5. ¿Qué término de prueba tiene cada una?
3. Borra la derivación de tipado de $\lambda f.\, \lambda p.\, f\ (\pi_1\, p)\ (\pi_2\, p)$, que escribiste en el ejercicio 3.4. ¿Qué lista de la sección 2.6 obtienes?

**Ejercicio 4.2 (★).** Implementa en Python y en TypeScript, y escribe el enunciado lógico y el término de prueba de cada una. La primera tiene dos soluciones distintas: da las dos.

```python
def and_to_or[A, B](p: tuple[A, B]) -> Either[A, B]:
    raise NotImplementedError


def non_contradiction[A](p: tuple[A, Not[A]]) -> Never:
    raise NotImplementedError


def double_negation_intro[A](a: A) -> Not[Not[A]]:
    raise NotImplementedError
```

**Ejercicio 4.3 (★★).** Implementa la distributividad de la conjunción sobre la disyunción, $A \land (B \lor C) \to (A \land B) \lor (A \land C)$, que derivaste en el ejercicio 2.8 y escribiste como término en el 3.6. Usa una rama final que compruebe la exhaustividad.

```python
def distribute[A, B, C](p: tuple[A, Either[B, C]]) -> Either[tuple[A, B], tuple[A, C]]:
    raise NotImplementedError
```

**Ejercicio 4.4 (★★).** Una de las leyes de De Morgan, en los dos sentidos: $\lnot (A \lor B) \to \lnot A \land \lnot B$ (ejercicio 2.5) y $\lnot A \land \lnot B \to \lnot (A \lor B)$. Impleméntalas. En Python, define las funciones interiores con `def` y recuerda que una función `-> Never` no lleva `return`.

```python
def de_morgan[A, B](not_or: Not[Either[A, B]]) -> tuple[Not[A], Not[B]]:
    raise NotImplementedError


def de_morgan_converse[A, B](p: tuple[Not[A], Not[B]]) -> Not[Either[A, B]]:
    raise NotImplementedError
```

**Ejercicio 4.5 (★★).** Normalización y evaluación. El ejercicio 2.7 daba dos derivaciones con un rodeo cada una, en el contexto formado por la hipótesis $A \land C$. Llama $z$ a esa hipótesis.

1. Escribe el término de prueba de cada una de las dos derivaciones.
2. Localiza en cada término el redex que corresponde al rodeo y redúcelo.
3. Borra los términos que has obtenido y comprueba que resultan las derivaciones sin rodeos de la solución del ejercicio 2.7.

**Ejercicio 4.6 (★★).** Sobre las etiquetas.

1. Escribe una función `same_side` que reciba dos valores de tipo `Either[A, A]` y diga si vienen del mismo lado.
2. Explica por qué no se puede escribir una función análoga para dos valores de tipo `A | A`.
3. Para tipos concretos y distintos, como `int | str`, Python permite preguntar `isinstance(s, int)`. ¿Por qué eso no convierte la unión sin etiqueta en un buen modelo de la disyunción? Piensa en `int | bool`, sabiendo que en Python `bool` es un subtipo de `int`, y en lo que ocurre dentro de una función genérica.

```python
def same_side[A](s: Either[A, A], t: Either[A, A]) -> bool:
    raise NotImplementedError
```

**Ejercicio 4.7 (★★).** Pruebas falsas. En este ejercicio las trampas están permitidas.

1. Escribe en TypeScript una función `converseUndefined`, con la firma de `converse`, que pase `tsc --strict` sin usar `any`, `as`, `throw`, recursión ni `@ts-ignore`. ¿Qué devuelve en realidad? ¿Qué ocurre si se llama al resultado?
2. Para cada una de estas tres definiciones de la sección 4.6, di cuál de las tres exigencias de la definición de lenguaje total incumple y qué ocurre al ejecutarla o usarla: `false_by_any`, `converse_fake`, `converse_omega`.
3. Un compañero sostiene: «en mi equipo usamos `mypy --strict` y una herramienta que prohíbe `Any`, `cast` y `# type: ignore`; por tanto, en nuestro código, una función que pasa el verificador con la firma de un enunciado lo demuestra». Dale dos contraejemplos que su herramienta no detecta.

**Ejercicio 4.8 (★★★).** La triple negación, $\lnot\lnot\lnot A \to \lnot A$, que derivaste en el ejercicio 2.8.

1. Escribe su término de prueba.
2. Impleméntala en Python y en TypeScript.
3. En el cuerpo aparece, sin nombrarla, una de las funciones del ejercicio 4.2. ¿Cuál? Reescribe la solución de TypeScript usándola junto con `contrapositive`.

```python
def triple_negation[A](nnn_a: Not[Not[Not[A]]]) -> Not[A]:
    raise NotImplementedError
```

**Ejercicio 4.9 (★★★).** Sobre el teorema de la sección 4.1.

1. La parte 1 se demuestra viendo que, si los borrados de las premisas de una regla de tipado son derivables, también lo es el borrado de su conclusión. Escribe ese argumento para (Abs) y para (Case). En (Abs), ¿qué ocurre si el tipo $A$ de la variable nueva ya era el tipo de otra variable de $\Gamma$?
2. Usa el teorema y los resultados del capítulo 2 para demostrar que, si $p$ y $q$ son tipos base distintos, ningún término cerrado tiene tipo $p + (p \to \mathbf{0})$, ni tipo $(p \to q) + (q \to p)$.
3. ¿Contradice el apartado anterior que `mypy --strict` acepte la versión de `excluded_middle` con `lambda` de la sección 4.6? ¿Y que `converse_omega` pase los tres verificadores?

**Ejercicio 4.10 (★★).** Lo que vio Curry. La sección 1.6 contó que Haskell Curry observó en 1934 que los tipos de ciertas funciones elementales coincidían con axiomas de la lógica. Las funciones eran estas dos, que se llaman $\mathsf{K}$ y $\mathsf{S}$:

$$\mathsf{K} = \lambda x.\, \lambda y.\, x \qquad\qquad \mathsf{S} = \lambda f.\, \lambda g.\, \lambda x.\, f\ x\ (g\ x)$$

1. Impleméntalas en Python y en TypeScript.
2. Escribe el tipo de cada una como una fórmula y di con palabras qué afirma.
3. Reduce $\mathsf{S}\ \mathsf{K}\ \mathsf{K}$ hasta su forma normal. ¿Qué función es? ¿Qué fórmula demuestra, y con qué tipos hay que tomar cada $\mathsf{K}$ para que el término esté bien tipado?
4. En el término $\mathsf{S}\ \mathsf{K}\ \mathsf{K}$ no hay variables ni ninguna $\lambda$: solo dos constantes y la aplicación. Si se toman $\mathsf{K}$ y $\mathsf{S}$ como constantes dadas, con los tipos del apartado 2, ¿en qué sistema lógico se convierte ese cálculo al borrar los términos? ¿Cuántas reglas tiene?

```python
def k_combinator[A, B](a: A) -> Callable[[B], A]:
    raise NotImplementedError


def s_combinator[A, B, C](
    f: Callable[[A], Callable[[B], C]],
) -> Callable[[Callable[[A], B]], Callable[[A], C]]:
    raise NotImplementedError
```

```typescript
function kCombinator<A, B>(a: A): (b: B) => A {
  throw new Error("por hacer");
}

function sCombinator<A, B, C>(
  f: (a: A) => (b: B) => C,
): (g: (a: A) => B) => (a: A) => C {
  throw new Error("por hacer");
}
```

## Resumen

- Al borrar los términos y los nombres de variables de las once reglas de tipado del capítulo 3 se obtienen, letra por letra, las once reglas de la deducción natural del capítulo 2, con $\times$, $+$, $\mathbf{1}$ y $\mathbf{0}$ leídos como $\land$, $\lor$, $\top$ y $\bot$.
- La correspondencia de Curry-Howard es un teorema sobre esos dos sistemas: una fórmula es demostrable si y solo si, como tipo, está habitada; cada derivación se escribe como un término de prueba, y cada rodeo es un redex. Las proposiciones son tipos, las pruebas son programas, normalizar es evaluar.
- El término guarda más que la derivación lógica: distingue qué hipótesis se usa. Los términos corresponden a derivaciones con las hipótesis etiquetadas.
- La tabla tiene doce filas. Diez pertenecen a la lógica proposicional y tienen programa en Python y TypeScript: función, aplicación, par, suma, `None`, `Never`, `absurd`, función al vacío, `curry` y `uncurry`, `compose`. Las dos últimas, $\forall$ y $\exists$, corresponden a funciones y pares dependientes, que esos lenguajes no pueden expresar.
- La disyunción necesita etiqueta: `Left`/`Right` o una unión discriminada. La unión `A | B` pierde el lado. El análisis por casos debe ser exhaustivo, y una rama final con `assert_never` o `absurd` lo hace comprobable.
- La eliminación de rodeos de la sección 2.7 y la reducción de `swap` de la sección 3.5 son el mismo cálculo. Los teoremas de los capítulos 2 y 3 (normalización, formas canónicas, consistencia) son los mismos vistos desde dos lados.
- Un lenguaje es total si todo programa aceptado termina en un valor de su tipo. Un sistema de tipos es consistente si su tipo vacío no tiene habitantes. La totalidad garantiza la consistencia.
- Python y TypeScript no son totales: recursión sin fin, excepciones, `Any`/`any`, `cast`/`as`, `undefined`, comentarios de supresión, tipos recursivos e incluso errores del verificador permiten habitar el tipo vacío. Aplicada a ellos, la correspondencia es una analogía.
- Lean exige totalidad, tiene tipos dependientes y un núcleo pequeño que comprueba términos. En él, enunciar es escribir un tipo de la familia `Prop` y demostrar es escribir un término: la correspondencia es el diseño del lenguaje.

## Conceptos introducidos

- Borrado de un juicio y de una derivación de tipado; traducción entre tipos y fórmulas (sección 4.1)
- Término de prueba (proof term) (sección 4.1)
- Hueco (hole); construir un término desde el objetivo, hueco a hueco; desarrollo dirigido por tipos (sección 4.1)
- Correspondencia de Curry-Howard, como teorema sobre la lógica proposicional intuicionista y el cálculo lambda simplemente tipado; «proposiciones como tipos», «pruebas como programas» (sección 4.1)
- Derivaciones con hipótesis etiquetadas; lo que el borrado pierde (sección 4.1)
- Demostración de la proposición de la sección 1.4: tipo habitado en el cálculo, luego tautología (sección 4.1)
- Tabla de correspondencias de doce filas (sección 4.2)
- Cuantificadores $\forall$ y $\exists$; testigo; lectura BHK; tipo función dependiente ($\Pi$), par dependiente ($\Sigma$) y tipos dependientes, solo como idea (sección 4.2)
- Normalización = evaluación: rodeo ↔ redex, derivación sin rodeos ↔ forma normal; diccionario de nociones entre los capítulos 2 y 3 (sección 4.3)
- `modus_ponens`, `swap`, `curry`, `uncurry`, `compose`, `trivial` en Python y TypeScript (sección 4.4)
- Unión discriminada; alias `Either` en Python; por qué `A | B` no modela la disyunción (sección 4.5)
- `absurd` en Python y TypeScript; `assert_never`; `never`/`Never` como subtipo de todos los tipos (sección 4.5)
- Exhaustividad del análisis por casos; rama final `case _` / `default` (sección 4.5)
- `Not`; `or_swap`, `contrapositive`, `disjunctive_syllogism`; el intento fallido `excluded_middle` (sección 4.5)
- Función total; lenguaje total (sección 4.6)
- Consistencia de un sistema de tipos; un lenguaje total es consistente (sección 4.6)
- Pruebas de lo falso: recursión, excepciones, `Any`/`any`, `cast`/`as`, `undefined`, `# type: ignore`/`@ts-ignore`, tipos recursivos, errores del verificador (sección 4.6)
- Lo que exige Lean: totalidad, tipos dependientes, verificador fiable; `Prop` y `Type` como familias de tipos, en versión mínima; núcleo (kernel) y táctica, solo nombrados (sección 4.7)
- Primer fragmento de Lean: `theorem`, `(A B : Prop)`, `:=`, `fun p =>`, `⟨ , ⟩`, `p.1`, `p.2`, leídos una vez sin explicarlos a fondo (sección 4.8)
