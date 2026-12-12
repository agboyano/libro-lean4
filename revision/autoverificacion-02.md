# Autoverificación del capítulo 2

Archivo de trabajo; no forma parte del libro. Corresponde a `02-deduccion-natural.md` y `F-soluciones-02.md`.

## 1. Orden de exposición

Tomado del registro (filas `escrito`, capítulo 1): firma como enunciado, evidencia, diccionario provisional (1.3); tautología (1.3); falacia de la conversa (1.4); proposición «firma habitada ⇒ tautología» (1.4); varios habitantes de una firma (1.4); trampas (1.5); nota histórica (1.6); nombres `swap`, `first`, `compose`, `converse`, `pair_with`. El modus ponens del ejercicio 1.4 no se da por sabido: se define en 2.3 y solo se recuerda que el ejercicio pedía reconocerlo.

Nuevo en el capítulo, con la sección donde se explica (siempre antes del primer uso o en la misma frase):

| Término o símbolo | Dónde |
|---|---|
| interpretación BHK; «prueba» informal; $\top$, $\bot$ como fórmulas | 2.1 (tabla y párrafo siguiente) |
| fórmula, letra proposicional, esquema; convenciones de paréntesis | 2.2 «Fórmulas» |
| regla de inferencia, premisa, conclusión, barra; derivación (con el ejemplo «es par») | 2.2 «Cómo se lee…» |
| contexto, $\Gamma$, hipótesis, juicio, $\vdash$, torniquete, $\Gamma, A$, $A \in \Gamma$ | 2.2 «Juicios» |
| deducción natural, derivación, derivable, demostrable | 2.2 (definición) |
| regla (Hip) | 2.2 |
| distinción $\to$ / $\vdash$ / barra | 2.2 (advertencia) |
| reglas de introducción y eliminación; abreviaturas I y E | 2.3, primer párrafo |
| ($\to$I), descarga; ($\to$E), modus ponens | 2.3 |
| lista numerada | 2.3 |
| debilitamiento | 2.3 |
| reglas de $\land$, $\lor$, $\top$; razonamiento por casos | 2.4 |
| ($\bot$E), ex falso quodlibet, principio de explosión | 2.5 |
| $\lnot A$ como abreviatura | 2.5 (la fila BHK de 2.1 ya la anuncia en prosa) |
| lógica proposicional intuicionista (nombre) | 2.5, tras la tabla de reglas |
| $\leftrightarrow$, equivalencia | 2.6, tras `uncurry` |
| corrección respecto de las tablas de verdad | 2.6 |
| tercero excluido, lógica clásica (nombrada) | 2.6 |
| premisa principal, rodeo | 2.7 |
| sustitución; normalización (enunciado); consistencia | 2.7 |

Punto que conviene que mire un revisor: en la motivación se dice «el sistema tiene once reglas» y en 2.1 «separará esta lógica de la de las tablas de verdad» antes de ver las reglas; son anuncios, no usos. $\Delta$ como segundo nombre de contexto aparece solo en las soluciones, presentado en la frase que lo usa («Sea $\Delta$ el contexto…»).

## 2. Lean

No hay código Lean en este capítulo (Parte I, decisión F3). No se ha creado ningún archivo `Cap02*.lean` ni se ha tocado `lakefile.toml`. No hay `-- VERIFICAR:`, ni `sorry`, ni nombres de biblioteca.

## 3. Python y TypeScript

No hay código Python ni TypeScript: el plan pide «sin programas: solo lógica» y se ha respetado. Los nombres `swap`, `compose`, etc. aparecen solo como etiquetas en código en línea. No hay archivos `cap02.*`.

Lo que sí se ha ejecutado, en lugar de compiladores:

- **LaTeX.** Las 709 fórmulas del capítulo y las 322 de las soluciones (y las del registro) se han procesado con MathJax 3 (`mathjax-full`, vía Node) con los paquetes `noerrors`/`noundefined` desactivados: 0 errores. El mismo script comprueba el equilibrio de llaves, que no haya `\\` ni `|` dentro de fórmulas (rompen tablas o el Markdown de GitHub), que ningún `$…$` esté pegado a una letra (GitHub no lo reconocería; por eso las etiquetas se escriben `$\to\text{I}$` y no `$\to$I`) y que no haya HTML. El script detecta errores sembrados a propósito. No se ha visto el resultado en la página real de GitHub; el ancho de los dos árboles mayores (`swap`, `modus_ponens`) se ha estimado, no medido.
- **Derivaciones.** Un verificador escrito para la ocasión (Python, ~100 líneas: analiza los juicios en LaTeX y comprueba cada línea contra la regla que cita, con contextos como conjuntos y $\lnot A$ desplegada como $A \to \bot$) acepta las 27 tablas numeradas del capítulo y de las soluciones, sin ningún fallo. Los árboles en `\dfrac` (siete en el capítulo, contando el de «4 es par», y uno en las soluciones) solo se han revisado a mano; los de `modus_ponens`, `swap`, `compose` y el del ejercicio 2.2 tienen además su versión en lista verificada.

Ambos scripts están en el directorio temporal de trabajo, no en el libro.

## 4. Motivación, ejemplo trabajado, advertencia, ejercicios

- Motivación: sección «Motivación: qué se comprueba cuando se comprueba una demostración» (tabla de ocho filas frente a argumento de tres frases; analogía con el verificador de tipos).
- Ejemplo trabajado completo: `swap` en 2.6 (búsqueda hacia atrás, árbol y lista) y la eliminación de rodeos de 2.7 («Un ejemplo completo», tres derivaciones sucesivas del mismo juicio).
- Advertencias: tres niveles de «si… entonces» (2.2); no hay proyecciones de la disyunción (2.4); probar una negación no es reducir al absurdo (2.5).
- Ejercicios: nueve (tres ★, cuatro ★★, dos ★★★), todos con solución en `F-soluciones-02.md`.

## 5. Analogías y resultados formales

Resultados formales, marcados como tales: las once reglas y las definiciones; debilitamiento (2.3, con justificación completa); corrección respecto de las tablas de verdad (2.6, justificación por reglas, un caso hecho y dos en el ejercicio 2.6); sustitución (2.7, «idea de la demostración»); normalización (2.7, «enunciado sin demostración», atribuida a Prawitz 1965); «una derivación sin rodeos y sin hipótesis termina en una introducción» (2.7, demostrada); consistencia y no derivabilidad de $p \lor \lnot p$ (2.7, demostradas a partir de lo anterior); propiedad de la disyunción (ejercicio 2.9).

Analogías o explicaciones informales, marcadas en el texto: la tabla BHK (caja «Intuición»: «no es una definición matemática»); el paralelismo entre esquemas y funciones genéricas (2.2, «se parece a»); la coincidencia entre la derivación de `swap` y la lectura del programa (2.6, «de momento es solo una observación»); eliminar rodeos ≈ ejecutar (2.7, «todavía no podemos enunciarlo con precisión»); la explicación BHK de por qué falla el tercero excluido (2.6, «eso es una explicación, no una demostración»).

Dudas técnicas honestas: (a) el teorema de normalización se enuncia para la eliminación de rodeos tal como se definen aquí (solo conversiones β, sin conversiones permutativas); es cierto, y la proposición sobre derivaciones cerradas solo necesita eso, pero un revisor especialista debería confirmarlo; (b) «modus ponens tiene nombre desde la Edad Media» es una afirmación histórica laxa.

## 6. Pasaje más difícil

La demostración de la proposición de 2.7 (subir por las premisas principales hasta contradecir la finitud) y, antes, la regla ($\lor$E) con su descarga doble. La primera es comprensible sin fuentes externas, pero exige haber interiorizado «premisa principal» dos párrafos antes; se remite a la tabla de reglas para comprobar que el contexto no cambia. La operación de sustitución se explica solo como «cortar y pegar» y con un ejemplo; su definición exacta no se da.

## 7. Formato

Sin HTML (comprobado por script). Un solo `#`; secciones `## 2.N`; subsecciones `###`; ningún `####`. No hay bloques de código cercados (ni falta que hacen: no hay código). Matemáticas con `$…$` y `$$…$$`; reglas con `\frac`/`\dfrac`. Hay tablas y fórmulas `$$` dentro de cajas `>`: GitHub las admite, pero es el punto de formato más frágil. Hay dos citas en bloque sin etiqueta en la motivación (el argumento de tres frases y la pregunta del capítulo); son citas, no cajas. Enlaces relativos a `01`, `04`, `05` y a las soluciones.

Longitud: unas 9.000 palabras contando las tablas de derivaciones (las fórmulas cuentan como una palabra cada una); algo por encima de la orientación de 8.000, dentro de lo que el encargo admite para la Parte I.

## 8. `#eval` y programas

No aplica (Parte I).

## Desviaciones del plan y avisos para capítulos posteriores

1. **Sin código.** No se ha incluido ningún fragmento de Python o TypeScript; el capítulo sigue el plan al pie de la letra en esto.
2. **Estilo de las reglas.** Deducción natural con contextos explícitos ($\Gamma \vdash A$ en cada juicio) y regla (Hip), no el estilo de Gentzen con hipótesis entre corchetes (mencionado en un «Para profundizar»). Es lo que el capítulo 4 necesita para «borrar los términos de una regla de tipado». **Capítulo 3:** si usa las mismas letras y nombres (Hip ↔ Var, $\to$I ↔ Abs, $\to$E ↔ App, subíndices 1 y 2 en proyecciones e inyecciones, orden de las premisas de $\lor$E: disyunción, caso izquierdo, caso derecho), la superposición del capítulo 4 será literal.
3. **Contextos como conjuntos.** Aquí no importan orden ni repeticiones. En el capítulo 3 los contextos llevarán variables con nombre ($x : A$), y dos hipótesis iguales con nombres distintos serán distinguibles (es lo que separa `pick_left` de `pick_right`). El capítulo 3 o el 4 debe decirlo; este capítulo no lo menciona.
4. **«Árbol de derivación» y «derivación»** se definen en 2.2, no en 2.6 como preveía el registro (hacen falta desde la primera regla). La forma en lista numerada (2.3) es una adición.
5. **Conceptos adelantados respecto al plan** (reflejados en el registro): debilitamiento (2.3); equivalencia $\leftrightarrow$ como abreviatura (2.6; el plan la tenía solo en el capítulo 14, pero la tabla de ejemplos de PLAN.md la usa para `curry`/`uncurry`); corrección respecto de las tablas de verdad (2.6); nombre «lógica proposicional intuicionista» (2.5) y «lógica clásica» (2.6), solo como nombres; tercero excluido en versión mínima (2.6); sustitución, normalización enunciada, y consistencia en versión mínima (2.7; el plan pone «consistencia lógica» en 4.7, que puede remitir aquí).
6. **Capítulo 5: ojo con el solapamiento.** El capítulo 2 ya *demuestra* (apoyándose en la normalización, enunciada) que $p \lor \lnot p$ no es derivable, y el ejercicio 2.9 da la propiedad de la disyunción y el ejemplo $(p \to q) \lor (q \to p)$. Me pareció necesario para no dejar la afirmación «no es derivable» sin justificar, pero ocupa parte de lo que el plan asigna a 5.1–5.2 («una prueba decide»). El capítulo 5 puede partir de ahí en lugar de repetirlo. No se han tocado $\lnot\lnot(A \lor \lnot A)$, $\lnot\lnot A \to A$ ni Peirce. Sí están, como ejercicios: $A \to \lnot\lnot A$ (2.5) y $\lnot\lnot\lnot A \to \lnot A$ (2.8). La advertencia de 2.5 ya distingue «probar una negación» de «reducción al absurdo».
7. **Capítulo 4.** (a) `compose` queda fijado en forma currificada, $(A \to B) \to (B \to C) \to (A \to C)$, como en PLAN.md; el capítulo 1 lo tenía con $\land$, y 2.6 explica el cambio. (b) `contrapositive` se presenta como `compose` con $C := \bot$. (c) `modus_ponens` tiene dos derivaciones (la de cinco líneas y la que usa (Hip) directamente sobre $A \to B \vdash A \to B$); corresponde a `fun f a => f a` frente a `fun f => f`. (d) El ejemplo de rodeo de 2.7 es «aplicar `swap` al par formado con las hipótesis $A$ y $B$»: su normalización es la β-reducción de `swap((a, b))` a `(b, a)`, con un paso de implicación seguido de dos de conjunción. El texto promete que el capítulo 4 «retoma este mismo ejemplo». (e) La proposición de corrección de 2.6 es la mitad lógica de la proposición de 1.4.
8. **Capítulo 14.** $\lnot$ y $\leftrightarrow$ son aquí abreviaturas; en Lean `¬p` se despliega a `p → False` pero `↔` es una estructura propia (`Iff`), no una conjunción. Conviene señalar la diferencia allí.
9. **Capítulo 23.** El ejemplo «$n$ es par» con las reglas (Cero) y (Más dos) de 2.2 es, tal cual, el predicado inductivo `IsEven` previsto (D7); puede recuperarse.
10. **Otros archivos.** No se ha tocado PLAN.md ni ningún otro capítulo. En REGISTRO.md solo se han sustituido las doce filas planificadas del capítulo 2 (ahora veintiséis, todas `escrito`); la fila «tercero excluido | 5.1» y las demás del capítulo 5 siguen `planificado`. `README.md` no se ha modificado.
