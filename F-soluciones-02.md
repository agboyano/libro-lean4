# Soluciones del capítulo 2

Soluciones de los ejercicios de [Lógica proposicional como reglas: deducción natural](02-deduccion-natural.md). Este capítulo no tiene archivos de código.

Una derivación no suele ser única: si la tuya es distinta, compruébala línea por línea, como se explica en la sección 2.3. Lo que importa es que cada línea sea un uso correcto de la regla que cita.

## Ejercicio 2.1

1. **Correcto.** Es ($\to\text{I}$), con $\Gamma$ igual a $A$: la hipótesis $B$ se descarga y pasa a ser el antecedente.
2. **Incorrecto.** De $A \vdash B$, la regla ($\to\text{I}$) da $\vdash A \to B$, con la hipótesis descargada como antecedente. Lo que se ha escrito es la implicación conversa.
3. **Incorrecto.** (Hip) exige que la fórmula que se concluye sea una de las hipótesis del contexto, y la única hipótesis es $A \land B$. El juicio es derivable, pero en dos pasos: $A \land B \vdash A \land B$ por (Hip) y después ($\land\text{E}_1$).
4. **Incorrecto.** No hay ninguna regla que extraiga un lado de una disyunción. Una prueba de $A \lor B$ puede ser una prueba de $B$, y de ella no sale una de $A$. La única eliminación es ($\lor\text{E}$).
5. **Correcto.** Es ($\bot\text{E}$): de lo falso se concluye cualquier fórmula, y $A \land \lnot A$ es una fórmula como otra cualquiera.
6. **Incorrecto.** Se parece a ($\to\text{E}$), pero esta pide $\Gamma \vdash A$ y concluye $\Gamma \vdash B$, no al revés. El paso propuesto es la falacia de la conversa convertida en regla; se la conoce como «afirmación del consecuente».

## Ejercicio 2.2

**1.** $\vdash A \to B \to A$

| N.º | Juicio | Justificación |
|---|---|---|
| 1 | $A,\ B \vdash A$ | Hip |
| 2 | $A \vdash B \to A$ | $\to\text{I}$, de 1 |
| 3 | $\vdash A \to B \to A$ | $\to\text{I}$, de 2 |

El árbol:

$$\dfrac{\dfrac{\dfrac{}{A,\ B \vdash A}\ (\text{Hip})}{A \vdash B \to A}\ (\to\text{I})}{\vdash A \to B \to A}\ (\to\text{I})$$

La hipótesis $B$ se descarga sin haberse usado. Está permitido: ($\to\text{I}$) no exige que la hipótesis descargada intervenga en la derivación.

**2.** $\vdash A \land B \to A \lor B$

| N.º | Juicio | Justificación |
|---|---|---|
| 1 | $A \land B \vdash A \land B$ | Hip |
| 2 | $A \land B \vdash A$ | $\land\text{E}_1$, de 1 |
| 3 | $A \land B \vdash A \lor B$ | $\lor\text{I}_1$, de 2 |
| 4 | $\vdash A \land B \to A \lor B$ | $\to\text{I}$, de 3 |

Hay otra derivación igual de buena, que extrae $B$ con ($\land\text{E}_2$) y prueba el lado derecho con ($\lor\text{I}_2$).

**3.** $\vdash A \to A \land A$

| N.º | Juicio | Justificación |
|---|---|---|
| 1 | $A \vdash A$ | Hip |
| 2 | $A \vdash A \land A$ | $\land\text{I}$, de 1 y 1 |
| 3 | $\vdash A \to A \land A$ | $\to\text{I}$, de 2 |

La línea 1 sirve como las dos premisas de ($\land\text{I}$): una hipótesis se puede usar tantas veces como haga falta.

## Ejercicio 2.3

1. Una prueba de $A \land B \to B \land A$ es un método que recibe una prueba de $A \land B$, es decir, una prueba de $A$ junto con una de $B$, y entrega una prueba de $B \land A$, es decir, una prueba de $B$ junto con una de $A$. El método separa las dos que recibe y las entrega en el otro orden.
2. Una prueba de $A \to B \to A$ es un método que recibe una prueba de $A$ y entrega una prueba de $B \to A$. Lo que entrega es, a su vez, un método: uno que recibe una prueba de $B$ y entrega una de $A$. Ese segundo método ignora lo que recibe y entrega la prueba de $A$ que el primero había recibido y guardado.
3. Una prueba de $\lnot (A \land \lnot A)$ es un método que recibe una prueba de $A \land \lnot A$ y entrega una prueba de $\bot$. Lo que recibe es una prueba de $A$ junto con una prueba de $\lnot A$; esta última es un método que convierte pruebas de $A$ en pruebas de $\bot$. Basta darle a ese método la prueba de $A$ que venía con él.

Para la conversa haría falta un método que reciba un método $f$ (de pruebas de $A$ en pruebas de $B$) y entregue otro método, de pruebas de $B$ en pruebas de $A$. Este último recibiría una prueba de $B$ y tendría que entregar una de $A$. Pero lo único que hay disponible es la prueba de $B$ y el método $f$, que *consume* pruebas de $A$ en lugar de producirlas. No hay de dónde sacar una prueba de $A$. Es el mismo atasco que encontramos al intentar programar `converse` en la sección 1.4.

## Ejercicio 2.4

**1.** Sea $\Gamma$ el contexto formado por $(A \land B) \land C$.

| N.º | Juicio | Justificación |
|---|---|---|
| 1 | $\Gamma \vdash (A \land B) \land C$ | Hip |
| 2 | $\Gamma \vdash A \land B$ | $\land\text{E}_1$, de 1 |
| 3 | $\Gamma \vdash A$ | $\land\text{E}_1$, de 2 |
| 4 | $\Gamma \vdash B$ | $\land\text{E}_2$, de 2 |
| 5 | $\Gamma \vdash C$ | $\land\text{E}_2$, de 1 |
| 6 | $\Gamma \vdash B \land C$ | $\land\text{I}$, de 4 y 5 |
| 7 | $\Gamma \vdash A \land (B \land C)$ | $\land\text{I}$, de 3 y 6 |
| 8 | $\vdash (A \land B) \land C \to A \land (B \land C)$ | $\to\text{I}$, de 7 |

**2.** Sea $\Delta$ el contexto formado por $(A \to B) \land (A \to C)$, y $\Gamma$ el contexto $\Delta, A$.

| N.º | Juicio | Justificación |
|---|---|---|
| 1 | $\Gamma \vdash (A \to B) \land (A \to C)$ | Hip |
| 2 | $\Gamma \vdash A \to B$ | $\land\text{E}_1$, de 1 |
| 3 | $\Gamma \vdash A$ | Hip |
| 4 | $\Gamma \vdash B$ | $\to\text{E}$, de 2 y 3 |
| 5 | $\Gamma \vdash A \to C$ | $\land\text{E}_2$, de 1 |
| 6 | $\Gamma \vdash C$ | $\to\text{E}$, de 5 y 3 |
| 7 | $\Gamma \vdash B \land C$ | $\land\text{I}$, de 4 y 6 |
| 8 | $\Delta \vdash A \to B \land C$ | $\to\text{I}$, de 7 |
| 9 | $\vdash (A \to B) \land (A \to C) \to (A \to B \land C)$ | $\to\text{I}$, de 8 |

Es el enunciado de la función `pair_with` del ejercicio 1.4.

**3.** Sea $\Delta$ el contexto formado por $A \lor B \to C$.

| N.º | Juicio | Justificación |
|---|---|---|
| 1 | $\Delta,\ A \vdash A$ | Hip |
| 2 | $\Delta,\ A \vdash A \lor B$ | $\lor\text{I}_1$, de 1 |
| 3 | $\Delta,\ A \vdash A \lor B \to C$ | Hip |
| 4 | $\Delta,\ A \vdash C$ | $\to\text{E}$, de 3 y 2 |
| 5 | $\Delta \vdash A \to C$ | $\to\text{I}$, de 4 |
| 6 | $\Delta,\ B \vdash B$ | Hip |
| 7 | $\Delta,\ B \vdash A \lor B$ | $\lor\text{I}_2$, de 6 |
| 8 | $\Delta,\ B \vdash A \lor B \to C$ | Hip |
| 9 | $\Delta,\ B \vdash C$ | $\to\text{E}$, de 8 y 7 |
| 10 | $\Delta \vdash B \to C$ | $\to\text{I}$, de 9 |
| 11 | $\Delta \vdash (A \to C) \land (B \to C)$ | $\land\text{I}$, de 5 y 10 |
| 12 | $\vdash (A \lor B \to C) \to (A \to C) \land (B \to C)$ | $\to\text{I}$, de 11 |

Aquí la disyunción está en el antecedente de una hipótesis, no es una hipótesis. Por eso no se usa ($\lor\text{E}$), sino las dos introducciones: para usar $A \lor B \to C$ hay que *probar* $A \lor B$.

## Ejercicio 2.5

**1.** Sea $\Gamma$ el contexto $\lnot A,\ A$.

| N.º | Juicio | Justificación |
|---|---|---|
| 1 | $\Gamma \vdash \lnot A$ | Hip |
| 2 | $\Gamma \vdash A$ | Hip |
| 3 | $\Gamma \vdash \bot$ | $\to\text{E}$, de 1 y 2 |
| 4 | $\Gamma \vdash B$ | $\bot\text{E}$, de 3 |
| 5 | $\lnot A \vdash A \to B$ | $\to\text{I}$, de 4 |
| 6 | $\vdash \lnot A \to A \to B$ | $\to\text{I}$, de 5 |

De dos hipótesis contradictorias se sigue cualquier $B$: es el uso típico de ($\bot\text{E}$).

**2.** Sea $\Gamma$ el contexto $A,\ \lnot A$.

| N.º | Juicio | Justificación |
|---|---|---|
| 1 | $\Gamma \vdash \lnot A$ | Hip |
| 2 | $\Gamma \vdash A$ | Hip |
| 3 | $\Gamma \vdash \bot$ | $\to\text{E}$, de 1 y 2 |
| 4 | $A \vdash \lnot\lnot A$ | $\to\text{I}$, de 3 |
| 5 | $\vdash A \to \lnot\lnot A$ | $\to\text{I}$, de 4 |

En la línea 4 se descarga $\lnot A$, y la fórmula que resulta, $\lnot A \to \bot$, es $\lnot\lnot A$. Recuerda la advertencia de la sección 2.5: la implicación en sentido contrario, $\lnot\lnot A \to A$, no se obtiene así.

**3.** Sea $\Delta$ el contexto formado por $\lnot (A \lor B)$.

| N.º | Juicio | Justificación |
|---|---|---|
| 1 | $\Delta,\ A \vdash A$ | Hip |
| 2 | $\Delta,\ A \vdash A \lor B$ | $\lor\text{I}_1$, de 1 |
| 3 | $\Delta,\ A \vdash \lnot (A \lor B)$ | Hip |
| 4 | $\Delta,\ A \vdash \bot$ | $\to\text{E}$, de 3 y 2 |
| 5 | $\Delta \vdash \lnot A$ | $\to\text{I}$, de 4 |
| 6 | $\Delta,\ B \vdash B$ | Hip |
| 7 | $\Delta,\ B \vdash A \lor B$ | $\lor\text{I}_2$, de 6 |
| 8 | $\Delta,\ B \vdash \lnot (A \lor B)$ | Hip |
| 9 | $\Delta,\ B \vdash \bot$ | $\to\text{E}$, de 8 y 7 |
| 10 | $\Delta \vdash \lnot B$ | $\to\text{I}$, de 9 |
| 11 | $\Delta \vdash \lnot A \land \lnot B$ | $\land\text{I}$, de 5 y 10 |
| 12 | $\vdash \lnot (A \lor B) \to \lnot A \land \lnot B$ | $\to\text{I}$, de 11 |

Este es el que sale gratis. Al desplegar las negaciones, el enunciado es $(A \lor B \to \bot) \to (A \to \bot) \land (B \to \bot)$: el apartado 3 del ejercicio 2.4 con $\bot$ en el lugar de $C$. La tabla anterior es la de aquel apartado con ese cambio.

## Ejercicio 2.6

**1.** Para ($\to\text{I}$). Supongamos que en toda fila en la que las hipótesis de $\Gamma, A$ son verdaderas, $B$ lo es. Tomemos una fila en la que las hipótesis de $\Gamma$ son verdaderas. Si en esa fila $A$ es falsa, $A \to B$ es verdadera por tener el antecedente falso. Si $A$ es verdadera, entonces todas las hipótesis de $\Gamma, A$ lo son, luego $B$ es verdadera y también $A \to B$.

Para ($\lor\text{E}$). Supongamos la propiedad para las tres premisas y tomemos una fila en la que las hipótesis de $\Gamma$ son verdaderas. Por la primera premisa, $A \lor B$ es verdadera en esa fila, así que lo es $A$ o lo es $B$. Si lo es $A$, todas las hipótesis de $\Gamma, A$ son verdaderas y, por la segunda premisa, $C$ es verdadera. Si lo es $B$, se razona igual con la tercera premisa. En ambos casos $C$ es verdadera.

**2.** Basta una fila que haga falsa cada fórmula.

- $A \lor B \to A \land B$: con $A$ verdadera y $B$ falsa, el antecedente es verdadero y el consecuente falso.
- $\lnot (A \land B) \to \lnot A$: con $A$ verdadera y $B$ falsa, $A \land B$ es falsa, luego $\lnot (A \land B)$ es verdadera, mientras que $\lnot A$ es falsa.

Ninguna es una tautología, así que, por la proposición de corrección, ninguna es demostrable.

**3.** Porque $A \lor \lnot A$ sí es una tautología: no hay ninguna fila que la haga falsa. La proposición de corrección solo permite descartar lo que no es tautología. Para $A \lor \lnot A$ hace falta un argumento que hable de las derivaciones, como el de la sección 2.7.

## Ejercicio 2.7

**Primera derivación.** El rodeo es de implicación: la línea 3 introduce $A \to A \lor B$ y la línea 6 la elimina, con la línea 3 como premisa principal. Para quitarlo se toma la derivación de la premisa de ($\to\text{I}$), que son las líneas 1 y 2, se borra de sus contextos la hipótesis $A$ y, donde se usaba (la línea 1), se pone la derivación de $\Gamma \vdash A$, que son las líneas 4 y 5:

| N.º | Juicio | Justificación |
|---|---|---|
| 1 | $\Gamma \vdash A \land C$ | Hip |
| 2 | $\Gamma \vdash A$ | $\land\text{E}_1$, de 1 |
| 3 | $\Gamma \vdash A \lor B$ | $\lor\text{I}_1$, de 2 |

**Segunda derivación.** El rodeo es de disyunción: la línea 3 introduce $A \lor B$ con ($\lor\text{I}_1$) y la línea 8 la elimina. Como se introdujo por el lado izquierdo, se conserva la rama del caso $A$ (líneas 4 y 5), sustituyendo en ella la hipótesis $A$ por su derivación (líneas 1 y 2), y se descarta la rama del caso $B$ (líneas 6 y 7):

| N.º | Juicio | Justificación |
|---|---|---|
| 1 | $\Gamma \vdash A \land C$ | Hip |
| 2 | $\Gamma \vdash A$ | $\land\text{E}_1$, de 1 |
| 3 | $\Gamma \vdash B \lor A$ | $\lor\text{I}_2$, de 2 |

En los dos casos la derivación resultante es más corta y concluye el mismo juicio. La segunda derivación original era, en el fondo, «aplicar `or_swap` a una disyunción de la que ya se sabía qué lado se cumple».

## Ejercicio 2.8

**1.** Sea $\Gamma$ el contexto formado por $A \land (B \lor C)$.

| N.º | Juicio | Justificación |
|---|---|---|
| 1 | $\Gamma \vdash A \land (B \lor C)$ | Hip |
| 2 | $\Gamma \vdash B \lor C$ | $\land\text{E}_2$, de 1 |
| 3 | $\Gamma,\ B \vdash A \land (B \lor C)$ | Hip |
| 4 | $\Gamma,\ B \vdash A$ | $\land\text{E}_1$, de 3 |
| 5 | $\Gamma,\ B \vdash B$ | Hip |
| 6 | $\Gamma,\ B \vdash A \land B$ | $\land\text{I}$, de 4 y 5 |
| 7 | $\Gamma,\ B \vdash (A \land B) \lor (A \land C)$ | $\lor\text{I}_1$, de 6 |
| 8 | $\Gamma,\ C \vdash A \land (B \lor C)$ | Hip |
| 9 | $\Gamma,\ C \vdash A$ | $\land\text{E}_1$, de 8 |
| 10 | $\Gamma,\ C \vdash C$ | Hip |
| 11 | $\Gamma,\ C \vdash A \land C$ | $\land\text{I}$, de 9 y 10 |
| 12 | $\Gamma,\ C \vdash (A \land B) \lor (A \land C)$ | $\lor\text{I}_2$, de 11 |
| 13 | $\Gamma \vdash (A \land B) \lor (A \land C)$ | $\lor\text{E}$, de 2, 7 y 12 |
| 14 | $\vdash A \land (B \lor C) \to (A \land B) \lor (A \land C)$ | $\to\text{I}$, de 13 |

Dentro de cada caso hay que volver a extraer $A$ de la hipótesis (líneas 4 y 9), porque el contexto ha cambiado: una línea derivada con el contexto $\Gamma$ no puede citarse como premisa de una regla que pide el contexto $\Gamma, B$. El debilitamiento garantiza que no se pierde nada; en una lista estricta, simplemente, hay que repetir el paso.

**2.** Sea $\Gamma$ el contexto $\lnot\lnot\lnot A,\ A$.

| N.º | Juicio | Justificación |
|---|---|---|
| 1 | $\Gamma,\ \lnot A \vdash \lnot A$ | Hip |
| 2 | $\Gamma,\ \lnot A \vdash A$ | Hip |
| 3 | $\Gamma,\ \lnot A \vdash \bot$ | $\to\text{E}$, de 1 y 2 |
| 4 | $\Gamma \vdash \lnot\lnot A$ | $\to\text{I}$, de 3 |
| 5 | $\Gamma \vdash \lnot\lnot\lnot A$ | Hip |
| 6 | $\Gamma \vdash \bot$ | $\to\text{E}$, de 5 y 4 |
| 7 | $\lnot\lnot\lnot A \vdash \lnot A$ | $\to\text{I}$, de 6 |
| 8 | $\vdash \lnot\lnot\lnot A \to \lnot A$ | $\to\text{I}$, de 7 |

Las líneas 1 a 4 son la derivación de $A \to \lnot\lnot A$ del ejercicio 2.5, metida dentro de un contexto mayor. En la línea 6, $\lnot\lnot\lnot A$ se lee como $\lnot\lnot A \to \bot$ y se le aporta la prueba de $\lnot\lnot A$ de la línea 4.

La implicación contraria, $\lnot A \to \lnot\lnot\lnot A$, es el apartado 2 del ejercicio 2.5 con $\lnot A$ en el lugar de $A$. Así que tres negaciones equivalen a una. Dos, en cambio, no equivalen a ninguna: $\lnot\lnot A \to A$ no es derivable, como demostrará el capítulo 5.

## Ejercicio 2.9

**1.** Supongamos que $\vdash A \lor B$ es derivable. Por el teorema de normalización tiene una derivación sin rodeos. Por la proposición de la sección 2.7, esa derivación termina en una regla de introducción. Las reglas de introducción cuya conclusión puede ser una disyunción son solo ($\lor\text{I}_1$) y ($\lor\text{I}_2$): la conclusión de ($\to\text{I}$) es una implicación; la de ($\land\text{I}$), una conjunción; la de ($\top\text{I}$) es $\top$. Si la última regla es ($\lor\text{I}_1$), su premisa es $\vdash A$, y la parte de la derivación que queda por encima es una derivación de $\vdash A$. Si es ($\lor\text{I}_2$), lo mismo con $\vdash B$.

**2.** El juicio $A \lor B \vdash A \lor B$ es derivable por (Hip). Pero, si $A$ y $B$ son letras proposicionales distintas, ni $A \lor B \vdash A$ ni $A \lor B \vdash B$ son derivables: la fila en la que $A$ es falsa y $B$ verdadera hace verdadera la hipótesis y falsa $A$, y la fila contraria hace lo propio con $B$; la proposición de corrección los descarta. Con hipótesis, una derivación sin rodeos puede terminar en (Hip) o en una eliminación, y el argumento del apartado 1 no se aplica.

**3.** Es una tautología: para que $p \to q$ fuera falsa haría falta $p$ verdadera y $q$ falsa, y en esa fila $q \to p$ es verdadera por tener el antecedente falso. Luego en toda fila alguna de las dos implicaciones es verdadera.

No es demostrable: si $\vdash (p \to q) \lor (q \to p)$ fuera derivable, por el apartado 1 lo sería $\vdash p \to q$ o lo sería $\vdash q \to p$. Pero ninguna de las dos es una tautología ($p \to q$ falla con $p$ verdadera y $q$ falsa, y $q \to p$ con los valores cambiados), así que, por la proposición de corrección, ninguna es demostrable.

Es otra tautología clásica sin derivación, y por la misma razón que el tercero excluido: afirma que se da una de dos cosas sin poder decir cuál.

## Ejercicio 2.10

**1.** Sea $\Gamma \vdash A \to B$ derivable. Por debilitamiento lo es $\Gamma, A \vdash A \to B$. Por (Hip), $\Gamma, A \vdash A$. Con ($\to\text{E}$) sobre los dos, $\Gamma, A \vdash B$.

Leído al revés: quien busca una derivación de $\Gamma \vdash A \to B$ y pasa a buscar una de $\Gamma, A \vdash B$ no ha perdido nada, porque la segunda existe siempre que exista la primera.

**2.** Si $\Gamma \vdash A \land B$ es derivable, ($\land\text{E}_1$) da $\Gamma \vdash A$ y ($\land\text{E}_2$) da $\Gamma \vdash B$.

Para los casos basta el debilitamiento: si $\Gamma \vdash C$ es derivable, lo son $\Gamma, A \vdash C$ y $\Gamma, B \vdash C$. El paso no pierde nada y puede ganar mucho, porque los dos juicios nuevos tienen una hipótesis más que el de partida. (La premisa principal de ($\lor\text{E}$), $\Gamma \vdash A \lor B$, sale por (Hip).)

**3.** En los tres, el juicio de partida es derivable por (Hip), y el que queda se descarta con la proposición de corrección de la sección 2.6.

- ($\lor\text{I}_1$). De $A \lor B \vdash A \lor B$ deja $A \lor B \vdash A$. En la fila con $A$ falsa y $B$ verdadera, la hipótesis es verdadera y $A$ no. Es el apartado 2 del ejercicio 2.9.
- ($\to\text{E}$). De $A \to B,\ B \vdash B$, usando hacia atrás la implicación $A \to B$, deja $A \to B,\ B \vdash A$. La misma fila hace verdaderas las dos hipótesis y falsa $A$.
- ($\bot\text{E}$). De $A \vdash A$ deja $A \vdash \bot$. En la fila con $A$ verdadera, la hipótesis es verdadera y $\bot$ no lo es nunca.

En los tres casos había una derivación de una línea, y la decisión la ha puesto fuera de alcance. Eso no quiere decir que esos pasos sean malos, porque casi todas las derivaciones interesantes necesitan alguno. Quiere decir que son los que hay que estar dispuesto a deshacer.
