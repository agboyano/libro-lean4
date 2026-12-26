# Capítulo 2. Lógica proposicional como reglas: deducción natural

## Objetivos de aprendizaje

Al terminar este capítulo sabrás:

- explicar, para cada conectiva ($\land$, $\lor$, $\to$, $\top$, $\bot$, $\lnot$), qué cuenta como prueba de una fórmula que la tiene como conectiva principal;
- leer una regla de inferencia y un juicio $\Gamma \vdash A$, y distinguir los tres niveles que intervienen: la flecha $\to$, el símbolo $\vdash$ y la barra de la regla;
- enunciar las reglas de introducción y de eliminación de cada conectiva y comprobar, paso a paso, si una derivación es correcta;
- construir derivaciones de enunciados sencillos, en forma de árbol y en forma de lista numerada, entre ellas las de los ejemplos que recorren el libro;
- reconocer un rodeo en una derivación y eliminarlo, y dar la idea de por qué $A \lor \lnot A$ no tiene derivación.

## Prerrequisitos

Del [capítulo 1](01-tipos-habitados.md):

- la lectura de una firma genérica como enunciado y de su implementación como evidencia (sección 1.3), que por ahora es una analogía;
- el diccionario provisional: par ↔ conjunción, función ↔ implicación (sección 1.3);
- qué es una tautología, y la falacia de la conversa, $(A \to B) \to (B \to A)$ (secciones 1.3 y 1.4);
- los nombres `swap` y `compose`, que aquí reaparecen como enunciados.

Del prefacio: las tablas de verdad y las conectivas «y» ($\land$), «o» ($\lor$), «implica» ($\to$) y «no» ($\lnot$).

Este capítulo no contiene código. Todo se hace con lápiz y papel.

## Motivación: qué se comprueba cuando se comprueba una demostración

El capítulo 1 terminó con una deuda: hablamos de «demostraciones» sin haber dicho qué son. La única herramienta precisa que teníamos era la tabla de verdad, y ya vimos que no sirve para lo que queremos.

Compara las dos justificaciones que conoces de la transitividad de la implicación, $(A \to B) \land (B \to C) \to (A \to C)$. La primera es una tabla de ocho filas, todas con resultado «verdadero». La segunda es un argumento de tres frases:

> Supongamos $A$. Como $A$ implica $B$, tenemos $B$. Como $B$ implica $C$, tenemos $C$.

La tabla tiene tres inconvenientes. Dice *que* el enunciado es verdadero, pero no *por qué*. Crece de forma exponencial: con diez proposiciones tendría 1024 filas, mientras que un argumento como el de arriba crece con la longitud del razonamiento. Y, sobre todo, no llega más allá de la lógica proposicional: para un enunciado como «todo número natural $n$ cumple $n + 0 = n$» harían falta infinitas filas. Las matemáticas, y los programas que queremos verificar con Lean, hablan casi siempre de infinitas cosas a la vez.

El argumento de tres frases no tiene ninguno de esos inconvenientes, pero tiene otro: está escrito en español. ¿Qué significa exactamente «supongamos»? ¿Cuándo es legítimo decir «tenemos $B$»? Si dos personas discrepan sobre si un argumento es válido, ¿cómo se decide quién tiene razón?

Como programador, ya conoces una situación parecida. Para saber si un programa está bien tipado no hace falta discutir: se pasa el verificador de tipos, que aplica mecánicamente un conjunto fijo de reglas. La pregunta de este capítulo es si puede hacerse lo mismo con las demostraciones:

> ¿Existe un conjunto pequeño y fijo de reglas tal que una demostración sea, sencillamente, algo construido con esas reglas, de modo que comprobarla sea un trabajo mecánico?

La respuesta es que sí. El sistema que vamos a ver se llama deducción natural, lo formuló Gerhard Gentzen en los años treinta y tiene once reglas. «Natural» porque Gentzen quería que sus reglas reprodujeran la manera en que se razona de verdad en matemáticas: con suposiciones provisionales, casos y pasos encadenados, como en el argumento de arriba.

## 2.1 De las tablas de verdad a las pruebas

Una tabla de verdad responde a la pregunta «¿cuándo es verdadera esta fórmula?». Para llegar a las reglas conviene cambiar de pregunta:

> ¿Qué tendría que enseñarme alguien para convencerme de esta fórmula?

Es la pregunta que se hicieron Brouwer, Heyting y Kolmogórov, y la respuesta que dieron, conectiva por conectiva, es la *interpretación BHK* que el capítulo 1 solo nombró. Llamaremos *prueba* a aquello que convence. De momento la palabra es informal; la sección 2.2 la hará precisa.

| Fórmula | Qué cuenta como prueba |
|---|---|
| $A \land B$ | una prueba de $A$ junto con una prueba de $B$ |
| $A \lor B$ | una prueba de $A$ o una prueba de $B$, junto con la indicación de cuál de las dos es |
| $A \to B$ | un método que transforma cualquier prueba de $A$ en una prueba de $B$ |
| $\top$ (verdadero) | una prueba trivial, siempre disponible |
| $\bot$ (falso) | nada: no hay ninguna prueba de $\bot$ |
| $\lnot A$ | un método que transforma cualquier prueba de $A$ en una prueba de $\bot$ |

Los símbolos $\top$ y $\bot$ son dos fórmulas fijas: $\top$ se lee «verdadero» y es la proposición que se cumple siempre; $\bot$ se lee «falso» o «absurdo» y es la que no se cumple nunca.

Vale la pena detenerse en tres filas.

**La disyunción.** En una tabla de verdad, $A \lor B$ es verdadera cuando lo es alguna de las dos, y da igual cuál. Aquí no da igual: quien afirma $A \lor B$ debe decir cuál de las dos prueba y entregar la prueba. Decir «una de las dos se cumple, pero no sé cuál» no cuenta. Esta exigencia, que parece un detalle, es la que separará al final del capítulo esta lógica de la de las tablas de verdad.

**La implicación.** Una prueba de $A \to B$ no afirma nada sobre si $A$ se cumple. Es una herramienta que espera: el día que alguien traiga una prueba de $A$, la convertirá en una prueba de $B$. En el capítulo 1 leímos así la función `f` de `compose`: «algo que convierte cualquier justificación de $A$ en una justificación de $B$».

**La negación.** No hay nada que sea directamente «una prueba de que $A$ no se cumple». Lo que hay es un método que, si alguien trajera una prueba de $A$, produciría una prueba de $\bot$. Como de $\bot$ no hay pruebas, la existencia de ese método garantiza que nadie traerá nunca una prueba de $A$. Por eso la sección 2.5 no dará reglas propias a la negación: $\lnot A$ será una manera abreviada de escribir $A \to \bot$.

> **Intuición.** La tabla BHK explica el *significado* de las conectivas por lo que hay que aportar para afirmarlas, igual que un contrato explica lo que cada parte debe entregar. No es una definición matemática: palabras como «método» o «transforma» están sin precisar. Las reglas de las secciones siguientes son la versión precisa, y te ayudará comprobar, en cada una, que dice lo mismo que su fila de esta tabla. La palabra «método» encontrará su definición exacta en el capítulo 3.

Las filas de $\land$ y $\to$ coinciden con las dos filas del diccionario provisional del capítulo 1 (par y función). No es casualidad, pero para poder afirmarlo necesitamos antes las definiciones.

Fíjate además en el vocabulario de la tabla: «junto con», «la indicación de cuál», «un método que transforma». Son maneras de construir datos y programas a partir de otros más pequeños. Esa es la aplicación de esta lógica, y la razón de que ocupe un capítulo en un libro de programación: sus demostraciones son objetos que se componen y, como veremos, se ejecutan.

## 2.2 Reglas de inferencia, juicios y contextos

### Fórmulas

Primero, el lenguaje del que vamos a hablar.

> **Definición (Fórmula).** Las *fórmulas* de la lógica proposicional se construyen así:
>
> - las *letras proposicionales* $p$, $q$, $r$… son fórmulas; representan enunciados cuyo interior no analizamos;
> - $\top$ y $\bot$ son fórmulas;
> - si $A$ y $B$ son fórmulas, también lo son $A \land B$, $A \lor B$ y $A \to B$.

Usaremos las mayúsculas $A$, $B$, $C$ para referirnos a fórmulas *cualesquiera*, no necesariamente letras. Cuando escribamos una regla o una derivación con $A$ y $B$, valdrá para todas las fórmulas que se pongan en su lugar; es un *esquema*. La situación se parece a la de una función genérica del capítulo 1, que vale para cualquier elección de sus parámetros de tipo.

Para ahorrar paréntesis seguimos las convenciones habituales. La negación (que no figura en la definición porque, como se anunció en 2.1, $\lnot A$ será una abreviatura; sección 2.5) liga más fuerte que todo lo demás; $\land$ y $\lor$ ligan más fuerte que $\to$; y la flecha asocia a la derecha. Así,

$$A \land B \to B \land A \quad\text{significa}\quad (A \land B) \to (B \land A),$$

$$A \to B \to C \quad\text{significa}\quad A \to (B \to C).$$

Cuando se mezclen $\land$ y $\lor$ pondremos siempre los paréntesis.

La *conectiva principal* de una fórmula es la última que se aplica al construirla: la de $A \land B \to B \land A$ es la flecha. En una implicación $A \to B$, $A$ es el *antecedente* y $B$ el *consecuente*.

### Cómo se lee una regla de inferencia

Una *regla de inferencia* (inference rule) dice: «si ya has establecido estas cosas, puedes establecer esta otra». Se escribe como una fracción:

$$\frac{\text{premisa}_1 \qquad \text{premisa}_2 \qquad \cdots \qquad \text{premisa}_n}{\text{conclusión}}\ (\text{nombre})$$

Encima de la barra van las *premisas* (premises), separadas por espacios; debajo, la *conclusión* (conclusion); a la derecha, entre paréntesis, el nombre de la regla. Se lee de arriba abajo: «de las premisas se obtiene la conclusión». La barra no es una división ni una conectiva: es la palabra «luego».

Un ejemplo que no tiene nada que ver con la lógica, solo para fijar la notación. Estas dos reglas definen qué números naturales son pares:

$$\frac{}{0 \text{ es par}}\ (\text{Cero}) \qquad\qquad \frac{n \text{ es par}}{n + 2 \text{ es par}}\ (\text{Más dos})$$

La primera regla no tiene premisas: su conclusión puede afirmarse sin más. La segunda tiene una, y en ella $n$ representa un número cualquiera: es un esquema, y al usarla hay que sustituir $n$ por un número concreto. Para justificar que 4 es par se encadenan las reglas, poniendo la conclusión de una como premisa de la siguiente:

$$\dfrac{\dfrac{\dfrac{}{0 \text{ es par}}\ (\text{Cero})}{2 \text{ es par}}\ (\text{Más dos})}{4 \text{ es par}}\ (\text{Más dos})$$

Esta figura es una *derivación*: empieza arriba con reglas sin premisas, cada barra es un uso correcto de una regla, y lo último que aparece abajo es lo que se quería justificar. No hay derivación de «3 es par», y no porque nadie lo prohíba, sino porque ninguna combinación de las dos reglas termina ahí.

Este es el cambio de punto de vista del capítulo. No vamos a definir cuándo una fórmula es *verdadera*. Vamos a dar unas reglas y a llamar *demostrable* a lo que se puede obtener con ellas.

### Juicios: fórmulas con sus hipótesis

¿Sobre qué hablan las reglas de la lógica? Lo primero que se le ocurre a uno es que hablen de fórmulas: «de $A$ y de $B$ se obtiene $A \land B$». Pero el argumento de la motivación empezaba con «supongamos $A$», y lo que se afirma después depende de esa suposición. Al razonar no se afirman fórmulas sueltas, sino fórmulas *bajo ciertas hipótesis*. Eso es lo que las reglas deben manejar.

> **Definición (Contexto, juicio).** Un *contexto* (context) es una colección finita de fórmulas, llamadas *hipótesis* (hypotheses). Se escribe como una lista separada por comas y se representa con la letra griega $\Gamma$ (gamma). Un *juicio* (judgment) es una expresión de la forma
>
> $$\Gamma \vdash A$$
>
> que se lee «de las hipótesis $\Gamma$ se deriva $A$» o «bajo las hipótesis $\Gamma$, $A$».

El símbolo $\vdash$ se llama torniquete (turnstile). Algunos ejemplos de juicios:

- $A \land B \vdash A$: «suponiendo $A \land B$, se deriva $A$»;
- $A \to B,\ A \vdash B$: «suponiendo $A \to B$ y suponiendo $A$, se deriva $B$»;
- $\vdash A \to A$: el contexto está vacío; «sin suponer nada, se deriva $A \to A$».

Tres convenios sobre los contextos. En un contexto no importan ni el orden ni las repeticiones: $A, B$ y $B, A, A$ son el mismo. La notación $\Gamma, A$ designa el contexto $\Gamma$ con la hipótesis $A$ añadida. Y $A \in \Gamma$ significa que $A$ es una de las hipótesis de $\Gamma$.

Un juicio es una afirmación, y puede ser disparatada: $A \vdash B$ es un juicio perfectamente escrito. Lo que nos interesa es qué juicios se pueden *derivar* con las reglas.

> **Definición (Deducción natural, derivación, juicio derivable).** La *deducción natural* (natural deduction) es el sistema formado por las once reglas de este capítulo, cuyas premisas y conclusiones son juicios. Una *derivación* (derivation) de un juicio es una figura como la de «4 es par»: un árbol con ese juicio abajo del todo, en el que cada barra es un uso correcto de una de las reglas y todas las ramas terminan por arriba en reglas sin premisas. Un juicio es *derivable* si tiene una derivación. Una fórmula $A$ es *demostrable* si lo es el juicio $\vdash A$, sin hipótesis.

Con esto queda saldada la deuda del capítulo 1. **Una demostración de $A$ es una derivación de $\vdash A$**: un objeto finito, hecho de piezas de once tipos, que cualquiera puede revisar barra por barra sin necesidad de entender de qué trata.

### La primera regla: usar una hipótesis

La regla más sencilla dice que, si algo está entre las hipótesis, se puede afirmar:

$$\frac{A \in \Gamma}{\Gamma \vdash A}\ (\text{Hip})$$

Lo que aparece sobre la barra no es un juicio que haya que derivar, sino una condición que se comprueba mirando: que $A$ figura en el contexto. Por eso, al usar esta regla en una derivación, dejaremos vacío el hueco de las premisas. Son usos correctos de (Hip) los juicios $A \vdash A$ y $A \to B,\ A \vdash A \to B$. No lo es $A \land B \vdash A$: la fórmula $A$ no es una hipótesis de ese contexto, aunque «esté dentro» de una. Ese juicio es derivable, pero necesitará una regla más.

> **Advertencia (tres símbolos que se parecen a «si… entonces»).** En un juicio como $A \to B,\ A \vdash B$ y en las reglas que lo manejan conviven tres cosas que en español se dirían igual. Confundirlas es el error más frecuente al empezar.
>
> - La flecha $\to$ es una conectiva. Vive *dentro* de las fórmulas: $A \to B$ es una fórmula, igual que $A \land B$.
> - El torniquete $\vdash$ separa las hipótesis de lo que se deriva de ellas. $A \vdash B$ no es una fórmula, es un juicio, y no tiene sentido anidarlo ni escribir $(A \vdash B) \land C$.
> - La barra de una regla relaciona juicios: «si estos juicios son derivables, este otro también».
>
> Las reglas de la implicación, en la sección siguiente, dicen exactamente cómo se pasa de un nivel a otro.

## 2.3 La implicación

Cada conectiva tendrá reglas de dos clases.

> **Definición (Reglas de introducción y de eliminación).** Una *regla de introducción* (introduction rule) de una conectiva tiene esa conectiva en su conclusión: dice cómo se *prueba* una fórmula de esa forma. Una *regla de eliminación* (elimination rule) la tiene en una premisa: dice cómo se *usa* una fórmula de esa forma una vez probada.

En los nombres de las reglas, I abrevia introducción y E, eliminación.

### Introducción: suponer el antecedente

¿Cómo se prueba $A \to B$? Todo el mundo lo hace igual: «supongamos $A$», se razona hasta llegar a $B$, y se concluye «luego $A$ implica $B$». La regla lo dice con juicios:

$$\frac{\Gamma, A \vdash B}{\Gamma \vdash A \to B}\ (\to\text{I})$$

La premisa: con las hipótesis de $\Gamma$ más la hipótesis adicional $A$, se deriva $B$. La conclusión: con las hipótesis de $\Gamma$ solas, se deriva $A \to B$.

Fíjate en lo que le ocurre a $A$. Encima de la barra es una hipótesis, a la izquierda del torniquete. Debajo ha desaparecido del contexto y ha pasado a ser el antecedente de la fórmula. La suposición era provisional y la regla la cancela: la conclusión ya no depende de ella.

> **Nuevo concepto (Descarga de hipótesis).** Al aplicar ($\to\text{I}$), la hipótesis $A$ se *descarga* (is discharged): deja de estar pendiente. Lo que se debía («esto vale *si* suponemos $A$») queda incorporado al propio enunciado («$A \to B$»). Una demostración completa es una derivación en la que todas las hipótesis han sido descargadas, es decir, una derivación de un juicio con el contexto vacío.

La regla coincide con la fila de la tabla BHK: una derivación de $\Gamma, A \vdash B$ es el «método» que espera una prueba de $A$ para dar una de $B$.

Con (Hip) y ($\to\text{I}$) ya podemos derivar la primera fórmula, $A \to A$:

$$\dfrac{\dfrac{}{A \vdash A}\ (\text{Hip})}{\vdash A \to A}\ (\to\text{I})$$

De arriba abajo: suponiendo $A$ se tiene $A$, por ser hipótesis; luego, sin suponer nada, $A \to A$. Al usar ($\to\text{I}$) aquí, el contexto $\Gamma$ de la regla es el contexto vacío.

### Eliminación: modus ponens

¿Cómo se usa $A \to B$ una vez probada? Aportando una prueba de $A$ y recogiendo una de $B$:

$$\frac{\Gamma \vdash A \to B \qquad \Gamma \vdash A}{\Gamma \vdash B}\ (\to\text{E})$$

Esta regla tiene nombre desde la Edad Media: *modus ponens*. Es el paso «como $A$ implica $B$, y tenemos $A$, tenemos $B$» del argumento de la motivación, y es la regla que el ejercicio 1.4 te pedía reconocer. Las dos premisas y la conclusión comparten el mismo contexto $\Gamma$: todo ocurre bajo las mismas hipótesis.

> **Ejemplo (`modus_ponens`).** Derivemos $(A \to B) \to A \to B$, que por la convención de los paréntesis es $(A \to B) \to (A \to B)$. Para que el árbol quepa en la página abreviamos el contexto: $\Gamma$ será $A \to B,\ A$.
>
> $$\dfrac{\dfrac{\dfrac{\dfrac{}{\Gamma \vdash A \to B}\ (\text{Hip}) \qquad \dfrac{}{\Gamma \vdash A}\ (\text{Hip})}{\Gamma \vdash B}\ (\to\text{E})}{A \to B \vdash A \to B}\ (\to\text{I})}{\vdash (A \to B) \to A \to B}\ (\to\text{I})$$
>
> Arriba, las dos hipótesis. Con ellas, ($\to\text{E}$) da $B$. Después, dos usos de ($\to\text{I}$) descargan primero $A$ y luego $A \to B$, hasta dejar el contexto vacío.

En adelante nos referiremos a esta derivación como `modus_ponens`, el nombre que tendrá el programa correspondiente en el capítulo 4. Haremos lo mismo con los demás ejemplos que recorren el libro.

### Dos maneras de escribir una derivación

Los árboles muestran bien la estructura, pero crecen a lo ancho enseguida. Usaremos también una segunda escritura, equivalente: una *lista numerada* en la que cada línea es un juicio, acompañado de la regla que lo justifica y de los números de las líneas que le sirven de premisas. La derivación anterior, en lista:

| N.º | Juicio | Justificación |
|---|---|---|
| 1 | $A \to B,\ A \vdash A \to B$ | Hip |
| 2 | $A \to B,\ A \vdash A$ | Hip |
| 3 | $A \to B,\ A \vdash B$ | $\to\text{E}$, de 1 y 2 |
| 4 | $A \to B \vdash A \to B$ | $\to\text{I}$, de 3 |
| 5 | $\vdash (A \to B) \to A \to B$ | $\to\text{I}$, de 4 |

Cada línea de la lista es un nodo del árbol. Para comprobar la lista se comprueba cada línea por separado: que la regla citada, con las líneas citadas como premisas, da exactamente ese juicio. Es un trabajo que no requiere ingenio, y eso es lo que se buscaba.

Hay un detalle curioso en esta derivación. La línea 4, $A \to B \vdash A \to B$, se podía haber justificado directamente con (Hip), sin las líneas 1 a 3. Saldría una derivación distinta, más corta, de la misma fórmula. Un mismo juicio puede tener varias derivaciones, como una firma podía tener varios habitantes en la sección 1.4.

### Añadir hipótesis no estropea nada

Una propiedad del sistema que usaremos un par de veces:

> **Proposición (Debilitamiento).** Si $\Gamma \vdash A$ es derivable, también lo es $\Gamma, B \vdash A$ para cualquier fórmula $B$.

La justificación es sencilla: se toma una derivación de $\Gamma \vdash A$ y se añade $B$ a todos sus contextos. Cada barra sigue siendo un uso correcto de la misma regla; en particular, lo que estaba en un contexto sigue estando en el contexto ampliado, así que los usos de (Hip) siguen valiendo. El nombre, *debilitamiento* (weakening), alude a que el juicio resultante afirma menos: pide más hipótesis para lo mismo. En la práctica significa que un resultado demostrado sin hipótesis se puede usar en medio de cualquier otra derivación.

## 2.4 Conjunción, disyunción y verdadero

### Conjunción

Según la tabla BHK, una prueba de $A \land B$ es una prueba de $A$ junto con una de $B$. La regla de introducción pide exactamente eso, y las dos de eliminación devuelven exactamente eso:

$$\frac{\Gamma \vdash A \qquad \Gamma \vdash B}{\Gamma \vdash A \land B}\ (\land\text{I}) \qquad\qquad \frac{\Gamma \vdash A \land B}{\Gamma \vdash A}\ (\land\text{E}_1) \qquad\qquad \frac{\Gamma \vdash A \land B}{\Gamma \vdash B}\ (\land\text{E}_2)$$

Los subíndices indican qué componente se extrae: la primera o la segunda.

Ahora sí se puede derivar el juicio que se resistía en la sección 2.2:

$$\dfrac{\dfrac{}{A \land B \vdash A \land B}\ (\text{Hip})}{A \land B \vdash A}\ (\land\text{E}_1)$$

Y con un ($\to\text{I}$) más se obtiene $\vdash A \land B \to A$, el enunciado de la función `first` del capítulo 1.

### Disyunción

Una prueba de $A \lor B$ es una prueba de una de las dos, con la indicación de cuál. Hay, por tanto, dos reglas de introducción, una por cada lado:

$$\frac{\Gamma \vdash A}{\Gamma \vdash A \lor B}\ (\lor\text{I}_1) \qquad\qquad \frac{\Gamma \vdash B}{\Gamma \vdash A \lor B}\ (\lor\text{I}_2)$$

La regla que se usa es la indicación de qué lado se ha probado.

La eliminación es la regla más elaborada del capítulo. Si sabes $A \lor B$, no sabes cuál de las dos se cumple, así que no puedes concluir ni $A$ ni $B$. Lo que sí puedes hacer es razonar *por casos*: si consigues llegar a una misma conclusión $C$ tanto suponiendo $A$ como suponiendo $B$, entonces tienes $C$.

$$\frac{\Gamma \vdash A \lor B \qquad \Gamma, A \vdash C \qquad \Gamma, B \vdash C}{\Gamma \vdash C}\ (\lor\text{E})$$

Tres premisas: la disyunción que se va a usar; el caso en que se cumple $A$, con $A$ como hipótesis adicional; y el caso en que se cumple $B$, con $B$ como hipótesis adicional. Igual que ($\to\text{I}$), esta regla descarga hipótesis: $A$ y $B$ están en los contextos de las premisas y no en el de la conclusión. La fórmula $C$ es cualquiera, la misma en los dos casos.

> **Ejemplo.** Derivemos $A \lor A \to A$. El razonamiento es: «supongamos $A \lor A$; en el primer caso tenemos $A$; en el segundo, también».
>
> | N.º | Juicio | Justificación |
> |---|---|---|
> | 1 | $A \lor A \vdash A \lor A$ | Hip |
> | 2 | $A \lor A,\ A \vdash A$ | Hip |
> | 3 | $A \lor A \vdash A$ | $\lor\text{E}$, de 1, 2 y 2 |
> | 4 | $\vdash A \lor A \to A$ | $\to\text{I}$, de 3 |
>
> La línea 2 se cita dos veces porque los dos casos son el mismo juicio. En una lista, una línea puede servir de premisa cuantas veces haga falta; en el árbol, esa parte aparecería copiada dos veces.

> **Advertencia (no hay «proyecciones» de la disyunción).** Es tentador tratar $\lor$ como $\land$ y pasar de $\Gamma \vdash A \lor B$ a $\Gamma \vdash A$. No existe tal regla, y si existiera el sistema demostraría falsedades: de $A$ se obtendría $A \lor B$ con ($\lor\text{I}_1$), y de ahí, «proyectando» sobre el otro lado, cualquier $B$. La única manera de usar una disyunción es ($\lor\text{E}$): atender los dos casos.

### Verdadero

La fórmula $\top$ tiene una prueba trivial, siempre disponible. Su regla de introducción no tiene premisas:

$$\frac{}{\Gamma \vdash \top}\ (\top\text{I})$$

No tiene regla de eliminación. Para probar $\top$ no hubo que aportar nada, así que de una prueba de $\top$ no hay nada que sacar.

## 2.5 Falso y negación

### Falso: una conectiva sin introducción

Con $\bot$ ocurre lo contrario que con $\top$. No hay ninguna prueba de $\bot$, así que **no tiene regla de introducción**. Tiene, en cambio, una regla de eliminación:

$$\frac{\Gamma \vdash \bot}{\Gamma \vdash A}\ (\bot\text{E})$$

Si de las hipótesis $\Gamma$ se deriva lo falso, de ellas se deriva cualquier fórmula $A$. La regla se conoce por su nombre latino, *ex falso quodlibet* («de lo falso, lo que se quiera»), y también como principio de explosión.

A primera vista parece una regla temeraria. No lo es, por lo siguiente. Como $\bot$ no tiene introducción, la única forma de llegar a derivar $\Gamma \vdash \bot$ es que las hipótesis de $\Gamma$ lo permitan, es decir, que sean contradictorias entre sí. Y bajo hipótesis contradictorias no hay ningún compromiso que cumplir: la situación que describen no se va a dar. La regla dice «en un caso imposible, no tengo nada que demostrar». La usas, sin llamarla así, cada vez que en un análisis por casos descartas uno con «este caso no puede ocurrir».

Hay otra forma de verlo, mirando las reglas de $\lor$. La eliminación de $A \lor B$ pedía atender un caso por cada regla de introducción: dos reglas, dos casos. $\bot$ tiene cero reglas de introducción, así que su eliminación pide atender cero casos, y la conclusión sale gratis.

> **Ejemplo (`absurd`).** La fórmula $\bot \to A$ es demostrable para cualquier $A$:
>
> $$\dfrac{\dfrac{\dfrac{}{\bot \vdash \bot}\ (\text{Hip})}{\bot \vdash A}\ (\bot\text{E})}{\vdash \bot \to A}\ (\to\text{I})$$

### Negación

> **Definición (Negación).** $\lnot A$ es una abreviatura de $A \to \bot$.

No es una conectiva nueva: cada vez que aparezca $\lnot A$ puedes sustituirla mentalmente por $A \to \bot$. En consecuencia, la negación no necesita reglas propias. Le sirven las de la implicación, que para este caso particular dicen:

$$\frac{\Gamma, A \vdash \bot}{\Gamma \vdash \lnot A} \qquad\qquad \frac{\Gamma \vdash \lnot A \qquad \Gamma \vdash A}{\Gamma \vdash \bot}$$

La de la izquierda es ($\to\text{I}$) con $\bot$ en el lugar de $B$: para probar $\lnot A$, supón $A$ y llega a lo falso. La de la derecha es ($\to\text{E}$): si tienes a la vez $\lnot A$ y $A$, tienes lo falso. No les damos nombre nuevo; en las derivaciones las citaremos como $\to\text{I}$ y $\to\text{E}$.

> **Ejemplo (principio de no contradicción).** Derivemos $\lnot (A \land \lnot A)$: no pueden darse a la vez $A$ y su negación. Desplegando la abreviatura exterior, lo que hay que derivar es $(A \land \lnot A) \to \bot$.
>
> | N.º | Juicio | Justificación |
> |---|---|---|
> | 1 | $A \land \lnot A \vdash A \land \lnot A$ | Hip |
> | 2 | $A \land \lnot A \vdash A$ | $\land\text{E}_1$, de 1 |
> | 3 | $A \land \lnot A \vdash \lnot A$ | $\land\text{E}_2$, de 1 |
> | 4 | $A \land \lnot A \vdash \bot$ | $\to\text{E}$, de 3 y 2 |
> | 5 | $\vdash \lnot (A \land \lnot A)$ | $\to\text{I}$, de 4 |
>
> En la línea 4, la premisa que contiene la implicación es la línea 3, porque $\lnot A$ es $A \to \bot$.

> **Advertencia (probar una negación no es reducir al absurdo).** Hay dos razonamientos que se parecen mucho y que en clase suelen llamarse igual.
>
> - «Supongo $A$, llego a una contradicción, luego $\lnot A$.» Es la regla de la izquierda de arriba, un caso particular de ($\to\text{I}$). Es correcto en este sistema.
> - «Supongo $\lnot A$, llego a una contradicción, luego $A$.» **No es ninguna de nuestras reglas.** Con ($\to\text{I}$), de $\Gamma, \lnot A \vdash \bot$ se obtiene $\Gamma \vdash \lnot\lnot A$, y nada más. Pasar de $\lnot\lnot A$ a $A$ exigiría una regla adicional que este sistema no tiene.
>
> El primero construye un método (el que la tabla BHK pide para $\lnot A$). El segundo pretende obtener una prueba de $A$ sin construirla. El [capítulo 5](05-intuicionista-y-clasica.md) está dedicado a esta diferencia.

### Las once reglas, reunidas

Además de (Hip), cada conectiva tiene sus reglas de introducción y de eliminación:

$$\frac{A \in \Gamma}{\Gamma \vdash A}\ (\text{Hip})$$

| Conectiva | Introducción | Eliminación |
|---|---|---|
| $\to$ | $\dfrac{\Gamma, A \vdash B}{\Gamma \vdash A \to B}\ (\to\text{I})$ | $\dfrac{\Gamma \vdash A \to B \qquad \Gamma \vdash A}{\Gamma \vdash B}\ (\to\text{E})$ |
| $\land$ | $\dfrac{\Gamma \vdash A \qquad \Gamma \vdash B}{\Gamma \vdash A \land B}\ (\land\text{I})$ | $\dfrac{\Gamma \vdash A \land B}{\Gamma \vdash A}\ (\land\text{E}_1) \qquad \dfrac{\Gamma \vdash A \land B}{\Gamma \vdash B}\ (\land\text{E}_2)$ |
| $\lor$ | $\dfrac{\Gamma \vdash A}{\Gamma \vdash A \lor B}\ (\lor\text{I}_1) \qquad \dfrac{\Gamma \vdash B}{\Gamma \vdash A \lor B}\ (\lor\text{I}_2)$ | $\dfrac{\Gamma \vdash A \lor B \qquad \Gamma, A \vdash C \qquad \Gamma, B \vdash C}{\Gamma \vdash C}\ (\lor\text{E})$ |
| $\top$ | $\dfrac{}{\Gamma \vdash \top}\ (\top\text{I})$ | no tiene |
| $\bot$ | no tiene | $\dfrac{\Gamma \vdash \bot}{\Gamma \vdash A}\ (\bot\text{E})$ |

La negación no aparece porque es una abreviatura. Tampoco aparece nada parecido a una tabla de verdad: en ningún sitio se dice que las fórmulas tengan un valor «verdadero» o «falso».

La lógica que definen estas once reglas se llama *lógica proposicional intuicionista*. El adjetivo viene del intuicionismo, la escuela de Brouwer, y quedará justificado al final del capítulo, cuando veamos qué deja fuera.

> **Para profundizar.** Muchos libros de lógica dibujan la deducción natural sin contextos: escriben solo fórmulas, ponen las hipótesis en las hojas del árbol y las marcan entre corchetes, $[A]$, cuando una regla las descarga. Es el mismo sistema con otra tipografía. Aquí llevamos el contexto escrito en cada juicio porque así cada paso se comprueba mirando solo sus premisas, y porque es la forma que tienen las reglas de tipado de los lenguajes de programación, que veremos en el capítulo 3.

## 2.6 Derivaciones completas: los ejemplos con nombre

Ya están todas las piezas. En esta sección derivamos los enunciados que nos acompañarán el resto del libro; el capítulo 4 pondrá un programa al lado de cada derivación, y el capítulo 14 los escribirá en Lean. Estos son:

| Nombre | Enunciado | Qué dice |
|---|---|---|
| `modus_ponens` | $(A \to B) \to A \to B$ | usar una implicación |
| `swap` | $A \land B \to B \land A$ | conmutatividad de $\land$ |
| `or_swap` | $A \lor B \to B \lor A$ | conmutatividad de $\lor$ |
| `absurd` | $\bot \to A$ | de lo falso se sigue todo |
| `curry` | $(A \land B \to C) \to (A \to B \to C)$ | dos hipótesis juntas o una tras otra |
| `uncurry` | $(A \to B \to C) \to (A \land B \to C)$ | el recíproco |
| `compose` | $(A \to B) \to (B \to C) \to (A \to C)$ | transitividad de $\to$ |
| `contrapositive` | $(A \to B) \to (\lnot B \to \lnot A)$ | contraposición |
| `excluded_middle` | $A \lor \lnot A$ | tercero excluido |

Dos de ellos, `modus_ponens` y `absurd`, ya están derivados en las secciones 2.3 y 2.5. Del último hablaremos al final de la sección, porque no tiene derivación.

### Cómo se busca una derivación

Una derivación se *lee* de arriba abajo, pero casi siempre se *encuentra* de abajo arriba, partiendo de lo que se quiere derivar y preguntándose qué regla pudo producirlo:

1. Mira la conectiva principal de la fórmula que quieres derivar y aplica hacia atrás su regla de introducción. Si es una implicación, pasa el antecedente al contexto; si es una conjunción, tienes dos cosas que derivar.
2. Cuando lo que queda por derivar ya no se pueda descomponer, mira qué hipótesis tienes y úsalas con sus reglas de eliminación.
3. Con una disyunción entre las hipótesis, usa ($\lor\text{E}$) y resuelve los dos casos. Si lo que hay que derivar es una disyunción, deja para lo más tarde posible la elección entre ($\lor\text{I}_1$) y ($\lor\text{I}_2$), porque quizá dependa del caso.

No es un algoritmo infalible, pero basta para todos los ejemplos de este capítulo. Y tiene una razón, que vale más que la receta.

> **Nuevo concepto (Paso reversible y decisión).** Un paso hacia atrás es *reversible* (invertible) si no puede estropear nada: siempre que el juicio del que se parte tiene derivación, la tienen también los juicios que el paso deja por derivar. Si no lo es, es una *decisión*: puede cambiar un juicio derivable por otro que no lo es, y entonces hay que volver y probar otra cosa.
>
> | Reversibles | Decisiones |
> |---|---|
> | ($\to\text{I}$), ($\land\text{I}$) y ($\top\text{I}$), hacia atrás | ($\lor\text{I}_1$) o ($\lor\text{I}_2$): hay que elegir un lado |
> | ($\lor\text{E}$) sobre una disyunción del contexto | ($\to\text{E}$) hacia atrás: hay que elegir una implicación, y queda por derivar su antecedente |
> | (Hip), cuando la fórmula está en el contexto | ($\bot\text{E}$) hacia atrás: se renuncia a lo que se quería derivar y se busca una contradicción |

Los tres puntos de la receta dicen, pues, una sola cosa: primero lo que no se puede lamentar. Los pasos reversibles se dan en cuanto se puede, sin pensar, y las decisiones se dejan para cuando el contexto ya tiene todo lo que podía tener. Por eso la receta no es infalible: aplaza las decisiones, pero no las toma. El ejercicio 2.10 demuestra que la columna izquierda merece su nombre y da un contraejemplo para cada fila de la derecha.

### `swap`

Queremos $\vdash A \land B \to B \land A$. Es una implicación: por ($\to\text{I}$) basta derivar $A \land B \vdash B \land A$. Eso es una conjunción: por ($\land\text{I}$) basta derivar, con la hipótesis $A \land B$, por un lado $B$ y por otro $A$. Y ambas salen de la hipótesis con las reglas de eliminación. El árbol completo:

$$\dfrac{\dfrac{\dfrac{\dfrac{}{A \land B \vdash A \land B}\ (\text{Hip})}{A \land B \vdash B}\ (\land\text{E}_2) \qquad \dfrac{\dfrac{}{A \land B \vdash A \land B}\ (\text{Hip})}{A \land B \vdash A}\ (\land\text{E}_1)}{A \land B \vdash B \land A}\ (\land\text{I})}{\vdash A \land B \to B \land A}\ (\to\text{I})$$

Y la misma derivación en lista:

| N.º | Juicio | Justificación |
|---|---|---|
| 1 | $A \land B \vdash A \land B$ | Hip |
| 2 | $A \land B \vdash B$ | $\land\text{E}_2$, de 1 |
| 3 | $A \land B \vdash A$ | $\land\text{E}_1$, de 1 |
| 4 | $A \land B \vdash B \land A$ | $\land\text{I}$, de 2 y 3 |
| 5 | $\vdash A \land B \to B \land A$ | $\to\text{I}$, de 4 |

Vuelve un momento a la sección 1.3, donde leímos en voz alta el cuerpo de la función `swap`: «supongamos que tengo una justificación de $A$ y $B$; de ella saco una de $A$ y una de $B$; con ellas, en el otro orden, formo una justificación de $B$ y $A$». Son las líneas 1 a 4, casi en el mismo orden; la línea 5 es el «supongamos» del principio, ya descargado. De momento es solo una observación, que el capítulo 4 convertirá en un enunciado preciso.

### `or_swap`

Queremos $\vdash A \lor B \to B \lor A$. Tras ($\to\text{I}$), hay que derivar $A \lor B \vdash B \lor A$. Lo que hay que derivar es una disyunción, pero no podemos elegir todavía entre ($\lor\text{I}_1$) y ($\lor\text{I}_2$): qué lado probemos depende de cuál de $A$ y $B$ se cumpla. Así que primero se usa la hipótesis, por casos, y se elige lado dentro de cada caso.

| N.º | Juicio | Justificación |
|---|---|---|
| 1 | $A \lor B \vdash A \lor B$ | Hip |
| 2 | $A \lor B,\ A \vdash A$ | Hip |
| 3 | $A \lor B,\ A \vdash B \lor A$ | $\lor\text{I}_2$, de 2 |
| 4 | $A \lor B,\ B \vdash B$ | Hip |
| 5 | $A \lor B,\ B \vdash B \lor A$ | $\lor\text{I}_1$, de 4 |
| 6 | $A \lor B \vdash B \lor A$ | $\lor\text{E}$, de 1, 3 y 5 |
| 7 | $\vdash A \lor B \to B \lor A$ | $\to\text{I}$, de 6 |

Cuidado con los subíndices: en la línea 3 se prueba el lado *derecho* de $B \lor A$, que es $A$, y por eso la regla es ($\lor\text{I}_2$).

### `curry` y `uncurry`

En el capítulo 1 leímos una función de dos argumentos como una implicación con una conjunción en el antecedente: $A \land B \to C$. Otra forma de expresar «de $A$ y de $B$ se sigue $C$» es $A \to B \to C$, es decir, $A \to (B \to C)$: «si $A$, entonces, si además $B$, entonces $C$». Las dos formas dicen lo mismo, en el sentido de que cada una implica la otra. Son dos derivaciones.

Para `curry`, $(A \land B \to C) \to (A \to B \to C)$, hay tres implicaciones encadenadas, así que tres usos hacia atrás de ($\to\text{I}$) dejan el contexto $\Gamma$ formado por $A \land B \to C$, $A$ y $B$, y la fórmula $C$ por derivar:

| N.º | Juicio | Justificación |
|---|---|---|
| 1 | $\Gamma \vdash A \land B \to C$ | Hip |
| 2 | $\Gamma \vdash A$ | Hip |
| 3 | $\Gamma \vdash B$ | Hip |
| 4 | $\Gamma \vdash A \land B$ | $\land\text{I}$, de 2 y 3 |
| 5 | $\Gamma \vdash C$ | $\to\text{E}$, de 1 y 4 |
| 6 | $A \land B \to C,\ A \vdash B \to C$ | $\to\text{I}$, de 5 |
| 7 | $A \land B \to C \vdash A \to B \to C$ | $\to\text{I}$, de 6 |
| 8 | $\vdash (A \land B \to C) \to (A \to B \to C)$ | $\to\text{I}$, de 7 |

Para `uncurry`, $(A \to B \to C) \to (A \land B \to C)$, el contexto $\Gamma$ tras dos usos de ($\to\text{I}$) es $A \to B \to C$ y $A \land B$:

| N.º | Juicio | Justificación |
|---|---|---|
| 1 | $\Gamma \vdash A \to B \to C$ | Hip |
| 2 | $\Gamma \vdash A \land B$ | Hip |
| 3 | $\Gamma \vdash A$ | $\land\text{E}_1$, de 2 |
| 4 | $\Gamma \vdash B \to C$ | $\to\text{E}$, de 1 y 3 |
| 5 | $\Gamma \vdash B$ | $\land\text{E}_2$, de 2 |
| 6 | $\Gamma \vdash C$ | $\to\text{E}$, de 4 y 5 |
| 7 | $A \to B \to C \vdash A \land B \to C$ | $\to\text{I}$, de 6 |
| 8 | $\vdash (A \to B \to C) \to (A \land B \to C)$ | $\to\text{I}$, de 7 |

En la línea 4 se usa ($\to\text{E}$) sobre $A \to (B \to C)$: al aportar $A$ no se obtiene todavía $C$, sino la implicación $B \to C$, que se usa a su vez en la línea 6.

Cuando dos fórmulas se implican mutuamente se dice que son *equivalentes*, y se escribe con una doble flecha, que tampoco es una conectiva nueva:

> **Definición (Equivalencia).** $A \leftrightarrow B$ es una abreviatura de $(A \to B) \land (B \to A)$.

Juntando las dos derivaciones anteriores con un ($\land\text{I}$) final se obtiene una derivación de $(A \land B \to C) \leftrightarrow (A \to B \to C)$. Los nombres `curry` y `uncurry` vienen de Haskell Curry, y el capítulo 3 explicará qué tienen que ver con las funciones.

### `compose`

En el capítulo 1 el enunciado de `compose` tenía una conjunción: $(A \to B) \land (B \to C) \to (A \to C)$. Por lo que acabamos de ver, da lo mismo escribirlo como $(A \to B) \to (B \to C) \to (A \to C)$, y esta segunda forma es la que usaremos desde ahora. Tres usos de ($\to\text{I}$) dejan el contexto $\Gamma$ formado por $A \to B$, $B \to C$ y $A$:

$$\dfrac{\dfrac{}{\Gamma \vdash B \to C}\ (\text{Hip}) \qquad \dfrac{\dfrac{}{\Gamma \vdash A \to B}\ (\text{Hip}) \qquad \dfrac{}{\Gamma \vdash A}\ (\text{Hip})}{\Gamma \vdash B}\ (\to\text{E})}{\Gamma \vdash C}\ (\to\text{E})$$

Faltan los tres ($\to\text{I}$) de abajo, que solo mueven hipótesis. La derivación entera, en lista:

| N.º | Juicio | Justificación |
|---|---|---|
| 1 | $\Gamma \vdash A \to B$ | Hip |
| 2 | $\Gamma \vdash A$ | Hip |
| 3 | $\Gamma \vdash B$ | $\to\text{E}$, de 1 y 2 |
| 4 | $\Gamma \vdash B \to C$ | Hip |
| 5 | $\Gamma \vdash C$ | $\to\text{E}$, de 4 y 3 |
| 6 | $A \to B,\ B \to C \vdash A \to C$ | $\to\text{I}$, de 5 |
| 7 | $A \to B \vdash (B \to C) \to (A \to C)$ | $\to\text{I}$, de 6 |
| 8 | $\vdash (A \to B) \to (B \to C) \to (A \to C)$ | $\to\text{I}$, de 7 |

Las líneas 2, 3 y 5 son, una por una, las tres frases del argumento de la motivación: «supongamos $A$; como $A$ implica $B$, tenemos $B$; como $B$ implica $C$, tenemos $C$». Lo que el español dejaba implícito (de qué hipótesis depende cada afirmación, y en qué momento dejan de estar pendientes) está ahora escrito.

### `contrapositive`

La contraposición, $(A \to B) \to (\lnot B \to \lnot A)$, dice que si $A$ implica $B$, entonces de la falsedad de $B$ se sigue la de $A$. Al desplegar las dos negaciones queda

$$(A \to B) \to (B \to \bot) \to (A \to \bot),$$

que es el enunciado de `compose` con $\bot$ en el lugar de $C$. Como las derivaciones son esquemas, no hay nada nuevo que hacer: la derivación de `compose`, con $\bot$ donde ponía $C$, es una derivación de `contrapositive`. La línea 5 queda $\Gamma \vdash \bot$, con $\Gamma$ formado por $A \to B$, $\lnot B$ y $A$: las tres hipótesis juntas son contradictorias.

Es la primera vez que un resultado sale gratis de otro por elegir bien qué fórmula se pone en lugar de una letra. Ocurrirá a menudo.

### Lo que no se puede derivar

Hasta aquí todo lo que hemos intentado derivar tenía derivación. ¿Qué hay de la conversa, $(A \to B) \to (B \to A)$? El capítulo 1 mostró que no era una tautología, y eso basta para descartarla, gracias a este resultado:

> **Proposición (Corrección respecto de las tablas de verdad).** Si $\Gamma \vdash A$ es derivable, entonces en toda fila de la tabla de verdad en la que todas las hipótesis de $\Gamma$ son verdaderas, $A$ también lo es. En particular, toda fórmula demostrable es una tautología.

En las tablas, $\top$ vale siempre verdadero, $\bot$ vale siempre falso y $A \to \bot$ tiene la tabla de «no $A$». La proposición se justifica regla por regla: se comprueba que, si las premisas de una regla cumplen la propiedad, su conclusión también. Como una derivación no es más que reglas apiladas, la propiedad baja desde las hojas hasta el juicio final. Para ($\land\text{I}$), por ejemplo: en una fila donde las hipótesis de $\Gamma$ son verdaderas, lo son $A$ y $B$ por las premisas, y por tanto $A \land B$. El ejercicio 2.6 te pide dos casos menos inmediatos.

Esta proposición es la mitad lógica de la que el capítulo 1 enunció para los programas («si una firma está habitada sin trampas, es una tautología»). Da un método barato para mostrar que algo *no* es derivable: encontrar una fila que lo haga falso. La conversa, con $A$ y $B$ letras proposicionales distintas, es falsa cuando $A$ es falsa y $B$ verdadera; luego no tiene derivación.

¿Vale el recíproco? ¿Toda tautología es demostrable con las once reglas? **No.** El ejemplo anunciado en el capítulo 1 es el último de nuestra lista:

$$A \lor \lnot A$$

Es el principio del *tercero excluido* (excluded middle): toda proposición se cumple o no se cumple, sin tercera posibilidad. Su tabla de verdad da verdadero en todas las filas. Y, sin embargo, cuando $A$ es una letra proposicional, **el juicio $\vdash A \lor \lnot A$ no es derivable**.

La tabla BHK deja ver por qué. Una prueba de $A \lor \lnot A$ debe ser una prueba de $A$ o una prueba de $\lnot A$, indicando cuál. Para una $A$ de la que no sabemos nada no tenemos ni lo uno ni lo otro, y las reglas no ofrecen ninguna forma de afirmar «una de las dos» sin comprometerse con una. Si intentas la búsqueda hacia atrás lo notarás enseguida: la fórmula es una disyunción y el contexto está vacío, así que solo cabe elegir un lado, y entonces queda por derivar $\vdash A$ o $\vdash \lnot A$, que no son ni siquiera tautologías.

Eso es una explicación, no una demostración: que una búsqueda fracase no prueba que no haya derivación. La sección 2.7 da el argumento completo, y el [capítulo 5](05-intuicionista-y-clasica.md) estudia con calma qué significa y qué consecuencias tiene. Tres precisiones mientras tanto:

- Lo que no existe es una derivación *esquemática*, válida para toda $A$. Para fórmulas concretas puede haberla: $\top \lor \lnot\top$ se deriva con ($\top\text{I}$) y ($\lor\text{I}_1$).
- Que $A \lor \lnot A$ no sea demostrable no significa que sea refutable. Tampoco $\lnot(A \lor \lnot A)$ es demostrable: no es una tautología, y la proposición de corrección la descarta. El sistema no afirma el tercero excluido, pero tampoco lo niega (la sección 5.3 mostrará que incluso demuestra $\lnot\lnot(A \lor \lnot A)$).
- Esta es la diferencia entre la lógica de las once reglas, la intuicionista, y la de las tablas de verdad, que se llama *clásica*. La lógica clásica se obtiene añadiendo el tercero excluido como regla adicional. La que corresponde a los programas, como verás en el capítulo 4, es la que no lo tiene.

## 2.7 Rodeos

### Introducir para eliminar enseguida

Las reglas de cada conectiva están emparejadas de una manera muy precisa: la eliminación permite sacar de una fórmula lo que la introducción exigió para probarla, y nada más. Eso tiene una consecuencia para las derivaciones. Mira este fragmento, en el que $\Gamma$ es un contexto cualquiera y las líneas 1 y 2 se suponen ya derivadas:

| N.º | Juicio | Justificación |
|---|---|---|
| 1 | $\Gamma \vdash A$ | (ya derivado) |
| 2 | $\Gamma \vdash B$ | (ya derivado) |
| 3 | $\Gamma \vdash A \land B$ | $\land\text{I}$, de 1 y 2 |
| 4 | $\Gamma \vdash A$ | $\land\text{E}_1$, de 3 |

La línea 4 concluye lo mismo que la línea 1. Se ha construido una conjunción para desmontarla en el paso siguiente; las líneas 2, 3 y 4 sobran.

En las reglas de eliminación, llamaremos *premisa principal* a la que contiene la conectiva que se elimina: $\Gamma \vdash A \to B$ en ($\to\text{E}$), $\Gamma \vdash A \land B$ en ($\land\text{E}_1$) y ($\land\text{E}_2$), $\Gamma \vdash A \lor B$ en ($\lor\text{E}$) y $\Gamma \vdash \bot$ en ($\bot\text{E}$).

> **Definición (Rodeo).** Un *rodeo* (detour) en una derivación es un lugar en el que la premisa principal de una regla de eliminación se ha obtenido, en el paso inmediatamente anterior, con una regla de introducción de la misma conectiva.

Hay un tipo de rodeo por cada conectiva que tiene las dos clases de reglas, y cada uno se elimina de una manera:

- **Conjunción.** ($\land\text{I}$) seguida de ($\land\text{E}_1$): se sustituye por la derivación de la primera componente, como arriba. Con ($\land\text{E}_2$), por la de la segunda.
- **Disyunción.** ($\lor\text{I}_1$) seguida de ($\lor\text{E}$): se ha probado $A \lor B$ a partir de $A$ y a continuación se razona por casos. Ya se sabe qué caso se da, así que se conserva solo la rama del caso $A$, alimentada con la prueba de $A$ que se tenía, y se descarta la otra. Con ($\lor\text{I}_2$), al revés.
- **Implicación.** ($\to\text{I}$) seguida de ($\to\text{E}$): se ha probado $A \to B$ suponiendo $A$, y acto seguido se usa con una prueba de $A$. Se puede ir directamente a $B$, poniendo la prueba de $A$ en cada lugar donde se usaba la suposición.

El tercer caso es el más importante. Descansa, como el segundo, en una propiedad general:

> **Proposición (Sustitución).** Si $\Gamma, A \vdash B$ y $\Gamma \vdash A$ son derivables, entonces $\Gamma \vdash B$ es derivable.

La idea de la demostración es una operación de cortar y pegar. Si $A$ ya está en $\Gamma$ no hay nada que hacer. Si no, en la derivación de $\Gamma, A \vdash B$ se borra $A$ de todos los contextos, salvo en las partes que quedan por encima de una regla que descarga precisamente $A$, que se dejan como están. Las barras siguen siendo correctas salvo los usos de (Hip) que concluían $A$, que se han quedado sin justificación; en cada uno se injerta la derivación de $\Gamma \vdash A$, con las hipótesis de más que haga falta, cosa que el debilitamiento permite.

### Un ejemplo completo

Supongamos que tenemos las hipótesis $A$ y $B$ y queremos $B \land A$. Alguien que acaba de demostrar `swap` razonaría así: «por `swap` sé que $A \land B \to B \land A$; formo $A \land B$ y aplico el resultado». En lista, con las cinco líneas de `swap` copiadas con las hipótesis $A$ y $B$ añadidas a sus contextos (debilitamiento):

| N.º | Juicio | Justificación |
|---|---|---|
| 1 | $A,\ B,\ A \land B \vdash A \land B$ | Hip |
| 2 | $A,\ B,\ A \land B \vdash B$ | $\land\text{E}_2$, de 1 |
| 3 | $A,\ B,\ A \land B \vdash A$ | $\land\text{E}_1$, de 1 |
| 4 | $A,\ B,\ A \land B \vdash B \land A$ | $\land\text{I}$, de 2 y 3 |
| 5 | $A,\ B \vdash A \land B \to B \land A$ | $\to\text{I}$, de 4 |
| 6 | $A,\ B \vdash A$ | Hip |
| 7 | $A,\ B \vdash B$ | Hip |
| 8 | $A,\ B \vdash A \land B$ | $\land\text{I}$, de 6 y 7 |
| 9 | $A,\ B \vdash B \land A$ | $\to\text{E}$, de 5 y 8 |

Es una derivación correcta, y contiene un rodeo: la línea 5 introduce una implicación que la línea 9 elimina de inmediato. Lo quitamos como dice la proposición de sustitución. Se borra la hipótesis $A \land B$ de las líneas 1 a 4 y, donde se usaba (la línea 1), se pone la derivación de $A \land B$ que teníamos (las líneas 6 a 8):

| N.º | Juicio | Justificación |
|---|---|---|
| 1 | $A,\ B \vdash A$ | Hip |
| 2 | $A,\ B \vdash B$ | Hip |
| 3 | $A,\ B \vdash A \land B$ | $\land\text{I}$, de 1 y 2 |
| 4 | $A,\ B \vdash B$ | $\land\text{E}_2$, de 3 |
| 5 | $A,\ B \vdash A$ | $\land\text{E}_1$, de 3 |
| 6 | $A,\ B \vdash B \land A$ | $\land\text{I}$, de 4 y 5 |

El rodeo de la implicación ha desaparecido, pero al quitarlo han aparecido dos nuevos, de conjunción: la línea 3 introduce $A \land B$, y las líneas 4 y 5 la eliminan. Se quitan como en el primer fragmento de la sección, y queda:

| N.º | Juicio | Justificación |
|---|---|---|
| 1 | $A,\ B \vdash B$ | Hip |
| 2 | $A,\ B \vdash A$ | Hip |
| 3 | $A,\ B \vdash B \land A$ | $\land\text{I}$, de 1 y 2 |

Esta derivación ya no tiene rodeos. Es la que habría escrito directamente alguien que no conociera `swap`. Las tres derivaciones concluyen el mismo juicio; la última lo hace sin pasos superfluos.

Observa lo que ha pasado, porque volverá. Usar un resultado general ya demostrado y aplicarlo a un caso concreto es, por su propia forma, un rodeo de implicación. Eliminarlo consiste en desplegar la demostración general dentro del caso concreto y simplificar lo que resulte, y eso puede requerir varios pasos, porque cada simplificación puede destapar otras. Si te recuerda a lo que ocurre cuando se llama a una función con un argumento y se calcula el resultado, vas bien encaminado. Howard, decía la nota histórica del capítulo 1, observó que simplificar una demostración era ejecutar un programa. Todavía no podemos enunciarlo con precisión, porque no hemos definido qué es ejecutar; el capítulo 3 lo define y el [capítulo 4](04-la-correspondencia.md) retoma este mismo ejemplo.

### Derivaciones sin rodeos, y para qué sirven

¿Se pueden quitar siempre todos los rodeos? Sí:

> **Teorema (Normalización; enunciado sin demostración).** Toda derivación de un juicio $\Gamma \vdash A$ se puede transformar, eliminando rodeos uno tras otro, en una derivación del mismo juicio que no contiene ninguno.

Lo demostró, en una forma algo más fuerte, Dag Prawitz en 1965. No es evidente, precisamente porque eliminar un rodeo puede crear otros; lo que hay que probar es que, eligiendo bien cuál se elimina en cada paso, el proceso se acaba. No lo demostraremos, pero sí vamos a usarlo, porque las derivaciones sin rodeos tienen una forma muy rígida.

> **Proposición.** Una derivación sin rodeos de un juicio con el contexto vacío, $\vdash A$, termina en una regla de introducción.

*Demostración.* La última regla no puede ser (Hip), porque el contexto está vacío. Supongamos que fuera una eliminación. Su premisa principal tiene el mismo contexto que la conclusión, es decir, vacío (compruébalo en la tabla de reglas), así que es a su vez un juicio sin hipótesis con una derivación sin rodeos. ¿En qué regla termina esa derivación? No en (Hip). No en una introducción: la premisa principal tiene como conectiva principal la que se elimina, así que la introducción sería la de esa misma conectiva, y tendríamos un rodeo (si la conectiva es $\bot$, no hay introducción posible). Luego termina en otra eliminación, y el mismo razonamiento se aplica a su premisa principal, y a la de esta, subiendo por el árbol sin encontrar nunca una hoja. Pero una derivación es finita. Contradicción. ∎ (El cuadrado marca el final de una demostración.)

(La demostración prueba que cierta derivación *no existe* llegando a una contradicción, lo cual es el primer razonamiento de la advertencia de la sección 2.5, el legítimo.)

De aquí salen dos consecuencias.

**Lo falso no es demostrable.** Si $\vdash \bot$ tuviera una derivación, tendría una sin rodeos, por el teorema, y esta terminaría en una regla de introducción, por la proposición. Pero $\bot$ no tiene reglas de introducción. Luego $\vdash \bot$ no es derivable. Esta propiedad se llama *consistencia* del sistema: no todo se puede demostrar. Un sistema que demostrara $\bot$ demostraría cualquier fórmula, por ($\bot\text{E}$), y no serviría para nada. Es justo lo que les ocurría a Python y TypeScript con sus trampas en la sección 1.5.

**El tercero excluido no es demostrable.** Sea $p$ una letra proposicional y supongamos que $\vdash p \lor \lnot p$ fuera derivable. Tendría una derivación sin rodeos, que terminaría en una introducción. Las únicas introducciones cuya conclusión es una disyunción son ($\lor\text{I}_1$) y ($\lor\text{I}_2$), así que su premisa, $\vdash p$ o bien $\vdash \lnot p$, sería derivable. Por la proposición de corrección, $p$ o $\lnot p$ sería una tautología. Ninguna de las dos lo es. Luego $\vdash p \lor \lnot p$ no es derivable.

El argumento confirma lo que la tabla BHK sugería: en este sistema, quien demuestra una disyunción sin hipótesis ha demostrado, de hecho, uno de sus lados.

## Ejercicios

Todos son de lápiz y papel. Escribe las derivaciones en forma de lista numerada, salvo que se pida otra cosa. Las soluciones están en [F-soluciones-02.md](F-soluciones-02.md).

**Ejercicio 2.1 (★).** Para cada uno de los pasos siguientes, di si es un uso correcto de alguna de las once reglas. Si lo es, di de cuál; si no, explica por qué.

1. De $A,\ B \vdash C$ se concluye $A \vdash B \to C$.
2. De $A \vdash B$ se concluye $\vdash B \to A$.
3. Se afirma $A \land B \vdash A$ por (Hip).
4. De $\Gamma \vdash A \lor B$ se concluye $\Gamma \vdash A$.
5. De $\Gamma \vdash \bot$ se concluye $\Gamma \vdash A \land \lnot A$.
6. De $\Gamma \vdash A \to B$ y $\Gamma \vdash B$ se concluye $\Gamma \vdash A$.

**Ejercicio 2.2 (★).** Deriva los tres juicios siguientes. Dibuja además el árbol del primero.

1. $\vdash A \to B \to A$
2. $\vdash A \land B \to A \lor B$
3. $\vdash A \to A \land A$

**Ejercicio 2.3 (★).** Describe con tus palabras, según la tabla BHK de la sección 2.1, en qué consiste una prueba de cada una de estas fórmulas. No uses reglas: se trata de decir qué recibe el «método», qué hace con ello y qué entrega.

1. $A \land B \to B \land A$
2. $A \to B \to A$
3. $\lnot (A \land \lnot A)$

Explica después, en los mismos términos, qué dificultad encontraría quien buscara una prueba de la conversa, $(A \to B) \to (B \to A)$.

**Ejercicio 2.4 (★★).** Deriva:

1. $\vdash (A \land B) \land C \to A \land (B \land C)$
2. $\vdash (A \to B) \land (A \to C) \to (A \to B \land C)$
3. $\vdash (A \lor B \to C) \to (A \to C) \land (B \to C)$

**Ejercicio 2.5 (★★).** Deriva los tres juicios siguientes. Recuerda que $\lnot A$ es $A \to \bot$.

1. $\vdash \lnot A \to A \to B$
2. $\vdash A \to \lnot\lnot A$
3. $\vdash \lnot (A \lor B) \to \lnot A \land \lnot B$

¿Cuál de los tres puedes obtener sin trabajo a partir de un apartado del ejercicio 2.4, como hicimos con `contrapositive` y `compose`?

**Ejercicio 2.6 (★★).** Sobre la proposición de corrección de la sección 2.6.

1. Comprueba que la regla ($\to\text{I}$) conserva la propiedad: si en toda fila en la que las hipótesis de $\Gamma, A$ son verdaderas lo es $B$, entonces en toda fila en la que las de $\Gamma$ son verdaderas lo es $A \to B$. Haz lo mismo con ($\lor\text{E}$).
2. Usa la proposición para mostrar que ninguna de estas fórmulas es demostrable cuando $A$ y $B$ son letras proposicionales distintas: $A \lor B \to A \land B$; $\lnot (A \land B) \to \lnot A$.
3. ¿Por qué este método no sirve para mostrar que $A \lor \lnot A$ no es demostrable?

**Ejercicio 2.7 (★★).** Cada una de estas dos derivaciones contiene un rodeo. Localízalo, di de qué conectiva es y escribe la derivación que resulta al eliminarlo. En ambas, $\Gamma$ es el contexto formado por la única hipótesis $A \land C$.

Primera derivación:

| N.º | Juicio | Justificación |
|---|---|---|
| 1 | $\Gamma,\ A \vdash A$ | Hip |
| 2 | $\Gamma,\ A \vdash A \lor B$ | $\lor\text{I}_1$, de 1 |
| 3 | $\Gamma \vdash A \to A \lor B$ | $\to\text{I}$, de 2 |
| 4 | $\Gamma \vdash A \land C$ | Hip |
| 5 | $\Gamma \vdash A$ | $\land\text{E}_1$, de 4 |
| 6 | $\Gamma \vdash A \lor B$ | $\to\text{E}$, de 3 y 5 |

Segunda derivación:

| N.º | Juicio | Justificación |
|---|---|---|
| 1 | $\Gamma \vdash A \land C$ | Hip |
| 2 | $\Gamma \vdash A$ | $\land\text{E}_1$, de 1 |
| 3 | $\Gamma \vdash A \lor B$ | $\lor\text{I}_1$, de 2 |
| 4 | $\Gamma,\ A \vdash A$ | Hip |
| 5 | $\Gamma,\ A \vdash B \lor A$ | $\lor\text{I}_2$, de 4 |
| 6 | $\Gamma,\ B \vdash B$ | Hip |
| 7 | $\Gamma,\ B \vdash B \lor A$ | $\lor\text{I}_1$, de 6 |
| 8 | $\Gamma \vdash B \lor A$ | $\lor\text{E}$, de 3, 5 y 7 |

**Ejercicio 2.8 (★★★).** Deriva:

1. $\vdash A \land (B \lor C) \to (A \land B) \lor (A \land C)$
2. $\vdash \lnot\lnot\lnot A \to \lnot A$

Pista para el segundo: dentro de la derivación necesitarás obtener $\lnot\lnot A$ a partir de la hipótesis $A$, como en el ejercicio 2.5.

**Ejercicio 2.9 (★★★).** Sobre las derivaciones sin rodeos de la sección 2.7.

1. Demuestra la *propiedad de la disyunción*: si $\vdash A \lor B$ es derivable, entonces $\vdash A$ es derivable o $\vdash B$ es derivable. Puedes usar el teorema de normalización.
2. Muestra con un ejemplo que la propiedad deja de valer si se permite un contexto con hipótesis.
3. Sean $p$ y $q$ dos letras proposicionales distintas. Comprueba que $(p \to q) \lor (q \to p)$ es una tautología y demuestra que no es demostrable con las once reglas.

**Ejercicio 2.10 (★★).** Sobre los pasos reversibles de la sección 2.6.

1. Demuestra que ($\to\text{I}$) es reversible: si $\Gamma \vdash A \to B$ es derivable, también lo es $\Gamma, A \vdash B$. Pista: el debilitamiento de la sección 2.3.
2. Demuestra que lo son ($\land\text{I}$) y el razonamiento por casos sobre una hipótesis: si $\Gamma \vdash A \land B$ es derivable, lo son $\Gamma \vdash A$ y $\Gamma \vdash B$; y si $A \lor B$ está en $\Gamma$ y $\Gamma \vdash C$ es derivable, lo son $\Gamma, A \vdash C$ y $\Gamma, B \vdash C$.
3. Sean $A$ y $B$ dos letras proposicionales distintas. Para cada una de las tres decisiones de la tabla, da un juicio derivable del que el paso, dado hacia atrás, deje por derivar un juicio que no lo es.

## Resumen

- La interpretación BHK explica cada conectiva por lo que cuenta como prueba suya: un par de pruebas para $\land$, una prueba con la indicación del lado para $\lor$, un método para $\to$, nada para $\bot$. Es una explicación informal; las reglas son su versión precisa.
- Una regla de inferencia se escribe como una fracción, con las premisas arriba y la conclusión abajo. Un juicio $\Gamma \vdash A$ dice que de las hipótesis $\Gamma$ se deriva $A$. La flecha, el torniquete y la barra son tres niveles distintos.
- Una demostración de $A$ es una derivación de $\vdash A$: un árbol finito de usos correctos de las reglas. Comprobarla es mecánico. Puede escribirse como árbol o como lista numerada.
- Cada conectiva tiene reglas de introducción (cómo se prueba) y de eliminación (cómo se usa). ($\to\text{I}$) descarga una hipótesis; ($\to\text{E}$) es el modus ponens; ($\lor\text{E}$) es el razonamiento por casos.
- $\bot$ no tiene introducción, y su eliminación permite concluir cualquier cosa (ex falso quodlibet). $\lnot A$ es una abreviatura de $A \to \bot$, y $A \leftrightarrow B$, de $(A \to B) \land (B \to A)$.
- `modus_ponens`, `swap`, `or_swap`, `absurd`, `curry`, `uncurry`, `compose` y `contrapositive` tienen derivación. La última es la de `compose` con $\bot$ en lugar de $C$.
- Todo lo demostrable es tautología, pero no al revés: $A \lor \lnot A$ es una tautología sin derivación. La lógica de las once reglas es la intuicionista; la de las tablas de verdad, la clásica.
- Un rodeo es una introducción seguida de la eliminación de la misma conectiva. Siempre se puede eliminar; en el caso de la implicación, sustituyendo la hipótesis por su prueba. Toda derivación se puede dejar sin rodeos, y de ahí se sigue que $\bot$ no es demostrable.

## Conceptos introducidos

- Interpretación BHK; prueba, en sentido informal (sección 2.1)
- $\top$ (verdadero) y $\bot$ (falso) como fórmulas (sección 2.1; reglas en 2.4 y 2.5)
- Fórmula; letra proposicional; esquema; convenciones de paréntesis (sección 2.2)
- Regla de inferencia (inference rule); premisa, conclusión (sección 2.2)
- Contexto (context) $\Gamma$; hipótesis; juicio (judgment) $\Gamma \vdash A$; torniquete (sección 2.2)
- Deducción natural (natural deduction); derivación, árbol de derivación; juicio derivable; fórmula demostrable (sección 2.2)
- Regla (Hip) (sección 2.2)
- Regla de introducción y regla de eliminación (sección 2.3)
- ($\to\text{I}$) y descarga de hipótesis; ($\to\text{E}$) o modus ponens (sección 2.3)
- Derivación en forma de lista numerada (sección 2.3)
- Debilitamiento (weakening) (sección 2.3)
- Reglas de $\land$, $\lor$ y $\top$; razonamiento por casos (sección 2.4)
- ($\bot\text{E}$), ex falso quodlibet o principio de explosión (sección 2.5)
- Negación $\lnot A$ como abreviatura de $A \to \bot$ (sección 2.5)
- Lógica proposicional intuicionista, como nombre del sistema de las once reglas (sección 2.5)
- Equivalencia $A \leftrightarrow B$ como abreviatura (sección 2.6)
- Derivaciones de `modus_ponens`, `swap`, `or_swap`, `absurd`, `curry`, `uncurry`, `compose`, `contrapositive` (secciones 2.3, 2.5 y 2.6)
- Paso reversible y decisión, en la búsqueda de una derivación (sección 2.6)
- Corrección respecto de las tablas de verdad (sección 2.6)
- Tercero excluido (excluded middle), $A \lor \lnot A$: tautología no demostrable; lógica clásica, solo nombrada (sección 2.6)
- Premisa principal; rodeo (detour) y su eliminación; sustitución de una hipótesis por su derivación (sección 2.7)
- Teorema de normalización de derivaciones, enunciado; derivación sin rodeos (sección 2.7)
- Consistencia: $\bot$ no es demostrable (sección 2.7)
