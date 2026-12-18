Archivo de trabajo; no forma parte del libro.

# Revisión del capítulo 2 (`02-deduccion-natural.md`, `F-soluciones-02.md`)

Revisión independiente contra `REGISTRO.md`, el capítulo 1 y el prefacio. El capítulo no tiene código. Los números de línea son de `02-deduccion-natural.md` salvo que se indique otro archivo.

Balance: ninguna incidencia grave, 1 media y 10 leves. Todas las derivaciones del capítulo y de las soluciones son correctas, y todas las afirmaciones «derivable / no derivable» son ciertas.

## Regla de exposición

No hay violaciones graves ni medias. Las filas que el registro atribuye al capítulo 2 (de «interpretación BHK» a «consistencia (mínimo)») están todas explicadas en la sección que indican. La única salvedad es terminológica: «árbol de derivación» solo aparece literalmente en la lista final (línea 694); el texto dice «un árbol» en la definición de la línea 137, que basta.

Menciones adelantadas señaladas en el texto, aceptables:

- $\lnot A$ en la tabla BHK (línea 59), con el aviso de la línea 69 («la sección 2.5 no dará reglas propias a la negación»).
- «Once reglas» en la motivación (línea 42) y «separará al final del capítulo esta lógica de la de las tablas de verdad» (línea 65): anuncios.
- «Método», remitido al capítulo 3 (línea 71); reglas de tipado, capítulo 3 (línea 341); programas de los ejemplos, capítulo 4 (líneas 199 y 345); Lean, capítulo 14 (línea 345); «ejecutar», capítulos 3 y 4 (línea 566); intuicionista frente a clásica, capítulo 5 (líneas 321 y 492).
- $\Delta$ en las soluciones, presentado en la frase que lo usa.

Referencias cruzadas comprobadas abriendo el destino, todas correctas: 1.3 (lectura de `swap`, tautología, diccionario), 1.4 (varios habitantes, conversa, proposición «firma habitada ⇒ tautología», anuncio de «$A$ o no $A$»), 1.5 (trampas), nota histórica de 1.6 (BHK, Gentzen, Howard), ejercicio 1.4 (`apply`, `pair_with`), ejercicio 1.6 (tabla de ocho filas), `first` (1.3), y las internas a 2.1, 2.2, 2.3, 2.5, 2.6 y 2.7. Las remisiones hacia delante se cumplen: 3.1 explica `curry`/`uncurry`, 4 retoma el ejemplo de `swap` con rodeo, 5.4 demuestra que $\lnot\lnot p \to p$ no es derivable y 14 escribe los ejemplos en Lean.

**E1. Líneas 7 y 365; «antecedente» en 165, 173, 365 y 407 (leve).**
«qué cuenta como prueba de una fórmula que la tiene como conectiva principal»; «Mira la conectiva principal de la fórmula que quieres derivar».
«Conectiva principal» no se define en ningún sitio (ni en el capítulo 1, ni en el prefacio, ni en el registro como concepto propio), y el método de búsqueda de 2.6 depende de saber identificarla. Tampoco se definen «antecedente» y «consecuente» (este último solo en las soluciones). Un lector que conozca las tablas de verdad probablemente los conoce, pero el libro no lo asume de forma explícita.
Corrección propuesta: añadir tras las convenciones de paréntesis (después de la línea 95): «La *conectiva principal* de una fórmula es la última que se aplica al construirla: la de $A \land B \to B \land A$ es la flecha. En una implicación $A \to B$, $A$ es el *antecedente* y $B$ el *consecuente*». Y añadir el término a la fila «fórmula» del registro.

**E2. Línea 578 (leve).**
«Pero una derivación es finita. Contradicción. ∎»
El símbolo ∎ es la primera vez que aparece en el libro y no se explica (el prefacio describe las cajas, no este signo). Los capítulos 3, 4 y 5 lo usan después.
Corrección propuesta: añadir tras la demostración, o en la lista de convenciones del prefacio: «El cuadrado ∎ marca el final de una demostración».

**E3. Líneas 81–89 (leve).**
«La negación liga más fuerte que todo lo demás».
La definición de fórmula que precede (líneas 81–85) no incluye $\lnot$, y la abreviatura se define en 2.5. El anuncio de la línea 69 lo cubre, pero la definición formal y la convención de precedencia quedan en contradicción aparente: se da la precedencia de un símbolo que, según la definición inmediatamente anterior, no forma fórmulas.
Corrección propuesta: añadir a la línea 87 o a la 89: «La negación no figura en la definición porque, como se anunció en 2.1, $\lnot A$ será una abreviatura (sección 2.5); adelantamos aquí solo cómo se lee».

## Afirmaciones técnicas dudosas

**Qué se ha comprobado, regla por regla.** Árboles: «4 es par» (111), $A \to A$ (181), `modus_ponens` (195), $A \land B \vdash A$ (237), `absurd` (292), `swap` (375), `compose` (447). Listas: `modus_ponens` (205), $A \lor A \to A$ (257), no contradicción (306), `swap` (379), `or_swap` (393, incluidos los subíndices de $\lor\text{I}$), `curry` (411), `uncurry` (424), `compose` (451), el fragmento de 2.7 (504) y las tres derivaciones del ejemplo completo (533, 547, 558). En todas, cada paso es una instancia correcta de la regla citada, con el contexto correcto y las hipótesis descargadas donde corresponde. `contrapositive` como `compose` con $C := \bot$ es correcto.

Las fórmulas LaTeX de las once reglas (líneas 145–282 y la tabla de 327–335) coinciden entre sí y con la prosa. Son once: (Hip), dos de $\to$, tres de $\land$, tres de $\lor$, ($\top\text{I}$), ($\bot\text{E}$).

Afirmaciones de derivabilidad, todas ciertas: $\vdash p \lor \lnot p$ no derivable para una letra (488, 586); $\top \lor \lnot\top$ derivable (494); $\lnot(A \lor \lnot A)$ no demostrable (495); la conversa no derivable para letras distintas (482); paso de $\lnot\lnot A$ a $A$ fuera del sistema (319; se demuestra en 5.4); la clásica se obtiene añadiendo el tercero excluido (496). El capítulo no menciona la ley de Peirce ni la propiedad de la subfórmula; de De Morgan solo aparece $\lnot(A \lor B) \to \lnot A \land \lnot B$ (ejercicio 2.5), que es derivable.

Normalización y consistencia: está claro qué se enuncia y qué se demuestra. El teorema de normalización se da «sin demostración»; la proposición «una derivación sin rodeos de $\vdash A$ termina en una introducción» está demostrada, y la demostración es correcta **con la definición de rodeo del capítulo** (solo introducción seguida de eliminación, sin conversiones permutativas): el argumento sube por las premisas principales, que conservan el contexto vacío, y no necesita más. La consistencia y la no derivabilidad de $p \lor \lnot p$ se siguen correctamente de ahí y de la corrección. El debilitamiento (223) está bien justificado, también cuando la hipótesis añadida coincide con una que se descarga.

**T1. Línea 527 (media; comprobado con un contraejemplo).**
«En la derivación de $\Gamma, A \vdash B$ se borra $A$ de todos los contextos. Las barras siguen siendo correctas salvo los usos de (Hip) que concluían $A$».
La segunda frase es falsa en dos situaciones, porque los contextos son conjuntos:

- Si dentro de la derivación hay una regla que descarga la propia $A$. Ejemplo, con $\Gamma$ vacío y $A := \top$: la derivación de $\top \vdash \top \to \top$ es (Hip) $\top \vdash \top$ seguida de ($\to\text{I}$), instancia correcta con $\Gamma' = \top$ porque $\Gamma', \top$ es el mismo contexto. Al borrar $\top$ de todos los contextos queda «de $\vdash \top$ se concluye $\vdash \top \to \top$ por ($\to\text{I}$)», que no es una instancia de la regla: la premisa debería ser $\top \vdash \top$. Esa barra no es un uso de (Hip) y ha dejado de ser correcta. Lo mismo ocurre con una ($\lor\text{E}$) uno de cuyos casos sea $A$.
- Si $A$ ya está en $\Gamma$: borrar $A$ la quita también de $\Gamma$ y cambia el juicio final.

La proposición es cierta; lo incorrecto es la descripción de la operación. El texto la presenta como «idea de la demostración», y en los ejemplos del capítulo y del ejercicio 2.7 estos casos no se dan, pero la frase afirma un invariante que no se cumple.
Corrección propuesta: «La idea de la demostración es una operación de cortar y pegar. Si $A$ ya está en $\Gamma$ no hay nada que hacer. Si no, en la derivación de $\Gamma, A \vdash B$ se borra $A$ de todos los contextos, salvo en las partes que quedan por encima de una regla que descarga precisamente $A$, que se dejan como están. Las barras siguen siendo correctas salvo los usos de (Hip) que concluían $A$, que se han quedado sin justificación; en cada uno se injerta la derivación de $\Gamma \vdash A$, con las hipótesis de más que haga falta, cosa que el debilitamiento permite».

**T2. Línea 495 (leve).**
«Tampoco $\lnot(A \lor \lnot A)$ es demostrable. El sistema, sencillamente, no se pronuncia.»
La primera frase es cierta pero no se justifica, y la justificación es de una línea con lo que el capítulo ya tiene: $\lnot(A \lor \lnot A)$ es falsa en todas las filas, luego no es tautología y la corrección la descarta. La segunda frase dice demasiado: el sistema sí se pronuncia, porque $\lnot\lnot(A \lor \lnot A)$ es derivable con las once reglas (con $\Gamma$ igual a $\lnot(A \lor \lnot A)$: $\Gamma, A \vdash A$; ($\lor\text{I}_1$); ($\to\text{E}$) da $\Gamma, A \vdash \bot$; ($\to\text{I}$) da $\Gamma \vdash \lnot A$; ($\lor\text{I}_2$); ($\to\text{E}$) da $\Gamma \vdash \bot$; ($\to\text{I}$)). Es decir, demuestra que el tercero excluido no se puede refutar.
Corrección propuesta: «Tampoco $\lnot(A \lor \lnot A)$ es demostrable: no es una tautología, y la proposición de corrección la descarta. El sistema no afirma el tercero excluido, pero tampoco lo niega». El capítulo 5 deriva $\lnot\lnot(A \lor \lnot A)$ en la sección 5.3 (y su línea 123 ya matiza esta frase); puede añadirse aquí la remisión.

**T3. Líneas 572–574 (leve).**
«Lo demostró Dag Prawitz en 1965. No es evidente, precisamente porque eliminar un rodeo puede crear otros; lo que hay que probar es que el proceso se acaba.»
El teorema enunciado es la normalización débil («se puede transformar»): existe un orden de eliminación que termina. La frase siguiente sugiere la fuerte (termina en cualquier orden), que es lo que el capítulo 3 enuncia para los términos (línea 591 de `03-calculo-lambda.md`) y que para las derivaciones es posterior a 1965. Además, la noción de derivación normal de Prawitz incluye, para $\lor$ y $\bot$, más transformaciones que los rodeos de este capítulo; la versión del capítulo es cierta y es la que se usa, pero no es literalmente el teorema de 1965.
Corrección propuesta: «Lo demostró, en una forma algo más fuerte, Dag Prawitz en 1965. No es evidente, precisamente porque eliminar un rodeo puede crear otros; lo que hay que probar es que, eligiendo bien cuál se elimina en cada paso, el proceso se acaba».

**T4. Línea 578 (leve).**
«No en una introducción, porque sería una introducción seguida de la eliminación de la misma conectiva: un rodeo.»
Falta decir por qué es *la misma* conectiva; la definición de rodeo lo exige. La razón es que la forma de la premisa principal fija la regla: si la eliminación es ($\to\text{E}$), la premisa principal es una implicación, y la única introducción que concluye una implicación es ($\to\text{I}$); igual con $\land$ y $\lor$; y si es ($\bot\text{E}$), la premisa principal es $\bot$, que ninguna introducción concluye. El paso es correcto, pero es justo el que hace funcionar la demostración.
Corrección propuesta: sustituir la frase por «No en una introducción: la premisa principal tiene como conectiva principal la que se elimina, así que la introducción sería la de esa misma conectiva, y tendríamos un rodeo (si la conectiva es $\bot$, no hay introducción posible)».

## Ejercicios y soluciones

Los nueve enunciados son inequívocos y todo lo que se pide derivar es derivable intuicionistamente: 2.2 (1–3), 2.4 (1–3), 2.5 (1–3), 2.8 (1–2). Lo que se pide mostrar no demostrable no lo es: 2.6.2 (las dos fórmulas fallan con $A$ verdadera y $B$ falsa) y 2.9.3.

Soluciones comprobadas línea por línea, todas correctas: 2.1 (los seis veredictos); 2.2.1 (lista y árbol), 2.2.2, 2.2.3; 2.4.1, 2.4.2, 2.4.3; 2.5.1, 2.5.2, 2.5.3 (y la observación de que es 2.4.3 con $C := \bot$); 2.6.1 (los dos casos), 2.6.2, 2.6.3; 2.7 (las dos derivaciones del enunciado son correctas y contienen exactamente un rodeo cada una; las dos derivaciones resultantes son correctas y sin rodeos); 2.8.1, 2.8.2; 2.9.1, 2.9.2, 2.9.3. La solución 2.3 responde a lo que se pide.

**X1. `F-soluciones-02.md`, línea 230 (leve).**
«Así que tres negaciones equivalen a una, aunque dos no equivalgan a ninguna.»
La tabla solo deriva una dirección, $\lnot\lnot\lnot A \to \lnot A$. «Equivalen» (definido en 2.6 como implicación en los dos sentidos) necesita también $\lnot A \to \lnot\lnot\lnot A$, que no se menciona; es el apartado 2 del ejercicio 2.5 con $\lnot A$ en el lugar de $A$. La segunda mitad de la frase (que $\lnot\lnot A \to A$ no es derivable) no se demuestra en este capítulo: es la sección 5.4.
Corrección propuesta: «La implicación contraria, $\lnot A \to \lnot\lnot\lnot A$, es el apartado 2 del ejercicio 2.5 con $\lnot A$ en el lugar de $A$. Así que tres negaciones equivalen a una. Dos, en cambio, no equivalen a ninguna: $\lnot\lnot A \to A$ no es derivable, como demostrará el capítulo 5».

## Otros

**O1. Línea 387 (leve).** «Son las líneas 1 a 5, en el mismo orden.» La lectura de la sección 1.3 tiene tres frases y saca primero $A$ y luego $B$; la lista tiene cinco líneas y saca primero $B$ (línea 2) y luego $A$ (línea 3). Propuesta: «Son las líneas 1 a 4, casi en el mismo orden; la línea 5 es el “supongamos” del principio, ya descargado».

**O2. Línea 523 (leve).** «El tercer caso es el más importante y descansa en una propiedad general». El segundo caso (disyunción) usa la misma propiedad: «la rama del caso $A$, alimentada con la prueba de $A$» es una sustitución, y así la aplica la solución del ejercicio 2.7. Propuesta: «El tercer caso es el más importante. Descansa, como el segundo, en una propiedad general».

**O3. Línea 213 (leve).** «Cada línea de la lista es un nudo del árbol». El término habitual, y el que un programador espera, es «nodo».
