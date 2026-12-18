Archivo de trabajo; no forma parte del libro.

# Revisión independiente del capítulo 5

Archivos revisados: `05-intuicionista-y-clasica.md` (801 líneas), `F-soluciones-05.md` (277 líneas), `codigo/cap05.py`, `cap05.ts`, `cap05_ejercicios.*`, `cap05_soluciones.*`. Contraste con `REGISTRO.md` (filas 5.1–5.7 y «Conocimientos que se asumen») y con los capítulos 1–4.

Entorno de las comprobaciones: Python 3.14.10, mypy 2.3.1, pyright 1.1.414, tsc 6.0.2, Node 26.13.1. Copias de trabajo en `/tmp/claude-1000/s/497971668716/scratchpad/rev05/`; no se ha tocado ningún archivo del repositorio salvo este informe.

**Balance:** ningún hallazgo grave. 1 hallazgo medio (solución 5.4.3) y 11 leves. Las derivaciones, los términos de prueba, las cuatro conversiones entre principios, el corolario de no derivabilidad y todo el código son correctos.

## Regla de exposición

Comprobado: todos los términos técnicos del capítulo contra el registro y los capítulos 1–4 (esquema 2.2; letra proposicional 2.2; consistencia 2.7; propiedad de la disyunción ej. 2.9; término de prueba 4.1; testigo y tipos dependientes 4.2; `Either`, `Not`, `absurd`, `assert_never`, `contrapositive` 4.5; problema de la parada 4.6; núcleo y `Prop` 4.7; normalización fuerte 3.6; alias `type X[A] = …` 3/4; pacto 1.5). Las once filas que el registro atribuye al capítulo (5.1–5.7) están explicadas en la sección que dice. «Oráculo», «continuación», «operador de control», «call/cc», «decidible», «constructiva», «axioma», `divmod`, `readonly` en el constructor, conjetura de Goldbach, racional/irracional: todos se explican en el punto de uso.

Menciones hacia delante, todas señaladas como tales en el texto y por tanto aceptables: `Decidable` (l. 179, «se estudia en el capítulo 21»), `Classical.em`, «no computable» y los axiomas de Lean (l. 616–618, «el desarrollo, con código, es el capítulo 25»), Mathlib (l. 624, glosada como «la biblioteca matemática»), call/cc en los objetivos (l. 11).

Hallazgos:

1. **L. 258–270 y 330–340 (y `F-soluciones-05.md` l. 130–142; enunciado del ejercicio 5.4.2, l. 698).** «**La derivación**, con los términos anotados como en la sección 4.5» / columna «Juicio de tipado» con líneas como `$\Gamma,\ a : A \vdash \mathsf{in}_1\, a : A \lor \lnot A$` y `$k : \lnot(A \lor \lnot A)$`.
   Problema: no es «como en la sección 4.5». Allí (y en toda la sección 4.1) los juicios de tipado llevan *tipos* (`$s : A + B$`, `$n : A \to \mathbf{0}$`) y las fórmulas van en una columna aparte. Aquí aparece por primera vez la notación híbrida «término : fórmula» ($\lor$, $\lnot$, $\bot$ a la derecha de los dos puntos), bajo el rótulo «Juicio de tipado», sin una frase que la autorice. Es inofensiva tras el teorema de 4.1, pero es notación no presentada.
   Corrección propuesta: añadir tras «como en la sección 4.5»: «Desde ahora escribimos directamente la fórmula en el lugar del tipo ($A \lor B$ por $A + B$, $\bot$ por $\mathbf{0}$, $\lnot A$ por $A \to \mathbf{0}$): la tabla de la sección 4.2 dice que son lo mismo.»
   Severidad: leve. Comprobado a mano (búsqueda en el capítulo 4: ningún juicio de tipado con fórmulas).

2. **L. 449.** «la ley de De Morgan que faltaba, $\lnot(A \land B) \to \lnot A \lor \lnot B$».
   Problema: «que faltaba» remite a algo que el texto principal nunca anunció. Los capítulos 2 y 4 solo tratan la ley $\lnot(A \lor B) \leftrightarrow \lnot A \land \lnot B$ (ejercicios 2.5 y 4.4); que la otra tenga un sentido no demostrable solo se dice en la *solución* del ejercicio 4.4 (`F-soluciones-04.md`, l. 177), que el lector puede no haber leído.
   Corrección propuesta: «una ley de De Morgan que el ejercicio 4.4 no pedía, $\lnot(A \land B) \to \lnot A \lor \lnot B$ (su recíproca sí es demostrable)».
   Severidad: leve. Comprobado a mano.

3. **L. 98.** «**Teorema (Completitud de la lógica clásica; enunciado sin demostración).**»
   Problema: la palabra «completitud» no aparece en los capítulos 1–4 ni se glosa aquí; el párrafo siguiente habla de «la mitad “solo si”» y «la otra mitad» sin decir cuál de las dos lleva ese nombre. Reaparece como término en la l. 645 («completitud») y en la solución 5.1.
   Corrección propuesta: en la l. 100, «La otra mitad, que toda tautología tenga derivación, es la que se llama *completitud* (completeness) y la que el capítulo 2 no podía ofrecer».
   Severidad: leve. Comprobado a mano (búsqueda de «completitud» en 01–04: sin resultados).

## Afirmaciones técnicas dudosas

Comprobado paso a paso, a mano, contra las reglas de 2.5 y las de tipado de 3.4–3.5:

- Derivación de $\lnot\lnot(A \lor \lnot A)$ (l. 262–270): las nueve líneas, sus contextos, las reglas citadas y el término final son correctos; $k$ se usa en las líneas 1 y 7, como dice el texto.
- Derivación de `dne_from_em` (l. 334–340): correcta; ($\lor\text{E}$) cita bien 1, 2 y 6.
- Las cuatro conversiones (EM→DNE, DNE→EM, EM→Peirce, Peirce→DNE) y las dos de la solución 5.4: cada dirección es correcta y el ciclo EM(A) ⇒ Peirce(A,B), Peirce(A,⊥) ⇒ DNE(A), DNE(A∨¬A) ⇒ EM(A) no es circular. El teorema está bien enunciado «como esquema» y la advertencia de la l. 445 (no equivalen fórmula a fórmula) es correcta.
- Corolario (l. 439–441): correcto. La sustitución de $p$ por $p \lor \lnot p$, la proposición de 5.3 y la no derivabilidad de 2.7 encajan; el caso de Peirce con $q := \bot$ también.
- Proposición de la l. 292 (ningún caso del tercero excluido es refutable): correcta, por consistencia.
- Completitud clásica, Glivenko (1929, proposicional), tautologicidad de la ley de Peirce (l. 310): correctos.
- Ejemplo no constructivo ($\sqrt{2}^{\sqrt{2}}$) y su alternativa constructiva ($\sqrt{2}^{\log_2 9} = 3$): correctos.
- Definición de proposición decidible (l. 175): correcta y marcada como informal.
- Sección 5.5: descripción de call/cc, su tipo, el operador de Griffin con tipo $\lnot\lnot A \to A$, pérdida de la propiedad de la disyunción sin pérdida de consistencia: correctos y marcados como informales («de manera informal», «que no demostramos», advertencia de la l. 512).
- Sección 5.6: coherente con los capítulos 21 y 25 según el registro (tres axiomas, `Classical.em` como teorema, Diaconescu).
- Nota histórica: fechas y atribuciones correctas (Brouwer 1908, Heyting 1930, Kolmogórov 1925 y 1932, Glivenko 1929, Gödel–Gentzen 1933, Gentzen 1935, Church 1940, Prawitz 1965, Griffin 1990).
- Bibliografía, contrastada en la web con búsquedas genéricas: Wadler, «Propositions as Types», CACM 58(12):75–84, 2015 (diez páginas): correcto. Sørensen y Urzyczyn, *Lectures on the Curry-Howard Isomorphism*, Elsevier, 2006, vol. 149 de *Studies in Logic and the Foundations of Mathematics*, con un capítulo «Classical logic and control operators» y otro de tipos dependientes: correcto. Griffin, «A Formulae-as-Types Notion of Control», POPL 1990: correcto.
- Referencias cruzadas abiertas y verificadas: 1.1 («un tipo que no conozco», l. 136 del cap. 1), 2.1, 2.5 (advertencia sobre la reducción al absurdo), 2.6 (corrección; $\top \lor \lnot\top$; $\lnot(A \lor \lnot A)$ no demostrable; «clásica»), 2.7, ej. 2.5, 2.8, 2.9, 4.1, 4.2, 4.3 (fila «propiedad de la disyunción»), 4.5 (silogismo disyuntivo; `excluded_middle`, con los mismos mensajes de error), 4.6 (parada; `raise`; `lambda` y mypy), 4.7, ej. 4.2, 4.8. Todas existen y dicen lo que se les atribuye, salvo lo indicado abajo.
- Soluciones 5.1, 5.2, 5.3, 5.5 (apartados 1 y 2), 5.6, 5.7 y 5.8: correctas, incluidos los términos de prueba y la derivación de 5.4.2.

Hallazgos:

1. **`F-soluciones-05.md` l. 146, y enunciado del ejercicio 5.4.3 (capítulo, l. 699).** «No usa `absurd`, es decir, no usa la regla ($\bot\text{E}$). Las demás conversiones necesitan en algún momento sacar un valor de una contradicción; esta solo construye.» / «¿Qué tiene de particular `em_from_peirce` respecto de las otras conversiones? Fíjate en si usa `absurd`.»
   Problema: es falso para `em_from_dne`. Su cuerpo es `dne(not_not_excluded_middle)` (l. 371–372), y `not_not_excluded_middle` (l. 275–279, derivación de las l. 262–270) tampoco usa `absurd` ni ($\bot\text{E}$). De las seis conversiones, usan `absurd` cuatro (`dne_from_em`, `peirce_from_em`, `dne_from_peirce`, `peirce_from_dne`) y dos no. La pista del enunciado conduce, por tanto, a una respuesta que no distingue a `em_from_peirce`. Lo que sí la distingue es la segunda mitad de la solución, que es correcta (verificado a mano: con $B$ en lugar de $\bot$ el mismo término prueba $A \lor (A \to B)$).
   Corrección propuesta, solución: «No usa `absurd`, es decir, no usa la regla ($\bot\text{E}$). Entre las seis conversiones solo le ocurre lo mismo a `em_from_dne`; las otras cuatro necesitan sacar un valor de una contradicción. Y, a diferencia de `em_from_dne`, cuyo oráculo lleva $\bot$ en el enunciado, aquí $\bot$ no desempeña ningún papel especial: con cualquier fórmula $B$ en su lugar…». Enunciado: «3. ¿Cuáles de las seis conversiones usan `absurd`? ¿Qué pasa con `em_from_peirce` si se pone una fórmula cualquiera $B$ en el lugar de $\bot$?»
   Severidad: media. Comprobado a mano, leyendo el código de las seis funciones en `codigo/cap05.py` y `cap05_soluciones.py`.

2. **L. 131.** «Una demostración es *constructiva* (constructive) si no usa el tercero excluido ni ningún principio equivalente a él; en nuestro sistema, si es una derivación con las once reglas.»
   Problema: las dos mitades no definen lo mismo. Hay principios no derivables con las once reglas que *no* son equivalentes al tercero excluido, y el propio capítulo los maneja: el tercero excluido débil $\lnot A \lor \lnot\lnot A$ (ejercicio 5.8) y la ley de De Morgan $\lnot(A \land B) \to \lnot A \lor \lnot B$ (l. 449) son estrictamente más débiles (en el álgebra de tres valores $0 < \tfrac12 < 1$ con $\lnot x = 1$ si $x = 0$ y $0$ en otro caso, $\lnot x \lor \lnot\lnot x$ vale siempre 1 y $x \lor \lnot x$ vale $\tfrac12$ en $x = \tfrac12$). Según la primera mitad, una demostración que usara uno de ellos sería constructiva; según la segunda, no.
   Corrección propuesta: «Una demostración es *constructiva* si no usa el tercero excluido ni ningún otro principio que solo valga clásicamente; en nuestro sistema, si es una derivación con las once reglas.»
   Severidad: leve. Comprobado a mano.

3. **L. 63.** «el corolario de la sección 4.1 ya había establecido que el tipo $p + (p \to \mathbf{0})$ no tiene habitantes en el cálculo».
   Problema: el corolario de 4.1 dice otra cosa (tipo habitado ⇒ tautología) y de él no se sigue esto, porque $p \lor \lnot p$ *es* una tautología. Lo que lo establece es la observación posterior al corolario (cap. 4, l. 118): la parte 1 del teorema de 4.1 más la no derivabilidad de 2.7. La sección 4.5 lo cita bien («El teorema de la sección 4.1 dice entonces…»).
   Corrección propuesta: «y el teorema de la sección 4.1, con la no derivabilidad de la sección 2.7, ya había establecido que…».
   Severidad: leve. Comprobado a mano, abriendo 4.1.

4. **L. 443.** «no existe ningún habitante total y genérico de `DoubleNegationElim[A]` ni de `Peirce[A, B]`. Si existiera, `em_from_dne` lo convertiría en el `excluded_middle` imposible.»
   Problema: `em_from_dne` solo acepta un `DoubleNegationElim`; para `Peirce` hace falta pasar antes por `dne_from_peirce`, como sí dice la demostración del corolario dos líneas más arriba.
   Corrección propuesta: «Si existiera, `em_from_dne` (precedida de `dne_from_peirce` en el caso de Peirce) lo convertiría…».
   Severidad: leve. Comprobado a mano.

5. **L. 622.** «en Lean se le pregunta al sistema (capítulo 21)».
   Problema: según el registro y el texto, la orden que lista los axiomas (`#print axioms`) se presenta en la sección 19.9 (versión mínima); el capítulo 21 la da por sabida (figura en sus prerrequisitos como procedente del 19) y la aplica a las tácticas automáticas. La l. 624, «el capítulo 21 enseña a comprobarlo», sí es correcta.
   Corrección propuesta: «(capítulo 19)» o «(capítulos 19 y 21)».
   Severidad: leve. Comprobado a mano (`19-tacticas-basicas.md` l. 1083–1090; `REGISTRO.md`, fila de 19.9).

6. **`F-soluciones-05.md` l. 208.** «Es, con otro orden de argumentos, el silogismo disyuntivo de la sección 4.5.»
   Problema: no es solo un cambio de orden. En 4.5 el enunciado es $A \lor B \to \lnot A \to B$: la disyunción trae la prueba de $A$ y el argumento suelto es la refutación. Aquí es $\lnot A \lor B \to A \to B$: los papeles están cambiados (la disyunción trae la refutación y el argumento suelto es la prueba). Como caso del silogismo de 4.5 con $\lnot A$ en el lugar de $A$ haría falta $\lnot\lnot A$, que se obtiene de $a$ con `double_negation_intro`.
   Corrección propuesta: «Tiene la misma forma que el silogismo disyuntivo de la sección 4.5, con los papeles cambiados: allí la disyunción traía la prueba y el otro argumento la refutación; aquí, al revés.»
   Severidad: leve. Comprobado a mano contra 4.5.

## Código sospechoso

Sin hallazgos. Comprobado por ejecución:

- `mypy --strict` y `pyright` sobre `cap05.py`, `cap05_ejercicios.py` y `cap05_soluciones.py`: 0 errores. `tsc --strict --noEmit --target es2022` sobre los tres `.ts`: 0 errores.
- Salidas: `decide_even(10)` → `Left(5)`, `decide_even(7)` → `Right(3)`; `first_negative([3, -1, 4, -5])` → `-1` y `None` sin negativos; `with_excluded_middle(report)` imprime las dos líneas del texto (l. 596–597), y la versión de TypeScript, compilada con `tsc` y ejecutada con Node, las suyas. Coinciden.
- Intento fallido `double_negation_elim` (descomentado en una copia): mypy da literalmente el mensaje de la l. 218; pyright señala la misma línea (la de `absurd(a)`), como afirma la l. 231; tsc da literalmente el `TS2345` de la l. 228.
- Ejercicio 5.7: el programa imprime `derecha`, `izquierda: hola`, `4`; `kept` es `Right(not_a)`; al llamar a la refutación con 42, Python termina con `call_cc.<locals>.Escape: Left(value=42)` y Node con `Escape { value: { tag: 'left', value: 42 } }`, tal como dice la solución.
- Correspondencia texto–archivos: un guion ha extraído todos los bloques `python` y `typescript` del capítulo y de las soluciones y ha comprobado que cada definición aparece, salvo espacios, en `codigo/cap05*.{py,ts}`. Únicas ausencias, esperadas: `excluded_middle` (es cita del capítulo 4) y los dos intentos fallidos, que están en los archivos como comentario con su «ERROR ESPERADO».
- Las plantillas de ejercicios tienen las mismas firmas que los enunciados.

## Otros

1. **L. 493–495 (`constructor(readonly value: A) {}`) y `codigo/cap05*.ts`.** Los archivos pasan `tsc`, pero no se pueden ejecutar directamente con `node cap05.ts` en las versiones de Node que ejecutan TypeScript borrando tipos: falla con `ERR_UNSUPPORTED_TYPESCRIPT_SYNTAX: TypeScript parameter property is not supported in strip-only mode`. Hay que compilar antes con `tsc`. El capítulo no dice cómo ejecutar el `.ts` y sí describe su salida (l. 593–600; solución 5.7). Propuesta: o bien una línea en la cabecera de `cap05.ts` («para ejecutarlo, compílalo antes con `tsc`»), o bien declarar el campo de la forma larga (`readonly value: A; constructor(value: A) { this.value = value; }`), lo que además ahorra la explicación de la l. 510. Severidad: leve. Comprobado por ejecución (Node 26.13.1).

2. **Ejercicio 5.3.1 (l. 683) frente a su solución (`F-soluciones-05.md` l. 63–67 y 87).** La pista dice «`contrapositive`, dos veces» y la solución lo llama una sola vez; la segunda contraposición está escrita a mano en `nn_b`. No es un error, pero la solución literal de la pista existe y pasa mypy y pyright estrictos (comprobado): una función interior `c(not_b: Not[B]) -> Not[A]` que devuelve `contrapositive(f, not_b)`, y `return contrapositive(c, nn_a)`. Propuesta: dar esa versión, o cambiar la pista a «`contrapositive`, y contraponer otra vez a mano». Severidad: leve. Comprobado por ejecución.

3. **L. 624.** «Las Partes III a V procuran demostrar sin el tercero excluido […] El capítulo 25 abre la puerta a lo clásico». Según `PLAN.md`, el capítulo 24 pertenece ya a la Parte VI y va antes del 25, así que queda fuera de las dos frases. Propuesta: «Hasta el capítulo 24, el libro procura demostrar sin el tercero excluido». Severidad: leve. Comprobado a mano contra `PLAN.md`; no se ha revisado si el capítulo 24 usa o no principios clásicos.
